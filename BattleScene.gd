extends Node2D

@export var arena_width: float = 800.0
@export var arena_height: float = 600.0
@export var wall_thickness: float = 10.0

var player1_balls: Array = []
var player2_balls: Array = []
var walls: Array = []
var spikes: Array = []

var speed_slider: HSlider
var speed_label: Label

func _ready():
	_setup_arena()
	_spawn_players()
	_setup_ui()

func _setup_arena():
	var wall_color: Color = Color(0.3, 0.3, 0.4)
	
	var top_wall: StaticBody2D = _create_wall(Rect2(0, 0, arena_width, wall_thickness), wall_color)
	var bottom_wall: StaticBody2D = _create_wall(Rect2(0, arena_height - wall_thickness, arena_width, wall_thickness), wall_color)
	var left_wall: StaticBody2D = _create_wall(Rect2(0, 0, wall_thickness, arena_height), wall_color)
	var right_wall: StaticBody2D = _create_wall(Rect2(arena_width - wall_thickness, 0, wall_thickness, arena_height), wall_color)
	
	add_child(top_wall)
	add_child(bottom_wall)
	add_child(left_wall)
	add_child(right_wall)
	
	walls.append(top_wall)
	walls.append(bottom_wall)
	walls.append(left_wall)
	walls.append(right_wall)

func _create_wall(rect: Rect2, color: Color) -> StaticBody2D:
	var wall: StaticBody2D = StaticBody2D.new()
	wall.position = rect.position
	
	var collision: CollisionShape2D = CollisionShape2D.new()
	var shape: RectangleShape2D = RectangleShape2D.new()
	shape.size = rect.size
	collision.shape = shape
	wall.add_child(collision)
	
	var sprite: Sprite2D = Sprite2D.new()
	sprite.texture = _create_wall_texture(rect.size, color)
	sprite.position = rect.size / 2
	wall.add_child(sprite)
	
	return wall

func _create_wall_texture(size: Vector2, color: Color) -> Texture2D:
	var image: Image = Image.create(size.x, size.y, false, Image.FORMAT_RGBA8)
	
	for i in range(size.x):
		for j in range(size.y):
			var brightness: float = 0.8 + (randf() * 0.2)
			image.set_pixel(i, j, Color(color.r * brightness, color.g * brightness, color.b * brightness, 1))
	
	var texture: ImageTexture = ImageTexture.create_from_image(image)
	return texture

func _spawn_players():
	var enemy_type: String = GameManager.selected_enemy
	
	var player1: BattleBall = _create_simple_ball()
	player1.position = Vector2(150, arena_height / 2)
	player1.velocity = Vector2(280, 0)
	player1.is_player_one = true
	player1.ball_color = Color(0.5, 0.8, 1)
	player1.name = "Player1"
	player1.collision_layer = 2
	player1.collision_mask = 2
	add_child(player1)
	player1_balls.append(player1)
	
	var player2: BattleBall
	match enemy_type:
		"attacker":
			player2 = _create_attacker_ball()
			player2.ball_color = Color(1, 0.5, 0.3)
		"spike":
			player2 = _create_spike_ball()
			player2.ball_color = Color(0.6, 0.3, 0.8)
		"square":
			player2 = _create_square_ball()
			player2.ball_color = Color(0.3, 0.8, 0.6)
		_:
			player2 = _create_simple_ball()
			player2.ball_color = Color(0.5, 0.8, 1)
	
	player2.position = Vector2(arena_width - 150, arena_height / 2)
	player2.velocity = Vector2(-280, 0)
	player2.is_player_one = false
	player2.name = "Player2"
	player2.collision_layer = 2
	player2.collision_mask = 2
	player2.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(player2)
	player2_balls.append(player2)
	print("Created player2: ", enemy_type)

