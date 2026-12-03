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

@export_group("Edge Markings")

@export var show_edge_markings: bool = true:
	set(value):
		show_edge_markings = value
		request_rebuild()

@export_range(0.05, 1.0, 0.05)
var marking_width: float = 0.25:
	set(value):
		marking_width = value
		request_rebuild()

@export_range(0.0, 2.0, 0.05)
var marking_inset: float = 0.5:
	set(value):
		marking_inset = value
		request_rebuild()

@export_range(0.01, 0.2, 0.01)
var marking_offset: float = 0.03:
	set(value):
		marking_offset = value
		request_rebuild()

@export var marking_material: Material:
	set(value):
		marking_material = value
		request_rebuild()

@export_group("Chevrons")

@export var show_chevrons: bool = true:
	set(value):
		show_chevrons = value
		request_rebuild()

@export_range(2.0, 30.0, 0.5)
var chevron_spacing: float = 8.0:
	set(value):
		chevron_spacing = value
		request_rebuild()

@export_range(0.5, 10.0, 0.1)
var chevron_width: float = 3.0:
	set(value):
		chevron_width = value
		request_rebuild()

@export_range(0.5, 5.0, 0.1)
var chevron_length: float = 2.0:
	set(value):
		chevron_length = value
		request_rebuild()

@export_range(0.05, 1.0, 0.05)
var chevron_thickness: float = 0.35:
	set(value):
		chevron_thickness = value
		request_rebuild()

@export var reverse_direction: bool = false:
	set(value):
		reverse_direction = value
		request_rebuild()

@export var chevron_material: Material:
	set(value):
		chevron_material = value
		request_rebuild()

@export_group("Generation")

@export_tool_button("Create Test Curve")
var create_test_curve_button = create_test_curve

@export_tool_button("Rebuild Track")
var rebuild_track_button = generate_track

var rebuild_pending: bool = false

@export_tool_button("Create Transformation Approach")
var transformation_approach_button: Callable:
	get:
		return create_transformation_approach_curve

@onready var track_mesh: MeshInstance3D = $TrackMesh
@onready var track_collision: CollisionShape3D = (
	$TrackBody/CollisionShape3D
)
@onready var edge_markings: MeshInstance3D = (
	get_node_or_null("EdgeMarkings") as MeshInstance3D
)
@onready var chevrons: MeshInstance3D = (
	get_node_or_null("Chevrons") as MeshInstance3D
)

func _ready() -> void:
	if not curve_changed.is_connected(request_rebuild):
		curve_changed.connect(request_rebuild)

	request_rebuild()	


func generate_track() -> void:
	if not is_node_ready():
		return
	
	if not is_instance_valid(edge_markings):
		edge_markings = (
			get_node_or_null("EdgeMarkings") as MeshInstance3D
		)

	if not is_instance_valid(edge_markings):
		push_warning("TrackSegment: EdgeMarkings node is missing.")
		return

	if curve == null or curve.point_count < 2:
		track_mesh.mesh = null
		track_collision.shape = null
		edge_markings.mesh = null
		return
	
	if is_instance_valid(chevrons):
		chevrons.mesh = null

	var length := curve.get_baked_length()

	if length < 0.01:
		track_mesh.mesh = null
		track_collision.shape = null
		edge_markings.mesh = null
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
	
	generate_edge_markings(
	left_points,
	right_points
	)
	
	generate_chevrons()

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

func generate_edge_markings(
	left_points: PackedVector3Array,
	right_points: PackedVector3Array
) -> void:
	if not show_edge_markings:
		edge_markings.mesh = null
		return

	if left_points.size() < 2:
		edge_markings.mesh = null
		return

	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)

	var offset := Vector3.UP * marking_offset

	var safe_inset := clampf(
		marking_inset,
		0.0,
		track_width * 0.5 - 0.01
	)

	var safe_width := minf(
		marking_width,
		track_width * 0.5 - safe_inset
	)

	for i in range(left_points.size() - 1):
		var left_a := left_points[i]
		var right_a := right_points[i]

		var left_b := left_points[i + 1]
		var right_b := right_points[i + 1]

		var across_a := (right_a - left_a).normalized()
		var across_b := (right_b - left_b).normalized()

		# Left marking.
		var left_outer_a := (
			left_a + across_a * safe_inset + offset
		)

		var left_outer_b := (
			left_b + across_b * safe_inset + offset
		)

		var left_inner_a := (
			left_outer_a + across_a * safe_width
		)

		var left_inner_b := (
			left_outer_b + across_b * safe_width
		)

		add_quad(
			surface,
			left_outer_a,
			left_outer_b,
			left_inner_b,
			left_inner_a
		)

		# Right marking.
		var right_outer_a := (
			right_a - across_a * safe_inset + offset
		)

		var right_outer_b := (
			right_b - across_b * safe_inset + offset
		)

		var right_inner_a := (
			right_outer_a - across_a * safe_width
		)

		var right_inner_b := (
			right_outer_b - across_b * safe_width
		)

		add_quad(
			surface,
			right_inner_a,
			right_inner_b,
			right_outer_b,
			right_outer_a
		)

	surface.generate_normals()

	edge_markings.mesh = surface.commit()
	edge_markings.material_override = marking_material

