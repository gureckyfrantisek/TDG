extends CharacterBody2D
class_name Unit

# Common params to override
@export var movement_speed = 100
@export var max_health = 100
var current_health = max_health # max health and health are used for health bar
@export var damage = 20
@export var attack_cooldown = 2 # in seconds
@export var input_cooldown = 10 # in seconds
var is_moving = true
var can_attack = true
var detected_enemies = []
@export var cost = 50
@export var kill_cost = 60
@onready var collision_area = $Area2D

var attack_cooldown_timer = Timer.new()

# Movement management
@export_enum("left", "right") var side = "left"

var moving = true
var direction = 1

func _ready():
	if side == "left":
		direction = 1
		collision_layer = 1
		collision_area.collision_mask = 6
		collision_mask = 6
	else:
		direction = -1
		collision_layer = 2
		collision_mask = 5
		collision_area.collision_mask = 5
		$AnimatedSprite2D.flip_h = true
		$AnimatedSprite2D.modulate = Color.RED
		
	collision_area.body_entered.connect(_on_area2D_body_entered)
	collision_area.body_exited.connect(_on_area2D_body_exited)
	
	# Timer setup
	attack_cooldown_timer.wait_time = attack_cooldown
	attack_cooldown_timer.one_shot = true
	attack_cooldown_timer.timeout.connect(_on_attack_cooldown_timer_timeout)
	add_child(attack_cooldown_timer)
	
	$AnimatedSprite2D.animation_finished.connect(_on_animated_sprite_animation_finished)


func _physics_process(delta):
	if movement_speed == null or direction == null:
		return
	
	velocity.x = movement_speed * direction
	
	if velocity.x >= 0.1:
		$AnimatedSprite2D.play("moving")
	
	move_and_slide()
	

func handle_attack():
	if len(detected_enemies) == 0:
		return
	
	$AnimatedSprite2D.play("attack")
	
	for enemy in detected_enemies:
		deal_damage(enemy)
	
	#$AnimatedSprite2D.play("idle")
	
	# Restart the timer
	attack_cooldown_timer.start()
	print(attack_cooldown_timer.time_left)
	

func take_damage(enemy_damage):
	current_health -= enemy_damage
	print("HP left: ", current_health)
	if current_health <= 0:
		print("AHHHHH")
		queue_free()
	
	
func deal_damage(body):
	body.take_damage(damage)

func _on_area2D_body_entered(body):
	if body.has_method("take_damage"):
		detected_enemies.append(body)
		$AnimatedSprite2D.play("idle")
	
	if attack_cooldown_timer.is_stopped():
		handle_attack()
	

func _on_area2D_body_exited(body):
	pass
	#if not body.has_method("take_damage"):
		#return
		#
	#for i in range(len(detected_enemies)):
		#if detected_enemies[i] == body:
			#detected_enemies.pop_at(i)

func _on_attack_cooldown_timer_timeout():
	print("TIMEOUT")
	handle_attack()

func _on_animated_sprite_animation_finished():
	if $AnimatedSprite2D.animation == "attack":
		$AnimatedSprite2D.play("idle")
