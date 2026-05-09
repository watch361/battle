extends Area2D

var damage: int = 10
var lifetime: float = 3.0
var age: float = 0.0

func _ready():
	var collision: CollisionShape2D = CollisionShape2D.new()
	var shape: CircleShape2D = CircleShape2D.new()
	shape.radius = 12
	collision.shape = shape
	add_child(collision)
	
	collision_layer = 4
	collision_mask = 4
	monitoring = true
	
	body_entered.connect(_on_body_entered)

func _process(delta: float):
	age += delta
	if age >= lifetime:
		queue_free()

func _draw():
	draw_circle(Vector2.ZERO, 12, Color(0.4, 0.2, 0.5, 0.8))
	
	for i in range(8):
		var angle: float = i * PI / 4
		var tip: Vector2 = Vector2(cos(angle), sin(angle)) * 15
		draw_line(Vector2.ZERO, tip, Color(0.7, 0.3, 0.9, 0.9), 2)

func _on_body_entered(body: Node2D):
	if body is BattleBall:
		body.take_damage(damage)
		_create_hit_effect()
		queue_free()

func _create_hit_effect():
	var effect: Sprite2D = Sprite2D.new()
	effect.position = position
	effect.texture = _create_effect_texture()
	get_tree().current_scene.add_child(effect)
	
	var tween: Tween = create_tween()
	tween.tween_property(effect, "scale", Vector2(2, 2), 0.2)
	tween.tween_property(effect, "modulate:a", 0.0, 0.2)
	tween.tween_callback(effect.queue_free)

func _create_effect_texture() -> Texture2D:
	var size: int = 20
	var image: Image = Image.new()
	image.create(size, size, false, Image.FORMAT_RGBA8)
	
	for i in range(size):
		for j in range(size):
			var dist: float = Vector2(i - size/2, j - size/2).length()
			if dist < size/2:
				var alpha_val: float = 0.8 * (1 - dist / (size/2))
				image.set_pixel(i, j, Color(0.9, 0.5, 1, alpha_val))
	
	var texture: ImageTexture = ImageTexture.new()
	texture.create_from_image(image)
	return texture
