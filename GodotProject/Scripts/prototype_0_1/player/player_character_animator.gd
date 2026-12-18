class_name PlayerCharacterAnimator
extends Node

const Sequence := preload("res://Scripts/prototype_0_1/player/chef_sequence.gd")
const Motion := preload("res://Scripts/prototype_0_1/player/actor_motion.gd")

const ASSET_ROOT := "res://Assets/Characters/Player/ChefWuxia01"
const DIRECTIONS: PackedStringArray = [
	"south",
	"south-east",
	"east",
	"north-east",
	"north",
	"north-west",
	"west",
	"south-west",
]
const IDLE_FPS := 4.0
const WALK_FPS := 6.0
const RUN_FPS := 9.0
const DEFEAT_FPS := 8.0
const SLOWED_WALK_SPEED_SCALE := 0.65
const DISPLAY_SCALE := 2.0
const GROUND_ANCHOR_POSITION := Vector2(0.0, -48.0)

var sprite: AnimatedSprite2D
var current_animation: StringName = &""
var footwork: Motion
var _previous_cooldown := 0.0
var _recoil := Vector2.ZERO
var _kick_time := 0.0
var _pose_time := 0.0
var _aim := Vector2.DOWN
var sequence: Sequence


func configure(target_sprite: AnimatedSprite2D) -> void:
	sprite = target_sprite
	current_animation = &""
	if sprite == null:
		return
	if sprite.sprite_frames == null or not sprite.sprite_frames.has_animation(&"idle_south"):
		sprite.sprite_frames = _build_sprite_frames()
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	# Preserve the chef silhouette when several enemies overlap.
	sprite.z_index = 8
	# Match the visible foot line, not the transparent frame's lower edge.
	sprite.position = GROUND_ANCHOR_POSITION
	sprite.scale = Vector2.ONE * DISPLAY_SCALE
	sprite.flip_h = false
	Motion.light(sprite, &"chef")
	if not is_instance_valid(footwork):
		footwork = Motion.new(32, true)
		footwork.z_index = 2
		sprite.get_parent().add_child(footwork)
		sequence = Sequence.new()
		sequence.bind(sprite.get_parent() as PrototypePlayer, sprite)
	show_idle(Vector2.DOWN)


func update_animation(
	motion: Vector2,
	facing_direction: Vector2,
	is_slowed: bool,
	is_defeated: bool,
	is_sprinting: bool = false
) -> void:
	if sprite == null:
		return
	if is_defeated:
		sequence.clear_pose()
		footwork.update_stride(Vector2.ZERO, false, 0.0)
		sprite.speed_scale = 1.0
		_play_if_changed(&"defeat_fall")
		return
	var direction := get_direction_name(facing_direction)
	footwork.update_stride(facing_direction, is_sprinting and not motion.is_zero_approx(), get_physics_process_delta_time())
	if motion.is_zero_approx():
		sprite.speed_scale = 1.0
		_play_if_changed(StringName("idle_%s" % direction))
	elif is_sprinting:
		sprite.speed_scale = 1.0
		_play_if_changed(StringName("run_%s" % direction))
	else:
		sprite.speed_scale = SLOWED_WALK_SPEED_SCALE if is_slowed else 1.0
		_play_if_changed(StringName("walk_%s" % direction))


func show_idle(facing_direction: Vector2) -> void:
	if sprite == null:
		return
	sequence.clear_pose()
	_pose_time = 0.0
	_kick_time = 0.0
	sprite.offset = Vector2.ZERO
	footwork.update_stride(facing_direction, false, 0.0)
	_play_if_changed(StringName("idle_%s" % get_direction_name(facing_direction)))


func play_defeat() -> void:
	sequence.clear_pose()
	sprite.offset = Vector2.ZERO
	_play_if_changed(&"defeat_fall")


## React to successful attacks only. Keep the physics root, held item and
## collision anchor completely independent of the visual follow-through.
func update_action(delta: float, attack: DishAttackController, work: float, defeated: bool) -> void:
	if defeated:
		_pose_time = 0.0
		_kick_time = 0.0
		sprite.offset = Vector2.ZERO
		return
	_pose_time = maxf(0.0, _pose_time - delta)
	if attack.cooldown_left > _previous_cooldown:
		_kick_time = 0.16
		_pose_time = 0.46
		_aim = attack.visual_aim
		_recoil = -_aim * 3.0
	_previous_cooldown = attack.cooldown_left
	if _kick_time > 0.0:
		_kick_time = maxf(0.0, _kick_time - delta)
		sprite.offset = (_recoil * sin(PI * _kick_time / 0.16)).round()
	elif work > 0.0 and work < 1.0:
		sprite.offset = Vector2(0, roundf(2.0 * absf(sin(work * TAU * 3.0))))
	else:
		sprite.offset = Vector2.ZERO


func action_direction(fallback: Vector2) -> Vector2:
	return _aim if _pose_time > 0 else fallback


func get_direction_name(direction: Vector2) -> String:
	if direction.is_zero_approx():
		return "south"
	var degrees := rad_to_deg(atan2(direction.y, direction.x))
	var sector := wrapi(int(floor((degrees + 22.5) / 45.0)), 0, 8)
	match sector:
		0:
			return "east"
		1:
			return "south-east"
		2:
			return "south"
		3:
			return "south-west"
		4:
			return "west"
		5:
			return "north-west"
		6:
			return "north"
		_:
			return "north-east"


func _play_if_changed(animation_name: StringName) -> void:
	if sprite == null or current_animation == animation_name:
		return
	current_animation = animation_name
	Motion.transition(sprite, animation_name)


func _build_sprite_frames() -> SpriteFrames:
	var frames := SpriteFrames.new()
	frames.remove_animation(&"default")
	for direction in DIRECTIONS:
		_add_animation(frames, "idle_%s" % direction, "Breathing_Idle", direction, 4, IDLE_FPS, true)
		_add_animation(frames, "walk_%s" % direction, "Walking", direction, 4, WALK_FPS, true)
		_add_animation(frames, "run_%s" % direction, "Running", direction, 4, RUN_FPS, true)
	_add_animation(frames, "defeat_fall", "Falling_Back_Death", "south", 7, DEFEAT_FPS, false)
	return frames


func _add_animation(
	frames: SpriteFrames,
	animation_name: String,
	folder_name: String,
	direction: String,
	frame_count: int,
	fps: float,
	loops: bool
) -> void:
	var animation_key := StringName(animation_name)
	frames.add_animation(animation_key)
	frames.set_animation_speed(animation_key, fps)
	frames.set_animation_loop(animation_key, loops)
	for frame_index in frame_count:
		var path := "%s/animations/%s/%s/frame_%03d.png" % [
			ASSET_ROOT,
			folder_name,
			direction,
			frame_index,
		]
		var texture := load(path) as Texture2D
		if texture == null:
			push_error("玩家动画帧加载失败：%s" % path)
			continue
		frames.add_frame(animation_key, texture)
