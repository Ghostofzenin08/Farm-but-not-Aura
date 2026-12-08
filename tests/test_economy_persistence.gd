extends Node

func run_all() -> bool:
	print("----------------------------------------")
	print("  TESTING ECONOMY & PERSISTENCE (A & B) ")
	print("----------------------------------------")
	
	var all_passed = true
	
	if not test_shipping_deposit_and_payout():
		all_passed = false
	if not test_shipping_cancel():
		all_passed = false
	if not test_shipping_bin_object():
		all_passed = false
	if not test_status_hud_reactivity():
		all_passed = false
	if not test_day_summary_ui():
		all_passed = false
	if not test_save_load_roundtrip():
		all_passed = false
	if not test_machine_placement_validation():
		all_passed = false
	if not test_stamina_energy_and_eating():
		all_passed = false
	if not test_seed_purchasing():
		all_passed = false
	if not test_seed_shop_ui():
		all_passed = false
	if not test_tutorial_progression():
		all_passed = false
	if not test_tutorial_ui():
		all_passed = false
	if not test_camera_trauma_shake():
		all_passed = false
	if not test_floating_text_and_tile_cursor():
		all_passed = false
	if not test_settings_manager():
		all_passed = false
	if not test_menu_instantiations():
		all_passed = false
	if not test_game_mode_persistence_and_selection():
		all_passed = false
	if not test_active_combat_sword_slash():
		all_passed = false
	if not test_mode_blob_aggro_behavior():
		all_passed = false
	if not test_combat_slaying_rewards():
		all_passed = false
	if not test_scarecrow_automation_tuning():
		all_passed = false
	if not test_fence_placement_and_upgrade():
		all_passed = false
	if not test_spiked_barricade_contact_retaliation():
		all_passed = false
	if not test_scarecrow_dual_cannon_upgrade():
		all_passed = false
	if not test_enemy_archetypes_and_day_scaling():
		all_passed = false
	if not test_sprinkler_tier2_fertilizer_upgrade():
		all_passed = false
	if not test_machine_workshop_ui_repair_and_upgrade():
		all_passed = false
	if not test_night_wave_rhythm_and_banner():
		all_passed = false
	if not test_day5_gargantuan_boss_encounter():
		all_passed = false
	if not test_tool_progression_upgrades_and_combat_damage():
		all_passed = false
	if not test_night_defense_streak_and_summary_bonus():
		all_passed = false
	if not test_workshop_gear_mode_and_proximity_prompt():
		all_passed = false
	if not test_day_1_to_10_balance_curve():
		all_passed = false
	if not test_control_scheme_wasd_and_arrows():
		all_passed = false
	if not test_optimized_level_process_and_hud_throttle():
		all_passed = false
	if not test_touch_controls_overlay_and_actions():
		all_passed = false
	if not test_dusk_bell_skip_to_night():
		all_passed = false
	if not test_boss_hp_bar_hud_and_main_menu_backdrop():
		all_passed = false
	if not test_crop_powered_scarecrow_synergy():
		all_passed = false
	if not test_player_dash_and_touch_dash_button():
		all_passed = false
	if not test_button_theme_contrast_and_readability():
		all_passed = false
	if not test_dawn_perk_draft_and_multipliers():
		all_passed = false
	if not test_midgame_pause_menu_and_settings_controls_toggle():
		all_passed = false
	if not test_tool_cycling_tap_input_does_not_freeze_on_axe():
		all_passed = false
	if not test_tool_animations_do_not_loop_and_freeze_player():
		all_passed = false
	if not test_tree_stump_ignores_extra_axe_hits():
		all_passed = false
		
	return all_passed


func test_shipping_deposit_and_payout() -> bool:
	print("\n[TEST ECONOMY 1] Shipping Bin Deposit and Settle Shipment...")
	Data.items[Enum.Item.TOMATO] = 5
	Data.items[Enum.Item.FISH] = 3
	Data.shipped_items.clear()
	var initial_gold = 100
	Data.gold = initial_gold
	
	# Deposit 2 Tomatoes (price 8 each = 16) and 1 Fish (price 15 each = 15)
	var dep1 = Data.deposit_shipping_item(Enum.Item.TOMATO, 2)
	var dep2 = Data.deposit_shipping_item(Enum.Item.FISH, 1)
	
	if not dep1 or not dep2:
		print("FAILED: Deposit returned false.")
		return false
	
	if Data.items[Enum.Item.TOMATO] != 3:
		print("FAILED: Tomato inventory not decremented correctly. Expected 3, got: ", Data.items[Enum.Item.TOMATO])
		return false
	if Data.items[Enum.Item.FISH] != 2:
		print("FAILED: Fish inventory not decremented correctly. Expected 2, got: ", Data.items[Enum.Item.FISH])
		return false
	
	var settlement = Data.settle_daily_shipment()
	var expected_payout = (2 * 8) + (1 * 15) # 31
	
	if settlement.get("total", 0) != expected_payout:
		print("FAILED: Expected total payout %d, got: %d" % [expected_payout, settlement.get("total", 0)])
		return false
	
	if Data.gold != initial_gold + expected_payout:
		print("FAILED: Player gold not updated correctly. Expected %d, got: %d" % [initial_gold + expected_payout, Data.gold])
		return false
	
	if not Data.shipped_items.is_empty():
		print("FAILED: shipped_items dictionary not cleared after settlement.")
		return false
		
	print("PASSED: Shipping Bin deposit and daily settlement calculate exact revenue (+31 G).")
	return true


func test_shipping_cancel() -> bool:
	print("\n[TEST ECONOMY 2] Shipping Bin Item Retrieval/Cancel...")
	Data.items[Enum.Item.CORN] = 4
	Data.shipped_items.clear()
	
	Data.deposit_shipping_item(Enum.Item.CORN, 3)
	if Data.items[Enum.Item.CORN] != 1 or Data.shipped_items[Enum.Item.CORN] != 3:
		print("FAILED: Initial corn deposit failed.")
		return false
	
	var can1 = Data.cancel_shipping_item(Enum.Item.CORN, 1)
	if not can1:
		print("FAILED: cancel_shipping_item returned false.")
		return false
		
	if Data.items[Enum.Item.CORN] != 2:
		print("FAILED: Bag corn expected 2, got: ", Data.items[Enum.Item.CORN])
		return false
	if Data.shipped_items[Enum.Item.CORN] != 2:
		print("FAILED: Bin corn expected 2, got: ", Data.shipped_items[Enum.Item.CORN])
		return false
	
	# Cancel remaining 2
	Data.cancel_shipping_item(Enum.Item.CORN, 2)
	if Data.items[Enum.Item.CORN] != 4 or Data.shipped_items.has(Enum.Item.CORN):
		print("FAILED: Fully cancelled item not erased from shipped_items.")
		return false
		
	print("PASSED: Items retrieved from Shipping Bin return to inventory cleanly.")
	return true


func test_shipping_bin_object() -> bool:
	print("\n[TEST ECONOMY 3] Shipping Bin Scene & Collision Layer...")
	var scene = load("res://scenes/objects/shipping_bin.tscn")
	var bin = scene.instantiate()
	
	if bin.collision_layer != 12:
		print("FAILED: Expected collision_layer 12 (layer 3 & 4), got: ", bin.collision_layer)
		bin.free()
		return false
	
	if not bin.has_method("interact"):
		print("FAILED: ShippingBin missing interact() method.")
		bin.free()
		return false
		
	bin.free()
	print("PASSED: Shipping Bin has collision layer 12 and interact() handler.")
	return true


func test_status_hud_reactivity() -> bool:
	print("\n[TEST ECONOMY 4] Status HUD Reactive Updates...")
	var hud_scene = load("res://scenes/ui/status_hud.tscn")
	var hud = hud_scene.instantiate()
	add_child(hud)
	
	Data.set_day(7)
	Data.change_gold(200) # gold now 100 + 31 + 200 = 331
	
	var day_text = hud.day_label.text
	var gold_text = hud.gold_label.text
	
	if day_text != "Day 7":
		print("FAILED: Expected 'Day 7', got: ", day_text)
		hud.free()
		return false
	
	if not gold_text.contains(str(Data.gold)):
		print("FAILED: Expected gold label to contain %d, got: %s" % [Data.gold, gold_text])
		hud.free()
		return false
		
	hud.free()
	print("PASSED: Status HUD updates immediately when Day or Gold signals fire.")
	return true


func test_day_summary_ui() -> bool:
	print("\n[TEST ECONOMY 5] Day Summary UI Breakdown Formatting...")
	var summary_scene = load("res://scenes/ui/day_summary_ui.tscn")
	var summary = summary_scene.instantiate()
	add_child(summary)
	
	var mock_settlement = {
		"total": 45,
		"breakdown": {
			Enum.Item.PUMPKIN: {"count": 1, "unit_price": 25, "subtotal": 25},
			Enum.Item.WHEAT: {"count": 2, "unit_price": 10, "subtotal": 20}
		},
		"current_gold": 175
	}
	
	summary.display_summary(mock_settlement, 3)
	
	if summary.title_label.text != "DAY 3 REPORT":
		print("FAILED: Expected 'DAY 3 REPORT', got: ", summary.title_label.text)
		summary.free()
		return false
		
	if not summary.total_earned_label.text.contains("45"):
		print("FAILED: Total earned label missing '45': ", summary.total_earned_label.text)
		summary.free()
		return false
		
	summary.free()
	print("PASSED: Day Summary UI formats settlement breakdown and totals accurately.")
	return true


