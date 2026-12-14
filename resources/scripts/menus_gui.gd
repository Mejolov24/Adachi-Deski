extends Control

@export var clothing : Control
@export var games : Control

func set_clothing():
	clothing.visible = !clothing.visible
	games.visible = false

func set_games():
	games.visible = !games.visible
	clothing.visible = false


func hide_all():
	clothing.visible = false
	games.visible = false
