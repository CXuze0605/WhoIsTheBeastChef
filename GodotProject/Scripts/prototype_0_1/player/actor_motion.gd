extends Node2D

## Shared visual layer for restaurant actors. The node lives at the feet and
## is separate from the body, the sprite's native scale and the hit shape.
const ACTOR_LIGHT := preload("res://Scripts/prototype_0_1/player/lantern.gdshader")
const SHADOW := Color("22132368")
const CONTACT := Color("160e1f69")
const JADE := Color("71f6cd")

var radius := 30
var heading := Vector2.DOWN
var is_chef := false
var dash_time := 0.0
var dashing := false
var dash_vector := Vector2.ZERO
static var _materials := {}


func _init(width: int, chef := false) -> void:
	name = "Footwork"
	radius = width
	is_chef = chef
	z_index = -1


static func light(sprite: CanvasItem, kind: StringName) -> void:
	if not _materials.has(kind):
		var material := ShaderMaterial.new()
		material.shader = ACTOR_LIGHT
		material.set_shader_parameter("chef", kind == &"chef")
		material.set_shader_parameter("coat", kind == &"heavy")
		_materials[kind] = material
	sprite.material = _materials[kind]


## Keep the stride on turns, walk/run changes and slowed movement. A crouch
## or volley can also turn during tracking; don't go back to its first pose.
static func transition(sprite: AnimatedSprite2D, next: StringName) -> void:
	var old := String(sprite.animation)
	var new_name := String(next)
	var carry := (_walking(old) and _walking(new_name)) or (
		old.get_slice("_", 0) == new_name.get_slice("_", 0)
		and old.get_slice("_", 0) in ["idle", "crouch", "attack"]
	)
	var old_frame := sprite.frame
	var progress := sprite.frame_progress
	sprite.play(next)
	if carry:
		sprite.set_frame_and_progress(old_frame, progress)


static func _walking(clip: String) -> bool:
	return clip.begins_with("walk_") or clip.begins_with("run_") or clip.begins_with("slow_run_")


func update_stride(direction: Vector2, sprinting: bool, delta: float) -> void:
	if not sprinting and not dashing and heading == direction:
		return
	heading = direction
	dashing = sprinting
	if dashing:
		dash_vector = direction
		dash_time = fmod(dash_time + delta * 4.5, 1.0)
	else:
		dash_time = 0.0
	queue_redraw()


func _draw() -> void:
	# Terraced shadow edges follow the same 2px grid as the pixel art.
	for row in range(-5, 6):
		var half := roundi(radius * sqrt(1.0 - pow(row / 5.5, 2.0)) / 2.0) * 2
		draw_rect(Rect2(-half, row * 2 + 4, half * 2, 2), SHADOW)
		if absi(row) <= 2:
			draw_rect(Rect2(-half + 8, row * 2 + 4, half * 2 - 16, 2), CONTACT)
	if is_chef and heading != Vector2.ZERO:
		# Thin jade crescent and diamond mark the player in a crowd.
		draw_set_transform(Vector2(0, 4), 0.0, Vector2(1.0, 0.42))
		draw_arc(Vector2.ZERO, radius + 1, 0.2, PI - 0.2, 18, Color("143b3d"), 7.0)
		draw_arc(Vector2.ZERO, radius + 1, 0.2, PI - 0.2, 18, JADE, 3.5)
		draw_set_transform(Vector2.ZERO)
		var point := (heading * Vector2(radius + 8, 24.0) + Vector2(0, 4)).round()
		draw_set_transform(point, PI * 0.25)
		draw_rect(Rect2(-5, -5, 10, 10), Color("16333b"))
		draw_rect(Rect2(-3, -3, 6, 6), JADE)
		draw_set_transform(Vector2.ZERO)
	if not dashing:
		return
	# Short staggered sparks, without spawning nodes or physics particles.
	for index in 8:
		var age := fmod(dash_time + index * 0.125, 1.0)
		var spread := (1.0 if index % 2 == 0 else -1.0) * (9.0 + age * 18.0)
		var pixel := -dash_vector * (age * 94.0 + 6.0) + dash_vector.orthogonal() * spread
		pixel.y -= sin(age * PI) * (8.0 + 4.0 * (index % 3))
		var tint := Color("ffb74a") if index % 3 else Color("fff0b0")
		tint.a = 1.0 - age
		var length := roundf(6.0 * (1.0 - age)) + 1.0
		draw_rect(Rect2(pixel.round(), Vector2.ONE * length), tint)
