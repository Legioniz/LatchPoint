extends SceneTree

const REQUIRED_SCENES: Array[String] = [
	"res://menu.tscn",
	"res://new_load.tscn",
	"res://options_menu.tscn",
	"res://pause_menu.tscn",
	"res://Scene/player.tscn",
	"res://Scene/main.tscn"
]

const PHYSICS_FRAMES_TO_SIMULATE := 120
const PROBE_FRAMES_TO_SIMULATE := 30
const PROBE_SIZE := Vector2(20.0, 20.0)
const MOVEMENT_TEST_FLOOR_Y := 160.0
const MOVEMENT_TEST_FLOOR_WIDTH := 1200.0
const ACCELERATION_TEST_FRAMES := 5
const FRICTION_TEST_FRAMES := 3
const MOVEMENT_ASSERTION_TOLERANCE := 1.0
const AUDIO_SHUTDOWN_VERIFIER := preload("res://tests/audio_shutdown_verifier.gd")


class PhysicsFrameWaiter:
	extends Node

	signal completed

	var remaining_frames := 0

	func start(frame_count: int) -> void:
		remaining_frames = frame_count

	func _physics_process(_delta: float) -> void:
		if remaining_frames <= 0:
			return

		remaining_frames -= 1
		if remaining_frames == 0:
			completed.emit()


var failures: Array[String] = []


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	_check_required_scenes()
	_check_music_asset()
	await _check_gameplay_physics()
	await _check_player_movement()
	await _check_solid_collision_directions()
	await _check_corner_collision_directions()
	await _check_slope_collision()
	await _check_one_way_platform_collision()
	await _check_moving_platform_carry()
	await _check_high_speed_collision()
	await _shutdown_audio_before_exit()

	if failures.is_empty():
		print(
			"LatchPoint tests passed: scenes loaded; player landed; movement regressions held; " +
			"platform collision layers matched the player mask; floor, wall, ceiling, corner, slope, one-way, moving-platform and high-speed collision regressions held; " +
			"audio shutdown observed a completed mix cycle."
		)
		quit(0)
		return

	for failure in failures:
		push_error(failure)

	push_error("LatchPoint tests failed with %d issue(s)." % failures.size())
	quit(1)


func _shutdown_audio_before_exit() -> void:
	var verifier = AUDIO_SHUTDOWN_VERIFIER.new()
	var result: Dictionary = await verifier.shutdown_and_wait(
		self,
		root.get_node_or_null("Audio"),
		true,
		"Physics"
	)

	for failure in result["errors"]:
		failures.append(String(failure))

	if int(result["frames_waited"]) >= 0:
		print("Audio shutdown diagnostic passed: %s" % String(result["diagnostic"]))


func _check_required_scenes() -> void:
	for scene_path in REQUIRED_SCENES:
		var packed_scene := load(scene_path) as PackedScene
		if packed_scene == null:
			failures.append("Could not load required scene: %s" % scene_path)
			continue

		var instance := packed_scene.instantiate()
		if instance == null:
			failures.append("Could not instantiate required scene: %s" % scene_path)
		else:
			instance.free()


func _check_music_asset() -> void:
	if not ResourceLoader.exists("res://Project_bullshit.mp3"):
		failures.append("Configured music file is missing: res://Project_bullshit.mp3")


