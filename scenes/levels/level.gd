extends Node2D

var plant_scene = preload("res://scenes/objects/plant.tscn")
var plant_info_scene = preload("res://scenes/ui/plant_info.tscn")
var floating_text_scene = preload("res://scenes/ui/floating_text.tscn")
var projectile_scene = preload("res://scenes/machines/projectile.tscn")
var blob_scene = preload("res://scenes/objects/blob.tscn")
var slash_effect_scene = preload("res://scenes/vfx/slash_effect.tscn")
var machine_scenes = {
	Enum.Machine.SPRINKLER: preload("res://scenes/machines/sprinkler.tscn"),
	Enum.Machine.SCARECROW: preload("res://scenes/machines/scare_crow.tscn"),
	Enum.Machine.FISHER: preload("res://scenes/machines/fisher.tscn"),
	Enum.Machine.FENCE: preload("res://scenes/machines/fence.tscn")}
var used_cells: Array[Vector2i]
var current_wave_phase: int = 0
var boss_spawned_today: bool = false
var raining: bool:
	set(value):
		raining = value
		$Layers/RainFloorParticles.emitting = value
		$Overlay/RainDropsParticles.emitting = value
		$Music/Rain.playing = value
@onready var player = $Objects/Player
@onready var day_transition_material = $Overlay/CanvasLayer/DayTransitionLayer.material
@onready var tile_cursor = $Overlay.get_node_or_null("TileCursor")
@onready var status_hud = $Overlay/CanvasLayer.get_node_or_null("StatusHUD")
@onready var touch_controls = $Overlay/CanvasLayer.get_node_or_null("TouchControls")
var _hud_refresh_timer: float = 0.0
var _day_duration: float = 450.0
var pending_projectile_synergy: int = 0
@export var daytime_color: Gradient
@export var rain_color: Color
@export var volume_curve: Curve

const MACHINE_PREVIEW_TEXTURES = {
	Enum.Machine.SPRINKLER: {'texture':preload("res://graphics/icons/sprinkler.png"), 'offset': Vector2i(0,0)},
	Enum.Machine.FISHER: {'texture':preload("res://graphics/icons/fisher.png"), 'offset': Vector2i(0,-4)},
	Enum.Machine.SCARECROW: {'texture':preload("res://graphics/icons/scarecrow.png"), 'offset': Vector2i(0,-4)},
	Enum.Machine.FENCE: {'texture':preload("res://graphics/icons/wood.png"), 'offset': Vector2i(0,0)},
	Enum.Machine.DELETE: {'texture':preload("res://graphics/icons/delete.png"), 'offset': Vector2i(0,0)}}


