extends Node2D

@onready var end_screen = $CanvasLayer/EndScreen
@onready var victory_label = $CanvasLayer/EndScreen/VictoryLabel
@onready var main_menu_button = $CanvasLayer/EndScreen/CenterContainer/MainMenuButton

@onready var left_spawner = $Spawners/Left
@onready var right_spawner = $Spawners/Right
@onready var units = $Units
@onready var unit_icon_bar = $CanvasLayer/UnitIconBar
@onready var left_budget_label = $CanvasLayer/MoneyBar/Left/Label
@onready var right_budget_label = $CanvasLayer/MoneyBar/Right/Label

signal unit_spawned
signal left_budget_changed
signal right_budget_changed
signal money_from_kill(side)

var game_settings = {
	"left": {
		"unit_1": "res://Units/tank.tscn",
		"unit_2": "res://Units/base_unit.tscn",
		"unit_3": "res://Units/pesek.tscn",
		"unit_4": "res://Units/bombuska.tscn",
		"unit_5": "",
	},
	"right": {
		"unit_1": "res://Units/tank.tscn",
		"unit_2": "res://Units/base_unit.tscn",
		"unit_3": "res://Units/pesek.tscn",
		"unit_4": "res://Units/bombuska.tscn",
		"unit_5": "",
	},
	"money_per_sec_left": 10,
	"money_per_sec_right": 10
}

var unit_timers = {
	"left": {
		
	},
	"right": {
		
	}
}

var left_budget = 200
var right_budget = 200

func _ready():
	init_round()

func _process(delta: float) -> void:
	left_budget += delta * game_settings.get("money_per_sec_left")
	left_budget_changed.emit(left_budget)
	right_budget += delta * game_settings.get("money_per_sec_right")
	right_budget_changed.emit(right_budget)

func _input(event: InputEvent) -> void:
	if not event.is_pressed() or event.is_echo():
		return
	
	for side in ["left", "right"]:
		for i in range(1, 6):
			var action = side + "_unit_" + str(i)
			
			if event.is_action_pressed(action):
				handle_spawn(side, "unit_" + str(i))
				return

func init_round():
	# Connect spawner signals
	left_spawner.spawner_died.connect(_on_spawner_died)
	right_spawner.spawner_died.connect(_on_spawner_died)
	
	# End screen
	end_screen.hide()
	
	# Menu button
	main_menu_button.process_mode = Node.PROCESS_MODE_ALWAYS
	main_menu_button.pressed.connect(_on_main_menu_button_pressed)
	
	# Init unit timers
	setup_unit_timers()
	
	# Setup cooldown icons
	unit_icon_bar.set_game_settings(game_settings)
	unit_spawned.connect(unit_icon_bar._on_unit_spawned)
	
	# Setup budget labels
	left_budget_changed.connect(left_budget_label._on_budget_changed)
	right_budget_changed.connect(right_budget_label._on_budget_changed)
	
	# Units spawned signal connection
	units.child_entered_tree.connect(_on_unit_added)

func announce_victory(side):
	if side == "left":
		victory_label.text = "Right victory!"
	else:
		victory_label.text = "Left victory!"

func handle_game_end():
	end_screen.show()
	# Stop the game and movement
	get_tree().paused = true

func return_to_menu():
	get_tree().change_scene_to_file("res://Menus/main_menu.tscn")

func get_unit_scene_path(side, unit_id):
	return game_settings.get(side).get(unit_id, "")

func set_unit_timer(side, unit_id):
	var unit_scene_path = get_unit_scene_path(side, unit_id)
	if unit_scene_path == "":
		print("No unit to set timer for")
		return
	
	var unit_scene = load(unit_scene_path)
	var unit_instance = unit_scene.instantiate()
	
	# Setup the Timer
	var timer = Timer.new()
	timer.one_shot = true
	timer.wait_time = unit_instance.input_cooldown
	add_child(timer)
	
	# Add it to the dict
	unit_timers.get(side).set(unit_id, timer)
	
	# Free up the instance
	unit_instance.free()

func setup_unit_timers():
	for i in range(1, 6):
		var unit_id = "unit_" + str(i)
		set_unit_timer("left", unit_id)
		set_unit_timer("right", unit_id)
		
	print("Initialized timers:")
	print(unit_timers)

func get_unit_timer(side, unit_id):
	return unit_timers.get(side).get(unit_id)

func get_unit_cost(side, unit_id):
	var unit_scene_path = get_unit_scene_path(side, unit_id)
	if unit_scene_path == "":
		return false
	
	var unit_scene = load(unit_scene_path)
	var unit_instance = unit_scene.instantiate()
	var cost = unit_instance.cost
	unit_instance.free()
	
	return cost

func start_unit_timer(side, unit_id):
	var timer = get_unit_timer(side, unit_id)
	if timer.is_stopped():
		timer.start()

func can_spawn(side, unit_id):
	# Check price and cooldown
	var timer = get_unit_timer(side, unit_id)
	var unit_cost = get_unit_cost(side, unit_id)
	
	if not timer or not unit_cost:
		return false

	if not timer.is_stopped():
		return false
	
	var budget = left_budget if side == "left" else right_budget
	
	if unit_cost > budget:
		return false
	
	return true

func handle_spawn(side, unit_id):
	print("Attempting spawn: ", side, " ", unit_id)
	var side_units = game_settings.get(str(side), "")
	var unit_scene_path = side_units.get(unit_id, "")
	
	if unit_scene_path == "":
		print("No unit to spawn")
		return
	
	if can_spawn(side, unit_id):
		var unit_scene = load(unit_scene_path)
		var cost = get_unit_cost(side, unit_id)
		
		if side == "left":
			left_budget -= cost
			left_spawner.spawn_unit(unit_scene)
			left_budget_changed.emit(left_budget)
		else:
			right_budget -= cost
			right_spawner.spawn_unit(unit_scene)
			right_budget_changed.emit(right_budget)
		
		start_unit_timer(side, unit_id)
		unit_spawned.emit(side, unit_id)

func _on_main_menu_button_pressed():
	get_tree().paused = false
	return_to_menu()

func _on_spawner_died(side):
	announce_victory(side)
	handle_game_end()

func _on_unit_added(unit):
	# When added, connect the death signal
	if unit.has_signal("died"):
		print("Signal died connected")
		unit.died.connect(_on_unit_died)

func _on_unit_died(side, kill_cost):
	money_from_kill.emit(side)
	if side == "left":
		right_budget += kill_cost
	else:
		left_budget += kill_cost