func _check_gameplay_physics() -> void:
	var main_scene := load("res://Scene/main.tscn") as PackedScene
	if main_scene == null:
		failures.append("Gameplay scene is unavailable; floor collision test cannot run.")
		return

	var world := main_scene.instantiate()
	if world == null:
		failures.append("Gameplay scene could not be instantiated.")
		return

	root.add_child(world)
	await process_frame

	var player := world.get_node_or_null("Player") as CharacterBody2D
	if player == null:
		failures.append("Gameplay scene does not contain a CharacterBody2D named Player.")
		world.queue_free()
		return

	var player_shape := player.get_node_or_null("CollisionShape2D") as CollisionShape2D
	if player_shape == null or player_shape.shape == null or player_shape.disabled:
		failures.append("Player collision shape is missing, empty or disabled.")

	var pause_menu := world.get_node_or_null("PauseMenu")
	if pause_menu == null:
		failures.append("Gameplay scene does not contain the integrated PauseMenu.")

	var static_bodies := world.find_children("*", "StaticBody2D", true, false)
	var valid_platform_shapes := 0
	for body_variant in static_bodies:
		var body := body_variant as StaticBody2D
		if body == null:
			continue
		var shape_node := body.get_node_or_null("CollisionShape2D") as CollisionShape2D
		if shape_node == null or shape_node.shape == null or shape_node.disabled:
			continue

		valid_platform_shapes += 1
		if body.collision_layer <= 0:
			failures.append(
				"Platform '%s' has no collision layer; the player cannot detect it." % body.name
			)
		elif (player.collision_mask & body.collision_layer) == 0:
			failures.append(
				"Player collision mask (%d) does not include platform '%s' layer (%d)." %
				[player.collision_mask, body.name, body.collision_layer]
			)

	if valid_platform_shapes == 0:
		failures.append("Gameplay scene has no enabled StaticBody2D collision shapes.")

	for _frame_index in range(PHYSICS_FRAMES_TO_SIMULATE):
		await physics_frame

	if not player.is_on_floor():
		failures.append(
			"Player did not register a floor collision after %d physics frames." %
			PHYSICS_FRAMES_TO_SIMULATE
		)

	world.queue_free()
	await process_frame


func _check_player_movement() -> void:
	var player_scene := load("res://Scene/player.tscn") as PackedScene
	if player_scene == null:
		failures.append("Player scene is unavailable; movement regression checks cannot run.")
		return

	var required_actions: Array[String] = ["ui_left", "ui_right", "ui_accept"]
	var actions_available := true
	for action in required_actions:
		if not InputMap.has_action(action):
			failures.append("Player movement test requires Input Map action: %s" % action)
			actions_available = false

	var fixture := Node2D.new()
	fixture.name = "PlayerMovementTestFixture"
	root.add_child(fixture)

	var floor_body := StaticBody2D.new()
	floor_body.position = Vector2(0.0, MOVEMENT_TEST_FLOOR_Y)

	var floor_shape := CollisionShape2D.new()
	var floor_rectangle := RectangleShape2D.new()
	floor_rectangle.size = Vector2(MOVEMENT_TEST_FLOOR_WIDTH, 20.0)
	floor_shape.shape = floor_rectangle
	floor_body.add_child(floor_shape)
	fixture.add_child(floor_body)

	var player_instance := player_scene.instantiate()
	if player_instance == null:
		failures.append("Player scene could not be instantiated.")
		fixture.queue_free()
		await process_frame
		_release_test_inputs()
		return

	var player := player_instance as CharacterBody2D
	if player == null:
		failures.append("Player scene root is not a CharacterBody2D.")
		player_instance.free()
		fixture.queue_free()
		await process_frame
		_release_test_inputs()
		return

	player.position = Vector2.ZERO
	fixture.add_child(player)

	var physics_waiter := PhysicsFrameWaiter.new()
	physics_waiter.process_physics_priority = 100
	root.add_child(physics_waiter)
	_release_test_inputs()

	await process_frame
	await _wait_for_physics_frames(physics_waiter, PHYSICS_FRAMES_TO_SIMULATE)

	if not player.is_on_floor():
		failures.append("Player movement fixture did not establish a grounded starting state.")
	elif actions_available:
		await _check_horizontal_movement(player, physics_waiter)
		await _check_jump_behavior(player, physics_waiter)

	_release_test_inputs()
	physics_waiter.queue_free()
	fixture.queue_free()
	await process_frame