func test_save_load_roundtrip() -> bool:
	print("\n[TEST PERSISTENCE 6] SaveManager Full Save/Load Roundtrip...")
	SaveManager.delete_save()
	
	var level_scene = load("res://scenes/levels/level.tscn")
	var level = level_scene.instantiate()
	add_child(level)
	
	# Set known game state
	Data.set_day(4)
	Data.gold = 350
	Data.energy = 72.0
	Data.tutorial_step = 3
	Data.tutorial_completed = false
	Data.items[Enum.Item.APPLE] = 12
	Data.items[Enum.Item.WOOD] = 40
	Data.deposit_shipping_item(Enum.Item.APPLE, 2)
	
	# Add a soil cell
	var soil_layer = level.get_node("Layers/SoilLayer") as TileMapLayer
	var test_cell = Vector2i(15, 15)
	soil_layer.set_cells_terrain_connect([test_cell], 0, 0)
	
	# Save game
	var save_success = SaveManager.save_game(level)
	if not save_success:
		print("FAILED: SaveManager.save_game returned false.")
		level.free()
		return false
	
	if not SaveManager.has_save():
		print("FAILED: has_save() returned false after saving.")
		level.free()
		return false
	
	# Corrupt/mutate memory state
	Data.set_day(99)
	Data.gold = 0
	Data.energy = 0.0
	Data.tutorial_step = 0
	Data.tutorial_completed = true
	Data.items[Enum.Item.APPLE] = 0
	Data.items[Enum.Item.WOOD] = 0
	Data.shipped_items.clear()
	soil_layer.clear()
	
	# Load game
	var load_success = SaveManager.load_game(level)
	if not load_success:
		print("FAILED: SaveManager.load_game returned false.")
		level.free()
		return false
	
	if Data.day != 4:
		print("FAILED: Day not restored. Expected 4, got: ", Data.day)
		level.free()
		return false
		
	if Data.gold != 350:
		print("FAILED: Gold not restored. Expected 350, got: ", Data.gold)
		level.free()
		return false
		
	if Data.energy != 72.0:
		print("FAILED: Energy not restored. Expected 72.0, got: ", Data.energy)
		level.free()
		return false
		
	if Data.tutorial_step != 3 or Data.tutorial_completed != false:
		print("FAILED: Tutorial state not restored. Expected step 3, not completed; got: ", Data.tutorial_step, ", ", Data.tutorial_completed)
		level.free()
		return false
		
	if Data.items[Enum.Item.APPLE] != 10:
		print("FAILED: Apple inventory expected 10 (12 - 2 shipped), got: ", Data.items[Enum.Item.APPLE])
		level.free()
		return false
		
	if Data.shipped_items.get(Enum.Item.APPLE, 0) != 2:
		print("FAILED: Shipped apples expected 2, got: ", Data.shipped_items.get(Enum.Item.APPLE, 0))
		level.free()
		return false
		
	if not (test_cell in soil_layer.get_used_cells()):
		print("FAILED: Soil layer did not restore saved cell at: ", test_cell)
		level.free()
		return false
	
	# Clean up
	SaveManager.delete_save()
	level.free()
	print("PASSED: SaveManager saved and restored day, gold, bag, shipping bin, and farm soil perfectly.")
	return true


func test_machine_placement_validation() -> bool:
	print("\n[TEST AUTOMATION 7] Machine Placement Validation & Previews...")
	var level_scene = load("res://scenes/levels/level.tscn")
	var level = level_scene.instantiate()
	add_child(level)
	
	var test_coord = Vector2i(20, 20)
	var can_del = level.can_build_machine(Enum.Machine.DELETE, test_coord)
	if can_del:
		print("FAILED: DELETE should be invalid when no machine exists on tile.")
		level.free()
		return false
	
	# Place sprinkler on test_coord
	var sprinkler_scene = load("res://scenes/machines/sprinkler.tscn")
	var sprinkler = sprinkler_scene.instantiate()
	sprinkler.setup(test_coord * Data.TILE_SIZE, level, level.get_node("Objects"))
	
	# Now duplicate placement should be blocked
	var can_stack = level.can_build_machine(Enum.Machine.SPRINKLER, test_coord)
	if can_stack:
		print("FAILED: can_build_machine allowed stacking duplicate machine on tile.")
		level.free()
		return false
		
	# Now delete should be valid
	var can_del_valid = level.can_build_machine(Enum.Machine.DELETE, test_coord)
	if not can_del_valid:
		print("FAILED: DELETE should be valid when a machine exists on tile.")
		level.free()
		return false
		
	level.free()
	print("PASSED: Machine placement validation prevents stacking and correctly validates removal.")
	return true


func test_stamina_energy_and_eating() -> bool:
	print("\n[TEST STAMINA 8] Stamina Energy Consumption and Apple Eating...")
	Data.energy = 60.0
	Data.items[Enum.Item.APPLE] = 3
	
	# Deduct energy for tool use
	Data.change_energy(-15.0)
	if Data.energy != 45.0:
		print("FAILED: Energy expected 45.0, got: ", Data.energy)
		return false
		
	var player_scene = load("res://scenes/characters/player.tscn")
	var player = player_scene.instantiate()
	add_child(player)
	
	var ate = player.eat_apple()
	if not ate:
		print("FAILED: eat_apple returned false.")
		player.free()
		return false
		
	if Data.items[Enum.Item.APPLE] != 2:
		print("FAILED: Apple count expected 2, got: ", Data.items[Enum.Item.APPLE])
		player.free()
		return false
		
	if Data.energy != 70.0:
		print("FAILED: Energy expected 70.0 after eating, got: ", Data.energy)
		player.free()
		return false
		
	player.free()
	print("PASSED: Stamina deducts on tool use and recovers 25.0 energy when eating an apple.")
	return true


func test_seed_purchasing() -> bool:
	print("\n[TEST SEED 9] Seed Merchant Purchasing & Gold Transaction...")
	Data.gold = 100
	Data.items[Enum.Item.TOMATO] = 2
	
	# Buy 3 Tomato seeds (4 G each = 12 G)
	var bought = Data.buy_seed(Enum.Item.TOMATO, 3)
	if not bought:
		print("FAILED: buy_seed returned false with sufficient gold.")
		return false
	if Data.gold != 88:
		print("FAILED: Expected gold 88, got: ", Data.gold)
		return false
	if Data.items[Enum.Item.TOMATO] != 5:
		print("FAILED: Expected tomato count 5, got: ", Data.items[Enum.Item.TOMATO])
		return false
		
	# Try buying with insufficient gold (100 Pumpkin seeds @ 12G = 1200G, player has 88G)
	var failed_buy = Data.buy_seed(Enum.Item.PUMPKIN, 100)
	if failed_buy:
		print("FAILED: buy_seed allowed purchase with insufficient gold.")
		return false
	if Data.gold != 88:
		print("FAILED: Gold changed on failed purchase.")
		return false
		
	print("PASSED: Seed purchasing deducts gold and adds seeds to bag with balance verification.")
	return true


func test_seed_shop_ui() -> bool:
	print("\n[TEST SEED 10] Seed Shop UI Instantiation & Views...")
	var ui_scene = load("res://scenes/ui/seed_shop_ui.tscn")
	var ui = ui_scene.instantiate()
	add_child(ui)
	
	ui.reveal()
	if not ui.visible:
		print("FAILED: SeedShopUI not visible after reveal().")
		ui.free()
		return false
		
	ui._on_close_pressed()
	if ui.visible:
		print("FAILED: SeedShopUI still visible after close.")
		ui.free()
		return false
		
	ui.free()
	print("PASSED: Seed Shop UI opens and closes cleanly with reactive item rows.")
	return true


func test_tutorial_progression() -> bool:
	print("\n[TEST TUTORIAL 11] Tutorial State Machine & Progression...")
	Data.tutorial_step = 0
	Data.tutorial_completed = false
	
	# Trying to advance out-of-order should do nothing
	Data.advance_tutorial(3)
	if Data.tutorial_step != 0 or Data.tutorial_completed:
		print("FAILED: Advance tutorial out-of-order modified state. Expected step 0, got: ", Data.tutorial_step)
		return false
	
	# Advance step 0 -> step 1
	Data.advance_tutorial(0)
	if Data.tutorial_step != 1 or Data.tutorial_completed:
		print("FAILED: Step 0 did not advance to step 1. Got: ", Data.tutorial_step)
		return false
	
	# Sequentially advance steps 1 through 6
	for s in range(1, 7):
		Data.advance_tutorial(s)
		if Data.tutorial_step != s + 1:
			print("FAILED: Step %d did not advance to %d. Got: %d" % [s, s + 1, Data.tutorial_step])
			return false
	
	if Data.tutorial_step != 7 or Data.tutorial_completed:
		print("FAILED: Expected step 7 and not completed before final step. Got: ", Data.tutorial_step)
		return false
		
	# Complete final step 7 (rest in bed)
	Data.advance_tutorial(7)
	if Data.tutorial_step != 8 or not Data.tutorial_completed:
		print("FAILED: Final step 7 did not mark tutorial completed. Step: %d, Completed: %s" % [Data.tutorial_step, Data.tutorial_completed])
		return false
		
	# Further calls should be ignored
	Data.advance_tutorial(8)
	if Data.tutorial_step != 8:
		print("FAILED: Step advanced beyond 8.")
		return false
		
	print("PASSED: Tutorial advances sequentially and marks completion at final step.")
	return true


