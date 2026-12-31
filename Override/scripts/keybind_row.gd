class_name KeybindRow
extends HBoxContainer

signal rebind_requested(row: KeybindRow)

@onready var action_label: Label = $ActionLabel
@onready var binding_button: Button = $BindingButton

var action_name: StringName
var display_name: String
var current_event: InputEvent

var listening: bool = false


func _ready() -> void:
	binding_button.pressed.connect(
		_on_binding_pressed
	)

	refresh_display()


func setup(
	action: StringName,
	label_text: String,
	event: InputEvent
) -> void:
	action_name = action
	display_name = label_text
	current_event = event

	if is_node_ready():
		refresh_display()


func refresh_display() -> void:
	action_label.text = display_name

	if listening:
		binding_button.text = "Press a key..."
		binding_button.add_theme_color_override(
			"font_color",
			Color("#58C4FF")
		)
		return

	binding_button.remove_theme_color_override(
		"font_color"
	)

	binding_button.text = format_event(current_event)


func set_listening(enabled: bool) -> void:
	listening = enabled
	refresh_display()


func set_binding(event: InputEvent) -> void:
	current_event = event
	refresh_display()


func _on_binding_pressed() -> void:
	if listening:
		return

	rebind_requested.emit(self)


func format_event(event: InputEvent) -> String:
	if event == null:
		return "Unassigned"

	if event is InputEventKey:
		var key: Key = event.physical_keycode

		if key == KEY_NONE:
			key = event.keycode

		return OS.get_keycode_string(key)

	if event is InputEventMouseButton:
		match event.button_index:
			MOUSE_BUTTON_LEFT:
				return "Left Mouse"

			MOUSE_BUTTON_RIGHT:
				return "Right Mouse"

			MOUSE_BUTTON_MIDDLE:
				return "Middle Mouse"

			MOUSE_BUTTON_WHEEL_UP:
				return "Wheel Up"

			MOUSE_BUTTON_WHEEL_DOWN:
				return "Wheel Down"

			MOUSE_BUTTON_XBUTTON1:
				return "Mouse 4"

			MOUSE_BUTTON_XBUTTON2:
				return "Mouse 5"

	return event.as_text()
