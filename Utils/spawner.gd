extends Node2D

var current_health = 500
var is_spawner = true

@export_enum("left", "right") var side = "left"

@onready var units_node = get_node(^"../../Units")
@onready var hp_label = $HPLabel
@onready var area2D = $Area2D
@onready var animated_sprite = $AnimatedSprite2D

signal spawner_died

func _ready():
	if side == "left":
		area2D.collision_layer = 1
		area2D.collision_mask = 6
	else:
		area2D.collision_layer = 2
		area2D.collision_mask = 5
		
		$AnimatedSprite2D.flip_h = true
		
	$AnimatedSprite2D.play("idle")
	
	animated_sprite.material = animated_sprite.material.duplicate()
	hp_label.text = str(current_health)
	print(hp_label.text)

func spawn_unit(unit_resource: Resource) -> void:
	if not unit_resource:
		print("No unit to spawn")
		return
	var child = unit_resource.instantiate()
	child.global_position = global_position
	child.side = side
	print("Spawning on: " + str(side))
	units_node.add_child(child)

func take_damage(enemy_damage):
	current_health -= enemy_damage
	print("HP left: ", current_health)
	flash()
	if current_health <= 0:
		print("AHHHHH from spawner")
		spawner_died.emit(side)
		queue_free()
	
	# Update the label
	hp_label.text = str(current_health)

func flash():
	var mat = animated_sprite.material
	mat.set_shader_parameter("flash_amount", 1.0)
	
	# Wait 3 frames
	for i in range(3):
		await RenderingServer.frame_post_draw
	
	mat.set_shader_parameter("flash_amount", 0.0)
