extends Machine

signal shoot_projectile(start_pos: Vector2, dir: Vector2)
@export var max_range := 150
@export var tier: int = 1

func setup(pos: Vector2i, level: Node2D, parent: Node2D):
	super.setup(pos, level, parent)
	connect("shoot_projectile", level.create_projectile)
	apply_mode_tuning()
	update_turret_visuals()


func apply_mode_tuning() -> void:
	if Data.game_mode == Enum.GameMode.AUTOMATION:
		max_range = 220
		if has_node("Timer"):
			$Timer.wait_time = 0.55 if tier == 2 else 0.65
			$Timer.start()
	else:
		max_range = 150
		if has_node("Timer"):
			$Timer.wait_time = 0.85 if tier == 2 else 1.0
			$Timer.start()


func _draw() -> void:
	# Warm procedural lantern halo + subtle turret range ring
	var halo_radius = 24.0 if tier >= 2 else 18.0
	draw_circle(Vector2(0, -4), halo_radius, Color(1.0, 0.78, 0.3, 0.10))
	draw_circle(Vector2(0, -4), halo_radius * 0.55, Color(1.0, 0.85, 0.4, 0.14))
	if tier >= 2:
		# Draw twin brass barrels on shoulders
		draw_rect(Rect2(-8, -14, 3, 6), Color(0.85, 0.68, 0.22))
		draw_rect(Rect2(5, -14, 3, 6), Color(0.85, 0.68, 0.22))
		draw_rect(Rect2(-8, -16, 3, 2), Color(0.3, 0.3, 0.35))
		draw_rect(Rect2(5, -16, 3, 2), Color(0.3, 0.3, 0.35))


func upgrade_turret() -> bool:
	if tier == 1 and Data.gold >= 25:
		Data.change_gold(-25)
		tier = 2
		apply_mode_tuning()
		update_turret_visuals()
		Data.spawn_floating_text("Dual-Cannon Scarecrow!", position + Vector2(0, -18), Color(1.0, 0.85, 0.2))
		Data.request_camera_shake(0.25)
		return true
	return false


func update_turret_visuals() -> void:
	if has_node("Sprite2D"):
		$Sprite2D.modulate = Color(1.2, 1.15, 0.8) if tier >= 2 else Color(1.0, 1.0, 1.0)
	queue_redraw()


func _on_timer_timeout() -> void:
	var blobs = get_tree().get_nodes_in_group("Blobs")
	var valid_blobs = blobs.filter(func(b): return is_instance_valid(b) and b.get("active") != false)
	if valid_blobs:
		var nearest_blob = get_nearest_blob(valid_blobs)
		if is_instance_valid(nearest_blob) and nearest_blob.position.distance_to(position) < max_range:
			var dir = (nearest_blob.position - position).normalized()
			if tier >= 2:
				shoot_projectile.emit(position + Vector2(-6, -6), dir.rotated(-0.12))
				shoot_projectile.emit(position + Vector2(6, -6), dir.rotated(0.12))
			else:
				shoot_projectile.emit(position, dir)


func hit(tool: Enum.Tool, _dir = Vector2.ZERO) -> void:
	if tool == Enum.Tool.AXE:
		delete(coord)
	elif tool == Enum.Tool.HOE or tool == Enum.Tool.SWORD:
		if tier == 1:
			upgrade_turret()


func get_nearest_blob(blobs: Array) -> CharacterBody2D:
	var nearest = blobs[0]
	for blob in blobs:
		if is_instance_valid(blob) and blob.position.distance_to(position) <= nearest.position.distance_to(position):
			nearest = blob
	return nearest