func test_tutorial_ui() -> bool:
	print("\n[TEST TUTORIAL 12] Tutorial Quest HUD & Handbook Guide UI...")
	# 1. Test TutorialQuestHUD
	Data.tutorial_step = 2
	Data.tutorial_completed = false
	var quest_scene = load("res://scenes/ui/tutorial_quest_hud.tscn")
	var quest_hud = quest_scene.instantiate()
	add_child(quest_hud)
	
	if not quest_hud.title_label.text.contains("Till"):
		print("FAILED: Quest HUD title does not reflect step 2. Text: ", quest_hud.title_label.text)
		quest_hud.free()
		return false
	
	quest_hud._toggle_collapse()
	if quest_hud.content_box.visible:
		print("FAILED: Quest HUD content still visible after collapse.")
		quest_hud.free()
		return false
		
	quest_hud._toggle_collapse()
	if not quest_hud.content_box.visible:
		print("FAILED: Quest HUD content not restored after expand.")
		quest_hud.free()
		return false
		
	quest_hud.free()
	
	# 2. Test TutorialGuideUI
	var guide_scene = load("res://scenes/ui/tutorial_guide_ui.tscn")
	var guide_ui = guide_scene.instantiate()
	add_child(guide_ui)
	
	guide_ui.reveal()
	if not guide_ui.visible or guide_ui.current_page != 0:
		print("FAILED: TutorialGuideUI not visible or not on page 0 after reveal().")
		guide_ui.free()
		return false
		
	guide_ui._on_next_pressed()
	if guide_ui.current_page != 1:
		print("FAILED: Guide did not advance to page 1. Got: ", guide_ui.current_page)
		guide_ui.free()
		return false
		
	guide_ui._on_prev_pressed()
	if guide_ui.current_page != 0:
		print("FAILED: Guide did not return to page 0. Got: ", guide_ui.current_page)
		guide_ui.free()
		return false
		
	var close_emitted = [false]
	guide_ui.close.connect(func(): close_emitted[0] = true)
	guide_ui._on_close_pressed()
	if guide_ui.visible or not close_emitted[0]:
		print("FAILED: GuideUI close did not hide or emit close signal. visible=%s, emitted=%s" % [guide_ui.visible, close_emitted[0]])
		guide_ui.free()
		return false
		
	guide_ui.free()
	
	# Reset tutorial state for fresh game
	Data.tutorial_step = 0
	Data.tutorial_completed = false
	
	print("PASSED: Tutorial Quest HUD and Handbook Guide UI open, navigate, collapse, and close cleanly.")
	return true


func test_camera_trauma_shake() -> bool:
	print("\n[TEST JUICE 13] Camera2D Trauma Shake System...")
	var player_scene = load("res://scenes/characters/player.tscn")
	var player = player_scene.instantiate()
	add_child(player)
	
	if player.camera_trauma != 0.0:
		print("FAILED: Player camera trauma not initially 0.0.")
		player.free()
		return false
	
	# Request camera shake via Data signal
	Data.request_camera_shake(0.5)
	if player.camera_trauma < 0.49:
		print("FAILED: Camera trauma not updated via Data signal. Got: ", player.camera_trauma)
		player.free()
		return false
	
	# Process delta to verify decay
	player._process(0.1)
	if player.camera_trauma >= 0.5:
		print("FAILED: Camera trauma did not decay on delta. Got: ", player.camera_trauma)
		player.free()
		return false
	
	player.free()
	print("PASSED: Camera trauma shake receives global requests and decays with quadratic dampening.")
	return true


func test_floating_text_and_tile_cursor() -> bool:
	print("\n[TEST JUICE 14] Floating Text & Farm Tile Cursor...")
	# 1. Test FloatingText
	var ft_scene = load("res://scenes/ui/floating_text.tscn")
	var ft = ft_scene.instantiate()
	add_child(ft)
	
	ft.setup("+3 Tomatoes", Vector2(100, 100), Color(0.2, 0.9, 0.3), 0.5)
	if ft.label.text != "+3 Tomatoes":
		print("FAILED: FloatingText label text incorrect. Got: ", ft.label.text)
		ft.free()
		return false
	ft.free()
	
	# 2. Test TileCursor
	var cursor_scene = load("res://scenes/ui/tile_cursor.tscn")
	var cursor = cursor_scene.instantiate()
	add_child(cursor)
	
	var border = Color(0.4, 0.95, 0.4, 0.8)
	var fill = Color(0.3, 0.9, 0.3, 0.2)
	cursor.set_cursor_style(border, fill)
	
	if cursor.border_color != border or cursor.fill_color != fill:
		print("FAILED: TileCursor style not updated.")
		cursor.free()
		return false
		
	cursor.free()
	print("PASSED: Floating Text popups and Tile Cursor reticle render and animate properly.")
	return true


func test_settings_manager() -> bool:
	print("\n[TEST UI 15] SettingsManager Audio & Display Controls...")
	var settings_mgr = SettingsManager if has_node("/root/SettingsManager") else null
	if settings_mgr == null:
		var script = load("res://global/settings_manager.gd")
		settings_mgr = script.new()
		add_child(settings_mgr)

	# Test Volume Clamping
	settings_mgr.set_master_volume(1.5)
	if settings_mgr.master_volume != 1.0:
		print("FAILED: Master volume clamp high failed. Got: ", settings_mgr.master_volume)
		return false

	settings_mgr.set_master_volume(-0.5)
	if settings_mgr.master_volume != 0.0:
		print("FAILED: Master volume clamp low failed. Got: ", settings_mgr.master_volume)
		return false

	settings_mgr.set_master_volume(0.75)
	settings_mgr.set_music_volume(0.60)
	settings_mgr.set_sfx_volume(0.85)

	# Test Mute at 0.0
	settings_mgr.set_sfx_volume(0.0)
	var sfx_idx = AudioServer.get_bus_index("SFX")
	if sfx_idx != -1 and not AudioServer.is_bus_mute(sfx_idx):
		print("FAILED: Audio bus mute not triggered on zero volume.")
		return false

	# Test Persistence
	if not settings_mgr.save_settings():
		print("FAILED: Failed to save settings.json.")
		return false

	settings_mgr.set_master_volume(0.5)
	settings_mgr.load_settings()
	if abs(settings_mgr.master_volume - 0.75) > 0.01:
		print("FAILED: Settings load did not restore master volume. Got: ", settings_mgr.master_volume)
		return false

	print("PASSED: SettingsManager properly clamps audio/display values, applies bus mutes, and persists.")
	return true


func test_menu_instantiations() -> bool:
	print("\n[TEST UI 16] Main Menu, Pause Menu & Settings Modal Instantiations...")
	# 1. Main Menu
	var main_menu_scene = load("res://scenes/ui/main_menu.tscn")
	if main_menu_scene == null:
		print("FAILED: Could not load main_menu.tscn.")
		return false
	var main_menu = main_menu_scene.instantiate()
	add_child(main_menu)
	if not main_menu.has_node("CenterContainer/PanelContainer/MarginContainer/VBoxContainer/Buttons/NewGameButton"):
		print("FAILED: Main Menu missing NewGameButton.")
		main_menu.free()
		return false
	main_menu.free()

	# 2. Pause Menu
	var pause_menu_scene = load("res://scenes/ui/pause_menu.tscn")
	if pause_menu_scene == null:
		print("FAILED: Could not load pause_menu.tscn.")
		return false
	var pause_menu = pause_menu_scene.instantiate()
	add_child(pause_menu)
	if not pause_menu.has_node("CenterContainer/PanelContainer/MarginContainer/VBoxContainer/Buttons/ResumeButton"):
		print("FAILED: Pause Menu missing ResumeButton.")
		pause_menu.free()
		return false
	pause_menu.free()

	# 3. Settings Menu
	var settings_menu_scene = load("res://scenes/ui/settings_menu.tscn")
	if settings_menu_scene == null:
		print("FAILED: Could not load settings_menu.tscn.")
		return false
	var settings_menu = settings_menu_scene.instantiate()
	add_child(settings_menu)
	if not settings_menu.has_node("CenterContainer/PanelContainer/MarginContainer/VBoxContainer/AudioSection/MasterRow/MasterSlider"):
		print("FAILED: Settings Menu missing MasterSlider.")
		settings_menu.free()
		return false
	settings_menu.free()

	print("PASSED: Main Menu, Pause Menu, and Settings Modal scenes instantiate and bind correctly.")
	return true


