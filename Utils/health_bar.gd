extends TextureProgressBar

@onready var unit: Unit
var visibility_cooldown_timer = Timer.new()
var visibility_cooldown = 2.5
var fade_cooldown_timer = Timer.new()
var fade_cooldown = 1.2
var is_fading = false
var was_hit = false


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	add_child(visibility_cooldown_timer)
	add_child(fade_cooldown_timer)
	visibility_cooldown_timer.one_shot = true
	visibility_cooldown_timer.wait_time = visibility_cooldown
	visibility_cooldown_timer.timeout.connect(_on_visibility_cooldown_timer_timeout)
	fade_cooldown_timer.one_shot = true
	fade_cooldown_timer.wait_time = fade_cooldown
	unit = get_parent()
	unit.health_changed.connect(update)
	update(unit.current_health)
	self.modulate.a = 0 # make invisible before the first hit


func update(new_health):
	if was_hit: #skip first time
		self.modulate.a = 1
		visibility_cooldown_timer.start()
	else:
		was_hit = true
	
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
func _process(_delta: float) -> void:
	
	if visibility_cooldown_timer.time_left <= 0:
		self.modulate.a = (fade_cooldown_timer.time_left / fade_cooldown)
		
	
func _on_visibility_cooldown_timer_timeout():
	fade_cooldown_timer.start()
