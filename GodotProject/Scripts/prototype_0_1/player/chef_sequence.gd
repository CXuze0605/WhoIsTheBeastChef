extends Sprite2D

## Full-body animation cells, baked by GameDesign/bake_chef.cjs. The root and
## HeldAnchor stay on the gameplay plane. The original SpriteFrames keep playing
## underneath, so an interrupted action resumes the correct walk/run frame.
const READY := preload("res://Assets/Ember/chef_ready.png")
const CUT := [preload("res://Assets/Ember/chef_chop0.png"), preload("res://Assets/Ember/chef_chop1.png")]
const FRY := [preload("res://Assets/Ember/chef_stir0.png"), preload("res://Assets/Ember/chef_stir1.png")]
const WASH := preload("res://Assets/Ember/chef_wash.png")
const PRESS := preload("res://Assets/Ember/chef_press.png")
const GUARD := [preload("res://Assets/Ember/chef_guard0.png"), preload("res://Assets/Ember/chef_guard1.png")]
const SLASH := [preload("res://Assets/Ember/chef_slash0.png"), preload("res://Assets/Ember/chef_slash1.png")]
const CELL := Vector2(136, 148)
const FOOT := Vector2(68, 92)
const DISTANCES := [50.0, 58.0, 64.0, 70.0, 78.0]
const READY_TIME := 0.115
const FOLLOW_THROUGH := 0.33
# Frames 1–8 cover the real 130 ms hit window, including the first contact.
const SWING_TIMES := [0.0, 0.016, 0.031, 0.045, 0.058, 0.073, 0.09, 0.11,
	0.132, 0.152, 0.174, 0.198, 0.225, 0.255, 0.29]
const TOSS := [0.0,0.03,0.09,0.18,0.34,0.62,0.91,1.0,0.81,0.52,0.2,0.04,0.0,0.0,0.0,0.0]

var native: AnimatedSprite2D
var actor: PrototypePlayer
var action: StringName
var cel := 0
var direction := 0
var _elapsed := FOLLOW_THROUGH
var _strike_direction := 0
var _strike_grade := 0
var _strike_slot := -1
var _strike_id := 0
var _spent := false
var _covered: CarryableItem
var _return_time := 0.0
var _tool := 0


func bind(chef: PrototypePlayer, base: AnimatedSprite2D) -> void:
	actor = chef
	native = base
	name = "ChefSequence"
	z_index = base.z_index
	scale = base.scale
	material = base.material
	region_enabled = true
	region_filter_clip_enabled = true
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	centered = false
	offset = -FOOT
	hide()
	chef.add_child(self)
	if chef.attack_visual_source != null:
		chef.attack_visual_source.tomahawk_swung.connect(_on_strike)


static func sector(aim: Vector2) -> int:
	return posmod(roundi(atan2(aim.x, aim.y) / (PI / 4)), 8)


static func work_ratio(progress: HoldProgress) -> float:
	return clampf((progress.elapsed - READY_TIME) / maxf(0.01, progress.duration - READY_TIME), 0.0, 1.0)


static func stir_frame(progress: HoldProgress) -> int:
	var cycles := maxi(1, roundi(progress.duration / 0.55))
	return floori(work_ratio(progress) * cycles * 16.0) % 16


func _on_strike(aim: Vector2, weapon: CarryableItem) -> void:
	if actor.is_defeated:
		return
	_strike_grade = int(ItemCatalog.get_art_key_for_data(weapon.data) == &"tomahawk_steak_perfect")
	_strike_direction = sector(aim)
	_return_time = 0.0
	_strike_slot = actor.inventory.selected_index
	_strike_id = weapon.get_instance_id()
	_spent = weapon.data.current_durability == 1
	_elapsed = 0.0


func _show_cel(sheet: Texture2D, pose: StringName, row: int, frame_index: int, clip: int = 0) -> void:
	action = pose
	cel = frame_index
	direction = row
	texture = sheet
	region_rect = Rect2(Vector2(cel, clip * 8 + row) * CELL, CELL)
	native.hide()
	show()