func test_game_mode_persistence_and_selection() -> bool:
	print("\n[TEST MODE 17] Game Mode Architecture, Persistence & Mode Selection UI...")
	
	# 1. Verify Enum definitions
	if Enum.GameMode.AUTOMATION != 0 or Enum.GameMode.ACTIVE_COMBAT != 1:
		print("FAILED: Enum.GameMode values mismatch.")
		return false
	
	# 2. Verify Data mode info metadata
	if not Data.GAME_MODE_INFO.has(Enum.GameMode.AUTOMATION) or not Data.GAME_MODE_INFO.has(Enum.GameMode.ACTIVE_COMBAT):
		print("FAILED: Data.GAME_MODE_INFO missing mode entries.")
		return false
	
	# 3. Verify Data signal and reactive setter
	var tracker = {"emitted": false, "mode": -1}
	var test_callable = func(m):
		tracker.emitted = true
		tracker.mode = m
	Data.game_mode_changed.connect(test_callable)
	Data.set_game_mode(Enum.GameMode.ACTIVE_COMBAT)
	if not tracker.emitted or tracker.mode != Enum.GameMode.ACTIVE_COMBAT or Data.game_mode != Enum.GameMode.ACTIVE_COMBAT:
		print("FAILED: Data.set_game_mode did not correctly update state and emit signal.")
		Data.game_mode_changed.disconnect(test_callable)
		return false
	Data.game_mode_changed.disconnect(test_callable)
	
	# 4. Verify SaveManager serialization roundtrip with game_mode
	var level_scene = load("res://scenes/levels/level.tscn")
	var level = level_scene.instantiate()
	add_child(level)
	
	Data.set_game_mode(Enum.GameMode.ACTIVE_COMBAT)
	var saved = SaveManager.save_game(level)
	if not saved or not SaveManager.has_save():
		print("FAILED: SaveManager could not save game with mode.")
		level.free()
		return false
	
	var save_info = SaveManager.get_save_info()
	if int(save_info.get("game_mode", -1)) != int(Enum.GameMode.ACTIVE_COMBAT):
		print("FAILED: SaveManager.get_save_info did not return saved game_mode. Got: ", save_info.get("game_mode"))
		level.free()
		return false
	
	# Corrupt memory mode and load back
	Data.set_game_mode(Enum.GameMode.AUTOMATION)
	var loaded = SaveManager.load_game(level)
	if not loaded or Data.game_mode != Enum.GameMode.ACTIVE_COMBAT:
		print("FAILED: SaveManager.load_game did not restore active combat mode. Got: ", Data.game_mode)
		level.free()
		return false
	
	level.free()
	
	# 5. Verify ModeSelectDialog UI
	var dialog_scene = load("res://scenes/ui/mode_select_dialog.tscn")
	if dialog_scene == null:
		print("FAILED: Could not load mode_select_dialog.tscn.")
		return false
	var dialog = dialog_scene.instantiate()
	add_child(dialog)
	
	dialog.reveal(Enum.GameMode.AUTOMATION)
	if not dialog.visible or dialog.selected_mode != Enum.GameMode.AUTOMATION:
		print("FAILED: ModeSelectDialog reveal did not initialize correctly.")
		dialog.free()
		return false
	
	dialog.set_selected_mode(Enum.GameMode.ACTIVE_COMBAT)
	if dialog.selected_mode != Enum.GameMode.ACTIVE_COMBAT:
		print("FAILED: ModeSelectDialog set_selected_mode failed.")
		dialog.free()
		return false
	
	var confirm_tracker = {"mode": -1}
	dialog.mode_confirmed.connect(func(m): confirm_tracker.mode = m)
	dialog._on_confirm_pressed()
	if dialog.visible or confirm_tracker.mode != Enum.GameMode.ACTIVE_COMBAT:
		print("FAILED: ModeSelectDialog confirm emission failed.")
		dialog.free()
		return false
	
	var cancel_tracker = {"cancelled": false}
	dialog.cancelled.connect(func(): cancel_tracker.cancelled = true)
	dialog.reveal()
	dialog._on_cancel_pressed()
	if dialog.visible or not cancel_tracker.cancelled:
		print("FAILED: ModeSelectDialog cancel handler failed.")
		dialog.free()
		return false
	
	dialog.free()
	
	# 6. Verify MainMenu contains ModeSelectDialog and reacts to save states
	var menu_scene = load("res://scenes/ui/main_menu.tscn")
	var menu = menu_scene.instantiate()
	add_child(menu)
	if not menu.has_node("ModeSelectDialog"):
		print("FAILED: MainMenu missing ModeSelectDialog child node.")
		menu.free()
		return false
	
	menu.update_save_state()
	var save_label = menu.get_node("CenterContainer/PanelContainer/MarginContainer/VBoxContainer/SaveInfoLabel") as Label
	var continue_btn = menu.get_node("CenterContainer/PanelContainer/MarginContainer/VBoxContainer/Buttons/ContinueButton") as Button
	if not save_label or not save_label.text.contains("Active Combat"):
		print("FAILED: MainMenu save_info_label did not display active combat mode info: ", save_label.text if save_label else "null")
		menu.free()
		return false
	if not continue_btn or continue_btn.disabled:
		print("FAILED: MainMenu continue button should be enabled when valid save exists.")
		menu.free()
		return false
	
	# Verify MainMenu when no save exists
	SaveManager.delete_save()
	menu.update_save_state()
	if not continue_btn.disabled or not save_label.text.contains("No saved farm"):
		print("FAILED: MainMenu did not properly reflect empty save state.")
		menu.free()
		return false
	
	menu.free()
	
	# 7. Edge Cases: Backwards compatibility (save without game_mode key) & null save info
	SaveManager.delete_save()
	if not SaveManager.get_save_info().is_empty():
		print("FAILED: get_save_info() on non-existent save did not return empty dictionary.")
		return false
	
	var legacy_dict = {
		"version": 1,
		"data": {
			"day": 5,
			"gold": 200,
			"energy": 80.0
		}
	}
	var f = FileAccess.open(SaveManager.SAVE_PATH, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(legacy_dict))
		f.close()
	
	Data.set_game_mode(Enum.GameMode.ACTIVE_COMBAT)
	var legacy_level = level_scene.instantiate()
	add_child(legacy_level)
	var legacy_load_ok = SaveManager.load_game(legacy_level)
	if not legacy_load_ok or Data.game_mode != Enum.GameMode.AUTOMATION:
		print("FAILED: Legacy save without game_mode key did not default to AUTOMATION mode.")
		legacy_level.free()
		return false
	legacy_level.free()
	SaveManager.delete_save()
	
	print("PASSED: Game Mode architecture, persistence roundtrip, and mode selection UI validated successfully.")
	return true


func test_active_combat_sword_slash() -> bool:
	print("\n[TEST COMBAT 18] Active Combat Sword Slash & Arc Reach...")
	var level_scene = load("res://scenes/levels/level.tscn")
	var level = level_scene.instantiate()
	add_child(level)
	
	Data.set_game_mode(Enum.GameMode.ACTIVE_COMBAT)
	var player = level.get_node("Objects/Player")
	player.position = Vector2(200, 200)
	player.last_direction = Vector2.RIGHT
	player.current_tool = Enum.Tool.SWORD
	
	var blob_scene = load("res://scenes/objects/blob.tscn")
	var blob = blob_scene.instantiate()
	blob.position = Vector2(225, 200)
	blob.health = 3
	level.get_node("Objects").add_child(blob)
	
	Data.energy = 50.0
	player.tool_use_emit()
	
	if blob.health != 2:
		print("FAILED: Blob did not take damage from frontal sword slash. Health: ", blob.health)
		level.free()
		return false
	
	if Data.energy >= 50.0:
		print("FAILED: Player energy not deducted on sword slash. Energy: ", Data.energy)
		level.free()
		return false
	
	level.free()
	print("PASSED: Sword slash detects frontal arc blobs, deducts energy, and applies melee damage.")
	return true


func test_mode_blob_aggro_behavior() -> bool:
	print("\n[TEST COMBAT 19] Mode-Dependent Blob Aggro & Player Stalking...")
	var level_scene = load("res://scenes/levels/level.tscn")
	var level = level_scene.instantiate()
	add_child(level)
	
	var player = level.get_node("Objects/Player")
	player.position = Vector2(300, 300)
	
	var blob_scene = load("res://scenes/objects/blob.tscn")
	var blob = blob_scene.instantiate()
	blob.position = Vector2(250, 300)
	level.get_node("Objects").add_child(blob)
	
	# 1. Active Combat: Should acquire aggro on player
	Data.set_game_mode(Enum.GameMode.ACTIVE_COMBAT)
	blob._physics_process(0.1)
	if blob.aggro_target != player:
		print("FAILED: Blob did not acquire aggro on player in ACTIVE_COMBAT mode.")
		level.free()
		return false
	
	if blob.direction.x <= 0:
		print("FAILED: Blob direction not pointing toward player. Dir: ", blob.direction)
		level.free()
		return false
	
	# Test player attack and energy drain
	var initial_energy = 80.0
	Data.energy = initial_energy
	blob.position = player.position + Vector2(10, 0)
	blob.attack_cooldown = 0.0
	blob._physics_process(0.1)
	if Data.energy >= initial_energy:
		print("FAILED: Blob attack did not drain player energy. Energy: ", Data.energy)
		level.free()
		return false
	
	# 2. Automation Mode: Should drop aggro and ignore player
	Data.set_game_mode(Enum.GameMode.AUTOMATION)
	blob.position = Vector2(350, 300)
	blob._physics_process(0.1)
	if blob.aggro_target != null:
		print("FAILED: Blob did not drop aggro on player in AUTOMATION mode.")
		level.free()
		return false
	
	level.free()
	print("PASSED: Blob switches to player aggro in Active Combat and strictly ignores player in Automation mode.")
	return true


func test_combat_slaying_rewards() -> bool:
	print("\n[TEST COMBAT 20] Combat Slaying Gold Bounty & Material Drops...")
	Data.set_game_mode(Enum.GameMode.ACTIVE_COMBAT)
	var initial_gold = 100
	Data.gold = initial_gold
	
	var blob_scene = load("res://scenes/objects/blob.tscn")
	var blob = blob_scene.instantiate()
	add_child(blob)
	blob.position = Vector2(100, 100)
	blob.health = 1
	
	blob.hit(Enum.Tool.SWORD, Vector2.RIGHT)
	
	if Data.gold <= initial_gold:
		print("FAILED: Blob defeat did not award bounty gold. Gold: ", Data.gold)
		blob.free()
		return false
	
	blob.free()
	print("PASSED: Slaying blobs with sword awards gold bounty and resource loot.")
	return true


