extends Node2D

@export var arc_angle: float = PI * 0.75
@export var radius: float = 24.0
@export var arc_color: Color = Color(1.0, 1.0, 1.0, 0.95)
@export var glow_color: Color = Color(0.35, 0.75, 1.0, 0.55)
@export var duration: float = 0.16

var progress: float = 0.0

func _ready() -> void:
	var tween = create_tween()
	tween.tween_property(self, "progress", 1.0, duration).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.parallel().tween_property(self, "modulate:a", 0.0, duration).set_delay(duration * 0.35)
	tween.tween_callback(queue_free)


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	var start_a = -arc_angle * 0.5
	var cur_a = start_a + arc_angle * progress
	var points = PackedVector2Array()
	var glow_points = PackedVector2Array()
	var segments = 16
	
	for i in range(segments + 1):
		var t = float(i) / float(segments)
		var a = lerp(start_a, cur_a, t)
		var r = radius * (0.8 + 0.25 * sin(t * PI)) + 3.0
		glow_points.append(Vector2(cos(a), sin(a)) * r)
	if glow_points.size() > 1:
		draw_polyline(glow_points, glow_color, 4.0, true)
	
	for i in range(segments + 1):
		var t = float(i) / float(segments)
		var a = lerp(start_a, cur_a, t)
		var r = radius * (0.8 + 0.25 * sin(t * PI))
		points.append(Vector2(cos(a), sin(a)) * r)
	if points.size() > 1:
		draw_polyline(points, arc_color, 2.0, true)
