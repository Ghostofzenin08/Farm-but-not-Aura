extends Control

signal vector_changed(vec: Vector2)

@export var max_radius: float = 85.0
@export var deadzone: float = 0.15

var _touch_index: int = -1
var _mouse_dragging: bool = false
var _output: Vector2 = Vector2.ZERO
var _knob_offset: Vector2 = Vector2.ZERO


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	queue_redraw()


func get_output() -> Vector2:
	return _output


func _draw() -> void:
	var center = size * 0.5
	# Outer base circle
	draw_circle(center, max_radius, Color(0.08, 0.12, 0.14, 0.55))
	draw_arc(center, max_radius, 0.0, TAU, 36, Color(0.9, 0.95, 1.0, 0.75), 3.0)
	# Subtle inner deadzone ring
	draw_arc(center, max_radius * deadzone, 0.0, TAU, 20, Color(1.0, 1.0, 1.0, 0.25), 1.5)
	# Directional ticks (up, down, left, right)
	for angle in [0.0, PI * 0.5, PI, PI * 1.5]:
		var dir = Vector2.RIGHT.rotated(angle)
		draw_line(center + dir * (max_radius - 12.0), center + dir * (max_radius - 4.0), Color(1.0, 1.0, 1.0, 0.6), 2.5)
	# Movable thumb knob
	var knob_pos = center + _knob_offset
	var knob_color = Color(0.95, 0.85, 0.3, 0.92) if _output.length() > 0.0 else Color(0.85, 0.92, 0.98, 0.88)
	draw_circle(knob_pos, 34.0, knob_color)
	draw_arc(knob_pos, 34.0, 0.0, TAU, 24, Color(0.15, 0.2, 0.25, 0.9), 2.5)


func _gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed and _touch_index == -1:
			_touch_index = event.index
			_update_stick(event.position)
			accept_event()
		elif not event.pressed and event.index == _touch_index:
			_reset_stick()
			accept_event()
	elif event is InputEventScreenDrag and event.index == _touch_index:
		_update_stick(event.position)
		accept_event()
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			_mouse_dragging = true
			_update_stick(event.position)
			accept_event()
		elif _mouse_dragging:
			_mouse_dragging = false
			_reset_stick()
			accept_event()
	elif event is InputEventMouseMotion and _mouse_dragging:
		_update_stick(event.position)
		accept_event()


func _update_stick(local_pos: Vector2) -> void:
	var center = size * 0.5
	var delta = local_pos - center
	if delta.length() > max_radius:
		delta = delta.normalized() * max_radius
	_knob_offset = delta
	var raw = delta / max_radius
	if raw.length() < deadzone:
		_output = Vector2.ZERO
	else:
		_output = raw
	_apply_input_actions(_output)
	vector_changed.emit(_output)
	queue_redraw()


func _reset_stick() -> void:
	_touch_index = -1
	_mouse_dragging = false
	_knob_offset = Vector2.ZERO
	_output = Vector2.ZERO
	_apply_input_actions(Vector2.ZERO)
	vector_changed.emit(Vector2.ZERO)
	queue_redraw()


func _apply_input_actions(vec: Vector2) -> void:
	_set_axis("left", maxf(0.0, -vec.x))
	_set_axis("right", maxf(0.0, vec.x))
	_set_axis("up", maxf(0.0, -vec.y))
	_set_axis("down", maxf(0.0, vec.y))


func _set_axis(action_name: String, strength: float) -> void:
	if not InputMap.has_action(action_name):
		return
	if strength > 0.01:
		Input.action_press(action_name, strength)
	elif Input.is_action_pressed(action_name):
		Input.action_release(action_name)