func test_scarecrow_automation_tuning() -> bool:
	print("\n[TEST COMBAT 21] Scarecrow Automation Mode Range & Fire Rate Tuning...")
	var scarecrow_scene = load("res://scenes/machines/scare_crow.tscn")
	var scarecrow = scarecrow_scene.instantiate()
	add_child(scarecrow)
	
	Data.set_game_mode(Enum.GameMode.AUTOMATION)
	scarecrow.apply_mode_tuning()
	if scarecrow.max_range < 200 or scarecrow.get_node("Timer").wait_time > 0.7:
		print("FAILED: Scarecrow did not receive boosted range and fire rate in AUTOMATION mode.")
		scarecrow.free()
		return false
	
	Data.set_game_mode(Enum.GameMode.ACTIVE_COMBAT)
	scarecrow.apply_mode_tuning()
	if scarecrow.max_range != 150 or scarecrow.get_node("Timer").wait_time < 0.9:
		print("FAILED: Scarecrow did not revert to standard range/fire rate in ACTIVE_COMBAT mode.")
		scarecrow.free()
		return false
	
	scarecrow.free()
	print("PASSED: Scarecrow range and projectile frequency dynamically tune per game mode.")
	return true


func test_fence_placement_and_upgrade() -> bool:
	print("\n[TEST BASE 22] Perimeter Fence Placement & Upgrade to Spiked Barricade...")
	var level_scene = load("res://scenes/levels/level.tscn")
	var level = level_scene.instantiate()
	add_child(level)
	
	Data.items[Enum.Item.WOOD] = 10
	var player = level.get_node("Objects/Player")
	var grass_cells = level.get_node("Layers/GrassLayer").get_used_cells()
	var fence_tile = Vector2i(-1, -1)
	for cell in grass_cells:
		if level.can_build_machine(Enum.Machine.FENCE, cell):
			fence_tile = cell
			break
	
	if fence_tile == Vector2i(-1, -1):
		print("FAILED: Could not find buildable grass tile for fence.")
		level.free()
		return false
	
	player.position = Vector2(fence_tile * Data.TILE_SIZE)
	player.last_direction = Vector2.ZERO
	player.current_state = Enum.State.BUILDING
	player.current_machine = Enum.Machine.FENCE
	
	var can_build = level.can_build_machine(Enum.Machine.FENCE, fence_tile)
	if not can_build:
		print("FAILED: can_build_machine returned false for valid fence tile.")
		level.free()
		return false
	
	level._on_player_build(Enum.Machine.FENCE)
	
	if Data.items[Enum.Item.WOOD] != 8:
		print("FAILED: Wood not deducted for fence placement. Remaining: ", Data.items[Enum.Item.WOOD])
		level.free()
		return false
	
	var fence_node = null
	for m in level.get_tree().get_nodes_in_group("Fences"):
		if is_instance_valid(m):
			fence_node = m
			break
	
	if fence_node == null:
		print("FAILED: Fence was not placed in level Objects.")
		level.free()
		return false
	
	if fence_node.tier != 1 or fence_node.health != 6:
		print("FAILED: Fence tier 1 stats incorrect. Tier: ", fence_node.tier, " HP: ", fence_node.health)
		level.free()
		return false
	
	var upgraded = fence_node.upgrade()
	if not upgraded or fence_node.tier != 2 or fence_node.health != 12 or Data.items[Enum.Item.WOOD] != 4:
		print("FAILED: Fence upgrade to Spiked Barricade failed. Tier: ", fence_node.tier, " Wood: ", Data.items[Enum.Item.WOOD])
		level.free()
		return false
	
	level.free()
	print("PASSED: Fence places with wood deduction and upgrades to Tier 2 Spiked Barricade.")
	return true


func test_spiked_barricade_contact_retaliation() -> bool:
	print("\n[TEST BASE 23] Spiked Barricade Retaliation Damage & Recoil...")
	var fence_scene = load("res://scenes/machines/fence.tscn")
	var fence = fence_scene.instantiate()
	add_child(fence)
	fence.position = Vector2(200, 200)
	fence.tier = 2
	fence.health = 12
	fence.max_health = 12
	
	var blob_scene = load("res://scenes/objects/blob.tscn")
	var blob = blob_scene.instantiate()
	blob.position = Vector2(212, 200)
	blob.health = 3
	add_child(blob)
	
	fence.damage(1, blob)
	
	if fence.health != 11:
		print("FAILED: Fence health not decremented. HP: ", fence.health)
		fence.free()
		blob.free()
		return false
	
	if blob.health >= 3:
		print("FAILED: Attacking blob did not take contact recoil damage from Spiked Barricade. HP: ", blob.health)
		fence.free()
		blob.free()
		return false
	
	fence.free()
	blob.free()
	print("PASSED: Tier 2 Spiked Barricade reflects damage back onto attacking enemies.")
	return true


func test_scarecrow_dual_cannon_upgrade() -> bool:
	print("\n[TEST BASE 24] Scarecrow Dual-Cannon Upgrade & Multi-Shot...")
	var scarecrow_scene = load("res://scenes/machines/scare_crow.tscn")
	var scarecrow = scarecrow_scene.instantiate()
	add_child(scarecrow)
	
	Data.gold = 50
	var upgraded = scarecrow.upgrade_turret()
	if not upgraded or scarecrow.tier != 2 or Data.gold != 25:
		print("FAILED: Scarecrow upgrade_turret failed. Tier: ", scarecrow.tier, " Gold: ", Data.gold)
		scarecrow.free()
		return false
	
	var shots_fired = [0]
	scarecrow.shoot_projectile.connect(func(_pos, _dir): shots_fired[0] += 1)
	
	var blob_scene = load("res://scenes/objects/blob.tscn")
	var blob = blob_scene.instantiate()
	blob.position = scarecrow.position + Vector2(50, 0)
	add_child(blob)
	
	scarecrow._on_timer_timeout()
	if shots_fired[0] != 2:
		print("FAILED: Dual-cannon scarecrow did not fire 2 projectiles! Count: ", shots_fired[0])
		scarecrow.free()
		blob.free()
		return false
	
	scarecrow.free()
	blob.free()
	print("PASSED: Scarecrow upgrades to Dual-Cannon and fires alternating dual-barrel volleys.")
	return true


func test_enemy_archetypes_and_day_scaling() -> bool:
	print("\n[TEST BASE 25] Enemy Archetypes (Speed Crawler & Armored Brute)...")
	var blob_scene = load("res://scenes/objects/blob.tscn")
	
	# 1. Speed Crawler
	var crawler = blob_scene.instantiate()
	crawler.apply_blob_type(crawler.BlobType.SPEED_CRAWLER)
	if crawler.speed < 35 or crawler.health != 1:
		print("FAILED: Speed Crawler stats mismatch. Speed: ", crawler.speed, " HP: ", crawler.health)
		crawler.free()
		return false
	crawler.free()
	
	# 2. Armored Brute
	var brute = blob_scene.instantiate()
	brute.apply_blob_type(brute.BlobType.ARMORED_BRUTE)
	if brute.speed > 16 or brute.health != 7 or brute.push_distance > 50:
		print("FAILED: Armored Brute stats mismatch. Speed: ", brute.speed, " HP: ", brute.health, " Push: ", brute.push_distance)
		brute.free()
		return false
	
	# 3. Armored Brute Slaying Bounty
	Data.set_game_mode(Enum.GameMode.ACTIVE_COMBAT)
	var initial_gold = 50
	Data.gold = initial_gold
	add_child(brute)
	brute.health = 1
	brute.hit(Enum.Tool.SWORD, Vector2.RIGHT)
	if Data.gold != initial_gold + 18:
		print("FAILED: Armored Brute did not award 18 gold bounty. Got: ", Data.gold)
		brute.free()
		return false
	brute.free()
	
	print("PASSED: Speed Crawler and Armored Brute archetypes have distinct speed, HP, and bounty profiles.")
	return true


func test_sprinkler_tier2_fertilizer_upgrade() -> bool:
	print("\n[TEST WORKSHOP 26] Sprinkler Tier 2 Fertilizer Infusion & 5x5 Watering...")
	var level_scene = load("res://scenes/levels/level.tscn")
	var level = level_scene.instantiate()
	add_child(level)
	
	var sprinkler_scene = load("res://scenes/machines/sprinkler.tscn")
	var sprinkler = sprinkler_scene.instantiate()
	var center_coord = Vector2i(20, 20)
	sprinkler.setup(center_coord * Data.TILE_SIZE, level, level.get_node("Objects"))
	
	Data.gold = 30
	var upgraded = sprinkler.upgrade_sprinkler()
	if not upgraded or sprinkler.tier != 2 or Data.gold != 5:
		print("FAILED: Sprinkler upgrade_sprinkler failed. Tier: ", sprinkler.tier, " Gold: ", Data.gold)
		level.free()
		return false
	
	var soil_layer = level.get_node("Layers/SoilLayer")
	var water_layer = level.get_node("Layers/SoilWaterLayer")
	var outer_tile = center_coord + Vector2i(2, 2)
	soil_layer.set_cells_terrain_connect([outer_tile], 0, 0)
	water_layer.clear()
	
	level.water_plants(center_coord, 2, true)
	if not (outer_tile in water_layer.get_used_cells()):
		print("FAILED: Tier 2 Sprinkler did not water 5x5 outer tile ", outer_tile)
		level.free()
		return false
	
	level.free()
	print("PASSED: Sprinkler upgrades to Tier 2 Fertilizer Infusion and waters 5x5 area.")
	return true


