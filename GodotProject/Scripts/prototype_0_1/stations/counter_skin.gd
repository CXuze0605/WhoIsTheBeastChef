extends Node2D

# Keep the existing art-fit collision calculation independent of the visible skin.
# Artwork coordinates below are in world space, relative to the interaction point.
const SKINS := {
	&"ingredient_cabinet": preload("res://Assets/Ember/cabinet.png"),
	&"prep_counter": preload("res://Assets/Ember/board.png"),
	&"marinating_bowl": preload("res://Assets/Ember/brine.png"),
	&"stove_station_double": preload("res://Assets/Ember/stove.png"),
	&"washing_station": preload("res://Assets/Ember/sink.png"),
	&"clean_plate_stack": preload("res://Assets/Ember/china.png"),
	&"soup_pot": preload("res://Assets/Ember/rack.png"),
	&"trash_bin": preload("res://Assets/Ember/bin.png")
}
const VESSELS := [
	preload("res://Assets/Ember/wok.png"),
	preload("res://Assets/Ember/pan.png"),
	preload("res://Assets/Ember/pot.png")
]
const PLATE := preload("res://Assets/Ember/plate.png")
const GLOW := preload("res://Assets/Ember/glow.png")
const GOLD := Color("ffda71")
const DARK := Color("231426")
var station: Interactable
var player: PrototypePlayer
var caption: Label
var skin: Texture2D
var tick := 0.0
var focused := false
var frame := 0
var cutting := false
var stir_cel := -1
var ring_home := Vector2.ZERO
const Sequence := preload("res://Scripts/prototype_0_1/player/chef_sequence.gd")

func setup(host: Interactable) -> void:
	station = host
	skin = SKINS[host.prototype_art_key]
	name = "CounterSkin"
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	host.add_child(self)
	if host is WokStation:
		ring_home = host.circular_indicator.position
	host.placeholder.hide()
	for child in host.get_children():
		if child is CookwareItem:
			child.placeholder.hide()
	caption = Label.new()
	caption.name = "Equipment"
	caption.mouse_filter = Control.MOUSE_FILTER_IGNORE
	caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	caption.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	caption.size = Vector2(220, 30)
	caption.position = Vector2(-110, 40)
	caption.add_theme_font_size_override("font_size", 19)
	caption.add_theme_color_override("font_color", Color("fff1bf"))
	caption.add_theme_color_override("font_outline_color", DARK)
	caption.add_theme_constant_override("outline_size", 6)
	caption.hide()
	caption.z_index = 12
	add_child(caption)


func _process(delta: float) -> void:
	if not is_instance_valid(player):
		player = get_tree().get_first_node_in_group("player_target") as PrototypePlayer
	tick += delta
	var next := int(tick * 12)
	var selected := player != null and player.current_target == station
	if station is WokStation and station.circular_indicator.visible and is_instance_valid(player):
		var relative := to_local(player.global_position)
		var obscured := absf(relative.x) < 62 and relative.y < -24 and relative.y > -153
		var clear_side := -82 if relative.x > 0 else 82
		station.circular_indicator.position = Vector2(clear_side, -78) if obscured else ring_home
	var chop: bool = (station is CuttingBoard and station.hold_progress.active
		and station.hold_progress.elapsed >= Sequence.READY_TIME * 0.5)
	var stir := Sequence.stir_frame(station.hold_progress) if station is WokStation and station.stirring_active else -1
	if next == frame and selected == focused and cutting == chop and stir_cel == stir:
		return
	frame = next
	focused = selected
	cutting = chop
	stir_cel = stir
	caption.visible = focused and player.active_interactable != station
	if focused:
		caption.text = _equipment_name()
		# When approached from below, keep the name clear of the chef.
		caption.position.y = -94 if player.global_position.y > station.global_position.y + 22 else 42
		if caption.position.y < 0 and station is WokStation and station.circular_indicator.visible:
			caption.position.y = -68
	queue_redraw()


func _equipment_name() -> String:
	if station is WokStation:
		var pan := station.cookware_item as CookwareItem
		if pan == null:
			return "空灶"
		var dish := station.get_freshness_content_data() as ItemData
		if dish:
			return dish.display_name
		if pan is SoupPotItem:
			return "汤锅 · 水 %d/2" % pan.water_units
		if pan.is_stuck():
			return pan.get_cookware_name() + " · 粘锅"
		return pan.get_cookware_name() + (" · 已上油" if pan.has_oil() else "")
	if station is CleanPlatePile:
		return "净盘 × %d" % station.available_plate_count
	if station is SinkStation:
		return "水池 · 脏盘 %d" % station.dirty_plate_count if station.dirty_plate_count else "水池"
	if station is CookwareRack:
		return "备用汤锅" if station.soup_pot != null else "空锅架"
	if station is CuttingBoard and not station.pending_outputs.is_empty():
		return "牛排 × %d" % station.pending_outputs.size()
	return station.display_title


