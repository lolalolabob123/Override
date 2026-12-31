extends Node
signal performance_overlay_changed(mode: int)

const SAVE_PATH: String = "user://settings.cfg"

const DEFAULT_MOUSE_SENSITIVITY: float = 1.0
const DEFAULT_FOV: float = 90.0
const DEFAULT_INVERT_Y: bool = false
const DEFAULT_CAMERA_EFFECTS_STRENGTH: float = 1.0
const DEFAULT_MASTER_VOLUME: float = 1.0
const DEFAULT_SFX_VOLUME: float = 1.0
const DEFAULT_AMBIENCE_VOLUME: float = 1.0
const DEFAULT_FPS_LIMIT: int = 0
const FPS_LIMITS: Array[int] = [
	30, 60, 90, 120, 144, 165, 240, 0
]
const DEFAULT_VSYNC: bool = true
const DEFAULT_WINDOW_MODE: int = (
	DisplayServer.WINDOW_MODE_WINDOWED
)

const WINDOW_MODES: Array[int] = [
	DisplayServer.WINDOW_MODE_WINDOWED,
	DisplayServer.WINDOW_MODE_FULLSCREEN,
	DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN
]

const DEFAULT_WINDOW_RESOLUTION: Vector2i = Vector2i(1600, 900)

const WINDOW_RESOLUTIONS: Array[Vector2i] = [
	Vector2i(1280, 720),
	Vector2i(1600, 900),
	Vector2i(1680, 1050),
	Vector2i(1920, 1080),
	Vector2i(2560, 1440),
	Vector2i(3840, 2160)
]

const DEFAULT_RENDER_SCALE: int = 100
const RENDER_SCALES: Array[int] = [100, 85, 75, 67, 50]
const DEFAULT_PERFORMANCE_OVERLAY: int = 0

enum PerformanceOverlayMode {
	OFF,
	BASIC,
	DETAILED
}

const PERFORMANCE_OVERLAY_OPTIONS: Dictionary = {
	PerformanceOverlayMode.OFF: "Off",
	PerformanceOverlayMode.BASIC: "Basic",
	PerformanceOverlayMode.DETAILED: "Detailed"
}

# These are persistent menu IDs, independent of Godot's renderer enums.
enum AntiAliasingMode {
	OFF = 0,
	FXAA = 1,
	SMAA = 2,
	MSAA_2X = 3,
	MSAA_4X = 4,
	TAA = 5
}

# Preserve the project's existing MSAA 4x setting.
const DEFAULT_ANTI_ALIASING: int = AntiAliasingMode.MSAA_4X

const ANTI_ALIASING_OPTIONS: Dictionary[int, String] = {
	AntiAliasingMode.OFF: "Off",
	AntiAliasingMode.FXAA: "FXAA",
	AntiAliasingMode.SMAA: "SMAA",
	AntiAliasingMode.MSAA_2X: "MSAA 2×",
	AntiAliasingMode.MSAA_4X: "MSAA 4×",
	AntiAliasingMode.TAA: "TAA"
}

enum ShadowQualityLevel {
	LOW = 0,
	MEDIUM = 1,
	HIGH = 2,
	ULTRA = 3
}

# Medium matches Godot's typical existing 4096-pixel shadow atlases
# and low soft-shadow filtering.
const DEFAULT_SHADOW_QUALITY: int = ShadowQualityLevel.MEDIUM

const SHADOW_QUALITY_OPTIONS: Dictionary[int, String] = {
	ShadowQualityLevel.LOW: "Low",
	ShadowQualityLevel.MEDIUM: "Medium",
	ShadowQualityLevel.HIGH: "High",
	ShadowQualityLevel.ULTRA: "Ultra"
}

enum GraphicsPreset {
	CUSTOM = 0,
	LOW = 1,
	MEDIUM = 2,
	HIGH = 3,
	ULTRA = 4
}

const GRAPHICS_PRESET_OPTIONS: Dictionary[int, String] = {
	GraphicsPreset.CUSTOM: "Custom",
	GraphicsPreset.LOW: "Low",
	GraphicsPreset.MEDIUM: "Medium",
	GraphicsPreset.HIGH: "High",
	GraphicsPreset.ULTRA: "Ultra"
}

