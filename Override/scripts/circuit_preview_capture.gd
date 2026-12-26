extends Marker3D

@export_group("Capture")
@export var capture_on_start: bool = false
@export var output_path: String = ""

@export_group("Composition")
@export var camera_distance: float = 250.0
@export var camera_yaw: float = 45.0

const IMAGE_SIZE := Vector2i(1600, 400)
const CAMERA_FOV: float = 75.0
const CAMERA_ELEVATION: float = 25.0

func _ready() -> void:
	if not OS.has_feature("editor"):
		return

	if not capture_on_start:
		return

	if output_path.is_empty():
		push_error("Preview output path is empty.")
		return

	await get_tree().create_timer(1.0).timeout

	await capture_preview()


func capture_preview() -> void:
	if output_path.get_extension().to_lower() != "png":
		push_error("Preview output must be a .png file.")
		return
	
	var viewport := SubViewport.new()

	viewport.size = IMAGE_SIZE
	viewport.world_3d = get_world_3d()
	viewport.world_2d = World2D.new()
	viewport.msaa_3d = Viewport.MSAA_4X

	viewport.render_target_update_mode = (
		SubViewport.UPDATE_ALWAYS
	)

	add_child(viewport)

	var camera := Camera3D.new()

	camera.keep_aspect = Camera3D.KEEP_WIDTH
	camera.fov = CAMERA_FOV
	camera.far = 1500.0

	viewport.add_child(camera)
	
	var world_environment := get_world_3d().environment

	if world_environment != null:
		var preview_environment := (
			world_environment.duplicate() as Environment
		)

		preview_environment.fog_density *= 0.55

		preview_environment.adjustment_enabled = true
		preview_environment.adjustment_contrast = 1.15
		preview_environment.adjustment_saturation = 1.10

		camera.environment = preview_environment

	var yaw := deg_to_rad(camera_yaw)
	var elevation := deg_to_rad(CAMERA_ELEVATION)

	var direction := Vector3(
		sin(yaw) * cos(elevation),
		sin(elevation),
		cos(yaw) * cos(elevation)
	)

	camera.global_position = (
		global_position + direction * camera_distance
	)

	camera.look_at(global_position, Vector3.UP)
	camera.make_current()

	for i in range(4):
		await RenderingServer.frame_post_draw

	var image := viewport.get_texture().get_image()
	var result := image.save_png(output_path)

	if result == OK:
		print("PREVIEW CAPTURED | ", output_path)
	else:
		push_error("Preview capture failed: " + str(result))

	viewport.queue_free()
