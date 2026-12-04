extends Node

const PLAYER_SKINS = {
	Enum.Style.BASIC: preload("res://graphics/characters/main/main_basic.png"),
	Enum.Style.BASEBALL: preload("res://graphics/characters/main/main_blue.png"),
	Enum.Style.COWBOY: preload("res://graphics/characters/main/main_cowboy.png"),
	Enum.Style.ENGLISH: preload("res://graphics/characters/main/main_grey.png"),
	Enum.Style.STRAW: preload("res://graphics/characters/main/main_straw.png"),
	Enum.Style.BEANIE: preload("res://graphics/characters/main/main_red.png")}
const TILE_SIZE = 16
const PLANT_DATA = {
	Enum.Seed.TOMATO: {
		'texture': "res://graphics/plants/tomato.png",
		'icon_texture': "res://graphics/icons/tomato.png",
		'name':'Tomato',
		'h_frames': 3,
		'grow_speed': 0.6,
		'death_max': 3,
		'reward': Enum.Item.TOMATO},
	Enum.Seed.CORN: {
		'texture': "res://graphics/plants/corn.png",
		'icon_texture': "res://graphics/icons/corn.png",
		'name':'Corn',
		'h_frames': 3,
		'grow_speed': 1.0,
		'death_max': 2,
		'reward': Enum.Item.CORN},
	Enum.Seed.PUMPKIN: {
		'texture': "res://graphics/plants/pumpkin.png",
		'icon_texture': "res://graphics/icons/pumpkin.png",
		'name':'Pumpkin',
		'h_frames': 3,
		'grow_speed': 0.3,
		'death_max': 3,
		'reward': Enum.Item.PUMPKIN},
	Enum.Seed.WHEAT: {
		'texture': "res://graphics/plants/wheat.png",
		'icon_texture': "res://graphics/icons/wheat.png",
		'name':'Wheat',
		'h_frames': 3,
		'grow_speed': 1.0,
		'death_max': 3,
		'reward': Enum.Item.WHEAT}}
const MACHINE_UPGRADE_COST = {
	Enum.Machine.DELETE: {},
	Enum.Machine.SPRINKLER: {
		'name': 'Sprinkler',
		'cost' :{Enum.Item.TOMATO: 30, Enum.Item.WHEAT: 20},
		'icon': preload("res://graphics/icons/sprinkler.png"),
		'color': Color.SEA_GREEN},
	Enum.Machine.FISHER: {
		'name': 'Fisher',
		'cost' :{Enum.Item.WOOD: 25, Enum.Item.FISH: 15},
		'icon': preload("res://graphics/icons/fisher.png"),
		'color': Color.SLATE_GRAY},
	Enum.Machine.SCARECROW: {
		'name': 'Scarecrow',
		'cost' : {Enum.Item.PUMPKIN: 15, Enum.Item.CORN: 15},
		'icon': preload("res://graphics/icons/scarecrow.png"),
		'color': Color.BURLYWOOD}}
const HOUSE_COST = {
	1: {Enum.Item.WOOD: 30, Enum.Item.APPLE: 20},
	2: {Enum.Item.WOOD: 40, Enum.Item.APPLE: 30}}
const STYLE_UPGRADES = {
	Enum.Style.BASIC: {},
	Enum.Style.COWBOY: {
		'name': 'Cowboy',
		'cost':{Enum.Item.WOOD: 8, Enum.Item.CORN: 6},
		'icon': preload("res://graphics/icons/cowboy.png"),
		'color': Color.SANDY_BROWN},
	Enum.Style.ENGLISH: {
		'name': 'Oldie',
		'cost':{Enum.Item.CORN: 8, Enum.Item.WHEAT: 6},
		'icon': preload("res://graphics/icons/english.png"),
		'color': Color.LIGHT_GRAY},
	Enum.Style.BASEBALL: {
		'name': 'Baseball',
		'cost':{Enum.Item.TOMATO: 8, Enum.Item.APPLE: 6},
		'icon': preload("res://graphics/icons/blue.png"),
		'color': Color.SKY_BLUE},
	Enum.Style.BEANIE: {
		'name': 'Beanie',
		'cost':{Enum.Item.PUMPKIN: 8, Enum.Item.WHEAT: 6},
		'icon': preload("res://graphics/icons/beanie.png"),
		'color': Color.INDIAN_RED},
	Enum.Style.STRAW: {
		'name': 'Straw',
		'cost':{Enum.Item.FISH: 8, Enum.Item.WOOD: 6},
		'icon': preload("res://graphics/icons/straw.png"),
		'color': Color.BURLYWOOD}}
