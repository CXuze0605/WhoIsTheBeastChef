class_name HeavyTasteEnemy
extends BasicTasteEnemy

const ShoulderStrike := preload("res://Scripts/prototype_0_1/enemy/shoulder_strike.gd")
var _strike: ShoulderStrike
var _walking_material: Material
var _striking_material: ShaderMaterial


func setup(enemy_config: PrototypeWaveConfig, player_target: PrototypePlayer, nav: KitchenNavigationGrid) -> void:
	super.setup(enemy_config, player_target, nav)
	enemy_title = "重型味真族"
	enemy_color = Color("7b2f4b")
	enemy_visual_size = Vector2(82.0, 92.0)
	enemy_collision_radius = 23.0
	max_health_value = config.heavy_max_health
	move_speed_value = config.heavy_move_speed
	attack_distance_value = config.heavy_attack_distance
	attack_range_value = config.heavy_attack_range
	attack_width_value = config.heavy_attack_width
	windup_time_value = config.heavy_windup_time
	attack_active_time_value = config.heavy_attack_active_time
	recovery_time_value = config.heavy_recovery_time
	attack_damage_value = config.heavy_attack_damage
	player_knockback_value = config.heavy_player_knockback
	attack_cooldown_value = config.heavy_attack_cooldown
	hit_stun_time_value = config.heavy_hit_stun_time
	stagger_threshold = config.heavy_stagger_threshold
	knockback_multiplier = config.heavy_knockback_multiplier
	current_health = max_health_value


func _ready() -> void:
	super._ready()
	PrototypeArtCatalog.apply_to(placeholder, &"heavy_taste_enemy")
	# The wider side of the cap and the face point left in the source sheet.
	_setup_walk_animation(&"heavy_taste_enemy_walk_sheet", 6.0, false)
	placeholder.art_sprite.scale = Vector2.ONE * LEGACY_WALK_DISPLAY_SCALE
	placeholder.art_sprite.position = Vector2(0, -46)
	Motion.light(placeholder.art_sprite, &"heavy")
	_walking_material = placeholder.art_sprite.material
	_striking_material = _walking_material.duplicate() as ShaderMaterial
	_striking_material.set_shader_parameter("raised_arm", true)
	_strike = ShoulderStrike.new()
	_strike.name = "ShoulderStrike"
	_strike.hide()
	add_child(_strike)
	add_to_group("heavy_taste_enemy")


func _refresh_visual() -> void:
	super._refresh_visual()
	if _strike == null:
		return
	var body := placeholder.art_sprite
	body.modulate = Color("ffadad") if hit_flash_left > 0.0 else Color.WHITE
	if state not in [State.WINDUP, State.ATTACK, State.RECOVERY]:
		_clear_strike()
		return
	if absf(locked_attack_direction.x) > 0.01:
		walk_animator.last_faces_right = locked_attack_direction.x > 0.0
		body.flip_h = walk_animator.last_faces_right
	# Wind-up and impact use the very same timers as the damage check. The
	# graphic comes forward but the collision root and warning stay planted.
	var load_up := -_swing_pull() if state == State.WINDUP else 0.0
	var impact := -1.0
	var thrust := 0.0
	if state == State.ATTACK:
		impact = 1.0 - clampf(state_time_left * _get_attack_speed_multiplier() / maxf(0.001, attack_active_time_value), 0.0, 1.0)
		thrust = 1.0 - impact * 0.23
	elif state == State.RECOVERY:
		thrust = 0.77 * smoothstep(0.12, 1.0, _swing_pull())
	var facing := 1.0 if body.flip_h else -1.0
	var lean := (thrust * 0.49 - load_up * 0.29) * (0.45 + 0.55 * absf(locked_attack_direction.x))
	body.rotation = lean * facing
	var crouch := 11.0 * load_up + 5.0 * thrust
	var travel := locked_attack_direction * Vector2(26, 7) * (thrust - load_up * 0.6)
	placeholder.position = (travel + Vector2(lean * facing * 27.0, crouch)).round()
	var shoulder := placeholder.position + body.transform * Vector2(-11.0 * facing, -8.0)
	_strike.pose(shoulder, locked_attack_direction, facing, load_up, thrust, impact)
	body.material = _striking_material if _strike.visible else _walking_material


func _clear_strike() -> void:
	_strike.hide()
	placeholder.art_sprite.material = _walking_material
	placeholder.art_sprite.rotation = 0.0


func disable_for_failed_wave() -> void:
	super.disable_for_failed_wave()
	if _strike != null:
		_clear_strike()
		placeholder.position = Vector2.ZERO


func get_trap_taste_time_multiplier() -> float:
	return config.heavy_taste_time_multiplier


func is_special_enemy() -> bool:
	return true


func get_enemy_archetype_key() -> StringName:
	return &"heavy"