func _on_player_tool_use(tool: Enum.Tool, pos: Vector2) -> void:
	var grid_coord: Vector2i = Vector2i(floor(pos.x / float(Data.TILE_SIZE)), floor(pos.y / float(Data.TILE_SIZE)))
	var has_soil = grid_coord in $Layers/SoilLayer.get_used_cells()
	match tool:
		Enum.Tool.HOE:
			var tiles_to_till = [grid_coord]
			if Data.farming_tier >= 2:
				var next_dir = Vector2i(roundi(player.last_direction.x), roundi(player.last_direction.y))
				if next_dir != Vector2i.ZERO:
					tiles_to_till.append(grid_coord + next_dir)
			for t_coord in tiles_to_till:
				var cell = $Layers/GrassLayer.get_cell_tile_data(t_coord) as TileData
				if cell and cell.get_custom_data('farmable'):
					$Layers/SoilLayer.set_cells_terrain_connect([t_coord], 0, 0)
					Data.request_camera_shake(0.12)
					Data.spawn_floating_text("Tilled", Vector2(t_coord * Data.TILE_SIZE) + Vector2(8, 8), Color(0.8, 0.7, 0.4))
					if Data.tutorial_step == 2:
						Data.advance_tutorial(2)
				if raining:
					$Layers/SoilWaterLayer.set_cell(t_coord, 0, Vector2i(randi_range(0,2),0))
		Enum.Tool.WATER:
			var tiles_to_water = [grid_coord]
			if Data.farming_tier >= 2:
				var next_dir = Vector2i(roundi(player.last_direction.x), roundi(player.last_direction.y))
				if next_dir != Vector2i.ZERO:
					tiles_to_water.append(grid_coord + next_dir)
			for w_coord in tiles_to_water:
				if w_coord in $Layers/SoilLayer.get_used_cells():
					$Layers/SoilWaterLayer.set_cell(w_coord, 0, Vector2i(randi_range(0,2),0))
					Data.request_camera_shake(0.08)
					Data.spawn_floating_text("Watered", Vector2(w_coord * Data.TILE_SIZE) + Vector2(8, 8), Color(0.35, 0.8, 1.0))
					if Data.tutorial_step == 3:
						Data.advance_tutorial(3)
		Enum.Tool.FISH:
			if not grid_coord in $Layers/GrassLayer.get_used_cells():
				$Objects/Player.start_fishing()
		Enum.Tool.SEED:
			if has_soil and grid_coord not in used_cells:
				var selected_item = {
					Enum.Seed.TOMATO: Enum.Item.TOMATO,
					Enum.Seed.WHEAT: Enum.Item.WHEAT,
					Enum.Seed.CORN: Enum.Item.CORN,
					Enum.Seed.PUMPKIN: Enum.Item.PUMPKIN,
				}[player.current_seed]
				
				if Data.items[selected_item] > 0:
					Data.change_item(selected_item, -1)
					var plant_res = PlantResource.new()
					plant_res.setup($Objects/Player.current_seed, selected_item)
					var plant = plant_scene.instantiate()
					plant.setup(grid_coord, $Objects, plant_res, plant_death)
					used_cells.append(grid_coord)
					Data.request_camera_shake(0.1)
					Data.spawn_floating_text("Planted", Vector2(grid_coord * Data.TILE_SIZE) + Vector2(8, 8), Color(0.5, 0.95, 0.35))
					
					var plant_info = plant_info_scene.instantiate()
					plant_info.setup(plant_res)
					$Overlay/CanvasLayer/PlantInfoContainer.add(plant_info)
					if Data.tutorial_step == 4:
						Data.advance_tutorial(4)
				
		Enum.Tool.AXE:
			for object in get_tree().get_nodes_in_group('Objects'):
				if is_instance_valid(object) and object.position.distance_to(pos) < 20:
					if object.has_method("hit"):
						object.hit(tool)
		Enum.Tool.SWORD:
			spawn_slash_effect(player.position + player.last_direction * 14.0, player.last_direction)
			Data.request_camera_shake(0.2)
			
			var player_facing = player.last_direction.normalized()
			var attack_origin = player.position
			var attack_reach = 46.0 if Data.sword_tier >= 2 else 38.0
			
			for blob in get_tree().get_nodes_in_group('Blobs'):
				if is_instance_valid(blob) and blob.get("active") != false:
					var to_blob = blob.position - attack_origin
					var dist = to_blob.length()
					if dist <= attack_reach:
						var dot = player_facing.dot(to_blob.normalized()) if dist > 0.1 else 1.0
						if dot > -0.25 or dist < 18.0:
							blob.hit(Enum.Tool.SWORD, player_facing)
			
			for object in get_tree().get_nodes_in_group('Objects'):
				if is_instance_valid(object) and not object.is_in_group('Blobs') and object.position.distance_to(pos) < 22:
					if object.has_method("hit"):
						object.hit(tool)


func spawn_slash_effect(spawn_pos: Vector2, swing_dir: Vector2) -> void:
	if not slash_effect_scene:
		return
	var slash = slash_effect_scene.instantiate()
	slash.position = spawn_pos
	slash.rotation = swing_dir.angle()
	$Objects.add_child(slash)


func _on_player_diagnose() -> void:
	$Overlay/CanvasLayer/PlantInfoContainer.visible = not $Overlay/CanvasLayer/PlantInfoContainer.visible


func _on_player_day_change() -> void:
	day_restart()


func can_build_machine(m_type: int, tile: Vector2i) -> bool:
	if m_type == Enum.Machine.DELETE:
		for machine in get_tree().get_nodes_in_group('Machines'):
			if is_instance_valid(machine) and machine.get("coord") == tile:
				return true
		return false
	
	for existing in get_tree().get_nodes_in_group('Machines'):
		if is_instance_valid(existing) and existing.get("coord") == tile:
			return false
	
	var grass_layer = $Layers/GrassLayer as TileMapLayer
	if not grass_layer:
		return false
	var tile_data = grass_layer.get_cell_tile_data(tile) as TileData
	
	match m_type:
		Enum.Machine.FISHER:
			return tile_data != null and tile_data.get_custom_data('coast') != null and tile_data.get_custom_data('coast') != Vector2i.ZERO
		Enum.Machine.SPRINKLER, Enum.Machine.SCARECROW, Enum.Machine.FENCE:
			return tile_data != null
	return false


