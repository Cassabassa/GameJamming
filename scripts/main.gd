extends Node2D


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	_initialise_level()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func _initialise_level() -> void:
	# get enemies
	var enemies = $LevelRoot.get_node_or_null("Enemies")
	if enemies:
		for enemy in enemies.get_children():
			enemy.player_died.connect(_kill_player)
			
func _kill_player(body) -> void:
	body.die()
