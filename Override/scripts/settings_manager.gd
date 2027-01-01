extends Node
signal performance_overlay_changed(mode: int)
signal hud_settings_changed
signal accessibility_settings_changed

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

# HUD defaults
const DEFAULT_SHOW_RACE_HUD: bool = true
const DEFAULT_SHOW_SPEED_HUD: bool = true
const DEFAULT_SHOW_CROSSHAIR: bool = true
const DEFAULT_SHOW_TUTORIALS: bool = true
const DEFAULT_SHOW_SPLIT_TIMES: bool = true
const DEFAULT_SHOW_INPUT_DISPLAY: bool = false

const DEFAULT_HUD_OPACITY: float = 1.0
const DEFAULT_HUD_SCALE: float = 1.0

const MIN_HUD_OPACITY: float = 0.20
const MAX_HUD_OPACITY: float = 1.00

const MIN_HUD_SCALE: float = 0.75
const MAX_HUD_SCALE: float = 1.25

enum SpeedUnit {
	KMH = 0,
	MPH = 1,
	MPS = 2
}

const DEFAULT_SPEED_UNIT: int = SpeedUnit.KMH

const SPEED_UNIT_OPTIONS: Dictionary = {
	SpeedUnit.KMH: "km/h",
	SpeedUnit.MPH: "mph",
	SpeedUnit.MPS: "m/s"
}

# Accessibility defaults
const DEFAULT_REDUCE_FLASHES: bool = false
const DEFAULT_REDUCE_MOTION: bool = false
const DEFAULT_HIGH_CONTRAST: bool = false

const DEFAULT_CROSSHAIR_SIZE: float = 1.0
const DEFAULT_TUTORIAL_DURATION: float = 1.0

const MIN_CROSSHAIR_SIZE: float = 0.5
const MAX_CROSSHAIR_SIZE: float = 2.0

const MIN_TUTORIAL_DURATION: float = 0.5
const MAX_TUTORIAL_DURATION: float = 3.0

enum CrosshairColour {
	WHITE = 0,
	GREEN = 1,
	CYAN = 2,
	YELLOW = 3,
	ORANGE = 4,
	PINK = 5,
	RED = 6,
	BLACK = 7
}

const DEFAULT_CROSSHAIR_COLOUR: int = CrosshairColour.WHITE

const CROSSHAIR_COLOUR_OPTIONS: Dictionary = {
	CrosshairColour.WHITE: "White",
	CrosshairColour.GREEN: "Green",
	CrosshairColour.CYAN: "Cyan",
	CrosshairColour.YELLOW: "Yellow",
	CrosshairColour.ORANGE: "Orange",
	CrosshairColour.PINK: "Pink",
	CrosshairColour.RED: "Red",
	CrosshairColour.BLACK: "Black"
}

const CROSSHAIR_COLOURS: Dictionary = {
	CrosshairColour.WHITE: Color("#FFFFFF"),
	CrosshairColour.GREEN: Color("#39E887"),
	CrosshairColour.CYAN: Color("#58C4FF"),
	CrosshairColour.YELLOW: Color("#FFDA20"),
	CrosshairColour.ORANGE: Color("#FF8C32"),
	CrosshairColour.PINK: Color("#FF65B5"),
	CrosshairColour.RED: Color("#FF4545"),
	CrosshairColour.BLACK: Color("#000000")
}

enum ActionInputMode {
	HOLD = 0,
	TOGGLE = 1
}

const DEFAULT_GRAPPLE_MODE: int = ActionInputMode.HOLD
const DEFAULT_SLIDE_MODE: int = ActionInputMode.HOLD

