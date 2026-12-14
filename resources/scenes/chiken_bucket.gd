extends Button

@export var hide_timeout : float = 4.0
@export var ui_tweener : ControlTweener
var hide_timer : Timer

func _ready() -> void:
	hide_timer = Timer.new()
	hide_timer.wait_time = hide_timeout
	hide_timer.timeout.connect(ui_tweener.TravelA)
	add_child(hide_timer)

func area_entered():
	hide_timer.start()
	ui_tweener.TravelB()
