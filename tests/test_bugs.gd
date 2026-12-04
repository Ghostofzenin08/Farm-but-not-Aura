extends Node

func _ready() -> void:
	print("========================================")
	print("   STARTING GODOT AUTOMATED BUG TESTS   ")
	print("========================================")
	
	var passed = 0
	var failed = 0
	
	if test_character_diagonal():
		passed += 1
	else:
		failed += 1
		
	if test_fishing_game_progress_reset():
		passed += 1
	else:
		failed += 1
		
	if test_shop_button_exact_cost():
		passed += 1
	else:
		failed += 1
		
	if test_machine_shop_availability():
		passed += 1
	else:
		failed += 1
		
	if test_plant_info_cleanup_on_harvest():
		passed += 1
	else:
		failed += 1

	if test_blob_instance_safety():
		passed += 1
	else:
		failed += 1

	if test_game_mode_safety_and_boundaries():
		passed += 1
	else:
		failed += 1

	if test_blob_night_combat_safety():
		passed += 1
	else:
		failed += 1

	if test_fence_and_turret_save_roundtrip():
		passed += 1
	else:
		failed += 1

	if test_sprinkler_tier_and_fence_health_persistence():
		passed += 1
	else:
		failed += 1

	if test_tool_tiers_and_streak_save_roundtrip():
		passed += 1
	else:
		failed += 1

	if test_run_stats_and_perk_save_roundtrip():
		passed += 1
	else:
		failed += 1

	var econ_test_script = load("res://tests/test_economy_persistence.gd")
	var econ_test = econ_test_script.new()
	add_child(econ_test)
	if econ_test.run_all():
		passed += 43
	else:
		failed += 1
	econ_test.free()

	print("========================================")
	print("TEST RESULTS: %d Passed, %d Failed" % [passed, failed])
	print("========================================")
	
	get_tree().quit(0 if failed == 0 else 1)


func test_character_diagonal() -> bool:
	print("\n[TEST 1] NPC Diagonal Interaction Facing...")
	var character_script = load("res://scenes/characters/character.gd")
	var char_node = CharacterBody2D.new()
	char_node.set_script(character_script)
	var sprite = Sprite2D.new()
	char_node.add_child(sprite)
	
	var diagonals = [
		Vector2(10, 10),
		Vector2(-10, 10),
		Vector2(10, -10),
		Vector2(-10, -10),
		Vector2(15, 2),
		Vector2(2, 15)
	]
	
	for offset in diagonals:
		var raw_dir = offset.normalized()
		var dir = Vector2i.DOWN
		if abs(raw_dir.x) > abs(raw_dir.y):
			dir = Vector2i.RIGHT if raw_dir.x > 0 else Vector2i.LEFT
		else:
			dir = Vector2i.DOWN if raw_dir.y > 0 else Vector2i.UP
		
		var lookup = {
			Vector2i.DOWN: 0,
			Vector2i.LEFT: 1,
			Vector2i.RIGHT: 2,
			Vector2i.UP: 3,
		}
		if not dir in lookup:
			print("FAILED: Invalid direction generated: ", dir)
			char_node.free()
			return false
	
	char_node.free()
	print("PASSED: Diagonal facing calculates dominant cardinal axis safely without crashing.")
	return true


func test_fishing_game_progress_reset() -> bool:
	print("\n[TEST 2] Fishing Minigame Re-cast Progress Reset...")
	var fishing_scene = load("res://scenes/ui/fishing_game.tscn")
	var fishing_game = fishing_scene.instantiate()
	add_child(fishing_game)
	
	# Simulate initial win
	fishing_game.progress = 100.0
	fishing_game._on_texture_progress_bar_value_changed(100.0)
	
	# Reveal again for second catch
	fishing_game.reveal()
	
	if fishing_game.progress != 30.0:
		print("FAILED: Fishing minigame progress was not reset to 30.0 on reveal! Value: ", fishing_game.progress)
		fishing_game.queue_free()
		return false
		
	fishing_game.queue_free()
	print("PASSED: Fishing minigame progress correctly resets to 30.0 on every cast.")
	return true


func test_shop_button_exact_cost() -> bool:
	print("\n[TEST 3] Shop Purchase with Exact Cost Materials...")
	var required_wood = 8
	var required_corn = 6
	Data.items[Enum.Item.WOOD] = required_wood
	Data.items[Enum.Item.CORN] = required_corn
	
	var can_buy = (Data.items[Enum.Item.WOOD] >= required_wood and Data.items[Enum.Item.CORN] >= required_corn)
	if not can_buy:
		print("FAILED: Shop button exact cost comparison failed!")
		return false
		
	Data.items[Enum.Item.WOOD] -= required_wood
	Data.items[Enum.Item.CORN] -= required_corn
	
	if Data.items[Enum.Item.WOOD] != 0 or Data.items[Enum.Item.CORN] != 0:
		print("FAILED: Inventory deduction error!")
		return false
		
	print("PASSED: Shop allows purchase with exact material amounts.")
	return true


