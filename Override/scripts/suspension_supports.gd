@tool
extends Node3D

@export var ceiling_height: float = 80.0
@export var support_width: float = 1.5
@export var support_depth: float = 2.0
@export var support_spacing: float = 0.65
@export var support_material: Material

@onready var left_support: MeshInstance3D = $LeftSupport
@onready var right_support: MeshInstance3D = $RightSupport


func _ready() -> void:
	left_support.mesh = BoxMesh.new()
	right_support.mesh = BoxMesh.new()

	update_supports()


func _process(_delta: float) -> void:
	update_supports()


func update_supports() -> void:
	var platform := get_parent() as CSGBox3D

	if not is_instance_valid(platform):
		return

	if not is_instance_valid(left_support):
		return

	if not is_instance_valid(right_support):
		return

	if not left_support.mesh is BoxMesh:
		left_support.mesh = BoxMesh.new()

	if not right_support.mesh is BoxMesh:
		right_support.mesh = BoxMesh.new()

	var platform_top := (
		platform.global_position.y
		+ platform.size.y / 2.0
	)

	var support_height := maxf(
		ceiling_height - platform_top,
		0.01
	)

	var support_x := (
		platform.size.x / 2.0
		* support_spacing
	)

	var support_y := (
		platform.size.y / 2.0
		+ support_height / 2.0
	)

	var mesh_size := Vector3(
		support_width,
		support_height,
		support_depth
	)

	var left_mesh := left_support.mesh as BoxMesh
	var right_mesh := right_support.mesh as BoxMesh

	left_mesh.size = mesh_size
	right_mesh.size = mesh_size

	left_support.position = Vector3(
		-support_x, support_y, 0
	)

	right_support.position = Vector3(
		support_x, support_y, 0
	)

	left_support.material_override = support_material
	right_support.material_override = support_material
