extends AnimatableBody3D

@export_group("Rotation")
@export var rotation_offset: Vector3 = Vector3(0, 90, 0)

@export_range(1.0, 180.0)
var rotation_speed: float = 30.0

@export var starts_active: bool = false

@export_group("Control")
@export var controlling_switch: Node

var is_active: bool = false

var inactive_rotation: Vector3
var active_rotation: Vector3
var target_rotation: Vector3


func _ready() -> void:
	add_to_group("track_platforms")

	inactive_rotation = rotation_degrees
	active_rotation = inactive_rotation + rotation_offset

	set_active(starts_active)

	if is_instance_valid(controlling_switch):
		controlling_switch.connect(
			"state_changed",
			_on_switch_state_changed
		)

	initialise_switch_state.call_deferred()


func initialise_switch_state() -> void:
	reset_platform()


func _physics_process(delta: float) -> void:
	rotation_degrees = rotation_degrees.move_toward(
		target_rotation,
		rotation_speed * delta
	)


func _on_switch_state_changed(active: bool) -> void:
	set_active(active)


func set_active(active: bool) -> void:
	is_active = active

	target_rotation = (
		active_rotation if is_active
		else inactive_rotation
	)


func toggle() -> void:
	set_active(not is_active)


func reset_platform() -> void:
	if is_instance_valid(controlling_switch):
		set_active(
			controlling_switch.get("is_active") == true
		)
	else:
		set_active(starts_active)

	apply_instant_rotation(target_rotation)


func capture_state() -> Dictionary:
	return {
		"is_active": is_active,
		"rotation": rotation_degrees,
		"target_rotation": target_rotation
	}


func restore_state(state: Dictionary) -> void:
	is_active = state["is_active"]
	target_rotation = state["target_rotation"]

	apply_instant_rotation(state["rotation"])


func apply_instant_rotation(
	new_rotation: Vector3
) -> void:
	var previous_sync := sync_to_physics

	sync_to_physics = false

	rotation_degrees = new_rotation
	reset_physics_interpolation()

	sync_to_physics = previous_sync
