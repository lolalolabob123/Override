extends SubViewportContainer

signal gate_selected(gate_index: int)

@export var map_scene: PackedScene

@export_group("Camera")
@export var default_yaw: float = 45.0
@export var default_elevation: float = 35.0
@export var framing_padding: float = 1.15

@export_group("Interaction")
@export var orbit_sensitivity: float = 0.25
@export var zoom_step: float = 1.15
@export var minimum_zoom: float = 0.30
@export var maximum_zoom: float = 2.0

@export_group("Appearance")
@export var alternative_surface_offset: float = 0.08

@onready var map_viewport: SubViewport = $Viewport
@onready var model_root: Node3D = $Viewport/World/ModelRoot
@onready var camera: Camera3D = $Viewport/World/Camera

var circuit_model: Node3D
var map_bounds: AABB

var orbit_yaw: float
var orbit_elevation: float

var zoom_multiplier: float = 1.0
var fitted_camera_size: float = 0.0
var gate_labels: Array[Label3D] = []

var selected_gate_index: int = -1
var section_materials: Dictionary = {}

var left_press_position: Vector2
var left_press_active: bool = false
var orbit_dragged: bool = false

const DRAG_THRESHOLD: float = 5.0

func _ready() -> void:
	setup_environment()

	map_viewport.size_changed.connect(fit_camera)

	if map_scene != null:
		load_map(map_scene)

func setup_environment() -> void:
	var environment := Environment.new()

	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color("#0F1922")

	environment.ambient_light_source = (
		Environment.AMBIENT_SOURCE_COLOR
	)

	environment.ambient_light_color = Color.WHITE
	environment.ambient_light_energy = 0.6

	camera.environment = environment


func calculate_bounds() -> bool:
	var has_bounds: bool = false

	for child in circuit_model.get_children():
		if not child is MeshInstance3D:
			continue

		var mesh_instance := child as MeshInstance3D

		var bounds := (
			mesh_instance.global_transform
			* mesh_instance.get_aabb()
		)

		if not has_bounds:
			map_bounds = bounds
			has_bounds = true
		else:
			map_bounds = map_bounds.merge(bounds)

	return has_bounds


func fit_camera() -> void:
	if not is_instance_valid(circuit_model):
		return
	
	if map_viewport.size.x < 2 or map_viewport.size.y < 2:
		return

	update_camera_pose()

	var center := map_bounds.get_center()

	var right := camera.global_transform.basis.x
	var up := camera.global_transform.basis.y

	var half_width: float = 0.0
	var half_height: float = 0.0

	for i in range(8):
		var point := map_bounds.get_endpoint(i) - center

		half_width = maxf(
			half_width,
			absf(point.dot(right))
		)

		half_height = maxf(
			half_height,
			absf(point.dot(up))
		)

	var aspect := (
		float(map_viewport.size.x)
		/ float(map_viewport.size.y)
	)

	fitted_camera_size = maxf(
		half_height * 2.0,
		half_width * 2.0 / aspect
	) * framing_padding

	update_zoom()

	camera.make_current()

func update_camera_pose() -> void:
	var center := map_bounds.get_center()

	var yaw := deg_to_rad(orbit_yaw)
	var elevation := deg_to_rad(orbit_elevation)

	var direction := Vector3(
		sin(yaw) * cos(elevation),
		sin(elevation),
		cos(yaw) * cos(elevation)
	)

	var distance := map_bounds.size.length() * 1.5

	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.keep_aspect = Camera3D.KEEP_HEIGHT

	camera.global_position = center + direction * distance
	camera.look_at(center, Vector3.UP)

	camera.far = distance * 3.0


func update_zoom() -> void:
	camera.size = fitted_camera_size * zoom_multiplier

	var pixel_scale := (
		camera.size
		/ maxf(float(map_viewport.size.y), 1.0)
	)

	for label in gate_labels:
		label.pixel_size = pixel_scale

func reset_view() -> void:
	orbit_yaw = default_yaw
	orbit_elevation = default_elevation

	zoom_multiplier = 1.0

	fit_camera()

func _gui_input(event: InputEvent) -> void:
	if fitted_camera_size <= 0.0:
		return

	if event is InputEventMouseMotion:
		if left_press_active and event.button_mask & MOUSE_BUTTON_MASK_LEFT:
			if event.position.distance_to(left_press_position) > DRAG_THRESHOLD:
				orbit_dragged = true

			if orbit_dragged:
				orbit_yaw -= event.relative.x * orbit_sensitivity

				orbit_elevation = clampf(
					orbit_elevation
					+ event.relative.y * orbit_sensitivity,
					10.0,
					85.0
				)

				update_camera_pose()

			accept_event()

	elif event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				left_press_position = event.position
				left_press_active = true
				orbit_dragged = false

			else:
				if left_press_active and not orbit_dragged:
					select_gate_at(event.position)

				left_press_active = false

			accept_event()
			return

		if not event.pressed:
			return


		match event.button_index:
			MOUSE_BUTTON_WHEEL_UP:
				zoom_multiplier /= zoom_step

			MOUSE_BUTTON_WHEEL_DOWN:
				zoom_multiplier *= zoom_step

			MOUSE_BUTTON_RIGHT:
				reset_view()
				accept_event()
				return

			_:
				return

		zoom_multiplier = clampf(
			zoom_multiplier,
			minimum_zoom,
			maximum_zoom
		)

		update_zoom()

		accept_event()

