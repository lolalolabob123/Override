@tool
extends Node3D


@export_group("Building")

@export var building: MeshInstance3D


@export_group("Facade Module")

@export var facade_scene: PackedScene = preload(
	"res://scenes/components/industrial_facade.tscn"
):
	set(value):
		facade_scene = value
		request_rebuild()

@export_range(1.0, 50.0, 0.1)
var module_width: float = 8.0:
	set(value):
		module_width = value
		request_rebuild()

@export_range(1.0, 50.0, 0.1)
var module_height: float = 10.0:
	set(value):
		module_height = value
		request_rebuild()

@export_group("Wall Configuration")

@export var front_enabled: bool = true:
	set(value):
		front_enabled = value
		request_rebuild()

@export var back_enabled: bool = true:
	set(value):
		back_enabled = value
		request_rebuild()

@export var left_enabled: bool = true:
	set(value):
		left_enabled = value
		request_rebuild()

@export var right_enabled: bool = true:
	set(value):
		right_enabled = value
		request_rebuild()

@export_group("Module Exclusions")

@export var front_exclusions: Array[Vector2i] = []:
	set(value):
		front_exclusions = value
		request_rebuild()

@export var back_exclusions: Array[Vector2i] = []:
	set(value):
		back_exclusions = value
		request_rebuild()

@export var left_exclusions: Array[Vector2i] = []:
	set(value):
		left_exclusions = value
		request_rebuild()

@export var right_exclusions: Array[Vector2i] = []:
	set(value):
		right_exclusions = value
		request_rebuild()

@export_group("Placement")

@export_range(0.0, 20.0, 0.1)
var horizontal_margin: float = 0.0:
	set(value):
		horizontal_margin = value
		request_rebuild()

@export_range(0.0, 20.0, 0.1)
var vertical_margin: float = 0.0:
	set(value):
		vertical_margin = value
		request_rebuild()

@export_range(-0.5, 0.5, 0.01)
var surface_offset: float = -0.02:
	set(value):
		surface_offset = value
		request_rebuild()

@export_group("Rendering")

@export var use_multimesh: bool = true:
	set(value):
		use_multimesh = value
		request_rebuild()

@export_group("Generation")

@export var auto_generate: bool = true:
	set(value):
		auto_generate = value

		if auto_generate:
			request_rebuild()

@export_tool_button("Validate Setup")
var validate_setup_button: Callable:
	get:
		return validate_setup

@export_tool_button("Measure Building")
var measure_building_button: Callable:
	get:
		return measure_building

@export_tool_button("Preview Front Layout")
var preview_front_layout_button: Callable:
	get:
		return preview_front_layout

@export_tool_button("Generate Front Facade")
var generate_front_button: Callable:
	get:
		return generate_front_facade


@export_tool_button("Clear Facades")
var clear_facades_button: Callable:
	get:
		return clear_facades

@export_tool_button("Generate All Facades")
var generate_all_button: Callable:
	get:
		return generate_all_facades

@export_tool_button("Inspect Facade Meshes")
var inspect_facade_meshes_button: Callable:
	get:
		return inspect_facade_meshes

var rebuild_pending: bool = false

var last_building_state: Array = []

var building_check_timer: float = 0.0

const BUILDING_CHECK_INTERVAL: float = 0.2

func validate_setup() -> void:
	if not is_instance_valid(building):
		push_warning("FacadeGenerator: Building not assigned.")
		return

	if not building.mesh is BoxMesh:
		push_warning("FacadeGenerator: Building must use a BoxMesh.")
		return

	if facade_scene == null:
		push_warning("FacadeGenerator: Facade scene not assigned.")
		return

	print("FacadeGenerator: Setup validated successfully.")

func measure_building() -> void:
	if not is_instance_valid(building):
		push_warning("FacadeGenerator: Building not assigned.")
		return

	var box_mesh := building.mesh as BoxMesh

	if box_mesh == null:
		push_warning("FacadeGenerator: Building must use a BoxMesh.")
		return

	var size: Vector3 = box_mesh.size
	var half_size: Vector3 = size / 2.0

	print("--- Building Measurements ---")
	print("Building: ", building.name)
	print("Centre: ", building.global_position)
	print("Dimensions: ", size)

	print("Local left boundary: ", -half_size.x)
	print("Local right boundary: ", half_size.x)

	print("Local bottom boundary: ", -half_size.y)
	print("Local top boundary: ", half_size.y)

	print("Local front boundary: ", half_size.z)
	print("Local back boundary: ", -half_size.z)

	print("-----------------------------")

