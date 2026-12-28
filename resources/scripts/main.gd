class_name DeskiMain
extends Control
@export_group("Nodes")
@export var main_gui : Node
@export var menus_gui : Node
@export var rei : ReiAnimationHandler
@export var rei_sprite : Sprite2D

@export var pat_area : Area2D
@export var pat_bar : ProgressBar
@export var food_bar : ProgressBar
@export var explosion_gfx : SPAStreamer
@export var karage_container : Node
@export var animation_player : AnimationPlayer
@export var pat_handler : PatHandler

@export_group("Resources")
@export var tomato_cursor : Texture
@export var chiken_scenes : Array[PackedScene]
@export var chiken_physics : PhysicsMaterial
@export var rei_audio : AudioStreamPlayer
@export var other_audio : AudioStreamPlayer
@export var tomato_scene : PackedScene


@export_group("Parameters")
@export var accelerometer_tilt : bool = false

@export var pat_threshold : float = 412.0   # The threshold required to trigger pat()
@export var pat_hard_cap : float = 412.0  # If pat'ed faster than this, doesnt count (to prevent accidental pats)
@export var pat_decay_rate : float = 12.0   # How fast the accumulation drains per second when not moving fast enough
@export var pat_multiplier : float = 0.25
@export_range(0,1) var blush_threshold : float = 0.5 # in perecentage 
@export_range(0,1) var face_change_threshold : float = 0.75 # in perecentage
@export var disable_chiken_fix : bool = false
const chiken_clear_threshold : int = 100
var chiken_clear_in_progress : bool = false
var auto_hide : bool = false

@export var eat_threshold : float = 412.0   # The threshold required to trigger pat()
@export var eat_decay_rate : float = 5   # How fast the accumulation drains per second when not moving fast enough

@export_group("Resources")

@export var eat_sounds : Array[AudioStream]
@export var rei_sounds : Array[AudioStream]
@export var eat_sounds_2 : Array[AudioStream]

var gravity : bool = true

## processes booleans
var blinking_in_progress : bool = false
var is_mouse_inside : bool = false
var food_inside : bool = false
var active_pat : bool = true

var eat_accumulation : float = 0.0
var pat_accumulation : float = 0.0
var current_food : Node
var finished_sound : bool = true
var mouse_speed = 0.0
var is_mouse_held : bool = false

func area_in(area : Area2D):
	if(area.is_in_group("food")):
		food_inside = true
		current_food = area.get_parent()
		rei_audio.stream = rei_sounds.pick_random()
		rei_audio.play()
		rei.set_mouth("eat")

func area_out(_area : Area2D):
	food_inside = false
	rei.set_mouth("normal")
	if(!is_mouse_held): eat()

func eat():
	eat_accumulation += 48
	pat_accumulation += 12
	if(current_food): current_food.queue_free()
	other_audio.stream = eat_sounds.pick_random()
	other_audio.play()
	rei_audio.stream = eat_sounds_2.pick_random()
	rei_audio.play()
	rei.set_mouth("eating")

## -- processes -- ##

func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				is_mouse_held = true
				if(tomato_on):
					var tomato : SPAStreamer = tomato_scene.instantiate()
					tomato.trigger.connect(_tomato_hitted)
					add_child(tomato)
			else:
				is_mouse_held = false
				if(food_inside):
					eat()

func eat_process(delta : float):
	eat_accumulation = max(0.0, eat_accumulation - (eat_decay_rate * delta))
	var eat_percentage = clamp(eat_accumulation / eat_threshold, 0.0, 1.0)
	food_bar.value = eat_percentage

func pat_process(intensity : float, delta : float):
	if(intensity > pat_hard_cap): intensity = pat_hard_cap
	pat_accumulation += (intensity * pat_multiplier) * delta
	pat_accumulation = max(0.0, pat_accumulation - (pat_decay_rate * delta))
	var pat_percentage = clamp(pat_accumulation / pat_threshold, 0.0, 1.0)
	var blush_percentage = remap(pat_percentage, blush_threshold, 1.0, 0.0, 1.0)
	blush_percentage = clamp(blush_percentage, 0.0, 1.0)
	rei.set_blush(blush_percentage)
	if (pat_percentage >= face_change_threshold) and is_mouse_inside:
		rei.set_eyes("happy_2")
		active_pat = true
		if(finished_sound):
			finished_sound = false
			rei_audio.stream = rei_sounds.pick_random()
			rei_audio.play()
	else:
		finished_sound = true
	if !(pat_percentage >= face_change_threshold) or !is_mouse_inside:
		if(active_pat):
			rei.set_eyes("normal")
			active_pat = false
	
	pat_bar.value = pat_percentage

