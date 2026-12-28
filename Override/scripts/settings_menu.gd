extends Control

signal back_requested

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

@onready var camera_effects_slider: HSlider = (
	gameplay_page.get_node(
		"CameraEffectsRow/CameraEffectsSlider"
	)
)

@onready var camera_effects_value: Label = (
	gameplay_page.get_node(
		"CameraEffectsRow/CameraEffectsValue"
	)
)

@onready var audio_button: Button = (
	category_list.get_node("AudioButton")
)

@onready var audio_page: VBoxContainer = (
	content.get_node("Pages/AudioPage")
)

@onready var master_volume_slider: HSlider = (
	audio_page.get_node(
		"MasterVolumeRow/MasterVolumeSlider"
	)
)

@onready var master_volume_value: Label = (
	audio_page.get_node(
		"MasterVolumeRow/MasterVolumeValue"
	)
)

@onready var sfx_volume_slider: HSlider = (
	audio_page.get_node("SFXVolumeRow/SFXVolumeSlider")
)

@onready var sfx_volume_value: Label = (
	audio_page.get_node("SFXVolumeRow/SFXVolumeValue")
)

@onready var ambience_volume_slider: HSlider = (
	audio_page.get_node(
		"AmbienceVolumeRow/AmbienceVolumeSlider"
	)
)

@onready var ambience_volume_value: Label = (
	audio_page.get_node(
		"AmbienceVolumeRow/AmbienceVolumeValue"
	)
)

@onready var display_button: Button = (
	category_list.get_node("DisplayButton")
)

@onready var display_page: VBoxContainer = (
	content.get_node("Pages/DisplayPage")
)

@onready var fps_limit_option: OptionButton = (
	display_page.get_node("FPSLimitRow/FPSLimitOption")
)

@onready var vsync_toggle: CheckButton = (
	display_page.get_node("VSyncRow/VSyncToggle")
)

@onready var window_mode_option: OptionButton = (
	display_page.get_node("WindowModeRow/WindowModeOption")
)

var opened_from_pause: bool = false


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

	audio_button.pressed.connect(_on_audio_pressed)

	master_volume_slider.set_value_no_signal(
		SettingsManager.master_volume
	)

	master_volume_slider.value_changed.connect(
		_on_master_volume_changed
	)

	for child in category_list.get_children():
		if child is Button:
			child.disabled = (
				child != controls_button
				and child != gameplay_button
				and child != audio_button
				and child != display_button
			)

	fov_slider.set_value_no_signal(
		SettingsManager.field_of_view
	)

	fov_slider.value_changed.connect(
		_on_fov_changed
	)

	show_category(controls_page, controls_button)

	invert_y_toggle.set_pressed_no_signal(
		SettingsManager.invert_y
	)

	invert_y_toggle.toggled.connect(
		_on_invert_y_toggled
	)

	camera_effects_slider.set_value_no_signal(
		SettingsManager.camera_effects_strength
	)

	camera_effects_slider.value_changed.connect(
		_on_camera_effects_changed
	)

	sfx_volume_slider.set_value_no_signal(
		SettingsManager.sfx_volume
	)

	ambience_volume_slider.set_value_no_signal(
		SettingsManager.ambience_volume
	)

	sfx_volume_slider.value_changed.connect(
		_on_master_volume_changed
	)

	ambience_volume_slider.value_changed.connect(
		_on_master_volume_changed
	)

	vsync_toggle.set_pressed_no_signal(
		SettingsManager.vsync_enabled
	)

	vsync_toggle.toggled.connect(
		_on_vsync_toggled
	)

	display_button.pressed.connect(_on_display_pressed)

	setup_fps_options()
	setup_window_mode_options()
	refresh_controls()


