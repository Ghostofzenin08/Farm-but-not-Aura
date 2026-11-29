extends Machine

signal shoot_projectile(start_pos: Vector2, dir: Vector2)
@export var max_range := 150

func setup(pos: Vector2i, level: Node2D, parent: Node2D):
	super.setup(pos, level, parent)
	connect("shoot_projectile", level.create_projectile)
	apply_mode_tuning()


func apply_mode_tuning() -> void:
	if Data.game_mode == Enum.GameMode.AUTOMATION:
		max_range = 220
		if has_node("Timer"):
			$Timer.wait_time = 0.65
			$Timer.start()
	else:
		max_range = 150
		if has_node("Timer"):
			$Timer.wait_time = 1.0
			$Timer.start()


func _on_timer_timeout() -> void:
	var blobs = get_tree().get_nodes_in_group("Blobs")
	var valid_blobs = blobs.filter(func(b): return is_instance_valid(b) and b.get("active") != false)
	if valid_blobs:
		var nearest_blob = get_nearest_blob(valid_blobs)
		if is_instance_valid(nearest_blob) and nearest_blob.position.distance_to(position) < max_range:
			shoot_projectile.emit(position, (nearest_blob.position - position).normalized())


func get_nearest_blob(blobs: Array) -> CharacterBody2D:
	var nearest = blobs[0]
	for blob in blobs:
		if is_instance_valid(blob) and blob.position.distance_to(position) <= nearest.position.distance_to(position):
			nearest = blob
	return nearest
