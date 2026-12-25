extends Node2D


func _enter_tree() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS


func _input(event: InputEvent) -> void:
	if UIInputRouter.route_event(event):
		get_viewport().set_input_as_handled()
