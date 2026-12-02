@tool
extends Node3D

enum RouteDirection {
	Z_AXIS,
	X_AXIS
}

@export_group("Appearance")
@export var marking_material: Material
@export var marking_width: float = 0.25
@export var marking_thickness: float = 0.02
@export var edge_inset: float = 0.25
@export var surface_offset: float = 0.02

@export_group("Layout")
@export var route_direction: RouteDirection = RouteDirection.Z_AXIS

@export_group("Chevrons")
@export var show_chevrons: bool = true
@export var chevron_material: Material

@export_range(1.0, 50.0) var chevron_spacing: float = 15.0
@export_range(0.1, 10.0) var chevron_width: float = 2.0
@export_range(0.1, 10.0) var chevron_length: float = 1.5
@export_range(0.01, 1.0) var chevron_thickness: float = 0.25

@export var reverse_direction: bool = false

@onready var left_edge: MeshInstance3D = $LeftEdge
@onready var right_edge: MeshInstance3D = $RightEdge
@onready var chevrons: MeshInstance3D = (
	get_node_or_null("Chevrons") as MeshInstance3D
)

var previous_size: Vector3 = Vector3.ZERO
var previous_settings: Array = []


func _ready() -> void:
	left_edge.mesh = BoxMesh.new()
	right_edge.mesh = BoxMesh.new()

	left_edge.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	right_edge.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	
	if is_instance_valid(chevrons):
		chevrons.mesh = ImmediateMesh.new()

		chevrons.cast_shadow = (
			GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		)

	update_markings()


func _process(_delta: float) -> void:
	var platform_size := get_platform_size()

	if platform_size == Vector3.ZERO:
		return
		
	var settings: Array = [
		marking_material,
		marking_width,
		marking_thickness,
		edge_inset,
		surface_offset,
		route_direction,
		show_chevrons,
		chevron_material,
		chevron_spacing,
		chevron_width,
		chevron_length,
		chevron_thickness,
		reverse_direction
	]

	if (
		platform_size != previous_size
		or settings != previous_settings
	):
		update_markings()

	previous_size = platform_size
	previous_settings = settings


func update_markings() -> void:
	var platform_size := get_platform_size()

	if platform_size == Vector3.ZERO:
		return

	var left_mesh := left_edge.mesh as BoxMesh
	var right_mesh := right_edge.mesh as BoxMesh

	var surface_y := (
		platform_size.y / 2.0
		+ surface_offset
		+ marking_thickness / 2.0
	)

	if route_direction == RouteDirection.Z_AXIS:
		var edge_x := platform_size.x / 2.0 - edge_inset

		var mesh_size := Vector3(
			marking_width,
			marking_thickness,
			platform_size.z
		)

		left_mesh.size = mesh_size
		right_mesh.size = mesh_size

		left_edge.position = Vector3(
			-edge_x, surface_y, 0
		)

		right_edge.position = Vector3(
			edge_x, surface_y, 0
		)

	else:
		var edge_z := platform_size.z / 2.0 - edge_inset

		var mesh_size := Vector3(
			platform_size.x,
			marking_thickness,
			marking_width
		)

		left_mesh.size = mesh_size
		right_mesh.size = mesh_size

		left_edge.position = Vector3(
			0, surface_y, -edge_z
		)

		right_edge.position = Vector3(
			0, surface_y, edge_z
		)

	left_edge.material_override = marking_material
	right_edge.material_override = marking_material
	
	update_chevrons(platform_size)

func add_chevron_segment(
	mesh: ImmediateMesh,
	start: Vector3,
	end: Vector3,
	thickness: float
) -> void:
	var direction := (end - start).normalized()

	var side := direction.cross(Vector3.UP).normalized()
	side *= thickness / 2.0

	var a := start - side
	var b := start + side
	var c := end + side
	var d := end - side

	mesh.surface_add_vertex(a)
	mesh.surface_add_vertex(b)
	mesh.surface_add_vertex(c)

	mesh.surface_add_vertex(a)
	mesh.surface_add_vertex(c)
	mesh.surface_add_vertex(d)

func update_chevrons(platform_size: Vector3) -> void:
	if not is_instance_valid(chevrons):
		chevrons = get_node_or_null("Chevrons") as MeshInstance3D

	if not is_instance_valid(chevrons):
		return

	if not chevrons.mesh is ImmediateMesh:
		chevrons.mesh = ImmediateMesh.new()

	var mesh := chevrons.mesh as ImmediateMesh

	mesh.clear_surfaces()
	chevrons.visible = show_chevrons

	if not show_chevrons:
		return

	var route_length: float
	var route_width: float
	var forward: Vector3
	var across: Vector3

	if route_direction == RouteDirection.Z_AXIS:
		route_length = platform_size.z
		route_width = platform_size.x
		forward = Vector3.FORWARD
		across = Vector3.RIGHT
	else:
		route_length = platform_size.x
		route_width = platform_size.z
		forward = Vector3.RIGHT
		across = Vector3.BACK

	if reverse_direction:
		forward = -forward

	var surface_y := (
		platform_size.y / 2.0
		+ surface_offset
	)

	var width := minf(
		chevron_width,
		route_width * 0.8
	)

	var length := minf(
		chevron_length,
		route_length * 0.8
	)

	var count := maxi(
		1,
		int(route_length / chevron_spacing)
	)

	var actual_spacing := route_length / count

	mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLES)

	for i in range(count):
		var distance := (
			-route_length / 2.0
			+ actual_spacing * (i + 0.5)
		)

		var center := (
			forward * distance
			+ Vector3.UP * surface_y
		)

		var tip := center + forward * length / 2.0

		var left := (
			center
			- forward * length / 2.0
			- across * width / 2.0
		)

		var right := (
			center
			- forward * length / 2.0
			+ across * width / 2.0
		)

		add_chevron_segment(
			mesh, left, tip, chevron_thickness
		)

		add_chevron_segment(
			mesh, tip, right, chevron_thickness
		)

	mesh.surface_end()

	chevrons.material_override = chevron_material

func get_platform_size() -> Vector3:
	var platform := get_parent()

	if platform is CSGBox3D:
		return platform.size

	if platform is AnimatableBody3D:
		var platform_mesh := (
			platform.get_node_or_null("PlatformMesh")
			as MeshInstance3D
		)

		if not is_instance_valid(platform_mesh):
			return Vector3.ZERO

		if platform_mesh.mesh is BoxMesh:
			var box_mesh := platform_mesh.mesh as BoxMesh
			return box_mesh.size

	return Vector3.ZERO
