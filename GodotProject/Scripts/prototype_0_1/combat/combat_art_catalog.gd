class_name CombatArtCatalog
extends RefCounted


const ROOT := "res://Assets/Combat/DishEffects2026_07_30"

const TEXTURES := {
	&"rice_grain": preload(ROOT + "/fx_rice_grain_projectile.png"),
	&"greens_leaf": preload(ROOT + "/fx_greens_leaf_projectile.png"),
	&"beef_projectile": preload(ROOT + "/fx_beef_projectile.png"),
	&"spicy_rice": preload(ROOT + "/fx_spicy_rice_projectile.png"),
	&"ranged_leftovers": preload(ROOT + "/fx_ranged_leftovers_projectile.png"),
	&"ranged_leftovers_impact": preload(ROOT + "/fx_ranged_leftovers_impact.png"),
	&"crispy_beef_bomb_large": preload(ROOT + "/fx_crispy_rice_beef_bomb_large.png"),
	&"crispy_beef_bomb_small": preload(ROOT + "/fx_crispy_rice_beef_bomb_small.png"),
	&"rice_cake_plain": preload(ROOT + "/fx_rice_cake_plain.png"),
	&"rice_cake_greens": preload(ROOT + "/fx_rice_cake_greens.png"),
	&"rice_cake_beef": preload(ROOT + "/fx_rice_cake_beef.png"),
	&"rice_cake_greens_beef": preload(ROOT + "/fx_rice_cake_greens_beef.png"),
	&"soup_stream_beef": preload(ROOT + "/fx_soup_stream_beef.png"),
	&"soup_stream_greens_beef": preload(ROOT + "/fx_soup_stream_greens_beef.png"),
	&"soup_stream_spicy": preload(ROOT + "/fx_soup_stream_spicy.png"),
}

const CRISPY_BEEF_EXPLOSION_FRAMES: Array[Texture2D] = [
	preload(ROOT + "/fx_crispy_rice_beef_explosion/frame_000.png"),
	preload(ROOT + "/fx_crispy_rice_beef_explosion/frame_001.png"),
	preload(ROOT + "/fx_crispy_rice_beef_explosion/frame_002.png"),
	preload(ROOT + "/fx_crispy_rice_beef_explosion/frame_003.png"),
	preload(ROOT + "/fx_crispy_rice_beef_explosion/frame_004.png"),
	preload(ROOT + "/fx_crispy_rice_beef_explosion/frame_005.png"),
	preload(ROOT + "/fx_crispy_rice_beef_explosion/frame_006.png"),
	preload(ROOT + "/fx_crispy_rice_beef_explosion/frame_007.png"),
	preload(ROOT + "/fx_crispy_rice_beef_explosion/frame_008.png"),
]


static func get_texture(key: StringName) -> Texture2D:
	return TEXTURES.get(key) as Texture2D


const INK := Color("211b29")
const EMBER := Color("ff8041")
const GOLD := Color("ffbc57")
const JADE := Color("7ee5b3")
const CREAM := Color("fff5cc")


# Local +X is the direction of travel. No emitter nodes or extra lifetimes.
static func draw_trail(canvas: CanvasItem, tint: Color, size: float) -> void:
	canvas.draw_colored_polygon(PackedVector2Array([
		Vector2(0, -0.45) * size, Vector2(-3.8, 0) * size, Vector2(0, 0.45) * size,
	]), Color(tint, 0.48))
	canvas.draw_rect(Rect2(-size * 2.8, -1, size * 2.3, 2), Color(CREAM, 0.9))
	canvas.draw_rect(Rect2(-size * 1.9, -size * 0.56, size * 0.58, 2), tint)
	canvas.draw_rect(Rect2(-size * 3.3, size * 0.32, size * 0.32, 2), tint)


static func spark(canvas: CanvasItem, pos: Vector2, size: float, tint: Color) -> void:
	canvas.draw_rect(Rect2(pos - Vector2(size, 1), Vector2(size * 2, 2)), tint)
	canvas.draw_rect(Rect2(pos - Vector2(1, size), Vector2(2, size * 2)), tint)
	canvas.draw_rect(Rect2(pos - Vector2(2, 2), Vector2(4, 4)), Color(CREAM, tint.a))