func _on_player_build(current_machine: int) -> void:
	var machine_pos = player.get_machine_coord()
	var machine_tile = Vector2i(floor(float(machine_pos.x) / Data.TILE_SIZE), floor(float(machine_pos.y) / Data.TILE_SIZE))
	if current_machine != Enum.Machine.DELETE:
		for existing in get_tree().get_nodes_in_group('Machines'):
			if is_instance_valid(existing) and existing.get("coord") == machine_tile:
				open_machine_workshop(existing)
				return
	if not can_build_machine(current_machine, machine_tile):
		return
	if current_machine == Enum.Machine.FENCE:
		if Data.items.get(Enum.Item.WOOD, 0) < 2:
			Data.spawn_floating_text("Need 2 Wood", player.position + Vector2(0, -20), Color(1.0, 0.4, 0.4))
			return
		Data.change_item(Enum.Item.WOOD, -2)
		Data.spawn_floating_text("-2 Wood", player.position + Vector2(0, -20), Color(0.85, 0.65, 0.35))
	
	if current_machine != Enum.Machine.DELETE:
		var machine = machine_scenes[current_machine].instantiate()
		machine.setup(machine_pos, self, $Objects)
	else:
		for machine in get_tree().get_nodes_in_group('Machines'):
			if is_instance_valid(machine):
				machine.delete(machine_tile)


func _on_player_machine_change(current_machine: int) -> void:
	$Overlay/MachinePreviewSprite.texture = MACHINE_PREVIEW_TEXTURES[current_machine]['texture']


func _on_player_close_shop() -> void:
	$Overlay/CanvasLayer/ShopUI.hide()
	player.current_state = Enum.State.DEFAULT


func open_shipping_bin() -> void:
	if Data.tutorial_step == 6:
		Data.advance_tutorial(6)
	var shipping_ui = $Overlay/CanvasLayer.get_node_or_null("ShippingBinUI")
	if shipping_ui:
		shipping_ui.reveal()
		player.current_state = Enum.State.SHOP


func _on_shipping_bin_close() -> void:
	var shipping_ui = $Overlay/CanvasLayer.get_node_or_null("ShippingBinUI")
	if shipping_ui:
		shipping_ui.hide()
	player.current_state = Enum.State.DEFAULT


func _ready() -> void:
	$Timers/DayTimer.timeout.connect(day_restart)
	$Timers/BlobTimer.wait_time = 14.0 if Data.game_mode == Enum.GameMode.ACTIVE_COMBAT else 22.0
	if SaveManager.has_save():
		SaveManager.load_game(self)
	else:
		Data.forecast_rain = [true, false].pick_random()
	for character in get_tree().get_nodes_in_group('Characters'):
		character.connect('open_shop', open_shop)
	
	var shipping_bin = $Objects.get_node_or_null("ShippingBin")
	if shipping_bin and not shipping_bin.open_shipping_bin.is_connected(open_shipping_bin):
		shipping_bin.open_shipping_bin.connect(open_shipping_bin)
	
	var seed_ui = $Overlay/CanvasLayer.get_node_or_null("SeedShopUI")
	if seed_ui and not seed_ui.close.is_connected(_on_seed_shop_close):
		seed_ui.close.connect(_on_seed_shop_close)
	
	player.help_requested.connect(open_tutorial_guide)
	var guide_ui = $Overlay/CanvasLayer.get_node_or_null("TutorialGuideUI")
	if guide_ui and not guide_ui.close.is_connected(_on_tutorial_guide_close):
		guide_ui.close.connect(_on_tutorial_guide_close)
	var workshop_ui = $Overlay/CanvasLayer.get_node_or_null("MachineWorkshopUI")
	if workshop_ui and not workshop_ui.close.is_connected(_on_machine_workshop_close):
		workshop_ui.close.connect(_on_machine_workshop_close)
	if touch_controls and not touch_controls.workshop_requested.is_connected(_open_nearest_workshop_or_gear):
		touch_controls.workshop_requested.connect(_open_nearest_workshop_or_gear)
	if touch_controls and not touch_controls.dash_requested.is_connected(player.trigger_dash):
		touch_controls.dash_requested.connect(player.trigger_dash)
	var quest_hud = $Overlay/CanvasLayer.get_node_or_null("TutorialQuestHUD")
	if quest_hud and not quest_hud.guide_requested.is_connected(open_tutorial_guide):
		quest_hud.guide_requested.connect(open_tutorial_guide)
	var status_hud = $Overlay/CanvasLayer.get_node_or_null("StatusHUD")
	if status_hud and not status_hud.guide_requested.is_connected(open_tutorial_guide):
		status_hud.guide_requested.connect(open_tutorial_guide)
	if status_hud and not status_hud.dusk_bell_pressed.is_connected(skip_to_dusk):
		status_hud.dusk_bell_pressed.connect(skip_to_dusk)
	if status_hud and not status_hud.pause_requested.is_connected(_on_status_hud_pause_requested):
		status_hud.pause_requested.connect(_on_status_hud_pause_requested)
	Data.floating_text_requested.connect(_on_floating_text_requested)