func _check_horizontal_movement(player: CharacterBody2D, waiter: PhysicsFrameWaiter) -> void:
	if (
		player.get("move_speed") == null
		or player.get("acceleration") == null
		or player.get("friction") == null
	):
		failures.append("Player controller is missing its exported movement tuning properties.")
		return

	var move_speed := float(player.get("move_speed"))
	var acceleration := float(player.get("acceleration"))
	var friction := float(player.get("friction"))
	if move_speed <= 0.0 or acceleration <= 0.0 or friction <= 0.0:
		failures.append("Player movement tuning values must be positive for this regression test.")
		return

	var ticks_per_second := _get_physics_ticks_per_second()
	var physics_delta := Engine.time_scale / float(ticks_per_second)
	Input.action_press("ui_right")
	await _wait_for_physics_frames(waiter, ACCELERATION_TEST_FRAMES)

	var expected_speed := minf(
		move_speed,
		acceleration * float(ACCELERATION_TEST_FRAMES) * physics_delta
	)
	_expect_approx(
		player.velocity.x,
		expected_speed,
		"Player horizontal acceleration did not match the configured rate."
	)

	var speed_after_acceleration := player.velocity.x
	Input.action_release("ui_right")
	await _wait_for_physics_frames(waiter, FRICTION_TEST_FRAMES)

	var expected_speed_after_friction := maxf(
		0.0,
		speed_after_acceleration -
		friction * float(FRICTION_TEST_FRAMES) * physics_delta
	)
	_expect_approx(
		player.velocity.x,
		expected_speed_after_friction,
		"Player horizontal friction did not reduce speed at the configured rate."
	)


func _check_jump_behavior(player: CharacterBody2D, waiter: PhysicsFrameWaiter) -> void:
	if player.get("jump_velocity") == null:
		failures.append("Player controller is missing its exported jump velocity.")
		return

	var jump_velocity := float(player.get("jump_velocity"))
	if jump_velocity >= 0.0:
		failures.append("Player jump velocity must be negative for an upward jump.")
		return

	if not player.is_on_floor():
		failures.append("Player must be grounded before the jump regression check.")
		return

	Input.action_press("ui_accept")
	await _wait_for_physics_frames(waiter, 1)
	_expect_approx(
		player.velocity.y,
		jump_velocity,
		"Grounded jump did not apply the configured vertical velocity."
	)

	Input.action_release("ui_accept")
	await _wait_for_physics_frames(waiter, 3)

	if player.velocity.y <= jump_velocity:
		failures.append("Gravity did not increase vertical velocity after the jump.")
	if player.is_on_floor():
		failures.append("Player unexpectedly landed before the airborne jump rejection check.")
	else:
		Input.action_press("ui_accept")
		await _wait_for_physics_frames(waiter, 1)
		if player.velocity.y <= jump_velocity + MOVEMENT_ASSERTION_TOLERANCE:
			failures.append("Jump input reset vertical velocity while the player was airborne.")

	Input.action_release("ui_accept")


func _get_physics_ticks_per_second() -> int:
	return maxi(
		1,
		int(ProjectSettings.get_setting("physics/common/physics_ticks_per_second", 60))
	)


func _wait_for_physics_frames(waiter: PhysicsFrameWaiter, frame_count: int) -> void:
	if frame_count <= 0:
		return

	waiter.start(frame_count)
	await waiter.completed


func _expect_approx(actual: float, expected: float, message: String) -> void:
	if absf(actual - expected) > MOVEMENT_ASSERTION_TOLERANCE:
		failures.append("%s Expected %.2f, got %.2f." % [message, expected, actual])


func _release_test_inputs() -> void:
	for action in ["ui_left", "ui_right", "ui_accept"]:
		if InputMap.has_action(action):
			Input.action_release(action)


func _check_solid_collision_directions() -> void:
	await _check_collision_case(
		"floor",
		Vector2(0.0, 0.0),
		Vector2(0.0, 500.0),
		Vector2(0.0, 100.0),
		Vector2(200.0, 20.0)
	)
	await _check_collision_case(
		"wall",
		Vector2(0.0, 0.0),
		Vector2(500.0, 0.0),
		Vector2(100.0, 0.0),
		Vector2(20.0, 200.0)
	)
	await _check_collision_case(
		"ceiling",
		Vector2(0.0, 100.0),
		Vector2(0.0, -500.0),
		Vector2(0.0, 0.0),
		Vector2(200.0, 20.0)
	)


