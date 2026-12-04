extends Area2D

var direction: Vector2
var speed := 150
var synergy: int = 0

func setup(start_pos: Vector2, new_direction: Vector2, crop_synergy: int = 0):
	position = start_pos
	direction = new_direction
	synergy = crop_synergy
	match synergy:
		1: modulate = Color(1.0, 0.92, 0.35) # Corn Rapid
		2:
			modulate = Color(1.0, 0.52, 0.18) # Pumpkin Heavy
			scale = Vector2(1.35, 1.35)
		3: modulate = Color(1.0, 0.35, 0.5) # Tomato Slow
		4: modulate = Color(0.6, 1.0, 0.45) # Wheat Reload


func _process(delta: float) -> void:
	position += direction * speed * delta


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("Blobs"):
		if synergy == 2:
			body.hit(Enum.Tool.SWORD, direction * -2.2)
			if is_instance_valid(body) and body.get("active") != false:
				body.hit(Enum.Tool.SWORD, Vector2.ZERO)
		else:
			body.hit(Enum.Tool.SWORD, direction * -1)
			if synergy == 3 and is_instance_valid(body) and body.has_method("apply_slow"):
				body.apply_slow(2.0)
	queue_free()
