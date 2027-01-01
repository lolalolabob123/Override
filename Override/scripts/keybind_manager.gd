extends Node

signal bindings_changed

const SAVE_PATH: String = "user://keybindings.cfg"

const ACTIONS: Dictionary = {
	"move_forward": "Move forward",
	"move_backward": "Move backward",
	"move_left": "Move left",
	"move_right": "Move right",
	"jump": "Jump",
	"slide": "Slide / Dive",
	"fire": "Pulse",
	"grapple": "Grapple",
	"restart_race": "Restart race",
	"restart_checkpoint": "Restart checkpoint",
	"leaderboard": "Leaderboard",
	"toggle_performance_overlay": "Performance overlay"
}

var default_bindings: Dictionary = {}
var active_bindings: Dictionary = {}

var is_rebinding: bool = false


func _ready() -> void:
	capture_default_bindings()

	active_bindings = default_bindings.duplicate(true)

	load_bindings()

	apply_bindings()


func capture_default_bindings() -> void:
	default_bindings.clear()

	for action in ACTIONS:
		if not InputMap.has_action(action):
			push_warning(
				"Missing input action: " + str(action)
			)
			continue

		var events := InputMap.action_get_events(action)

		for event in events:
			if (
				event is InputEventKey
				or event is InputEventMouseButton
			):
				default_bindings[action] = event.duplicate()
				break


func get_binding(action: StringName) -> InputEvent:
	return active_bindings.get(String(action), null)


func get_default_binding(action: StringName) -> InputEvent:
	return default_bindings.get(String(action), null)


func get_bindings() -> Dictionary:
	return active_bindings.duplicate(true)


func get_defaults() -> Dictionary:
	return default_bindings.duplicate(true)


func apply_bindings() -> void:
	for action in active_bindings:
		if not InputMap.has_action(action):
			continue

		var events := InputMap.action_get_events(action)

		for event in events:
			if (
				event is InputEventKey
				or event is InputEventMouseButton
			):
				InputMap.action_erase_event(action, event)

		var binding: InputEvent = active_bindings[action]

		if binding != null:
			InputMap.action_add_event(
				action,
				binding.duplicate()
			)


func get_key_code(event: InputEventKey) -> Key:
	if event.physical_keycode != KEY_NONE:
		return event.physical_keycode

	return event.keycode


func events_match(
	first: InputEvent,
	second: InputEvent
) -> bool:
	if first == null or second == null:
		return false

	if first is InputEventKey and second is InputEventKey:
		return get_key_code(first) == get_key_code(second)

	if (
		first is InputEventMouseButton
		and second is InputEventMouseButton
	):
		return first.button_index == second.button_index

	return false


func find_conflict(
	action: StringName,
	event: InputEvent,
	bindings: Dictionary
) -> String:
	for other_action in bindings:
		if String(other_action) == String(action):
			continue

		if events_match(event, bindings[other_action]):
			return String(other_action)

	return ""


func is_valid_binding(event: InputEvent) -> bool:
	if event is InputEventKey:
		var code: Key = get_key_code(event)

		return code != KEY_NONE and code != KEY_ESCAPE

	if event is InputEventMouseButton:
		return event.button_index in [
			MOUSE_BUTTON_LEFT,
			MOUSE_BUTTON_RIGHT,
			MOUSE_BUTTON_MIDDLE,
			MOUSE_BUTTON_XBUTTON1,
			MOUSE_BUTTON_XBUTTON2
		]

	return false


func validate_bindings(bindings: Dictionary) -> bool:
	if bindings.size() != ACTIONS.size():
		return false

	for action in ACTIONS:
		if not bindings.has(action):
			return false

		var event: InputEvent = bindings[action]

		if not is_valid_binding(event):
			return false

		if not find_conflict(
			action,
			event,
			bindings
		).is_empty():
			return false

	return true


func save_bindings(bindings: Dictionary) -> Error:
	if not validate_bindings(bindings):
		return ERR_INVALID_DATA

	var config := ConfigFile.new()

	for action in bindings:
		var event: InputEvent = bindings[action]

		if event is InputEventKey:
			config.set_value(
				action,
				"type",
				"keyboard"
			)

			config.set_value(
				action,
				"code",
				int(get_key_code(event))
			)

		elif event is InputEventMouseButton:
			config.set_value(
				action,
				"type",
				"mouse"
			)

			config.set_value(
				action,
				"code",
				int(event.button_index)
			)

	var error: Error = ConfigStorage.save_safely(
		config,
		SAVE_PATH
	)

	if error != OK:
		return error

	active_bindings = bindings.duplicate(true)

	apply_bindings()

	bindings_changed.emit()

	return OK


func load_bindings() -> void:
	var config := ConfigFile.new()

	var error: Error = config.load(SAVE_PATH)

	if error == ERR_FILE_NOT_FOUND:
		return

	if error != OK:
		push_warning("Unable to load key bindings.")
		return

	var loaded_bindings: Dictionary = (
		default_bindings.duplicate(true)
	)

	for action in ACTIONS:
		if not config.has_section(action):
			continue

		var type_value: Variant = config.get_value(
			action,
			"type",
			""
		)

		var code_value: Variant = config.get_value(
			action,
			"code",
			0
		)

		if typeof(code_value) != TYPE_INT:
			continue

		var code: int = int(code_value)

		if code <= 0:
			continue

		if type_value == "keyboard":
			var key_event := InputEventKey.new()

			key_event.physical_keycode = code as Key

			loaded_bindings[action] = key_event

		elif type_value == "mouse":
			var mouse_event := InputEventMouseButton.new()

			mouse_event.button_index = code as MouseButton

			loaded_bindings[action] = mouse_event

	if not validate_bindings(loaded_bindings):
		push_warning(
			"Invalid saved bindings. Using defaults."
		)
		return

	active_bindings = loaded_bindings

func get_binding_text(action: StringName) -> String:
	var event: InputEvent = get_binding(action)

	if event == null:
		return "Unassigned"

	if event is InputEventKey:
		var key: Key = get_key_code(event)

		match key:
			KEY_SPACE:
				return "Space"
			KEY_CTRL:
				return "Ctrl"
			KEY_SHIFT:
				return "Shift"
			KEY_ALT:
				return "Alt"
			KEY_TAB:
				return "Tab"

		return OS.get_keycode_string(key)

	if event is InputEventMouseButton:
		match event.button_index:
			MOUSE_BUTTON_LEFT:
				return "Left Mouse"

			MOUSE_BUTTON_RIGHT:
				return "Right Mouse"

			MOUSE_BUTTON_MIDDLE:
				return "Middle Mouse"

			MOUSE_BUTTON_XBUTTON1:
				return "Mouse 4"

			MOUSE_BUTTON_XBUTTON2:
				return "Mouse 5"

	return event.as_text()

func format_prompt(template: String) -> String:
	var result: String = template

	for action in ACTIONS:
		var placeholder: String = (
			"{" + String(action) + "}"
		)

		if result.contains(placeholder):
			result = result.replace(
				placeholder,
				get_binding_text(action)
			)

	return result
