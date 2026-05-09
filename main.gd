extends Node2D

@export var arena_width: float = 800.0
@export var arena_height: float = 600.0
@export var wall_thickness: float = 10.0

@onready var player1: BattleBall
@onready var player2: BattleBall
@onready var ui: CanvasLayer
@onready var arena_container: Node2D

var player1_health_label: Label
var player2_health_label: Label
var game_over_label: Label
var winner_label: Label

func _ready():
	_setup_arena()
	_spawn_players()
	_setup_ui()

func _setup_arena():
	arena_container = Node2D.new()
	arena_container.name = "ArenaContainer"
	add_child(arena_container)
	
	var top_wall: StaticBody2D = _create_wall(Vector2(arena_width/2, wall_thickness/2), arena_width, wall_thickness)
	var bottom_wall: StaticBody2D = _create_wall(Vector2(arena_width/2, arena_height - wall_thickness/2), arena_width, wall_thickness)
	var left_wall: StaticBody2D = _create_wall(Vector2(wall_thickness/2, arena_height/2), wall_thickness, arena_height)
	var right_wall: StaticBody2D = _create_wall(Vector2(arena_width - wall_thickness/2, arena_height/2), wall_thickness, arena_height)
	
	arena_container.add_child(top_wall)
	arena_container.add_child(bottom_wall)
	arena_container.add_child(left_wall)
	arena_container.add_child(right_wall)

func _create_wall(pos: Vector2, width: float, height: float) -> StaticBody2D:
	var wall: StaticBody2D = StaticBody2D.new()
	wall.position = pos
	
	var collision: CollisionShape2D = CollisionShape2D.new()
	var shape: RectangleShape2D = RectangleShape2D.new()
	shape.size = Vector2(width, height)
	collision.shape = shape
	wall.add_child(collision)
	
	var sprite: Sprite2D = Sprite2D.new()
	sprite.texture = _create_wall_texture(int(width), int(height))
	wall.add_child(sprite)
	
	return wall

func _create_wall_texture(width: int, height: int) -> Texture2D:
	var image: Image = Image.new()
	image.create(width, height, false, Image.FORMAT_RGBA8)
	
	var wall_color: Color = Color(0.3, 0.3, 0.4)
	
	for i in range(width):
		for j in range(height):
			var brightness: float = 0.8 + (randf() * 0.2)
			image.set_pixel(i, j, Color(wall_color.r * brightness, wall_color.g * brightness, wall_color.b * brightness, 1))
	
	var texture: ImageTexture = ImageTexture.new()
	texture.create_from_image(image)
	return texture

func _spawn_players():
	player1 = _create_attacker_ball()
	player1.position = Vector2(150, arena_height / 2)
	player1.velocity = Vector2(200, 80)
	player1.is_player_one = true
	player1.ball_color = Color(1, 0.5, 0.3)
	player1.name = "Player1"
	player1.collision_layer = 2
	player1.collision_mask = 2
	add_child(player1)
	
	player2 = _create_simple_ball()
	player2.position = Vector2(arena_width - 150, arena_height / 2)
	player2.velocity = Vector2(-180, -60)
	player2.is_player_one = false
	player2.ball_color = Color(0.3, 0.6, 1)
	player2.name = "Player2"
	player2.collision_layer = 2
	player2.collision_mask = 2
	add_child(player2)

func _create_attacker_ball() -> BattleBall:
	var ball: BattleBall = BattleBall.new()
	ball.set_script(preload("res://AttackerBall.gd"))
	ball.max_health = 100
	ball.speed = 180
	ball.damage_to_enemy = 5
	ball.damage_to_self = 10
	return ball

func _create_simple_ball() -> BattleBall:
	var ball: BattleBall = BattleBall.new()
	ball.set_script(preload("res://SimpleBall.gd"))
	ball.max_health = 100
	ball.speed = 200
	ball.damage = 20
	return ball

