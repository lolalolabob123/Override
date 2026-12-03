@tool
extends Path3D

@export_group("Track Geometry")

@export_range(2.0, 40.0, 0.5)
var track_width: float = 12.0:
	set(value):
		track_width = value
		request_rebuild()

@export_range(0.1, 10.0, 0.1)
var track_thickness: float = 2.0:
	set(value):
		track_thickness = value
		request_rebuild()

@export_range(0.1, 5.0, 0.1)
var sample_spacing: float = 0.5:
	set(value):
		sample_spacing = value
		request_rebuild()

@export var track_material: Material:
	set(value):
		track_material = value
		request_rebuild()

@export_group("Generation")

@export_tool_button("Create Test Curve")
var create_test_curve_button = create_test_curve

@export_tool_button("Rebuild Track")
var rebuild_track_button = generate_track

var rebuild_pending: bool = false

@onready var track_mesh: MeshInstance3D = $TrackMesh
@onready var track_collision: CollisionShape3D = (
	$TrackBody/CollisionShape3D
)


func _ready() -> void:
	if not curve_changed.is_connected(request_rebuild):
		curve_changed.connect(request_rebuild)

	request_rebuild()	


func generate_track() -> void:
	if not is_node_ready():
		return

	if curve == null or curve.point_count < 2:
		track_mesh.mesh = null
		track_collision.shape = null
		return

	var length := curve.get_baked_length()

	if length < 0.01:
		track_mesh.mesh = null
		track_collision.shape = null
		return

	var segment_count := maxi(
		1,
		ceili(length / sample_spacing)
	)

	var left_points := PackedVector3Array()
	var right_points := PackedVector3Array()

	# Sample the entire curve.
	for i in range(segment_count + 1):
		var distance := length * float(i) / float(segment_count)

		var centre := curve.sample_baked(distance)

		var before := curve.sample_baked(
			maxf(0.0, distance - 0.1)
		)

		var after := curve.sample_baked(
			minf(length, distance + 0.1)
		)

		var forward := (after - before).normalized()
		var right := forward.cross(Vector3.UP).normalized()

		left_points.append(
			centre - right * track_width * 0.5
		)

		right_points.append(
			centre + right * track_width * 0.5
		)

	# Construct the mesh.
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)

	var depth := Vector3.DOWN * track_thickness

	for i in range(segment_count):
		var left_a := left_points[i]
		var right_a := right_points[i]

		var left_b := left_points[i + 1]
		var right_b := right_points[i + 1]

		var bottom_left_a := left_a + depth
		var bottom_right_a := right_a + depth

		var bottom_left_b := left_b + depth
		var bottom_right_b := right_b + depth

		# Top surface.
		surface.set_smooth_group(0)

		add_quad(
			surface,
			left_a,
			left_b,
			right_b,
			right_a
		)

		# Bottom surface.
		surface.set_smooth_group(1)

		add_quad(
			surface,
			bottom_left_a,
			bottom_right_a,
			bottom_right_b,
			bottom_left_b
		)

		# Left wall.
		surface.set_smooth_group(2)

		add_quad(
			surface,
			left_a,
			bottom_left_a,
			bottom_left_b,
			left_b
		)

		# Right wall.
		surface.set_smooth_group(3)

		add_quad(
			surface,
			right_a,
			right_b,
			bottom_right_b,
			bottom_right_a
		)

	# Start cap.
	surface.set_smooth_group(4)

	add_quad(
		surface,
		left_points[0],
		right_points[0],
		right_points[0] + depth,
		left_points[0] + depth
	)

	# End cap.
	surface.set_smooth_group(5)

	add_quad(
		surface,
		left_points[-1],
		left_points[-1] + depth,
		right_points[-1] + depth,
		right_points[-1]
	)

	surface.generate_normals()

	var generated_mesh := surface.commit()

	track_mesh.mesh = generated_mesh
	track_mesh.material_override = track_material

	track_collision.shape = (
		generated_mesh.create_trimesh_shape()
	)

func create_test_curve() -> void:
	var test_curve := Curve3D.new()

	test_curve.add_point(
		Vector3(0, 0, 40),
		Vector3.ZERO,
		Vector3(0, 0, -13.333)
	)

	test_curve.add_point(
		Vector3(0, 0, 0),
		Vector3(0, 0, 13.333),
		Vector3(0, 0, -16.569)
	)

	test_curve.add_point(
		Vector3(30, 0, -30),
		Vector3(-16.569, 0, 0),
		Vector3(13.333, 0, 0)
	)

	test_curve.add_point(
		Vector3(70, 0, -30),
		Vector3(-13.333, 0, 0),
		Vector3.ZERO
	)

	curve = test_curve

	request_rebuild()

func add_quad(
	surface: SurfaceTool,
	a: Vector3,
	b: Vector3,
	c: Vector3,
	d: Vector3
) -> void:
	surface.add_vertex(a)
	surface.add_vertex(b)
	surface.add_vertex(c)

	surface.add_vertex(a)
	surface.add_vertex(c)
	surface.add_vertex(d)

func request_rebuild() -> void:
	if not is_node_ready():
		return

	if rebuild_pending:
		return

	rebuild_pending = true

	rebuild_deferred.call_deferred()


func rebuild_deferred() -> void:
	rebuild_pending = false

	if not is_inside_tree():
		return

	generate_track()