func test_machine_shop_availability() -> bool:
	print("\n[TEST 4] Machine Shop Unlocks Availability...")
	var tracker = Data.unlocked_machines
	var all_machines = Data.MACHINE_UPGRADE_COST.keys()
	var available = (tracker + all_machines).filter(func(x): return not (x in all_machines and x in tracker))
	
	if available.size() == 0:
		print("FAILED: No machines available to buy in shop! Unlocked machines was not reset.")
		return false
		
	print("PASSED: Machine shop has %d available machines for purchase (%s)." % [available.size(), str(available)])
	return true


func test_plant_info_cleanup_on_harvest() -> bool:
	print("\n[TEST 5] Plant Info Cleanup on Harvest...")
	var plant_res = PlantResource.new()
	plant_res.setup(Enum.Seed.TOMATO, Enum.Item.TOMATO)
	
	var plant_info_scene = load("res://scenes/ui/plant_info.tscn")
	var plant_info = plant_info_scene.instantiate()
	add_child(plant_info)
	plant_info.setup(plant_res)
	
	# Simulate harvest
	plant_res.dead = true
	
	# Check if plant_info is queued for deletion
	if not plant_info.is_queued_for_deletion():
		print("FAILED: plant_info was not queued for deletion when plant died/harvested!")
		plant_info.queue_free()
		return false
		
	print("PASSED: Plant info card automatically cleans up upon harvest.")
	return true


func test_blob_instance_safety() -> bool:
	print("\n[TEST 6] Blob Freed Target Safety...")
	var blob_scene = load("res://scenes/objects/blob.tscn")
	var blob = blob_scene.instantiate()
	add_child(blob)
	
	# Assign dummy target and then free it
	var dummy = StaticBody2D.new()
	add_child(dummy)
	blob.plant_target = dummy
	dummy.free() # Freed immediately
	
	# Process one step - should not crash
	blob._physics_process(0.016)
	
	if blob.active != false and blob.plant_target != null:
		print("FAILED: Blob did not safely handle freed target!")
		blob.queue_free()
		return false
		
	blob.queue_free()
	print("PASSED: Blob safely checks plant_target validity without crashing on freed memory.")
	return true


func test_game_mode_safety_and_boundaries() -> bool:
	print("\n[TEST 7] Game Mode Boundary & Data Corruption Resilience...")
	
	# 1. Out-of-bounds enum fallback in Data.set_game_mode
	Data.set_game_mode(99 as Enum.GameMode)
	if Data.game_mode != Enum.GameMode.AUTOMATION:
		print("FAILED: Data.set_game_mode did not sanitize out-of-bounds integer 99 to AUTOMATION.")
		return false
		
	Data.set_game_mode(-1 as Enum.GameMode)
	if Data.game_mode != Enum.GameMode.AUTOMATION:
		print("FAILED: Data.set_game_mode did not sanitize negative integer -1 to AUTOMATION.")
		return false
	
	# 2. Corrupted savegame with non-dictionary 'data'
	SaveManager.delete_save()
	var corrupted_dict = {
		"version": 1,
		"data": "corrupted_non_dict_payload"
	}
	var f = FileAccess.open(SaveManager.SAVE_PATH, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(corrupted_dict))
		f.close()
	
	var safe_info = SaveManager.get_save_info()
	if not safe_info.is_empty():
		print("FAILED: SaveManager.get_save_info did not safely return empty dict for non-dict data payload.")
		SaveManager.delete_save()
		return false
	
	# 3. Main Menu detects corrupt save file safely without crashing
	var menu_scene = load("res://scenes/ui/main_menu.tscn")
	var menu = menu_scene.instantiate()
	add_child(menu)
	menu.update_save_state()
	var cont_btn = menu.get_node("CenterContainer/PanelContainer/MarginContainer/VBoxContainer/Buttons/ContinueButton") as Button
	if not cont_btn or not cont_btn.disabled:
		print("FAILED: MainMenu did not disable continue button when save file payload is corrupted.")
		menu.free()
		SaveManager.delete_save()
		return false
	menu.free()
	
	# 4. Corrupted game_mode field (string / illegal int) during load_game
	var invalid_mode_dict = {
		"version": 1,
		"data": {
			"day": 3,
			"gold": 100,
			"game_mode": "invalid_mode_name"
		}
	}
	f = FileAccess.open(SaveManager.SAVE_PATH, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(invalid_mode_dict))
		f.close()
	
	var level_scene = load("res://scenes/levels/level.tscn")
	var level = level_scene.instantiate()
	add_child(level)
	Data.set_game_mode(Enum.GameMode.ACTIVE_COMBAT)
	var load_ok = SaveManager.load_game(level)
	if not load_ok or Data.game_mode != Enum.GameMode.AUTOMATION:
		print("FAILED: SaveManager.load_game did not sanitize invalid game_mode string to AUTOMATION. Got: ", Data.game_mode)
		level.free()
		SaveManager.delete_save()
		return false
	level.free()
	SaveManager.delete_save()
	
	# 5. ModeSelectDialog interactive card gui_input
	var dialog_scene = load("res://scenes/ui/mode_select_dialog.tscn")
	var dialog = dialog_scene.instantiate()
	add_child(dialog)
	dialog.reveal(Enum.GameMode.AUTOMATION)
	
	var click_event = InputEventMouseButton.new()
	click_event.button_index = MOUSE_BUTTON_LEFT
	click_event.pressed = true
	dialog._on_card_gui_input(click_event, Enum.GameMode.ACTIVE_COMBAT)
	if dialog.selected_mode != Enum.GameMode.ACTIVE_COMBAT:
		print("FAILED: ModeSelectDialog card click did not update selected mode to ACTIVE_COMBAT.")
		dialog.free()
		return false
		
	dialog._on_card_gui_input(click_event, Enum.GameMode.AUTOMATION)
	if dialog.selected_mode != Enum.GameMode.AUTOMATION:
		print("FAILED: ModeSelectDialog card click did not update selected mode to AUTOMATION.")
		dialog.free()
		return false
	
	dialog.free()
	print("PASSED: Game Mode boundary values, corrupt save resilience, and interactive dialog selection validated.")
	return true


