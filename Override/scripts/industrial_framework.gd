@tool
extends Node3D

var rebuild_pending: bool = false

@export_range(6.0, 100.0, 0.01)
var framework_height: float = 37.72:
	set(value):
		framework_height = value
		if is_inside_tree():
			request_rebuild()

@export_range(1, 6, 1)
var section_count: int = 3:
	set(value):
		section_count = value
		if is_inside_tree():
			request_rebuild()

@export_range(4.0, 20.0, 0.1)
var framework_width: float = 7.5:
	set(value):
		framework_width = value
		if is_inside_tree():
			request_rebuild()

@export var structural_material: Material = preload(
	"res://assets/materials/mat_structure_dark.tres"
):
	set(value):
		structural_material = value
		if is_inside_tree():
			request_rebuild()

@export_group("Structural Dimensions")

@export_range(1.0, 3.0, 0.1)
var column_thickness: float = 2.0:
	set(value):
		column_thickness = value
		if is_inside_tree():
			request_rebuild()


@export_range(0.4, 1.5, 0.05)
var crossbeam_height: float = 0.8:
	set(value):
		crossbeam_height = value
		if is_inside_tree():
			request_rebuild()

@export_range(0.3, 1.0, 0.05)
var brace_width: float = 0.65:
	set(value):
		brace_width = value
		if is_inside_tree():
			request_rebuild()

@export_group("Structural Features")

@export var show_cross_bracing: bool = true:
	set(value):
		show_cross_bracing = value
		if is_inside_tree():
			request_rebuild()

@export var show_mounting_plates: bool = true:
	set(value):
		show_mounting_plates = value
		if is_inside_tree():
			request_rebuild()

func _ready() -> void:
	request_rebuild()


func request_rebuild() -> void:
	if rebuild_pending:
		return

	rebuild_pending = true
	rebuild_framework.call_deferred()

func rebuild_framework() -> void:
	rebuild_pending = false

	var section_height: float = (
		framework_height / float(section_count)
	)
	
	var half_width: float = framework_width / 2.0

	var crossbeam_width: float = (
		framework_width - column_thickness + 0.7
	)

	var crossbeam_depth: float = column_thickness * 0.7

	var brace_span: float = (
		framework_width - column_thickness + 1.1
	)

	# Vertical columns
	update_box(
		$FrameworkColumnLeft,
		Vector3(
			column_thickness,
			framework_height,
			column_thickness
		),
		Vector3(-half_width, -framework_height / 2.0, 0)
	)

	update_box(
		$FrameworkColumnRight,
		Vector3(
			column_thickness,
			framework_height,
			column_thickness
	)	,
		Vector3(half_width, -framework_height / 2.0, 0)
	)

	# Hide existing reinforcement before rebuilding
	for child in get_children():
		var reinforcement := child as MeshInstance3D

		if reinforcement == null:
			continue

		var node_name: String = String(reinforcement.name)

		if (
			node_name.begins_with("FrameworkCrossbeam")
			or node_name.begins_with("FrameworkBrace")
		):
			reinforcement.hide()

	# Horizontal reinforcement
	for i in range(section_count - 1):
		var crossbeam: MeshInstance3D = get_reinforcement(
			"FrameworkCrossbeam%02d" % (i + 1),
			$FrameworkCrossbeam01
		)

		update_box(
			crossbeam,
			Vector3(
				crossbeam_width,
				crossbeam_height,
				crossbeam_depth
			),
			Vector3(0, -section_height * (i + 1), 0)
		)

	# Calculate diagonal reinforcement dimensions
	var brace_length: float = Vector2(
		brace_span, section_height
	).length()

	var brace_angle: float = rad_to_deg(
		atan2(brace_span, section_height)
	)

	# Generate diagonal reinforcement
	var brace_section_count: int = section_count if show_cross_bracing else 0
	
	for i in range(brace_section_count):
		var section_center: float = (
			-section_height * (i + 0.5)
		)

		var brace_a: MeshInstance3D = get_reinforcement(
			"FrameworkBrace%02dA" % (i + 1),
			$FrameworkBrace01A
		)

		var brace_b: MeshInstance3D = get_reinforcement(
			"FrameworkBrace%02dB" % (i + 1),
			$FrameworkBrace01B
		)

		update_box(
			brace_a,
			Vector3(brace_width, brace_length, 0.55),
			Vector3(0, section_center, 0.35),
			-brace_angle
		)

		update_box(
			brace_b,
			Vector3(brace_width, brace_length, 0.55),
			Vector3(0, section_center, -0.35),
			brace_angle
		)

	# Foundation mounting plates
	$FrameworkBaseLeft.position = Vector3(
		-half_width,
		-framework_height + 0.3,
		0
	)

	$FrameworkBaseRight.position = Vector3(
		half_width,
		-framework_height + 0.3,
		0
	)

	$FrameworkBaseLeft.visible = show_mounting_plates
	$FrameworkBaseRight.visible = show_mounting_plates
	
	update_materials()

func update_box(
	mesh_instance: MeshInstance3D,
	size: Vector3,
	center: Vector3,
	angle: float = 0.0
) -> void:
	var box: BoxMesh = BoxMesh.new()
	box.size = size

	mesh_instance.mesh = box
	mesh_instance.position = center
	mesh_instance.rotation_degrees = Vector3(0, 0, angle)

func get_reinforcement(
	node_name: String,
	template: MeshInstance3D
) -> MeshInstance3D:
	var mesh_instance := get_node_or_null(
		NodePath(node_name)
	) as MeshInstance3D

	if mesh_instance == null:
		mesh_instance = MeshInstance3D.new()
		mesh_instance.name = node_name
		mesh_instance.material_override = template.material_override
		mesh_instance.cast_shadow = template.cast_shadow

		add_child(mesh_instance)

	mesh_instance.show()

	return mesh_instance

func update_materials() -> void:
	var material_to_use: Material = structural_material

	if material_to_use == null:
		material_to_use = preload(
			"res://assets/materials/mat_structure_dark.tres"
		)

	for child in get_children():
		var mesh_instance := child as MeshInstance3D

		if mesh_instance == null:
			continue

		mesh_instance.material_override = material_to_use
