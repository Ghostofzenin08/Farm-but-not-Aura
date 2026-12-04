extends Control

signal workshop_requested
signal dash_requested

@export var force_visible_in_desktop: bool = false

@onready var joystick: Control = $VirtualJoystick
@onready var act_btn: Button = $RightPad/ActBtn
@onready var tool_btn: Button = $RightPad/ToolBtn
@onready var seed_btn: Button = $RightPad/SeedBtn
@onready var build_btn: Button = $RightPad/BuildBtn
@onready var eat_btn: Button = $RightPad/EatBtn
@onready var gear_btn: Button = $RightPad/GearBtn
@onready var dash_btn: Button = $RightPad/DashBtn
@onready var pause_btn: Button = $PauseBtn

var touch_supported: bool = false


func _ready() -> void:
	touch_supported = force_visible_in_desktop or OS.has_feature("mobile") or OS.has_feature("android") or DisplayServer.is_touchscreen_available()
	visible = touch_supported
	
	_apply_high_contrast_style(act_btn, Color(0.25, 0.95, 0.45, 0.95), Color(0.08, 0.22, 0.12, 0.92))
	_apply_high_contrast_style(tool_btn, Color(0.45, 0.80, 1.0, 0.95), Color(0.08, 0.14, 0.22, 0.90))
	_apply_high_contrast_style(seed_btn, Color(0.95, 0.85, 0.30, 0.95), Color(0.20, 0.16, 0.06, 0.90))
	_apply_high_contrast_style(build_btn, Color(1.0, 0.60, 0.25, 0.95), Color(0.22, 0.12, 0.06, 0.90))
	_apply_high_contrast_style(eat_btn, Color(1.0, 0.35, 0.35, 0.95), Color(0.22, 0.08, 0.08, 0.90))
	_apply_high_contrast_style(gear_btn, Color(0.45, 0.95, 0.90, 0.95), Color(0.08, 0.18, 0.20, 0.90))
	_apply_high_contrast_style(dash_btn, Color(0.70, 0.55, 1.0, 0.95), Color(0.14, 0.10, 0.24, 0.90))
	_apply_high_contrast_style(pause_btn, Color(0.90, 0.92, 0.96, 0.95), Color(0.10, 0.12, 0.16, 0.90))
	
	_bind_hold_action(act_btn, "action")
	_bind_tap_action(tool_btn, "tool_forward")
	_bind_tap_action(seed_btn, "seed_forward")
	_bind_tap_action(build_btn, "build")
	_bind_tap_action(eat_btn, "eat")
	_bind_tap_action(pause_btn, "pause")
	
	if gear_btn:
		gear_btn.pressed.connect(func(): workshop_requested.emit())
	if dash_btn:
		dash_btn.pressed.connect(func(): dash_requested.emit())


func _apply_high_contrast_style(btn: Button, border_col: Color, bg_col: Color) -> void:
	if not btn:
		return
	var normal = StyleBoxFlat.new()
	normal.bg_color = bg_col
	normal.border_color = border_col
	normal.set_border_width_all(3)
	normal.set_corner_radius_all(14)
	
	var pressed = StyleBoxFlat.new()
	pressed.bg_color = border_col.darkened(0.35)
	pressed.border_color = Color(1, 1, 1, 1)
	pressed.set_border_width_all(3)
	pressed.set_corner_radius_all(14)
	
	btn.add_theme_stylebox_override("normal", normal)
	btn.add_theme_stylebox_override("hover", normal)
	btn.add_theme_stylebox_override("pressed", pressed)
	btn.add_theme_color_override("font_color", Color(1, 1, 1, 1))
	btn.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.95))
	btn.add_theme_constant_override("outline_size", 4)


func set_touch_enabled(enabled: bool) -> void:
	touch_supported = enabled
	visible = enabled
	if not enabled and joystick:
		joystick._reset_stick()


func update_for_player_state(state: Enum.State) -> void:
	if not touch_supported:
		visible = false
		return
	var should_show = state == Enum.State.DEFAULT or state == Enum.State.BUILDING
	if visible and not should_show and joystick:
		joystick._reset_stick()
	visible = should_show


func _bind_hold_action(btn: Button, action_name: String) -> void:
	if not btn:
		return
	btn.button_down.connect(func(): Input.action_press(action_name))
	btn.button_up.connect(func(): Input.action_release(action_name))
	btn.mouse_exited.connect(func():
		if Input.is_action_pressed(action_name):
			Input.action_release(action_name)
	)


func _bind_tap_action(btn: Button, action_name: String) -> void:
	if not btn:
		return
	btn.pressed.connect(func():
		Input.action_press(action_name)
		Input.action_release(action_name)
	)
