extends Node2D

@export var deski : DeskiMain
@export var player : AnimationPlayer
@export var pat_sprite : Sprite2D
@export var normal_cursor : Texture
@export var tomato_texture : Texture
@export var tomato_cursor : Texture
@export var tomato_scene : PackedScene
@export var button_sprite : Sprite2D

@export var speed_divisor : float = 312.0
@export var smoothing_speed : float = 4.0
@export var explosion_speed_trigger : int = 20

@export var pat_cursor_texture : Texture
var smoothed_speed_scale : float = 0.0

var is_mouse_held = false
var mouse_in_rei : bool = false
var patting : bool = false

var cursor_index : int = 0

func roll_cursor_index():
	cursor_index = (cursor_index + 1) % 3
	print(cursor_index)
	match(cursor_index):
		0:
			button_sprite.texture = normal_cursor
			button_sprite.hframes = 1
			button_sprite.scale = Vector2(1,1)
			Input.set_custom_mouse_cursor(normal_cursor)
		1:
			Input.set_custom_mouse_cursor(pat_cursor_texture)
			button_sprite.hframes = 1
			button_sprite.texture = pat_cursor_texture
			button_sprite.scale = Vector2(1.25,1.25)
			
		2:
			button_sprite.scale = Vector2(1.25,1.25)
			Input.set_custom_mouse_cursor(tomato_cursor)
			button_sprite.texture = tomato_texture
			button_sprite.hframes = 7
			button_sprite.frame = 6

func pat_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed and mouse_in_rei:
				deski.rei.set_eyes("happy")
				deski.rei.set_mouth("eat")
				player.play("pat")
				pat_sprite.visible = true
				patting = true
			else :
				patting = false
				pat_sprite.visible = false
				deski.rei.set_eyes("normal")
				deski.rei.set_mouth("normal")
				player.stop()
				player.play("RESET")
				player.speed_scale = 1.0

func tomato_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
					var tomato : SPAStreamer = tomato_scene.instantiate()
					tomato.trigger.connect(_tomato_hitted)
					add_child(tomato)

func _tomato_hitted():
	player.play("tomato")
	player.speed_scale = 1.0
	deski.rei_audio.stream = deski.rei_sounds[randi_range(0,3)]
	deski.rei_audio.play()
	deski.pat_accumulation -= 10

func _input(event: InputEvent) -> void:
	match(cursor_index):
		1:
			pat_input(event)
		2:
			tomato_input(event)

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

func pat_process(delta: float) -> void:
	if (!patting): return
	
	calculate_mouse_speed(delta)
	var target_speed_scale : float = mouse_speed / speed_divisor
	var weight : float = 1.0 - exp(-smoothing_speed * delta)
	smoothed_speed_scale = lerpf(smoothed_speed_scale, target_speed_scale, weight)
	player.speed_scale = smoothed_speed_scale
	if(smoothed_speed_scale > 2) :deski.rei.set_eyes("happy")
	else:deski.rei.set_eyes("happy_2")
	deski.pat_accumulation += ((target_speed_scale/2)+1 * delta)
	if(smoothed_speed_scale >= explosion_speed_trigger): deski.explosion_gfx.play()

func _ready() -> void:
	deski.rei.mouse_entered.connect(func(): mouse_in_rei = true)
	deski.rei.mouse_exited.connect(func(): mouse_in_rei = false)
	button_sprite.texture = normal_cursor
	Input.set_custom_mouse_cursor(normal_cursor)
func _process(delta: float) -> void:
	match(cursor_index):
		1:
			pat_process(delta)
