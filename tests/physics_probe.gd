extends CharacterBody2D

var commanded_velocity: Vector2 = Vector2.ZERO
var observed_floor := false
var observed_wall := false
var observed_ceiling := false
var observed_slope_floor := false
var observed_floor_normal := Vector2.ZERO
var physics_tick := 0
var first_floor_contact_tick := -1
var first_wall_contact_tick := -1
var first_ceiling_contact_tick := -1


func _physics_process(_delta: float) -> void:
	velocity = commanded_velocity
	move_and_slide()
	physics_tick += 1

	if first_floor_contact_tick < 0 and is_on_floor():
		first_floor_contact_tick = physics_tick
	if first_wall_contact_tick < 0 and is_on_wall():
		first_wall_contact_tick = physics_tick
	if first_ceiling_contact_tick < 0 and is_on_ceiling():
		first_ceiling_contact_tick = physics_tick
	if is_on_floor():
		observed_floor_normal = get_floor_normal()
		if absf(observed_floor_normal.x) >= 0.1 and observed_floor_normal.y < -0.1:
			observed_slope_floor = true

	observed_floor = observed_floor or is_on_floor()
	observed_wall = observed_wall or is_on_wall()
	observed_ceiling = observed_ceiling or is_on_ceiling()
