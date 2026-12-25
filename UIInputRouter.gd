class_name UIInputRouter
extends RefCounted
## Routes Joypad A/B into Godot's standard UI accept/cancel action stream.


static func route_event(event: InputEvent) -> bool:
	if not event is InputEventJoypadButton or event.device < 0:
		return false

	var action: StringName = &""
	match event.button_index:
		JOY_BUTTON_A:
			action = &"ui_accept"
		JOY_BUTTON_B:
			action = &"ui_cancel"
		_:
			return false

	var action_event := InputEventAction.new()
	action_event.action = action
	action_event.pressed = event.pressed
	action_event.strength = 1.0 if event.pressed else 0.0
	action_event.device = event.device
	Input.parse_input_event(action_event)
	return true
