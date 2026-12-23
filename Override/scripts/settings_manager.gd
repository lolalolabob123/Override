extends Node

const SAVE_PATH: String = "user://settings.cfg"

const DEFAULT_MOUSE_SENSITIVITY: float = 1.0
const DEFAULT_FOV: float = 90.0
const DEFAULT_INVERT_Y: bool = false

var mouse_sensitivity: float = DEFAULT_MOUSE_SENSITIVITY
var field_of_view: float = DEFAULT_FOV
var invert_y: bool = DEFAULT_INVERT_Y


func _ready() -> void:
	load_settings()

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


func save_settings() -> Error:
	var config := ConfigFile.new()

	config.set_value(
		"controls",
		"mouse_sensitivity",
		mouse_sensitivity
	)
	
	config.set_value(
		"gameplay",
		"field_of_view",
		field_of_view
	)

	return config.save(SAVE_PATH)
