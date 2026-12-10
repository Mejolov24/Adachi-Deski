@tool
class_name  FancySlider
extends HSlider

@export var Name: String = "":
	set(value):
		Name = value
		if has_node("name"):
			$name.text = value

@export var decimal_places : int = 1

@onready var name_label : Label = $name
@onready var value_label : Label = $value

func _ready() -> void:
	name_label.text = Name
	value_label.text = String.num(value, decimal_places)

func _on_value_changed(new_value: float) -> void:
	value_label.text = String.num(new_value, decimal_places)
