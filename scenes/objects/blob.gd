extends CharacterBody2D

enum BlobType {STANDARD, SPEED_CRAWLER, ARMORED_BRUTE, GARGANTUAN_BOSS}
@export var blob_type: BlobType = BlobType.STANDARD

var direction: Vector2
var speed := 20
var push_distance := 130
var push_direction: Vector2
var health := 3:
	set(value):
		health = value
		if health <= 0 and active:
			death(true)
var plant_target: StaticBody2D
var active: bool = true

var aggro_target: Node2D = null
var aggro_radius: float = 140.0
var aggro_speed: float = 30.0
var attack_cooldown: float = 0.0
var slow_timer: float = 0.0

@onready var player = get_tree().get_first_node_in_group('Player')

func setup(start_pos, target, parent, type: BlobType = BlobType.STANDARD):
	position = start_pos
	parent.add_child(self)
	plant_target = target
	apply_blob_type(type)
	if type == BlobType.GARGANTUAN_BOSS and has_node("AudioStreamPlayer2D"):
		$AudioStreamPlayer2D.pitch_scale = 0.55
		$AudioStreamPlayer2D.play()


func apply_blob_type(type: BlobType) -> void:
	blob_type = type
	match blob_type:
		BlobType.SPEED_CRAWLER:
			speed = 38
			aggro_speed = 46
			push_distance = 150
			health = 1
			modulate = Color(1.0, 0.45, 0.85)
			scale = Vector2(0.85, 0.85)
		BlobType.ARMORED_BRUTE:
			speed = 13
			aggro_speed = 17
			push_distance = 35
			health = 7
			modulate = Color(0.65, 0.70, 0.76)
			scale = Vector2(1.25, 1.25)
		BlobType.GARGANTUAN_BOSS:
			speed = 11
			aggro_speed = 15
			push_distance = 18
			health = 18
			modulate = Color(0.95, 0.25, 0.35)
			scale = Vector2(1.75, 1.75)
		BlobType.STANDARD:
			speed = 20
			aggro_speed = 30
			push_distance = 130
			health = 3
			modulate = Color(1.0, 1.0, 1.0)
			scale = Vector2(1.0, 1.0)
	queue_redraw()


func apply_slow(duration: float = 2.0) -> void:
	slow_timer = maxf(slow_timer, duration)


func _draw() -> void:
	match blob_type:
		BlobType.SPEED_CRAWLER:
			# Twin speed fins + cyan streak
			var left_fin = PackedVector2Array([Vector2(-6, -2), Vector2(-12, -6), Vector2(-4, 2)])
			var right_fin = PackedVector2Array([Vector2(6, -2), Vector2(12, -6), Vector2(4, 2)])
			draw_colored_polygon(left_fin, Color(0.35, 0.95, 1.0, 0.85))
			draw_colored_polygon(right_fin, Color(0.35, 0.95, 1.0, 0.85))
			draw_line(Vector2(-7, 5), Vector2(7, 5), Color(1.0, 0.9, 0.35, 0.7), 1.5)
		BlobType.ARMORED_BRUTE:
			# Heavy steel shoulder & front armor plates
			draw_rect(Rect2(-9, -6, 4, 10), Color(0.45, 0.50, 0.58))
			draw_rect(Rect2(5, -6, 4, 10), Color(0.45, 0.50, 0.58))
			draw_rect(Rect2(-7, -8, 14, 3), Color(0.75, 0.80, 0.86))
		BlobType.GARGANTUAN_BOSS:
			draw_arc(Vector2.ZERO, 11.0, 0.0, TAU, 20, Color(1.0, 0.2, 0.2, 0.75), 1.5)
			var crown = PackedVector2Array([Vector2(-5, -9), Vector2(-3, -14), Vector2(0, -10), Vector2(3, -14), Vector2(5, -9)])
			draw_colored_polygon(crown, Color(1.0, 0.85, 0.2))
			draw_line(Vector2(-10, 0), Vector2(-14, -3), Color(0.95, 0.2, 0.25), 2.0)
			draw_line(Vector2(10, 0), Vector2(14, -3), Color(0.95, 0.2, 0.25), 2.0)


