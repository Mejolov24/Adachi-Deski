class_name TimedEventHandler
extends CanvasGroup

@export var deski : DeskiMain
@export var cosmetic_handler : CosmeticPicker
@export var birthday_scene : PackedScene
@export var birthday_cosmetic : CosmeticBase
@export var birthday_audio : AudioStream
@export var audio : AudioStreamPlayer

var date : Dictionary
var day : int
var month : int

func _ready() -> void:
	date = Time.get_datetime_dict_from_system()
	day = date["day"]
	month = date["month"]
	print(date)
	
	if(day == 1 and month == 1): birhtday_event()
	birhtday_event()

func birhtday_event():
	var node : Node2D = birthday_scene.instantiate()
	node.position.x = get_window().size.x / 2.0
	node.position.y = get_window().size.y / 1.5
	add_child(node)
	
	cosmetic_handler.set_cosmetic(birthday_cosmetic)
	cosmetic_handler.previous_cosmetic = birthday_cosmetic
	cosmetic_handler.cosmetic_selected = true
	
	audio.stream = birthday_audio
	audio.play()
