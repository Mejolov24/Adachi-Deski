extends Node
@export var root : DeskiMain

@export var happyness_decay : FancySlider
@export var happyness_max : FancySlider
@export var food_decay : FancySlider
@export var food_max : FancySlider

@export var chiken_fix : BaseButton
@export var flip : BaseButton

func chiken_fix_toggled(toggled_on: bool) -> void:
	root.disable_chiken_fix = !toggled_on
	for child in root.karage_container.get_children():
		child.disable_chiken_fix = !toggled_on
		if(toggled_on):
			child.delete_timer.start()
		else:
			child.delete_timer.stop()


func _ready() -> void:
	happyness_decay.value_changed.connect(func(value : float): root.pat_decay_rate = value)
	happyness_max.value_changed.connect(func(value : float): root.pat_threshold = value)
	food_decay.value_changed.connect(func(value : float): root.eat_decay_rate = value)
	food_max.value_changed.connect(func(value : float): root.eat_threshold = value)
	
	chiken_fix.toggled.connect(chiken_fix_toggled)
	flip.toggled.connect(func(value : float): root.rei.flip(value))