const TOOL_STATE_ANIMATIONS = {
	Enum.Tool.HOE: 'Hoe',
	Enum.Tool.AXE: 'Axe',
	Enum.Tool.WATER: 'Water',
	Enum.Tool.SWORD: 'Sword',
	Enum.Tool.FISH: 'Fish',
	Enum.Tool.SEED: 'Seed',
	}

const ITEM_PRICES = {
	Enum.Item.WOOD: 2,
	Enum.Item.APPLE: 5,
	Enum.Item.TOMATO: 8,
	Enum.Item.WHEAT: 10,
	Enum.Item.CORN: 12,
	Enum.Item.PUMPKIN: 25,
	Enum.Item.FISH: 15,
}

const SEED_BUY_PRICES = {
	Enum.Item.TOMATO: 4,
	Enum.Item.WHEAT: 5,
	Enum.Item.CORN: 6,
	Enum.Item.PUMPKIN: 12,
	Enum.Item.APPLE: 3,
}

const GAME_MODE_INFO = {
	Enum.GameMode.AUTOMATION: {
		"name": "Automation Defense",
		"tagline": "Strategic Builder",
		"description": "Nighttime defense is managed primarily by automated turrets, scarecrows, and engineering. Focus on farming, gathering, and building sturdy automated perimeter defenses."
	},
	Enum.GameMode.ACTIVE_COMBAT: {
		"name": "Active Combat",
		"tagline": "Action Defense",
		"description": "Fight directly alongside your machines! Equip your sword and combat gear to engage nocturnal slime waves actively while maintaining your farm."
	}
}

var game_mode: Enum.GameMode = Enum.GameMode.AUTOMATION
var gold: int = 50
var day: int = 1
var shipped_items: Dictionary = {}
var energy: float = 100.0
var max_energy: float = 100.0
var tutorial_step: int = 0
var tutorial_completed: bool = false
var sword_tier: int = 1
var farming_tier: int = 1
var crops_lost_today: int = 0
var clean_night_streak: int = 0
var active_perks: Dictionary = {}
var blobs_defeated: int = 0
var best_day_reached: int = 1
var best_streak: int = 0

const PERK_POOL = [
	{"id": "turret_range", "title": "Eagle-Eye Turrets", "desc": "+15% Scarecrow detection range", "accent": Color(0.35, 0.85, 1.0)},
	{"id": "turret_rate", "title": "Overclocked Gears", "desc": "+12% Scarecrow fire rate", "accent": Color(1.0, 0.78, 0.25)},
	{"id": "crop_value", "title": "Golden Harvest", "desc": "+20% Gold from shipped crops", "accent": Color(0.95, 0.85, 0.2)},
	{"id": "spike_thorns", "title": "Reinforced Spikes", "desc": "+1 extra recoil hit on Spiked Barricades", "accent": Color(1.0, 0.45, 0.3)},
	{"id": "dash_cooldown", "title": "Windstep Boots", "desc": "-30% Combat Dash cooldown", "accent": Color(0.7, 0.55, 1.0)}
]

signal game_mode_changed(new_mode: Enum.GameMode)
signal gold_changed(new_gold: int)
signal day_changed(new_day: int)
signal energy_changed(current: float, max_val: float)
signal tutorial_step_advanced(new_step: int)
signal tutorial_completed_signal
signal floating_text_requested(text: String, world_pos: Vector2, color: Color)
signal camera_shake_requested(amount: float)

var forecast_rain: bool
var unlocked_styles: Array = [Enum.Style.BASIC, Enum.Style.ENGLISH]
var unlocked_machines: Array = [Enum.Machine.DELETE, Enum.Machine.FENCE]
var shop_connection = {
	Enum.Shop.HAT: {'tracker': unlocked_styles, 'all': STYLE_UPGRADES.keys()},
	Enum.Shop.MAIN: {'tracker': unlocked_machines, 'all': MACHINE_UPGRADE_COST.keys()},
}
var items = {
	Enum.Item.WOOD: 9,
	Enum.Item.APPLE: 8,
	Enum.Item.FISH: 6,
	Enum.Item.CORN: 9,
	Enum.Item.WHEAT: 5,
	Enum.Item.PUMPKIN: 7,
	Enum.Item.TOMATO: 4}

func change_item(item: Enum.Item, amount: int = 1, auto_hide: bool = true):
	items[item] += amount
	var resource_ui = get_tree().get_first_node_in_group("ResourceUI")
	if resource_ui:
		resource_ui.reveal(auto_hide)

