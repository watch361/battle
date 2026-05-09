extends BattleBall

var damage: int = 15

func _ready():
	super._ready()
	ball_color = Color(0.3, 0.6, 1)
	body_entered_ball.connect(_on_body_entered_ball)

func _on_body_entered_ball(body: Node2D):
	if body is BattleBall and body != self:
		body.take_damage(damage)
		_create_hit_effect(body.position)

func _create_hit_effect(pos: Vector2):
	for i in range(5):
		var spark: Sprite2D = Sprite2D.new()
		spark.position = pos
		spark.texture = _create_spark_texture()
		spark.rotation = randf() * PI * 2
		get_tree().current_scene.add_child(spark)
		
		var tween: Tween = create_tween()
		var angle: float = i * PI * 2 / 5
		var dir: Vector2 = Vector2(cos(angle), sin(angle))
		tween.tween_property(spark, "position", pos + dir * 30, 0.2)
		tween.parallel().tween_property(spark, "modulate:a", 0.0, 0.2)
		tween.tween_callback(spark.queue_free)

func _create_spark_texture() -> Texture2D:
	var size: int = 12
	var image: Image = Image.create(size, size, false, Image.FORMAT_RGBA8)
	
	var colors: Array = [Color(0.3, 0.6, 1), Color(0.5, 0.8, 1), Color(0.2, 0.4, 0.9)]
	var color: Color = colors[randi() % colors.size()]
	
	for i in range(size):
		for j in range(size):
			var dist: float = Vector2(i - size/2, j - size/2).length()
			if dist < size/2:
				var alpha_val: float = 1.0 * (1 - dist / (size/2))
				image.set_pixel(i, j, Color(color.r, color.g, color.b, alpha_val))
	
	var texture: ImageTexture = ImageTexture.create_from_image(image)
	return texture
