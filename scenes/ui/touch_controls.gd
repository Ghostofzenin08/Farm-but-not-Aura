extends Control

signal workshop_requested

@export var force_visible_in_desktop: bool = false

@onready var pad_up: Button = $LeftPad/UpBtn
@onready var pad_down: Button = $LeftPad/DownBtn
@onready var pad_left: Button = $LeftPad/LeftBtn
@onready var pad_right: Button = $LeftPad/RightBtn

@onready var act_btn: Button = $RightPad/ActBtn
@onready var tool_btn: Button = $RightPad/ToolBtn
@onready var seed_btn: Button = $RightPad/SeedBtn
@onready var build_btn: Button = $RightPad/BuildBtn
@onready var eat_btn: Button = $RightPad/EatBtn
@onready var gear_btn: Button = $RightPad/GearBtn
@onready var pause_btn: Button = $PauseBtn

var touch_supported: bool = false


func _ready() -> void:
	touch_supported = force_visible_in_desktop or OS.has_feature("mobile") or OS.has_feature("android") or DisplayServer.is_touchscreen_available()
	visible = touch_supported
	
	_bind_hold_action(pad_up, "up")
	_bind_hold_action(pad_down, "down")
	_bind_hold_action(pad_left, "left")
	_bind_hold_action(pad_right, "right")
	
	_bind_hold_action(act_btn, "action")
	_bind_tap_action(tool_btn, "tool_forward")
	_bind_tap_action(seed_btn, "seed_forward")
	_bind_tap_action(build_btn, "build")
	_bind_tap_action(eat_btn, "eat")
	_bind_tap_action(pause_btn, "pause")
	
	if gear_btn:
		gear_btn.pressed.connect(func(): workshop_requested.emit())


func set_touch_enabled(enabled: bool) -> void:
	touch_supported = enabled
	visible = enabled


func update_for_player_state(state: Enum.State) -> void:
	if not touch_supported:
		visible = false
		return
	visible = state == Enum.State.DEFAULT or state == Enum.State.BUILDING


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
