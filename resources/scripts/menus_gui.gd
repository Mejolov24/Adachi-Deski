extends Control

@export var clothing : Control
@export var games : Control

func set_clothing(value : bool):
	clothing.visible = value
	games.visible = false
func set_games(value : bool):
	games.visible = value
	clothing.visible = false


func _on_games_pressed() -> void:
	pass # Replace with function body.
