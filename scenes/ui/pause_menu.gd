extends Control

signal resume_game
signal quit_to_title

@onready var resume_btn: Button = $CenterContainer/PanelContainer/MarginContainer/VBoxContainer/Buttons/ResumeButton
@onready var settings_btn: Button = $CenterContainer/PanelContainer/MarginContainer/VBoxContainer/Buttons/SettingsButton
@onready var controls_btn: Button = $CenterContainer/PanelContainer/MarginContainer/VBoxContainer/Buttons/ControlsButton
@onready var save_btn: Button = $CenterContainer/PanelContainer/MarginContainer/VBoxContainer/Buttons/SaveButton
@onready var quit_btn: Button = $CenterContainer/PanelContainer/MarginContainer/VBoxContainer/Buttons/QuitButton

@onready var save_notice_label: Label = $CenterContainer/PanelContainer/MarginContainer/VBoxContainer/SaveNoticeLabel
@onready var mode_label: Label = $CenterContainer/PanelContainer/MarginContainer/VBoxContainer/ModeLabel


func _ready() -> void:
	hide()
	resume_btn.pressed.connect(_on_resume_pressed)
	settings_btn.pressed.connect(_on_settings_pressed)
	controls_btn.pressed.connect(_on_controls_pressed)
	save_btn.pressed.connect(_on_save_pressed)
	quit_btn.pressed.connect(_on_quit_pressed)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		var settings = get_parent().get_node_or_null("SettingsMenu")
		if settings and settings.visible:
			settings.hide()
			get_viewport().set_input_as_handled()
			return
		var guide = get_parent().get_node_or_null("TutorialGuideUI")
		if guide and guide.visible:
			guide.hide()
			get_viewport().set_input_as_handled()
			return
		var shop = get_parent().get_node_or_null("ShopUI")
		if shop and shop.visible:
			shop.hide()
			get_viewport().set_input_as_handled()
			return
		var seed_shop = get_parent().get_node_or_null("SeedShopUI")
		if seed_shop and seed_shop.visible:
			seed_shop.hide()
			get_viewport().set_input_as_handled()
			return
		var shipping = get_parent().get_node_or_null("ShippingBinUI")
		if shipping and shipping.visible:
			shipping.hide()
			get_viewport().set_input_as_handled()
			return
		toggle_pause()
		get_viewport().set_input_as_handled()


func toggle_pause() -> void:
	if visible:
		resume()
	else:
		pause()


func pause() -> void:
	save_notice_label.text = ""
	if mode_label:
		var is_combat: bool = (Data.game_mode == Enum.GameMode.ACTIVE_COMBAT)
		var default_info = Data.GAME_MODE_INFO[Enum.GameMode.AUTOMATION]
		var info = Data.GAME_MODE_INFO.get(Data.game_mode, default_info)
		mode_label.text = "Mode: %s" % info.get("name", "Automation Defense")
		if is_combat:
			mode_label.add_theme_color_override("font_color", Color(0.85, 0.35, 0.35, 1))
		else:
			mode_label.add_theme_color_override("font_color", Color(0.2, 0.65, 0.35, 1))
	show()
	get_tree().paused = true
	resume_btn.grab_focus()


func resume() -> void:
	hide()
	get_tree().paused = false
	resume_game.emit()


func _on_resume_pressed() -> void:
	resume()


func _on_settings_pressed() -> void:
	var settings_menu = get_parent().get_node_or_null("SettingsMenu")
	if settings_menu:
		settings_menu.reveal()


func _on_controls_pressed() -> void:
	var guide_ui = get_parent().get_node_or_null("TutorialGuideUI")
	if guide_ui:
		guide_ui.reveal()


func _on_save_pressed() -> void:
	var level = get_tree().current_scene
	if level:
		var ok = SaveManager.save_game(level)
		if ok:
			save_notice_label.text = "Game Saved Successfully!"
			save_notice_label.add_theme_color_override("font_color", Color(0.2, 0.85, 0.3, 1))
		else:
			save_notice_label.text = "Failed to save game!"
			save_notice_label.add_theme_color_override("font_color", Color(0.9, 0.3, 0.3, 1))


func _on_quit_pressed() -> void:
	var level = get_tree().current_scene
	if level:
		SaveManager.save_game(level)
	get_tree().paused = false
	quit_to_title.emit()
	get_tree().change_scene_to_file("res://scenes/ui/main_menu.tscn")