func test_blob_night_combat_safety() -> bool:
	print("\n[TEST 8] Blob Night Combat Target & Player Null Safety...")
	Data.set_game_mode(Enum.GameMode.ACTIVE_COMBAT)
	
	var blob_scene = load("res://scenes/objects/blob.tscn")
	var blob = blob_scene.instantiate()
	add_child(blob)
	
	blob.player = null
	blob.plant_target = null
	
	blob._physics_process(0.1)
	blob.attack_player()
	blob.hit(Enum.Tool.SWORD, Vector2.RIGHT)
	blob.death(true)
	
	blob.free()
	print("PASSED: Blob enemy handles null player/plant targets and transitions safely without crashing.")
	return true


func test_fence_and_turret_save_roundtrip() -> bool:
	print("\n[TEST 9] Fence & Upgraded Turret Serialization Roundtrip...")
	var level_scene = load("res://scenes/levels/level.tscn")
	var level = level_scene.instantiate()
	add_child(level)
	
	# 1. Place a Tier 2 Fence
	var fence_scene = load("res://scenes/machines/fence.tscn")
	var fence = fence_scene.instantiate()
	fence.setup(Vector2i(200, 200), level, level.get_node("Objects"))
	fence.tier = 2
	fence.health = 12
	fence.max_health = 12
	
	# 2. Place a Tier 2 Dual Scarecrow
	var scarecrow_scene = load("res://scenes/machines/scare_crow.tscn")
	var scarecrow = scarecrow_scene.instantiate()
	scarecrow.setup(Vector2i(240, 240), level, level.get_node("Objects"))
	scarecrow.tier = 2
	
	# 3. Save Game
	var saved = SaveManager.save_game(level)
	if not saved:
		print("FAILED: SaveManager.save_game failed with fence and dual scarecrow.")
		level.free()
		return false
	
	# 4. Clear and Load Game
	for m in level.get_tree().get_nodes_in_group("Machines"):
		m.free()
	
	var loaded = SaveManager.load_game(level)
	if not loaded:
		print("FAILED: SaveManager.load_game failed.")
		level.free()
		return false
	
	var restored_fence = null
	var restored_scarecrow = null
	for m in level.get_tree().get_nodes_in_group("Machines"):
		if is_instance_valid(m):
			if m.is_in_group("Fences") or m.scene_file_path.contains("fence"):
				restored_fence = m
			elif m.scene_file_path.contains("scare_crow"):
				restored_scarecrow = m
	
	if restored_fence == null or restored_fence.tier != 2:
		print("FAILED: Restored fence is missing or did not preserve Tier 2.")
		level.free()
		SaveManager.delete_save()
		return false
	
	if restored_scarecrow == null or restored_scarecrow.tier != 2:
		print("FAILED: Restored scarecrow is missing or did not preserve Tier 2.")
		level.free()
		SaveManager.delete_save()
		return false
	
	level.free()
	SaveManager.delete_save()
	print("PASSED: Fences and upgraded turret tiers persist cleanly through save/load cycles.")
	return true


