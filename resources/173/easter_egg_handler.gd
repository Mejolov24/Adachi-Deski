extends Node

var window : Window

func on_files_dropped(files : PackedStringArray):
	print("dragged")
	
	for file : String in files:
		file = file.to_lower().get_file()
		print(file)
		if (!file.contains("adachi")): continue
		if (!file.contains("deski")): continue
		print("Is adachi deski")
		get_tree().change_scene_to_file("res://resources/173/dump.tscn")

func _ready() -> void:
	window = get_window()
	window.files_dropped.connect(on_files_dropped)


func _process(delta: float) -> void:
	pass