# Each preset stores (render-scale percentage, AA mode ID, shadow-quality ID).
# Presets are derived from these individual settings, not saved separately.
const GRAPHICS_PRESETS: Dictionary[int, Vector3i] = {
	GraphicsPreset.LOW: Vector3i(
		67, AntiAliasingMode.FXAA, ShadowQualityLevel.LOW
	),
	GraphicsPreset.MEDIUM: Vector3i(
		85, AntiAliasingMode.SMAA, ShadowQualityLevel.MEDIUM
	),
	GraphicsPreset.HIGH: Vector3i(
		100, AntiAliasingMode.MSAA_2X, ShadowQualityLevel.HIGH
	),
	GraphicsPreset.ULTRA: Vector3i(
		100, AntiAliasingMode.MSAA_4X, ShadowQualityLevel.ULTRA
	)
}

var mouse_sensitivity: float = DEFAULT_MOUSE_SENSITIVITY
var field_of_view: float = DEFAULT_FOV
var invert_y: bool = DEFAULT_INVERT_Y
var master_volume: float = DEFAULT_MASTER_VOLUME
var sfx_volume: float = DEFAULT_SFX_VOLUME
var fps_limit: int = DEFAULT_FPS_LIMIT
var vsync_enabled: bool = DEFAULT_VSYNC

var camera_effects_strength: float = (
	DEFAULT_CAMERA_EFFECTS_STRENGTH
)
var ambience_volume: float = (
	DEFAULT_AMBIENCE_VOLUME
)
var window_mode: int = DEFAULT_WINDOW_MODE
var window_resolution: Vector2i = DEFAULT_WINDOW_RESOLUTION
var render_scale: int = DEFAULT_RENDER_SCALE
var anti_aliasing: int = DEFAULT_ANTI_ALIASING
var shadow_quality: int = DEFAULT_SHADOW_QUALITY

var performance_overlay_mode: int = (
	DEFAULT_PERFORMANCE_OVERLAY
)

# The global shadow configuration and root viewport persist between scenes.
var _applied_shadow_quality: int = -1
var _applied_directional_atlas_size: int = -1

func _ready() -> void:
	load_settings()
	window_resolution = resolve_window_resolution(window_resolution)
	apply_audio_settings()
	apply_display_settings()

	print("SETTINGS LOADED | Sensitivity: ", mouse_sensitivity)


func load_settings() -> void:
	var config := ConfigFile.new()
	var error := config.load(SAVE_PATH)

	if error == ERR_FILE_NOT_FOUND:
		return

	if error != OK:
		push_warning("Unable to load settings.")
		return

	var value: Variant = config.get_value(
		"controls",
		"mouse_sensitivity",
		DEFAULT_MOUSE_SENSITIVITY
	)

	if typeof(value) == TYPE_FLOAT or typeof(value) == TYPE_INT:
		var sensitivity := float(value)

		if is_finite(sensitivity):
			mouse_sensitivity = clampf(
				sensitivity,
				0.25,
				3.0
			)

	var fov_value: Variant = config.get_value(
		"gameplay",
		"field_of_view",
		DEFAULT_FOV
	)

	if typeof(fov_value) == TYPE_FLOAT or typeof(fov_value) == TYPE_INT:
		var fov := float(fov_value)

		if is_finite(fov):
			field_of_view = clampf(fov, 70.0, 110.0)

	var effects_value: Variant = config.get_value(
	"gameplay",
	"camera_effects_strength",
	DEFAULT_CAMERA_EFFECTS_STRENGTH
)

	if typeof(effects_value) == TYPE_FLOAT or typeof(effects_value) == TYPE_INT:
		var strength := float(effects_value)

		if is_finite(strength):
			camera_effects_strength = clampf(
				strength,
				0.0,
				1.0
			)

	master_volume = load_volume(
		config,
		"master_volume",
		DEFAULT_MASTER_VOLUME
	)

	sfx_volume = load_volume(
		config,
		"sfx_volume",
		DEFAULT_SFX_VOLUME
	)

	ambience_volume = load_volume(
		config,
		"ambience_volume",
		DEFAULT_AMBIENCE_VOLUME
	)

	var invert_value: Variant = config.get_value(
		"controls",
		"invert_y",
		DEFAULT_INVERT_Y
	)

	if typeof(invert_value) == TYPE_BOOL:
		invert_y = invert_value

	var fps_value: Variant = config.get_value(
		"display",
		"fps_limit",
		DEFAULT_FPS_LIMIT
	)

	if typeof(fps_value) == TYPE_INT:
		if FPS_LIMITS.has(fps_value):
			fps_limit = int(fps_value)

	var vsync_value: Variant = config.get_value(
		"display",
		"vsync_enabled",
		DEFAULT_VSYNC
	)

	if typeof(vsync_value) == TYPE_BOOL:
		vsync_enabled = vsync_value

	var mode_value: Variant = config.get_value(
		"display",
		"window_mode",
		DEFAULT_WINDOW_MODE
	)

	if typeof(mode_value) == TYPE_INT:
		if WINDOW_MODES.has(mode_value):
			window_mode = int(mode_value)


	var resolution_value: Variant = config.get_value(
		"display",
		"window_resolution",
		DEFAULT_WINDOW_RESOLUTION
	)

	if typeof(resolution_value) == TYPE_VECTOR2I:
		window_resolution = resolution_value

	var scale_value: Variant = config.get_value(
		"display",
		"render_scale",
		DEFAULT_RENDER_SCALE
	)

	if typeof(scale_value) == TYPE_INT:
		if RENDER_SCALES.has(int(scale_value)):
			render_scale = int(scale_value)

	var aa_value: Variant = config.get_value(
		"display",
		"anti_aliasing",
		DEFAULT_ANTI_ALIASING
	)

	if typeof(aa_value) == TYPE_INT:
		if ANTI_ALIASING_OPTIONS.has(int(aa_value)):
			anti_aliasing = int(aa_value)

	var shadow_value: Variant = config.get_value(
		"display",
		"shadow_quality",
		DEFAULT_SHADOW_QUALITY
	)

	if typeof(shadow_value) == TYPE_INT:
		if SHADOW_QUALITY_OPTIONS.has(int(shadow_value)):
			shadow_quality = int(shadow_value)
	
	var overlay_value: Variant = config.get_value(
		"display",
		"performance_overlay_mode",
		DEFAULT_PERFORMANCE_OVERLAY
	)

	if typeof(overlay_value) == TYPE_INT:
		if PERFORMANCE_OVERLAY_OPTIONS.has(overlay_value):
			performance_overlay_mode = int(overlay_value)


