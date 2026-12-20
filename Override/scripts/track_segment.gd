@tool
extends Path3D

@export_group("Track Geometry")

@export_range(2.0, 40.0, 0.5)
var track_width: float = 12.0:
	set(value):
		track_width = value
		request_rebuild()

@export var use_variable_width: bool = false:
	set(value):
		use_variable_width = value
		request_rebuild()

@export var width_profile: Curve:
	set(value):
		if width_profile != null:
			if width_profile.changed.is_connected(request_rebuild):
				width_profile.changed.disconnect(request_rebuild)

		width_profile = value

		if width_profile != null:
			if not width_profile.changed.is_connected(request_rebuild):
				width_profile.changed.connect(request_rebuild)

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

@export_range(0.0, 50.0, 0.5)
var marking_start_clearance: float = 0.0:
	set(value):
		marking_start_clearance = value
		request_rebuild()

@export_range(0.0, 50.0, 0.5)
var marking_end_clearance: float = 0.0:
	set(value):
		marking_end_clearance = value
		request_rebuild()

@export var right_marking_gap: Vector2 = Vector2.ZERO:
	set(value):
		right_marking_gap = value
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

@export var track_enabled: bool = true:
	set(value):
		track_enabled = value
		request_rebuild()

@export_tool_button("Create Test Curve")
var create_test_curve_button: Callable:
	get:
		return create_test_curve

@export_tool_button("Rebuild Track")
var rebuild_track_button: Callable:
	get:
		return generate_track

var rebuild_pending: bool = false

@export_tool_button("Create Transformation Approach")
var transformation_approach_button: Callable:
	get:
		return create_transformation_approach_curve

@export_tool_button("Create Crossing Bypass")
var crossing_bypass_button: Callable:
	get:
		return create_crossing_bypass_curve

@export_tool_button("Create Processing Corner")
var processing_corner_button: Callable:
	get:
		return create_processing_corner_curve

@export_tool_button("Create Full Descent")
var full_descent_button: Callable:
	get:
		return create_full_descent_curve

@export_tool_button("Create Descent Technical")
var descent_technical_button: Callable:
	get:
		return create_descent_technical_curve

@export_tool_button("Create Processing Main")
var processing_main_button: Callable:
	get:
		return create_processing_main_curve

@export_tool_button("Create Final Ascent")
var final_ascent_button: Callable:
	get:
		return create_final_ascent_curve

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

	if not is_instance_valid(track_mesh):
		track_mesh = (
			get_node_or_null("TrackMesh")
			as MeshInstance3D
		)

	if not is_instance_valid(track_collision):
		track_collision = (
			get_node_or_null("TrackBody/CollisionShape3D")
			as CollisionShape3D
		)

	if not is_instance_valid(edge_markings):
		edge_markings = (
			get_node_or_null("EdgeMarkings")
			as MeshInstance3D
		)

	if not is_instance_valid(chevrons):
		chevrons = (
			get_node_or_null("Chevrons")
			as MeshInstance3D
		)

	if not is_instance_valid(track_mesh):
		push_warning("TrackSegment: TrackMesh is missing.")
		return

	if not is_instance_valid(track_collision):
		push_warning("TrackSegment: CollisionShape3D is missing.")
		return

	if not track_enabled:
		clear_generated_geometry()
		return

	if curve == null or curve.point_count < 2:
		clear_generated_geometry()
		return

	var length := curve.get_baked_length()

	if length < 0.01:
		clear_generated_geometry()
		return

	var segment_count := maxi(
		1,
		ceili(length / sample_spacing)
	)

	var left_points := PackedVector3Array()
	var right_points := PackedVector3Array()
	
	var previous_right := Vector3.RIGHT
	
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
		var right := forward.cross(Vector3.UP)

		if right.length_squared() < 0.0001:
			right = previous_right
		else:
			right = right.normalized()
			previous_right = right

		var progress := float(i) / float(segment_count)

		var current_width := get_track_width_at(progress)

		left_points.append(
			centre - right * current_width * 0.5
		)

		right_points.append(
			centre + right * current_width * 0.5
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
	test_curve.resource_local_to_scene = true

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
	if not is_instance_valid(edge_markings):
		return
	
	if not show_edge_markings:
		edge_markings.mesh = null
		return

	if left_points.size() < 2:
		edge_markings.mesh = null
		return

	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)

	var offset := Vector3.UP * marking_offset
	
	var length := curve.get_baked_length()

	var total_segments := left_points.size() - 1
	
	var generated_strips: bool = false

	for i in range(left_points.size() - 1):
		
		var distance_a := length * float(i) / float(total_segments)

		var distance_b := length * float(i + 1) / float(total_segments)

		if distance_a < marking_start_clearance:
			continue

		if distance_b > length - marking_end_clearance:
			continue
		
		var left_a := left_points[i]
		var right_a := right_points[i]

		var left_b := left_points[i + 1]
		var right_b := right_points[i + 1]

		var across_a := (right_a - left_a).normalized()
		var across_b := (right_b - left_b).normalized()
		
		var half_width_a := left_a.distance_to(right_a) * 0.5
		var half_width_b := left_b.distance_to(right_b) * 0.5

		var inset_a := clampf(
			marking_inset, 0.0, half_width_a - 0.01
		)

		var inset_b := clampf(
			marking_inset, 0.0, half_width_b - 0.01
		)

		var width_a := minf(
			marking_width, half_width_a - inset_a
		)

		var width_b := minf(
			marking_width, half_width_b - inset_b
		)

		# Left marking.
		var left_outer_a := left_a + across_a * inset_a + offset
		var left_outer_b := left_b + across_b * inset_b + offset

		var left_inner_a := left_outer_a + across_a * width_a
		var left_inner_b := left_outer_b + across_b * width_b
		add_quad(
			surface,
			left_outer_a,
			left_outer_b,
			left_inner_b,
			left_inner_a
		)

		# Right marking.
		var inside_right_gap := (
			right_marking_gap.y > right_marking_gap.x
			and distance_b > right_marking_gap.x
			and distance_a < right_marking_gap.y
		)

		if not inside_right_gap:
			var right_outer_a := right_a - across_a * inset_a + offset
			var right_outer_b := right_b - across_b * inset_b + offset

			var right_inner_a := right_outer_a - across_a * width_a
			var right_inner_b := right_outer_b - across_b * width_b

			add_quad(
				surface,
				right_inner_a,
				right_inner_b,
				right_outer_b,
				right_outer_a
			)
		
		generated_strips = true
	
	if not generated_strips:
		edge_markings.mesh = null
		return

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

	var half_length := chevron_length * 0.5

	var offset := Vector3.UP * (
		marking_offset + 0.01
	)

	var distance := maxf(
		chevron_spacing * 0.5,
		marking_start_clearance + half_length + 0.5
	)
	
	var generated_chevrons: bool = false

	while distance + half_length < length - marking_end_clearance:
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
		
		var local_width := get_track_width_at(
			rear_distance / length
		)

		var safe_width := minf(
			chevron_width,
			local_width * 0.6
		)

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
			
			generated_chevrons = true

		distance += chevron_spacing

	if not generated_chevrons:
		chevrons.mesh = null
		return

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

