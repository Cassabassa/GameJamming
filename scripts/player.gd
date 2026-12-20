extends CharacterBody2D
@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
@onready var jumpsound: AudioStreamPlayer2D = $Jumpsound
@onready var dyingsound: AudioStreamPlayer2D = $Dyingsound
@onready var player_attack: Area2D = $PlayerAttack
@onready var attack_timer: Timer = $AttackTimer

const SPEED = 300.0
const JUMP_VELOCITY = -400.0
const attack_distance = 60.0
var attackCooldown = 0
var alive = true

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

	# Handle jump.
	if Input.is_action_just_pressed("jump") and (is_on_floor() or is_on_wall()):
		velocity.y = JUMP_VELOCITY
		jumpsound.play()

	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	var direction := Input.get_axis("left", "right")
	if direction:
		velocity.x = direction * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
	
	
	#Handle the player attack
	var mousePos = get_local_mouse_position().normalized()
	var newAttackPosition = position+mousePos*attack_distance
	player_attack.global_position = newAttackPosition
	
	player_attack.look_at(newAttackPosition+mousePos)
	
	attackCooldown = max(0,attackCooldown-delta)
	
	if Input.is_action_just_pressed("attack") && attackCooldown == 0:
		player_attack.attacking = true
		attack_timer.start()
		attackCooldown = 0.5
		
	
	#Flip sprite
	if direction == 1:
		animated_sprite_2d.flip_h = false
	elif direction == -1:
		animated_sprite_2d.flip_h = true

	move_and_slide()

func die() -> void:
	alive = false
	animated_sprite_2d.animation = "Hit"
	dyingsound.play()


func _on_attack_timer_timeout() -> void:
	player_attack.attacking = false
