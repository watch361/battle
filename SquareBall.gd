extends BattleBall

var damage: int = 15
var self_damage: int = 5
var laser_damage: int = 20
var attack_cooldown: float = 0.3
var last_attack_time: float = 0.0
var laser_timer: float = 0.0
var laser_interval: float = 3.0
var laser_range: float = 400.0

func _ready():
	super._ready()
	ball_color = Color(0.3, 0.8, 0.6)
	body_entered_ball.connect(_on_body_entered_ball)
	print("SquareBall ready!")

func _process(delta: float):
	super._process(delta)
	
	laser_timer += delta
	if laser_timer >= laser_interval:
		laser_timer = 0
		_fire_laser()

func _draw():
	var half_size: float = radius
	draw_rect(Rect2(-half_size, -half_size, half_size * 2, half_size * 2), ball_color)
	draw_rect(Rect2(-half_size, -half_size, half_size * 2, half_size * 2), Color(1, 1, 1, 0.3), false, 2)

func _on_body_entered_ball(body: Node2D):
	if body is BattleBall and body != self:
		if body.is_player_one == is_player_one:
			return
		
		var current_time: float = Time.get_ticks_msec() / 1000.0
		if current_time - last_attack_time >= attack_cooldown:
			last_attack_time = current_time
			_trigger_attack(body)

func _trigger_attack(enemy: BattleBall):
	enemy.take_damage(damage)
	take_damage(self_damage)

func _fire_laser():
	var enemies: Array = []
	
	for child in get_tree().current_scene.get_children():
		if child is BattleBall and child != self and child.is_player_one != is_player_one:
			enemies.append(child)
	
	if enemies.size() > 0:
		var target: BattleBall = enemies[0]
		
		var direction: Vector2 = (target.global_position - global_position).normalized()
		
		var laser: Area2D = Area2D.new()
		laser.position = global_position
		laser.name = "Laser"
		
		var collision: CollisionShape2D = CollisionShape2D.new()
		var shape: RectangleShape2D = RectangleShape2D.new()
		shape.size = Vector2(laser_range, 12)
		collision.shape = shape
		collision.position = Vector2(laser_range / 2, 0)
		
		laser.add_child(collision)
		laser.collision_layer = 2
		laser.collision_mask = 2
		laser.monitoring = true
		laser.rotation = direction.angle()
		
		laser.body_entered.connect(_on_laser_body_entered)
		
		get_tree().current_scene.add_child(laser)
		
		var laser_sprite: Sprite2D = Sprite2D.new()
		laser_sprite.texture = _create_laser_texture()
		laser_sprite.scale = Vector2(laser_range / 50, 1)
		laser_sprite.position = Vector2(laser_range / 2, 0)
		laser.add_child(laser_sprite)
		
		var timer: Timer = Timer.new()
		timer.wait_time = 0.3
		timer.one_shot = true
		timer.timeout.connect(laser.queue_free)
		laser.add_child(timer)
		timer.start()

func _on_laser_body_entered(body: Node2D):
	if body is BattleBall and body != self:
		if body.is_player_one == is_player_one:
			return
		body.take_damage(laser_damage)

func _create_laser_texture() -> Texture2D:
	var size: int = 50
	var image: Image = Image.create(size, 16, false, Image.FORMAT_RGBA8)
	
	for i in range(size):
		for j in range(16):
			var center_y: float = 8
			var dist_y: float = abs(j - center_y)
			
			if dist_y < 6:
				var alpha_val: float = 1.0
				image.set_pixel(i, j, Color(1, 1, 1, alpha_val))
	
	var texture: ImageTexture = ImageTexture.create_from_image(image)
	return texture
