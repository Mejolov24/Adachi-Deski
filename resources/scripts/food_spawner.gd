class_name FoodSpawner
extends Button

@export var deski : DeskiMain
@export var food_scenes : Array[PackedScene]
@export var min_size : float = 1.0
@export var max_size : float = 1.8

func spawn():
	# check if we have an overlaping chiken to avoid accidental click
	var spawn_pos = get_global_mouse_position()
	if(!deski.disable_chiken_fix):
		for child in deski.karage_container.get_children():
			if child.global_position.distance_to(spawn_pos) < 30: return
	
	var chiken = food_scenes.pick_random().instantiate()
	chiken.position = spawn_pos
	chiken.hovering = true
	chiken.holding = true
	chiken.disable_chiken_fix = deski.disable_chiken_fix
	chiken.set_size(randf_range(min_size,max_size))
	deski.karage_container.add_child(chiken)
	deski.chiken_secret()

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	button_down.connect(spawn)