func save_settings() -> Error:
	var config := ConfigFile.new()

	config.set_value(
		"controls",
		"mouse_sensitivity",
		mouse_sensitivity
	)

	config.set_value(
		"controls",
		"invert_y",
		invert_y
	)

	config.set_value(
		"gameplay",
		"field_of_view",
		field_of_view
	)

	config.set_value(
		"gameplay",
		"camera_effects_strength",
		camera_effects_strength
	)

	config.set_value(
		"audio",
		"master_volume",
		master_volume
	)

	config.set_value(
		"audio",
		"sfx_volume",
		sfx_volume
	)

	config.set_value(
		"audio",
		"ambience_volume",
		ambience_volume
	)

	config.set_value(
		"display",
		"fps_limit",
		fps_limit
	)

	config.set_value(
		"display",
		"vsync_enabled",
		vsync_enabled
	)

	config.set_value(
		"display",
		"window_mode",
		window_mode
	)

	config.set_value(
		"display",
		"window_resolution",
		window_resolution
	)

	config.set_value(
		"display",
		"render_scale",
		render_scale
	)

	config.set_value(
		"display",
		"anti_aliasing",
		anti_aliasing
	)

	config.set_value(
		"display",
		"shadow_quality",
		shadow_quality
	)
	
	config.set_value(
		"display",
		"performance_overlay_mode",
		performance_overlay_mode
	)

	return config.save(SAVE_PATH)

func apply_audio_settings() -> void:
	apply_bus_volume("Master", master_volume)
	apply_bus_volume("SFX", sfx_volume)
	apply_bus_volume("Ambience", ambience_volume)

func load_volume(
	config: ConfigFile,
	key: String,
	default_value: float
) -> float:
	var value: Variant = config.get_value(
		"audio",
		key,
		default_value
	)

	if typeof(value) == TYPE_FLOAT or typeof(value) == TYPE_INT:
		var volume := float(value)

		if is_finite(volume):
			return clampf(volume, 0.0, 1.0)

	return default_value

func apply_bus_volume(
	bus_name: StringName,
	volume: float
) -> void:
	var bus_index := AudioServer.get_bus_index(
		bus_name
	)

	if bus_index < 0:
		push_warning("Audio bus not found: " + str(bus_name))
		return

	AudioServer.set_bus_volume_db(
		bus_index,
		linear_to_db(maxf(volume, 0.0001))
	)

	AudioServer.set_bus_mute(
		bus_index,
		volume <= 0.0
	)

