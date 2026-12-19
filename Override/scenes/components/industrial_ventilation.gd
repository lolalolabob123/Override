extends Node3D

@export_group("Fan References")

@export var fan_01: MeshInstance3D
@export var fan_02: MeshInstance3D

@export var hub_01: Node3D
@export var hub_02: Node3D

@export_group("Animation")

@export var animation_enabled: bool = true

@export_range(-600.0, 600.0, 1.0)
var fan_01_rpm: float = 90.0

@export_range(-600.0, 600.0, 1.0)
var fan_02_rpm: float = 110.0


var fan_01_start: Transform3D
var fan_02_start: Transform3D

var fan_01_pivot: Vector3
var fan_02_pivot: Vector3

var fan_01_angle: float = 0.0
var fan_02_angle: float = 0.0


func _ready() -> void:
	if is_instance_valid(fan_01) and is_instance_valid(hub_01):
		fan_01_start = fan_01.transform
		fan_01_pivot = hub_01.position

	if is_instance_valid(fan_02) and is_instance_valid(hub_02):
		fan_02_start = fan_02.transform
		fan_02_pivot = hub_02.position


func _process(delta: float) -> void:
	if not animation_enabled:
		return

	if is_instance_valid(fan_01) and is_instance_valid(hub_01):
		fan_01_angle = fposmod(
			fan_01_angle + fan_01_rpm * TAU / 60.0 * delta,
			TAU
		)

		rotate_fan(
			fan_01,
			fan_01_start,
			fan_01_pivot,
			fan_01_angle
		)

	if is_instance_valid(fan_02) and is_instance_valid(hub_02):
		fan_02_angle = fposmod(
			fan_02_angle + fan_02_rpm * TAU / 60.0 * delta,
			TAU
		)

		rotate_fan(
			fan_02,
			fan_02_start,
			fan_02_pivot,
			fan_02_angle
		)


func rotate_fan(
	fan: MeshInstance3D,
	start_transform: Transform3D,
	pivot: Vector3,
	angle: float
) -> void:

	var rotation_basis := Basis(Vector3.UP, angle)

	var offset := start_transform.origin - pivot

	fan.transform = Transform3D(
		rotation_basis * start_transform.basis,
		pivot + rotation_basis * offset
	)
