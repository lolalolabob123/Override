extends AnimatableBody3D

@export var controlling_switch: StaticBody3D

@export_group("Movement")
@export var movement_offset: Vector3 = Vector3(0, 5, 0)
@export var movement_speed: float = 5.0

@export_group("Collision Behaviour")
@export var collision_only_when_active: bool = false

@export_range(0.001, 0.1, 0.001)
var activation_tolerance: float = 0.01

var inactive_position: Vector3
var active_position: Vector3
var target_position: Vector3

var collision_shapes: Array[CollisionShape3D] = []
var collision_enabled: bool = true


func _ready() -> void:
	add_to_group("track_platforms")

	inactive_position = position
	active_position = inactive_position + movement_offset
	target_position = inactive_position

	# Collect the platform's collision shapes.
	for child in get_children():
		if child is CollisionShape3D:
			collision_shapes.append(child)

	if collision_only_when_active:
		set_platform_collision(false)

	if is_instance_valid(controlling_switch):
		controlling_switch.connect(
			"state_changed",
			_on_switch_state_changed
		)

		initialise_switch_state.call_deferred()


func initialise_switch_state() -> void:
	if not is_instance_valid(controlling_switch):
		return

	_on_switch_state_changed(
		controlling_switch.get("is_active") == true
	)

	teleport_platform(target_position)
	update_collision_state()


func _physics_process(delta: float) -> void:
	position = position.move_toward(
		target_position,
		movement_speed * delta
	)

	update_collision_state()


func _on_switch_state_changed(active: bool) -> void:
	target_position = (
		active_position if active
		else inactive_position
	)

	update_collision_state()


func update_collision_state() -> void:
	if not collision_only_when_active:
		return

	var targeting_active := (
		target_position.distance_to(active_position)
		<= activation_tolerance
	)

	var fully_deployed := (
		position.distance_to(active_position)
		<= activation_tolerance
	)

	set_platform_collision(
		targeting_active and fully_deployed
	)


func set_platform_collision(enabled: bool) -> void:
	if collision_enabled == enabled:
		return

	collision_enabled = enabled

	for shape in collision_shapes:
		if is_instance_valid(shape):
			shape.set_deferred(
				"disabled",
				not enabled
			)


func teleport_platform(new_position: Vector3) -> void:
	var previous_sync := sync_to_physics

	sync_to_physics = false

	position = new_position
	reset_physics_interpolation()

	sync_to_physics = previous_sync


func reset_platform() -> void:
	if is_instance_valid(controlling_switch):
		_on_switch_state_changed(
			controlling_switch.get("is_active") == true
		)
	else:
		target_position = inactive_position

	teleport_platform(target_position)
	update_collision_state()


func capture_state() -> Dictionary:
	return {
		"position": position,
		"target_position": target_position
	}


func restore_state(state: Dictionary) -> void:
	target_position = state["target_position"]

	teleport_platform(state["position"])
	update_collision_state()
