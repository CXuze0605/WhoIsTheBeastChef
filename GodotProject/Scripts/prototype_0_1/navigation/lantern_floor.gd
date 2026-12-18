extends Node2D

# Only floor inlays and light. Entrance markers use the actual spawn coordinates.
const INLAY := preload("res://Assets/Ember/inlay.png")
const WOOD := preload("res://Assets/Ember/boards.png")
const COURT := preload("res://Assets/Ember/outer.png")
const WALL := preload("res://Assets/Ember/wall.png")
const GATE := preload("res://Assets/Ember/gate.png")
const LAMP := preload("res://Assets/Ember/lantern.png")
const GLOW := preload("res://Assets/Ember/glow.png")
var bounds: Rect2
var doors: Array[Vector2] = []

func install(scene: Node, area: Rect2) -> void:
	bounds = area
	z_index = -9
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	name = "LanternFloor"
	var points := scene.get_node_or_null("SpawnPoints")
	if points:
		for marker in points.get_children():
			if marker is Marker2D:
				doors.append(marker.global_position)
	scene.add_child(self)
	var air := Motes.new()
	air.position = bounds.get_center()
	add_child(air)


# Ambient sparks remain on the floor layer, below every interactive sprite.
class Motes extends Node2D:
	var time := 0.0
	func _process(delta: float) -> void:
		var old := int(time * 18)
		time += delta
		if old != int(time * 18):
			queue_redraw()

	func _draw() -> void:
		for i in 56:
			var t := fmod(time * (0.13 + 0.013 * (i % 6)) + i * 0.618, 1.0)
			var pos := Vector2(i * 337 % 1560 - 780, i * 523 % 924 - 400)
			pos += Vector2(25 * sin(t * TAU + i), -t * 165)
			var side := 2 + i % 3
			draw_rect(Rect2(pos.round(), Vector2(side, side)), Color(1,0.74,0.34,0.55*sin(t*PI)))


func _draw() -> void:
	var center := bounds.get_center() + Vector2(0, -58)
	var mat := Rect2(center - Vector2(768, 432), Vector2(1536, 864))
	draw_rect(bounds.grow(500), Color("130e1c"))
	draw_set_transform(bounds.position, 0, Vector2(2, 2))
	draw_texture_rect(WOOD, Rect2(Vector2.ZERO, bounds.size / 2.0), true)
	draw_set_transform(Vector2.ZERO)
	draw_texture_rect(COURT, bounds, false, Color(1,1,1,0.83))
	# The lighter floorboards around the central ring also mark the training area.
	for margin in [76, 104, 374]:
		draw_rect(bounds.grow(-margin), Color("28182577"), false, 12)
		draw_rect(bounds.grow(-margin), Color("99523388"), false, 3)
	for gap in [120, 144, 490]:
		draw_rect(mat.grow(gap), Color("231727"), false, 16)
		draw_rect(mat.grow(gap), Color("975338"), false, 4)
	for x in [bounds.position.x, bounds.end.x]:
		for y in [bounds.position.y, bounds.end.y]:
			_pool(Vector2(x,y), 1260, Color("0d101cdb"))
	for x in range(0, int(bounds.size.x), 128):
		for s in [-1, 1]:
			draw_texture_rect(WALL, Rect2(bounds.get_center().x - bounds.size.x/2+x, bounds.get_center().y+s*(bounds.size.y/2-42)-44,128,88),false)
	for y in range(0, int(bounds.size.y), 128):
		for s in [-1, 1]:
			draw_set_transform(Vector2(bounds.get_center().x+s*(bounds.size.x/2-42),bounds.position.y+y),PI/2)
			draw_texture_rect(WALL, Rect2(-1,-44,130,88),false)
	draw_set_transform(Vector2.ZERO)
	for location in doors:
		var offset := location - bounds.get_center()
		var vertical := absf(offset.y / bounds.size.y) > absf(offset.x / bounds.size.x)
		var angle := (0.0 if offset.y < 0 else PI) if vertical else (PI/2 if offset.x > 0 else -PI/2)
		draw_set_transform(location,angle)
		draw_texture_rect(GATE,Rect2(-104,-100,208,104),false)
		for i in [-1,1]:
			_lantern(Vector2(i*130, -32))
		draw_set_transform(Vector2.ZERO)
	# Directional sparring seals along the open lanes.
	for side in [-1,1]:
		for n in [-1,0,1]:
			var seal := bounds.get_center()+Vector2(side*1260,n*800)
			_stamp(seal)
			_pool(seal, 980, Color("e673252c"))
		_stamp(bounds.get_center()+Vector2(0,side*1160))
	draw_rect(mat.grow(14), Color("170e1c7a"))
	draw_rect(mat.grow(6), Color("140f1b"))
	draw_texture_rect(INLAY, mat, false, Color("d7cec4"))
	for x in [mat.position.x,mat.end.x]:
		for y in [mat.position.y,mat.end.y]:
			_lantern(Vector2(x,y) + (center-Vector2(x,y)).sign()*Vector2(56,54))
	for s in [-1,1]:
		_pool(center+Vector2(s*410,0),870,Color("e4954524"))


func _pool(p: Vector2, size: float, tint: Color) -> void:
	draw_texture_rect(GLOW, Rect2(p-Vector2.ONE*size/2,Vector2.ONE*size),false,tint)


func _lantern(p: Vector2) -> void:
	_pool(p, 560, Color("ff822760"))
	draw_texture_rect(LAMP, Rect2(p-Vector2(36,52),Vector2(72,104)),false)
	_pool(p, 210, Color("ff8b3229"))


func _stamp(p: Vector2) -> void:
	for radius in [126, 135, 160]:
		draw_arc(p,radius,0,TAU,48,Color("99553888"),4)
	for i in 8:
		draw_set_transform(p,TAU*i/8)
		draw_rect(Rect2(-28,143,56,8),Color("c2864a66"))
		draw_rect(Rect2(-26,56,52,12),Color("99553888"))
		draw_rect(Rect2(-26,78,22,12),Color("99553888"))
		draw_rect(Rect2(4,78,22,12),Color("99553888"))
		draw_rect(Rect2(-26,100,52,12),Color("99553888"))
	draw_set_transform(Vector2.ZERO)