func apply_display_settings() -> void:
	apply_window_mode()
	apply_window_resolution()
	apply_render_scale()
	apply_anti_aliasing()
	apply_shadow_quality()

	Engine.max_fps = fps_limit

	DisplayServer.window_set_vsync_mode(
		DisplayServer.VSYNC_ENABLED
		if vsync_enabled
		else DisplayServer.VSYNC_DISABLED
	)

	print("FPS LIMIT | ", Engine.max_fps)
	print("VSYNC ENABLED | ", vsync_enabled)

func apply_window_mode() -> void:
	if DisplayServer.window_get_mode() == window_mode:
		return

	match window_mode:
		DisplayServer.WINDOW_MODE_WINDOWED:
			DisplayServer.window_set_mode(
				DisplayServer.WINDOW_MODE_WINDOWED
			)

		DisplayServer.WINDOW_MODE_FULLSCREEN:
			DisplayServer.window_set_mode(
				DisplayServer.WINDOW_MODE_FULLSCREEN
			)

		DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN:
			DisplayServer.window_set_mode(
				DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN
			)


# Windowed resolutions are client-area sizes, not the design viewport.
# Leave room for the Windows taskbar, title bar and window decorations.
func get_available_window_resolutions() -> Array[Vector2i]:
	var usable_rect := DisplayServer.screen_get_usable_rect(
		DisplayServer.window_get_current_screen()
	)

	return filter_window_resolutions(usable_rect.size)


func filter_window_resolutions(usable_size: Vector2i) -> Array[Vector2i]:
	var available: Array[Vector2i] = []

	if usable_size.x <= 0 or usable_size.y <= 0:
		available.append(DEFAULT_WINDOW_RESOLUTION)
		return available

	var max_size := Vector2i(
		maxi(usable_size.x - 32, 1),
		maxi(usable_size.y - 64, 1)
	)

	for resolution in WINDOW_RESOLUTIONS:
		if (
			resolution.x <= max_size.x
			and resolution.y <= max_size.y
		):
			available.append(resolution)

	if available.is_empty():
		for fallback in [
			Vector2i(960, 540),
			Vector2i(800, 450),
			Vector2i(640, 360)
		]:
			if fallback.x <= max_size.x and fallback.y <= max_size.y:
				available.append(fallback)
				break

	if available.is_empty():
		available.append(max_size)

	return available


func get_default_window_resolution() -> Vector2i:
	var available := get_available_window_resolutions()

	if available.has(DEFAULT_WINDOW_RESOLUTION):
		return DEFAULT_WINDOW_RESOLUTION

	return available.back()


func resolve_window_resolution(requested: Vector2i) -> Vector2i:
	var available := get_available_window_resolutions()

	if available.has(requested):
		return requested

	if available.has(DEFAULT_WINDOW_RESOLUTION):
		return DEFAULT_WINDOW_RESOLUTION

	return available.back()


func apply_window_resolution() -> void:
	if window_mode != DisplayServer.WINDOW_MODE_WINDOWED:
		return

	if DisplayServer.window_get_mode() != DisplayServer.WINDOW_MODE_WINDOWED:
		return

	window_resolution = resolve_window_resolution(window_resolution)

	if DisplayServer.window_get_size() == window_resolution:
		return

	var usable_rect := DisplayServer.screen_get_usable_rect(
		DisplayServer.window_get_current_screen()
	)

	# Headless or unsupported windowing environments have no usable screen.
	if usable_rect.size.x <= 0 or usable_rect.size.y <= 0:
		return

	DisplayServer.window_set_size(window_resolution)

	var centered_position := usable_rect.position + Vector2i(
		Vector2(usable_rect.size - window_resolution) * 0.5
	)

	DisplayServer.window_set_position(centered_position)

	print("WINDOW RESOLUTION | ", window_resolution)


# Change only the root viewport's 3D render buffer.
# Canvas/UI rendering and the window size remain independent.
func apply_render_scale() -> void:
	if not RENDER_SCALES.has(render_scale):
		render_scale = DEFAULT_RENDER_SCALE

	var scale_factor := float(render_scale) / 100.0
	get_tree().root.scaling_3d_scale = scale_factor

	print("RENDER SCALE | ", render_scale, "%")


