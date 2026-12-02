extends Machine


signal water_plants(coord: Vector2i, radius: int, fertilize: bool)
@export var tier: int = 1

func setup(pos: Vector2i, level: Node2D, parent: Node2D):
	super.setup(pos, level, parent)
	connect("water_plants", level.water_plants)
	update_visuals()


func _draw() -> void:
	if tier >= 2:
		# Tier 2: Fertilizer Infusion brass & emerald ring
		draw_arc(Vector2.ZERO, 10.0, 0.0, TAU, 16, Color(0.25, 0.85, 0.45, 0.85), 1.5)
		draw_circle(Vector2(-7, -7), 2.0, Color(0.95, 0.8, 0.25))
		draw_circle(Vector2(7, -7), 2.0, Color(0.95, 0.8, 0.25))


func upgrade_sprinkler() -> bool:
	if tier == 1 and Data.gold >= 25:
		Data.change_gold(-25)
		tier = 2
		update_visuals()
		Data.spawn_floating_text("Fertilizer Sprinkler!", position + Vector2(0, -18), Color(0.35, 0.95, 0.5))
		Data.request_camera_shake(0.2)
		return true
	return false


func update_visuals() -> void:
	if has_node("AnimatedSprite2D"):
		$AnimatedSprite2D.modulate = Color(0.85, 1.15, 0.85) if tier >= 2 else Color(1.0, 1.0, 1.0)
	queue_redraw()


func hit(tool: Enum.Tool, _dir = Vector2.ZERO) -> void:
	if tool == Enum.Tool.AXE:
		delete(coord)
	elif tool == Enum.Tool.HOE or tool == Enum.Tool.SWORD:
		if tier == 1:
			upgrade_sprinkler()


func _on_timer_timeout() -> void:
	if has_node("AnimatedSprite2D"):
		$AnimatedSprite2D.play("action")
		if has_node("GPUParticles2D"):
			$GPUParticles2D.emitting = true
		await $AnimatedSprite2D.animation_finished
		$AnimatedSprite2D.play("default")
	var radius = 2 if tier >= 2 else 1
	water_plants.emit(coord, radius, tier >= 2)
