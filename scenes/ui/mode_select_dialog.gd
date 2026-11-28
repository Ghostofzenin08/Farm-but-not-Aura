extends Control

signal mode_confirmed(mode: Enum.GameMode)
signal cancelled

@onready var select_auto_btn: Button = $CenterContainer/PanelContainer/MarginContainer/VBoxContainer/CardsContainer/AutomationCard/MarginContainer/VBoxContainer/SelectAutomationBtn
@onready var select_combat_btn: Button = $CenterContainer/PanelContainer/MarginContainer/VBoxContainer/CardsContainer/CombatCard/MarginContainer/VBoxContainer/SelectCombatBtn
@onready var selected_summary_label: Label = $CenterContainer/PanelContainer/MarginContainer/VBoxContainer/SelectedSummaryLabel
@onready var confirm_btn: Button = $CenterContainer/PanelContainer/MarginContainer/VBoxContainer/ActionButtons/ConfirmButton
@onready var cancel_btn: Button = $CenterContainer/PanelContainer/MarginContainer/VBoxContainer/ActionButtons/CancelButton

var selected_mode: Enum.GameMode = Enum.GameMode.AUTOMATION


func _ready() -> void:
	hide()
	if select_auto_btn:
		select_auto_btn.pressed.connect(func(): set_selected_mode(Enum.GameMode.AUTOMATION))
	if select_combat_btn:
		select_combat_btn.pressed.connect(func(): set_selected_mode(Enum.GameMode.ACTIVE_COMBAT))
	if confirm_btn:
		confirm_btn.pressed.connect(_on_confirm_pressed)
	if cancel_btn:
		cancel_btn.pressed.connect(_on_cancel_pressed)
	update_ui()


func _unhandled_input(event: InputEvent) -> void:
	if visible and (event.is_action_pressed("ui_cancel") or event.is_action_pressed("pause")):
		_on_cancel_pressed()
		get_viewport().set_input_as_handled()


func reveal(initial_mode: Enum.GameMode = Enum.GameMode.AUTOMATION) -> void:
	set_selected_mode(initial_mode)
	show()
	if confirm_btn:
		confirm_btn.grab_focus()


func set_selected_mode(mode: Enum.GameMode) -> void:
	selected_mode = mode
	update_ui()


func update_ui() -> void:
	if not select_auto_btn or not select_combat_btn or not selected_summary_label or not confirm_btn:
		return
	
	var is_auto: bool = (selected_mode == Enum.GameMode.AUTOMATION)
	
	if is_auto:
		select_auto_btn.text = "[ SELECTED ]"
		select_auto_btn.add_theme_color_override("font_color", Color(0.2, 0.9, 0.35, 1))
		select_combat_btn.text = "Select Active Combat"
		select_combat_btn.remove_theme_color_override("font_color")
	else:
		select_auto_btn.text = "Select Automation"
		select_auto_btn.remove_theme_color_override("font_color")
		select_combat_btn.text = "[ SELECTED ]"
		select_combat_btn.add_theme_color_override("font_color", Color(0.95, 0.4, 0.4, 1))
	
	var info = Data.GAME_MODE_INFO.get(selected_mode, {})
	var mode_name: String = info.get("name", "Automation Defense")
	var tagline: String = info.get("tagline", "Strategic Builder")
	var desc: String = info.get("description", "")
	
	selected_summary_label.text = "%s (%s)\n%s" % [mode_name, tagline, desc]
	confirm_btn.text = "Confirm & Start (%s)" % mode_name


func _on_confirm_pressed() -> void:
	hide()
	mode_confirmed.emit(selected_mode)


func _on_cancel_pressed() -> void:
	hide()
	cancelled.emit()
