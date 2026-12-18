class_name QuickInventoryUI
extends CanvasLayer

const Hearth := preload("res://Scripts/prototype_0_1/ui/hearth_hud.gd")
const SLOT_SIZE := Vector2(90, 72)
const SLOT_GAP := 6
var slot_keys: Array[Label] = []
var empty_marks: Array[TextureRect] = []

@export var player_path: NodePath

var player: PrototypePlayer
var slot_panels: Array[PanelContainer] = []
var slot_labels: Array[Label] = []
var slot_icons: Array[TextureRect] = []
var slot_icon_styles: Array[StyleBoxFlat] = []
var selected_style: StyleBoxFlat
var normal_style: StyleBoxFlat
var armor_style: StyleBoxFlat
var selected_armor_style: StyleBoxFlat


func _ready() -> void:
	player = get_node(player_path) as PrototypePlayer
	selected_style = _make_slot_style(true)
	normal_style = _make_slot_style(false)
	armor_style = _make_armor_slot_style(false)
	selected_armor_style = _make_armor_slot_style(true)
	_build_ui()


func _process(_delta: float) -> void:
	if player == null:
		return
	var active_armor := player.get_active_crispy_rice()
	for slot_index in QuickInventory.SLOT_COUNT:
		var item := player.inventory.get_item(slot_index)
		_refresh_slot_content(slot_index, item)
		var selected := slot_index == player.inventory.selected_index
		var is_active_armor := item != null and item == active_armor
		var style := selected_style if selected else normal_style
		if is_active_armor:
			style = selected_armor_style if selected else armor_style
		var panel := slot_panels[slot_index]
		if panel.get_theme_stylebox("panel") != style:
			panel.add_theme_stylebox_override("panel", style)
			panel.position.y = -5.0 if selected else 0.0
			slot_keys[slot_index].modulate = Hearth.AMBER if selected else Color("cdb69f")
			empty_marks[slot_index].modulate = Hearth.AMBER if selected else Color("706173")
			slot_labels[slot_index].modulate = Hearth.AMBER if selected else Hearth.CREAM


func _build_ui() -> void:
	# Use offsets, so item names and stack counts never resize the entire bar.
	var width := SLOT_SIZE.x * QuickInventory.SLOT_COUNT + SLOT_GAP * (QuickInventory.SLOT_COUNT - 1)
	var bar := Control.new()
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bar)
	bar.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	bar.offset_left = -width * 0.5
	bar.offset_right = width * 0.5
	bar.offset_top = -SLOT_SIZE.y - 18
	bar.offset_bottom = -18
	for slot_index in QuickInventory.SLOT_COUNT:
		var panel := PanelContainer.new()
		panel.name = "Slot%d" % (slot_index + 1)
		panel.position = Vector2(slot_index * (SLOT_SIZE.x + SLOT_GAP), 0)
		panel.size = SLOT_SIZE
		panel.mouse_filter = Control.MOUSE_FILTER_PASS
		bar.add_child(panel)
		slot_panels.append(panel)
		var face := Control.new()
		face.mouse_filter = Control.MOUSE_FILTER_IGNORE
		panel.add_child(face)
		var key := Hearth.badge(face, str(slot_index + 1), Color.WHITE, 14)
		key.position = Vector2(1, 0)
		key.size = Vector2(16, 18)
		slot_keys.append(key)

		var mark := Hearth.icon("empty", Color.WHITE)
		mark.position = Vector2(29, 20)
		face.add_child(mark)
		empty_marks.append(mark)
		var icon_panel := PanelContainer.new()
		icon_panel.position = Vector2(17, 0)
		icon_panel.size = Vector2(48, 46)
		icon_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var icon_style := StyleBoxFlat.new()
		icon_style.bg_color = Color.TRANSPARENT
		icon_panel.add_theme_stylebox_override("panel", icon_style)
		face.add_child(icon_panel)
		slot_icon_styles.append(icon_style)
		var icon := TextureRect.new()
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		icon_panel.add_child(icon)
		slot_icons.append(icon)
		var label := Hearth.badge(face, "", Color.WHITE, 12)
		label.position = Vector2(0, 45)
		label.size = Vector2(82, 19)
		label.clip_text = true
		label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		slot_labels.append(label)


func _refresh_slot_content(slot_index: int, item: CarryableItem) -> void:
	var label := slot_labels[slot_index]
	var icon := slot_icons[slot_index]
	var icon_style := slot_icon_styles[slot_index]
	if item == null or not is_instance_valid(item) or item.data == null:
		icon.texture = null
		icon.modulate = Color.WHITE
		icon_style.bg_color = Color.TRANSPARENT
		empty_marks[slot_index].visible = true
		label.text = ""
		slot_panels[slot_index].tooltip_text = "空格 · 滚轮或数字键切换"
		return
	var texture := PrototypeArtCatalog.item_texture(item.data)
	icon.texture = texture
	icon.modulate = _get_freshness_modulate(item.data)
	empty_marks[slot_index].visible = false
	icon_style.bg_color = Color.TRANSPARENT if texture != null else ItemCatalog.get_item_color(item.data.item_type).darkened(0.42)
	var count_text := " ×%d" % item.data.stack_count if item.data.is_stackable else ""
	if item.data.is_reusable_resource_container():
		count_text = " %d/%d" % [item.data.remaining_portions, item.data.max_remaining_portions]
	var freshness_badge := ""
	if item.data.is_perishable() or item.data.item_type == ItemData.ItemType.ROTTEN_WASTE:
		freshness_badge = "  " + item.data.get_freshness_text()
	var footer := (count_text + freshness_badge).strip_edges()
	if item.data.item_type == ItemData.ItemType.PLATED_TOMAHAWK_STEAK and item.data.quality == ItemData.Quality.PERFECT:
		footer = "完美 · " + footer if not footer.is_empty() else "完美"
	if texture == null:
		footer = item.data.display_name + count_text + freshness_badge
	elif item.data.is_combat_dish and footer.is_empty():
		footer = "%d / %d" % [item.data.current_durability, item.data.max_durability]
	label.text = footer
	icon.get_parent().position.y = 9 if footer.is_empty() else 0
	slot_panels[slot_index].tooltip_text = item.get_debug_description()


func _get_freshness_modulate(data: ItemData) -> Color:
	if data == null:
		return Color.WHITE
	match data.get_freshness_state():
		ItemData.FreshnessState.STILL_FRESH:
			return Color("fff0a8")
		ItemData.FreshnessState.NEAR_EXPIRY:
			return Color("ffb45b")
		ItemData.FreshnessState.ROTTEN:
			return Color("8fa47a")
	return Color.WHITE


func _make_slot_style(selected: bool) -> StyleBoxFlat:
	var style := Hearth.frame(Hearth.AMBER if selected else Color("976d52"), Color("513033") if selected else Hearth.PLUM, 4, 4)
	style.set_border_width_all(3 if selected else 2)
	return style


func _make_armor_slot_style(selected: bool) -> StyleBoxFlat:
	var style := _make_slot_style(selected)
	style.bg_color = Color("234449")
	style.border_color = Hearth.AMBER if selected else Hearth.JADE
	return style
