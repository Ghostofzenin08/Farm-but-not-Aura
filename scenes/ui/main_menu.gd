extends Control

@onready var continue_btn: Button = $CenterContainer/PanelContainer/MarginContainer/VBoxContainer/Buttons/ContinueButton
@onready var new_game_btn: Button = $CenterContainer/PanelContainer/MarginContainer/VBoxContainer/Buttons/NewGameButton
@onready var settings_btn: Button = $CenterContainer/PanelContainer/MarginContainer/VBoxContainer/Buttons/SettingsButton
@onready var guide_btn: Button = $CenterContainer/PanelContainer/MarginContainer/VBoxContainer/Buttons/GuideButton
@onready var quit_btn: Button = $CenterContainer/PanelContainer/MarginContainer/VBoxContainer/Buttons/QuitButton

@onready var settings_menu: Control = $SettingsMenu
@onready var guide_ui: Control = $TutorialGuideUI
@onready var save_info_label: Label = $CenterContainer/PanelContainer/MarginContainer/VBoxContainer/SaveInfoLabel
@onready var bg_music: AudioStreamPlayer = $BGMusic


func _ready() -> void:
	continue_btn.pressed.connect(_on_continue_pressed)
	new_game_btn.pressed.connect(_on_new_game_pressed)
	settings_btn.pressed.connect(_on_settings_pressed)
	guide_btn.pressed.connect(_on_guide_pressed)
	quit_btn.pressed.connect(_on_quit_pressed)
	
	update_save_state()
	bg_music.play()
	
	if continue_btn.disabled:
		new_game_btn.grab_focus()
	else:
		continue_btn.grab_focus()


func update_save_state() -> void:
	if SaveManager.has_save():
		continue_btn.disabled = false
		continue_btn.text = "Continue Farm"
		save_info_label.text = "Existing farm saved on disk."
		save_info_label.add_theme_color_override("font_color", Color(0.2, 0.8, 0.3, 1))
	else:
		continue_btn.disabled = true
		continue_btn.text = "Continue (No Save)"
		save_info_label.text = "No saved farm found. Start a new farm!"
		save_info_label.add_theme_color_override("font_color", Color(0.5, 0.5, 0.5, 1))


func _on_continue_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/levels/level.tscn")


func _on_new_game_pressed() -> void:
	SaveManager.delete_save()
	Data.gold = 50
	Data.set_day(1)
	Data.energy = 100.0
	Data.max_energy = 100.0
	Data.tutorial_step = 0
	Data.tutorial_completed = false
	Data.items = {
		Enum.Item.WOOD: 9,
		Enum.Item.APPLE: 2,
		Enum.Item.FISH: 0,
		Enum.Item.CORN: 3,
		Enum.Item.TOMATO: 3,
		Enum.Item.PUMPKIN: 0,
		Enum.Item.WHEAT: 0,
	}
	Data.shipped_items.clear()
	Data.unlocked_styles = [Enum.Style.BASIC, Enum.Style.ENGLISH]
	Data.unlocked_machines = [Enum.Machine.DELETE]
	get_tree().change_scene_to_file("res://scenes/levels/level.tscn")


func _on_settings_pressed() -> void:
	if settings_menu:
		settings_menu.reveal()


func _on_guide_pressed() -> void:
	if guide_ui:
		guide_ui.reveal()


func _on_quit_pressed() -> void:
	get_tree().quit()
