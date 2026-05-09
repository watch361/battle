extends Control

@onready var title_label: Label
@onready var select_label: Label
@onready var enemy1_btn: Button
@onready var enemy2_btn: Button
@onready var enemy3_btn: Button
@onready var enemy4_btn: Button
@onready var description_label: Label

func _ready():
	_setup_ui()

func _setup_ui():
	var style: StyleBoxFlat = StyleBoxFlat.new()
	style.bg_color = Color(0.1, 0.1, 0.2, 0.95)
	style.set_corner_radius_all(12)
	style.set_content_margin_all(20)
	
	title_label = Label.new()
	title_label.text = "Battle Arena"
	title_label.position = Vector2(260, 80)
	title_label.add_theme_font_size_override("font_size", 42)
	title_label.modulate = Color(1, 0.9, 0.3)
	add_child(title_label)
	
	select_label = Label.new()
	select_label.text = "Select Enemy:"
	select_label.position = Vector2(280, 160)
	select_label.add_theme_font_size_override("font_size", 24)
	select_label.modulate = Color(1, 1, 1)
	add_child(select_label)
	
	enemy1_btn = _create_button("Simple Ball", Vector2(100, 220), Color(0.3, 0.6, 1))
	enemy1_btn.pressed.connect(_on_enemy1_selected)
	add_child(enemy1_btn)
	
	enemy2_btn = _create_button("Attacker", Vector2(280, 220), Color(1, 0.5, 0.3))
	enemy2_btn.pressed.connect(_on_enemy2_selected)
	add_child(enemy2_btn)
	
	enemy3_btn = _create_button("Spike Ball", Vector2(460, 220), Color(0.6, 0.3, 0.8))
	enemy3_btn.pressed.connect(_on_enemy3_selected)
	add_child(enemy3_btn)
	
	enemy4_btn = _create_button("Square", Vector2(640, 220), Color(0.3, 0.8, 0.6))
	enemy4_btn.pressed.connect(_on_enemy4_selected)
	add_child(enemy4_btn)
	
	description_label = Label.new()
	description_label.text = "Simple Ball: Direct collision, 15 damage"
	description_label.position = Vector2(150, 300)
	description_label.add_theme_font_size_override("font_size", 18)
	description_label.modulate = Color(0.8, 0.8, 0.8)
	add_child(description_label)

func _create_button(text: String, pos: Vector2, color: Color) -> Button:
	var btn: Button = Button.new()
	btn.text = text
	btn.position = pos
	btn.custom_minimum_size = Vector2(160, 50)
	
	var normal_style: StyleBoxFlat = StyleBoxFlat.new()
	normal_style.bg_color = color
	normal_style.set_corner_radius_all(8)
	normal_style.set_content_margin_all(10)
	
	var hover_style: StyleBoxFlat = StyleBoxFlat.new()
	hover_style.bg_color = Color(color.r * 1.3, color.g * 1.3, color.b * 1.3)
	hover_style.set_corner_radius_all(8)
	hover_style.set_content_margin_all(10)
	
	var pressed_style: StyleBoxFlat = StyleBoxFlat.new()
	pressed_style.bg_color = Color(color.r * 0.8, color.g * 0.8, color.b * 0.8)
	pressed_style.set_corner_radius_all(8)
	pressed_style.set_content_margin_all(10)
	
	btn.add_theme_stylebox_override("normal", normal_style)
	btn.add_theme_stylebox_override("hover", hover_style)
	btn.add_theme_stylebox_override("pressed", pressed_style)
	
	return btn

func _update_description():
	var descriptions: Dictionary = {
		"simple": "Simple Ball: 15 damage on collision\nNo special abilities",
		"attacker": "Attacker: Rotating attack zones\nSplits into more balls on attack",
		"spike": "Spike Ball: Places spikes on path\nSpikes deal 10 damage",
		"square": "Square: Fires lasers every 4 seconds\nLasers deal 20 damage"
	}
	description_label.text = descriptions[GameManager.selected_enemy]

func _on_enemy1_selected():
	GameManager.selected_enemy = "simple"
	_update_description()
	start_game()

func _on_enemy2_selected():
	GameManager.selected_enemy = "attacker"
	_update_description()
	start_game()

func _on_enemy3_selected():
	GameManager.selected_enemy = "spike"
	_update_description()
	start_game()

func _on_enemy4_selected():
	GameManager.selected_enemy = "square"
	_update_description()
	start_game()

func start_game():
	get_tree().change_scene_to_file("res://BattleScene.tscn")