func set_game_mode(new_mode: Enum.GameMode) -> void:
	var target_mode = new_mode
	if target_mode != Enum.GameMode.AUTOMATION and target_mode != Enum.GameMode.ACTIVE_COMBAT:
		target_mode = Enum.GameMode.AUTOMATION
	game_mode = target_mode
	game_mode_changed.emit(game_mode)

func change_gold(amount: int) -> void:
	gold = max(0, gold + amount)
	gold_changed.emit(gold)

func set_day(new_day: int) -> void:
	day = new_day
	if day > best_day_reached:
		best_day_reached = day
	day_changed.emit(day)

func advance_tutorial(step_done: int) -> void:
	if tutorial_completed or step_done != tutorial_step:
		return
	tutorial_step += 1
	if tutorial_step >= 8:
		tutorial_completed = true
		tutorial_completed_signal.emit()
	tutorial_step_advanced.emit(tutorial_step)

func change_energy(amount: float) -> void:
	energy = clampf(energy + amount, 0.0, max_energy)
	energy_changed.emit(energy, max_energy)

func spawn_floating_text(text: String, world_pos: Vector2, color: Color = Color.WHITE) -> void:
	floating_text_requested.emit(text, world_pos, color)

func request_camera_shake(amount: float) -> void:
	camera_shake_requested.emit(amount)

func buy_seed(item: Enum.Item, count: int = 1) -> bool:
	var unit_price: int = SEED_BUY_PRICES.get(item, 0)
	var total_cost: int = unit_price * count
	if unit_price <= 0 or gold < total_cost or count <= 0:
		return false
	change_gold(-total_cost)
	change_item(item, count, false)
	return true

func deposit_shipping_item(item: Enum.Item, amount: int = 1) -> bool:
	if items.get(item, 0) < amount or amount <= 0:
		return false
	change_item(item, -amount, false)
	shipped_items[item] = shipped_items.get(item, 0) + amount
	return true

func cancel_shipping_item(item: Enum.Item, amount: int = 1) -> bool:
	if shipped_items.get(item, 0) < amount or amount <= 0:
		return false
	shipped_items[item] -= amount
	if shipped_items[item] <= 0:
		shipped_items.erase(item)
	change_item(item, amount, false)
	return true

func upgrade_sword() -> bool:
	if sword_tier == 1 and gold >= 30 and items.get(Enum.Item.WOOD, 0) >= 3:
		change_gold(-30)
		change_item(Enum.Item.WOOD, -3, false)
		sword_tier = 2
		return true
	return false


func upgrade_farming_tools() -> bool:
	if farming_tier == 1 and gold >= 25 and items.get(Enum.Item.WOOD, 0) >= 2:
		change_gold(-25)
		change_item(Enum.Item.WOOD, -2, false)
		farming_tier = 2
		return true
	return false


func get_random_perk_choices(count: int = 3) -> Array:
	var pool = PERK_POOL.duplicate(true)
	pool.shuffle()
	return pool.slice(0, mini(count, pool.size()))


func apply_perk(perk_id: String) -> void:
	active_perks[perk_id] = int(active_perks.get(perk_id, 0)) + 1


func record_blob_defeat() -> void:
	blobs_defeated += 1


func settle_night_defense_bonus() -> Dictionary:
	var wave_bonus: int = 0
	if crops_lost_today == 0:
		clean_night_streak += 1
		if clean_night_streak > best_streak:
			best_streak = clean_night_streak
		wave_bonus = 10 + mini(clean_night_streak - 1, 5) * 2
		change_gold(wave_bonus)
	else:
		clean_night_streak = 0
	crops_lost_today = 0
	return {
		"wave_bonus": wave_bonus,
		"streak": clean_night_streak
	}


func settle_daily_shipment() -> Dictionary:
	var total_payout: int = 0
	var breakdown: Dictionary = {}
	var crop_mult = 1.0 + 0.20 * float(active_perks.get("crop_value", 0))
	for item_enum in shipped_items.keys():
		var count: int = shipped_items[item_enum]
		var unit_price: int = ITEM_PRICES.get(item_enum, 1)
		var subtotal: int = roundi(float(count * unit_price) * crop_mult)
		total_payout += subtotal
		breakdown[item_enum] = {
			"count": count,
			"unit_price": unit_price,
			"subtotal": subtotal
		}
	change_gold(total_payout)
	shipped_items.clear()
	return {
		"total": total_payout,
		"breakdown": breakdown,
		"current_gold": gold
	}
