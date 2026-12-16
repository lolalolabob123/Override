@tool
extends Node3D


# ==================================================
# CORNER REINFORCEMENT
# ==================================================

@export_group("Corner Reinforcement")

@export var corners_enabled: bool = true:
	set(value):
		corners_enabled = value
		request_rebuild()

@export_range(0.1, 10.0, 0.1) var corner_width: float = 2.4:
	set(value):
		corner_width = value
		request_rebuild()

@export var corner_material: Material = preload(
	"res://assets/materials/mat_exterior_trim.tres"
):
	set(value):
		corner_material = value
		request_rebuild()


# ==================================================
# ROOF REINFORCEMENT
# ==================================================

@export_group("Roof Reinforcement")

@export var roof_enabled: bool = true:
	set(value):
		roof_enabled = value
		request_rebuild()

@export_range(0.1, 10.0, 0.1) var roof_height: float = 1.5:
	set(value):
		roof_height = value
		request_rebuild()

@export_range(0.1, 10.0, 0.1) var roof_thickness: float = 2.0:
	set(value):
		roof_thickness = value
		request_rebuild()

@export_range(0.0, 5.0, 0.1) var roof_overhang: float = 1.2:
	set(value):
		roof_overhang = value
		request_rebuild()

@export var roof_material: Material = preload(
	"res://assets/materials/mat_exterior_trim.tres"
):
	set(value):
		roof_material = value
		request_rebuild()


# ==================================================
# HORIZONTAL REINFORCEMENT
# ==================================================

@export_group("Horizontal Reinforcement")

@export var bands_enabled: bool = false:
	set(value):
		bands_enabled = value
		request_rebuild()

@export_range(1, 10, 1) var band_count: int = 2:
	set(value):
		band_count = value
		request_rebuild()

@export_range(0.1, 5.0, 0.1) var band_height: float = 1.2:
	set(value):
		band_height = value
		request_rebuild()

@export_range(0.1, 5.0, 0.1) var band_thickness: float = 1.8:
	set(value):
		band_thickness = value
		request_rebuild()

@export_range(0.0, 5.0, 0.1) var band_overhang: float = 1.0:
	set(value):
		band_overhang = value
		request_rebuild()

@export var band_material: Material = preload(
	"res://assets/materials/mat_exterior_trim.tres"
):
	set(value):
		band_material = value
		request_rebuild()


# ==================================================
# FOUNDATION REINFORCEMENT
# ==================================================

@export_group("Foundation Reinforcement")

@export var foundation_enabled: bool = true:
	set(value):
		foundation_enabled = value
		request_rebuild()

@export_range(0.1, 10.0, 0.1) var foundation_height: float = 3.0:
	set(value):
		foundation_height = value
		request_rebuild()

@export_range(0.1, 10.0, 0.1) var foundation_thickness: float = 3.0:
	set(value):
		foundation_thickness = value
		request_rebuild()

@export_range(0.0, 5.0, 0.1) var foundation_overhang: float = 1.8:
	set(value):
		foundation_overhang = value
		request_rebuild()

@export var foundation_material: Material = preload(
	"res://assets/materials/mat_foundation_concrete.tres"
):
	set(value):
		foundation_material = value
		request_rebuild()


# ==================================================
# GENERATION SETTINGS
# ==================================================

@export_group("Generation")

@export var auto_generate: bool = true:
	set(value):
		auto_generate = value

		if auto_generate:
			request_rebuild()

@export_tool_button("Generate Reinforcement")
var generate_button = generate_reinforcement

@export_tool_button("Clear Reinforcement")
var clear_button = clear_reinforcement


# ==================================================
# INTERNAL STATE
# ==================================================

const BUILDING_CHECK_INTERVAL: float = 0.2

var rebuild_pending: bool = false
var last_building_state: Array = []
var building_check_timer: float = 0.0


# ==================================================
# INITIALISATION AND EDITOR MONITORING
# ==================================================

func _ready() -> void:
	set_process(Engine.is_editor_hint())

	generate_reinforcement.call_deferred()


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

	if current_state != last_building_state:
		last_building_state = current_state

		request_rebuild()


# ==================================================
# MAIN GENERATION
# ==================================================

func generate_reinforcement() -> void:
	if not is_inside_tree():
		return

	clear_reinforcement()

	last_building_state = get_building_state()

	var building := get_parent() as MeshInstance3D

	if building == null:
		return

	var box_mesh := building.mesh as BoxMesh

	if box_mesh == null:
		push_warning(
			"BuildingReinforcement requires a BoxMesh building."
		)
		return

	if not has_node("GeneratedReinforcement"):
		push_warning(
			"BuildingReinforcement requires a GeneratedReinforcement child."
		)
		return

	var building_size := box_mesh.size

	if building_size.x <= 0.0 or building_size.y <= 0.0 or building_size.z <= 0.0:
		push_warning("Building dimensions must be greater than zero.")
		return

	if corners_enabled:
		generate_corner_columns(building_size)

	if roof_enabled:
		generate_roof_border(building_size)

	if bands_enabled:
		generate_horizontal_bands(building_size)

	if foundation_enabled:
		generate_foundation_border(building_size)


# ==================================================
# CORNER COLUMN GENERATION
# ==================================================