func refresh_controls() -> void:
	sensitivity_value.text = "%.2f×" % sensitivity_slider.value

	fov_value.text = "%d°" % roundi(fov_slider.value)

	camera_effects_value.text = "%d%%" % roundi(
		camera_effects_slider.value * 100.0
	)

	master_volume_value.text = "%d%%" % roundi(
		master_volume_slider.value * 100.0
	)

	sfx_volume_value.text = "%d%%" % roundi(
		sfx_volume_slider.value * 100.0
	)

	ambience_volume_value.text = "%d%%" % roundi(
		ambience_volume_slider.value * 100.0
	)

	var has_changes: bool = (
		not is_equal_approx(
			sensitivity_slider.value,
			SettingsManager.mouse_sensitivity
		)
		or invert_y_toggle.button_pressed
			!= SettingsManager.invert_y
		or vsync_toggle.button_pressed
			!= SettingsManager.vsync_enabled
		or not is_equal_approx(
			fov_slider.value,
			SettingsManager.field_of_view
		)
		or not is_equal_approx(
			camera_effects_slider.value,
			SettingsManager.camera_effects_strength
		)
		or not is_equal_approx(
			master_volume_slider.value,
			SettingsManager.master_volume
		)
		or not is_equal_approx(
			sfx_volume_slider.value,
			SettingsManager.sfx_volume
		)
		or not is_equal_approx(
			ambience_volume_slider.value,
			SettingsManager.ambience_volume
		)
		or fps_limit_option.get_selected_id()
			!= SettingsManager.fps_limit
		or window_mode_option.get_selected_id()
			!= SettingsManager.window_mode
	)

	apply_button.disabled = not has_changes
	status_label.text = "Unsaved changes" if has_changes else ""


func _on_sensitivity_changed(_value: float) -> void:
	refresh_controls()


