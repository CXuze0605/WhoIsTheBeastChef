class_name MustardTargetMarker
extends Node2D

var source_id: String


func setup(id: String) -> void:
	source_id = id
	position = Vector2(0.0, -64.0)


func _ready() -> void:
	add_to_group("mustard_target_marker")
	z_index = 30
	queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(-13, -13, 26, 26), CombatArtCatalog.INK)
	draw_rect(Rect2(-11, -11, 22, 22), Color("f9ce51"))
	draw_texture_rect(CombatArtCatalog.get_texture(&"greens_leaf"), Rect2(-12, -12, 24, 24), false)
	draw_colored_polygon(PackedVector2Array([Vector2(-6, 13), Vector2(0, 19), Vector2(6, 13)]), CombatArtCatalog.INK)
