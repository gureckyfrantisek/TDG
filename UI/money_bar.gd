extends Control

@export_enum("left", "right") var side = "left"
var flash_cooldown_timer = Timer.new()
var flash_cooldown = 1 # seconds
@onready var flash_sprite = $FlashSprite


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	add_child(flash_cooldown_timer)
	var level = get_parent().get_parent().get_parent()
	level.money_from_kill.connect(flash)
	flash_sprite.self_modulate.a = 0
	flash_cooldown_timer.one_shot = true
	flash_cooldown_timer.wait_time = flash_cooldown
	
	if side == "right":
		$Sprite2D.flip_h = true
		$FlashSprite.flip_h = true
		print($Label.position.x)
		$Label.position.x = -($Label.position.x+$Label.size[0])
		print($Label.position.x)
		
		
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	flash_sprite.self_modulate.a = flash_cooldown_timer.time_left
	print(flash_cooldown_timer.time_left)
	
	
func flash(flash_side):
	# To make sure this signal works only on the correct side
	if flash_side != side:
		flash_cooldown_timer.start()
		

	
	
