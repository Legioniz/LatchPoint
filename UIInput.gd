extends Node
## Routes standardized Joypad A/B events into Godot's existing UI actions
## without mutating built-in InputMap bindings at runtime.


func _enter_tree() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS


func _input(event: InputEvent) -> void:
	if not event is InputEventJoypadButton or event.device < 0:
		return

	var action: StringName = &""
	match event.button_index:
		JOY_BUTTON_A:
			action = &"ui_accept"
		JOY_BUTTON_B:
			action = &"ui_cancel"
		_:
			return

	var mapped_event := InputEventAction.new()
	mapped_event.action = action
	mapped_event.pressed = event.pressed
	mapped_event.strength = 1.0 if event.pressed else 0.0
	mapped_event.device = event.device
	Input.parse_input_event(mapped_event)
	get_viewport().set_input_as_handled()
