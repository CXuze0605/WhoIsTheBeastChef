class_name StartGameUI
extends CanvasLayer

const Hearth := preload("res://Scripts/prototype_0_1/ui/hearth_hud.gd")
const ACTION_PANEL_POSITION := Vector2(490, 18)
const ACTION_PANEL_SIZE := Vector2(300, 52)

var manager: PrototypeWaveManager
var root_control: Control
var start_button: Button
var hint_label: Label


func _ready() -> void:
	layer = 40
	manager = get_tree().get_first_node_in_group("prototype_wave_manager") as PrototypeWaveManager
	_build_ui()


func _process(_delta: float) -> void:
	if manager == null:
		manager = get_tree().get_first_node_in_group("prototype_wave_manager") as PrototypeWaveManager
	root_control.visible = manager != null and (manager.player == null or not manager.player.modal_ui_open) and manager.phase in [
		PrototypeWaveManager.Phase.FREE_PREPARATION,
		PrototypeWaveManager.Phase.INTERMISSION,
	]
	if root_control.visible:
		var start_key := InputPrompt.action_text(&"start_service", "B")
		start_button.text = (
			"开始营业 [%s]" % start_key
			if manager.phase == PrototypeWaveManager.Phase.FREE_PREPARATION
			else "下一波 [%s]" % start_key
		)
		hint_label.text = "自由大厅" if manager.phase == PrototypeWaveManager.Phase.FREE_PREPARATION else "备战 %.0f 秒" % manager.preparation_left


func _on_start_pressed() -> void:
	if manager == null:
		return
	manager.start_service_early()


func _build_ui() -> void:
	root_control = Control.new()
	root_control.name = "StartGameRoot"
	root_control.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root_control)
	root_control.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var panel := PanelContainer.new()
	root_control.add_child(panel)
	Hearth.center_top(panel, int(ACTION_PANEL_POSITION.y), int(ACTION_PANEL_SIZE.x), int(ACTION_PANEL_SIZE.y))
	panel.mouse_filter = Control.MOUSE_FILTER_STOP
	panel.add_theme_stylebox_override("panel", Hearth.frame(Hearth.BRASS, Hearth.PLUM, 10, 8))
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 10)
	panel.add_child(row)
	row.add_child(Hearth.icon("lantern", Hearth.RED))
	hint_label = Hearth.badge(row, "自由大厅", Hearth.CREAM, 16)
	hint_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	start_button = Button.new()
	start_button.name = "StartGameButton"
	start_button.text = "开始营业"
	start_button.custom_minimum_size = Vector2(144, 36)
	start_button.add_theme_font_size_override("font_size", 17)
	start_button.add_theme_stylebox_override("normal", Hearth.frame(Color("ffd886"), Hearth.AMBER, 12, 3))
	start_button.add_theme_stylebox_override("hover", Hearth.frame(Hearth.CREAM, Color("ffdc87"), 12, 3))
	start_button.add_theme_stylebox_override("pressed", Hearth.frame(Hearth.AMBER, Color("de8c42"), 12, 3))
	for state in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		start_button.add_theme_color_override(state, Hearth.INK)
	start_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	start_button.pressed.connect(_on_start_pressed)
	row.add_child(start_button)