func _on_reset_pressed() -> void:
	if gameplay_page.visible:
		fov_slider.set_value_no_signal(SettingsManager.DEFAULT_FOV)
		camera_effects_slider.set_value_no_signal(
			SettingsManager.DEFAULT_CAMERA_EFFECTS_STRENGTH
		)

	elif audio_page.visible:
		master_volume_slider.set_value_no_signal(
			SettingsManager.DEFAULT_MASTER_VOLUME
		)

		sfx_volume_slider.set_value_no_signal(
			SettingsManager.DEFAULT_SFX_VOLUME
		)

		ambience_volume_slider.set_value_no_signal(
			SettingsManager.DEFAULT_AMBIENCE_VOLUME
		)

	elif display_page.visible:
		fps_limit_option.select(
			fps_limit_option.get_item_index(
				SettingsManager.DEFAULT_FPS_LIMIT
			)
		)

		vsync_toggle.set_pressed_no_signal(
			SettingsManager.DEFAULT_VSYNC
		)

		window_mode_option.select(
			window_mode_option.get_item_index(
				SettingsManager.DEFAULT_WINDOW_MODE
			)
		)

	else:
		sensitivity_slider.set_value_no_signal(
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

	var previous_camera_effects: float = (
		SettingsManager.camera_effects_strength
	)

	var previous_master_volume: float = (
		SettingsManager.master_volume
	)

	var previous_sfx_volume: float = (
		SettingsManager.sfx_volume
	)

	var previous_ambience_volume: float = (
		SettingsManager.ambience_volume
	)

	var previous_fps_limit: int = (
		SettingsManager.fps_limit
	)

	var previous_vsync: bool = (
		SettingsManager.vsync_enabled
	)

	var previous_window_mode: int = (
		SettingsManager.window_mode
	)

	SettingsManager.mouse_sensitivity = (
		sensitivity_slider.value
	)

	SettingsManager.invert_y = (
		invert_y_toggle.button_pressed
	)

	SettingsManager.field_of_view = fov_slider.value

	SettingsManager.camera_effects_strength = (
		camera_effects_slider.value
	)

	SettingsManager.master_volume = (
		master_volume_slider.value
	)

	SettingsManager.sfx_volume = sfx_volume_slider.value

	SettingsManager.ambience_volume = (
		ambience_volume_slider.value
	)

	SettingsManager.fps_limit = (
		fps_limit_option.get_selected_id()
	)

	SettingsManager.vsync_enabled = (
		vsync_toggle.button_pressed
	)

	SettingsManager.window_mode = (
		window_mode_option.get_selected_id()
	)

	var error := SettingsManager.save_settings()

	if error != OK:
		SettingsManager.mouse_sensitivity = previous_sensitivity
		SettingsManager.invert_y = previous_invert_y
		SettingsManager.field_of_view = previous_fov

		SettingsManager.camera_effects_strength = (
			previous_camera_effects
		)

		SettingsManager.master_volume = previous_master_volume
		SettingsManager.sfx_volume = previous_sfx_volume

		SettingsManager.ambience_volume = (
			previous_ambience_volume
		)

		SettingsManager.fps_limit = previous_fps_limit
		SettingsManager.vsync_enabled = previous_vsync
		SettingsManager.window_mode = previous_window_mode

		refresh_controls()

		status_label.text = "Unable to save settings."
		return

	SettingsManager.apply_audio_settings()
	SettingsManager.apply_display_settings()

	refresh_controls()

	status_label.text = "Settings saved."


func _on_controls_pressed() -> void:
	show_category(controls_page, controls_button)


func _on_gameplay_pressed() -> void:
	show_category(gameplay_page, gameplay_button)


func show_category(
	page: VBoxContainer,
	selected_button: Button
) -> void:
	var pages := content.get_node("Pages")

	for child in pages.get_children():
		if child is Control:
			child.visible = child == page

	for child in category_list.get_children():
		if child is Button:
			child.set_pressed_no_signal(
				child == selected_button
			)

	category_title.text = selected_button.text


func _on_fov_changed(_value: float) -> void:
	refresh_controls()


func _on_back_pressed() -> void:
	if opened_from_pause:
		back_requested.emit()
		return

	get_tree().change_scene_to_file(
		"res://scenes/ui/main_menu.tscn"
	)


func _on_invert_y_toggled(_enabled: bool) -> void:
	refresh_controls()


func _on_camera_effects_changed(_value: float) -> void:
	refresh_controls()


func _on_audio_pressed() -> void:
	show_category(audio_page, audio_button)


func _on_master_volume_changed(_value: float) -> void:
	refresh_controls()


func setup_fps_options() -> void:
	fps_limit_option.clear()

	for limit in SettingsManager.FPS_LIMITS:
		var option_text: String = (
			"Unlimited" if limit == 0
			else "%d FPS" % limit
		)

		fps_limit_option.add_item(option_text, limit)

	var selected_index := fps_limit_option.get_item_index(
		SettingsManager.fps_limit
	)

	if selected_index < 0:
		selected_index = fps_limit_option.get_item_index(
			SettingsManager.DEFAULT_FPS_LIMIT
		)

	fps_limit_option.select(selected_index)

	fps_limit_option.item_selected.connect(
		_on_fps_limit_changed
	)


func _on_fps_limit_changed(_index: int) -> void:
	refresh_controls()


func _on_display_pressed() -> void:
	show_category(display_page, display_button)


func _on_vsync_toggled(_enabled: bool) -> void:
	refresh_controls()


func setup_window_mode_options() -> void:
	window_mode_option.clear()

	window_mode_option.add_item(
		"Windowed",
		DisplayServer.WINDOW_MODE_WINDOWED
	)

	window_mode_option.add_item(
		"Borderless fullscreen",
		DisplayServer.WINDOW_MODE_FULLSCREEN
	)

	window_mode_option.add_item(
		"Exclusive fullscreen",
		DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN
	)

	var selected_index := window_mode_option.get_item_index(
		SettingsManager.window_mode
	)

	if selected_index < 0:
		selected_index = window_mode_option.get_item_index(
			SettingsManager.DEFAULT_WINDOW_MODE
		)

	window_mode_option.select(selected_index)

	window_mode_option.item_selected.connect(
		_on_window_mode_changed
	)


func _on_window_mode_changed(_index: int) -> void:
	refresh_controls()
