class_name BigBoneProjectile
extends Node2D

var direction := Vector2.RIGHT
var config: PrototypeCombatConfig
var traveled: float = 0.0
var completion_callback: Callable
var finished: bool = false


func setup(origin: Vector2, attack_direction: Vector2, combat_config: PrototypeCombatConfig, callback: Callable) -> void:
	global_position = origin
	direction = attack_direction.normalized() if not attack_direction.is_zero_approx() else Vector2.RIGHT
	config = combat_config
	completion_callback = callback


func _ready() -> void:
	add_to_group("big_bone_projectile")
	z_index = 16
	rotation = direction.angle()


func _draw() -> void:
	CombatArtCatalog.draw_trail(self, CombatArtCatalog.GOLD, 18)
	draw_set_transform(Vector2.ZERO, traveled * 0.019)
	var ink := CombatArtCatalog.INK
	var ivory := CombatArtCatalog.CREAM
	draw_rect(Rect2(-24, -7, 48, 14), ink)
	for x in [-30, 16]:
		draw_rect(Rect2(x, -12, 14, 24), ink)
		draw_rect(Rect2(x - 2, -9, 18, 8), ink)
		draw_rect(Rect2(x - 2, 1, 18, 8), ink)
		draw_rect(Rect2(x + 2, -10, 10, 20), ivory)
		draw_rect(Rect2(x, -8, 14, 6), ivory)
		draw_rect(Rect2(x, 2, 14, 6), ivory)
		draw_rect(Rect2(x + 2, 6, 10, 4), Color("d89a68"))
	draw_rect(Rect2(-22, -5, 44, 10), ivory)
	draw_rect(Rect2(-18, 2, 36, 3), Color("d89a68"))
	draw_rect(Rect2(-8, -6, 16, 12), Color("a83732"))
	draw_rect(Rect2(-7, -5, 13, 5), Color("f1633e"))
	draw_rect(Rect2(-2, -6, 4, 12), CombatArtCatalog.GOLD)


func _physics_process(delta: float) -> void:
	queue_redraw()
	var step := direction * config.big_bone_speed * delta
	global_position += step
	traveled += step.length()
	if _hit_first_target() or traveled >= config.big_bone_distance or not config.combat_bounds.has_point(global_position):
		_finish()


func _hit_first_target() -> bool:
	var closest: Node2D
	var closest_distance := INF
	for target in get_tree().get_nodes_in_group("damageable"):
		if not is_instance_valid(target) or not target.has_method("get_combat_faction") or not target.has_method("receive_combat_hit"):
			continue
		if target.get_combat_faction() != CombatRules.Faction.ENEMY:
			continue
		var distance := global_position.distance_to(target.global_position)
		if distance <= config.big_bone_hit_radius and distance < closest_distance:
			closest = target
			closest_distance = distance
	if closest == null:
		return false
	closest.receive_combat_hit(config.big_bone_damage, CombatRules.Faction.PLAYER, direction, config.tomahawk_knockback, false, config.big_bone_stagger_power)
	return true


func _finish() -> void:
	if finished:
		return
	finished = true
	if completion_callback.is_valid():
		completion_callback.call()
	queue_free()
