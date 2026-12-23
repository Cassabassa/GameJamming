extends Area2D
@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D

signal body_died
const speed = 100.0
var direction = -1.0
var alive = true
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	self.add_to_group("enemy")


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if !alive:
		return
	position.x += speed * direction * delta


func _on_timer_timeout() -> void:
	if !alive:
		return
	direction *= -1
	animated_sprite_2d.flip_h = !animated_sprite_2d.flip_h

func die():
	alive = false
	

func _on_body_entered(body: Node2D) -> void:
	if !alive:
		return
	if body.name == "Player" && body.alive:
		emit_signal("body_died", body)
