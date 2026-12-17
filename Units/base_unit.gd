extends CharacterBody2D
class_name Unit

signal healthChanged(current_health)

# Common params to override
@export_enum("single", "multiple") var target = "single"
@export var movement_speed = 100
@export var max_health = 100
var current_health = max_health # max health and health are used for health bar
@export var damage = 20
@export var attack_cooldown = 2 # in seconds
@export var input_cooldown = 10 # in seconds
var is_moving = true
var can_attack = true
var is_fighting = false
var detected_enemies = []
@export var cost = 50
@export var kill_cost = 60
@onready var collision_area = $Area2D
@onready var collision_area_shape = $Area2D/CollisionShape2D
var is_spawner = false
@onready var health_bar: TextureProgressBar = $CanvasLayer/HealthBar

var attack_cooldown_timer = Timer.new()

# Movement management
@export_enum("left", "right") var side = "left"

var moving = true
var direction = 1

func _ready():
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
		$AnimatedSprite2D.flip_h = true
		# flip attack collision box
		collision_area_shape.position.x = -collision_area_shape.position.x
		$AnimatedSprite2D.modulate = Color.RED
		
	collision_area.body_entered.connect(_on_area2D_body_entered)
	collision_area.body_exited.connect(_on_area2D_body_exited)
	collision_area.area_entered.connect(_on_area_2d_area_entered)
	collision_area.area_exited.connect(_on_area_2d_area_exited)
	
	# Timer setup
	attack_cooldown_timer.wait_time = attack_cooldown
	attack_cooldown_timer.one_shot = true
	attack_cooldown_timer.timeout.connect(_on_attack_cooldown_timer_timeout)
	add_child(attack_cooldown_timer)
	
	$AnimatedSprite2D.animation_finished.connect(_on_animated_sprite_animation_finished)


func _physics_process(delta):
	if is_fighting:
		velocity.x = 0
		# $AnimatedSprite2D.play("idle")
	else:
		velocity.x = movement_speed * direction
		$AnimatedSprite2D.play("moving")
	
	move_and_slide()
	

func start_attack():
	# sets up the attack
	clean_detected_enemies()

	if detected_enemies.is_empty():
		is_fighting = false
		return

	$AnimatedSprite2D.play("attack_prefire")

	attack_cooldown_timer.start()
	print(attack_cooldown_timer.time_left)
	

func take_damage(enemy_damage):
	current_health -= enemy_damage
	print("HP left: ", current_health)
	healthChanged.emit(current_health)
	if current_health <= 0:
		print("AHHHHH")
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

func _on_area2D_body_entered(body):
	if body.has_method("take_damage"):
		detected_enemies.append(body)
		is_fighting = true
		#$AnimatedSprite2D.play("idle")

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
	if $AnimatedSprite2D.animation == "attack_postfire":
		$AnimatedSprite2D.play("idle")
		
		# if there are no enemies, stop fighting
		if detected_enemies.is_empty():
			is_fighting = false
			
	if $AnimatedSprite2D.animation == "attack_prefire":
		clean_detected_enemies()
		
		handle_attack()
		
		$AnimatedSprite2D.play("attack_postfire")
		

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
	#$AnimatedSprite2D.play("idle")

	if attack_cooldown_timer.is_stopped():
		start_attack()