func chiken_secret():
	if(chiken_clear_in_progress): return
	if(karage_container.get_child_count() < chiken_clear_threshold): return
	chiken_clear_in_progress = true
	rei_audio.volume_db = -80
	other_audio.volume_db = -80
	var audio_player : AudioStreamPlayer = AudioStreamPlayer.new()
	
	var chiken_clear_lambda := func():
		rei_audio.volume_db = 0
		other_audio.volume_db = 0
		if(audio_player): audio_player.queue_free()
		for child in karage_container.get_children(): child.queue_free()
		chiken_clear_in_progress = false
		print("CHIKEN EXPLOSION")
		
	
	audio_player.stream = load("res://resources/audio/rei/theres_so_much_chiken.wav")
	add_child(audio_player)
	if(!explosion_gfx.finished.is_connected(chiken_clear_lambda)):explosion_gfx.finished.connect(chiken_clear_lambda,CONNECT_ONE_SHOT)
	if(!audio_player.finished.is_connected(explosion_gfx.play)): audio_player.finished.connect(explosion_gfx.play)
	audio_player.play()

func spawn_chiken():
	# check if we have an overlaping chiken to avoid accidental click
	var spawn_pos = get_global_mouse_position()
	if(!disable_chiken_fix):
		for child in karage_container.get_children():
			if child.global_position.distance_to(spawn_pos) < 30: return
	
	var chiken = chiken_scenes.pick_random().instantiate()
	chiken.position = spawn_pos
	chiken.hovering = true
	chiken.holding = true
	chiken.disable_chiken_fix = disable_chiken_fix
	chiken.set_size(randf_range(1.2,1.8))
	karage_container.add_child(chiken)
	chiken_secret()

## -- setups -- ##

func setup_pat_area():
	pat_area.mouse_entered.connect(func(): is_mouse_inside = true)
	pat_area.mouse_exited.connect(func(): is_mouse_inside = false)
	pat_area.area_entered.connect(area_in)
	pat_area.area_exited.connect(area_out)

func _ready() -> void:
	setup_pat_area()
func update_global_tilt() -> void:
	var accel := Input.get_accelerometer()
	var tilt := Vector2(accel.x, -accel.y)
	tilt = tilt.limit_length(9.8) / 9.8

	var space := get_world_2d().space
	var strength := tilt.length()
	var direction := tilt.normalized() if strength > 0.0 else Vector2.DOWN

	PhysicsServer2D.area_set_param(space, PhysicsServer2D.AREA_PARAM_GRAVITY_VECTOR, direction)
	PhysicsServer2D.area_set_param(space, PhysicsServer2D.AREA_PARAM_GRAVITY, strength * 980.0)

func _process(delta: float) -> void:
	if is_mouse_inside: mouse_speed = Input.get_last_mouse_velocity().length()
	else: mouse_speed = 0
	
	pat_process(mouse_speed,delta);
	eat_process(delta)

func set_chiken_bouncy(value : bool):
	chiken_physics.bounce = value

func set_gravity_enabled(enabled : bool):
	gravity = enabled
	var space := get_world_2d().space
	PhysicsServer2D.area_set_param(space, PhysicsServer2D.AREA_PARAM_GRAVITY, (float(enabled) * 980.0) )

func _physics_process(_delta: float) -> void:
	if(accelerometer_tilt and gravity): update_global_tilt()


func set_borderless(toggled_on: bool) -> void:
	get_window().borderless = toggled_on


func set_always_on_top(toggled_on: bool) -> void:
	get_window().always_on_top = toggled_on

var UI_Hide_tween : Tween
var ui_hidden : bool = false

func set_hide_gui(value : bool):
	if UI_Hide_tween and UI_Hide_tween.is_valid():
		UI_Hide_tween.kill()
	UI_Hide_tween = create_tween().set_parallel(true)
	
	UI_Hide_tween.tween_property(main_gui, "modulate:a",float(value),0.5).set_trans(Tween.TRANS_CUBIC)
	UI_Hide_tween.tween_property(menus_gui, "modulate:a",float(value),0.5).set_trans(Tween.TRANS_CUBIC)

func set_auto_hide_gui(value : bool):
	if(value):
		get_window().mouse_entered.connect(set_hide_gui.bind(true))
		get_window().mouse_exited.connect(set_hide_gui.bind(false))
	else:
		get_window().mouse_exited.disconnect(set_hide_gui)
		get_window().mouse_entered.disconnect(set_hide_gui)

var tomato_on : bool = false

func _tomato_hitted():
	animation_player.play("tomato")
	animation_player.speed_scale = 1.0
	rei_audio.stream = rei_sounds[randi_range(0,3)]
	rei_audio.play()
	pat_accumulation -= 10

func _on_tomato_toggled(toggled_on: bool) -> void:
	tomato_on = toggled_on
	if(toggled_on):
		pat_handler.pat_enabled = false
		Input.set_custom_mouse_cursor(tomato_cursor)
	else:
		Input.set_custom_mouse_cursor(null)
