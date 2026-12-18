class_name WaveWarningUI
extends CanvasLayer

const Hearth := preload("res://Scripts/prototype_0_1/ui/hearth_hud.gd")
var wave_info: Label

var manager: PrototypeWaveManager
var center_label: Label
var edge_label: Label


func _ready() -> void:
	layer = 8
	manager = get_tree().get_first_node_in_group("prototype_wave_manager") as PrototypeWaveManager
	_build_ui()


func _process(_delta: float) -> void:
	if manager == null:
		manager = get_tree().get_first_node_in_group("prototype_wave_manager") as PrototypeWaveManager
		return
	center_label.visible = manager.phase == PrototypeWaveManager.Phase.GLOBAL_WARNING
	edge_label.visible = manager.phase == PrototypeWaveManager.Phase.LOCAL_WARNING
	wave_info.visible = manager.phase in [PrototypeWaveManager.Phase.SPAWNING, PrototypeWaveManager.Phase.WAVE_ACTIVE]
	if wave_info.visible:
		wave_info.text = "第 %d / %d 波   ·   场上 %d" % [manager.current_wave, manager.config.run_total_waves, manager.active_enemy_count]
	if edge_label.visible:
		edge_label.text = "下一批将从%s进入" % manager.current_edge_label
	if center_label.visible or edge_label.visible:
		var pulse := 0.9 + sin(Time.get_ticks_msec() * 0.012) * 0.1
		center_label.modulate.a = pulse
		edge_label.modulate.a = pulse


func _build_ui() -> void:
	center_label = _banner("味真族正在逼近！", 24, Hearth.RED, Color("692437"))
	edge_label = _banner("", 20, Hearth.AMBER, Color("632d32"))
	wave_info = _banner("", 17, Hearth.BRASS, Hearth.PLUM)


func _banner(copy: String, font_size: int, rim: Color, base: Color) -> Label:
	var label := Hearth.badge(self, copy, Hearth.CREAM, font_size)
	label.add_theme_stylebox_override("normal", Hearth.frame(rim, base))
	Hearth.center_top(label, 18, 240, 46)
	label.visible = false
	return label