func calculate_wall_positions(
	wall_width: float,
	wall_height: float,
	exclusions: Variant = null
) -> Array[Vector2]:

	var positions: Array[Vector2] = []

	if module_width <= 0.0 or module_height <= 0.0:
		return positions

	var usable_width := wall_width - horizontal_margin * 2.0
	var usable_height := wall_height - vertical_margin * 2.0

	if usable_width <= 0.0 or usable_height <= 0.0:
		return positions

	var columns := floori(usable_width / module_width)
	var rows := floori(usable_height / module_height)

	var covered_width := columns * module_width
	var covered_height := rows * module_height

	var start_x := -covered_width / 2.0 + module_width / 2.0
	var start_y := -covered_height / 2.0

	for row in range(rows):
		for column in range(columns):

			var module_coordinate := Vector2i(column, row)

			if exclusions is Array:
				if exclusions.has(module_coordinate):
					continue

			var module_x := start_x + column * module_width
			var module_y := start_y + row * module_height

			positions.append(Vector2(module_x, module_y))

	return positions

func preview_front_layout() -> void:
	if not is_instance_valid(building):
		push_warning("FacadeGenerator: Building not assigned.")
		return

	var box_mesh := building.mesh as BoxMesh

	if box_mesh == null:
		push_warning("FacadeGenerator: Building must use a BoxMesh.")
		return

	var size: Vector3 = box_mesh.size

	var positions := calculate_wall_positions(
		size.x,
		size.y,
		front_exclusions
	)

	print("--- Front Facade Layout ---")
	print("Building: ", building.name)
	print("Total modules: ", positions.size())

	for i in range(positions.size()):
		var wall_position := positions[i]

		var local_position := Vector3(
			wall_position.x,
			wall_position.y,
			size.z / 2.0 + surface_offset
		)

		var world_position := building.to_global(
			local_position
		)

		print(
			"Module ", i + 1,
			" | Local: ", local_position,
			" | World: ", world_position
		)

	print("---------------------------")

func clear_facades() -> void:
	var container := get_node_or_null("GeneratedFacades")

	if container == null:
		return

	for child in container.get_children():
		container.remove_child(child)
		child.queue_free()

func generate_front_facade() -> void:
	generate_facades(false)


func generate_all_facades() -> void:
	generate_facades(true)

func generate_facades(all_sides: bool) -> void:
	if not is_instance_valid(building):
		push_warning("FacadeGenerator: Building not assigned.")
		return

	var box_mesh := building.mesh as BoxMesh

	if box_mesh == null:
		push_warning("FacadeGenerator: Building must use a BoxMesh.")
		return

	if facade_scene == null:
		push_warning("FacadeGenerator: Facade scene not assigned.")
		return

	var container := get_node_or_null(
		"GeneratedFacades"
	) as Node3D

	if container == null:
		return

	var size := box_mesh.size

	var local_transforms: Array[Transform3D] = []

		# Front wall
	if front_enabled or not all_sides:
		local_transforms.append_array(
			calculate_wall_transforms(
				size.x,
				size.y,
				Vector3(0, 0, size.z / 2.0),
				0.0,
				front_exclusions
			)
		)

	if all_sides:
		# Back wall
		if back_enabled:
			local_transforms.append_array(
				calculate_wall_transforms(
					size.x,
					size.y,
					Vector3(0, 0, -size.z / 2.0),
					180.0,
					back_exclusions
				)
			)

		# Left wall
		if left_enabled:
			local_transforms.append_array(
				calculate_wall_transforms(
					size.z,
					size.y,
					Vector3(-size.x / 2.0, 0, 0),
					-90.0,
					left_exclusions
				)
			)

		# Right wall
		if right_enabled:
			local_transforms.append_array(
				calculate_wall_transforms(
					size.z,
					size.y,
					Vector3(size.x / 2.0, 0, 0),
					90.0,
					right_exclusions
				)
			)

	var module_transforms: Array[Transform3D] = []

	var building_to_container := (
		container.global_transform.affine_inverse()
		* building.global_transform
	)

	for local_transform in local_transforms:
		module_transforms.append(
			building_to_container * local_transform
		)

	var mesh_data: Array[Dictionary] = []

	if use_multimesh:
		mesh_data = extract_facade_mesh_data()

		if mesh_data.is_empty():
			push_warning("FacadeGenerator: No facade meshes found.")
			return

	clear_facades()

	if use_multimesh:
		create_multimesh_batches(
			container,
			module_transforms,
			mesh_data
		)
	else:
		create_scene_instances(
			container,
			module_transforms
		)

	print_verbose("--- Facade Generation ---")
	print_verbose("Modules: ", module_transforms.size())
	print_verbose(
		"Rendering mode: ",
		"MultiMesh" if use_multimesh else "Scene Instances"
	)
	print_verbose("Generated nodes: ", container.get_child_count())
	print_verbose("-------------------------")

