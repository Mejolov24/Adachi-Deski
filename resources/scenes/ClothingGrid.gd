extends GridContainer

@export_dir var clothing_path: String = "res://resources/Clothing/path"
@export var cell_size : int = 96

var loaded_clothing: Array[ClothingBase] = []


func _ready() -> void:
	loaded_clothing = _load_clothing_from_dir(clothing_path)
	print("Loaded clothing items: ", loaded_clothing.size())
	generate_cloth_items()

func _load_clothing_from_dir(dir_path: String) -> Array[ClothingBase]:
	var result: Array[ClothingBase] = []
	var dir := DirAccess.open(dir_path)
	if dir == null:
		push_warning("Could not open directory: %s" % dir_path)
		return result

	dir.list_dir_begin()
	var file_name := dir.get_next()
	while file_name != "":
		if not dir.current_is_dir():
			if file_name.ends_with(".tres") or file_name.ends_with(".res"):
				var full_path := dir_path.path_join(file_name)
				var res := ResourceLoader.load(full_path)
				if res is ClothingBase:
					result.append(res)
		file_name = dir.get_next()
	dir.list_dir_end()
	return result

func generate_cloth_items() -> void:
	for cloth in loaded_clothing:
		var button := Button.new()
		button.icon = cloth.texture
		button.text = cloth.name

		button.custom_minimum_size = Vector2(cell_size, cell_size)
		button.clip_text = true
		button.expand_icon = true

		button.alignment = HORIZONTAL_ALIGNMENT_CENTER
		button.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		button.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP

		add_child(button)