func _release_item() -> void:
	if is_instance_valid(_covered) and _covered.get_parent() == actor.held_anchor:
		_covered.placeholder.visible = _covered.show_placeholder_art
	_covered = null


func _cover_item(item: CarryableItem) -> void:
	if not is_instance_valid(_covered) or _covered != item:
		_release_item()
	if is_instance_valid(item):
		_covered = item
		item.placeholder.hide()


func clear_pose() -> void:
	_return_time = 0.0
	_elapsed = FOLLOW_THROUGH
	_release_item()
	action = &""
	hide()
	native.show()


func advance(delta: float, motion: Vector2, facing: Vector2, sprinting: bool) -> void:
	var item := actor.held_item
	var gait := 0 if motion.is_zero_approx() else (2 if sprinting else 1)
	if actor.is_defeated:
		clear_pose()
		return
	if _elapsed < FOLLOW_THROUGH:
		# A spent steak may already be a bone, a dirty plate or an empty slot.
		var same_slot := _strike_slot == actor.inventory.selected_index
		var present := is_instance_valid(item) and item.get_instance_id() == _strike_id
		if same_slot and (present or (_spent and item == null)):
			var frame_index := clampi(SWING_TIMES.bsearch(_elapsed, false), 1, 15)
			_show_cel(SLASH[_strike_grade], &"slash", _strike_direction, frame_index, gait)
			_cover_item(item)
			_elapsed += delta
			return
		_elapsed = FOLLOW_THROUGH
	var station := actor.active_interactable as ProcessingStation
	if is_instance_valid(station) and station.hold_progress.active and _work(station):
		_cover_item(item)
		return
	if _return_time > 0.0 and gait == 0 and not actor.modal_ui_open:
		_return_time = maxf(0, _return_time - delta)
		# Only return through frames where the utensil is already put down.
		_show_cel(READY, &"release", direction, mini(2, int(_return_time * 30)), _tool)
		_cover_item(item)
		return
	_return_time = 0.0
	if is_instance_valid(item) and item._is_tomahawk_weapon():
		var quality := int(ItemCatalog.get_art_key_for_data(item.data) == &"tomahawk_steak_perfect")
		var row := sector(facing if gait == 0 else motion)
		_show_cel(GUARD[quality], &"guard", row, native.frame % 4, gait)
		_cover_item(item)
		return
	clear_pose()


func _work(station: ProcessingStation) -> bool:
	var distance := station.global_position - actor.global_position
	var row := sector(distance)
	var reach := 0
	for i in range(1, DISTANCES.size()):
		if absf(distance.length() - DISTANCES[i]) < absf(distance.length() - DISTANCES[reach]):
			reach = i
	var clip := reach % 3
	var group := int(reach >= 3)
	var progress := station.hold_progress
	var ratio := work_ratio(progress)
	_tool = 0 if station is CuttingBoard else 1
	if station is CuttingBoard or (station is WokStation and station.stirring_active):
		_return_time = minf(0.1, progress.elapsed)
		if progress.elapsed < READY_TIME:
			_show_cel(READY, &"ready", row, int(progress.elapsed * 6 / READY_TIME), _tool)
			return true
	if station is CuttingBoard:
		# Fixed number of cuts per step. Contact on frame 8 precedes completion.
		var cuts := maxi(2, roundi((progress.duration - READY_TIME) / 0.36))
		_show_cel(CUT[group], &"chop", row, floori(ratio * cuts * 12) % 12, clip)
	elif station is WokStation and station.stirring_active:
		_show_cel(FRY[group], &"stir", row, stir_frame(progress), clip)
	elif station is WokStation and station.pan_pressing_active:
		_show_cel(PRESS, &"press", row, floori(progress.get_ratio() * 12) % 12)
	elif station is SinkStation:
		_show_cel(WASH, &"wash", row, floori(progress.get_ratio() * 36) % 12)
	elif station is MarinatingStation:
		# The last strip is drawn for the twin bowls, not the center of a wok.
		_show_cel(FRY[1], &"mix", row, stir_frame(progress), 2)
	else:
		return false
	return true
