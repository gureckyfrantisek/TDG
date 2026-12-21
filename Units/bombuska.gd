extends KamikatzeUnit

func _ready():
	movement_speed = 25
	max_health = 80
	current_health = max_health
	damage = 120
	attack_cooldown = 10
	input_cooldown = 10
	health_bar_position_x = -12
	health_bar_position_x = -34
	target = "multiple"
	super._ready()
