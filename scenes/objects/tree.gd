extends StaticBody2D

const apple_texture = preload("res://graphics/plants/apple.png")
var health := 3:
	set(value):
		health = value
		if health <= 0:
			$FlashSprite2D.hide()
			$Stump.show()
			var shape = RectangleShape2D.new()
			shape.size = Vector2(12,6)
			$CollisionShape2D.shape = shape
			$CollisionShape2D.position.y = 8
			var wood_count = randi_range(2,4)
			Data.change_item(Enum.Item.WOOD, wood_count)
			Data.spawn_floating_text("+%d Wood" % wood_count, global_position + Vector2(0, -10), Color(0.85, 0.65, 0.35))
			Data.request_camera_shake(0.35)


func _ready() -> void:
	$FlashSprite2D.frame = [0,1].pick_random()
	create_apples(randi_range(0,3))


func hit(tool: Enum.Tool):
	if tool == Enum.Tool.AXE and health > 0:
		$FlashSprite2D.flash()
		get_apple()
		health -= 1
		Data.request_camera_shake(0.2)


func create_apples(num: int):
	var apple_markers = $AppleSpawnPositions.get_children().duplicate(true)
	for i in num:
		var pos_marker = apple_markers.pop_at(randi_range(0, apple_markers.size() - 1))
		var sprite = Sprite2D.new()
		sprite.texture = apple_texture
		$Apples.add_child(sprite)
		sprite.position = pos_marker.position


func get_apple():
	if $Apples.get_children():
		$Apples.get_children().pick_random().queue_free()
		Data.change_item(Enum.Item.APPLE)
		Data.spawn_floating_text("+1 Apple", global_position + Vector2(0, -20), Color(0.95, 0.3, 0.3))


var regrow_days := 0

func reset():
	if health > 0:
		for apple in $Apples.get_children():
			apple.queue_free()
		create_apples(randi_range(0,3))
		health = 3
	else:
		regrow_days += 1
		if regrow_days >= 2:
			regrow_days = 0
			health = 3
			$FlashSprite2D.show()
			$Stump.hide()
			var shape = CapsuleShape2D.new()
			shape.radius = 4
			shape.height = 14
			$CollisionShape2D.shape = shape
			$CollisionShape2D.position = Vector2(0, 4)
			create_apples(randi_range(0,2))
