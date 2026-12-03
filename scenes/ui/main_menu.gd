extends Control

@onready var continue_btn: Button = $CenterContainer/PanelContainer/MarginContainer/VBoxContainer/Buttons/ContinueButton
@onready var new_game_btn: Button = $CenterContainer/PanelContainer/MarginContainer/VBoxContainer/Buttons/NewGameButton
@onready var settings_btn: Button = $CenterContainer/PanelContainer/MarginContainer/VBoxContainer/Buttons/SettingsButton
@onready var controls_btn: Button = $CenterContainer/PanelContainer/MarginContainer/VBoxContainer/Buttons/ControlsButton
@onready var guide_btn: Button = $CenterContainer/PanelContainer/MarginContainer/VBoxContainer/Buttons/GuideButton
@onready var quit_btn: Button = $CenterContainer/PanelContainer/MarginContainer/VBoxContainer/Buttons/QuitButton

@onready var settings_menu: Control = $SettingsMenu
@onready var guide_ui: Control = $TutorialGuideUI
@onready var mode_select_dialog: Control = $ModeSelectDialog
@onready var save_info_label: Label = $CenterContainer/PanelContainer/MarginContainer/VBoxContainer/SaveInfoLabel
@onready var bg_music: AudioStreamPlayer = $BGMusic


func _ready() -> void:
	continue_btn.pressed.connect(_on_continue_pressed)
	new_game_btn.pressed.connect(_on_new_game_pressed)
	settings_btn.pressed.connect(_on_settings_pressed)
	if controls_btn:
		controls_btn.pressed.connect(_on_controls_pressed)
	guide_btn.pressed.connect(_on_guide_pressed)
	quit_btn.pressed.connect(_on_quit_pressed)
	
	if mode_select_dialog:
		mode_select_dialog.mode_confirmed.connect(_on_mode_confirmed)
		mode_select_dialog.cancelled.connect(_on_mode_select_cancelled)
	
	update_save_state()
	_update_controls_label()
	if SettingsManager and not SettingsManager.settings_changed.is_connected(_update_controls_label):
		SettingsManager.settings_changed.connect(_update_controls_label)
	bg_music.play()
	
	if continue_btn.disabled:
		new_game_btn.grab_focus()
	else:
		continue_btn.grab_focus()


func update_save_state() -> void:
	if SaveManager.has_save():
		var info = SaveManager.get_save_info()
		if info.is_empty():
			continue_btn.disabled = true
			continue_btn.text = "Continue (Corrupt Save)"
			save_info_label.text = "Save file is invalid or corrupted."
			save_info_label.add_theme_color_override("font_color", Color(0.9, 0.4, 0.4, 1))
			return
		continue_btn.disabled = false
		continue_btn.text = "Continue Farm"
		var raw_mode = info.get("game_mode", Enum.GameMode.AUTOMATION)
		var saved_mode: Enum.GameMode = Enum.GameMode.AUTOMATION
		if (raw_mode is int or raw_mode is float) and int(raw_mode) == int(Enum.GameMode.ACTIVE_COMBAT):
			saved_mode = Enum.GameMode.ACTIVE_COMBAT
		elif raw_mode is String and (raw_mode == "1" or raw_mode.to_lower() == "active_combat"):
			saved_mode = Enum.GameMode.ACTIVE_COMBAT
		var mode_name = Data.GAME_MODE_INFO.get(saved_mode, Data.GAME_MODE_INFO[Enum.GameMode.AUTOMATION]).get("name", "Automation Defense")
		var day_num = int(info.get("day", 1))
		save_info_label.text = "Saved Farm: Day %d - %s" % [day_num, mode_name]
		if saved_mode == Enum.GameMode.ACTIVE_COMBAT:
			save_info_label.add_theme_color_override("font_color", Color(0.95, 0.55, 0.35, 1))
		else:
			save_info_label.add_theme_color_override("font_color", Color(0.2, 0.8, 0.3, 1))
	else:
		continue_btn.disabled = true
		continue_btn.text = "Continue (No Save)"
		save_info_label.text = "No saved farm found. Start a new farm!"
		save_info_label.add_theme_color_override("font_color", Color(0.5, 0.5, 0.5, 1))


func _on_controls_pressed() -> void:
	if SettingsManager:
		SettingsManager.toggle_control_scheme()
		_update_controls_label()


func _update_controls_label() -> void:
	if controls_btn and SettingsManager:
		controls_btn.text = "Controls: Arrow Keys" if SettingsManager.control_scheme == "arrows" else "Controls: WASD"


func _on_continue_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/levels/level.tscn")


func _on_new_game_pressed() -> void:
	if mode_select_dialog:
		mode_select_dialog.reveal(Data.game_mode)
	else:
		_start_new_farm(Data.game_mode)


func _on_mode_confirmed(chosen_mode: Enum.GameMode) -> void:
	_start_new_farm(chosen_mode)


func _on_mode_select_cancelled() -> void:
	new_game_btn.grab_focus()


func _start_new_farm(chosen_mode: Enum.GameMode) -> void:
	SaveManager.delete_save()
	Data.set_game_mode(chosen_mode)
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
