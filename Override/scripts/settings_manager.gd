extends Node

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

func _ready() -> void:
	load_settings()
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
