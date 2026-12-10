extends Control


var can_open = true

func _ready() -> void:
	# This node always starts hidden
	visible = false

func _input(event: InputEvent):
	# If Esc is pressed and this isn't disabled, we toggle this it
	if event.is_action_pressed("ui_cancel") and can_open:
		visible = !visible
