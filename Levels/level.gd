extends Node2D

@onready var end_screen = $CanvasLayer/EndScreen
@onready var victory_label = $CanvasLayer/EndScreen/VictoryLabel
@onready var main_menu_button = $CanvasLayer/EndScreen/CenterContainer/MainMenuButton

func _ready():
	init_round()

func _on_spawner_died(side):
	announce_victory(side)
	handle_game_end()

func init_round():
	# Connect spawner signals
	$Spawners/Left.spawner_died.connect(_on_spawner_died)
	$Spawners/Right.spawner_died.connect(_on_spawner_died)
	
	# End screen
	end_screen.visible = false
	
	# Menu button
	main_menu_button.process_mode = Node.PROCESS_MODE_ALWAYS
	main_menu_button.pressed.connect(_on_main_menu_button_pressed)

func announce_victory(side):
	if side == "left":
		victory_label.text = "Right victory!"
	else:
		victory_label.text = "Left victory!"

func handle_game_end():
	end_screen.visible = true
	# Stop the game and movement
	process_mode = Node.PROCESS_MODE_DISABLED

func return_to_menu():
	get_tree().change_scene_to_file("res://Menus/main_menu.tscn")

func _on_main_menu_button_pressed():
	return_to_menu()
