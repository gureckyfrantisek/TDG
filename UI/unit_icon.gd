extends Control


@onready var cooldown_shadow = $CooldownShadow
@onready var character_sprite = $CharacterSprite


func _ready() -> void:
	cooldown_shadow.hide()
	cooldown_shadow.animation_finished.connect(_on_cooldown_finished)
	character_sprite.child_entered_tree.connect(_on_sprite_added)

func set_character_sprite(sprite: AnimatedSprite2D):
	character_sprite.add_child(sprite)
	
	var sprite_node = character_sprite.get_child(0)
	if sprite_node.sprite_frames.has_animation("idle"):
		sprite_node.play("idle")
	else:
		sprite_node.play("moving")

func setup_cooldown(unit_input_cooldown):
	var frame_count = cooldown_shadow.sprite_frames.get_frame_count("default")
	var fps = frame_count / unit_input_cooldown
	
	cooldown_shadow.sprite_frames.set_animation_speed("default", fps)

func start_cooldown():
	cooldown_shadow.show()
	cooldown_shadow.play("default")

func _on_cooldown_finished():
	cooldown_shadow.hide()

func _on_sprite_added(sprite):
	sprite.position.y = 0
	if sprite.sprite_frames.has_animation("idle"):
		sprite.play("idle")
	else:
		sprite.play("moving")
