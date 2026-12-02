extends Control

signal close

var target_machine: Node = null

@onready var title_label: Label = $CenterContainer/PanelContainer/MarginContainer/VBoxContainer/TitleLabel
@onready var tier_label: Label = $CenterContainer/PanelContainer/MarginContainer/VBoxContainer/StatsBox/TierLabel
@onready var health_label: Label = $CenterContainer/PanelContainer/MarginContainer/VBoxContainer/StatsBox/HealthLabel
@onready var desc_label: Label = $CenterContainer/PanelContainer/MarginContainer/VBoxContainer/DescLabel
@onready var repair_button: Button = $CenterContainer/PanelContainer/MarginContainer/VBoxContainer/ButtonsBox/RepairButton
@onready var upgrade_button: Button = $CenterContainer/PanelContainer/MarginContainer/VBoxContainer/ButtonsBox/UpgradeButton
@onready var dismantle_button: Button = $CenterContainer/PanelContainer/MarginContainer/VBoxContainer/ButtonsBox/DismantleButton
@onready var sword_upgrade_button: Button = $CenterContainer/PanelContainer/MarginContainer/VBoxContainer/GearBox/SwordUpgradeButton
@onready var farming_upgrade_button: Button = $CenterContainer/PanelContainer/MarginContainer/VBoxContainer/GearBox/FarmingUpgradeButton
@onready var close_button: Button = $CenterContainer/PanelContainer/MarginContainer/VBoxContainer/CloseButton


func _ready() -> void:
	hide()
	if repair_button:
		repair_button.pressed.connect(_on_repair_pressed)
	if upgrade_button:
		upgrade_button.pressed.connect(_on_upgrade_pressed)
	if dismantle_button:
		dismantle_button.pressed.connect(_on_dismantle_pressed)
	if sword_upgrade_button:
		sword_upgrade_button.pressed.connect(_on_sword_upgrade_pressed)
	if farming_upgrade_button:
		farming_upgrade_button.pressed.connect(_on_farming_upgrade_pressed)
	if close_button:
		close_button.pressed.connect(_on_close_pressed)


func inspect_machine(machine: Node) -> void:
	if not is_instance_valid(machine):
		return
	target_machine = machine
	_refresh_view()
	show()


func open_gear_only() -> void:
	target_machine = null
	_refresh_view()
	show()


func _refresh_gear_buttons() -> void:
	if sword_upgrade_button:
		if Data.sword_tier >= 2:
			sword_upgrade_button.disabled = true
			sword_upgrade_button.text = "Tempered Sword (Tier 2 Max)"
		else:
			sword_upgrade_button.disabled = Data.gold < 30 or Data.items.get(Enum.Item.WOOD, 0) < 3
			sword_upgrade_button.text = "Upgrade Sword T2 (+1 Dmg, Reach) - 30G, 3 Wood"
	if farming_upgrade_button:
		if Data.farming_tier >= 2:
			farming_upgrade_button.disabled = true
			farming_upgrade_button.text = "Steel Hoe & Can (Tier 2 Max)"
		else:
			farming_upgrade_button.disabled = Data.gold < 25 or Data.items.get(Enum.Item.WOOD, 0) < 2
			farming_upgrade_button.text = "Upgrade Farming T2 (2-Tile, +1 Yield) - 25G, 2 Wood"


