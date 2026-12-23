extends Node

var inventory: Dictionary = {}


func collect_item(item_id: StringName) -> bool:
	if inventory.has(item_id):
		return false
	inventory[item_id] = true
	return true


func has_item(item_id: StringName) -> bool:
	return inventory.has(item_id)
