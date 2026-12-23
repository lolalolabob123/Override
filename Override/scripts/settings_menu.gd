extends Control

@onready var content: VBoxContainer = (
	$PageMargin/Content/Body/SettingsPanel/Margin/Content
)

@onready var sensitivity_slider: HSlider = (
	content.get_node(
		"Pages/ControlsPage/SensitivityRow/SensitivitySlider"
	)
)

@onready var sensitivity_value: Label = (
	content.get_node(
		"Pages/ControlsPage/SensitivityRow/SensitivityValue"
	)
)

@onready var status_label: Label = (
	content.get_node("Footer/StatusLabel")
)

@onready var reset_button: Button = (
	content.get_node("Footer/ResetButton")
)

@onready var apply_button: Button = (
	content.get_node("Footer/ApplyButton")
)

@onready var back_button: Button = (
	$PageMargin/Content/Header/BackButton
)

@onready var category_list: VBoxContainer = (
	$PageMargin/Content/Body/CategoryList
)

@onready var controls_button: Button = (
	category_list.get_node("ControlsButton")
)

@onready var gameplay_button: Button = (
	category_list.get_node("GameplayButton")
)

@onready var category_title: Label = (
	content.get_node("CategoryTitle")
)

@onready var controls_page: VBoxContainer = (
	content.get_node("Pages/ControlsPage")
)

@onready var gameplay_page: VBoxContainer = (
	content.get_node("Pages/GameplayPage")
)

@onready var fov_slider: HSlider = (
	gameplay_page.get_node("FOVRow/FOVSlider")
)

@onready var fov_value: Label = (
	gameplay_page.get_node("FOVRow/FOVValue")
)

@onready var invert_y_toggle: CheckButton = (
	controls_page.get_node("InvertYRow/InvertYToggle")
)

func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

	sensitivity_slider.set_value_no_signal(
		SettingsManager.mouse_sensitivity
	)

	sensitivity_slider.value_changed.connect(
		_on_sensitivity_changed
	)

	reset_button.pressed.connect(_on_reset_pressed)
	apply_button.pressed.connect(_on_apply_pressed)
	back_button.pressed.connect(_on_back_pressed)

	controls_button.pressed.connect(
		_on_controls_pressed
	)

	gameplay_button.pressed.connect(
		_on_gameplay_pressed
	)

	for child in category_list.get_children():
		if child is Button:
			child.disabled = (
				child != controls_button
				and child != gameplay_button
			)

	fov_slider.set_value_no_signal(
		SettingsManager.field_of_view
	)

	fov_slider.value_changed.connect(
		_on_fov_changed
	)

	show_category(false)
	
	invert_y_toggle.set_pressed_no_signal(
		SettingsManager.invert_y
	)

	invert_y_toggle.toggled.connect(
		_on_invert_y_toggled
	)

	refresh_controls()


func refresh_controls() -> void:
	sensitivity_value.text = "%.2f×" % (
		sensitivity_slider.value
	)
	
	fov_value.text = "%d°" % roundi(fov_slider.value)

	var has_changes := (
		not is_equal_approx(
			sensitivity_slider.value,
			SettingsManager.mouse_sensitivity
		)
		or invert_y_toggle.button_pressed
			!= SettingsManager.invert_y
		or not is_equal_approx(
			fov_slider.value,
			SettingsManager.field_of_view
		)
	)

	apply_button.disabled = not has_changes

	if has_changes:
		status_label.text = "Unsaved changes"
	else:
		status_label.text = ""


func _on_sensitivity_changed(_value: float) -> void:
	refresh_controls()


func _on_reset_pressed() -> void:
	if gameplay_page.visible:
		fov_slider.value = SettingsManager.DEFAULT_FOV

	else:
		sensitivity_slider.value = (
			SettingsManager.DEFAULT_MOUSE_SENSITIVITY
		)

		invert_y_toggle.set_pressed_no_signal(
			SettingsManager.DEFAULT_INVERT_Y
		)

	refresh_controls()


func _on_apply_pressed() -> void:
	var previous_sensitivity: float = (
		SettingsManager.mouse_sensitivity
	)

	var previous_invert_y: bool = (
		SettingsManager.invert_y
	)

	var previous_fov: float = (
		SettingsManager.field_of_view
	)

	SettingsManager.mouse_sensitivity = (
		sensitivity_slider.value
	)

	SettingsManager.invert_y = (
		invert_y_toggle.button_pressed
	)

	SettingsManager.field_of_view = fov_slider.value

	var error := SettingsManager.save_settings()

	if error != OK:
		SettingsManager.mouse_sensitivity = (
			previous_sensitivity
		)

		SettingsManager.invert_y = previous_invert_y
		SettingsManager.field_of_view = previous_fov

		refresh_controls()

		status_label.text = "Unable to save settings."
		return

	refresh_controls()

	status_label.text = "Settings saved."


func _on_controls_pressed() -> void:
	show_category(false)


func _on_gameplay_pressed() -> void:
	show_category(true)


func show_category(is_gameplay: bool) -> void:
	gameplay_page.visible = is_gameplay
	controls_page.visible = not is_gameplay

	gameplay_button.set_pressed_no_signal(is_gameplay)

	controls_button.set_pressed_no_signal(
		not is_gameplay
	)

	category_title.text = (
		"GAMEPLAY" if is_gameplay else "CONTROLS"
	)


func _on_fov_changed(_value: float) -> void:
	refresh_controls()


func _on_back_pressed() -> void:
	get_tree().change_scene_to_file(
		"res://scenes/ui/main_menu.tscn"
	)

func _on_invert_y_toggled(_enabled: bool) -> void:
	refresh_controls()