func _setup_ui():
	speed_slider = HSlider.new()
	speed_slider.position = Vector2(50, arena_height + 20)
	speed_slider.custom_minimum_size = Vector2(200, 30)
	speed_slider.min_value = 0.1
	speed_slider.max_value = 3.0
	speed_slider.value = 1.0
	speed_slider.step = 0.1
	add_child(speed_slider)
	
	speed_label = Label.new()
	speed_label.position = Vector2(260, arena_height + 20)
	speed_label.text = "Speed: 1.0x"
	speed_label.add_theme_font_size_override("font_size", 18)
	add_child(speed_label)
	
	speed_slider.value_changed.connect(_on_speed_changed)

func _on_speed_changed(value: float):
	speed_label.text = "Speed: " + str(round(value * 10) / 10) + "x"

func _get_game_speed() -> float:
	return speed_slider.value

func _create_attacker_ball() -> BattleBall:
	var ball: BattleBall = BattleBall.new()
	ball.set_script(preload("res://AttackerBall.gd"))
	ball.max_health = 100
	ball.speed = 280
	ball.damage_to_enemy = 8
	ball.damage_to_self = 5
	return ball

func _create_simple_ball() -> BattleBall:
	var ball: BattleBall = BattleBall.new()
	ball.set_script(preload("res://SimpleBall.gd"))
	ball.max_health = 100
	ball.speed = 250
	ball.damage = 15
	return ball

func _create_spike_ball() -> BattleBall:
	var ball: BattleBall = BattleBall.new()
	ball.set_script(preload("res://SpikeBall.gd"))
	ball.max_health = 100
	ball.speed = 250
	ball.damage = 12
	ball.self_damage = 8
	ball.spike_damage = 10
	return ball

func _create_square_ball() -> BattleBall:
	var ball: BattleBall = BattleBall.new()
	ball.set_script(preload("res://SquareBall.gd"))
	ball.max_health = 100
	ball.speed = 220
	ball.damage = 15
	ball.self_damage = 5
	ball.laser_damage = 20
	return ball

func _create_split_ball(original: BattleBall, split_health: int) -> BattleBall:
	var new_ball: BattleBall = _create_attacker_ball()
	new_ball.position = original.position + Vector2(randf_range(-30, 30), randf_range(-30, 30))
	new_ball.velocity = original.velocity.rotated(randf_range(-PI/3, PI/3))
	new_ball.is_player_one = original.is_player_one
	new_ball.ball_color = original.ball_color
	new_ball.collision_layer = 2
	new_ball.collision_mask = 2
	new_ball.split_count = original.split_count + 1
	new_ball.health = split_health
	new_ball.max_health = split_health
	add_child(new_ball)
	
	if new_ball.health_bar:
		new_ball.health_bar.max_value = split_health
		new_ball.health_bar.value = split_health
	
	if original.is_player_one:
		player1_balls.append(new_ball)
	else:
		player2_balls.append(new_ball)
	
	return new_ball

func _process(delta: float):
	var game_speed: float = _get_game_speed()
	
	var to_remove: Array = []
	for ball in player1_balls:
		if is_instance_valid(ball) and ball.is_inside_tree():
			ball._process(delta)
			_update_ball_movement(ball, game_speed)
		else:
			to_remove.append(ball)
	for ball in to_remove:
		player1_balls.erase(ball)
	
	to_remove.clear()
	for ball in player2_balls:
		if is_instance_valid(ball) and ball.is_inside_tree():
			ball._process(delta)
			_update_ball_movement(ball, game_speed)
		else:
			to_remove.append(ball)
	for ball in to_remove:
		player2_balls.erase(ball)
	
	_check_winner()