func _process(delta: float) -> void:
	var daytime_point = clampf(1.0 - ($Timers/DayTimer.time_left / _day_duration), 0.0, 1.0)
	var color = daytime_color.sample(daytime_point).lerp(rain_color, 0.5 if raining else 0.0)
	$Music/BGMusic.volume_db = volume_curve.sample(daytime_point)
	$Overlay/DayTimeColor.color = color
	
	# machine preview 
	var is_building = player.current_state == Enum.State.BUILDING
	$Overlay/MachinePreviewSprite.visible = is_building
	if is_building:
		var machine_pos = player.get_machine_coord()
		var machine_tile = Vector2i(floor(float(machine_pos.x) / Data.TILE_SIZE), floor(float(machine_pos.y) / Data.TILE_SIZE))
		$Overlay/MachinePreviewSprite.position = machine_pos + MACHINE_PREVIEW_TEXTURES[player.current_machine]['offset']
		var is_valid = can_build_machine(player.current_machine, machine_tile)
		$Overlay/MachinePreviewSprite.modulate = Color(0.4, 1.0, 0.4, 0.85) if is_valid else Color(1.0, 0.3, 0.3, 0.85)
	
	# tile cursor highlight
	var show_tile_cursor = player.current_state == Enum.State.DEFAULT and player.current_tool in [Enum.Tool.HOE, Enum.Tool.WATER, Enum.Tool.SEED]
	if tile_cursor:
		tile_cursor.visible = show_tile_cursor
		if show_tile_cursor:
			var target_pos = player.position + player.last_direction.normalized() * 16.0
			var target_tile = Vector2i(floor(target_pos.x / 16.0), floor(target_pos.y / 16.0))
			tile_cursor.position = Vector2(target_tile * 16)
			
			var grass_cell = $Layers/GrassLayer.get_cell_tile_data(target_tile)
			var has_target_soil = $Layers/SoilLayer.get_cell_tile_data(target_tile) != null
			var has_target_water = $Layers/SoilWaterLayer.get_cell_tile_data(target_tile) != null
			
			match player.current_tool:
				Enum.Tool.HOE:
					if grass_cell and grass_cell.get_custom_data('farmable') and not has_target_soil:
						tile_cursor.set_cursor_style(Color(0.4, 0.95, 0.4, 0.8), Color(0.3, 0.9, 0.3, 0.2))
					else:
						tile_cursor.set_cursor_style(Color(0.9, 0.9, 0.9, 0.5), Color(1.0, 1.0, 1.0, 0.1))
				Enum.Tool.WATER:
					if has_target_soil and not has_target_water:
						tile_cursor.set_cursor_style(Color(0.3, 0.75, 1.0, 0.85), Color(0.2, 0.6, 1.0, 0.25))
					else:
						tile_cursor.set_cursor_style(Color(0.5, 0.7, 0.9, 0.5), Color(0.4, 0.6, 0.9, 0.1))
				Enum.Tool.SEED:
					var has_plant = target_tile in used_cells
					if has_target_soil and not has_plant:
						tile_cursor.set_cursor_style(Color(0.95, 0.85, 0.3, 0.85), Color(0.9, 0.8, 0.2, 0.2))
					else:
						tile_cursor.set_cursor_style(Color(0.8, 0.8, 0.8, 0.4), Color(0.8, 0.8, 0.8, 0.1))

	# status HUD threat update & wave rhythm (throttled to ~6-7 Hz)
	update_night_wave_phase(daytime_point)
	_hud_refresh_timer += delta
	if _hud_refresh_timer >= 0.15:
		_hud_refresh_timer = 0.0
		if status_hud and status_hud.has_method("set_threat_count"):
			var blobs = get_tree().get_nodes_in_group('Blobs')
			var is_night = daytime_point >= 0.60
			status_hud.set_threat_count(blobs.size(), is_night)
			if status_hud.has_method("set_dusk_bell_visible"):
				status_hud.set_dusk_bell_visible(daytime_point < 0.58)
			if status_hud.has_method("update_boss_bar"):
				var active_boss = null
				for b in blobs:
					if is_instance_valid(b) and b.get("active") != false and b.get("blob_type") == b.BlobType.GARGANTUAN_BOSS:
						active_boss = b
						break
				if active_boss:
					status_hud.update_boss_bar(active_boss.health, 18, true)
				else:
					status_hud.update_boss_bar(0, 18, false)
		if status_hud and status_hud.has_method("set_workshop_prompt_visible"):
			var near_machine := false
			if player.current_state == Enum.State.DEFAULT:
				for machine in get_tree().get_nodes_in_group("Machines"):
					if is_instance_valid(machine) and machine.position.distance_squared_to(player.position) <= 784.0:
						near_machine = true
						break
			status_hud.set_workshop_prompt_visible(near_machine)
	if touch_controls and touch_controls.has_method("update_for_player_state"):
		touch_controls.update_for_player_state(player.current_state)