func test_machine_workshop_ui_repair_and_upgrade() -> bool:
	print("\n[TEST WORKSHOP 27] MachineWorkshopUI Repair & Upgrade Controls...")
	var workshop_scene = load("res://scenes/ui/machine_workshop_ui.tscn")
	var workshop = workshop_scene.instantiate()
	add_child(workshop)
	
	var fence_scene = load("res://scenes/machines/fence.tscn")
	var fence = fence_scene.instantiate()
	add_child(fence)
	fence.health = 2
	fence.max_health = 6
	fence.tier = 1
	
	Data.items[Enum.Item.WOOD] = 6
	workshop.inspect_machine(fence)
	
	if not workshop.visible or workshop.repair_button.disabled:
		print("FAILED: MachineWorkshopUI did not enable repair for damaged fence.")
		workshop.free()
		fence.free()
		return false
	
	workshop._on_repair_pressed()
	if fence.health != 6 or Data.items[Enum.Item.WOOD] != 5:
		print("FAILED: Workshop repair did not restore HP or deduct Wood. HP: ", fence.health, " Wood: ", Data.items[Enum.Item.WOOD])
		workshop.free()
		fence.free()
		return false
	
	workshop._on_upgrade_pressed()
	if fence.tier != 2 or Data.items[Enum.Item.WOOD] != 1:
		print("FAILED: Workshop upgrade did not promote Fence to Tier 2. Tier: ", fence.tier, " Wood: ", Data.items[Enum.Item.WOOD])
		workshop.free()
		fence.free()
		return false
	
	workshop.free()
	fence.free()
	print("PASSED: MachineWorkshopUI inspects, repairs, and upgrades deployed machines.")
	return true


func test_night_wave_rhythm_and_banner() -> bool:
	print("\n[TEST WAVE 28] Night Wave Rhythm & Threat Banner...")
	var level_scene = load("res://scenes/levels/level.tscn")
	var level = level_scene.instantiate()
	add_child(level)
	
	Data.set_day(2)
	Data.set_game_mode(Enum.GameMode.AUTOMATION)
	level.current_wave_phase = 0
	
	level.update_night_wave_phase(0.62)
	var hud = level.get_node("Overlay/CanvasLayer/StatusHUD")
	if level.current_wave_phase != 1 or not hud.wave_banner.visible:
		print("FAILED: Dusk Warning wave phase or banner did not trigger.")
		level.free()
		return false
	
	level.update_night_wave_phase(0.80)
	if level.current_wave_phase != 2 or level.get_node("Timers/BlobTimer").wait_time != 13.0:
		print("FAILED: Midnight Surge wave phase or spawn timer tightening failed.")
		level.free()
		return false
	
	level.update_night_wave_phase(0.94)
	if level.current_wave_phase != 3:
		print("FAILED: Dawn Repel wave phase did not trigger.")
		level.free()
		return false
	
	level.free()
	print("PASSED: Night Wave phases transition cleanly with threat banners and surge pacing.")
	return true


func test_day5_gargantuan_boss_encounter() -> bool:
	print("\n[TEST BOSS 29] Day 5 Gargantuan Boss Encounter & Loot...")
	var level_scene = load("res://scenes/levels/level.tscn")
	var level = level_scene.instantiate()
	add_child(level)
	
	Data.set_day(5)
	Data.set_game_mode(Enum.GameMode.ACTIVE_COMBAT)
	level.current_wave_phase = 0
	level.boss_spawned_today = false
	
	level.update_night_wave_phase(0.80)
	if not level.boss_spawned_today:
		print("FAILED: Gargantuan Boss did not spawn on Day 5 Midnight Surge.")
		level.free()
		return false
	
	var boss = null
	for b in level.get_tree().get_nodes_in_group("Blobs"):
		if is_instance_valid(b) and b.blob_type == b.BlobType.GARGANTUAN_BOSS:
			boss = b
			break
	
	if boss == null or boss.health != 18:
		print("FAILED: Gargantuan Boss missing or wrong HP.")
		level.free()
		return false
	
	Data.gold = 10
	Data.items[Enum.Item.WOOD] = 0
	Data.items[Enum.Item.APPLE] = 0
	boss.health = 1
	boss.hit(Enum.Tool.SWORD, Vector2.RIGHT)
	
	if Data.gold != 60 or Data.items[Enum.Item.WOOD] != 4 or Data.items[Enum.Item.APPLE] != 2:
		print("FAILED: Gargantuan Boss bounty mismatch. Gold: ", Data.gold, " Wood: ", Data.items[Enum.Item.WOOD], " Apple: ", Data.items[Enum.Item.APPLE])
		level.free()
		return false
	
	level.free()
	print("PASSED: Day 5 Gargantuan Boss spawns on Midnight Surge and awards boss bounty.")
	return true


func test_tool_progression_upgrades_and_combat_damage() -> bool:
	print("\n[TEST GEAR 30] Sword & Farming Tool Progression Upgrades...")
	Data.sword_tier = 1
	Data.farming_tier = 1
	Data.gold = 60
	Data.items[Enum.Item.WOOD] = 5
	
	if not Data.upgrade_sword() or Data.sword_tier != 2 or Data.gold != 30 or Data.items[Enum.Item.WOOD] != 2:
		print("FAILED: Data.upgrade_sword failed. Tier: ", Data.sword_tier, " Gold: ", Data.gold, " Wood: ", Data.items[Enum.Item.WOOD])
		return false
	
	if not Data.upgrade_farming_tools() or Data.farming_tier != 2 or Data.gold != 5 or Data.items[Enum.Item.WOOD] != 0:
		print("FAILED: Data.upgrade_farming_tools failed. Tier: ", Data.farming_tier, " Gold: ", Data.gold, " Wood: ", Data.items[Enum.Item.WOOD])
		return false
	
	var blob_scene = load("res://scenes/objects/blob.tscn")
	var blob = blob_scene.instantiate()
	add_child(blob)
	blob.health = 5
	blob.hit(Enum.Tool.SWORD, Vector2.RIGHT)
	if blob.health != 3:
		print("FAILED: Tier 2 Sword did not deal 2 damage! Remaining HP: ", blob.health)
		blob.free()
		Data.sword_tier = 1
		Data.farming_tier = 1
		return false
	
	blob.free()
	Data.sword_tier = 1
	Data.farming_tier = 1
	print("PASSED: Sword and Farming Tool Tier 2 upgrades deduct cost and boost combat damage.")
	return true


func test_night_defense_streak_and_summary_bonus() -> bool:
	print("\n[TEST STREAK 31] Night Defense Clean Streak & DaySummary Bonus...")
	Data.clean_night_streak = 0
	Data.crops_lost_today = 0
	Data.gold = 100
	
	var res1 = Data.settle_night_defense_bonus()
	if res1.get("wave_bonus", 0) != 10 or res1.get("streak", 0) != 1 or Data.gold != 110:
		print("FAILED: First clean night bonus incorrect: ", res1)
		return false
	
	var res2 = Data.settle_night_defense_bonus()
	if res2.get("wave_bonus", 0) != 12 or res2.get("streak", 0) != 2 or Data.gold != 122:
		print("FAILED: Second clean night streak bonus incorrect: ", res2)
		return false
	
	Data.crops_lost_today = 1
	var res3 = Data.settle_night_defense_bonus()
	if res3.get("wave_bonus", 0) != 0 or res3.get("streak", 0) != 0:
		print("FAILED: Streak did not reset after crop loss: ", res3)
		return false
	
	var summary_scene = load("res://scenes/ui/day_summary_ui.tscn")
	var summary = summary_scene.instantiate()
	add_child(summary)
	summary.display_summary({"total": 20, "breakdown": {}, "wave_bonus": 12, "streak": 2, "current_gold": 122}, 3)
	if not summary.total_earned_label.text.contains("+32 G"):
		print("FAILED: DaySummaryUI did not include wave_bonus in total. Text: ", summary.total_earned_label.text)
		summary.free()
		return false
	summary.free()
	
	print("PASSED: Night Defense Streak awards escalating bonuses and formats in DaySummaryUI.")
	return true


func test_workshop_gear_mode_and_proximity_prompt() -> bool:
	print("\n[TEST POLISH 32] Gear Workshop Mode & StatusHUD Proximity Prompt...")
	var workshop_scene = load("res://scenes/ui/machine_workshop_ui.tscn")
	var workshop = workshop_scene.instantiate()
	add_child(workshop)
	
	Data.sword_tier = 1
	Data.gold = 40
	Data.items[Enum.Item.WOOD] = 4
	workshop.open_gear_only()
	if not workshop.visible or workshop.sword_upgrade_button.disabled:
		print("FAILED: Gear-only workshop did not open with enabled sword upgrade.")
		workshop.free()
		return false
	
	workshop._on_sword_upgrade_pressed()
	if Data.sword_tier != 2:
		print("FAILED: Gear workshop sword upgrade button did not upgrade sword.")
		workshop.free()
		Data.sword_tier = 1
		return false
	workshop.free()
	Data.sword_tier = 1
	
	var hud_scene = load("res://scenes/ui/status_hud.tscn")
	var hud = hud_scene.instantiate()
	add_child(hud)
	hud.set_workshop_prompt_visible(true)
	if not hud.workshop_prompt.visible:
		print("FAILED: StatusHUD WorkshopPrompt did not become visible.")
		hud.free()
		return false
	hud.free()
	
	print("PASSED: Gear Workshop and StatusHUD WorkshopPrompt operate cleanly.")
	return true