func _check_collision_case(
	collision_side: String,
	spawn_position: Vector2,
	commanded_velocity: Vector2,
	obstacle_position: Vector2,
	obstacle_size: Vector2
) -> void:
	var fixture := Node2D.new()
	root.add_child(fixture)

	var obstacle := StaticBody2D.new()
	obstacle.position = obstacle_position
	var obstacle_shape := CollisionShape2D.new()
	var obstacle_rectangle := RectangleShape2D.new()
	obstacle_rectangle.size = obstacle_size
	obstacle_shape.shape = obstacle_rectangle
	obstacle.add_child(obstacle_shape)
	fixture.add_child(obstacle)

	var probe_script := load("res://tests/physics_probe.gd") as Script
	if probe_script == null:
		failures.append("Physics probe script could not be loaded.")
		fixture.free()
		return

	var probe := CharacterBody2D.new()
	probe.set_script(probe_script)
	probe.position = spawn_position
	probe.set("commanded_velocity", commanded_velocity)

	var probe_shape := CollisionShape2D.new()
	var probe_rectangle := RectangleShape2D.new()
	probe_rectangle.size = PROBE_SIZE
	probe_shape.shape = probe_rectangle
	probe.add_child(probe_shape)
	fixture.add_child(probe)

	await process_frame
	for _frame_index in range(PROBE_FRAMES_TO_SIMULATE):
		await physics_frame

	var collision_detected := false
	var did_not_pass_through := false
	match collision_side:
		"floor":
			collision_detected = bool(probe.get("observed_floor"))
			var floor_top := obstacle_position.y - obstacle_size.y * 0.5
			var player_bottom := probe.global_position.y + PROBE_SIZE.y * 0.5
			did_not_pass_through = player_bottom <= floor_top + 1.0
		"wall":
			collision_detected = bool(probe.get("observed_wall"))
			var wall_left := obstacle_position.x - obstacle_size.x * 0.5
			var player_right := probe.global_position.x + PROBE_SIZE.x * 0.5
			did_not_pass_through = player_right <= wall_left + 1.0
		"ceiling":
			collision_detected = bool(probe.get("observed_ceiling"))
			var ceiling_bottom := obstacle_position.y + obstacle_size.y * 0.5
			var player_top := probe.global_position.y - PROBE_SIZE.y * 0.5
			did_not_pass_through = player_top >= ceiling_bottom - 1.0

	if not collision_detected:
		failures.append("Physics probe did not register the expected %s collision." % collision_side)
	if not did_not_pass_through:
		failures.append("Physics probe passed through the %s collision surface." % collision_side)

	fixture.free()
	await process_frame



func _check_corner_collision_directions() -> void:
	# Exercise both approach orders so the result does not depend on which
	# orthogonal surface the physics solver encounters first.
	await _check_corner_collision_case("floor-first", Vector2(-20.0, 0.0))
	await _check_corner_collision_case("wall-first", Vector2(0.0, -20.0))


func _check_corner_collision_case(case_label: String, spawn_position: Vector2) -> void:
	var fixture := Node2D.new()
	fixture.name = "CornerCollisionTestFixture"
	root.add_child(fixture)

	# One StaticBody2D owns both shapes, forming a concave floor-wall corner.
	var corner_body := StaticBody2D.new()

	var floor_shape := CollisionShape2D.new()
	floor_shape.position = Vector2(0.0, 100.0)
	var floor_rectangle := RectangleShape2D.new()
	floor_rectangle.size = Vector2(200.0, 20.0)
	floor_shape.shape = floor_rectangle
	corner_body.add_child(floor_shape)

	var wall_shape := CollisionShape2D.new()
	wall_shape.position = Vector2(100.0, 0.0)
	var wall_rectangle := RectangleShape2D.new()
	wall_rectangle.size = Vector2(20.0, 200.0)
	wall_shape.shape = wall_rectangle
	corner_body.add_child(wall_shape)

	fixture.add_child(corner_body)

	var probe_script := load("res://tests/physics_probe.gd") as Script
	if probe_script == null:
		failures.append("Physics probe script could not be loaded for %s corner case." % case_label)
		fixture.free()
		return

	var probe := CharacterBody2D.new()
	probe.set_script(probe_script)
	probe.position = spawn_position
	probe.set("commanded_velocity", Vector2(500.0, 500.0))

	var probe_shape := CollisionShape2D.new()
	var probe_rectangle := RectangleShape2D.new()
	probe_rectangle.size = PROBE_SIZE
	probe_shape.shape = probe_rectangle
	probe.add_child(probe_shape)
	fixture.add_child(probe)

	await process_frame
	for _frame_index in range(PROBE_FRAMES_TO_SIMULATE):
		await physics_frame

	var observed_floor := bool(probe.get("observed_floor"))
	var observed_wall := bool(probe.get("observed_wall"))
	var first_floor_tick := int(probe.get("first_floor_contact_tick"))
	var first_wall_tick := int(probe.get("first_wall_contact_tick"))
	var floor_top := 90.0
	var wall_left := 90.0
	var player_bottom := probe.global_position.y + PROBE_SIZE.y * 0.5
	var player_right := probe.global_position.x + PROBE_SIZE.x * 0.5

	if not observed_floor:
		failures.append("Physics probe did not register floor contact in the %s corner approach." % case_label)
	if not observed_wall:
		failures.append("Physics probe did not register wall contact in the %s corner approach." % case_label)
	if observed_floor and observed_wall:
		if case_label == "floor-first" and first_floor_tick >= first_wall_tick:
			failures.append(
				"Floor-first corner approach contacted the wall first or both surfaces on the same physics tick (floor=%d, wall=%d)." %
				[first_floor_tick, first_wall_tick]
			)
		elif case_label == "wall-first" and first_wall_tick >= first_floor_tick:
			failures.append(
				"Wall-first corner approach contacted the floor first or both surfaces on the same physics tick (wall=%d, floor=%d)." %
				[first_wall_tick, first_floor_tick]
			)
	if player_bottom > floor_top + 1.0:
		failures.append("Physics probe penetrated the floor in the %s corner approach." % case_label)
	if player_right > wall_left + 1.0:
		failures.append("Physics probe penetrated the wall in the %s corner approach." % case_label)

	fixture.free()
	await process_frame