func _draw() -> void:
	if skin == null:
		return
	var width := skin.get_width()
	var height := skin.get_height()
	var base := 32 if station is IngredientCabinet else 34
	var pos := Vector2(-width, base-height*2)
	var shadow := Rect2(-width-3, -15, width*2+10, base+24)
	draw_texture_rect(GLOW, Rect2(-135,-119,270,250), false, Color("ffd17e52") if focused else Color("fcb85327"))
	draw_rect(shadow, Color("0d0b1b4d"))
	draw_rect(shadow.grow(-5), Color("110d2077"))
	draw_texture_rect(skin, Rect2(pos,skin.get_size()*2),false)
	if station is CleanPlatePile:
		for i in mini(6, station.available_plate_count):
			draw_texture_rect(PLATE, Rect2(-26,-18-i*5,52,30),false)
	elif station is SinkStation:
		_water()
	elif station is WokStation:
		_stove()
	elif station is CookwareRack and is_instance_valid(station.soup_pot):
		draw_texture_rect(VESSELS[2],Rect2(-40,-53,80,64),false)
	elif cutting:
		# Hide the resting knife while the full-body chop cel carries it.
		draw_rect(Rect2(3,-32,29,23),Color("e39950"))
	if focused:
		for s in [-1,1]:
			var x: int = (width+6)*s
			for t in [-1,1]:
				var y: float = (pos.y-2 if t<0 else base+3)
				draw_line(Vector2(x,y),Vector2(x-s*13,y),GOLD,3)
				draw_line(Vector2(x,y),Vector2(x,y-t*12),GOLD,3)


func _water() -> void:
	var busy := station as SinkStation
	if busy.dirty_plate_count > 0:
		for i in mini(3,busy.dirty_plate_count):
			draw_texture_rect(PLATE,Rect2(-21,-19-i*4,42,24),false,Color("c79264"))
	if busy.active_wash_mode != SinkStation.WashMode.NONE:
		draw_rect(Rect2(1,-32,5,23),Color("a1f6ff"))
		for i in 7:
			var t := fmod(tick*2.3+i*0.34,1.0)
			draw_rect(Rect2(sin(i*4.5)*t*20,-6-sin(t*PI)*10,4,4),Color("ebfffb"))
	else:
		if frame%20 < 9:
			draw_rect(Rect2(2,-30+(frame%20)*2,3,5),Color("a9ffff"))


func _stove() -> void:
	var cooker := station as WokStation
	var pan := cooker.cookware_item
	if cooker.burner_on:
		draw_texture_rect(GLOW,Rect2(-92,-98,184,180),false,Color("ff5c1d99"))
		for i in 7:
			var h := 10 + roundi(10*(1+sin(i*2+frame*1.5)))
			var x := -27+i*8
			draw_rect(Rect2(x,12-h,7,h), Color("ff4e21"))
			draw_rect(Rect2(x+1,13-h*0.57,5,h*0.57),GOLD)
		draw_rect(Rect2(-9,13,10,3),Color("fff579"))
	if not is_instance_valid(pan):
		return
	var texture: Texture2D = VESSELS[pan.cookware_kind]
	var shake := roundf(4.0 * sin(TAU * stir_cel / 16.0)) if stir_cel >= 0 else 0.0
	var toss: float = Sequence.TOSS[stir_cel] if stir_cel >= 0 else 0.0
	var offset := Vector2(4 + shake, -22 - roundf(toss * 6))
	draw_texture_rect(texture,Rect2(offset-Vector2(40,32),Vector2(80,64)),false)
	var dish := cooker.get_freshness_content_data()
	if dish:
		var icon := PrototypeArtCatalog.item_texture(dish)
		if icon:
			draw_texture_rect(icon,Rect2(offset-Vector2(22 + shake,19 + roundf(14 * toss)),Vector2(36,30)),false)
	elif pan is SoupPotItem and pan.has_water:
		draw_rect(Rect2(-14,-36,28,9),Color("59b4cb"))
		draw_rect(Rect2(-8,-34,14,2),Color("c9faff"))
	elif (pan is WokItem or pan is PanItem) and pan.has_oil():
		draw_rect(Rect2(-10,-24,20,5),Color("efae37"))
	if cooker.burner_on and (dish or (pan is SoupPotItem and pan.has_water)):
		for i in 3:
			var t := fmod(tick*1.2+i*0.333,1.0)
			for j in 4:
				var p := Vector2(i*13-20+roundf(5*sin(t*6+j*0.8)),-36-roundf(t*36)-j*3)
				draw_rect(Rect2(p,Vector2(5,4)), Color(1,0.93,0.78,(1-t)*0.55))