func generate_corner_columns(building_size: Vector3) -> void:
	var half_width := building_size.x / 2.0
	var half_depth := building_size.z / 2.0

	var corner_positions: Array[Vector3] = [
		Vector3(-half_width, 0, half_depth),
		Vector3(half_width, 0, half_depth),
		Vector3(-half_width, 0, -half_depth),
		Vector3(half_width, 0, -half_depth)
	]

	# All four columns share the same mesh resource.
	var column_mesh := BoxMesh.new()

	column_mesh.size = Vector3(
		corner_width,
		building_size.y,
		corner_width
	)

	for i in range(corner_positions.size()):
		var column := MeshInstance3D.new()

		column.name = "CornerReinforcement%02d" % (i + 1)
		column.mesh = column_mesh
		column.material_override = corner_material

		$GeneratedReinforcement.add_child(column)

		column.position = corner_positions[i]


# ==================================================
# ROOF BORDER GENERATION
# ==================================================

func generate_roof_border(building_size: Vector3) -> void:
	var roof_y := (
		building_size.y / 2.0
		+ roof_height / 2.0
	)

	generate_perimeter(
		"RoofBorder",
		building_size,
		roof_y,
		roof_height,
		roof_thickness,
		roof_overhang,
		roof_material
	)


# ==================================================
# HORIZONTAL BAND GENERATION
# ==================================================

func generate_horizontal_bands(building_size: Vector3) -> void:
	var bottom_y := -building_size.y / 2.0
	var spacing := building_size.y / float(band_count + 1)

	for i in range(band_count):
		var band_y := bottom_y + spacing * float(i + 1)

		generate_perimeter(
			"StructuralBand%02d" % (i + 1),
			building_size,
			band_y,
			band_height,
			band_thickness,
			band_overhang,
			band_material
		)


# ==================================================
# FOUNDATION BORDER GENERATION
# ==================================================

func generate_foundation_border(building_size: Vector3) -> void:
	var foundation_y := (
		-building_size.y / 2.0
		+ foundation_height / 2.0
	)

	generate_perimeter(
		"FoundationBorder",
		building_size,
		foundation_y,
		foundation_height,
		foundation_thickness,
		foundation_overhang,
		foundation_material
	)


# ==================================================
# REUSABLE PERIMETER GENERATION
# ==================================================

func generate_perimeter(
	prefix: String,
	building_size: Vector3,
	centre_y: float,
	height: float,
	thickness: float,
	overhang: float,
	material: Material
) -> void:
	var outer_width := building_size.x + overhang * 2.0
	var outer_depth := building_size.z + overhang * 2.0

	# Prevent the perimeter thickness from exceeding
	# half of the smallest building dimension.
	var actual_thickness := minf(
		thickness,
		minf(outer_width, outer_depth) / 2.0
	)

	var side_x := outer_width / 2.0 - actual_thickness / 2.0
	var side_z := outer_depth / 2.0 - actual_thickness / 2.0

	var inner_depth := outer_depth - actual_thickness * 2.0

	# Front border (+Z).
	create_reinforcement_mesh(
		prefix + "Front",
		Vector3(outer_width, height, actual_thickness),
		Vector3(0, centre_y, side_z),
		material
	)

	# Back border (-Z).
	create_reinforcement_mesh(
		prefix + "Back",
		Vector3(outer_width, height, actual_thickness),
		Vector3(0, centre_y, -side_z),
		material
	)

	# Prevent zero-sized side meshes.
	if inner_depth <= 0.0:
		return

	# Left border (-X).
	create_reinforcement_mesh(
		prefix + "Left",
		Vector3(actual_thickness, height, inner_depth),
		Vector3(-side_x, centre_y, 0),
		material
	)

	# Right border (+X).
	create_reinforcement_mesh(
		prefix + "Right",
		Vector3(actual_thickness, height, inner_depth),
		Vector3(side_x, centre_y, 0),
		material
	)


# ==================================================
# REUSABLE MESH CREATION
# ==================================================

func create_reinforcement_mesh(
	mesh_name: String,
	mesh_size: Vector3,
	mesh_position: Vector3,
	mesh_material: Material
) -> void:
	var box_mesh := BoxMesh.new()
	box_mesh.size = mesh_size

	var mesh_instance := MeshInstance3D.new()

	mesh_instance.name = mesh_name
	mesh_instance.mesh = box_mesh
	mesh_instance.material_override = mesh_material

	$GeneratedReinforcement.add_child(mesh_instance)

	mesh_instance.position = mesh_position


# ==================================================
# CLEAR GENERATED GEOMETRY
# ==================================================

func clear_reinforcement() -> void:
	var container := get_node_or_null("GeneratedReinforcement")

	if container == null:
		return

	for child in container.get_children():
		container.remove_child(child)
		child.queue_free()


# ==================================================
# BUILDING STATE
# ==================================================

func get_building_state() -> Array:
	var building := get_parent() as MeshInstance3D

	if building == null:
		return []

	var box_mesh := building.mesh as BoxMesh

	if box_mesh == null:
		return []

	return [
		building.get_instance_id(),
		box_mesh.size
	]


# ==================================================
# DEFERRED REGENERATION
# ==================================================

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

	generate_reinforcement()
