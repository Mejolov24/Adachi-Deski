extends Sprite2D

@export var deski : DeskiMain
@export var area : Area2D
@export var player : AnimationPlayer
@export var max_distance : int = 20
@export var speed_divisor : float = 312.0
@export var smoothing_speed : float = 4.0
@export var explosion_speed_trigger : int = 20
var smoothed_speed_scale : float = 0.0

var inside_area = false
var is_mouse_held = false

var patting : bool = false

func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				patting = inside_area
				if(patting):
					deski.rei.set_eyes("happy")
					deski.rei.set_mouth("eat")
					player.play("pat")
					visible = true
			elif(patting):
				patting = false
				visible = false
				deski.rei.set_eyes("normal")
				deski.rei.set_mouth("normal")
				player.stop()
				player.play("RESET")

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

func explosion():
	if(explosion_sound_playing): return
	var audio_player : AudioStreamPlayer = AudioStreamPlayer.new()
	deski.explosion_gfx.play()
	audio_player.stream = load("res://resources/audio/explosion.wav")
	
	var explosion_finished := func():
		explosion_sound_playing = false
		audio_player.queue_free()

	add_child(audio_player)
	if(!audio_player.finished.is_connected(explosion_finished)): audio_player.finished.connect(explosion_finished)
	audio_player.play()
	explosion_sound_playing = true

func _process(delta: float) -> void:
	if (!patting): return
	
	calculate_mouse_speed(delta)
	var target_speed_scale : float = mouse_speed / speed_divisor
	var weight : float = 1.0 - exp(-smoothing_speed * delta)
	smoothed_speed_scale = lerpf(smoothed_speed_scale, target_speed_scale, weight)
	player.speed_scale = smoothed_speed_scale
	print(smoothed_speed_scale)
	if(smoothed_speed_scale > 0.5) :deski.rei.set_eyes("happy")
	deski.pat_accumulation += (target_speed_scale * delta) +1
	if(smoothed_speed_scale >= explosion_speed_trigger): explosion()
