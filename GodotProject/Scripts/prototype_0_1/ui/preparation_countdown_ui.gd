class_name PreparationCountdownUI
extends CanvasLayer

const Hearth := preload("res://Scripts/prototype_0_1/ui/hearth_hud.gd")

var manager: PrototypeWaveManager
var root_control: Control
var countdown_label: Label


func _ready() -> void:
	layer = 8
	manager = get_tree().get_first_node_in_group("prototype_wave_manager") as PrototypeWaveManager
	_build_ui()


func _process(_delta: float) -> void:
	if manager == null:
		manager = get_tree().get_first_node_in_group("prototype_wave_manager") as PrototypeWaveManager
	root_control.visible = manager != null and manager.phase == PrototypeWaveManager.Phase.PREPARATION
	if root_control.visible:
		countdown_label.text = "营业准备  %02d:%02d" % [floori(manager.preparation_left / 60.0), ceili(manager.preparation_left) % 60]


func _build_ui() -> void:
	root_control = Control.new()
	root_control.name = "PreparationCountdownRoot"
	root_control.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root_control)
	root_control.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var panel := PanelContainer.new()
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_theme_stylebox_override("panel", Hearth.frame())
	root_control.add_child(panel)
	Hearth.center_top(panel, 18, 264, 64)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 10)
	panel.add_child(row)
	row.add_child(Hearth.icon("lantern", Hearth.RED))
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 0)
	row.add_child(column)
	countdown_label = Hearth.badge(column, "营业准备  00:32", Hearth.AMBER, 21)
	countdown_label.name = "CountdownLabel"
	Hearth.badge(column, "倒计时结束后第一波味真族来袭", Hearth.CREAM, 13)
	root_control.visible = false
