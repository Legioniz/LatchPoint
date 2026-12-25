extends Node
## Translates standardized Joypad A/B events to Godot's existing UI actions.
## Built-in InputMap defaults are deliberately left unchanged.


func _ready() -> void:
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

	var action_event := InputEventAction.new()
	action_event.action = action
	action_event.pressed = event.pressed
	action_event.strength = 1.0 if event.pressed else 0.0
	action_event.device = event.device
	Input.parse_input_event(action_event)
	get_viewport().set_input_as_handled()
