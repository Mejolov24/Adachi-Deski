class_name UITweener
extends Node

@export var target: Control
@export var hide_offset: Vector2 = Vector2.ZERO
@export var show_offset: Vector2 = Vector2.ZERO
@export var duration: float = 0.35
@export var easing: Tween.EaseType = Tween.EASE_OUT
@export var transition: Tween.TransitionType = Tween.TRANS_CUBIC
@export var hide_timeout: float = 1.0

var _base_left: float
var _base_top: float
var _base_right: float
var _base_bottom: float
var _current_offset: Vector2 = Vector2.ZERO
var _is_animating: bool = false
var _tweener: Tween
var _timer: Timer

func _ready() -> void:
	_timer = Timer.new()
	_timer.one_shot = true
	_timer.timeout.connect(_hide_anim)
	add_child(_timer)

	if target:
		await get_tree().process_frame
		_capture_base_offsets(Vector2.ZERO)
		target.resized.connect(_on_target_resized)
		_apply_offset(hide_offset)

func _on_target_resized() -> void:
	if not target or _is_animating:
		return
	# Remove the currently applied offset so we store the true un-offset baseline.
	_base_left = target.offset_left - _current_offset.x
	_base_top = target.offset_top - _current_offset.y
	_base_right = target.offset_right - _current_offset.x
	_base_bottom = target.offset_bottom - _current_offset.y

func _capture_base_offsets(applied_offset: Vector2) -> void:
	_base_left = target.offset_left - applied_offset.x
	_base_top = target.offset_top - applied_offset.y
	_base_right = target.offset_right - applied_offset.x
	_base_bottom = target.offset_bottom - applied_offset.y

func set_value(value: bool) -> void:
	if value:
		show_ui()
	else:
		hide_ui()

func show_ui() -> void:
	if not target: return
	_timer.stop()
	_tween_to_offset(show_offset, false)

func hide_ui() -> void:
	if not target: return
	
	if hide_timeout <= 0.0:
		_hide_anim()
	else:
		_timer.start(hide_timeout)

func _hide_anim() -> void:
	_tween_to_offset(hide_offset, true)

func _apply_offset(delta: Vector2) -> void:
	_current_offset = delta
	target.offset_left = _base_left + delta.x
	target.offset_top = _base_top + delta.y
	target.offset_right = _base_right + delta.x
	target.offset_bottom = _base_bottom + delta.y

func _tween_to_offset(delta: Vector2, hide_after: bool) -> void:
	_kill_tween()
	_is_animating = true
	_current_offset = delta

	_tweener = create_tween().set_parallel(true)
	_tweener.set_ease(easing).set_trans(transition)
	_tweener.tween_property(target, "offset_left", _base_left + delta.x, duration)
	_tweener.tween_property(target, "offset_top", _base_top + delta.y, duration)
	_tweener.tween_property(target, "offset_right", _base_right + delta.x, duration)
	_tweener.tween_property(target, "offset_bottom", _base_bottom + delta.y, duration)

	_tweener.finished.connect(func():
		_is_animating = false
	, CONNECT_ONE_SHOT)

func _kill_tween() -> void:
	if _tweener and _tweener.is_valid():
		_tweener.kill()