func get_blob_spawn_interval(is_surge: bool = false) -> float:
	var is_combat = Data.game_mode == Enum.GameMode.ACTIVE_COMBAT
	var day_reduction = maxf(0.0, float(Data.day - 2)) * 0.4
	if is_surge:
		var base_surge = 9.0 if is_combat else 13.0
		return maxf(6.5, base_surge - day_reduction)
	var base_normal = 14.0 if is_combat else 22.0
	return maxf(10.0, base_normal - day_reduction)


func update_night_wave_phase(daytime_point: float) -> void:
	var status_hud = $Overlay/CanvasLayer.get_node_or_null("StatusHUD")
	if daytime_point >= 0.92 and current_wave_phase < 3:
		current_wave_phase = 3
		$Timers/BlobTimer.wait_time = get_blob_spawn_interval(false)
		if status_hud and status_hud.has_method("show_wave_banner"):
			status_hud.show_wave_banner("DAWN REPEL: Hold the Line!", Color(0.45, 0.85, 1.0))
	elif daytime_point >= 0.78 and current_wave_phase < 2:
		current_wave_phase = 2
		$Timers/BlobTimer.wait_time = get_blob_spawn_interval(true)
		if status_hud and status_hud.has_method("show_wave_banner"):
			status_hud.show_wave_banner("MIDNIGHT SURGE!", Color(1.0, 0.35, 0.2))
		if Data.day % 5 == 0 and not boss_spawned_today:
			spawn_boss_blob()
	elif daytime_point >= 0.60 and current_wave_phase < 1:
		current_wave_phase = 1
		if status_hud and status_hud.has_method("show_wave_banner"):
			status_hud.show_wave_banner("DUSK WARNING: Blobs Approaching!", Color(1.0, 0.75, 0.25))


func spawn_boss_blob() -> Node:
	boss_spawned_today = true
	var boss = blob_scene.instantiate()
	var spawn_nodes = $BlobSpawnPositions.get_children()
	var pos = spawn_nodes.pick_random().position if spawn_nodes.size() > 0 else Vector2(200, 200)
	var plants = get_tree().get_nodes_in_group('Plants')
	var target = plants.pick_random() if plants.size() > 0 else null
	boss.setup(pos, target, $Objects, boss.BlobType.GARGANTUAN_BOSS)
	var status_hud = $Overlay/CanvasLayer.get_node_or_null("StatusHUD")
	if status_hud and status_hud.has_method("show_wave_banner"):
		status_hud.show_wave_banner("BOSS INBOUND: Gargantuan Blob!", Color(1.0, 0.2, 0.3))
	Data.request_camera_shake(0.35)
	return boss

