extends Interactable
class_name ToggleSwitch
## Toggles a linked InteractableDoor when the player activates it.

@export var door_path: NodePath
@export var prompt_when_on: String = "Turn off"
@export var prompt_when_off: String = "Activate"

var is_on: bool = false
var _door: InteractableDoor


func _ready() -> void:
	super._ready()
	_door = get_node_or_null(door_path) as InteractableDoor
	if _door == null:
		push_warning("%s has no valid InteractableDoor assigned." % name)


func can_interact(actor: Node) -> bool:
	return super.can_interact(actor) and is_instance_valid(_door)


func interact(_actor: Node) -> bool:
	if not can_interact(_actor):
		return false
	is_on = not is_on
	_door.set_open(is_on)
	interaction_prompt = prompt_when_on if is_on else prompt_when_off
	return true