const ACTION_INPUT_MODE_OPTIONS: Dictionary = {
	ActionInputMode.HOLD: "Hold",
	ActionInputMode.TOGGLE: "Toggle"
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

# HUD settings
var show_race_hud: bool = DEFAULT_SHOW_RACE_HUD
var show_speed_hud: bool = DEFAULT_SHOW_SPEED_HUD
var show_crosshair: bool = DEFAULT_SHOW_CROSSHAIR
var show_tutorials: bool = DEFAULT_SHOW_TUTORIALS
var show_split_times: bool = DEFAULT_SHOW_SPLIT_TIMES
var show_input_display: bool = DEFAULT_SHOW_INPUT_DISPLAY

var speed_unit: int = DEFAULT_SPEED_UNIT
var hud_opacity: float = DEFAULT_HUD_OPACITY
var hud_scale: float = DEFAULT_HUD_SCALE

# Accessibility settings
var reduce_flashes: bool = DEFAULT_REDUCE_FLASHES
var reduce_motion: bool = DEFAULT_REDUCE_MOTION
var high_contrast: bool = DEFAULT_HIGH_CONTRAST

var crosshair_colour: int = DEFAULT_CROSSHAIR_COLOUR
var crosshair_size: float = DEFAULT_CROSSHAIR_SIZE

var grapple_mode: int = DEFAULT_GRAPPLE_MODE
var slide_mode: int = DEFAULT_SLIDE_MODE

var tutorial_duration: float = DEFAULT_TUTORIAL_DURATION

func _ready() -> void:
	load_settings()
	window_resolution = resolve_window_resolution(window_resolution)
	apply_audio_settings()
	apply_display_settings()

	print_verbose("SETTINGS LOADED | Sensitivity: ", mouse_sensitivity)


func load_settings() -> void:
	var config := ConfigFile.new()
	var error := config.load(SAVE_PATH)

	if error == ERR_FILE_NOT_FOUND:
		return

	if error != OK:
		push_warning("Unable to load settings.")
		return
	
	load_hud_settings(config)
	load_accessibility_settings(config)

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

	save_hud_settings(config)
	save_accessibility_settings(config)

	return ConfigStorage.save_safely(
		config,
		SAVE_PATH
	)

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

	print_verbose("FPS LIMIT | ", Engine.max_fps)
	print_verbose("VSYNC ENABLED | ", vsync_enabled)

func apply_window_mode() -> void:
	set_runtime_window_mode(window_mode)


func set_runtime_window_mode(mode: int) -> void:
	if DisplayServer.window_get_mode() == mode:
		return

	match mode:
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

	window_resolution = resolve_window_resolution(
		window_resolution
	)

	set_runtime_window_resolution(window_resolution)


func set_runtime_window_resolution(
	resolution: Vector2i
) -> void:
	if DisplayServer.window_get_mode() != (
		DisplayServer.WINDOW_MODE_WINDOWED
	):
		return

	if DisplayServer.window_get_size() == resolution:
		return

	var usable_rect := DisplayServer.screen_get_usable_rect(
		DisplayServer.window_get_current_screen()
	)

	if usable_rect.size.x <= 0 or usable_rect.size.y <= 0:
		return

	DisplayServer.window_set_size(resolution)

	var centered_position := usable_rect.position + Vector2i(
		Vector2(usable_rect.size - resolution) * 0.5
	)

	DisplayServer.window_set_position(centered_position)

	print_verbose("WINDOW RESOLUTION | ", resolution)
# Change only the root viewport's 3D render buffer.
# Canvas/UI rendering and the window size remain independent.
func apply_render_scale() -> void:
	if not RENDER_SCALES.has(render_scale):
		render_scale = DEFAULT_RENDER_SCALE

	var scale_factor := float(render_scale) / 100.0
	get_tree().root.scaling_3d_scale = scale_factor

	print_verbose("RENDER SCALE | ", render_scale, "%")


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

	print_verbose("ANTI-ALIASING | ", ANTI_ALIASING_OPTIONS[anti_aliasing])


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

	print_verbose(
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

func preview_display_settings(
	mode: int,
	resolution: Vector2i
) -> void:
	set_runtime_window_mode(mode)

	if mode == DisplayServer.WINDOW_MODE_WINDOWED:
		set_runtime_window_resolution(
			resolve_window_resolution(resolution)
		)

func load_hud_bool(
	config: ConfigFile,
	key: String,
	default_value: bool
) -> bool:
	var value: Variant = config.get_value(
		"hud",
		key,
		default_value
	)

	if typeof(value) == TYPE_BOOL:
		return value

	return default_value


func load_hud_float(
	config: ConfigFile,
	key: String,
	default_value: float,
	minimum: float,
	maximum: float
) -> float:
	var value: Variant = config.get_value(
		"hud",
		key,
		default_value
	)

	if typeof(value) == TYPE_FLOAT or typeof(value) == TYPE_INT:
		var number := float(value)

		if is_finite(number):
			return clampf(number, minimum, maximum)

	return default_value

func load_hud_settings(config: ConfigFile) -> void:
	show_race_hud = load_hud_bool(
		config,
		"show_race_hud",
		DEFAULT_SHOW_RACE_HUD
	)

	show_speed_hud = load_hud_bool(
		config,
		"show_speed_hud",
		DEFAULT_SHOW_SPEED_HUD
	)

	show_crosshair = load_hud_bool(
		config,
		"show_crosshair",
		DEFAULT_SHOW_CROSSHAIR
	)

	show_tutorials = load_hud_bool(
		config,
		"show_tutorials",
		DEFAULT_SHOW_TUTORIALS
	)

	show_split_times = load_hud_bool(
		config,
		"show_split_times",
		DEFAULT_SHOW_SPLIT_TIMES
	)

	show_input_display = load_hud_bool(
		config,
		"show_input_display",
		DEFAULT_SHOW_INPUT_DISPLAY
	)

	hud_opacity = load_hud_float(
		config,
		"hud_opacity",
		DEFAULT_HUD_OPACITY,
		MIN_HUD_OPACITY,
		MAX_HUD_OPACITY
	)

	hud_scale = load_hud_float(
		config,
		"hud_scale",
		DEFAULT_HUD_SCALE,
		MIN_HUD_SCALE,
		MAX_HUD_SCALE
	)

	var unit_value: Variant = config.get_value(
		"hud",
		"speed_unit",
		DEFAULT_SPEED_UNIT
	)

	speed_unit = DEFAULT_SPEED_UNIT

	if typeof(unit_value) == TYPE_INT:
		if SPEED_UNIT_OPTIONS.has(unit_value):
			speed_unit = int(unit_value)

func save_hud_settings(config: ConfigFile) -> void:
	config.set_value("hud", "show_race_hud", show_race_hud)
	config.set_value("hud", "show_speed_hud", show_speed_hud)
	config.set_value("hud", "show_crosshair", show_crosshair)
	config.set_value("hud", "show_tutorials", show_tutorials)
	config.set_value("hud", "show_split_times", show_split_times)
	config.set_value("hud", "show_input_display", show_input_display)

	config.set_value("hud", "speed_unit", speed_unit)
	config.set_value("hud", "hud_opacity", hud_opacity)
	config.set_value("hud", "hud_scale", hud_scale)

func convert_speed(metres_per_second: float) -> float:
	match speed_unit:
		SpeedUnit.KMH:
			return metres_per_second * 3.6

		SpeedUnit.MPH:
			return metres_per_second * 2.236936

		SpeedUnit.MPS:
			return metres_per_second

	return metres_per_second * 3.6


func get_speed_unit_label() -> String:
	return str(
		SPEED_UNIT_OPTIONS.get(speed_unit, "km/h")
	)

func load_accessibility_bool(
	config: ConfigFile,
	key: String,
	default_value: bool
) -> bool:
	var value: Variant = config.get_value(
		"accessibility",
		key,
		default_value
	)

	if typeof(value) == TYPE_BOOL:
		return value

	return default_value

func load_accessibility_float(
	config: ConfigFile,
	key: String,
	default_value: float,
	minimum: float,
	maximum: float
) -> float:
	var value: Variant = config.get_value(
		"accessibility",
		key,
		default_value
	)

	if typeof(value) == TYPE_FLOAT or typeof(value) == TYPE_INT:
		var number := float(value)

		if is_finite(number):
			return clampf(number, minimum, maximum)

	return default_value

func load_accessibility_option(
	config: ConfigFile,
	key: String,
	default_value: int,
	options: Dictionary
) -> int:
	var value: Variant = config.get_value(
		"accessibility",
		key,
		default_value
	)

	if typeof(value) == TYPE_INT:
		if options.has(value):
			return int(value)

	return default_value

func load_accessibility_settings(config: ConfigFile) -> void:
	reduce_flashes = load_accessibility_bool(
		config,
		"reduce_flashes",
		DEFAULT_REDUCE_FLASHES
	)

	reduce_motion = load_accessibility_bool(
		config,
		"reduce_motion",
		DEFAULT_REDUCE_MOTION
	)

	high_contrast = load_accessibility_bool(
		config,
		"high_contrast",
		DEFAULT_HIGH_CONTRAST
	)

	crosshair_colour = load_accessibility_option(
		config,
		"crosshair_colour",
		DEFAULT_CROSSHAIR_COLOUR,
		CROSSHAIR_COLOUR_OPTIONS
	)

	crosshair_size = load_accessibility_float(
		config,
		"crosshair_size",
		DEFAULT_CROSSHAIR_SIZE,
		MIN_CROSSHAIR_SIZE,
		MAX_CROSSHAIR_SIZE
	)

	grapple_mode = load_accessibility_option(
		config,
		"grapple_mode",
		DEFAULT_GRAPPLE_MODE,
		ACTION_INPUT_MODE_OPTIONS
	)

	slide_mode = load_accessibility_option(
		config,
		"slide_mode",
		DEFAULT_SLIDE_MODE,
		ACTION_INPUT_MODE_OPTIONS
	)

	tutorial_duration = load_accessibility_float(
		config,
		"tutorial_duration",
		DEFAULT_TUTORIAL_DURATION,
		MIN_TUTORIAL_DURATION,
		MAX_TUTORIAL_DURATION
	)

func save_accessibility_settings(config: ConfigFile) -> void:
	config.set_value(
		"accessibility",
		"reduce_flashes",
		reduce_flashes
	)

	config.set_value(
		"accessibility",
		"reduce_motion",
		reduce_motion
	)

	config.set_value(
		"accessibility",
		"high_contrast",
		high_contrast
	)

	config.set_value(
		"accessibility",
		"crosshair_colour",
		crosshair_colour
	)

	config.set_value(
		"accessibility",
		"crosshair_size",
		crosshair_size
	)

	config.set_value(
		"accessibility",
		"grapple_mode",
		grapple_mode
	)

	config.set_value(
		"accessibility",
		"slide_mode",
		slide_mode
	)

	config.set_value(
		"accessibility",
		"tutorial_duration",
		tutorial_duration
	)

func get_crosshair_colour() -> Color:
	return CROSSHAIR_COLOURS.get(
		crosshair_colour,
		Color.WHITE
	)


func get_adjusted_tutorial_duration(
	base_duration: float
) -> float:
	return base_duration * tutorial_duration


func get_effective_camera_strength() -> float:
	if reduce_motion:
		return 0.0

	return camera_effects_strength


func is_grapple_toggle() -> bool:
	return grapple_mode == ActionInputMode.TOGGLE


func is_slide_toggle() -> bool:
	return slide_mode == ActionInputMode.TOGGLE

func notify_hud_settings_changed() -> void:
	hud_settings_changed.emit()


func notify_accessibility_settings_changed() -> void:
	accessibility_settings_changed.emit()