# The outer edge stays at the damage radius. An ember runs down the leading
# edge and carries through to the trailing stroke as the blade disappears.
static func draw_slash(canvas: CanvasItem, direction: Vector2, radius: float, half_angle: float,
		time: float, tint: Color, reverse: bool = false) -> void:
	if radius <= 0 or half_angle <= 0:
		return
	var t := clampf(time, 0.0, 1.0)
	var fade := 1.0 - smoothstep(0.54, 1.0, t)
	if fade <= 0.0:
		return
	var sweep := half_angle * (1.0 if reverse else -1.0)
	var start := direction.angle() + sweep
	var peak := 0.25 + 0.75 * sin(t * PI * 0.5)
	var arc_length := -2.0 * sweep
	var steps := 48 if half_angle > 2 else 20
	var from := Vector2.from_angle(start) * radius
	var inner := from * 0.98
	var hot_edge := from * 0.99
	var spine := PackedVector2Array([from])
	if half_angle >= PI:
		canvas.draw_circle(Vector2.ZERO, radius, Color(tint, 0.1 * fade))
	for i in range(1, steps + 1):
		var p := float(i) / steps
		var to := Vector2.from_angle(start + arc_length * p) * radius
		var weight := sqrt(maxf(0.0, sin(p * PI)))
		var flare := maxf(0.0, 1.0 - absf(p - peak) * 3.0)
		var thickness := weight * (0.08 + flare * 0.21)
		var next_inner := to * (0.98 - thickness)
		var next_hot_edge := to * (0.99 - thickness * 0.46)
		if half_angle < PI:
			canvas.draw_colored_polygon(PackedVector2Array([Vector2.ZERO, from, to]), Color(tint, 0.12 * fade))
		canvas.draw_colored_polygon(PackedVector2Array([from, to, next_inner, inner]), Color(tint, 0.9 * fade))
		canvas.draw_colored_polygon(PackedVector2Array([from, to, next_hot_edge, hot_edge]), Color(CREAM, (0.22 + flare * 0.35) * fade))
		spine.append(to)
		inner = next_inner
		hot_edge = next_hot_edge
		from = to
	canvas.draw_polyline(spine, Color(CREAM, fade), 4)
	canvas.draw_arc(Vector2.ZERO, radius * 0.79, start + arc_length * (peak - 0.24), start + arc_length * peak, 20, Color(CREAM, 0.88 * fade), 3)
	for i in (16 if half_angle > 2 else 7):
		var p := fposmod(0.17 + 0.618 * i, 1.0)
		var axis := Vector2.from_angle(start + arc_length * p)
		var tip := axis * radius * (0.57 + 0.47 * t + 0.15 * sin(i * 7.0))
		canvas.draw_colored_polygon(PackedVector2Array([
			tip - axis * (18.0 + 8.0 * cos(i)), tip, tip + axis.orthogonal() * 4
		]), Color(CREAM, fade))
		var fleck := (tip + axis.orthogonal() * 7.0).round()
		canvas.draw_rect(Rect2(fleck, Vector2(3, 3)), Color(tint, fade))
	spark(canvas, Vector2.from_angle(start + arc_length * peak) * radius, 14, Color(CREAM, fade))


static func draw_bull_wake(canvas: CanvasItem, direction: Vector2, time: float, scale: float) -> void:
	var tint := EMBER if scale > 1.0 else GOLD
	var foot := Vector2(0, 24) * scale
	for i in 3:
		var half_width := (40.0 - 4.0 * i) * scale
		canvas.draw_rect(Rect2(foot - Vector2(half_width, 5 + i * 3), Vector2(half_width * 2, 10 + i * 6)), Color("211b2926"))
	var angle := direction.angle()
	canvas.draw_set_transform(Vector2.ZERO, angle, Vector2.ONE * scale)
	for lane in [-1, 1]:
		var outer := 17.0 + 2.0 * sin(time * 19 + lane)
		canvas.draw_colored_polygon(PackedVector2Array([
			Vector2(-4, lane * 8), Vector2(-86, lane * outer), Vector2(-12, lane * (outer + 5)),
		]), Color(tint, 0.70))
		canvas.draw_line(Vector2(-20, lane * outer), Vector2(-68, lane * outer), Color(CREAM, 0.9), 3)
		for i in 4:
			var p := fposmod(time * 4.0 + i * 0.25 + lane * 0.12, 1.0)
			var pos := Vector2(-21 - p * 84, lane * (outer + p * (9.0 + i * 3)))
			canvas.draw_rect(Rect2(pos.round(), Vector2(12 - 8 * p, 3)), Color(tint, 1 - p))
	canvas.draw_set_transform(Vector2.ZERO)


static func draw_stream_glints(canvas: CanvasItem, length: float, width: float, time: float, accent: Color) -> void:
	var count := clampi(ceili(length / 30.0), 2, 12)
	for i in count:
		var p := fposmod(time * 1.8 + float(i) / count, 1.0)
		var x := floorf(length * p)
		var y := floorf(sin(p * 11.0 + i) * width * 0.35)
		var span := minf(length - x, 5.0 + (i % 4) * 3.0)
		canvas.draw_rect(Rect2(x, y, span, 3), Color(CREAM if i % 2 == 1 else accent, 0.86))
		canvas.draw_rect(Rect2(x, -y * 1.5, minf(4, span), 4), Color(accent, 0.94))