func calculate_wall_transforms(
	wall_width: float,
	wall_height: float,
	wall_centre: Vector3,
	rotation_degrees_y: float,
	exclusions: Variant = null
) -> Array[Transform3D]:

	var transforms: Array[Transform3D] = []

	var wall_positions := calculate_wall_positions(
		wall_width,
		wall_height,
		exclusions
	)

	var wall_basis := Basis(
		Vector3.UP,
		deg_to_rad(rotation_degrees_y)
	)

	for wall_position in wall_positions:

		var local_offset := Vector3(
			wall_position.x,
			wall_position.y,
			surface_offset
		)

		var module_position := (
			wall_centre + wall_basis * local_offset
		)

		transforms.append(
			Transform3D(wall_basis, module_position)
		)

	return transforms
func _ready() -> void:
	set_process(Engine.is_editor_hint())
	request_rebuild()

func request_rebuild() -> void:
	if not auto_generate:
		return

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

	if not auto_generate:
		return

	last_building_state = get_building_state()

	if last_building_state.is_empty():
		clear_facades()
		return

	generate_all_facades()

func snapshot_exclusions(exclusions: Variant) -> Array:
	if exclusions is Array:
		return exclusions.duplicate()

	return []

func get_building_state() -> Array:
	if not is_instance_valid(building):
		return []

	var box_mesh := building.mesh as BoxMesh

	if box_mesh == null:
		return []

	return [
		building.get_instance_id(),
		box_mesh.size,
		building.global_transform,
		global_transform,
		snapshot_exclusions(front_exclusions),
		snapshot_exclusions(back_exclusions),
		snapshot_exclusions(left_exclusions),
		snapshot_exclusions(right_exclusions)
	]
	
func _process(delta: float) -> void:
	if not Engine.is_editor_hint():
		return

	if not auto_generate:
		return

	building_check_timer += delta

	if building_check_timer < BUILDING_CHECK_INTERVAL:
		return

	building_check_timer = 0.0

	var current_state := get_building_state()

	if current_state == last_building_state:
		return
	
	print_verbose("FacadeGenerator: Building change detected.")

	last_building_state = current_state

	request_rebuild()

func collect_mesh_instances(
	node: Node,
	meshes: Array[MeshInstance3D]
) -> void:
	if node is MeshInstance3D:
		var mesh_instance := node as MeshInstance3D

		if mesh_instance.mesh != null:
			meshes.append(mesh_instance)

	for child in node.get_children():
		collect_mesh_instances(child, meshes)

func inspect_facade_meshes() -> void:
	var mesh_data := extract_facade_mesh_data()

	print("--- Facade Mesh Data ---")
	print("Total mesh components: ", mesh_data.size())

	for data in mesh_data:
		var mesh_transform: Transform3D = data["transform"]
		var materials: Array = data["materials"]

		print("Mesh: ", data["name"])
		print("  Position: ", mesh_transform.origin)
		print("  Rotation: ", mesh_transform.basis.get_euler())
		print("  Scale: ", mesh_transform.basis.get_scale())
		print("  Materials: ", materials.size())

	print("------------------------")

func get_relative_mesh_transform(
	mesh_instance: MeshInstance3D,
	facade_root: Node3D
) -> Transform3D:

	var relative_transform := Transform3D.IDENTITY
	var current: Node = mesh_instance

	while current != null and current != facade_root:
		if current is Node3D:
			relative_transform = (
				(current as Node3D).transform
				* relative_transform
			)

		current = current.get_parent()

	return relative_transform

