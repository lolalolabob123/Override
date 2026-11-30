extends AnimatableBody3D

@export var controlling_switch: StaticBody3D

@export_group("Movement")
@export var movement_offset: Vector3 = Vector3(0, 5, 0)
@export var movement_speed: float = 5.0

var inactive_position: Vector3
var active_position: Vector3
var target_position: Vector3


func _ready() -> void:
	add_to_group("track_platforms")
	inactive_position = position
	active_position = inactive_position + movement_offset

	target_position = inactive_position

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

	position = target_position


func _physics_process(delta: float) -> void:
	position = position.move_toward(
		target_position,
		movement_speed * delta
	)


func _on_switch_state_changed(active: bool) -> void:
	target_position = (
		active_position if active
		else inactive_position
	)

func reset_platform() -> void:
	if is_instance_valid(controlling_switch):
		_on_switch_state_changed(
			controlling_switch.get("is_active") == true
		)
	else:
		target_position = inactive_position

	var previous_sync := sync_to_physics
	sync_to_physics = false

	position = target_position
	reset_physics_interpolation()

	sync_to_physics = previous_sync

func capture_state() -> Dictionary:
	return {
		"position": position,
		"target_position": target_position
	}


func restore_state(state: Dictionary) -> void:
	target_position = state["target_position"]

	var previous_sync := sync_to_physics
	sync_to_physics = false

	position = state["position"]

	reset_physics_interpolation()

	sync_to_physics = previous_sync
