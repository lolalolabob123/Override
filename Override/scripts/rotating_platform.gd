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


func _ready() -> void:
	inactive_rotation = rotation_degrees
	active_rotation = inactive_rotation + rotation_offset

	is_active = starts_active

	if is_active:
		rotation_degrees = active_rotation


func _physics_process(delta: float) -> void:
	if is_instance_valid(controlling_switch):
		is_active = controlling_switch.is_active

	var target_rotation: Vector3 = (
		active_rotation if is_active
		else inactive_rotation
	)

	rotation_degrees = rotation_degrees.move_toward(
		target_rotation,
		rotation_speed * delta
	)


func set_active(active: bool) -> void:
	is_active = active


func toggle() -> void:
	set_active(not is_active)