func create_crossing_bypass_curve() -> void:
	var new_curve := Curve3D.new()
	new_curve.resource_local_to_scene = true

	new_curve.add_point(
		Vector3.ZERO,
		Vector3.ZERO,
		Vector3(0, 0, 16)
	)

	new_curve.add_point(
		Vector3(48.284, 0, 35),
		Vector3(0, 0, -18),
		Vector3(0, 0, 10)
	)

	new_curve.add_point(
		Vector3(48.284, 0, 67.568),
		Vector3(0, 0, -10),
		Vector3(0, 0, 18)
	)

	new_curve.add_point(
		Vector3(0, 0, 102.568),
		Vector3(0, 0, -16),
		Vector3.ZERO
	)

	curve = new_curve

	request_rebuild()

func create_processing_corner_curve() -> void:
	var new_curve := Curve3D.new()
	new_curve.resource_local_to_scene = true

	var radius := 49.377
	var handle := radius * 0.55228475

	# Entrance.
	new_curve.add_point(
		Vector3.ZERO,
		Vector3.ZERO,
		Vector3(0, 0, -6.667)
	)

	# Beginning of the corner.
	new_curve.add_point(
		Vector3(0, 0, -20),
		Vector3(0, 0, 6.667),
		Vector3(0, 0, -handle)
	)

	# End of the corner.
	new_curve.add_point(
		Vector3(radius, 0, -20 - radius),
		Vector3(-handle, 0, 0),
		Vector3(10.608, 0, 0)
	)

	# Connection to ConvergencePlatform.
	new_curve.add_point(
		Vector3(81.2, 0, -69.377),
		Vector3(-10.608, 0, 0),
		Vector3.ZERO
	)

	curve = new_curve

	request_rebuild()

func create_full_descent_curve() -> void:
	var new_curve := Curve3D.new()
	new_curve.resource_local_to_scene = true

	# Entrance from Checkpoint01.
	new_curve.add_point(
		Vector3.ZERO,
		Vector3.ZERO,
		Vector3(7.595, 0, 0)
	)

	# Beginning of upper corner.
	new_curve.add_point(
		Vector3(22.784, 0, 0),
		Vector3(-7.595, 0, 0),
		Vector3(16.569, 0, 0)
	)

	# End of upper corner.
	new_curve.add_point(
		Vector3(52.784, 0, 30),
		Vector3(0, 0, -16.569),
		Vector3(0, 0, 8)
	)

	# Middle of descending slope.
	new_curve.add_point(
		Vector3(52.784, -6.818, 50),
		Vector3(0, 2.727, -7),
		Vector3(0, -2.727, 7)
	)

	# Bottom of descending slope.
	new_curve.add_point(
		Vector3(52.784, -13.636, 70),
		Vector3(0, 0, -8),
		Vector3(0, 0, 10.601)
	)

	# Beginning of lower return corner.
	new_curve.add_point(
		Vector3(52.784, -13.636, 101.803),
		Vector3(0, 0, -10.601),
		Vector3(0, 0, 18.216)
	)

	# End of lower return corner.
	new_curve.add_point(
		Vector3(19.8, -13.636, 134.787),
		Vector3(18.216, 0, 0),
		Vector3(-30.533, 0, 0)
	)

	# Exit towards transformation sector.
	new_curve.add_point(
		Vector3(-71.8, -13.636, 134.787),
		Vector3(30.533, 0, 0),
		Vector3.ZERO
	)

	curve = new_curve
	request_rebuild()

