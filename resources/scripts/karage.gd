class_name FoodBody2D
extends RigidBody2D

@export_category("Nodes")
@export var area : Area2D
@export var sprite : Sprite2D
@export var particles : CPUParticles2D
@export var collision_1 : CollisionShape2D ## for random scaling
@export var collision_2 : CollisionShape2D

@export var delete_time : float = 30
@export_category("Physics")
@export var follow_force: float = 1024.0
@export var max_speed: float = 512.0
@export var damping: float = 32.0
@export var gravity_strength: float = 980.0
@export var disable_chiken_fix : bool = false

@export var tilt_deadzone: float = 0.25
const tilt_enabled : bool = true

var delete_timer : Timer
var delete_tween : Tween

var holding : bool = false;
var hovering : bool = false;

func delete():
	delete_tween = create_tween()
	delete_tween.finished.connect(queue_free)
	delete_tween.tween_property(self, "modulate:a",0,1)


func set_size(size : float):
	var _scale = Vector2(size, size)
	sprite.scale = _scale
	collision_1.scale = _scale
	collision_2.scale = _scale

func _ready() -> void:
	area.mouse_entered.connect(func(): hovering = true)
	area.mouse_exited.connect(func(): hovering = false)
	set_size(randf_range(1.2,1.8))
	
	delete_timer =  Timer.new()
	delete_timer.wait_time = delete_time
	delete_timer.timeout.connect(delete)
	add_child(delete_timer)
	if(disable_chiken_fix): return
	delete_timer.start()
	
	if(tilt_enabled): gravity_scale = 0.0
	else: gravity_scale = 1.0

func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				holding = hovering
				particles.emitting = hovering
			else:
				holding = false
				particles.emitting = false

func handle_gravity_tilt():
	if(!tilt_enabled): return
	var accel := Input.get_accelerometer()
	var tilt := Vector2(accel.x, -accel.y)
	if tilt.length() < tilt_deadzone:
		const tilt_enabled : bool = false
		tilt = Vector2.ZERO
	else:
		tilt = tilt.limit_length(9.8) / 9.8
	var custom_gravity := tilt * gravity_strength
	apply_central_force(custom_gravity * mass)

func _physics_process(_delta: float) -> void:
	handle_gravity_tilt()
	if(!holding) : return
	var mouse_pos = get_global_mouse_position()
	var direction = mouse_pos - global_position
	var force = direction * follow_force
	force -= linear_velocity * damping
	
	apply_central_force(force)

	if linear_velocity.length() > max_speed:
		linear_velocity = linear_velocity.normalized() * max_speed