func create_gate_labels() -> void:
	for child in circuit_model.get_children():
		if not child.has_meta("gate_index"):
			continue

		var gate_index: int = child.get_meta("gate_index")

		var label := Label3D.new()

		label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		label.no_depth_test = true

		label.font_size = 18
		label.outline_size = 4
		label.outline_modulate = Color("#0F1922")

		if gate_index == 0:
			label.text = "START / FINISH"
			label.modulate = Color("#39E887")
		else:
			label.text = "CP %02d" % gate_index
			label.modulate = Color.WHITE

		child.add_child(label)

		label.position = Vector3(0.0, 7.0, 0.0)

		gate_labels.append(label)

func select_gate_at(mouse_position: Vector2) -> void:
	var viewport_position := (
		mouse_position
		* Vector2(map_viewport.size)
		/ size
	)

	var nearest_gate: int = -1
	var nearest_distance: float = INF

	for label in gate_labels:
		if camera.is_position_behind(label.global_position):
			continue

		var screen_position := camera.unproject_position(
			label.global_position
		)

		var distance := viewport_position.distance_to(
			screen_position
		)

		var gate_index: int = label.get_parent().get_meta(
			"gate_index"
		)

		var hit_radius: float = 40.0

		if gate_index == 0:
			hit_radius = 90.0

		if distance <= hit_radius and distance < nearest_distance:
			nearest_distance = distance
			nearest_gate = gate_index

	set_selected_gate(nearest_gate)

func set_selected_gate(gate_index: int) -> void:
	selected_gate_index = gate_index

	for label in gate_labels:
		var index: int = label.get_parent().get_meta(
			"gate_index"
		)

		if index == selected_gate_index:
			label.modulate = Color("#58C4FF")

		elif index == 0:
			label.modulate = Color("#39E887")

		else:
			label.modulate = Color.WHITE

	gate_selected.emit(selected_gate_index)

	print_verbose("SELECTED GATE | ", selected_gate_index)

func load_map(new_map: PackedScene) -> void:
	gate_labels.clear()
	section_materials.clear()

	if is_instance_valid(circuit_model):
		model_root.remove_child(circuit_model)
		circuit_model.queue_free()

	circuit_model = null

	map_scene = new_map

	selected_gate_index = -1
	fitted_camera_size = 0.0

	left_press_active = false
	orbit_dragged = false

	map_bounds = AABB()

	gate_selected.emit(-1)

	if map_scene == null:
		return

	var instance := map_scene.instantiate()

	if not instance is Node3D:
		instance.free()
		push_error("Invalid circuit map scene.")
		return

	circuit_model = instance as Node3D

	model_root.add_child(circuit_model)
	adjust_preview_geometry()

	if not calculate_bounds():
		model_root.remove_child(circuit_model)
		circuit_model.queue_free()
		circuit_model = null

		push_error("No circuit geometry found.")
		return

	create_gate_labels()

	reset_view()

	prepare_section_materials()

func adjust_preview_geometry() -> void:
	for child in circuit_model.get_children():
		if not child is MeshInstance3D:
			continue

		var category: String = child.get_meta(
			"map_category",
			""
		)

		if category == "circuit_map_alternative":
			child.position.y += alternative_surface_offset

func prepare_section_materials() -> void:
	section_materials.clear()

	for child in circuit_model.get_children():
		if not child.has_meta("map_category"):
			continue

		var geometry := child as GeometryInstance3D

		if geometry == null:
			continue

		var original: Material = geometry.material_override
		var base_material: Material = original

		if base_material == null:
			if geometry is MeshInstance3D:
				var mesh_instance := geometry as MeshInstance3D

				if mesh_instance.mesh != null:
					if mesh_instance.mesh.get_surface_count() > 0:
						base_material = mesh_instance.get_active_material(0)

			elif geometry is MultiMeshInstance3D:
				var multi_instance := geometry as MultiMeshInstance3D

				if multi_instance.multimesh != null:
					var mesh := multi_instance.multimesh.mesh

					if mesh != null and mesh.get_surface_count() > 0:
						base_material = mesh.surface_get_material(0)

		var standard := base_material as StandardMaterial3D

		if standard == null:
			continue

		var dimmed := standard.duplicate() as StandardMaterial3D

		dimmed.albedo_color = (
			dimmed.albedo_color.darkened(0.65)
		)

		section_materials[geometry] = {
			"original": original,
			"dimmed": dimmed
		}

func highlight_section(section_index: int) -> void:
	var group_name := StringName(
		"circuit_map_section_%02d" % section_index
	)

	var matching_parts: Array[GeometryInstance3D] = []

	if section_index > 0:
		for key in section_materials:
			var geometry := key as GeometryInstance3D

			var groups: Array = geometry.get_meta(
				"source_groups",
				[]
			)

			if groups.has(group_name):
				matching_parts.append(geometry)
			
			print_verbose(
				"SECTION | ", section_index,
				" | MATCHES: ", matching_parts.size()
			)

	for part in matching_parts:
		print_verbose("MATCHED PART | ", part.name)

	for key in section_materials:
		var geometry := key as GeometryInstance3D
		var materials: Dictionary = section_materials[key]

		if matching_parts.is_empty():
			geometry.material_override = materials["original"]

		elif matching_parts.has(geometry):
			geometry.material_override = materials["original"]

		else:
			geometry.material_override = materials["dimmed"]
