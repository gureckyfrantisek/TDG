extends Control

var game_settings = {}
signal game_settings_set

@onready var left_icon_arr = $Left.get_children()
@onready var right_icon_arr = $Right.get_children()


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	game_settings_set.connect(_on_game_settings_set)

func set_game_settings(new_settings):
	game_settings = new_settings
	game_settings_set.emit()

func get_unit_scene_path(side, unit_id):
	return game_settings.get(side).get(unit_id, "")

func setup_unit_icon(side, unit_id):
	var unit_scene_path = get_unit_scene_path(side, unit_id)
	var arr_index = unit_id.split("_")[-1].to_int() - 1
	if unit_scene_path == "":
		if side == "left":
			left_icon_arr[arr_index].hide()
		else:
			right_icon_arr[arr_index].hide()
		return
	
	var unit_scene = load(unit_scene_path)
	var unit_instance = unit_scene.instantiate()
	
	var sprite_node = unit_instance.get_node(^"AnimatedSprite2D").duplicate()
	var cooldown = unit_instance.input_cooldown
	unit_instance.free()
	
	if side == "left":
		left_icon_arr[arr_index].setup_cooldown(cooldown)
		var sprite_parent = left_icon_arr[arr_index].get_node(^"CharacterSprite")
		sprite_parent.add_child(sprite_node)
	else:
		right_icon_arr[arr_index].setup_cooldown(cooldown)
		var sprite_parent = right_icon_arr[arr_index].get_node(^"CharacterSprite")
		sprite_parent.add_child(sprite_node)

func setup_all_icons():
	for i in range(1, 6):
		var unit_id = "unit_" + str(i)
		setup_unit_icon("left", unit_id)
		setup_unit_icon("right", unit_id)

func _on_game_settings_set():
	setup_all_icons()

func _on_unit_spawned(side, unit_id):
	var arr_index = unit_id.split("_")[-1].to_int() - 1
	if side == "left":
		left_icon_arr[arr_index].start_cooldown()
	else:
		right_icon_arr[arr_index].start_cooldown()
