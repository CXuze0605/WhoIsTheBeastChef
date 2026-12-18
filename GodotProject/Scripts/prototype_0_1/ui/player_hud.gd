class_name PlayerHUD
extends CanvasLayer

const Hearth := preload("res://Scripts/prototype_0_1/ui/hearth_hud.gd")

@export var player_path: NodePath

var player: PrototypePlayer
var health_bar: ProgressBar
var health_label: Label
var shield_bar: ProgressBar
var shield_label: Label
var shield_status: Label
var stamina_row: HBoxContainer
var stamina_bar: ProgressBar
var stamina_label: Label
var stamina_status: Label
var armor_status: Label
var ghost_health_bar: ProgressBar
var ghost_health_value: float = 0.0
var ghost_health_target: float = 0.0
const GHOST_HEALTH_FOLLOW_SPEED := 25.0
var panel: PanelContainer
var danger_panel: PanelContainer
var danger_label: Label
var interaction_panel: PanelContainer
var interaction_title: Label
var interaction_label: Label
var flash_left: float = 0.0
var shield_flash_left: float = 0.0


func _ready() -> void:
	layer = 8
	player = get_node(player_path) as PrototypePlayer
	_build_ui()
	if player != null:
		player.health_changed.connect(_on_health_changed)
		player.shield_changed.connect(_on_shield_changed)
		player.stamina_changed.connect(_on_stamina_changed)
		player.shield_feedback.connect(_on_shield_feedback)
		_on_health_changed(player.current_health, player.prototype_max_health)
		_on_shield_changed(player.current_shield, player.prototype_max_shield)
		_on_stamina_changed(player.current_stamina, player.prototype_max_stamina)


func _process(delta: float) -> void:
	flash_left = maxf(0.0, flash_left - delta)
	shield_flash_left = maxf(0.0, shield_flash_left - delta)
	panel.modulate = Color("ff9b9b") if flash_left > 0.0 and int(flash_left * 20.0) % 2 == 0 else Color.WHITE
	if shield_bar != null:
		shield_bar.modulate = Color("ffffff") if shield_flash_left <= 0.0 or int(shield_flash_left * 24.0) % 2 == 0 else Color("66d9ff")
	if ghost_health_bar != null and ghost_health_value > ghost_health_target:
		ghost_health_value = maxf(ghost_health_target, ghost_health_value - GHOST_HEALTH_FOLLOW_SPEED * delta)
		ghost_health_bar.value = ghost_health_value
	_update_raging_bull_warning()
	_update_armor_status()
	_update_interaction_prompt()


func _on_health_changed(current: float, maximum: float) -> void:
	if health_bar == null:
		return
	var previous := health_bar.value
	health_bar.max_value = maxf(maximum, 1.0)
	health_bar.value = current
	if ghost_health_bar != null:
		ghost_health_bar.max_value = maxf(maximum, 1.0)
		if current < previous:
			ghost_health_target = current
			ghost_health_value = maxf(ghost_health_value, previous)
		else:
			ghost_health_value = current
			ghost_health_target = current
		ghost_health_bar.value = ghost_health_value
	health_label.text = "%d / %d" % [roundi(current), roundi(maximum)]
	if current < previous:
		flash_left = 0.28


func _on_shield_changed(current: float, maximum: float) -> void:
	if shield_bar == null:
		return
	var previous := shield_bar.value
	shield_bar.max_value = maxf(maximum, 1.0)
	shield_bar.value = current
	shield_label.text = "%d / %d" % [roundi(current), roundi(maximum)]
	if current >= maximum:
		shield_status.visible = false
	if current < previous:
		shield_flash_left = 0.32


func _on_shield_feedback(event_name: StringName) -> void:
	if shield_status == null:
		return
	shield_status.visible = event_name != &"full"
	match event_name:
		&"broken":
			shield_status.text = "◇ 护盾破碎"
			shield_status.add_theme_color_override("font_color", Color("ffb4a2"))
			shield_flash_left = 0.8
		&"regen_started":
			shield_status.text = "↻ 护盾恢复中"
			shield_status.add_theme_color_override("font_color", Color("90e0ef"))
		&"full":
			shield_status.text = "◆ 护盾充满"
			shield_status.add_theme_color_override("font_color", Color("caf0f8"))
		_:
			shield_status.text = "◇ 护盾受击"
			shield_status.add_theme_color_override("font_color", Color("ffd166"))


