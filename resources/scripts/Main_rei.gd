class_name ReiAnimationHandler
extends Control

@export_group("Nodes")
@export var eyes : AnimatedSprite2D
@export var mouths : AnimatedSprite2D
@export var blush : Sprite2D
@export var head : Sprite2D
@export var hand : Sprite2D

@export_group("Parameters")
@export var min_blink_interval : float = 4.0
@export var max_blink_interval : float = 6.0
@export var blink_duration : float = 0.12

var flipped : bool = false

var blink_timer : Timer
var blush_tween : Tween

func set_eyes(value : String):
	eyes.play(value)
func set_mouth(value : String):
	mouths.play(value)

func set_blush(state):
	if blush_tween and blush_tween.is_running():
		blush_tween.kill()
	blush_tween = create_tween()
	blush_tween.tween_property(blush, "modulate:a",state,1)

func flip(value: bool) -> void:
	flipped = value
	hand.flip_h = value
	if(value): scale.x = -1
	else: scale.x = 1

func setup_blink_timer():
	blink_timer = Timer.new()
	blink_timer.wait_time = max_blink_interval
	blink_timer.timeout.connect(on_blink)
	add_child(blink_timer)
	blink_timer.start()

func on_blink():
	set_eyes("blink")
	blink_timer.wait_time = randf_range(min_blink_interval, max_blink_interval)


func _ready() -> void:
	setup_blink_timer()
