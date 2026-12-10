extends Node2D

@onready var victory_label = $CanvasLayer/VictoryLabel
@onready var main_menu_button = $CanvasLayer/CenterContainer/MainMenuButton

func _ready():
	init_round()

func _on_spawner_died(side):
	announce_victory(side)
	handle_game_end()

func init_round():
	# Connect spawner signals
	$Spawners/Left.spawner_died.connect(_on_spawner_died)
	$Spawners/Right.spawner_died.connect(_on_spawner_died)
	
	# Menu button
	main_menu_button.visible = false
	main_menu_button.process_mode = Node.PROCESS_MODE_ALWAYS
	
	main_menu_button.pressed.connect(_on_main_menu_button_pressed)

func announce_victory(side):
	if side == "left":
		victory_label.text = "Right victory!"
	else:
		victory_label.text = "Left victory!"

func handle_game_end():
	main_menu_button.visible = true
	# Stop the game and movement
	process_mode = Node.PROCESS_MODE_DISABLED

func _on_main_menu_button_pressed():
	# get_tree().change_scene_to_file("res://Menus/main_menu.tscn")
	pass
