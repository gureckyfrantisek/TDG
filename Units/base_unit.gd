extends CharacterBody2D
class_name Unit

signal health_changed(current_health)
signal died(side, kill_cost)

# Common params to override
@export_enum("single", "multiple") var target = "single"
@export var movement_speed = 100
@export var max_health = 100
var current_health = max_health # max health and health are used for health bar
@export var damage = 20
@export var attack_cooldown = 2 # in seconds
@export var input_cooldown = 2 # in seconds
var is_moving = true
var can_attack = true
var is_fighting = false
var detected_enemies = []
@export var cost = 50
@export var kill_cost = 60
@onready var collision_area = $Area2D
@onready var collision_area_shape = $Area2D/CollisionShape2D
@onready var animated_sprite = $AnimatedSprite2D
var is_spawner = false

var attack_cooldown_timer = Timer.new()

# Health bar
@export var health_bar_position_x = -12
@export var health_bar_position_y = -32
var health_bar_path = "res://Utils/health_bar.tscn"

# Movement management
@export_enum("left", "right") var side = "left"

var moving = true
var direction = 1

func _ready():
	current_health = max_health
	
	if side == "left":
		direction = 1
		collision_layer = 1
		collision_mask = 6
		collision_area.collision_layer = 1
		collision_area.collision_mask = 6
	else:
		direction = -1
		collision_layer = 2
		collision_mask = 5
		collision_area.collision_layer = 2
		collision_area.collision_mask = 5
		animated_sprite.flip_h = true
		# flip attack collision box
		collision_area_shape.position.x = -collision_area_shape.position.x
		animated_sprite.modulate = Color.RED
		
	collision_area.body_entered.connect(_on_area2D_body_entered)
	collision_area.body_exited.connect(_on_area2D_body_exited)
	collision_area.area_entered.connect(_on_area_2d_area_entered)
	collision_area.area_exited.connect(_on_area_2d_area_exited)
	
	# Timer setup
	attack_cooldown_timer.wait_time = attack_cooldown
	attack_cooldown_timer.one_shot = true
	attack_cooldown_timer.timeout.connect(_on_attack_cooldown_timer_timeout)
	add_child(attack_cooldown_timer)
	
	animated_sprite.animation_finished.connect(_on_animated_sprite_animation_finished)
	
	# HealthBar setup
	setup_health_bar()
	
	# Flash hit setup
	animated_sprite.material = animated_sprite.material.duplicate()

func _physics_process(delta):
	if is_fighting:
		velocity.x = 0
		# animated_sprite.play("idle")
	else:
		velocity.x = movement_speed * direction
		animated_sprite.play("moving")
	
	move_and_slide()
	

func setup_health_bar():
	var health_bar_scene = load(health_bar_path)
	var health_bar_instance = health_bar_scene.instantiate()
	health_bar_instance.position.x = health_bar_position_x
	health_bar_instance.position.y = health_bar_position_y
	
	add_child(health_bar_instance)

func start_attack():
	# sets up the attack
	clean_detected_enemies()

	if detected_enemies.is_empty():
		is_fighting = false
		return

	animated_sprite.play("attack_prefire")

	attack_cooldown_timer.start()
	print(attack_cooldown_timer.time_left)
	

func take_damage(enemy_damage):
	current_health -= enemy_damage
	print("HP left: ", current_health)
	health_changed.emit(current_health)
	flash()
	if current_health <= 0:
		print("AHHHHH")
		died.emit(side, kill_cost)
		queue_free()
	
	
func deal_damage(body):
	body.take_damage(damage)
	
	
func handle_attack():
	# chooses attack based on unit's target
	if target == "single":
		handle_attack_single()
		
	elif target == "multiple":
		handle_attack_multiple()
		
		
func handle_attack_multiple():
	# does attack to all enemies in detected range
	for enemy in detected_enemies:
		deal_damage(enemy)
		
		
func handle_attack_single():
	# RIGHT NOW does attack to the first detected unit
	# In future we should implement closest unit based on X axes
	if len(detected_enemies) > 0:
		# this ensures the enemy did not die already in this frame
		deal_damage(detected_enemies[0])
	
	
	
func clean_detected_enemies():
	detected_enemies = detected_enemies.filter(
		func(enemy): return is_instance_valid(enemy)
	)

func flash():
	var mat = animated_sprite.material
	mat.set_shader_parameter("flash_amount", 1.0)
	
	# Wait 3 frames
	for i in range(3):
		await RenderingServer.frame_post_draw
	
	mat.set_shader_parameter("flash_amount", 0.0)

func _on_area2D_body_entered(body):
	# check if unit is kamikatze and already attacked
	var is_kamikatze = "killed_itself" in body
	if is_kamikatze:
		if body.killed_itself:
			return
			
	if body.has_method("take_damage"):
		detected_enemies.append(body)
		is_fighting = true
		#animated_sprite.play("idle")

	if attack_cooldown_timer.is_stopped():
		start_attack()
	

func _on_area2D_body_exited(body):
	if not body.has_method("take_damage"):
		return

	detected_enemies.erase(body)


func _on_attack_cooldown_timer_timeout():
	print("TIMEOUT")
	start_attack()

func _on_animated_sprite_animation_finished():
	# if the annimation was attack, play idle
	if animated_sprite.animation == "attack_postfire":
		animated_sprite.play("idle")
		
		# if there are no enemies, stop fighting
		if detected_enemies.is_empty():
			is_fighting = false
			
	if animated_sprite.animation == "attack_prefire":
		clean_detected_enemies()
		
		handle_attack()
		
		animated_sprite.play("attack_postfire")
		

func _on_area_2d_area_exited(area: Area2D):
	var parent = area.get_parent()
	
	if not parent.is_spawner:
		return
	
	detected_enemies.erase(parent)
	clean_detected_enemies()


func _on_area_2d_area_entered(area: Area2D):
	print("Found area")
	var parent = area.get_parent()

	if not parent.is_spawner:
		return
		
	if not parent.has_method("take_damage"):
		return
		
	detected_enemies.append(parent)
	is_fighting = true
	#animated_sprite.play("idle")

	if attack_cooldown_timer.is_stopped():
		start_attack()
