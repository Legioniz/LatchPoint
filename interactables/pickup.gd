extends Interactable
class_name InteractablePickup
## One-shot collectible. The actor owns the resulting inventory state.

@export var item_id: StringName = &"memory_shard"
@export var display_name: String = "Memory Shard"

var collected: bool = false


func _ready() -> void:
	super._ready()
	interaction_prompt = "Collect %s" % display_name


func can_interact(actor: Node) -> bool:
	return not collected and super.can_interact(actor) and actor.has_method("collect_item")


func interact(actor: Node) -> bool:
	if not can_interact(actor):
		return false
	if not bool(actor.collect_item(item_id)):
		return false
	collected = true
	interaction_enabled = false
	queue_free()
	return true
