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
@onready var background_rect: ColorRect = $BackgroundColor

var _anim_time: float = 0.0


func _ready() -> void:
	if background_rect:
		background_rect.visible = false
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
		var best_day = int(info.get("best_day_reached", day_num))
		var slain = int(info.get("blobs_defeated", 0))
		var streak = int(info.get("best_streak", 0))
		save_info_label.text = "Saved: Day %d (%s) | Best Day: %d | Slain: %d | Streak: %d" % [day_num, mode_name, best_day, slain, streak]
		if saved_mode == Enum.GameMode.ACTIVE_COMBAT:
			save_info_label.add_theme_color_override("font_color", Color(0.95, 0.55, 0.35, 1))
		else:
			save_info_label.add_theme_color_override("font_color", Color(0.2, 0.8, 0.3, 1))
	else:
		continue_btn.disabled = true
		continue_btn.text = "Continue (No Save)"
		save_info_label.text = "No saved farm found. Start a new farm!"
		save_info_label.add_theme_color_override("font_color", Color(0.5, 0.5, 0.5, 1))


func _process(delta: float) -> void:
	_anim_time += delta
	queue_redraw()


func _draw() -> void:
	var w = size.x
	var h = size.y
	if w <= 0 or h <= 0:
		return
	# Twilight sky gradient bands
	draw_rect(Rect2(0, 0, w, h), Color(0.07, 0.09, 0.16))
	draw_rect(Rect2(0, h * 0.48, w, h * 0.22), Color(0.11, 0.13, 0.22))
	draw_rect(Rect2(0, h * 0.68, w, h * 0.32), Color(0.06, 0.11, 0.09))
	
	# Moon & soft halo
	var moon_pos = Vector2(w * 0.82, h * 0.18)
	draw_circle(moon_pos, 58.0, Color(0.85, 0.9, 1.0, 0.08))
	draw_circle(moon_pos, 34.0, Color(0.95, 0.96, 0.88, 0.88))
	
	# Twinkling stars
	for i in range(18):
		var sx = fmod(float(i * 197 + 43), w)
		var sy = fmod(float(i * 89 + 21), h * 0.48)
		var alpha = 0.35 + 0.45 * sin(_anim_time * 2.0 + float(i))
		draw_circle(Vector2(sx, sy), 2.0, Color(0.9, 0.95, 1.0, alpha))
	
	# Horizon spiked barricades & glowing turret lanterns
	var horizon_y = h * 0.68
	for x_step in range(0, int(w), 64):
		var fx = float(x_step)
		draw_rect(Rect2(fx, horizon_y - 18.0, 8.0, 22.0), Color(0.14, 0.10, 0.08))
		draw_rect(Rect2(fx - 6.0, horizon_y - 10.0, 24.0, 4.0), Color(0.20, 0.16, 0.14))
	for tx in [w * 0.14, w * 0.86]:
		draw_circle(Vector2(tx, horizon_y - 34.0), 42.0 + sin(_anim_time * 3.0) * 4.0, Color(1.0, 0.72, 0.22, 0.12))
		draw_rect(Rect2(tx - 6.0, horizon_y - 42.0, 12.0, 42.0), Color(0.18, 0.12, 0.09))
		draw_circle(Vector2(tx, horizon_y - 44.0), 8.0, Color(1.0, 0.82, 0.30, 0.9))
	
	# Drifting fireflies & nocturnal slime silhouettes
	for j in range(10):
		var fx = fmod(float(j * 223) + _anim_time * (18.0 + float(j % 3) * 8.0), w)
		var fy = horizon_y - 30.0 + sin(_anim_time * 1.8 + float(j)) * 28.0
		draw_circle(Vector2(fx, fy), 3.0, Color(0.65, 1.0, 0.45, 0.55))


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
