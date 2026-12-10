extends Control


@onready var singleplayer_button = $ButtonsContainer/SingleplayerButton
@onready var multiplayer_button = $ButtonsContainer/MultiplayerButton
@onready var settings_button = $ButtonsContainer/SettingsQuitContainer/SettingsButton
@onready var quit_button = $ButtonsContainer/SettingsQuitContainer/QuitButton


func _ready():
	# Connect all the signals for navigation
	singleplayer_button.pressed.connect(_on_singleplayer_button_pressed)
	multiplayer_button.pressed.connect(_on_multiplayer_button_pressed)
	settings_button.pressed.connect(_on_settings_button_pressed)
	quit_button.pressed.connect(_on_quit_button_pressed)

func _on_singleplayer_button_pressed():
	#get_tree().change_scene_to_file("res://Menus/singleplayer_menu.tscn")
	pass

func _on_multiplayer_button_pressed():
	get_tree().change_scene_to_file("res://Levels/level.tscn")

func _on_settings_button_pressed():
	#get_tree().change_scene_to_file("res://Menus/settings.tscn")
	pass

func _on_quit_button_pressed():
	get_tree().quit(0)
