class_name Fence extends Machine

@export var tier: int = 1
@export var health: int = 6
@export var max_health: int = 6

func setup(pos: Vector2i, level: Node2D, parent: Node2D):
	super.setup(pos, level, parent)
	add_to_group("Machines")
	add_to_group("Fences")
	add_to_group("Objects")
	update_visuals()


func _draw() -> void:
	if tier == 1:
		# Tier 1: Wooden Pale Fence
		draw_rect(Rect2(-7, -14, 4, 14), Color(0.55, 0.35, 0.17))
		draw_rect(Rect2(3, -14, 4, 14), Color(0.55, 0.35, 0.17))
		draw_rect(Rect2(-8, -11, 16, 3), Color(0.63, 0.42, 0.22))
		draw_rect(Rect2(-8, -5, 16, 3), Color(0.63, 0.42, 0.22))
		draw_line(Vector2(-5, -13), Vector2(-5, -2), Color(0.72, 0.50, 0.28))
		draw_line(Vector2(5, -13), Vector2(5, -2), Color(0.72, 0.50, 0.28))
	else:
		# Tier 2: Spiked Barricade
		draw_rect(Rect2(-7, -14, 4, 14), Color(0.29, 0.22, 0.16))
		draw_rect(Rect2(3, -14, 4, 14), Color(0.29, 0.22, 0.16))
		draw_rect(Rect2(-8, -11, 16, 3), Color(0.42, 0.42, 0.45))
		draw_rect(Rect2(-8, -5, 16, 3), Color(0.42, 0.42, 0.45))
		draw_line(Vector2(-6, -11), Vector2(5, -3), Color(0.35, 0.26, 0.18), 2.0)
		
		# Steel spikes on top + warm ember lantern glow
		draw_circle(Vector2(0, -10), 14.0, Color(1.0, 0.65, 0.25, 0.09))
		var spike_left = PackedVector2Array([Vector2(-6, -14), Vector2(-4, -20), Vector2(-2, -14)])
		var spike_center = PackedVector2Array([Vector2(-1, -14), Vector2(0, -22), Vector2(1, -14)])
		var spike_right = PackedVector2Array([Vector2(2, -14), Vector2(4, -20), Vector2(6, -14)])
		draw_colored_polygon(spike_left, Color(0.88, 0.90, 0.94))
		draw_colored_polygon(spike_center, Color(0.97, 0.98, 1.0))
		draw_colored_polygon(spike_right, Color(0.88, 0.90, 0.94))
		draw_line(Vector2(-4, -20), Vector2(-4, -14), Color(0.6, 0.65, 0.72), 1.0)
		draw_line(Vector2(0, -22), Vector2(0, -14), Color(0.75, 0.8, 0.88), 1.0)
		draw_line(Vector2(4, -20), Vector2(4, -14), Color(0.6, 0.65, 0.72), 1.0)
	
	# Health indication bar if damaged
	if health < max_health:
		var health_ratio = float(health) / float(max_health)
		draw_rect(Rect2(-7, -16, 14, 2), Color(0.2, 0.2, 0.2, 0.75))
		draw_rect(Rect2(-7, -16, 14 * health_ratio, 2), Color(0.25, 0.85, 0.35) if health_ratio > 0.4 else Color(0.9, 0.25, 0.25))


func damage(amount: int = 1, attacker: Node2D = null) -> void:
	health -= amount
	Data.request_camera_shake(0.15)
	Data.spawn_floating_text("-%d" % amount, position + Vector2(0, -12), Color(1.0, 0.4, 0.2))
	queue_redraw()
	
	if tier >= 2 and is_instance_valid(attacker) and attacker.has_method("hit"):
		var knock = (attacker.position - position).normalized() if attacker.position != position else Vector2.UP
		var hits = 1 + int(Data.active_perks.get("spike_thorns", 0))
		for _i in range(hits):
			if is_instance_valid(attacker) and attacker.get("active") != false:
				attacker.hit(Enum.Tool.SWORD, knock)
		Data.spawn_floating_text("Spike Hit!", position + Vector2(0, -22), Color(1.0, 0.85, 0.2))
	
	if health <= 0:
		Data.spawn_floating_text("Fence Broken!", position + Vector2(0, -12), Color(0.9, 0.25, 0.25))
		queue_free()


func upgrade() -> bool:
	if tier == 1 and Data.items.get(Enum.Item.WOOD, 0) >= 4:
		Data.change_item(Enum.Item.WOOD, -4)
		tier = 2
		max_health = 12
		health = 12
		update_visuals()
		Data.spawn_floating_text("Upgraded: Spiked Barricade!", position + Vector2(0, -18), Color(1.0, 0.85, 0.2))
		Data.request_camera_shake(0.2)
		return true
	return false


func repair() -> bool:
	if health < max_health and Data.items.get(Enum.Item.WOOD, 0) >= 1:
		Data.change_item(Enum.Item.WOOD, -1)
		health = mini(max_health, health + 4)
		update_visuals()
		Data.spawn_floating_text("Repaired! (%d/%d)" % [health, max_health], position + Vector2(0, -18), Color(0.35, 0.9, 0.45))
		return true
	return false


func update_visuals() -> void:
	queue_redraw()


func hit(tool: Enum.Tool, _dir = Vector2.ZERO) -> void:
	if tool == Enum.Tool.AXE:
		delete(coord)
	elif tool == Enum.Tool.HOE or tool == Enum.Tool.SWORD:
		if tier == 1:
			upgrade()