func create_descent_technical_curve() -> void:
	var new_curve := Curve3D.new()
	new_curve.resource_local_to_scene = true

	# Landing on the descending shortcut.
	new_curve.add_point(
		Vector3.ZERO,
		Vector3.ZERO,
		Vector3(0, -2.54, 15.1)
	)

	# Bottom of the initial descent.
	new_curve.add_point(
		Vector3(0, -7.63, 45.3),
		Vector3(0, 2.54, -15.1),
		Vector3(0, -1.3, 8)
	)

	# Curved transition.
	new_curve.add_point(
		Vector3(-14, -9.126, 73.5),
		Vector3(6, 0, -10),
		Vector3(-6, 0, 10)
	)

	# Merge onto the primary route.
	new_curve.add_point(
		Vector3(-36, -9.126, 99.11),
		Vector3(12, 0, 0),
		Vector3.ZERO
	)

	curve = new_curve
	request_rebuild()

func get_track_width_at(progress: float) -> float:
	if not use_variable_width:
		return track_width

	if width_profile == null:
		return track_width

	if width_profile.point_count == 0:
		return track_width

	var multiplier := width_profile.sample(
		clampf(progress, 0.0, 1.0)
	)

	return maxf(
		2.0,
		track_width * multiplier
	)

func create_processing_main_curve() -> void:
	var new_curve := Curve3D.new()
	new_curve.resource_local_to_scene = true

	var radius := 49.377
	var handle := radius * 0.55228475

	# Beginning of the lower landing area.
	new_curve.add_point(
		Vector3.ZERO,
		Vector3.ZERO,
		Vector3(0, 0, -13.333)
	)

	# End of the wide landing area.
	new_curve.add_point(
		Vector3(0, 0, -40),
		Vector3(0, 0, 13.333),
		Vector3(0, 0, -9.933)
	)

	# Beginning of the processing corner.
	new_curve.add_point(
		Vector3(0, 0, -69.8),
		Vector3(0, 0, 9.933),
		Vector3(0, 0, -handle)
	)

	# End of the processing corner.
	new_curve.add_point(
		Vector3(radius, 0, -119.177),
		Vector3(-handle, 0, 0),
		Vector3(10.608, 0, 0)
	)

	# Connection to ConvergencePlatform.
	new_curve.add_point(
		Vector3(81.2, 0, -119.177),
		Vector3(-10.608, 0, 0),
		Vector3.ZERO
	)

	curve = new_curve

	# Configure the width transition.
	var profile := Curve.new()
	profile.resource_local_to_scene = true
	profile.min_value = 0.25
	profile.max_value = 3.0

	profile.add_point(Vector2(0.0, 2.0))
	profile.add_point(Vector2(0.223, 2.0))
	profile.add_point(Vector2(0.389, 1.0))
	profile.add_point(Vector2(1.0, 1.0))

	width_profile = profile
	use_variable_width = true

	request_rebuild()

func create_final_ascent_curve() -> void:
	var new_curve := Curve3D.new()
	new_curve.resource_local_to_scene = true

	# Entrance from the transformation sector.
	new_curve.add_point(
		Vector3.ZERO,
		Vector3.ZERO,
		Vector3(0, 0, 10)
	)

	# Begin sweeping left and upwards.
	new_curve.add_point(
		Vector3(-30, 5, 30),
		Vector3(16.569, 0, 0),
		Vector3(-16.569, 0, 0)
	)

	# Complete the reversal of direction.
	new_curve.add_point(
		Vector3(-60, 12, 0),
		Vector3(0, -4, 16.569),
		Vector3(0, 4, -16.569)
	)

	# Continue climbing towards the launch tunnel.
	new_curve.add_point(
		Vector3(-60, 20, -45),
		Vector3(0, -3, 15),
		Vector3(0, 3, -15)
	)

	# Curve back towards the tunnel centre.
	new_curve.add_point(
		Vector3(-11.88, 24.636, -78.368),
		Vector3(0, 0, 16),
		Vector3(0, 0, -3.333)
	)

	# Connect to the rear of the launch tunnel.
	new_curve.add_point(
		Vector3(-11.88, 24.636, -88.368),
		Vector3(0, 0, 3.333),
		Vector3.ZERO
	)

	curve = new_curve
	request_rebuild()

func clear_generated_geometry() -> void:
	if is_instance_valid(track_mesh):
		track_mesh.mesh = null

	if is_instance_valid(track_collision):
		track_collision.shape = null

	if is_instance_valid(edge_markings):
		edge_markings.mesh = null

	if is_instance_valid(chevrons):
		chevrons.mesh = null
