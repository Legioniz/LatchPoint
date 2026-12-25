extends Control

@onready var music_slider: HSlider = $HSlider


func _ready() -> void:
	music_slider.grab_focus.call_deferred()

func _on_button_pressed() -> void:
	var focused_node = get_viewport().gui_get_focus_owner()
	if focused_node:
		focused_node.release_focus()
	var error_code = get_tree().change_scene_to_file("res://menu.tscn")
	


func _input(event: InputEvent) -> void:
	if UIInputRouter.route_event(event):
		get_viewport().set_input_as_handled()