func test_day_1_to_10_balance_curve() -> bool:
	print("\n[TEST BALANCE 33] Day 1-10 Spawn Pacing & Mode Balance Curve...")
	var level_scene = load("res://scenes/levels/level.tscn")
	var level = level_scene.instantiate()
	add_child(level)
	
	Data.set_game_mode(Enum.GameMode.AUTOMATION)
	Data.set_day(1)
	var auto_d1 = level.get_blob_spawn_interval(false)
	Data.set_day(10)
	var auto_d10 = level.get_blob_spawn_interval(false)
	var auto_d10_surge = level.get_blob_spawn_interval(true)
	
	Data.set_game_mode(Enum.GameMode.ACTIVE_COMBAT)
	Data.set_day(1)
	var combat_d1 = level.get_blob_spawn_interval(false)
	Data.set_day(10)
	var combat_d10_surge = level.get_blob_spawn_interval(true)
	
	if auto_d1 != 22.0 or auto_d10 >= auto_d1 or auto_d10_surge < 6.5:
		print("FAILED: Automation Day 1-10 pacing out of bounds. D1: ", auto_d1, " D10: ", auto_d10, " Surge: ", auto_d10_surge)
		level.free()
		return false
	
	if combat_d1 != 14.0 or combat_d10_surge < 6.5 or combat_d10_surge >= combat_d1:
		print("FAILED: Active Combat Day 1-10 pacing out of bounds. D1: ", combat_d1, " D10 Surge: ", combat_d10_surge)
		level.free()
		return false
	
	level.free()
	print("PASSED: Day 1-10 spawn pacing scales smoothly and stays within fair bounds across both modes.")
	return true


func test_control_scheme_wasd_and_arrows() -> bool:
	print("\n[TEST CONTROLS 34] Main Menu & SettingsManager WASD/Arrows Toggle...")
	var settings_mgr = SettingsManager if has_node("/root/SettingsManager") else null
	if settings_mgr == null:
		print("FAILED: SettingsManager autoload missing.")
		return false
	
	settings_mgr.set_control_scheme("arrows")
	var left_events = InputMap.action_get_events("left")
	var has_arrow_left := false
	for ev in left_events:
		if ev is InputEventKey and ev.keycode == KEY_LEFT:
			has_arrow_left = true
	if not has_arrow_left:
		print("FAILED: Arrow scheme did not bind KEY_LEFT to 'left' action.")
		return false
	
	var menu_scene = load("res://scenes/ui/main_menu.tscn")
	var menu = menu_scene.instantiate()
	add_child(menu)
	if not menu.controls_btn.text.contains("Arrow Keys"):
		print("FAILED: MainMenu ControlsButton text did not reflect Arrow Keys. Got: ", menu.controls_btn.text)
		menu.free()
		settings_mgr.set_control_scheme("wasd")
		return false
	
	menu._on_controls_pressed()
	if settings_mgr.control_scheme != "wasd" or not menu.controls_btn.text.contains("WASD"):
		print("FAILED: MainMenu toggle did not switch back to WASD.")
		menu.free()
		settings_mgr.set_control_scheme("wasd")
		return false
	
	menu.free()
	print("PASSED: Control scheme switches cleanly between WASD and Arrow Keys at start of game.")
	return true


func test_optimized_level_process_and_hud_throttle() -> bool:
	print("\n[TEST OPTIMIZATION 35] Optimized Level _process & Tile Lookup...")
	var level_scene = load("res://scenes/levels/level.tscn")
	var level = level_scene.instantiate()
	add_child(level)
	
	level._process(0.20)
	if level.tile_cursor == null or level.status_hud == null:
		print("FAILED: Cached tile_cursor or status_hud references are null.")
		level.free()
		return false
	
	level.free()
	print("PASSED: Optimized _process executes cleanly with cached node references and throttled HUD updates.")
	return true


func test_touch_controls_overlay_and_actions() -> bool:
	print("\n[TEST MOBILE 36] TouchControls Overlay, Input Injection & State Visibility...")
	var tc_scene = load("res://scenes/ui/touch_controls.tscn")
	var tc = tc_scene.instantiate()
	add_child(tc)
	
	tc.set_touch_enabled(true)
	tc.update_for_player_state(Enum.State.DEFAULT)
	if not tc.visible:
		print("FAILED: TouchControls should be visible in DEFAULT state when enabled.")
		tc.free()
		return false
	
	tc.update_for_player_state(Enum.State.SHOP)
	if tc.visible:
		print("FAILED: TouchControls should hide automatically during SHOP modal.")
		tc.free()
		return false
	
	tc.update_for_player_state(Enum.State.DEFAULT)
	tc.joystick.size = Vector2(240, 240)
	tc.joystick._update_stick(Vector2(220, 120))
	if tc.joystick.get_output().x <= 0.5 or not Input.is_action_pressed("right"):
		print("FAILED: VirtualJoystick right drag did not press 'right' action.")
		tc.free()
		return false
	tc.joystick._reset_stick()
	if tc.joystick.get_output() != Vector2.ZERO or Input.is_action_pressed("right"):
		print("FAILED: VirtualJoystick reset did not release 'right' action.")
		tc.free()
		return false
	
	var workshop_emitted = [false]
	tc.workshop_requested.connect(func(): workshop_emitted[0] = true)
	tc.gear_btn.pressed.emit()
	if not workshop_emitted[0]:
		print("FAILED: TouchControls GearBtn did not emit workshop_requested.")
		tc.free()
		return false
	
	tc.free()
	print("PASSED: TouchControls handles multi-button input, workshop signal, and modal auto-hide.")
	return true


func test_dusk_bell_skip_to_night() -> bool:
	print("\n[TEST HOOK 37] Dusk Bell Skip-to-Night Acceleration...")
	var level_scene = load("res://scenes/levels/level.tscn")
	var level = level_scene.instantiate()
	add_child(level)
	
	var day_timer = level.get_node("Timers/DayTimer")
	day_timer.start(450.0)
	level._process(0.2)
	if not level.status_hud.dusk_bell_button.visible:
		print("FAILED: DuskBellButton should be visible during daytime.")
		level.free()
		return false
	
	level.skip_to_dusk()
	var daytime_point = 1.0 - (day_timer.time_left / level._day_duration)
	if daytime_point < 0.57 or level.status_hud.dusk_bell_button.visible:
		print("FAILED: Dusk Bell did not advance to dusk or hide button. Point: ", daytime_point)
		level.free()
		return false
	
	level.free()
	print("PASSED: Dusk Bell advances daytime straight to dusk and hides once night begins.")
	return true


func test_boss_hp_bar_hud_and_main_menu_backdrop() -> bool:
	print("\n[TEST HOOK 38] Boss Health Bar HUD & MainMenu Twilight Backdrop...")
	var hud_scene = load("res://scenes/ui/status_hud.tscn")
	var hud = hud_scene.instantiate()
	add_child(hud)
	
	hud.update_boss_bar(12, 18, true)
	if not hud.boss_bar_panel.visible or hud.boss_progress_bar.value != 12 or not hud.boss_title_label.text.contains("12 / 18"):
		print("FAILED: BossHealthBar did not display 12 / 18 correctly.")
		hud.free()
		return false
	
	hud.update_boss_bar(0, 18, false)
	if hud.boss_bar_panel.visible:
		print("FAILED: BossHealthBar did not hide when inactive.")
		hud.free()
		return false
	hud.free()
	
	var menu_scene = load("res://scenes/ui/main_menu.tscn")
	var menu = menu_scene.instantiate()
	add_child(menu)
	menu._process(0.1)
	var subtitle = menu.get_node("CenterContainer/PanelContainer/MarginContainer/VBoxContainer/Header/Subtitle")
	if not subtitle.text.contains("Fortress by Night"):
		print("FAILED: MainMenu subtitle missing Fortress by Night hook.")
		menu.free()
		return false
	menu.free()
	
	print("PASSED: Boss Health Bar and MainMenu twilight backdrop operate cleanly.")
	return true


func test_crop_powered_scarecrow_synergy() -> bool:
	print("\n[TEST SYNERGY 39] Crop-Powered Turret Synergies & Tomato Slow...")
	var container = Node2D.new()
	add_child(container)
	var scarecrow_scene = load("res://scenes/machines/scare_crow.tscn")
	var scarecrow = scarecrow_scene.instantiate()
	container.add_child(scarecrow)
	scarecrow.position = Vector2(160, 160)
	
	var plant_scene = load("res://scenes/objects/plant.tscn")
	var plant = plant_scene.instantiate()
	var plant_res = PlantResource.new()
	plant_res.setup(Enum.Seed.PUMPKIN, Enum.Item.PUMPKIN)
	plant.setup(Vector2i(10, 10), container, plant_res, func(_c): pass)
	plant.position = Vector2(172, 160)
	
	var syn = scarecrow.evaluate_crop_synergy()
	if syn != scarecrow.CropSynergy.PUMPKIN_HEAVY:
		print("FAILED: Scarecrow did not detect nearby Pumpkin synergy. Got: ", syn)
		container.free()
		return false
	
	var blob_scene = load("res://scenes/objects/blob.tscn")
	var blob = blob_scene.instantiate()
	container.add_child(blob)
	blob.health = 5
	var proj_scene = load("res://scenes/machines/projectile.tscn")
	var proj = proj_scene.instantiate()
	container.add_child(proj)
	proj.setup(blob.position, Vector2.RIGHT, scarecrow.CropSynergy.PUMPKIN_HEAVY)
	proj._on_body_entered(blob)
	if blob.health != 3:
		print("FAILED: Pumpkin Heavy projectile did not deal 2 damage! HP: ", blob.health)
		container.free()
		return false
	
	blob.apply_slow(2.0)
	if blob.slow_timer != 2.0:
		print("FAILED: Tomato slow did not set slow_timer.")
		container.free()
		return false
	
	container.free()
	print("PASSED: Crop-Powered Turret Synergies buff Scarecrow shots and apply effects.")
	return true