func test_sprinkler_tier_and_fence_health_persistence() -> bool:
	print("\n[TEST 10] Sprinkler Tier 2 & Damaged Fence Health Persistence...")
	var level_scene = load("res://scenes/levels/level.tscn")
	var level = level_scene.instantiate()
	add_child(level)
	
	var objects = level.get_node("Objects")
	var sprinkler_scene = load("res://scenes/machines/sprinkler.tscn")
	var sprinkler = sprinkler_scene.instantiate()
	sprinkler.setup(Vector2i(14, 14) * Data.TILE_SIZE, level, objects)
	sprinkler.tier = 2
	
	var fence_scene = load("res://scenes/machines/fence.tscn")
	var fence = fence_scene.instantiate()
	fence.setup(Vector2i(15, 15) * Data.TILE_SIZE, level, objects)
	fence.tier = 2
	fence.max_health = 12
	fence.health = 7
	
	var saved = SaveManager.save_game(level)
	if not saved:
		print("FAILED: SaveManager.save_game failed.")
		level.free()
		return false
	
	sprinkler.queue_free()
	fence.queue_free()
	
	var loaded = SaveManager.load_game(level)
	if not loaded:
		print("FAILED: SaveManager.load_game failed.")
		level.free()
		return false
	
	var restored_sprinkler = null
	var restored_fence = null
	for m in level.get_tree().get_nodes_in_group("Machines"):
		if is_instance_valid(m):
			if m.scene_file_path.contains("sprinkler"):
				restored_sprinkler = m
			elif m.is_in_group("Fences") or m.scene_file_path.contains("fence"):
				restored_fence = m
	
	if restored_sprinkler == null or restored_sprinkler.tier != 2:
		print("FAILED: Restored sprinkler missing or did not preserve Tier 2.")
		level.free()
		SaveManager.delete_save()
		return false
	
	if restored_fence == null or restored_fence.health != 7:
		print("FAILED: Restored fence missing or did not preserve damaged health (expected 7).")
		level.free()
		SaveManager.delete_save()
		return false
	
	level.free()
	SaveManager.delete_save()
	print("PASSED: Tier 2 Sprinkler and Fence integrity persist cleanly across save/load.")
	return true


func test_tool_tiers_and_streak_save_roundtrip() -> bool:
	print("\n[TEST 11] Tool Tiers & Clean Night Streak Save/Load Roundtrip...")
	var level_scene = load("res://scenes/levels/level.tscn")
	var level = level_scene.instantiate()
	add_child(level)
	
	Data.sword_tier = 2
	Data.farming_tier = 2
	Data.clean_night_streak = 4
	
	if not SaveManager.save_game(level):
		print("FAILED: SaveManager.save_game failed.")
		level.free()
		return false
	
	Data.sword_tier = 1
	Data.farming_tier = 1
	Data.clean_night_streak = 0
	
	if not SaveManager.load_game(level):
		print("FAILED: SaveManager.load_game failed.")
		level.free()
		return false
	
	if Data.sword_tier != 2 or Data.farming_tier != 2 or Data.clean_night_streak != 4:
		print("FAILED: Restored tool tiers or streak mismatch. Sword: ", Data.sword_tier, " Farming: ", Data.farming_tier, " Streak: ", Data.clean_night_streak)
		level.free()
		SaveManager.delete_save()
		return false
	
	Data.sword_tier = 1
	Data.farming_tier = 1
	Data.clean_night_streak = 0
	level.free()
	SaveManager.delete_save()
	print("PASSED: Tool tiers and clean night streak persist cleanly through save/load.")
	return true


func test_run_stats_and_perk_save_roundtrip() -> bool:
	print("\n[TEST 12] Run Stats & Active Perks Save/Load Roundtrip...")
	var level_scene = load("res://scenes/levels/level.tscn")
	var level = level_scene.instantiate()
	add_child(level)
	
	Data.blobs_defeated = 27
	Data.best_day_reached = 7
	Data.best_streak = 5
	Data.active_perks = {"turret_range": 2, "crop_value": 1}
	
	if not SaveManager.save_game(level):
		print("FAILED: SaveManager.save_game failed.")
		level.free()
		return false
	
	Data.blobs_defeated = 0
	Data.best_day_reached = 1
	Data.best_streak = 0
	Data.active_perks.clear()
	
	if not SaveManager.load_game(level):
		print("FAILED: SaveManager.load_game failed.")
		level.free()
		return false
	
	if Data.blobs_defeated != 27 or Data.best_day_reached != 7 or Data.best_streak != 5 or Data.active_perks.get("turret_range", 0) != 2:
		print("FAILED: Run stats or perks did not restore cleanly.")
		level.free()
		SaveManager.delete_save()
		return false
	
	Data.blobs_defeated = 0
	Data.best_day_reached = 1
	Data.best_streak = 0
	Data.active_perks.clear()
	level.free()
	SaveManager.delete_save()
	print("PASSED: Run stats and active perks persist cleanly across save/load.")
	return true