func _on_stamina_changed(current: float, maximum: float) -> void:
	if stamina_bar == null:
		return
	stamina_bar.max_value = maxf(maximum, 1.0)
	stamina_bar.value = current
	stamina_label.text = "%d / %d" % [roundi(current), roundi(maximum)]
	var should_show := current < maximum - 0.01 or (player != null and player.is_sprinting)
	stamina_row.visible = should_show
	stamina_status.visible = should_show
	if player != null and player.sprint_exhausted:
		stamina_status.text = "体力耗尽 · 松开疾跑键后可再次起跑"
		stamina_status.add_theme_color_override("font_color", Color("ffb86b"))
	elif player != null and player.is_sprinting:
		stamina_status.text = "疾跑中"
		stamina_status.add_theme_color_override("font_color", Color("ffe08a"))
	else:
		stamina_status.text = "体力恢复中"
		stamina_status.add_theme_color_override("font_color", Color("b8e986"))


func _make_bar(node_name: String, color: Color, overlay := false) -> ProgressBar:
	var bar := ProgressBar.new()
	bar.name = node_name
	bar.show_percentage = false
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	bar.custom_minimum_size = Vector2(136, 14)
	var fill := StyleBoxFlat.new()
	fill.bg_color = color
	fill.border_width_top = 3
	fill.border_width_bottom = 3
	fill.border_color = color.lerp(Hearth.CREAM, 0.35)
	bar.add_theme_stylebox_override("fill", fill)
	var track := StyleBoxFlat.new()
	track.bg_color = Color.TRANSPARENT if overlay else Hearth.INK
	bar.add_theme_stylebox_override("background", track)
	return bar


func _gauge_row(column: VBoxContainer, tile: String, pigment: Color) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	column.add_child(row)
	row.add_child(Hearth.icon(tile, pigment))
	return row


func _gauge_value(row: HBoxContainer, node_name: String, color: Color) -> Label:
	var value := Hearth.badge(row, "", color, 14)
	value.name = node_name
	value.custom_minimum_size = Vector2(70, 0)
	value.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	return value