func _physics_process(delta: float) -> void:
	if not active:
		return
	
	if attack_cooldown > 0.0:
		attack_cooldown -= delta
	if slow_timer > 0.0:
		slow_timer = maxf(0.0, slow_timer - delta)
	var slow_mult = 0.55 if slow_timer > 0.0 else 1.0
	
	if not is_instance_valid(player):
		player = get_tree().get_first_node_in_group('Player')
	
	# Check for blocking fences only when ready to attack
	if attack_cooldown <= 0.0:
		for fence in get_tree().get_nodes_in_group("Fences"):
			if is_instance_valid(fence) and position.distance_squared_to(fence.position) < 256.0:
				attack_fence(fence)
				break
	
	# Evaluate mode-dependent aggro
	if Data.game_mode == Enum.GameMode.ACTIVE_COMBAT and is_instance_valid(player):
		var dist_to_player = position.distance_to(player.position)
		if dist_to_player <= aggro_radius:
			aggro_target = player
		elif dist_to_player > aggro_radius * 1.6:
			aggro_target = null
	else:
		aggro_target = null
	
	if is_instance_valid(aggro_target):
		direction = (aggro_target.position - position).normalized()
		velocity = direction * aggro_speed * slow_mult + push_direction
		move_and_slide()
		
		if position.distance_to(player.position) < 16.0 and attack_cooldown <= 0.0 and active:
			attack_player()
	elif is_instance_valid(plant_target):
		direction = (plant_target.position - position).normalized()
		velocity = direction * speed * slow_mult + push_direction
		move_and_slide()
		if position.distance_to(plant_target.position) < 10 and active:
			plant_target.damage()
			Data.crops_lost_today += 1
			active = false
			death(false)
	else:
		var plants = get_tree().get_nodes_in_group('Plants')
		if plants:
			plant_target = plants.pick_random()
		else:
			death(false)


func attack_player() -> void:
	if not is_instance_valid(player):
		return
	attack_cooldown = 1.2
	var drain = 15.0 if blob_type == BlobType.GARGANTUAN_BOSS else (10.0 if blob_type == BlobType.ARMORED_BRUTE else 6.0)
	Data.change_energy(-drain)
	Data.request_camera_shake(0.35)
	Data.spawn_floating_text("-%d Energy" % int(drain), player.position + Vector2(0, -18), Color(1.0, 0.25, 0.25))
	var knock_dir = (player.position - position).normalized() if player.position != position else Vector2.UP
	push(knock_dir * -1)
	if has_node("AudioStreamPlayer2D"):
		$AudioStreamPlayer2D.pitch_scale = randf_range(0.85, 1.05)
		$AudioStreamPlayer2D.play()


func attack_fence(fence: Node2D) -> void:
	attack_cooldown = 1.0
	if fence.has_method("damage"):
		var dmg = 3 if blob_type == BlobType.GARGANTUAN_BOSS else (2 if blob_type == BlobType.ARMORED_BRUTE else 1)
		fence.damage(dmg, self)
	if has_node("AudioStreamPlayer2D"):
		$AudioStreamPlayer2D.pitch_scale = randf_range(0.9, 1.1)
		$AudioStreamPlayer2D.play()


func push(dir = Vector2.ZERO):
	var tree = get_tree()
	if not tree:
		return
	var tween = tree.create_tween()
	var fallback_pos = player.position if is_instance_valid(player) else (position + Vector2.RIGHT)
	var target_dir = dir if dir != Vector2.ZERO else (fallback_pos - position).normalized()
	var target =  target_dir * -1 * push_distance
	tween.tween_property(self, "push_direction", target, 0.1)
	tween.tween_property(self, "push_direction", Vector2.ZERO, 0.2)


