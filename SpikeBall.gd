extends BattleBall

var damage: int = 12
var self_damage: int = 8
var spike_damage: int = 10
var attack_cooldown: float = 0.3
var last_attack_time: float = 0.0
var spike_timer: float = 0.0
var spike_interval: float = 1.0

func _ready():
	super._ready()
	ball_color = Color(0.6, 0.3, 0.8)
	body_entered_ball.connect(_on_body_entered_ball)
	print("SpikeBall ready!")

func _process(delta: float):
	super._process(delta)
	
	spike_timer += delta
	if spike_timer >= spike_interval:
		spike_timer = 0
		_place_spike()
		print("Spike placed at: ", global_position)

func _draw():
	super._draw()
	
	draw_arc(Vector2.ZERO, radius + 5, 0, PI * 2, 8, Color(0.8, 0.4, 0.9, 0.6), 2)

func _on_body_entered_ball(body: Node2D):
	if body is BattleBall and body != self:
		if body.is_player_one == is_player_one:
			return
		
		var current_time: float = Time.get_ticks_msec() / 1000.0
		if current_time - last_attack_time >= attack_cooldown:
			last_attack_time = current_time
			_trigger_attack(body)

func _trigger_attack(enemy: BattleBall):
	take_damage(self_damage)

func _place_spike():
	var spike: Area2D = Area2D.new()
	spike.position = global_position
	spike.name = "Spike"
	
	var collision: CollisionShape2D = CollisionShape2D.new()
	var shape: CircleShape2D = CircleShape2D.new()
	shape.radius = 15
	collision.shape = shape
	
	spike.add_child(collision)
	spike.collision_layer = 2
	spike.collision_mask = 2
	spike.monitoring = true
	
	spike.body_entered.connect(_on_spike_body_entered)
	
	get_tree().current_scene.add_child(spike)
	
	var spike_sprite: Sprite2D = Sprite2D.new()
	spike_sprite.texture = _create_spike_texture()
	spike_sprite.scale = Vector2(0.5, 0.5)
	spike.add_child(spike_sprite)

func _on_spike_body_entered(body: Node2D):
	if body is BattleBall and body != self:
		if body.is_player_one == is_player_one:
			return
		body.take_damage(spike_damage)

func _create_spike_texture() -> Texture2D:
	var size: int = 32
	var image: Image = Image.create(size, size, false, Image.FORMAT_RGBA8)
	
	for i in range(size):
		for j in range(size):
			var dist: float = Vector2(i - size/2, j - size/2).length()
			if dist < 15:
				var alpha_val: float = 0.9
				image.set_pixel(i, j, Color(1, 1, 1, alpha_val))
	
	var texture: ImageTexture = ImageTexture.create_from_image(image)
	return texture
