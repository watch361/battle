extends CharacterBody2D

class_name BattleBall

signal body_entered_ball(body: Node2D)

@export var ball_color: Color = Color(0.5, 0.8, 1)
@export var max_health: int = 100
@export var speed: float = 200.0

var health: int = 100
var radius: float = 25.0
var is_player_one: bool = true

var collision_shape: CollisionShape2D
var health_bar: ProgressBar
var collision_monitor: Area2D

func _ready():
	health = max_health
	_setup_collision()
	_setup_health_bar()
	_setup_collision_monitor()

func _setup_collision():
	collision_shape = CollisionShape2D.new()
	var shape: CircleShape2D = CircleShape2D.new()
	shape.radius = radius
	collision_shape.shape = shape
	add_child(collision_shape)

func _setup_collision_monitor():
	collision_monitor = Area2D.new()
	var collision: CollisionShape2D = CollisionShape2D.new()
	var shape: CircleShape2D = CircleShape2D.new()
	shape.radius = radius
	collision.shape = shape
	
	collision_monitor.add_child(collision)
	collision_monitor.collision_layer = 0
	collision_monitor.collision_mask = 2
	collision_monitor.monitoring = true
	add_child(collision_monitor)
	
	collision_monitor.body_entered.connect(_on_monitor_body_entered)

func _on_monitor_body_entered(body: Node2D):
	body_entered_ball.emit(body)

func _setup_health_bar():
	health_bar = ProgressBar.new()
	health_bar.max_value = max_health
	health_bar.value = health
	health_bar.custom_minimum_size = Vector2(60, 8)
	health_bar.position = Vector2(-30, -50)
	
	if is_player_one:
		health_bar.add_theme_color_override("fill", Color(0.3, 0.9, 0.3))
	else:
		health_bar.add_theme_color_override("fill", Color(0.9, 0.3, 0.3))
	
	add_child(health_bar)

func _process(delta: float):
	queue_redraw()

func _draw():
	draw_circle(Vector2.ZERO, radius, ball_color)
	draw_arc(Vector2.ZERO, radius + 3, 0, PI * 2, 32, Color(1, 1, 1, 0.3), 2)

func take_damage(damage: int):
	health -= damage
	if health_bar:
		health_bar.value = health
	
	var tween: Tween = create_tween()
	tween.tween_property(self, "modulate", Color(1, 0.5, 0.5), 0.1)
	tween.tween_property(self, "modulate", Color(1, 1, 1), 0.1)
	
	if health <= 0:
		health = 0
		queue_free()

func heal(amount: int):
	health = min(max_health, health + amount)
	if health_bar:
		health_bar.value = health
