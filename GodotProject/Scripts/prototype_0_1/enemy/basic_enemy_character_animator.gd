class_name BasicEnemyCharacterAnimator
extends Node

const Motion := preload("res://Scripts/prototype_0_1/player/actor_motion.gd")

const ASSET_ROOT := "res://Assets/Characters/Enemies/BasicTasteEnemy01"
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
const RUN_FPS := 8.0
const SLOWED_RUN_FPS := 5.0
const ATTACK_FPS := 8.0
# The established reflavor exit is 0.48 seconds. Fifteen FPS lets all seven
# south defeat frames appear without changing combat or wave timing.
const DEFEAT_FPS := 15.0
const DISPLAY_SCALE := 2.0
const GROUND_ANCHOR_POSITION := Vector2(0.0, -46.0)

var sprite: AnimatedSprite2D
var current_animation: StringName = &""
var last_direction := Vector2.DOWN


func configure(visual: PlaceholderVisual, frames: SpriteFrames = null) -> void:
	if visual == null:
		return
	sprite = AnimatedSprite2D.new()
	sprite.name = "BasicTasteEnemyArt"
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sprite.position = GROUND_ANCHOR_POSITION
	sprite.scale = Vector2.ONE * DISPLAY_SCALE
	sprite.flip_h = false
	sprite.sprite_frames = frames if frames != null else _build_sprite_frames()
	visual.add_child(sprite)
	Motion.light(sprite, &"enemy")
	if visual.art_sprite != null:
		visual.art_sprite.visible = false
	if visual.body != null:
		visual.body.visible = false
	show_idle()


func update_animation(
	motion: Vector2,
	is_slowed: bool,
	is_attacking: bool,
	is_defeated: bool,
	attack_direction: Vector2 = Vector2.ZERO,
	is_flashing: bool = false
) -> void:
	if sprite == null:
		return
	sprite.modulate = Color("ffadad") if is_flashing else Color.WHITE
	if is_defeated:
		_play_if_changed(&"defeat_fall")
		return
	if is_attacking:
		if not attack_direction.is_zero_approx():
			last_direction = attack_direction.normalized()
		_play_if_changed(StringName("attack_%s" % get_cardinal_direction_name(last_direction)))
		return
	if not motion.is_zero_approx():
		last_direction = motion.normalized()
		var prefix := "slow_run" if is_slowed else "run"
		_play_if_changed(StringName("%s_%s" % [prefix, get_direction_name(last_direction)]))
		return
	show_idle()


func show_idle() -> void:
	if sprite != null:
		_play_if_changed(StringName("idle_%s" % get_direction_name(last_direction)))


func play_defeat() -> void:
	_play_if_changed(&"defeat_fall")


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


func get_cardinal_direction_name(direction: Vector2) -> String:
	if absf(direction.x) >= absf(direction.y):
		return "east" if direction.x >= 0.0 else "west"
	return "south" if direction.y >= 0.0 else "north"


func _play_if_changed(animation_name: StringName) -> void:
	if sprite == null or current_animation == animation_name:
		return
	current_animation = animation_name
	Motion.transition(sprite, animation_name)


func _build_sprite_frames() -> SpriteFrames:
	var frames := SpriteFrames.new()
	frames.remove_animation(&"default")
	for direction in DIRECTIONS:
		_add_rotation_idle(frames, direction)
		var source_direction := "south-east-c21cebdf" if direction == "south-east" else direction
		_add_animation(frames, "run_%s" % direction, "Running", source_direction, 6, RUN_FPS, true)
		_add_animation(frames, "slow_run_%s" % direction, "Running", source_direction, 6, SLOWED_RUN_FPS, true)
	for direction in ["south", "east", "north", "west"]:
		_add_animation(frames, "attack_%s" % direction, "Lead_Jab", direction, 3, ATTACK_FPS, false)
	_add_animation(frames, "defeat_fall", "Falling_Back_Death", "south", 7, DEFEAT_FPS, false)
	# PixelLab exported a second south-east take. Preserve it in the resource
	# without using it for normal movement until art direction selects a variant.
	_add_animation(
		frames,
		"run_south-east_variant",
		"Running",
		"south-east-fabc4a3e",
		6,
		RUN_FPS,
		true
	)
	return frames


func _add_rotation_idle(frames: SpriteFrames, direction: String) -> void:
	var animation_key := StringName("idle_%s" % direction)
	frames.add_animation(animation_key)
	frames.set_animation_speed(animation_key, 1.0)
	frames.set_animation_loop(animation_key, true)
	var texture := load("%s/rotations/%s.png" % [ASSET_ROOT, direction]) as Texture2D
	if texture == null:
		push_error("普通味真族方向基准加载失败：%s" % direction)
		return
	frames.add_frame(animation_key, texture)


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
			push_error("普通味真族动画帧加载失败：%s" % path)
			continue
		frames.add_frame(animation_key, texture)