func _refresh_view() -> void:
	_refresh_gear_buttons()
	if not is_instance_valid(target_machine):
		title_label.text = "Farmer's Workshop"
		tier_label.text = "Gear Only"
		health_label.visible = false
		desc_label.text = "Upgrade your combat and farming tools, or press U near a machine to inspect it."
		repair_button.visible = false
		upgrade_button.visible = false
		dismantle_button.visible = false
		return
	
	upgrade_button.visible = true
	dismantle_button.visible = true
	
	var path = target_machine.scene_file_path
	var current_tier: int = target_machine.tier if "tier" in target_machine else 1
	var has_health: bool = "health" in target_machine and "max_health" in target_machine
	
	if path.contains("fence") or target_machine.is_in_group("Fences"):
		title_label.text = "Spiked Barricade" if current_tier >= 2 else "Wooden Fence"
		desc_label.text = "Reflects contact recoil damage onto attacking Blobs." if current_tier >= 2 else "Blocks nocturnal Blobs from reaching crops."
		if has_health:
			health_label.visible = true
			health_label.text = "Integrity: %d / %d HP" % [target_machine.health, target_machine.max_health]
			repair_button.visible = true
			repair_button.disabled = target_machine.health >= target_machine.max_health or Data.items.get(Enum.Item.WOOD, 0) < 1
			repair_button.text = "Repair +4 HP (1 Wood)"
		else:
			health_label.visible = false
			repair_button.visible = false
		
		if current_tier < 2:
			upgrade_button.disabled = Data.items.get(Enum.Item.WOOD, 0) < 4
			upgrade_button.text = "Upgrade: Spiked Barricade (4 Wood)"
		else:
			upgrade_button.disabled = true
			upgrade_button.text = "Max Tier Reached"
			
	elif path.contains("scare_crow"):
		title_label.text = "Dual-Cannon Scarecrow" if current_tier >= 2 else "Scarecrow Turret"
		desc_label.text = "Fires twin brass volleys with faster reload." if current_tier >= 2 else "Targets nearby Blobs with automated shots."
		health_label.visible = false
		repair_button.visible = false
		
		if current_tier < 2:
			upgrade_button.disabled = Data.gold < 25
			upgrade_button.text = "Upgrade: Dual-Cannon (25 Gold)"
		else:
			upgrade_button.disabled = true
			upgrade_button.text = "Max Tier Reached"
			
	elif path.contains("sprinkler"):
		title_label.text = "Fertilizer Sprinkler" if current_tier >= 2 else "Farm Sprinkler"
		desc_label.text = "Waters a 5x5 area and infuses crop growth boost." if current_tier >= 2 else "Automatically waters adjacent 3x3 soil tiles."
		health_label.visible = false
		repair_button.visible = false
		
		if current_tier < 2:
			upgrade_button.disabled = Data.gold < 25
			upgrade_button.text = "Upgrade: Fertilizer Infusion (25 Gold)"
		else:
			upgrade_button.disabled = true
			upgrade_button.text = "Max Tier Reached"
	else:
		title_label.text = "Auto-Fisher"
		desc_label.text = "Automatically catches fish along the coastline."
		health_label.visible = false
		repair_button.visible = false
		upgrade_button.disabled = true
		upgrade_button.text = "No Upgrade Available"
	
	tier_label.text = "Tier %d" % current_tier


func _on_repair_pressed() -> void:
	if is_instance_valid(target_machine) and target_machine.has_method("repair"):
		target_machine.repair()
		_refresh_view()


func _on_upgrade_pressed() -> void:
	if not is_instance_valid(target_machine):
		return
	var upgraded := false
	if target_machine.has_method("upgrade"):
		upgraded = target_machine.upgrade()
	elif target_machine.has_method("upgrade_turret"):
		upgraded = target_machine.upgrade_turret()
	elif target_machine.has_method("upgrade_sprinkler"):
		upgraded = target_machine.upgrade_sprinkler()
	if upgraded:
		_refresh_view()


func _on_dismantle_pressed() -> void:
	if is_instance_valid(target_machine) and target_machine.has_method("delete"):
		target_machine.delete(target_machine.coord)
	_on_close_pressed()


func _on_sword_upgrade_pressed() -> void:
	if Data.upgrade_sword():
		_refresh_view()


func _on_farming_upgrade_pressed() -> void:
	if Data.upgrade_farming_tools():
		_refresh_view()


func _on_close_pressed() -> void:
	target_machine = null
	hide()
	close.emit()
