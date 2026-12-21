extends Area2D

var attacking = false
var found_bodies = []
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	area_entered.connect(_on_area_entered)
	area_exited.connect(_on_area_exited)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if !attacking:
		return
	
	for body in found_bodies:
		if body.is_in_group("enemy"):
			body.die()

func _on_area_entered(body: Node2D) -> void:
	if body not in found_bodies:
		found_bodies.append(body)
		
func _on_area_exited(body: Node2D) -> void:
	if body in found_bodies:
		found_bodies.erase(body)
