extends Node

@export_group("Export")
@export var export_on_start: bool = false
@export var output_path: String = ""

const MAP_GROUPS := {
	"circuit_map_main": Color("#7896AA"),
	"circuit_map_alternative": Color("#58C4FF"),
	"circuit_map_grapple": Color("#FFDA20")
}

func _ready() -> void:
	if not OS.has_feature("editor"):
		return

	if not export_on_start:
		return

	if output_path.is_empty():
		push_error("Circuit map output path is empty.")
		return

	await get_tree().create_timer(1.0).timeout

	export_circuit_map()

func export_circuit_map() -> void:
	if output_path.get_extension().to_lower() != "tscn":
		push_error("Circuit map output must be a .tscn file.")
		return
	
	print(
		"EXPORT SOURCE | ",
		get_tree().current_scene.scene_file_path
	)

	print(
		"EXPORT DESTINATION | ",
		ProjectSettings.globalize_path(output_path)
	)

	for i in range(1, 5):
		var group_name := "circuit_map_section_%02d" % i

		print(
			"EXPORT GROUP | ",
			group_name,
			" | Nodes: ",
			get_tree().get_nodes_in_group(group_name).size()
		)
	
	var model := Node3D.new()
	model.name = "CircuitMap"

	var count: int = 0

	for group_name in MAP_GROUPS:
		var map_material := StandardMaterial3D.new()

		map_material.albedo_color = MAP_GROUPS[group_name]
		map_material.roughness = 0.85

		for source in get_tree().get_nodes_in_group(group_name):
			var part := create_map_part(source)

			if part == null:
				push_warning(
					"Map geometry skipped: " + str(source.name)
				)
				continue

			part.name = source.name
			part.material_override = map_material

			part.set_meta(
				"source_groups",
				get_map_groups(source)
			)

			part.set_meta(
				"map_category",
				group_name
			)

			model.add_child(part, true)
			part.owner = model

			count += 1

	if count == 0:
		model.free()
		push_error("No circuit map geometry found.")
		return
		
	export_gate_markers(model)
	export_grapple_routes(model)

	var packed := PackedScene.new()
	var result := packed.pack(model)

	if result == OK:
		result = ResourceSaver.save(
			packed,
			output_path
		)

	if result == OK:
		print(
			"CIRCUIT MAP EXPORTED | ",
			count,
			" segments | ",
			output_path
		)
	else:
		push_error(
			"Circuit map export failed: " + str(result)
		)

	model.free()

func create_map_part(source: Node) -> MeshInstance3D:
	var part := MeshInstance3D.new()

	if source is CSGBox3D:
		var box_source := source as CSGBox3D

		var box := BoxMesh.new()
		box.size = box_source.size

		part.mesh = box
		part.transform = box_source.global_transform

	elif source is Path3D:
		var track_mesh := source.get_node_or_null(
			"TrackMesh"
		) as MeshInstance3D

		if track_mesh == null or track_mesh.mesh == null:
			part.free()
			return null

		var copied_mesh := track_mesh.mesh.duplicate() as Mesh

		for i in range(copied_mesh.get_surface_count()):
			copied_mesh.surface_set_material(i, null)

		part.mesh = copied_mesh
		part.transform = track_mesh.global_transform

	else:
		part.free()
		return null

	return part

func get_map_groups(source: Node) -> Array[StringName]:
	var groups: Array[StringName] = source.get_groups()

	var parent := source.get_parent()

	while parent != null:
		for group in parent.get_groups():
			if not groups.has(group):
				groups.append(group)

		parent = parent.get_parent()

	return groups

func export_gate_markers(model: Node3D) -> void:
	var count: int = 0

	for source in get_tree().get_nodes_in_group("circuit_map_gate"):
		if not source is Node3D:
			continue

		var marker := Marker3D.new()

		marker.name = source.name
		marker.transform = source.global_transform

		var gate_type: int = source.get("gate_type")
		var gate_index: int = 0

		if gate_type != 3:
			gate_index = source.get("checkpoint_index")

		marker.set_meta("gate_index", gate_index)

		model.add_child(marker, true)
		marker.owner = model

		count += 1

	print("CIRCUIT MAP GATES | ", count)

func export_grapple_routes(model: Node3D) -> void:
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.albedo_color = Color("#FFDA20")

	var dash_mesh := BoxMesh.new()
	dash_mesh.size = Vector3(0.9, 0.9, 1.0)
	dash_mesh.material = material

	var route_count: int = 0
	var connection_count: int = 0

	for source in get_tree().get_nodes_in_group(
		"circuit_map_grapple_route"
	):
		var route := source as CircuitMapGrappleRoute

		if route == null:
			continue

		var transforms: Array[Transform3D] = []

		for i in range(route.route_points.size() - 1):
			var a := route.route_points[i]
			var b := route.route_points[i + 1]

			if not is_instance_valid(a) or not is_instance_valid(b):
				push_warning(
					"Missing grapple route point: " + str(route.name)
				)
				continue

			var start := get_grapple_route_position(a)
			var end := get_grapple_route_position(b)

			if start.distance_to(end) < 0.1:
				continue

			append_grapple_dashes(transforms, start, end)
			connection_count += 1

		if transforms.is_empty():
			continue

		var multimesh := MultiMesh.new()
		multimesh.transform_format = MultiMesh.TRANSFORM_3D
		multimesh.mesh = dash_mesh
		multimesh.instance_count = transforms.size()

		for i in range(transforms.size()):
			multimesh.set_instance_transform(i, transforms[i])

		var part := MultiMeshInstance3D.new()
		part.name = route.name
		part.multimesh = multimesh

		part.set_meta(
			"map_category",
			"circuit_map_grapple_connection"
		)
		
		part.set_meta(
			"source_groups",
			route.get_groups()
		)

		model.add_child(part, true)
		part.owner = model

		route_count += 1

	print(
		"CIRCUIT MAP GRAPPLE ROUTES | ",
		route_count,
		" | Connections: ",
		connection_count
	)
	
func get_grapple_route_position(point: Node3D) -> Vector3:
	if point.is_in_group("circuit_map_grapple"):
		return point.global_position

	if point is CSGBox3D:
		var box := point as CSGBox3D

		return box.to_global(
			Vector3(0.0, box.size.y * 0.5 + 0.5, 0.0)
		)

	return point.global_position

func append_grapple_dashes(
	transforms: Array[Transform3D],
	start_point: Vector3,
	end_point: Vector3
) -> void:
	var difference := end_point - start_point
	var distance := difference.length()

	if distance < 0.1:
		return

	var direction := difference / distance
	var up := Vector3.UP

	if absf(direction.dot(up)) > 0.98:
		up = Vector3.RIGHT

	var offset: float = 0.0

	while offset < distance:
		var dash_length := minf(4.0, distance - offset)

		var basis := Basis.looking_at(direction, up)
		basis.z = basis.z * dash_length

		var midpoint := start_point + direction * (
			offset + dash_length * 0.5
		)

		transforms.append(
			Transform3D(basis, midpoint)
		)

		offset += 6.5
