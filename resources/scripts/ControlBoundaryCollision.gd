class_name ControlBoundaryCollision
extends Control

var top_collision : CollisionShape2D
var bottom_collision : CollisionShape2D
var left_collision : CollisionShape2D
var right_collision : CollisionShape2D

var static_body : StaticBody2D

func create_collision(normal : Vector2) -> CollisionShape2D:
	var collision : CollisionShape2D = CollisionShape2D.new()
	collision.shape = WorldBoundaryShape2D.new()
	collision.shape.normal = normal
	static_body.add_child(collision)
	return collision


func _ready() -> void:
	static_body = StaticBody2D.new()
	add_child(static_body)
	
	top_collision = create_collision(Vector2.DOWN)
	bottom_collision = create_collision(Vector2.UP)
	left_collision = create_collision(Vector2.RIGHT)
	right_collision = create_collision(Vector2.LEFT)
	
	resized.connect(_on_resized)
	_on_resized()

func _on_resized() -> void:
	var rect := get_viewport().get_visible_rect()
	var w := rect.size.x
	var h := rect.size.y
	
	left_collision.position = Vector2(rect.position.x, h * 0.5)
	right_collision.position = Vector2(rect.position.x + w, h * 0.5)
	top_collision.position = Vector2(w * 0.5, rect.position.y)
	bottom_collision.position = Vector2(w * 0.5, rect.position.y + h)
