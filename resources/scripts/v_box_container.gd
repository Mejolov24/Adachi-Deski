class_name  TweenedContainer
extends Control

@export var duration: float = 0.35
@export var easing: Tween.EaseType = Tween.EASE_OUT
@export var transition: Tween.TransitionType = Tween.TRANS_CUBIC
@export var hide_timeout: float = 0

var _tweeners : Dictionary = {} # Control -> UITweener

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	for child : Control in get_children():
		var ui_tweener : ControlTweener = ControlTweener.new()
		ui_tweener.target = child
		child.add_child(ui_tweener)
		ui_tweener.offset_B = -child.position
		_tweeners[child] = ui_tweener
		ui_tweener.duration = 0.0
		ui_tweener.set_value(false)
		
		ui_tweener.duration = duration
		ui_tweener.easing = easing
		ui_tweener.transition = transition
		ui_tweener.hide_timeout = hide_timeout
		

func SetState(expanded : bool):
	print("value: ", expanded)
	for tweener : ControlTweener in _tweeners.values():
		tweener.set_value(expanded)
