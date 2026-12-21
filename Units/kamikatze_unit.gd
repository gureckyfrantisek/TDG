extends Unit
class_name KamikatzeUnit
# Class for kamikatze units (that die on it's own attacks)

var killed_itself: bool = false
	
func _ready() -> void:
	super._ready()
	
	
func _on_animated_sprite_animation_finished():
	# if the annimation was attack, play idle
	if animated_sprite.animation == "attack_postfire":
		queue_free()
			
	if animated_sprite.animation == "attack_prefire":
		clean_detected_enemies()
		
		handle_attack()
		
		# Basicaly only keep attack_postfire animation
		killed_itself = true
		remove_child($CollisionShape2D)
		remove_child($HealthBar)
		remove_child($Area2D)
		
		
		
		animated_sprite.play("attack_postfire")
