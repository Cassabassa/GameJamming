extends CharacterBody2D
@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
@onready var jumpsound: AudioStreamPlayer2D = $Jumpsound
@onready var dyingsound: AudioStreamPlayer2D = $Dyingsound
@onready var player_attack: Area2D = $PlayerAttack
@onready var attack_timer: Timer = $AttackTimer
@onready var wall_jump_timer: Timer = $WallJumpTimer

const speed = 300.0
const JUMP_VELOCITY = -400.0
const attack_distance = 60.0
const attack_power = 500.0
const friction = 50.0
const air_friction = 10.0
const wall_friction = 2.0
const wall_jump = Vector2(400.0,-300.0)

var attackCooldown = 0
var walkCooldown = 0
var hasAttacked = false
var alive = true
var is_wall_sliding = false
var is_in_walljump = false

func _physics_process(delta: float) -> void:
	if !alive:
		return
	# Handle animation
	if is_on_floor():
		if velocity.x != 0:
			animated_sprite_2d.animation = "Run"
		else:
			animated_sprite_2d.animation = "Idle"
	else:
		# Add the gravity.
		if is_wall_sliding && is_on_wall():
			if velocity.y > 0:
				velocity += get_gravity() * delta / wall_friction
			else:
				velocity += get_gravity() * delta * wall_friction
		else:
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
			#In air
			if left && !right:
				velocity.x = max(-speed,velocity.x-friction)
			elif right && !left:
				velocity.x = min(speed,velocity.x+friction)
			else:
				if velocity.x>0:
					velocity.x = max(0,velocity.x-air_friction)
				else:
					velocity.x = min(0,velocity.x+air_friction)
			
	# Handle wall slide
	if is_on_wall():
		var normal = get_wall_normal()
		if (normal.x > 0 && left) or (normal.x < 0 && right) or is_in_walljump:
			animated_sprite_2d.animation = "Wall_slide"
			is_wall_sliding = true 
	
	# Handle jump.
	if Input.is_action_just_pressed("jump"):
		if is_on_floor():
			velocity.y = JUMP_VELOCITY
			jumpsound.play()
		# wall jump
		elif is_on_wall() && is_wall_sliding:
			walkCooldown = max(walkCooldown,0.3)
			jumpsound.play()
			is_in_walljump = true
			wall_jump_timer.start()
			if get_wall_normal().x < 0:
				velocity = Vector2(-wall_jump.x,wall_jump.y)
			else:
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



func _on_wall_jump_timer_timeout() -> void:
	is_in_walljump = false