func add_marking_strip(
	surface: SurfaceTool,
	start: Vector3,
	end: Vector3,
	width: float
) -> void:
	var direction := (end - start).normalized()

	if direction.length_squared() < 0.0001:
		return

	var sideways := direction.cross(
		Vector3.UP
	).normalized() * width * 0.5

	add_quad(
		surface,
		start - sideways,
		end - sideways,
		end + sideways,
		start + sideways
	)

func generate_chevrons() -> void:
	if not is_instance_valid(chevrons):
		chevrons = (
			get_node_or_null("Chevrons")
			as MeshInstance3D
		)

	if not is_instance_valid(chevrons):
		return

	if not show_chevrons:
		chevrons.mesh = null
		return

	if curve == null or curve.point_count < 2:
		chevrons.mesh = null
		return

	var length := curve.get_baked_length()

	if length < chevron_length + 2.0:
		chevrons.mesh = null
		return

	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)

	var safe_width := minf(
		chevron_width,
		track_width * 0.6
	)

	var half_length := chevron_length * 0.5

	var offset := Vector3.UP * (
		marking_offset + 0.01
	)

	var distance := maxf(
		chevron_spacing * 0.5,
		half_length + 0.5
	)

	while distance + half_length < length:
		var rear_distance := distance - half_length
		var front_distance := distance + half_length

		if reverse_direction:
			var temporary := rear_distance
			rear_distance = front_distance
			front_distance = temporary

		var rear := curve.sample_baked(rear_distance)
		var front := curve.sample_baked(front_distance)

		var forward := (front - rear).normalized()

		var right := forward.cross(
			Vector3.UP
		).normalized()

		if right.length_squared() > 0.0001:
			var left_tail := (
				rear - right * safe_width * 0.5
				+ offset
			)

			var right_tail := (
				rear + right * safe_width * 0.5
				+ offset
			)

			var tip := front + offset

			add_marking_strip(
				surface,
				left_tail,
				tip,
				chevron_thickness
			)

			add_marking_strip(
				surface,
				right_tail,
				tip,
				chevron_thickness
			)

		distance += chevron_spacing

	surface.generate_normals()

	chevrons.mesh = surface.commit()
	chevrons.material_override = chevron_material

func create_descent_approach_curve() -> void:
	var new_curve := Curve3D.new()

	new_curve.resource_local_to_scene = true

	new_curve.add_point(
		Vector3(0, 0, 0),
		Vector3.ZERO,
		Vector3(8, 0, 0)
	)

	new_curve.add_point(
		Vector3(22.784, 0, 0),
		Vector3(-7.595, 0, 0),
		Vector3(16.569, 0, 0)
	)

	new_curve.add_point(
		Vector3(52.784, 0, 30),
		Vector3(0, 0, -16.569),
		Vector3(0, 0, 1.3)
	)

	new_curve.add_point(
		Vector3(52.784, 0, 33.5),
		Vector3(0, 0, -1.167),
		Vector3.ZERO
	)

	curve = new_curve

	request_rebuild()

func create_descent_return_curve() -> void:
	var new_curve := Curve3D.new()
	new_curve.resource_local_to_scene = true

	var radius := 32.984
	var handle := radius * 0.55228475

	new_curve.add_point(
		Vector3.ZERO,
		Vector3.ZERO,
		Vector3(0, 0, handle)
	)

	new_curve.add_point(
		Vector3(-radius, 0, radius),
		Vector3(handle, 0, 0),
		Vector3(-0.1, 0, 0)
	)

	new_curve.add_point(
		Vector3(-radius - 0.2, 0, radius),
		Vector3(0.067, 0, 0),
		Vector3.ZERO
	)

	curve = new_curve

	request_rebuild()

func create_transformation_approach_curve() -> void:
	var new_curve := Curve3D.new()
	new_curve.resource_local_to_scene = true

	var radius := 37.32
	var handle := radius * 0.55228475

	new_curve.add_point(
		Vector3.ZERO,
		Vector3.ZERO,
		Vector3(-3.333, 0, 0)
	)

	new_curve.add_point(
		Vector3(-10, 0, 0),
		Vector3(3.333, 0, 0),
		Vector3(-handle, 0, 0)
	)

	new_curve.add_point(
		Vector3(-10 - radius, 0, radius),
		Vector3(0, 0, -handle),
		Vector3(0, 0, 5.0833)
	)

	new_curve.add_point(
		Vector3(-47.32, 0, 52.39),
		Vector3(0, 0, -5.0233),
		Vector3.ZERO
	)

	curve = new_curve

	request_rebuild()
