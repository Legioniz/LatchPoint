extends Area2D
class_name Interactable
## Base contract for player-triggered world interactions.

@export var interaction_prompt: String = "Interact"
@export var interaction_enabled: bool = true

func _ready() -> void:
	collision_layer = 2
	collision_mask = 0
	monitorable = true
	add_to_group("interactables")


func can_interact(_actor: Node) -> bool:
	return interaction_enabled and is_inside_tree()


func interact(_actor: Node) -> bool:
	return false
