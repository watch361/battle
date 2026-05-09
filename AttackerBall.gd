extends BattleBall

var attack_zone: Area2D
var attack_zone_angle: float = PI / 4
var attack_zone_radius: float = 45.0
var rotation_speed: float = 3.5
var current_rotation: float = 0.0
var damage_to_enemy: int = 8
var damage_to_self: int = 5
var attack_cooldown: float = 0.3
var last_attack_time: float = 0.0
var split_count: int = 0
var max_splits: int = 3
var is_attacking: bool = true
var split_cooldown: float = 1.5
var last_split_time: float = 0.0

func _ready():
	super._ready()
	ball_color = Color(1, 0.5, 0.3)
	_setup_attack_zone()
	body_entered_ball.connect(_on_body_entered_direct)

func _setup_attack_zone():
	attack_zone = Area2D.new()
	
	var collision: CollisionShape2D = CollisionShape2D.new()
	var shape: CircleShape2D = CircleShape2D.new()
	shape.radius = attack_zone_radius
	collision.shape = shape
	
	attack_zone.add_child(collision)
	attack_zone.collision_layer = 2
	attack_zone.collision_mask = 2
	attack_zone.monitoring = true
	
	add_child(attack_zone)
	
	attack_zone.body_entered.connect(_on_attack_zone_body_entered)

func _process(delta: float):
	super._process(delta)
	
	var game_speed: float = 1.0
	if get_parent().has_method("get_game_speed"):
		game_speed = get_parent().get_game_speed()
	elif get_parent().has_method("_get_game_speed"):
		game_speed = get_parent()._get_game_speed()
	
	if is_attacking:
		current_rotation += rotation_speed * delta * game_speed
		attack_zone.rotation = current_rotation

func _draw():
	super._draw()
	
	if is_attacking:
		var half_angle: float = attack_zone_angle / 2
		
		var points: PackedVector2Array = []
		points.append(Vector2.ZERO)
		
		var steps: int = 20
		for i in range(steps + 1):
			var angle: float = -half_angle + (half_angle * 2) * i / steps + current_rotation
			var pos: Vector2 = Vector2(cos(angle), sin(angle)) * attack_zone_radius
			points.append(pos)
		
		draw_colored_polygon(points, Color(1, 0.2, 0.2, 0.3))
		
		for i in range(steps):
			var angle1: float = -half_angle + (half_angle * 2) * i / steps + current_rotation
			var angle2: float = -half_angle + (half_angle * 2) * (i + 1) / steps + current_rotation
			var pos1: Vector2 = Vector2(cos(angle1), sin(angle1)) * attack_zone_radius
			var pos2: Vector2 = Vector2(cos(angle2), sin(angle2)) * attack_zone_radius
			draw_line(Vector2.ZERO, pos1, Color(1, 0.5, 0.3, 0.4), 1)
			draw_line(pos1, pos2, Color(1, 0.5, 0.3, 0.4), 1)
		
		draw_arc(Vector2.ZERO, attack_zone_radius, -half_angle + current_rotation, half_angle + current_rotation, steps, Color(1, 0.5, 0.3, 0.8), 2)

func _on_attack_zone_body_entered(body: Node2D):
	if body is BattleBall and body != self:
		if body.is_player_one == is_player_one:
			return
		
		var current_time: float = Time.get_ticks_msec() / 1000.0
		if current_time - last_attack_time >= attack_cooldown:
			last_attack_time = current_time
			_trigger_attack(body)

func _trigger_attack(enemy: BattleBall):
	_create_attack_spark(enemy.global_position)
	
	enemy.take_damage(damage_to_enemy)
	take_damage(damage_to_self)
	
	var current_time: float = Time.get_ticks_msec() / 1000.0
	if split_count < max_splits and current_time - last_split_time >= split_cooldown:
		last_split_time = current_time
		_trigger_split()

func _trigger_split():
	var parent_node: Node = get_parent()
	if parent_node.has_method("_create_split_ball"):
		var current_health: int = health
		var half_health: int = current_health / 2
		
		var new_balls: Array = []
		for i in range(2):
			var new_ball: BattleBall = parent_node.call("_create_split_ball", self, half_health)
			new_balls.append(new_ball)
		
		for ball in new_balls:
			ball.last_split_time = Time.get_ticks_msec() / 1000.0
		
		queue_free()

func _create_attack_spark(pos: Vector2):
	for i in range(8):
		var spark: Sprite2D = Sprite2D.new()
		spark.position = pos
		spark.texture = _create_spark_texture()
		spark.rotation = randf() * PI * 2
		spark.scale = Vector2(1.5, 1.5)
		get_tree().current_scene.add_child(spark)
		
		var tween: Tween = create_tween()
		var angle: float = i * PI / 4
		var dir: Vector2 = Vector2(cos(angle), sin(angle))
		tween.tween_property(spark, "position", pos + dir * 50, 0.25)
		tween.parallel().tween_property(spark, "modulate:a", 0.0, 0.25)
		tween.parallel().tween_property(spark, "scale", Vector2(0.3, 0.3), 0.25)
		tween.tween_callback(spark.queue_free)

func _create_spark_texture() -> Texture2D:
	var size: int = 16
	var image: Image = Image.create(size, size, false, Image.FORMAT_RGBA8)
	
	var colors: Array = [Color(1, 0.6, 0.1), Color(1, 0.3, 0.1), Color(1, 0.9, 0.3)]
	var color: Color = colors[randi() % colors.size()]
	
	for i in range(size):
		for j in range(size):
			var dist: float = Vector2(i - size/2, j - size/2).length()
			if dist < size/2:
				var alpha_val: float = 1.0 * (1 - dist / (size/2))
				image.set_pixel(i, j, Color(color.r, color.g, color.b, alpha_val))
	
	var texture: ImageTexture = ImageTexture.create_from_image(image)
	return texture

func _on_body_entered_direct(body: Node2D):
	if body is BattleBall and body != self:
		if body.is_player_one == is_player_one:
			return
		
		var current_time: float = Time.get_ticks_msec() / 1000.0
		if current_time - last_attack_time >= attack_cooldown:
			last_attack_time = current_time
			body.take_damage(damage_to_enemy)
			take_damage(damage_to_self)
