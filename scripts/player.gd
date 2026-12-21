extends CharacterBody2D
@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
@onready var jumpsound: AudioStreamPlayer2D = $Jumpsound
@onready var dyingsound: AudioStreamPlayer2D = $Dyingsound
@onready var player_attack: Area2D = $PlayerAttack
@onready var attack_timer: Timer = $AttackTimer

const speed = 300.0
const JUMP_VELOCITY = -400.0
const attack_distance = 60.0
const attack_power = 500.0
const friction = 50.0
const air_friction = 10.0
const wall_friction = 60.0
const wall_jump = Vector2(400.0,-300.0)
var attackCooldown = 0
var walkCooldown = 0
var hasAttacked = false
var alive = true
var wall_sliding = false


func _physics_process(delta: float) -> void:
	if !alive:
		return
	# Handle animation
	if velocity.x != 0:
		animated_sprite_2d.animation = "Run"
	else:
		animated_sprite_2d.animation = "Idle"
			
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta
		animated_sprite_2d.animation = "Jump"

	# Get the input direction and handle the movement/deceleration.
	walkCooldown = max(0,walkCooldown-delta)
	var left = Input.is_action_pressed("left")
	var right = Input.is_action_pressed("right")
	if walkCooldown==0:
		if is_on_floor():
			if left && right:
				velocity.x = 0
			elif left:
				velocity.x = min(-speed,velocity.x + friction)
			elif right:
				velocity.x = max(speed,velocity.x - friction)
			else:
				#add friction
				if is_on_floor():
					if velocity.x>0:
						velocity.x = max(0,velocity.x-friction)
					else:
						velocity.x = min(0,velocity.x+friction)
		else:
			if left && !right:
				velocity.x = max(-speed,velocity.x-friction)
			elif right && !left:
				velocity.x = min(speed,velocity.x+friction)
			else:
				if velocity.x>0:
					velocity.x = max(0,velocity.x-air_friction)
				else:
					velocity.x = min(0,velocity.x+air_friction)
	
	# Handle jump.
	if Input.is_action_just_pressed("jump"):
		if is_on_floor():
			velocity.y = JUMP_VELOCITY
			jumpsound.play()
		# wall jump
		elif is_on_wall() && (left or right or walkCooldown!=0):
			walkCooldown = max(walkCooldown,0.4)
			jumpsound.play()
			if right:
				velocity = Vector2(-wall_jump.x,wall_jump.y)
			elif left:
				velocity = wall_jump
	
	#Handle the player attack
	var attackDir = get_local_mouse_position().normalized()
	var newAttackPosition = position+attackDir*attack_distance
	player_attack.global_position = newAttackPosition
	
	player_attack.look_at(newAttackPosition+attackDir)
	
	attackCooldown = max(0,attackCooldown-delta)
	
	if is_on_floor() or is_on_wall():
		hasAttacked = false
	
	if Input.is_action_just_pressed("attack") && attackCooldown == 0:
		player_attack.attacking = true
		attack_timer.start()
		attackCooldown = 0.5
		walkCooldown = max(walkCooldown,0.3)
		
		if hasAttacked:
			velocity.y = 0
			velocity.x = attackDir.x*attack_power
		else:
			velocity = attackDir*attack_power
			
		hasAttacked = true
	
	#Flip sprite
	if left && !right:
		animated_sprite_2d.flip_h = true
	elif right && !left:
		animated_sprite_2d.flip_h = false

	

	move_and_slide()

func die() -> void:
	alive = false
	animated_sprite_2d.animation = "Hit"
	dyingsound.play()


func _on_attack_timer_timeout() -> void:
	player_attack.attacking = false