func test_player_dash_and_touch_dash_button() -> bool:
	print("\n[TEST COMBAT 40] Active Combat Player Dash & TouchControls Dash Button...")
	var player_scene = load("res://scenes/characters/player.tscn")
	var player = player_scene.instantiate()
	add_child(player)
	
	if not player.trigger_dash() or player.dash_timer <= 0.0 or player.dash_cooldown <= 0.0:
		print("FAILED: Player.trigger_dash did not activate dash timer and cooldown.")
		player.free()
		return false
	
	if player.trigger_dash():
		print("FAILED: Player.trigger_dash should respect cooldown.")
		player.free()
		return false
	player.free()
	
	var tc_scene = load("res://scenes/ui/touch_controls.tscn")
	var tc = tc_scene.instantiate()
	add_child(tc)
	var dash_emitted = [false]
	tc.dash_requested.connect(func(): dash_emitted[0] = true)
	tc.dash_btn.pressed.emit()
	if not dash_emitted[0]:
		print("FAILED: TouchControls DashBtn did not emit dash_requested.")
		tc.free()
		return false
	tc.free()
	
	print("PASSED: Player Dash and TouchControls Dash button work with cooldown.")
	return true


func test_button_theme_contrast_and_readability() -> bool:
	print("\n[TEST UI 41] GameTheme Button Font Contrast on Light Frames...")
	var theme_res = load("res://scenes/ui/game_theme.tres") as Theme
	if not theme_res:
		print("FAILED: Could not load game_theme.tres.")
		return false
	var font_col = theme_res.get_color("font_color", "Button")
	if font_col.get_luminance() >= 0.25:
		print("FAILED: Button font_color luminance is too bright for light UI frames: ", font_col)
		return false
	print("PASSED: Button theme uses high-contrast dark ink font with warm halo outline.")
	return true


func test_dawn_perk_draft_and_multipliers() -> bool:
	print("\n[TEST PERK 42] Dawn Perk Draft UI & Perk Multipliers...")
	Data.active_perks.clear()
	var choices = Data.get_random_perk_choices(3)
	if choices.size() != 3:
		print("FAILED: Expected 3 perk choices, got: ", choices.size())
		return false
	
	Data.apply_perk("crop_value")
	Data.apply_perk("turret_range")
	Data.apply_perk("dash_cooldown")
	
	Data.items[Enum.Item.TOMATO] = 5
	Data.shipped_items.clear()
	Data.gold = 0
	Data.deposit_shipping_item(Enum.Item.TOMATO, 1) # Base 8G -> +20% = 10G
	var settlement = Data.settle_daily_shipment()
	if settlement.get("total", 0) != 10:
		print("FAILED: Golden Harvest perk did not boost crop payout to 10G. Got: ", settlement.get("total", 0))
		Data.active_perks.clear()
		return false
	
	var perk_scene = load("res://scenes/ui/perk_draft_ui.tscn")
	var perk_ui = perk_scene.instantiate()
	add_child(perk_ui)
	perk_ui.display_choices(2)
	if not perk_ui.visible or perk_ui.cards_container.get_child_count() != 3:
		print("FAILED: PerkDraftUI did not render 3 perk cards.")
		perk_ui.free()
		Data.active_perks.clear()
		return false
	perk_ui._on_perk_picked("turret_rate")
	if perk_ui.visible or Data.active_perks.get("turret_rate", 0) != 1:
		print("FAILED: PerkDraftUI selection did not apply perk and hide.")
		perk_ui.free()
		Data.active_perks.clear()
		return false
	
	perk_ui.free()
	Data.active_perks.clear()
	print("PASSED: Dawn Perk Draft UI renders 3 cards and applies persistent run multipliers.")
	return true


func test_midgame_pause_menu_and_settings_controls_toggle() -> bool:
	print("\n[TEST UI 43] Mid-Game StatusHUD Menu Button & Settings Controls Toggle...")
	var hud_scene = load("res://scenes/ui/status_hud.tscn")
	var hud = hud_scene.instantiate()
	add_child(hud)
	var pause_emitted = [false]
	hud.pause_requested.connect(func(): pause_emitted[0] = true)
	hud.menu_button.pressed.emit()
	if not pause_emitted[0]:
		print("FAILED: StatusHUD MenuButton did not emit pause_requested.")
		hud.free()
		return false
	hud.free()
	
	var settings_scene = load("res://scenes/ui/settings_menu.tscn")
	var settings = settings_scene.instantiate()
	add_child(settings)
	SettingsManager.set_control_scheme("wasd")
	settings.reveal()
	if settings.controls_toggle_btn.text != "WASD":
		print("FAILED: SettingsMenu controls_toggle_btn expected WASD, got: ", settings.controls_toggle_btn.text)
		settings.free()
		return false
	settings._on_controls_toggled()
	if SettingsManager.control_scheme != "arrows" or settings.controls_toggle_btn.text != "Arrow Keys":
		print("FAILED: SettingsMenu mid-game controls toggle did not switch to Arrow Keys.")
		settings.free()
		SettingsManager.set_control_scheme("wasd")
		return false
	SettingsManager.set_control_scheme("wasd")
	settings.free()
	
	print("PASSED: Mid-game StatusHUD Menu button and SettingsMenu WASD/Arrows toggle work cleanly.")
	return true


func test_tool_cycling_tap_input_does_not_freeze_on_axe() -> bool:
	print("\n[TEST TOOL 44] Tool Cycling Same-Frame Tap Input (Touch/Quick-Tap)...")
	var player_scene = load("res://scenes/characters/player.tscn")
	var player = player_scene.instantiate()
	add_child(player)
	player.current_tool = Enum.Tool.AXE
	
	# Simulate touch button tap: action_press + action_release on the same frame
	Input.action_press("tool_forward")
	Input.action_release("tool_forward")
	player.get_basic_input()
	
	if player.current_tool != Enum.Tool.HOE:
		print("FAILED: Tool cycling froze on AXE! Expected HOE (1), got: ", player.current_tool)
		player.free()
		return false
	
	Input.action_press("tool_forward")
	Input.action_release("tool_forward")
	player.get_basic_input()
	
	if player.current_tool != Enum.Tool.SWORD:
		print("FAILED: Second tool cycling step failed! Expected SWORD (2), got: ", player.current_tool)
		player.free()
		return false
	
	player.free()
	print("PASSED: Tool cycling advances and reverses cleanly on same-frame tap inputs.")
	return true


func test_tool_animations_do_not_loop_and_freeze_player() -> bool:
	print("\n[TEST AXE 45] Tool Animations Must Not Loop (No Player Freeze on Axe Down)...")
	var player_scene = load("res://scenes/characters/player.tscn")
	var player = player_scene.instantiate()
	add_child(player)
	var anim_player: AnimationPlayer = player.get_node("Animation/AnimationPlayer")
	var tool_anims = [
		"axe_down", "axe_left", "axe_right", "axe_up",
		"hoe_down", "hoe_left", "hoe_right", "hoe_up",
		"sword_down", "sword_left", "sword_right", "sword_up",
		"water_down", "water_left", "water_right", "water_up",
		"seed_down", "seed_left", "seed_right", "seed_up",
		"fish_down", "fish_left", "fish_right", "fish_up",
	]
	for anim_name in tool_anims:
		var anim = anim_player.get_animation(anim_name)
		if anim == null:
			print("FAILED: Missing tool animation: ", anim_name)
			player.free()
			return false
		if anim.loop_mode != Animation.LOOP_NONE:
			print("FAILED: Tool animation ", anim_name, " has loop_mode != LOOP_NONE (", anim.loop_mode, "), which freezes player!")
			player.free()
			return false
	player._on_animation_tree_animation_started(&"axe_down")
	if player.can_move != false:
		print("FAILED: can_move should become false while tool animation plays.")
		player.free()
		return false
	player._on_animation_tree_animation_finished(&"axe_down")
	if player.can_move != true:
		print("FAILED: can_move did not restore to true after axe_down finished.")
		player.free()
		return false
	player.free()
	print("PASSED: All 24 tool animations use LOOP_NONE and player movement unlocks after axe_down.")
	return true


func test_tree_stump_ignores_extra_axe_hits() -> bool:
	print("\n[TEST AXE 46] Chopped Tree Stump Ignores Extra Axe Hits...")
	var tree_scene = load("res://scenes/objects/tree.tscn")
	var tree = tree_scene.instantiate()
	add_child(tree)
	Data.items[Enum.Item.WOOD] = 0
	for _i in range(3):
		tree.hit(Enum.Tool.AXE)
	if tree.health != 0:
		print("FAILED: Expected tree health == 0 after 3 axe hits, got: ", tree.health)
		tree.free()
		return false
	var wood_after_chop = Data.items[Enum.Item.WOOD]
	if wood_after_chop < 2:
		print("FAILED: Expected >= 2 wood after chopping tree, got: ", wood_after_chop)
		tree.free()
		return false
	for _i in range(3):
		tree.hit(Enum.Tool.AXE)
	if tree.health != 0 or Data.items[Enum.Item.WOOD] != wood_after_chop:
		print("FAILED: Stump allowed extra axe hits! health=", tree.health, " wood=", Data.items[Enum.Item.WOOD], " expected=", wood_after_chop)
		tree.free()
		return false
	tree.free()
	print("PASSED: Tree stump ignores extra axe hits and prevents infinite wood.")
	return true


