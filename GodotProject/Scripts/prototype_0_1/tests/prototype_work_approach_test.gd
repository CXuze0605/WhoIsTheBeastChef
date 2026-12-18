extends SceneTree

const PRIMARY := &"interact_primary"
var chef: PrototypePlayer
var issues: Array[String] = []


func _initialize() -> void:
	call_deferred("_run")


func check(ok: bool, reason: String) -> void:
	if not ok:
		issues.append(reason)


func ticks(count: int) -> void:
	for i in count:
		await physics_frame


func place(station: ProcessingStation, offset: Vector2) -> void:
	chef.global_position = station.global_position + offset
	await ticks(2)
	check(chef.current_target == station, "%s: wrong starting target at %s" % [station.name, offset])


func key(down: bool) -> void:
	var event := InputEventAction.new()
	event.action = PRIMARY
	event.pressed = down
	if down:
		Input.action_press(PRIMARY)
	else:
		Input.action_release(PRIMARY)
	chef._unhandled_input(event)


func approach(station: ProcessingStation, offset: Vector2, row: int, action: StringName) -> void:
	await place(station, offset)
	var previous := chef.global_position
	var start := previous
	key(true)
	for i in 30:
		await physics_frame
		check(chef.current_target == station, "Target switched on the way to %s" % station.name)
		check(previous.distance_to(chef.global_position) <= 4.01, "Moved faster than walking")
		if chef.active_interactable != null:
			break
		check(not station.hold_progress.active and not chef.hold_progress_bar.visible, "Premature work")
		previous = chef.global_position
	check(chef.active_interactable == station, "Did not reach %s from %s" % [station.name, offset])
	check(chef.global_position.distance_to(start) > 1.0, "No approach")
	var goal := station.global_position + station.work_offset(row)
	check(chef.global_position.distance_to(goal) < 0.51, "%s: expected %s got %s" % [station.name, goal, chef.global_position])
	await ticks(9)
	var pose := chef.walk_animator.sequence
	check(pose.action == action and pose.direction == row, "%s: %s at row %s" % [station.name, pose.action, pose.direction])
	check(chef.global_position.distance_to(goal) < 0.51 and station.hold_progress.active, "Drift while working")
	key(false)
	check(chef.active_interactable == null and not station.hold_progress.active, "Release did not cancel")