func _build_ui() -> void:
	panel = PanelContainer.new()
	panel.name = "PlayerHealthPanel"
	panel.position = Vector2(20, 18)
	panel.add_theme_stylebox_override("panel", Hearth.frame())
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(panel)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 1)
	panel.add_child(column)
	var row := _gauge_row(column, "heart", Hearth.RED)
	var health_stack := Control.new()
	health_stack.name = "HealthBarStack"
	health_stack.custom_minimum_size = Vector2(136, 14)
	health_stack.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	health_stack.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(health_stack)
	ghost_health_bar = _make_bar("HealthGhostBar", Hearth.AMBER)
	health_stack.add_child(ghost_health_bar)
	health_bar = _make_bar("HealthBar", Hearth.RED, true)
	health_stack.add_child(health_bar)
	health_label = _gauge_value(row, "HealthValue", Hearth.CREAM)

	var shield_row := _gauge_row(column, "shield", Hearth.JADE)
	shield_bar = _make_bar("ShieldBar", Color("36ac9d"))
	shield_row.add_child(shield_bar)
	shield_label = _gauge_value(shield_row, "ShieldValue", Hearth.JADE)
	stamina_row = _gauge_row(column, "sprint", Hearth.AMBER)
	stamina_row.name = "StaminaRow"
	stamina_bar = _make_bar("StaminaBar", Color("efa932"))
	stamina_row.add_child(stamina_bar)
	stamina_label = _gauge_value(stamina_row, "StaminaValue", Hearth.AMBER)
	stamina_status = Hearth.badge(column, "", Hearth.AMBER, 12)
	stamina_status.name = "StaminaStatus"
	shield_status = Hearth.badge(column, "护盾充满", Hearth.JADE, 12)
	shield_status.name = "ShieldStatus"
	shield_status.visible = false
	armor_status = Hearth.badge(column, "", Hearth.AMBER, 12)
	armor_status.name = "CrispyRiceArmorStatus"
	armor_status.visible = false
	column.minimum_size_changed.connect(panel.reset_size)

	danger_panel = PanelContainer.new()
	danger_panel.name = "FriendlyFireDangerPanel"
	danger_panel.position = Vector2(20, 192)
	danger_panel.add_theme_stylebox_override("panel", Hearth.frame(Hearth.RED, Color("642337")))
	add_child(danger_panel)
	danger_label = Hearth.badge(danger_panel, "小心友伤！大型公牛正在接近", Hearth.CREAM, 16)
	danger_panel.visible = false

	var prompt_row := HBoxContainer.new()
	prompt_row.alignment = BoxContainer.ALIGNMENT_CENTER
	prompt_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(prompt_row)
	prompt_row.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	prompt_row.offset_top = -152
	prompt_row.offset_bottom = -106
	prompt_row.grow_vertical = Control.GROW_DIRECTION_BEGIN
	interaction_panel = PanelContainer.new()
	interaction_panel.name = "InteractionPromptPanel"
	prompt_row.add_child(interaction_panel)
	interaction_panel.add_theme_stylebox_override("panel", Hearth.frame(Hearth.AMBER, Hearth.INK, 9))
	interaction_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var actions := HBoxContainer.new()
	actions.add_theme_constant_override("separation", 12)
	interaction_panel.add_child(actions)
	interaction_title = Hearth.badge(actions, "", Hearth.INK, 16)
	interaction_title.add_theme_stylebox_override("normal", Hearth.frame(Hearth.AMBER, Hearth.AMBER, 9, 3))
	interaction_title.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	interaction_label = Hearth.badge(actions, "", Hearth.CREAM, 16)
	interaction_label.name = "InteractionPrompt"
	interaction_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	interaction_panel.visible = false


func _update_interaction_prompt() -> void:
	if interaction_panel == null or interaction_label == null or player == null:
		return
	var target := player.current_target
	var visible_target := is_instance_valid(target) and target.can_interact(player)
	interaction_panel.visible = visible_target
	if visible_target:
		var prompt := player.get_interaction_prompt()
		var prefix := target.display_title + "："
		interaction_title.visible = prompt.begins_with(prefix)
		if target is WokStation and target.cookware_item != null:
			interaction_title.text = target.cookware_item.get_cookware_name()
		else:
			interaction_title.text = target.display_title
		var actions := prompt.trim_prefix(prefix)
		if actions != interaction_label.text:
			interaction_label.text = actions
			# Leave the right edge clear for the optional controls drawer.
			var font := interaction_label.get_theme_font("font")
			var font_size := interaction_label.get_theme_font_size("font_size")
			var measured := font.get_string_size(actions, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size)
			interaction_label.custom_minimum_size.x = minf(424.0, ceilf(measured.x) + 8.0)


func _update_raging_bull_warning() -> void:
	if danger_panel == null or player == null:
		return
	var danger_nearby := false
	for node in get_tree().get_nodes_in_group("raging_bull"):
		var bull := node as RagingBull
		if bull != null and bull.config != null and bull.global_position.distance_to(player.global_position) <= bull.config.raging_bull_warning_distance:
			danger_nearby = true
			break
	danger_panel.visible = danger_nearby
	if danger_nearby:
		danger_panel.modulate.a = 0.72 + sin(Time.get_ticks_msec() * 0.018) * 0.28


func _update_armor_status() -> void:
	if armor_status == null or player == null:
		return
	var armor := player.get_active_crispy_rice()
	armor_status.visible = armor != null
	if armor == null:
		return
	armor_status.text = "▣ 锅巴生效：减伤 %d%% · %d/%d" % [
		roundi(armor.data.armor_reduction * 100.0),
		armor.data.current_durability,
		armor.data.max_durability,
	]