func extract_facade_mesh_data() -> Array[Dictionary]:
	var mesh_data: Array[Dictionary] = []

	if facade_scene == null:
		return mesh_data

	var temporary_facade := (
		facade_scene.instantiate() as Node3D
	)

	if temporary_facade == null:
		return mesh_data

	var meshes: Array[MeshInstance3D] = []

	collect_mesh_instances(
		temporary_facade,
		meshes
	)

	for mesh_instance in meshes:
		var materials: Array[Material] = []

		for surface_index in range(
			mesh_instance.mesh.get_surface_count()
		):
			materials.append(
				mesh_instance.get_active_material(
					surface_index
				)
			)

		var data: Dictionary = {
			"name": str(mesh_instance.name),
			"mesh": mesh_instance.mesh,
			"transform": get_relative_mesh_transform(
				mesh_instance,
				temporary_facade
			),
			"materials": materials,
			"cast_shadow": mesh_instance.cast_shadow
		}

		mesh_data.append(data)

	temporary_facade.free()

	return mesh_data

func prepare_multimesh_mesh(data: Dictionary) -> Mesh:
	var source_mesh: Mesh = data["mesh"]
	var materials: Array = data["materials"]

	for i in range(source_mesh.get_surface_count()):
		if source_mesh.surface_get_material(i) != materials[i]:
			var unique_mesh := source_mesh.duplicate() as Mesh

			for j in range(unique_mesh.get_surface_count()):
				unique_mesh.surface_set_material(j, materials[j])

			return unique_mesh

	return source_mesh

func create_multimesh_batches(
	container: Node3D,
	module_transforms: Array[Transform3D],
	mesh_data: Array[Dictionary]
) -> void:

	if module_transforms.is_empty():
		return

	for data in mesh_data:
		var mesh := prepare_multimesh_mesh(data)

		var multimesh := MultiMesh.new()

		multimesh.transform_format = MultiMesh.TRANSFORM_3D
		multimesh.mesh = mesh
		multimesh.instance_count = module_transforms.size()

		var mesh_transform: Transform3D = data["transform"]

		for i in range(module_transforms.size()):
			var instance_transform := (
				module_transforms[i] * mesh_transform
			)

			multimesh.set_instance_transform(
				i,
				instance_transform
			)

		var batch := MultiMeshInstance3D.new()

		batch.name = "MultiMesh_" + str(data["name"])
		batch.multimesh = multimesh
		batch.cast_shadow = data["cast_shadow"]

		container.add_child(batch)

func generate_multimesh_front() -> void:
	if not is_instance_valid(building):
		push_warning("FacadeGenerator: Building not assigned.")
		return

	var box_mesh := building.mesh as BoxMesh

	if box_mesh == null:
		push_warning("FacadeGenerator: Building must use a BoxMesh.")
		return

	var container := get_node_or_null(
		"GeneratedFacades"
	) as Node3D

	if container == null:
		return

	var mesh_data := extract_facade_mesh_data()

	if mesh_data.is_empty():
		push_warning("FacadeGenerator: No facade meshes found.")
		return

	var size := box_mesh.size

	var positions := calculate_wall_positions(
		size.x,
		size.y,
		front_exclusions
	)

	var module_transforms: Array[Transform3D] = []

	var building_to_container := (
		container.global_transform.affine_inverse()
		* building.global_transform
	)

	for wall_position in positions:
		var local_position := Vector3(
			wall_position.x,
			wall_position.y,
			size.z / 2.0 + surface_offset
		)

		var local_transform := Transform3D(
			Basis.IDENTITY,
			local_position
		)

		module_transforms.append(
			building_to_container * local_transform
		)

	clear_facades()

	create_multimesh_batches(
		container,
		module_transforms,
		mesh_data
	)

	print_verbose("--- MultiMesh Generation ---")
	print_verbose("Facade modules: ", module_transforms.size())
	print_verbose("MultiMesh nodes: ", container.get_child_count())
	print_verbose(
		"Rendered mesh instances: ",
		module_transforms.size() * mesh_data.size()
	)
	print_verbose("----------------------------")

func create_scene_instances(
	container: Node3D,
	module_transforms: Array[Transform3D]
) -> void:

	for module_transform in module_transforms:
		var facade := facade_scene.instantiate() as Node3D

		container.add_child(facade)

		facade.transform = module_transform
