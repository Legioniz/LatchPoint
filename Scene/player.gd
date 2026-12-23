extends CharacterBody2D

signal item_collected(item_id: StringName)

@export_range(0.0, 1200.0, 10.0) var move_speed: float = 300.0
@export_range(0.0, 5000.0, 50.0) var acceleration: float = 1800.0
@export_range(0.0, 5000.0, 50.0) var friction: float = 2200.0
@export var jump_velocity: float = -500.0
@export_range(16.0, 160.0, 4.0) var interaction_radius: float = 88.0

var inventory: Dictionary = {}
var current_interactable: Interactable
@onready var interaction_area: Area2D = $InteractionArea
@onready var interaction_prompt: Label = $InteractionUI/Prompt


func _ready() -> void:
	_ensure_interact_input()
	interaction_area.collision_mask = 2
	interaction_area.collision_layer = 0
	interaction_area.monitoring = true
	var shape := interaction_area.get_node_or_null("CollisionShape2D") as CollisionShape2D
	if shape != null and shape.shape is CircleShape2D:
		(shape.shape as CircleShape2D).radius = interaction_radius
	interaction_prompt.visible = false


func _physics_process(delta: float) -> void:
	var direction := Input.get_axis("ui_left", "ui_right")
	var target_speed := direction * move_speed
	var movement_rate := acceleration if not is_zero_approx(direction) else friction
	velocity.x = move_toward(velocity.x, target_speed, movement_rate * delta)

	if not is_on_floor():
		velocity += get_gravity() * delta

	if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		velocity.y = jump_velocity

	move_and_slide()
	_refresh_interaction_target()
	if Input.is_action_just_pressed("interact"):
		_try_interact()


func _ensure_interact_input() -> void:
	if not InputMap.has_action("interact"):
		InputMap.add_action("interact")
	_add_key_binding(KEY_E)
	_add_joypad_binding(JOY_BUTTON_X)


func _add_key_binding(keycode: Key) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = keycode
	if not InputMap.action_has_event("interact", event):
		InputMap.action_add_event("interact", event)


func _add_joypad_binding(button_index: JoyButton) -> void:
	var event := InputEventJoypadButton.new()
	event.button_index = button_index
	event.device = -1
	if not InputMap.action_has_event("interact", event):
		InputMap.action_add_event("interact", event)


func _refresh_interaction_target() -> void:
	var nearest: Interactable
	var nearest_distance_squared := interaction_radius * interaction_radius
	for area in interaction_area.get_overlapping_areas():
		var candidate := area as Interactable
		if candidate == null or not candidate.can_interact(self):
			continue
		var distance_squared := global_position.distance_squared_to(candidate.global_position)
		if distance_squared <= nearest_distance_squared:
			nearest = candidate
			nearest_distance_squared = distance_squared
	current_interactable = nearest
	interaction_prompt.visible = is_instance_valid(current_interactable)
	if is_instance_valid(current_interactable):
		interaction_prompt.text = "[E / X]  %s" % current_interactable.interaction_prompt


func _try_interact() -> void:
	if not is_instance_valid(current_interactable):
		return
	if not current_interactable.can_interact(self):
		_refresh_interaction_target()
		return
	current_interactable.interact(self)
	_refresh_interaction_target()


func collect_item(item_id: StringName) -> bool:
	if item_id.is_empty() or inventory.has(item_id):
		return false
	inventory[item_id] = true
	item_collected.emit(item_id)
	return true


func has_item(item_id: StringName) -> bool:
	return inventory.has(item_id)