func _setup_ui():
	ui = CanvasLayer.new()
	ui.name = "UI"
	add_child(ui)
	
	var style: StyleBoxFlat = StyleBoxFlat.new()
	style.bg_color = Color(0.1, 0.1, 0.2, 0.8)
	style.set_corner_radius_all(8)
	style.set_content_margin_all(10)
	
	player1_health_label = Label.new()
	player1_health_label.text = "Player 1 (Attacker): 100 HP"
	player1_health_label.position = Vector2(20, 20)
	player1_health_label.add_theme_font_size_override("font_size", 18)
	ui.add_child(player1_health_label)
	
	player2_health_label = Label.new()
	player2_health_label.text = "Player 2 (Simple): 100 HP"
	player2_health_label.position = Vector2(arena_width - 250, 20)
	player2_health_label.add_theme_font_size_override("font_size", 18)
	ui.add_child(player2_health_label)
	
	winner_label = Label.new()
	winner_label.text = ""
	winner_label.position = Vector2(arena_width/2 - 100, arena_height/2 - 30)
	winner_label.add_theme_font_size_override("font_size", 32)
	winner_label.modulate = Color(1, 1, 0)
	winner_label.visible = false
	ui.add_child(winner_label)
	
	game_over_label = Label.new()
	game_over_label.text = "Click to Restart"
	game_over_label.position = Vector2(arena_width/2 - 80, arena_height/2 + 20)
	game_over_label.add_theme_font_size_override("font_size", 20)
	game_over_label.modulate = Color(0.8, 0.8, 0.8)
	game_over_label.visible = false
	ui.add_child(game_over_label)

func _process(delta: float):
	if player1 == null:
		_show_winner("Player 2 (Simple)")
		_show_game_over()
		return
	
	if player2 == null:
		_show_winner("Player 1 (Attacker)")
		_show_game_over()
		return
	
	_update_player_movement(delta)
	_update_health_ui()

func _update_player_movement(delta: float):
	var screen: Vector2 = Vector2(arena_width, arena_height)
	
	if player1 and player1.health > 0:
		player1.position += player1.velocity * delta
		player1.position.x = clamp(player1.position.x, wall_thickness + player1.radius, arena_width - wall_thickness - player1.radius)
		player1.position.y = clamp(player1.position.y, wall_thickness + player1.radius, arena_height - wall_thickness - player1.radius)
		
		if player1.position.x <= wall_thickness + player1.radius or player1.position.x >= arena_width - wall_thickness - player1.radius:
			player1.velocity.x *= -1
		if player1.position.y <= wall_thickness + player1.radius or player1.position.y >= arena_height - wall_thickness - player1.radius:
			player1.velocity.y *= -1
	
	if player2 and player2.health > 0:
		player2.position += player2.velocity * delta
		player2.position.x = clamp(player2.position.x, wall_thickness + player2.radius, arena_width - wall_thickness - player2.radius)
		player2.position.y = clamp(player2.position.y, wall_thickness + player2.radius, arena_height - wall_thickness - player2.radius)
		
		if player2.position.x <= wall_thickness + player2.radius or player2.position.x >= arena_width - wall_thickness - player2.radius:
			player2.velocity.x *= -1
		if player2.position.y <= wall_thickness + player2.radius or player2.position.y >= arena_height - wall_thickness - player2.radius:
			player2.velocity.y *= -1
	
	_check_collision()

func _check_collision():
	if player1 == null or player2 == null:
		return
	
	var distance: float = player1.position.distance_to(player2.position)
	var min_distance: float = player1.radius + player2.radius
	
	if distance < min_distance:
		var direction: Vector2 = (player1.position - player2.position).normalized()
		var overlap: float = min_distance - distance
		
		player1.position += direction * (overlap / 2 + 1)
		player2.position -= direction * (overlap / 2 + 1)
		
		var rel_vel: Vector2 = player1.velocity - player2.velocity
		var vel_along_dir: float = rel_vel.dot(direction)
		
		player1.velocity -= direction * vel_along_dir
		player2.velocity += direction * vel_along_dir
		
		player1.velocity = player1.velocity.limit_length(300)
		player2.velocity = player2.velocity.limit_length(300)

func _update_health_ui():
	if player1:
		player1_health_label.text = "Player 1 (Attacker): %d HP" % player1.health
		if player1.health < 30:
			player1_health_label.modulate = Color(1, 0.3, 0.3)
		else:
			player1_health_label.modulate = Color(1, 1, 1)
	
	if player2:
		player2_health_label.text = "Player 2 (Simple): %d HP" % player2.health
		if player2.health < 30:
			player2_health_label.modulate = Color(1, 0.3, 0.3)
		else:
			player2_health_label.modulate = Color(1, 1, 1)

func _show_winner(winner: String):
	winner_label.text = winner + " Wins!"
	winner_label.visible = true

func _show_game_over():
	game_over_label.visible = true

func _input(event: InputEvent):
	if event is InputEventMouseButton and event.pressed:
		if player1 == null or player2 == null:
			get_tree().reload_current_scene()