func day_restart():
	var tween = create_tween()
	tween.tween_property(day_transition_material, "shader_parameter/progress", 1.0, 1.0)
	await tween.finished
	
	var settlement = Data.settle_daily_shipment()
	var defense_res = Data.settle_night_defense_bonus()
	settlement["wave_bonus"] = defense_res.get("wave_bonus", 0)
	settlement["streak"] = defense_res.get("streak", 0)
	if Data.tutorial_step == 7:
		Data.advance_tutorial(7)
	Data.set_day(Data.day + 1)
	level_reset()
	SaveManager.save_game(self)
	
	var total_gain = settlement.get("total", 0) + settlement.get("wave_bonus", 0)
	if total_gain > 0:
		Data.spawn_floating_text("+%d G Earned!" % total_gain, player.position + Vector2(0, -25), Color(0.95, 0.85, 0.2))
		var summary = $Overlay/CanvasLayer.get_node_or_null("DaySummaryUI")
		if summary:
			player.current_state = Enum.State.SHOP
			summary.display_summary(settlement, Data.day)
			await summary.confirmed
			player.current_state = Enum.State.DEFAULT
	
	var perk_ui = $Overlay/CanvasLayer.get_node_or_null("PerkDraftUI")
	if perk_ui:
		player.current_state = Enum.State.SHOP
		perk_ui.display_choices(Data.day)
		await perk_ui.perk_chosen
		player.current_state = Enum.State.DEFAULT
		SaveManager.save_game(self)
		for sc in get_tree().get_nodes_in_group("Machines"):
			if is_instance_valid(sc) and sc.has_method("apply_mode_tuning"):
				sc.apply_mode_tuning()
	
	var fade_in = create_tween()
	fade_in.tween_property(day_transition_material, "shader_parameter/progress", 0.0, 1.0)


func level_reset():
	Data.change_energy(Data.max_energy)
	for plant in get_tree().get_nodes_in_group('Plants'):
		plant.grow(plant.coord in $Layers/SoilWaterLayer.get_used_cells())
	$Layers/SoilWaterLayer.clear()
	$Overlay/CanvasLayer/PlantInfoContainer.update_all()
	
	$Timers/DayTimer.start(_day_duration)
	current_wave_phase = 0
	boss_spawned_today = false
	$Timers/BlobTimer.wait_time = get_blob_spawn_interval(false)
	for blob in get_tree().get_nodes_in_group('Blobs'):
		if is_instance_valid(blob):
			blob.queue_free()
	for object in get_tree().get_nodes_in_group('Objects'):
		if is_instance_valid(object) and 'reset' in object:
			object.reset()

	raining = Data.forecast_rain
	Data.forecast_rain = [true, false].pick_random()
	
	if raining:
		for cell in $Layers/SoilLayer.get_used_cells():
			$Layers/SoilWaterLayer.set_cell(cell, 0, Vector2i(randi_range(0,2),0))


func plant_death(coord: Vector2i):
	used_cells.erase(coord)


func create_projectile(start_pos: Vector2, dir: Vector2):
	var projectile = projectile_scene.instantiate()
	projectile.setup(start_pos, dir, pending_projectile_synergy)
	$Objects.add_child(projectile)


func water_plants(coord: Vector2i, radius: int = 1, fertilize: bool = false):
	var soil_cells = $Layers/SoilLayer.get_used_cells()
	for dx in range(-radius, radius + 1):
		for dy in range(-radius, radius + 1):
			if dx == 0 and dy == 0:
				continue
			var cell = coord + Vector2i(dx, dy)
			if cell in soil_cells:
				$Layers/SoilWaterLayer.set_cell(cell, 0, Vector2i(randi_range(0,2),0))
	if fertilize:
		for plant in get_tree().get_nodes_in_group('Plants'):
			if is_instance_valid(plant) and abs(plant.coord.x - coord.x) <= radius and abs(plant.coord.y - coord.y) <= radius:
				if plant.res and not plant.res.get_complete():
					plant.res.age = minf(float(plant.res.h_frames), plant.res.age + 0.15)


