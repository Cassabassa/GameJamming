extends Node2D

var level = 1
var current_level_root: Node = null

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	current_level_root = get_node("LevelRoot")
	_load_level(level)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func _load_level(number: int) -> void:
	if current_level_root:
		current_level_root.queue_free()
	
	var path = "res://scenes/levels/level%s_root.tscn" % number
	current_level_root = load(path).instantiate()
	add_child(current_level_root)
	current_level_root.name = "LevelRoot"
	_initialise_level()

func _initialise_level() -> void:
	# get enemies
	var enemies = current_level_root.get_node_or_null("Enemies")
	if enemies:
		for enemy in enemies.get_children():
			enemy.body_died.connect(_kill_player)
			
func _kill_player(body) -> void:
	if body.name == "Player":
		call_deferred("_load_level",level)
	
