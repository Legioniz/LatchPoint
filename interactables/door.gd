extends StaticBody2D
class_name InteractableDoor
## A solid door whose collision and presentation are changed together.

signal opened
signal closed

@export var starts_open: bool = false

var is_open: bool = false
var collision_shape: CollisionShape2D
var visual: Polygon2D


func _ready() -> void:
	collision_shape = get_node_or_null("CollisionShape2D") as CollisionShape2D
	visual = get_node_or_null("Visual") as Polygon2D
	if collision_shape == null:
		push_error("%s requires a CollisionShape2D child." % name)
		return
	set_open(starts_open, true)


func set_open(value: bool, silent: bool = false) -> void:
	is_open = value
	if collision_shape != null:
		collision_shape.set_deferred("disabled", is_open)
	if visual != null:
		visual.visible = not is_open
	if silent:
		return
	if is_open:
		opened.emit()
	else:
		closed.emit()


func toggle() -> void:
	set_open(not is_open)