func _on_blob_timer_timeout() -> void:
	var plants = get_tree().get_nodes_in_group('Plants')
	if plants:
		var blob = blob_scene.instantiate()
		var pos = $BlobSpawnPositions.get_children().pick_random().position
		var enemy_type = blob.BlobType.STANDARD
		if Data.day >= 4 and randf() < 0.35:
			enemy_type = blob.BlobType.ARMORED_BRUTE
		elif Data.day >= 2 and randf() < 0.45:
			enemy_type = blob.BlobType.SPEED_CRAWLER
		blob.setup(pos, plants.pick_random(), $Objects, enemy_type)


func open_shop(shop_type: Enum.Shop):
	if shop_type == Enum.Shop.SEED:
		open_seed_shop()
	else:
		$Overlay/CanvasLayer/ShopUI.reveal(shop_type)
		player.current_state = Enum.State.SHOP


func open_seed_shop():
	var seed_ui = $Overlay/CanvasLayer.get_node_or_null("SeedShopUI")
	if seed_ui:
		seed_ui.reveal()
		player.current_state = Enum.State.SHOP


func _on_seed_shop_close():
	var seed_ui = $Overlay/CanvasLayer.get_node_or_null("SeedShopUI")
	if seed_ui:
		seed_ui.hide()
	player.current_state = Enum.State.DEFAULT


func open_tutorial_guide():
	var guide_ui = $Overlay/CanvasLayer.get_node_or_null("TutorialGuideUI")
	if guide_ui:
		guide_ui.reveal()
		player.current_state = Enum.State.SHOP


func _on_tutorial_guide_close():
	var guide_ui = $Overlay/CanvasLayer.get_node_or_null("TutorialGuideUI")
	if guide_ui:
		guide_ui.hide()
	player.current_state = Enum.State.DEFAULT


func open_machine_workshop(machine: Node) -> void:
	var workshop_ui = $Overlay/CanvasLayer.get_node_or_null("MachineWorkshopUI")
	if workshop_ui and is_instance_valid(machine):
		workshop_ui.inspect_machine(machine)
		player.current_state = Enum.State.SHOP


func _on_machine_workshop_close() -> void:
	var workshop_ui = $Overlay/CanvasLayer.get_node_or_null("MachineWorkshopUI")
	if workshop_ui:
		workshop_ui.hide()
	player.current_state = Enum.State.DEFAULT


func _open_nearest_workshop_or_gear() -> void:
	if player.current_state != Enum.State.DEFAULT:
		return
	var nearest_machine: Node = null
	var min_dist_sq: float = 784.0
	for machine in get_tree().get_nodes_in_group("Machines"):
		if is_instance_valid(machine):
			var d_sq = machine.position.distance_squared_to(player.position)
			if d_sq <= min_dist_sq:
				min_dist_sq = d_sq
				nearest_machine = machine
	if nearest_machine:
		open_machine_workshop(nearest_machine)
	else:
		var workshop_ui = $Overlay/CanvasLayer.get_node_or_null("MachineWorkshopUI")
		if workshop_ui:
			workshop_ui.open_gear_only()
			player.current_state = Enum.State.SHOP


func skip_to_dusk() -> void:
	if not has_node("Timers/DayTimer"):
		return
	var day_timer = $Timers/DayTimer
	var daytime_point = 1.0 - (day_timer.time_left / _day_duration)
	if daytime_point < 0.58:
		day_timer.start(_day_duration * 0.42)
		Data.request_camera_shake(0.2)
		Data.spawn_floating_text("Dusk Bell Rung!", player.position + Vector2(0, -24), Color(1.0, 0.85, 0.25))
		if status_hud and status_hud.has_method("set_dusk_bell_visible"):
			status_hud.set_dusk_bell_visible(false)


func _on_status_hud_pause_requested() -> void:
	var pause_menu = $Overlay/CanvasLayer.get_node_or_null("PauseMenu")
	if pause_menu and pause_menu.has_method("toggle_pause"):
		pause_menu.toggle_pause()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_U:
			_open_nearest_workshop_or_gear()
		elif event.keycode == KEY_B and player.current_state == Enum.State.DEFAULT:
			skip_to_dusk()


func _on_floating_text_requested(text: String, world_pos: Vector2, color: Color) -> void:
	var ft = floating_text_scene.instantiate()
	ft.setup(text, world_pos, color)
	$Overlay.add_child(ft)