func _check_slope_collision() -> void:
	var fixture := Node2D.new()
	fixture.name = "SlopeCollisionTestFixture"
	root.add_child(fixture)

	var slope_body := StaticBody2D.new()
	var slope_shape := CollisionPolygon2D.new()
	slope_shape.polygon = PackedVector2Array([
		Vector2(-100.0, 50.0),
		Vector2(100.0, -50.0),
		Vector2(100.0, 100.0),
		Vector2(-100.0, 100.0)
	])
	slope_body.add_child(slope_shape)
	fixture.add_child(slope_body)

	var probe := _create_physics_probe(fixture, Vector2(0.0, -80.0), Vector2(0.0, 600.0))
	if probe == null:
		fixture.free()
		return

	for _frame_index in range(PROBE_FRAMES_TO_SIMULATE):
		await physics_frame
		if bool(probe.get("observed_slope_floor")):
			probe.set("commanded_velocity", Vector2.ZERO)
			break

	if not bool(probe.get("observed_slope_floor")):
		failures.append("Physics probe did not register a walkable sloped floor.")
	else:
		var floor_normal: Vector2 = probe.get("observed_floor_normal")
		if absf(floor_normal.x) < 0.1 or floor_normal.y >= -0.1:
			failures.append("Slope collision returned an invalid floor normal: %s." % floor_normal)

	fixture.free()
	await process_frame


func _check_one_way_platform_collision() -> void:
	var top_result: Dictionary = await _run_one_way_platform_probe(
		"top-down", Vector2(0.0, -80.0), Vector2(0.0, 500.0), true
	)
	var underside_result: Dictionary = await _run_one_way_platform_probe(
		"underside-up", Vector2(0.0, 80.0), Vector2(0.0, -500.0), false
	)

	if not bool(top_result.get("floor_contact", false)):
		failures.append("One-way platform did not support a probe approaching from above.")
	if bool(underside_result.get("any_contact", false)):
		failures.append("One-way platform incorrectly blocked a probe approaching from below.")
	if float(underside_result.get("final_y", 0.0)) >= -20.0:
		failures.append("Probe did not pass through the one-way platform from below.")


