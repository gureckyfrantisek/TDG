extends Unit

func _ready():
	movement_speed = 25
	max_health = 80
	current_health = max_health
	damage = 120
	attack_cooldown = 10
	input_cooldown = 10
	target = "multiple"
	super._ready()
