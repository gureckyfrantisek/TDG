extends Node2D

@export var round_length = 100

func _ready():
	pass

func init_round(round_settings):
	# Connect spawner signals
	$Spawners/Left.spawner_died.connect(_on_spawner_died)
	$Spawners/Right.spawner_died.connect(_on_spawner_died)
	pass

func _on_spawner_died(side):
	if side == "left":
		print("Right won")
	else:
		print("Left won")
