extends Control


@onready var settings_button = $SettingsQuitContainer/SettingsButton
@onready var quit_button = $SettingsQuitContainer/QuitButton
@onready var settings = $Settings

func _ready() -> void:
	# This node always starts hidden
	hide()
	process_mode = Node.PROCESS_MODE_ALWAYS
	
	# Connect signals
	settings_button.pressed.connect(_on_settings_button_pressed)
	quit_button.pressed.connect(_on_quit_button_pressed)
	settings.visibility_changed.connect(_on_settings_visibility_changed)

func _input(event: InputEvent):
	# If Esc is pressed, we toggle this
	if event.is_action_pressed("ui_cancel"):
		# Pause the game
		var level = get_node(^"../..")
		if level.process_mode == Node.PROCESS_MODE_INHERIT:
			level.process_mode = Node.PROCESS_MODE_DISABLED
		else:
			level.process_mode = Node.PROCESS_MODE_INHERIT
		
		# When pressing escape, hide the settings if open
		settings.hide()
		visible = !visible


func set_pause_ui_visibility(visibility: bool):
	var children = get_children()
	
	for child in children:
		if child.name == "Settings":
			continue
		
		if visibility:
			child.show()
		else:
			child.hide()

func _on_settings_button_pressed():
	settings.show()

func _on_quit_button_pressed():
	var level = get_node(^"../..")
	if level.has_method("return_to_menu"):
		level.return_to_menu()

func _on_settings_visibility_changed():
	# Togle this menus visibility
	set_pause_ui_visibility(!settings.visible)