func _update_ball_movement(ball: BattleBall, game_speed: float):
	var margin: float = 5.0
	
	if ball.position.x - ball.radius <= wall_thickness:
		if ball.velocity.x < 0:
			ball.velocity.x = abs(ball.velocity.x)
			ball.velocity.y += randf_range(-50, 50)
			ball.position.x = wall_thickness + ball.radius + margin
			_create_bounce_effect(ball.position)
	elif ball.position.x + ball.radius >= arena_width - wall_thickness:
		if ball.velocity.x > 0:
			ball.velocity.x = -abs(ball.velocity.x)
			ball.velocity.y += randf_range(-50, 50)
			ball.position.x = arena_width - wall_thickness - ball.radius - margin
			_create_bounce_effect(ball.position)
	
	if ball.position.y - ball.radius <= wall_thickness:
		if ball.velocity.y < 0:
			ball.velocity.y = abs(ball.velocity.y)
			ball.velocity.x += randf_range(-50, 50)
			ball.position.y = wall_thickness + ball.radius + margin
			_create_bounce_effect(ball.position)
	elif ball.position.y + ball.radius >= arena_height - wall_thickness:
		if ball.velocity.y > 0:
			ball.velocity.y = -abs(ball.velocity.y)
			ball.velocity.x += randf_range(-50, 50)
			ball.position.y = arena_height - wall_thickness - ball.radius - margin
			_create_bounce_effect(ball.position)
	
	ball.position += ball.velocity * game_speed * get_process_delta_time()

func _create_bounce_effect(pos: Vector2):
	for i in range(3):
		var spark: Sprite2D = Sprite2D.new()
		spark.position = pos
		spark.texture = _create_spark_texture()
		spark.rotation = randf() * PI * 2
		get_tree().current_scene.add_child(spark)
		
		var tween: Tween = create_tween()
		var angle: float = randf() * PI * 2
		var dir: Vector2 = Vector2(cos(angle), sin(angle))
		tween.tween_property(spark, "position", pos + dir * 20, 0.15)
		tween.parallel().tween_property(spark, "modulate:a", 0.0, 0.15)
		tween.tween_callback(spark.queue_free)

func _create_spark_texture() -> Texture2D:
	var size: int = 8
	var image: Image = Image.create(size, size, false, Image.FORMAT_RGBA8)
	
	for i in range(size):
		for j in range(size):
			var dist: float = Vector2(i - size/2, j - size/2).length()
			if dist < size/2:
				var alpha_val: float = 1.0 * (1 - dist / (size/2))
				image.set_pixel(i, j, Color(1, 1, 1, alpha_val))
	
	var texture: ImageTexture = ImageTexture.create_from_image(image)
	return texture

func _draw():
	draw_rect(Rect2(wall_thickness, wall_thickness, arena_width - wall_thickness * 2, arena_height - wall_thickness * 2), Color(0.1, 0.1, 0.15))

func _check_winner():
	var player1_alive: bool = false
	for ball in player1_balls:
		if is_instance_valid(ball):
			player1_alive = true
			break
	
	var player2_alive: bool = false
	for ball in player2_balls:
		if is_instance_valid(ball):
			player2_alive = true
			break
	
	if not player1_alive:
		_show_win_message("Player 2 Wins!")
	elif not player2_alive:
		_show_win_message("Player 1 Wins!")

func _show_win_message(message: String):
	var label: Label = Label.new()
	label.text = message
	label.position = Vector2(arena_width / 2 - 100, arena_height / 2 - 30)
	label.add_theme_font_size_override("font_size", 48)
	label.modulate = Color(1, 0.8, 0.2)
	add_child(label)
	
	var restart_btn: Button = Button.new()
	restart_btn.text = "Restart"
	restart_btn.position = Vector2(arena_width / 2 - 60, arena_height / 2 + 30)
	restart_btn.custom_minimum_size = Vector2(120, 40)
	restart_btn.pressed.connect(_restart_game)
	restart_btn.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(restart_btn)
	
	get_tree().paused = true

func _restart_game():
	get_tree().paused = false
	get_tree().change_scene_to_file("res://Menu.tscn")

func change_to_menu():
	get_tree().change_scene_to_file("res://Menu.tscn")
