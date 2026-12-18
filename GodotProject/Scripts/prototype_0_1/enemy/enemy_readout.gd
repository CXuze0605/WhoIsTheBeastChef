extends Node2D

const INK := Color("211b29")
const BRASS := Color("ffbc57")
const IVORY := Color("fff3c2")
const RED := Color("f05842")

var bar_width := 48
var hp_pixels := 0
var delay_pixels := 0.0
var caption: Label
var rank_color := BRASS
var flashing := false
var chef: Node2D
var rest_height: float
static var _packed_frame := -1
static var _slots: Array[Rect2] = []


func _init(heavy: bool, ranged: bool, fast: bool) -> void:
	name = "Vitality"
	position.y = -124 if heavy or ranged else -112
	rest_height = position.y
	z_index = 24
	bar_width = 76 if heavy else 48
	hp_pixels = bar_width
	delay_pixels = float(bar_width)
	rank_color = Color("70d0be") if fast else Color("ff984f") if ranged else BRASS
	caption = Label.new()
	caption.position = Vector2(-72, -30)
	caption.size = Vector2(144, 24)
	caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	caption.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	caption.mouse_filter = Control.MOUSE_FILTER_IGNORE
	caption.add_theme_font_size_override("font_size", 17)
	caption.add_theme_color_override("font_color", IVORY)
	caption.add_theme_color_override("font_outline_color", INK)
	caption.add_theme_constant_override("outline_size", 5)
	add_child(caption)


func present(hp_ratio: float, action: String, hurt: bool) -> void:
	# Keep a nearby attacker's label off the chef's face, without moving
	# the hit markers or their world anchors.
	if not is_instance_valid(chef) and is_inside_tree():
		chef = get_tree().get_first_node_in_group("player_target") as Node2D
	position.y = rest_height
	if is_instance_valid(chef):
		var offset: Vector2 = get_parent().global_position - chef.global_position
		if absf(offset.x) < 68 and offset.y > 0 and offset.y < 115:
			position.y -= roundf(offset.y * (1.0 - smoothstep(38, 68, absf(offset.x))))
	var new_width := roundi(bar_width * clampf(hp_ratio, 0.0, 1.0))
	visible = hp_ratio > 0.0
	if caption.text != action:
		caption.text = action
	if visible and not action.is_empty():
		_reserve_caption()
	if hp_pixels != new_width or flashing != hurt:
		hp_pixels = new_width
		flashing = hurt
		queue_redraw()
	if delay_pixels != hp_pixels:
		delay_pixels = move_toward(delay_pixels, hp_pixels, bar_width * 1.7 * get_physics_process_delta_time())
		queue_redraw()


func _reserve_caption() -> void:
	# Reserve only active warnings. Store rectangles rather than live enemies,
	# and cap the offset so a warning never floats several characters away.
	var frame := Engine.get_physics_frames()
	if _packed_frame != frame:
		_slots.clear()
		_packed_frame = frame
	var width := maxf(bar_width + 12, caption.text.length() * 18 + 8)
	var box := Rect2(global_position - Vector2(width / 2, 31), Vector2(width, 38))
	for i in 3:
		var free := true
		for slot in _slots:
			if box.intersects(slot):
				free = false
				break
		if free or i == 2:
			break
		box.position.y -= 39
		position.y -= 39
	_slots.append(box)


func _draw() -> void:
	var left := -bar_width * 0.5
	draw_rect(Rect2(left - 2, -5, bar_width + 4, 10), INK)
	draw_rect(Rect2(left, -3, bar_width, 6), Color("533541"))
	draw_rect(Rect2(left, -3, roundi(delay_pixels), 6), BRASS)
	draw_rect(Rect2(left, -3, hp_pixels, 6), IVORY if flashing else RED)
	draw_rect(Rect2(left, -3, hp_pixels, 2), Color("fff9b386"))
	for sign_x in [-1, 1]:
		draw_set_transform(Vector2((left - 4) * sign_x, 0), PI * 0.25)
		draw_rect(Rect2(-4, -4, 8, 8), INK)
		draw_rect(Rect2(-2, -2, 4, 4), rank_color)