func _run() -> void:
	change_scene_to_file("res://Scenes/prototype_0_1/main.tscn")
	await scene_changed
	await ticks(4)
	chef = current_scene.get_node("Kitchen/Player")
	var board := current_scene.get_node("Kitchen/CuttingBoard") as CuttingBoard
	var wok := current_scene.get_node("Kitchen/WokStation") as WokStation
	var stove := current_scene.get_node("Kitchen/StoveStation2") as WokStation
	var sink := current_scene.get_node("Kitchen/Sink") as SinkStation
	var brine := current_scene.get_node("Kitchen/MarinatingStation") as MarinatingStation
	var edge := Vector2(104, 0)

	await place(board, edge)
	var start := chef.global_position
	key(true)
	await ticks(4)
	key(false)
	check(chef.global_position == start, "Empty board pulled the player")
	chef.receive_item_data(ItemCatalog.create(ItemData.ItemType.RAW_BEEF_CHUNK))
	board.carry_interact(chef)
	for row in 8:
		await approach(board, Vector2.UP.rotated(-row * PI / 4) * 104, row, &"chop")
	check(board.pending_outputs.is_empty(), "Cancelled cuts produced food")

	for interrupt in ["release", "modal", "steer", "slot", "qte", "stun"]:
		await place(board, edge)
		key(true)
		await ticks(3)
		var stop := chef.global_position
		check(stop != start and not board.hold_progress.active, "Invalid pre-contact state")
		match interrupt:
			"release": key(false)
			"modal": chef.set_modal_ui_open(true)
			"steer": Input.action_press("move_right")
			"slot": chef.inventory.select(1)
			"qte": chef.set_action_qte_locked(true)
			"stun": chef.apply_action_stun(0.1)
		await ticks(16)
		check(chef.global_position.x >= stop.x and not board.hold_progress.active, "Walk continued after " + interrupt)
		Input.action_release("move_right")
		chef.set_modal_ui_open(false)
		chef.set_action_qte_locked(false)
		chef.inventory.select(0)
		key(false)

	# A thin wall between player and board should block all same-side approaches.
	var wall := StaticBody2D.new()
	var shape := CollisionShape2D.new()
	shape.shape = RectangleShape2D.new()
	shape.shape.size = Vector2(6, 260)
	wall.add_child(shape)
	current_scene.add_child(wall)
	wall.global_position = board.global_position + Vector2(81, 0)
	await place(board, edge)
	key(true)
	await ticks(20)
	check(chef.global_position == start and not board.hold_progress.active, "Worked through a wall")
	key(false)
	wall.queue_free()

	await place(wok, Vector2(-104, 10))
	wok.wok_item.add_oil()
	wok.wok_item.insert_greens(ItemCatalog.create(ItemData.ItemType.GREENS_LEAF))
	key(true)
	check(wok.burner_on and not wok.stirring_active, "Ignition should be instant")
	key(false)
	key(true)
	await ticks(3)
	wok.set_burner_on(false)
	await ticks(16)
	check(not wok.burner_on and not wok.stirring_active, "Stale intent reignited the stove")
	key(false)
	wok.set_burner_on(true)
	for row in 8:
		await approach(wok, Vector2.UP.rotated(-row * PI / 4) * 102, row, &"stir")
	wok.set_burner_on(false)

	var pan := stove.cookware_item as PanItem
	pan.add_oil()
	var rice := ItemCatalog.create(ItemData.ItemType.UNPLATED_WHITE_RICE)
	stove.config.apply_white_rice_stats(rice)
	check(pan.insert_rice_cake_base(rice), "No rice")
	await place(stove, Vector2(101, 0))
	key(true)
	check(stove.burner_on and pan.can_press_rice_cake(), "Cold pan should light first")
	key(false)
	await approach(stove, Vector2(101, 0), 6, &"press")
	check(pan.can_press_rice_cake(), "Press cancellation did not restore rice")
	pan.begin_pressing()
	pan.finish_pressing()
	pan.open_flip_window()
	await place(stove, Vector2(101, 0))
	key(true)
	check(pan.cook_stage == PanItem.CookStage.SECOND_SIDE and chef.active_interactable == null, "Flip must be immediate")
	key(false)
	stove.set_burner_on(false)

	sink.dirty_plate_count = 2
	await approach(sink, -edge, 2, &"wash")
	await approach(sink, Vector2(-80, -49), 1, &"wash")
	check(sink.dirty_plate_count == 2, "Partial wash consumed dishes")
	chef.receive_item_data(ItemCatalog.create(ItemData.ItemType.RAW_BEEF_SLICES))
	brine.carry_interact(chef)
	chef.receive_item_data(ItemCatalog.create(ItemData.ItemType.MARINADE))
	brine.carry_interact(chef)
	await approach(brine, edge, 6, &"mix")
	await approach(brine, Vector2(0, 104), 4, &"mix")
	wok.wok_item.trigger_no_oil_accident()
	wok.secondary_interact(chef)
	chef.inventory.select(chef.inventory.find_item_slot(ItemData.ItemType.WOK))
	check(sink.work_action(chef) == &"wash_pot", "Stuck pot must take priority")
	await approach(sink, -edge, 2, &"wash")
	check(sink.dirty_plate_count == 2, "Cancelled pot wash consumed dishes")
	current_scene.queue_free()
	await ticks(4)
	for issue in issues:
		push_error(issue)
	print("WORK_APPROACH_TEST: ", "PASS" if issues.is_empty() else "FAIL")
	quit(int(not issues.is_empty()))
