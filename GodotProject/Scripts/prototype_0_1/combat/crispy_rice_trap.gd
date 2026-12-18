class_name CrispyRiceTrap
extends Node2D

var config: PrototypeCombatConfig
var owner_player: PrototypePlayer
var arm_left: float = 0.5
var owner_has_left: bool = false
var triggered: bool = false


func setup(origin: Vector2, source_player: PrototypePlayer, combat_config: PrototypeCombatConfig) -> void:
	global_position = origin
	owner_player = source_player
	config = combat_config
	arm_left = combat_config.crispy_trap_arm_time


func _ready() -> void:
	add_to_group("crispy_rice_trap")
	z_index = 4
	queue_redraw()


func _draw() -> void:
	var radius := config.crispy_trap_radius if config != null else 34.0
	draw_circle(Vector2.ZERO, radius, Color("50201f38"))
	var hot := arm_left <= 0.0
	var tint := CombatArtCatalog.EMBER if hot else CombatArtCatalog.GOLD
	draw_arc(Vector2.ZERO, radius, 0, TAU, 36, Color(tint, 0.73), 2)
	for i in 10:
		var angle := i * 2.4
		var p := Vector2.from_angle(angle) * radius * (0.26 + (i % 3) * 0.2)
		draw_set_transform(p.round(), angle * 2.0)
		draw_rect(Rect2(-6, -5, 12, 10), CombatArtCatalog.INK)
		draw_rect(Rect2(-4, -3, 8, 6), Color("bf5927"))
		draw_rect(Rect2(-4, -3, 8, 3), CombatArtCatalog.GOLD)
		draw_rect(Rect2(0, -3, 2, 2), CombatArtCatalog.CREAM)
	draw_set_transform(Vector2.ZERO)
	if hot:
		CombatArtCatalog.spark(self, Vector2.ZERO, 8, CombatArtCatalog.CREAM)


func _physics_process(delta: float) -> void:
	if triggered or config == null:
		return
	if arm_left > 0.0:
		queue_redraw()
	arm_left = maxf(0.0, arm_left - delta)
	if owner_player != null and is_instance_valid(owner_player):
		if global_position.distance_to(owner_player.global_position) > config.crispy_trap_radius + 12.0:
			owner_has_left = true
	if arm_left > 0.0:
		return
	for node in get_tree().get_nodes_in_group("damageable"):
		if not is_instance_valid(node) or not node.has_method("receive_combat_hit") or not node.has_method("get_combat_faction"):
			continue
		if node == owner_player and not owner_has_left:
			continue
		if global_position.distance_to(node.global_position) > config.crispy_trap_radius:
			continue
		var direction := global_position.direction_to(node.global_position)
		if direction.is_zero_approx():
			direction = Vector2.UP
		if node.receive_combat_hit(config.crispy_trap_damage, CombatRules.Faction.PLAYER, direction, 44.0, true, 48.0):
			triggered = true
			queue_free()
			return
