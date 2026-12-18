extends SceneTree

const Sequence := preload("res://Scripts/prototype_0_1/player/chef_sequence.gd")
var failures: Array[String] = []


func _initialize() -> void:
	call_deferred("_run")


func check(ok: bool, reason: String) -> void:
	if not ok:
		failures.append(reason)


func _run() -> void:
	change_scene_to_file("res://Scenes/prototype_0_1/main.tscn")
	await scene_changed
	await process_frame
	var chef := current_scene.get_node("Kitchen/Player") as PrototypePlayer
	var combat := current_scene.get_node("CombatRuntime") as CombatManager
	var board := current_scene.get_node("Kitchen/CuttingBoard") as CuttingBoard
	var atk := chef.attack_visual_source
	var action := chef.walk_animator.sequence
	var base := chef.walk_animator.sprite
	chef.set_physics_process(false)
	check(not chef.has_node("WeaponArm") and not board.has_node("CounterSkin/WorkArm"), "No legacy arm nodes")
	for row in 8:
		var aim := Vector2.DOWN.rotated(-row * PI / 4)
		for reach: float in Sequence.DISTANCES:
			chef.global_position = board.global_position - aim * reach
			chef.active_interactable = board
			board.hold_progress.begin(1.2)
			board.hold_progress.elapsed = 0.37
			action.advance(0.016, Vector2.ZERO, Vector2.DOWN, false)
			check(action.action == &"chop" and action.direction == row and not base.visible, "Chop direction %d" % row)
			check(Rect2(Vector2.ZERO, action.texture.get_size()).encloses(action.region_rect), "Sheet bounds")
			board.hold_progress.cancel()
			chef.active_interactable = null
			for step in 10:
				action.advance(0.016, Vector2.ZERO, Vector2.DOWN, false)
			check(base.visible and not action.visible, "Cancelled action must release pose")
	chef.global_position = Vector2(2304, 1936)
	for mode in 3:
		var data := ItemCatalog.create(ItemData.ItemType.TOMAHAWK_STEAK if mode == 0 else ItemData.ItemType.PLATED_TOMAHAWK_STEAK)
		data.quality = ItemData.Quality.PERFECT if mode == 2 else ItemData.Quality.NORMAL
		combat.config.apply_tomahawk_stats(data)
		data.has_perfect_finisher = mode == 2
		data.current_durability = 1
		chef.receive_item_data(data)
		var item := chef.held_item
		action.advance(0.016, Vector2.ZERO, Vector2.LEFT, false)
		check(action.action == &"guard" and not item.placeholder.visible, "Only the baked weapon is visible")
		check(atk.fire_once(Vector2.RIGHT), "Swing should be accepted")
		if mode == 0:
			check(chef.held_item == null, "Unplated should be consumed")
		elif mode == 1:
			check(chef.held_item.data.item_type == ItemData.ItemType.DIRTY_PLATE, "Normal becomes a dirty plate")
		else:
			check(chef.held_item.data.item_type == ItemData.ItemType.BIG_BONE, "Perfect becomes a bone")
		var previous := 0
		for tick in 20:
			action.advance(1.0 / 60, Vector2.LEFT, Vector2.LEFT, true)
			check(action.action == &"slash" and action.direction == 2 and action.cel >= previous, "Keep swing on its actual shot heading and progress")
			check(action.texture == Sequence.SLASH[int(mode == 2)], "Keep original grade after conversion")
			if tick == 7:
				check(action.cel >= 7, "Contact must precede expiry of the melee hit window")
			previous = action.cel
		action.advance(1.0 / 60, Vector2.ZERO, Vector2.DOWN, false)
		check(base.visible and not action.visible, "Release at the end of the swing")
		if mode > 0:
			check(chef.held_item.placeholder.visible, "Restore the new item")
		chef.inventory.clear_all()
	var fresh := ItemCatalog.create(ItemData.ItemType.PLATED_TOMAHAWK_STEAK)
	combat.config.apply_tomahawk_stats(fresh)
	chef.receive_item_data(fresh)
	atk.fire_once(Vector2.UP)
	action.advance(0.016, Vector2.ZERO, Vector2.DOWN, false)
	chef.inventory.select(1)
	check(base.visible and not action.visible, "Slot change clears the attack")
	chef.inventory.select(0)
	action.advance(0.016, Vector2.ZERO, Vector2.DOWN, false)
	chef.walk_animator.play_defeat()
	check(not action.visible and base.visible and base.animation == &"defeat_fall", "Defeat takes priority")
	current_scene.queue_free()
	for i in 4:
		await process_frame
	for issue in failures:
		push_error(issue)
	print("CHEF_SEQUENCE_TEST: ", "PASS" if failures.is_empty() else "FAIL")
	quit(int(not failures.is_empty()))
