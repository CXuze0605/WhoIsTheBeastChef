extends RefCounted
## Shared enamel, brass and hand-drawn pixel inlays for the gameplay HUD.

const INK := Color("191522")
const PLUM := Color("282331")
const BRASS := Color("c48d51")
const AMBER := Color("ffbc57")
const CREAM := Color("ffe9bc")
const JADE := Color("65dfc7")
const RED := Color("ea5947")

# 12 x 12 designs at two logical pixels per texel. Each material has a
# reflection, a base tone, a deep shade, and a contact shadow.
const TILES := {
	"heart": [
		"............",
		"..***..***..",
		".*hhh**hhh*.",
		"*hwwhmmhhmm*",
		"*hwhmmmmmmm*",
		"*hmmmmmmmms*",
		".*mmmmmmss*.",
		"..*mmmmss*..",
		"...*mmss*...",
		"....*ss*....",
		".....**.....",
		"............",
	],
	"shield": [
		".....hh.....",
		"...hhwwhh...",
		".hhwwhhhhh*.",
		".hwmmmsssh*.",
		".hwmmmsssh*.",
		".hhmmmsssh*.",
		".hhmmmsssh*.",
		"..hhmmssh*..",
		"..*hhmshh*..",
		"...*hhhh*...",
		"....*hh*....",
		".....**.....",
	],
	"sprint": [
		"......hhhhh.",
		".....hwwmm*.",
		"....hwwmm*..",
		"....hmmm*...",
		"...hmmmhhhh.",
		"..hmmmmmmm*.",
		".hhhhmmmms*.",
		".***hmms**..",
		"...hmms*....",
		"..hms**.....",
		".hm**.......",
		".**.........",
	],
	"lantern": [
		".....hh.....",
		"...hwwhhh...",
		"..********..",
		".*hmmhhmmm*.",
		"*hwmhmmhmmm*",
		"*hwmhmmhmms*",
		"*hhmhmmhmms*",
		".*hmmhhmss*.",
		"..********..",
		"...hhwwhh...",
		"....*mm*....",
		"....m..m....",
	],
	"book": [
		"...mm.......",
		".hhwwh..hhh.",
		"hwmmhwhhwwwh",
		"hwssmhwmmmmh",
		"hwmmmhwsssmh",
		"hwssmhwmmmmh",
		"hwmmmhwsssmh",
		"hwmmmhwmmmmh",
		"hhhhmhwmmhhh",
		"****hhwhh***",
		"....****....",
		"............",
	],
	"empty": [
		"............",
		"............",
		".....mm.....",
		"....m..m....",
		"...m....m...",
		"..m..mm..m..",
		"..m..mm..m..",
		"...m....m...",
		"....m..m....",
		".....mm.....",
		"............",
		"............",
	],
}


static func icon_texture(tile: String, pigment: Color) -> ImageTexture:
	var image := Image.create(12, 12, false, Image.FORMAT_RGBA8)
	var shades := {"*": INK, "h": pigment.lerp(CREAM, 0.46), "s": pigment.lerp(INK, 0.41), "w": Color("fff8df"), "m": pigment}
	var rows: Array = TILES[tile]
	for y in rows.size():
		for x in rows[y].length():
			var code: String = rows[y][x]
			if code != ".":
				image.set_pixel(x, y, shades[code])
	return ImageTexture.create_from_image(image)


static func icon(tile: String, pigment: Color) -> TextureRect:
	var result := TextureRect.new()
	result.texture = icon_texture(tile, pigment)
	result.custom_minimum_size = Vector2(24, 24)
	result.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	result.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	result.mouse_filter = Control.MOUSE_FILTER_IGNORE
	result.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	return result


static func frame(rim := BRASS, base := PLUM, pad_x := 12, pad_y := 8) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = base
	style.border_color = rim
	style.anti_aliasing = false
	style.set_border_width_all(2)
	style.corner_detail = 1
	style.set_corner_radius_all(6)
	style.shadow_size = 3
	style.shadow_color = Color("170f1ee0")
	style.shadow_offset = Vector2(0, 2)
	style.content_margin_left = pad_x
	style.content_margin_right = pad_x
	style.content_margin_top = pad_y
	style.content_margin_bottom = pad_y
	return style


static func style_button(button: Button) -> void:
	button.add_theme_stylebox_override("normal", frame(Color("795044"), INK, 8, 3))
	button.add_theme_stylebox_override("hover", frame(AMBER, Color("763333"), 8, 3))
	button.add_theme_stylebox_override("pressed", frame(CREAM, Color("aa392b"), 8, 3))
	button.add_theme_stylebox_override("focus", frame(AMBER, Color("763333"), 8, 3))
	button.add_theme_color_override("font_color", CREAM)
	button.add_theme_color_override("font_focus_color", CREAM)
	button.add_theme_color_override("font_hover_color", CREAM)


static func badge(parent: Node, copy: String, color: Color, font_size: int) -> Label:
	var label := Label.new()
	label.text = copy
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(label)
	return label


static func center_top(panel: Control, top: int, width: int, height: int) -> void:
	panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	panel.offset_left = -width * 0.5
	panel.offset_right = width * 0.5
	panel.offset_top = top
	panel.offset_bottom = top + height
