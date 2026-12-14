class_name CosmeticPicker
extends GridContainer

@export var target_overlay : Sprite2D

@export_dir var clothing_path: String = "res://resources/Clothing/path"
@export var cell_size : int = 96

var loaded_cosmetics: Array[CosmeticBase] = []
var cosmetic_selected : bool
var previous_cosmetic : CosmeticBase = null ## for cosmetic preview


func unclick_other_buttons(source : Button):
	for button : Button in get_children():
		if(button == source): continue
		button.set_pressed_no_signal(false)

func set_cosmetic(cosmetic : CosmeticBase):
	if(cosmetic == null):
		remove_cosmetic()
		print("is NULL")
		return
	
	target_overlay.texture = cosmetic.texture
	target_overlay.offset = cosmetic.offset
	target_overlay.scale = cosmetic.scale
	print("added")
func remove_cosmetic():
	target_overlay.texture = null

func remove_or_add(add : bool, preview : bool, cosmetic : CosmeticBase):
	if(add):
		set_cosmetic(cosmetic)
		if(!preview):
			previous_cosmetic = cosmetic
	else: ## handle cosmetic preview
		if(preview):
			set_cosmetic(previous_cosmetic)
		else:
			previous_cosmetic = null
			remove_cosmetic()

func _ready() -> void:
	loaded_cosmetics = _load_clothing_from_dir(clothing_path)
	print("Loaded clothing items: ", loaded_cosmetics.size())
	generate_cloth_items()

func _load_clothing_from_dir(dir_path: String) -> Array[CosmeticBase]:
	var result: Array[CosmeticBase] = []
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
				if res is not CosmeticBase: continue
				
				result.append(res)
				
		file_name = dir.get_next()
	dir.list_dir_end()
	return result

func generate_cloth_items() -> void:
	for cosmetic in loaded_cosmetics:
		var button := Button.new()
		button.icon = cosmetic.texture
		button.text = cosmetic.name
		button.toggle_mode = true
		
		button.custom_minimum_size = Vector2(cell_size, cell_size)
		button.clip_text = true
		button.expand_icon = true
		
		button.alignment = HORIZONTAL_ALIGNMENT_CENTER
		button.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		button.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
		
		button.toggled.connect(func(value : bool): remove_or_add(value,false,cosmetic))
		button.pressed.connect(unclick_other_buttons.bind(button))
		
		button.mouse_entered.connect(func(): remove_or_add(true,true,cosmetic))
		button.mouse_exited.connect(func(): remove_or_add(false,true,cosmetic))
		
		add_child(button)
