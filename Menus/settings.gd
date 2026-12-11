extends Control


@onready var save_button = $SaveQuitContainer/SaveButton
@onready var quit_button = $SaveQuitContainer/QuitButton


func _ready() -> void:
	# This node always starts hidden
	visible = false
	
	# Connect signals
	save_button.pressed.connect(_on_save_button_pressed)
	quit_button.pressed.connect(_on_quit_button_pressed)
	visibility_changed.connect(_on_visibility_changed)

func handle_save():
	pass

func load_settings():
	pass

func _on_save_button_pressed():
	handle_save()

func _on_quit_button_pressed():
	hide()

func _on_visibility_changed():
	load_settings()
