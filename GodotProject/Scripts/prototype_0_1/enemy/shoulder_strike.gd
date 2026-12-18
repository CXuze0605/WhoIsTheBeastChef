extends Node2D

## Cel-shaded near arm for the heavyweight's side-on sheet. Drawn in the
## enemy's local coordinates so only the artwork follows the rotating torso.
const INK := Color("251828")
const SKIN := Color("ffc88a")
const SHADE := Color("d87c4b")
const BRASS := Color("ffb84d")
const CREAM := Color("fff0b0")
var _root := Vector2.ZERO
var _hand := Vector2.ZERO
var _aim := Vector2.RIGHT
var _facing := 1.0
var _windup := 0.0
var _impact := -1.0


func pose(shoulder: Vector2, aim: Vector2, facing: float, windup: float, thrust: float, impact: float) -> void:
	_root = shoulder.round()
	_facing = facing
	_aim = aim
	_windup = windup
	_impact = impact
	var hanging := shoulder + Vector2(-facing * 4, 39)
	var ready := shoulder + Vector2(facing * 9, -18)
	var contact := Vector2(0, -52) + aim * Vector2(82, 48)
	if aim.y < 0.0:
		# Keep the rising fist on the far side of the head in north-facing
		# attacks so a raised forearm doesn't wipe out the face and cap.
		contact.x += facing * 39.0 * pow(-aim.y, 2.0)
	_hand = hanging.lerp(ready, windup).lerp(contact, thrust).round()
	visible = windup > 0.05 or thrust > 0.05
	queue_redraw()


func _draw() -> void:
	var elbow := _root.lerp(_hand, 0.51) + Vector2(-16 * _facing, 26) * _windup
	var arm := PackedVector2Array([_root, elbow.round(), _hand])
	for joint in [_root, elbow]:
		draw_circle(joint, 12.0, INK)
	draw_multiline(PackedVector2Array([_root, elbow, elbow, _hand]), INK, 23.0)
	for joint in [_root, elbow]:
		draw_circle(joint, 10.0, SHADE)
	draw_multiline(PackedVector2Array([_root, elbow, elbow, _hand]), SHADE, 19.0)
	arm[0].y -= 3.0
	arm[1].y -= 3.0
	draw_multiline(PackedVector2Array([arm[0], arm[1], arm[1], arm[2]]), SKIN, 13.0)
	draw_circle(arm[0], 7.0, SKIN)
	draw_circle(arm[1], 7.0, SKIN)
	var cuff := _hand.move_toward(elbow, 17.0)
	draw_set_transform(cuff.round(), (_hand - elbow).angle())
	draw_rect(Rect2(-6, -13, 12, 26), INK)
	draw_rect(Rect2(-4, -11, 8, 22), Color("a43533"))
	draw_rect(Rect2(-4, -11, 3, 22), BRASS)
	draw_set_transform(_hand, 0.0, Vector2(_facing, 1.0))
	draw_rect(Rect2(-11, -14, 21, 28), INK)
	draw_rect(Rect2(-14, -10, 28, 20), INK)
	draw_rect(Rect2(-9, -12, 17, 24), SHADE)
	draw_rect(Rect2(-12, -8, 24, 16), SKIN)
	draw_rect(Rect2(-8, -12, 16, 6), SKIN)
	draw_rect(Rect2(-8, -12, 13, 2), CREAM)
	for i in 3:
		draw_rect(Rect2(5, -5 + 5 * i, 7, 2), SHADE)
	draw_rect(Rect2(-10, -1, 11, 3), SHADE)
	draw_set_transform(Vector2.ZERO)
	if _impact < 0.0:
		return
	# The fan is tied to the hit window and ends with it. No independent timer.
	var strike := _hand + _aim * 10.0
	for i in 8:
		var direction := _aim.rotated((i - 3.5) * 0.72)
		var tip := strike + direction * ((19.0 if i % 2 == 0 else 28.0) + 12.0 * _impact)
		var base := strike + direction * (4.0 + _impact * 21.0)
		draw_line(base.round(), tip.round(), Color(BRASS, 1.0 - _impact), 4.0)
		draw_rect(Rect2(tip.round(), Vector2.ONE * 4.0), Color(CREAM, 1.0 - _impact * 0.6))
	for i in 6:
		var side := 1.0 if i % 2 == 0 else -1.0
		var dust := Vector2(side * (17 + i * 4 + 12 * _impact), 3.0 - sin(_impact * PI) * (i + 2))
		draw_rect(Rect2(dust.round(), Vector2(12, 6)), Color("edbc826f"))
