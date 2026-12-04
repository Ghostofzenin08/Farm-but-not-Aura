extends Machine

enum CropSynergy { NONE, CORN_RAPID, PUMPKIN_HEAVY, TOMATO_SLOW, WHEAT_RELOAD }

signal shoot_projectile(start_pos: Vector2, dir: Vector2)
@export var max_range := 150
@export var tier: int = 1
var active_synergy: CropSynergy = CropSynergy.NONE
var _level_ref: Node = null

func setup(pos: Vector2i, level: Node2D, parent: Node2D):
	super.setup(pos, level, parent)
	_level_ref = level
	connect("shoot_projectile", level.create_projectile)
	apply_mode_tuning()
	update_turret_visuals()


func apply_mode_tuning() -> void:
	var base_range = 220 if Data.game_mode == Enum.GameMode.AUTOMATION else 150
	if active_synergy == CropSynergy.WHEAT_RELOAD:
		base_range += 30
	var range_mult = 1.0 + 0.15 * float(Data.active_perks.get("turret_range", 0))
	max_range = int(round(float(base_range) * range_mult))
	
	var base_wait = (0.55 if tier == 2 else 0.65) if Data.game_mode == Enum.GameMode.AUTOMATION else (0.85 if tier == 2 else 1.0)
	if active_synergy == CropSynergy.CORN_RAPID:
		base_wait *= 0.72
	elif active_synergy == CropSynergy.WHEAT_RELOAD:
		base_wait *= 0.82
	var rate_stacks = int(Data.active_perks.get("turret_rate", 0))
	if rate_stacks > 0:
		base_wait *= pow(0.88, rate_stacks)
	if has_node("Timer"):
		$Timer.wait_time = base_wait
		if $Timer.is_stopped():
			$Timer.start()


func evaluate_crop_synergy() -> CropSynergy:
	var new_synergy = CropSynergy.NONE
	var tree = get_tree()
	if tree:
		for plant in tree.get_nodes_in_group("Plants"):
			if is_instance_valid(plant) and plant.position.distance_squared_to(position) <= 2304.0:
				if "res" in plant and plant.res:
					match plant.res.reward:
						Enum.Item.PUMPKIN:
							new_synergy = CropSynergy.PUMPKIN_HEAVY
							break
						Enum.Item.CORN:
							new_synergy = CropSynergy.CORN_RAPID
						Enum.Item.TOMATO:
							if new_synergy == CropSynergy.NONE:
								new_synergy = CropSynergy.TOMATO_SLOW
						Enum.Item.WHEAT:
							if new_synergy == CropSynergy.NONE:
								new_synergy = CropSynergy.WHEAT_RELOAD
	if new_synergy != active_synergy:
		active_synergy = new_synergy
		apply_mode_tuning()
		queue_redraw()
	return active_synergy


func _draw() -> void:
	# Warm procedural lantern halo + subtle turret range ring
	var halo_radius = 24.0 if tier >= 2 else 18.0
	draw_circle(Vector2(0, -4), halo_radius, Color(1.0, 0.78, 0.3, 0.10))
	draw_circle(Vector2(0, -4), halo_radius * 0.55, Color(1.0, 0.85, 0.4, 0.14))
	if active_synergy != CropSynergy.NONE:
		var syn_col = {
			CropSynergy.CORN_RAPID: Color(1.0, 0.9, 0.25, 0.9),
			CropSynergy.PUMPKIN_HEAVY: Color(1.0, 0.5, 0.15, 0.9),
			CropSynergy.TOMATO_SLOW: Color(1.0, 0.3, 0.45, 0.9),
			CropSynergy.WHEAT_RELOAD: Color(0.55, 0.95, 0.4, 0.9),
		}.get(active_synergy, Color.WHITE)
		draw_arc(Vector2(0, -4), 12.0, 0.0, TAU, 18, syn_col, 1.5)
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
	evaluate_crop_synergy()
	var blobs = get_tree().get_nodes_in_group("Blobs")
	var valid_blobs = blobs.filter(func(b): return is_instance_valid(b) and b.get("active") != false)
	if valid_blobs:
		var nearest_blob = get_nearest_blob(valid_blobs)
		if is_instance_valid(nearest_blob) and nearest_blob.position.distance_to(position) < max_range:
			var dir = (nearest_blob.position - position).normalized()
			if is_instance_valid(_level_ref) and "pending_projectile_synergy" in _level_ref:
				_level_ref.pending_projectile_synergy = active_synergy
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
