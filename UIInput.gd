extends Node
## Adds standard gamepad face-button bindings to Godot's built-in UI actions.


func _ready() -> void:
	# Let the main scene establish its initial Control focus before changing UI actions.
	await get_tree().process_frame
	_ensure_joypad_binding(&"ui_accept", JOY_BUTTON_A)
	_ensure_joypad_binding(&"ui_cancel", JOY_BUTTON_B)


func _ensure_joypad_binding(action: StringName, button_index: int) -> void:
	if not InputMap.has_action(action):
		push_error("LatchPoint UI input action is missing: %s" % action)
		return

	var event := InputEventJoypadButton.new()
	event.button_index = button_index
	event.device = -1

	if not InputMap.action_has_event(action, event):
		InputMap.action_add_event(action, event)
