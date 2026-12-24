extends Node

var window : Window
@export var deski : DeskiMain
@export var dump_scene : PackedScene

func on_files_dropped(files : PackedStringArray):
	print("dragged")
	var exe_dir : String = OS.get_executable_path().get_base_dir()
	var tummy_dir : String = exe_dir + "/tummy"
	DirAccess.make_dir_absolute(tummy_dir)
	deski.eat()
	
	
	for file : String in files:
		var file_name = file.to_lower().get_file()
		print(file)
		if (file_name.contains("adachi")) and (file_name.contains("deski")):
			get_tree().change_scene_to_packed(dump_scene) ## 173 modeset
		else:
			DirAccess.rename_absolute(file,tummy_dir + "/" + file.get_file())

func _ready() -> void:
	window = get_window()
	window.files_dropped.connect(on_files_dropped)


func _process(delta: float) -> void:
	pass
