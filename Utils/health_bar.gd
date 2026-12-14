extends TextureProgressBar

@onready var unit: Unit

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	unit = get_parent()
	unit.health_changed.connect(update)
	update(unit.current_health)


func update(new_health):
	value = float(new_health) * 100 / unit.max_health
	
	# assign color based on percent value
	if value < 15:
		tint_progress = Color.DARK_RED
	elif value < 35:
		tint_progress = Color.RED
	elif value < 55:
		tint_progress = Color.DARK_ORANGE
	elif value < 75:
		tint_progress = Color.GREEN_YELLOW
	else:
		tint_progress = Color.LIME_GREEN


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