# Apply exactly one type of 3D anti-aliasing at a time.
# Do not change 2D MSAA or the circuit-map SubViewport.
func apply_anti_aliasing() -> void:
	if not ANTI_ALIASING_OPTIONS.has(anti_aliasing):
		anti_aliasing = DEFAULT_ANTI_ALIASING

	var viewport: Viewport = get_tree().root

	var target_msaa: Viewport.MSAA = Viewport.MSAA_DISABLED
	var target_screen_aa: Viewport.ScreenSpaceAA = (
		Viewport.SCREEN_SPACE_AA_DISABLED
	)
	var target_taa: bool = false

	match anti_aliasing:
		AntiAliasingMode.FXAA:
			target_screen_aa = Viewport.SCREEN_SPACE_AA_FXAA

		AntiAliasingMode.SMAA:
			target_screen_aa = Viewport.SCREEN_SPACE_AA_SMAA

		AntiAliasingMode.MSAA_2X:
			target_msaa = Viewport.MSAA_2X

		AntiAliasingMode.MSAA_4X:
			target_msaa = Viewport.MSAA_4X

		AntiAliasingMode.TAA:
			target_taa = true

	# Avoid needless viewport reconfiguration when only another setting changes.
	if viewport.msaa_3d != target_msaa:
		viewport.msaa_3d = target_msaa

	if viewport.screen_space_aa != target_screen_aa:
		viewport.screen_space_aa = target_screen_aa

	if viewport.use_taa != target_taa:
		viewport.use_taa = target_taa

	print("ANTI-ALIASING | ", ANTI_ALIASING_OPTIONS[anti_aliasing])


# Tune the existing shadows without enabling shadow casting on any lights.
func apply_shadow_quality() -> void:
	if not SHADOW_QUALITY_OPTIONS.has(shadow_quality):
		shadow_quality = DEFAULT_SHADOW_QUALITY

	if _applied_shadow_quality == shadow_quality:
		return

	var atlas_size: int = 4096
	var filter_quality: RenderingServer.ShadowQuality = (
		RenderingServer.SHADOW_QUALITY_SOFT_LOW
	)

	match shadow_quality:
		ShadowQualityLevel.LOW:
			atlas_size = 2048
			filter_quality = RenderingServer.SHADOW_QUALITY_SOFT_VERY_LOW

		ShadowQualityLevel.MEDIUM:
			atlas_size = 4096
			filter_quality = RenderingServer.SHADOW_QUALITY_SOFT_LOW

		ShadowQualityLevel.HIGH:
			atlas_size = 4096
			filter_quality = RenderingServer.SHADOW_QUALITY_SOFT_MEDIUM

		ShadowQualityLevel.ULTRA:
			atlas_size = 8192
			filter_quality = RenderingServer.SHADOW_QUALITY_SOFT_HIGH

	# Preserve the project's existing directional shadow depth precision.
	if _applied_directional_atlas_size != atlas_size:
		var use_16_bits: bool = bool(
			ProjectSettings.get_setting(
				"rendering/lights_and_shadows/directional_shadow/16_bits",
				true
			)
		)

		RenderingServer.directional_shadow_atlas_set_size(
			atlas_size,
			use_16_bits
		)

		_applied_directional_atlas_size = atlas_size

	var viewport: Viewport = get_tree().root

	if viewport.positional_shadow_atlas_size != atlas_size:
		viewport.positional_shadow_atlas_size = atlas_size

	RenderingServer.directional_soft_shadow_filter_set_quality(
		filter_quality
	)

	RenderingServer.positional_soft_shadow_filter_set_quality(
		filter_quality
	)

	_applied_shadow_quality = shadow_quality

	print(
		"SHADOW QUALITY | ",
		SHADOW_QUALITY_OPTIONS[shadow_quality],
		" | Atlas: ",
		atlas_size
	)


func find_graphics_preset(
	scale_percent: int,
	aa_mode: int,
	shadow_level: int
) -> int:
	var current := Vector3i(scale_percent, aa_mode, shadow_level)

	for preset_id in GRAPHICS_PRESETS:
		if GRAPHICS_PRESETS[preset_id] == current:
			return preset_id

	return GraphicsPreset.CUSTOM

func cycle_performance_overlay() -> void:
	var previous_mode: int = performance_overlay_mode

	performance_overlay_mode = (
		(performance_overlay_mode + 1)
		% PERFORMANCE_OVERLAY_OPTIONS.size()
	)

	var error: Error = save_settings()

	if error != OK:
		performance_overlay_mode = previous_mode
		push_warning("Unable to save performance overlay mode.")
		return

	performance_overlay_changed.emit(
		performance_overlay_mode
	)
