extends Unit

func _ready():
	movement_speed = 500
	max_health = 500
	current_health = max_health
	damage = 2000
	attack_cooldown = 1
	input_cooldown = 10
	super._ready()
