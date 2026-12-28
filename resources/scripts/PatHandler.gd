class_name PatHandler
extends Sprite2D

@export var deski : DeskiMain
@export var area : Area2D
@export var player : AnimationPlayer

@export var speed_divisor : float = 312.0
@export var smoothing_speed : float = 4.0
@export var explosion_speed_trigger : int = 20
@export var pat_cursor_texture : Texture
var smoothed_speed_scale : float = 0.0

var inside_area = false
var is_mouse_held = false

var patting : bool = false
var pat_enabled : bool = false

func set_pat_enabled(enabled : bool):
	pat_enabled = enabled
	if(enabled):
		deski.tomato_on = false
		Input.set_custom_mouse_cursor(pat_cursor_texture)
	else:
		Input.set_custom_mouse_cursor(null)

func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				patting = inside_area
				if(patting and pat_enabled):
					deski.rei.set_eyes("happy")
					deski.rei.set_mouth("eat")
					player.play("pat")
					
					visible = true
			elif(patting and pat_enabled):
				patting = false
				visible = false
				deski.rei.set_eyes("normal")
				deski.rei.set_mouth("normal")
				player.stop()
				player.play("RESET")
				player.speed_scale = 1.0

func _ready() -> void:
	area.mouse_entered.connect(func(): inside_area = true)
	area.mouse_exited.connect(func(): inside_area = false)

var last_mouse_pos : Vector2 = Vector2.ZERO
var has_last_mouse_pos : bool = false
var mouse_speed : float = 0.0 

var explosion_sound_playing : bool = false

func calculate_mouse_speed(delta : float):
	var current_pos : Vector2 = get_global_mouse_position()
	if has_last_mouse_pos and delta > 0.0:
		mouse_speed = (current_pos - last_mouse_pos).length() / delta
	else:
		mouse_speed = 0.0
	last_mouse_pos = current_pos
	has_last_mouse_pos = true

func _process(delta: float) -> void:
	if (!patting or !pat_enabled): return
	
	calculate_mouse_speed(delta)
	var target_speed_scale : float = mouse_speed / speed_divisor
	var weight : float = 1.0 - exp(-smoothing_speed * delta)
	smoothed_speed_scale = lerpf(smoothed_speed_scale, target_speed_scale, weight)
	player.speed_scale = smoothed_speed_scale
	if(smoothed_speed_scale > 2) :deski.rei.set_eyes("happy")
	else:deski.rei.set_eyes("happy_2")
	deski.pat_accumulation += ((target_speed_scale/2)+1 * delta)
	if(smoothed_speed_scale >= explosion_speed_trigger): deski.explosion_gfx.play()