func _run_one_way_platform_probe(
	case_label: String,
	spawn_position: Vector2,
	commanded_velocity: Vector2,
	expect_floor: bool
) -> Dictionary:
	var fixture := Node2D.new()
	fixture.name = "OneWayPlatformTestFixture_%s" % case_label
	root.add_child(fixture)

	var platform := StaticBody2D.new()
	var platform_shape := CollisionShape2D.new()
	var platform_rectangle := RectangleShape2D.new()
	platform_rectangle.size = Vector2(200.0, 10.0)
	platform_shape.shape = platform_rectangle
	platform_shape.one_way_collision = true
	platform_shape.one_way_collision_margin = 1.0
	platform.add_child(platform_shape)
	fixture.add_child(platform)

	var probe := _create_physics_probe(fixture, spawn_position, commanded_velocity)
	if probe == null:
		fixture.free()
		return {"floor_contact": false, "any_contact": false, "final_y": spawn_position.y}

	for _frame_index in range(PROBE_FRAMES_TO_SIMULATE):
		await physics_frame
		if expect_floor and bool(probe.get("observed_floor")):
			probe.set("commanded_velocity", Vector2.ZERO)
			break

	var result := {
		"floor_contact": bool(probe.get("observed_floor")),
		"any_contact": (
			bool(probe.get("observed_floor")) or
			bool(probe.get("observed_wall")) or
			bool(probe.get("observed_ceiling"))
		),
		"final_y": probe.global_position.y
	}
	fixture.free()
	await process_frame
	return result


func _check_moving_platform_carry() -> void:
	var fixture := Node2D.new()
	fixture.name = "MovingPlatformTestFixture"
	root.add_child(fixture)

	var platform := AnimatableBody2D.new()
	platform.sync_to_physics = true
	platform.position = Vector2(0.0, 100.0)
	var platform_shape := CollisionShape2D.new()
	var platform_rectangle := RectangleShape2D.new()
	platform_rectangle.size = Vector2(200.0, 20.0)
	platform_shape.shape = platform_rectangle
	platform.add_child(platform_shape)
	fixture.add_child(platform)

	var probe := _create_physics_probe(fixture, Vector2(0.0, 75.0), Vector2(0.0, 120.0))
	if probe == null:
		fixture.free()
		return

	var grounded := false
	for _frame_index in range(20):
		await physics_frame
		if probe.is_on_floor():
			grounded = true
			probe.set("commanded_velocity", Vector2.ZERO)
			break

	if not grounded:
		failures.append("Probe did not establish floor contact on the moving platform.")
	else:
		var starting_probe_x := probe.global_position.x
		for _step in range(12):
			platform.position.x += 4.0
			await physics_frame

		var carried_distance := probe.global_position.x - starting_probe_x
		if carried_distance < 24.0:
			failures.append(
				"Moving platform did not carry its grounded probe far enough (carried %.2f px)." %
				carried_distance
			)

	fixture.free()
	await process_frame


func _check_high_speed_collision() -> void:
	var fixture := Node2D.new()
	fixture.name = "HighSpeedCollisionTestFixture"
	root.add_child(fixture)

	var wall := StaticBody2D.new()
	wall.position = Vector2(100.0, 0.0)
	var wall_shape := CollisionShape2D.new()
	var wall_rectangle := RectangleShape2D.new()
	wall_rectangle.size = Vector2(4.0, 200.0)
	wall_shape.shape = wall_rectangle
	wall.add_child(wall_shape)
	fixture.add_child(wall)

	var probe := _create_physics_probe(fixture, Vector2.ZERO, Vector2(6000.0, 0.0))
	if probe == null:
		fixture.free()
		return

	for _frame_index in range(3):
		await physics_frame

	var wall_contact := bool(probe.get("observed_wall"))
	var probe_right := probe.global_position.x + PROBE_SIZE.x * 0.5
	if not wall_contact:
		failures.append("High-speed probe tunneled through the thin wall without registering contact.")
	if probe_right > 99.0:
		failures.append("High-speed probe penetrated the thin wall (right edge %.2f px)." % probe_right)

	fixture.free()
	await process_frame


func _create_physics_probe(
	fixture: Node2D,
	spawn_position: Vector2,
	commanded_velocity: Vector2
) -> CharacterBody2D:
	var probe_script := load("res://tests/physics_probe.gd") as Script
	if probe_script == null:
		failures.append("Physics probe script could not be loaded for an extended physics regression.")
		return null

	var probe := CharacterBody2D.new()
	probe.set_script(probe_script)
	probe.position = spawn_position
	probe.set("commanded_velocity", commanded_velocity)

	var probe_shape := CollisionShape2D.new()
	var probe_rectangle := RectangleShape2D.new()
	probe_rectangle.size = PROBE_SIZE
	probe_shape.shape = probe_rectangle
	probe.add_child(probe_shape)
	fixture.add_child(probe)
	return probe
