extends Control

# The art is laid out in 1280×720 design coordinates, inside Background.
const KEY_ART := preload("res://Assets/Ember/midnight.png")
const LOGO := preload("res://Assets/Ember/title.png")
var _time := 0.0

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	var art := TextureRect.new()
	art.texture = KEY_ART
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	art.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(art)
	art.show_behind_parent = true


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()


func _draw() -> void:
	draw_set_transform(Vector2.ZERO, 0.0, size / Vector2(1280, 720))
	for i in 55:
		var t := fmod(_time * (0.12 + 0.015 * (i % 7)) + i * 0.618, 1.0)
		var px := 380 + i * 127 % 535 + 110 * t + sin(t * 9 + i) * 30
		var py := 715 - t * (380 + i * 79 % 365)
		var glow := Color("ff7833") if i % 2 else Color("fff8a2")
		glow.a = sin(t * PI) * 0.95
		draw_rect(Rect2(roundf(px), roundf(py), 2 + i % 3, 2 + i % 2), glow)
	draw_texture_rect(LOGO, Rect2(13, -17, 375, 330), false)


static func decorate(menu: Control, buttons: Array[Button]) -> void:
	var center := menu.get_node("Center") as CenterContainer
	center.anchor_right = 0
	center.anchor_bottom = 0
	var panel := center.get_node("MenuPanel") as PanelContainer
	panel.custom_minimum_size = Vector2(292, 0)
	panel.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	var column := panel.get_node("MenuColumn") as VBoxContainer
	column.add_theme_constant_override("separation", 9)
	for key in ["GameTitle", "Subtitle", "Separator"]:
		column.get_node(key).hide()
	for button in buttons:
		button.custom_minimum_size = Vector2(292, 53)
		button.add_theme_font_size_override("font_size", 23)
		button.add_theme_color_override("font_color", Color("ffebbd"))
		button.add_theme_color_override("font_hover_color", Color("fff9cd"))
		button.add_theme_color_override("font_focus_color", Color("fff9cd"))
		button.add_theme_color_override("font_pressed_color", Color("ffeb8b"))
		button.add_theme_color_override("font_outline_color", Color("3a111c"))
		button.add_theme_constant_override("outline_size", 5)
		for state in ["normal", "pressed", "focus", "hover", "hover_pressed"]:
			var style := StyleBoxTexture.new()
			style.texture = preload("res://Assets/Ember/stroke.png") if state == "normal" else preload("res://Assets/Ember/stroke_hot.png")
			button.add_theme_stylebox_override(state, style)
	# Containers still report the pre-theme minimum size on their first layout pass.
	center.set_deferred("size", Vector2(322, 395))
	center.set_deferred("position", Vector2(39, 285))
