extends StaticBody2D
class_name InteractableDoor
## A solid door whose collision and presentation are changed together.

signal opened
signal closed

@export var starts_open: bool = false
@onready var collision_shape: CollisionShape2D = $CollisionShape2D
@onready var visual: Polygon2D = get_node_or_null("Visual") as Polygon2D

var is_open: bool = false


func _ready() -> void:
	set_open(starts_open, true)


func set_open(value: bool, silent: bool = false) -> void:
	is_open = value
	if is_node_ready():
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
