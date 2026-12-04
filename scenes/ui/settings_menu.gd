extends Control

signal closed

@onready var master_slider: HSlider = $CenterContainer/PanelContainer/MarginContainer/VBoxContainer/AudioSection/MasterRow/MasterSlider
@onready var master_label: Label = $CenterContainer/PanelContainer/MarginContainer/VBoxContainer/AudioSection/MasterRow/MasterValLabel
@onready var music_slider: HSlider = $CenterContainer/PanelContainer/MarginContainer/VBoxContainer/AudioSection/MusicRow/MusicSlider
@onready var music_label: Label = $CenterContainer/PanelContainer/MarginContainer/VBoxContainer/AudioSection/MusicRow/MusicValLabel
@onready var sfx_slider: HSlider = $CenterContainer/PanelContainer/MarginContainer/VBoxContainer/AudioSection/SFXRow/SFXSlider
@onready var sfx_label: Label = $CenterContainer/PanelContainer/MarginContainer/VBoxContainer/AudioSection/SFXRow/SFXValLabel

@onready var fullscreen_check: CheckBox = $CenterContainer/PanelContainer/MarginContainer/VBoxContainer/DisplaySection/FullscreenRow/FullscreenCheck
@onready var vsync_check: CheckBox = $CenterContainer/PanelContainer/MarginContainer/VBoxContainer/DisplaySection/VSyncRow/VSyncCheck
@onready var controls_toggle_btn: Button = $CenterContainer/PanelContainer/MarginContainer/VBoxContainer/DisplaySection/ControlsRow/ControlsToggleBtn

@onready var back_button: Button = $CenterContainer/PanelContainer/MarginContainer/VBoxContainer/Footer/BackButton


func _ready() -> void:
	hide()
	master_slider.value_changed.connect(_on_master_changed)
	music_slider.value_changed.connect(_on_music_changed)
	sfx_slider.value_changed.connect(_on_sfx_changed)
	fullscreen_check.toggled.connect(_on_fullscreen_toggled)
	vsync_check.toggled.connect(_on_vsync_toggled)
	if controls_toggle_btn:
		controls_toggle_btn.pressed.connect(_on_controls_toggled)
	back_button.pressed.connect(_on_back_pressed)


func _unhandled_input(event: InputEvent) -> void:
	if visible and (event.is_action_pressed("ui_cancel") or event.is_action_pressed("pause")):
		_on_back_pressed()
		get_viewport().set_input_as_handled()


func reveal() -> void:
	refresh_values()
	show()
	back_button.grab_focus()


func refresh_values() -> void:
	master_slider.value = SettingsManager.master_volume * 100.0
	master_label.text = "%d%%" % int(master_slider.value)
	
	music_slider.value = SettingsManager.music_volume * 100.0
	music_label.text = "%d%%" % int(music_slider.value)
	
	sfx_slider.value = SettingsManager.sfx_volume * 100.0
	sfx_label.text = "%d%%" % int(sfx_slider.value)
	
	fullscreen_check.button_pressed = SettingsManager.fullscreen
	vsync_check.button_pressed = SettingsManager.vsync
	if controls_toggle_btn:
		controls_toggle_btn.text = "Arrow Keys" if SettingsManager.control_scheme == "arrows" else "WASD"


func _on_controls_toggled() -> void:
	SettingsManager.toggle_control_scheme()
	if controls_toggle_btn:
		controls_toggle_btn.text = "Arrow Keys" if SettingsManager.control_scheme == "arrows" else "WASD"


func _on_master_changed(value: float) -> void:
	master_label.text = "%d%%" % int(value)
	SettingsManager.set_master_volume(value / 100.0)


func _on_music_changed(value: float) -> void:
	music_label.text = "%d%%" % int(value)
	SettingsManager.set_music_volume(value / 100.0)


func _on_sfx_changed(value: float) -> void:
	sfx_label.text = "%d%%" % int(value)
	SettingsManager.set_sfx_volume(value / 100.0)


func _on_fullscreen_toggled(enabled: bool) -> void:
	SettingsManager.set_fullscreen(enabled)


func _on_vsync_toggled(enabled: bool) -> void:
	SettingsManager.set_vsync(enabled)


func _on_back_pressed() -> void:
	SettingsManager.save_settings()
	hide()
	closed.emit()
