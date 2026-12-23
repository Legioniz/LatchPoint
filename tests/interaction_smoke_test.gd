extends SceneTree
## Deterministic integration checks for interaction contracts and gameplay responses.

var failures: Array[String] = []


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	await _check_player_interaction_contract()
	await _check_switch_and_door()
	await _check_pickup_and_duplicate_protection()
	if failures.is_empty():
		print("LatchPoint interaction tests passed: input bindings, switch/door state, pickup and duplicate protection.")
		quit(0)
		return
	for failure in failures:
		push_error(failure)
	push_error("LatchPoint interaction tests failed with %d issue(s)." % failures.size())
	quit(1)


func _check_player_interaction_contract() -> void:
	var player_script := load("res://Scene/player.gd") as Script
	var player_scene := load("res://Scene/player.tscn") as PackedScene
	if player_script == null or player_scene == null:
		failures.append("Player interaction resources could not be loaded.")
		return
	var player := player_scene.instantiate()
	root.add_child(player)
	await process_frame
	if not InputMap.has_action("interact"):
		failures.append("The interact InputMap action was not registered.")
	if player.get_node_or_null("InteractionArea") == null:
		failures.append("Player scene is missing its interaction detection area.")
	if player.get_node_or_null("InteractionUI/Prompt") == null:
		failures.append("Player scene is missing its contextual interaction prompt.")
	player.queue_free()
	await process_frame


func _check_switch_and_door() -> void:
	var fixture := Node2D.new()
	root.add_child(fixture)
	var door := StaticBody2D.new()
	door.name = "Door"
	door.set_script(load("res://interactables/door.gd"))
	var shape := CollisionShape2D.new()
	var rectangle := RectangleShape2D.new()
	rectangle.size = Vector2(24.0, 80.0)
	shape.shape = rectangle
	door.add_child(shape)
	fixture.add_child(door)
	var switch := Area2D.new()
	switch.set_script(load("res://interactables/toggle_switch.gd"))
	switch.set("door_path", NodePath("../Door"))
	switch.name = "Switch"
	fixture.add_child(switch)
	await process_frame
	if bool(door.get("is_open")):
		failures.append("Door should start closed.")
	if not bool(switch.interact(null)):
		failures.append("A valid switch interaction was rejected.")
	await process_frame
	if not bool(door.get("is_open")) or not shape.disabled:
		failures.append("Activating the switch did not open the door and disable its collision.")
	if not bool(switch.interact(null)):
		failures.append("The switch could not be toggled off.")
	await process_frame
	if bool(door.get("is_open")) or shape.disabled:
		failures.append("Deactivating the switch did not close the door and restore collision.")
	fixture.queue_free()
	await process_frame


func _check_pickup_and_duplicate_protection() -> void:
	var actor := Node.new()
	actor.set_script(load("res://tests/interaction_test_actor.gd"))
	root.add_child(actor)
	var pickup := Area2D.new()
	pickup.set_script(load("res://interactables/pickup.gd"))
	pickup.set("item_id", &"test_token")
	root.add_child(pickup)
	await process_frame
	if not bool(pickup.interact(actor)):
		failures.append("A valid pickup interaction was rejected.")
	if not actor.call("has_item", &"test_token"):
		failures.append("Pickup did not add its item to the actor inventory.")
	if bool(pickup.can_interact(actor)):
		failures.append("A collected pickup remained interactable.")
	if bool(pickup.interact(actor)):
		failures.append("A collected pickup was granted more than once.")
	actor.queue_free()
	pickup.queue_free()
	await process_frame