func death(killed_by_weapon: bool = false):
	if not active and health > 0:
		return
	active = false
	speed = 0
	aggro_target = null
	remove_from_group("Blobs")
	remove_from_group("Objects")
	Data.request_camera_shake(0.45)
	
	if killed_by_weapon or (Data.game_mode == Enum.GameMode.ACTIVE_COMBAT and is_instance_valid(player) and position.distance_to(player.position) < 90.0):
		Data.record_blob_defeat()
		drop_combat_loot()
		
	if has_node("AnimationPlayer"):
		$AnimationPlayer.play("explode")
	else:
		queue_free()


func drop_combat_loot() -> void:
	var gold_bounty = 8
	if blob_type == BlobType.SPEED_CRAWLER:
		gold_bounty = 10
	elif blob_type == BlobType.ARMORED_BRUTE:
		gold_bounty = 18
	elif blob_type == BlobType.GARGANTUAN_BOSS:
		gold_bounty = 50
	
	Data.change_gold(gold_bounty)
	if blob_type == BlobType.GARGANTUAN_BOSS:
		Data.spawn_floating_text("BOSS DEFEATED! +%d G" % gold_bounty, global_position + Vector2(0, -18), Color(1.0, 0.85, 0.2))
	else:
		Data.spawn_floating_text("+%d G Bounty" % gold_bounty, global_position + Vector2(0, -16), Color(1.0, 0.85, 0.2))
	
	if blob_type == BlobType.GARGANTUAN_BOSS:
		Data.change_item(Enum.Item.WOOD, 4)
		Data.change_item(Enum.Item.APPLE, 2)
		Data.spawn_floating_text("+4 Wood, +2 Apple", global_position + Vector2(0, -32), Color(0.85, 0.65, 0.35))
	elif blob_type == BlobType.ARMORED_BRUTE:
		Data.change_item(Enum.Item.WOOD, 2)
		Data.spawn_floating_text("+2 Wood", global_position + Vector2(10, -28), Color(0.85, 0.65, 0.35))
	else:
		var drop_roll = randf()
		if drop_roll < 0.40:
			Data.change_item(Enum.Item.WOOD, 1)
			Data.spawn_floating_text("+1 Wood", global_position + Vector2(10, -28), Color(0.85, 0.65, 0.35))
		elif drop_roll < 0.65:
			Data.change_item(Enum.Item.APPLE, 1)
			Data.spawn_floating_text("+1 Apple", global_position + Vector2(-10, -28), Color(0.95, 0.3, 0.3))


func hit(tool: Enum.Tool, dir = Vector2.ZERO):
	if not active or health <= 0:
		return
	if tool == Enum.Tool.SWORD:
		if has_node("FlashSprite2D"):
			$FlashSprite2D.flash()
		push(dir)
		var sword_dmg = 2 if Data.sword_tier >= 2 else 1
		health -= sword_dmg
		Data.request_camera_shake(0.4 if blob_type == BlobType.GARGANTUAN_BOSS else 0.3)
		Data.spawn_floating_text("-%d" % sword_dmg, global_position + Vector2(0, -12), Color(1.0, 0.35, 0.2))
		if blob_type == BlobType.GARGANTUAN_BOSS and is_inside_tree():
			var pulse = create_tween()
			scale = Vector2(1.88, 1.88)
			pulse.tween_property(self, "scale", Vector2(1.75, 1.75), 0.12)
		if has_node("AudioStreamPlayer2D"):
			$AudioStreamPlayer2D.pitch_scale = randf_range(0.65, 0.8) if blob_type == BlobType.GARGANTUAN_BOSS else randf_range(1.2, 1.4)
			$AudioStreamPlayer2D.play()
		if Data.game_mode == Enum.GameMode.ACTIVE_COMBAT and is_instance_valid(player):
			aggro_target = player
