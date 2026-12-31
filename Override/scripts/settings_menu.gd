extends Control

signal back_requested

const KEYBIND_ROW_SCENE: PackedScene = preload(
	"res://scenes/ui/keybind_row.tscn"
)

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

@onready var resolution_option: OptionButton = (
	display_page.get_node("ResolutionRow/ResolutionOption")
)

@onready var render_scale_option: OptionButton = (
	display_page.get_node("RenderScaleRow/RenderScaleOption")
)

@onready var anti_aliasing_option: OptionButton = (
	display_page.get_node("AntiAliasingRow/AntiAliasingOption")
)

@onready var shadow_quality_option: OptionButton = (
	display_page.get_node("ShadowQualityRow/ShadowQualityOption")
)

@onready var graphics_preset_option: OptionButton = (
	display_page.get_node("GraphicsPresetRow/GraphicsPresetOption")
)

@onready var performance_overlay_option: OptionButton = (
	display_page.get_node(
		"PerformanceOverlayRow/PerformanceOverlayOption"
	)
)

var available_window_resolutions: Array[Vector2i] = []

var opened_from_pause: bool = false

@onready var keybind_list: VBoxContainer = (
	controls_page.get_node(
		"KeybindScroll/KeybindList"
	)
)

var keybind_rows: Dictionary = {}

var pending_bindings: Dictionary = {}

var listening_row: KeybindRow = null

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
	setup_resolution_options(SettingsManager.window_resolution)
	resolution_option.item_selected.connect(_on_resolution_changed)
	setup_render_scale_options()
	setup_anti_aliasing_options()
	setup_shadow_quality_options()
	setup_graphics_preset_options()
	
	setup_performance_overlay_options()

	SettingsManager.performance_overlay_changed.connect(
		_on_overlay_mode_changed
	)
	
	pending_bindings = KeybindManager.get_bindings()

	build_keybind_rows()
	
	KeybindManager.bindings_changed.connect(
		update_binding_tooltips
	)

	update_binding_tooltips()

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

	resolution_option.disabled = (
		window_mode_option.get_selected_id()
		!= DisplayServer.WINDOW_MODE_WINDOWED
	)

	resolution_option.tooltip_text = (
		"Windowed resolution. Fullscreen uses the desktop resolution."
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
		or get_selected_resolution()
			!= SettingsManager.window_resolution
		or render_scale_option.get_selected_id()
			!= SettingsManager.render_scale
		or anti_aliasing_option.get_selected_id()
			!= SettingsManager.anti_aliasing
		or shadow_quality_option.get_selected_id()
			!= SettingsManager.shadow_quality
		or performance_overlay_option.get_selected_id()
			!= SettingsManager.performance_overlay_mode
		or bindings_have_changed()
	)

	refresh_graphics_preset()
	apply_button.disabled = (
		not has_changes or listening_row != null
	)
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

		setup_resolution_options(
			SettingsManager.get_default_window_resolution()
		)

		render_scale_option.select(
			render_scale_option.get_item_index(
				SettingsManager.DEFAULT_RENDER_SCALE
			)
		)

		anti_aliasing_option.select(
			anti_aliasing_option.get_item_index(
				SettingsManager.DEFAULT_ANTI_ALIASING
			)
		)

		shadow_quality_option.select(
			shadow_quality_option.get_item_index(
				SettingsManager.DEFAULT_SHADOW_QUALITY
			)
		)
		
		performance_overlay_option.select(
			performance_overlay_option.get_item_index(
				SettingsManager.DEFAULT_PERFORMANCE_OVERLAY
			)
		)

	else:
		sensitivity_slider.set_value_no_signal(
			SettingsManager.DEFAULT_MOUSE_SENSITIVITY
		)

		invert_y_toggle.set_pressed_no_signal(
			SettingsManager.DEFAULT_INVERT_Y
		)
		
		pending_bindings = KeybindManager.get_defaults()

		refresh_keybind_rows()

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

	var previous_window_resolution: Vector2i = (
		SettingsManager.window_resolution
	)

	var previous_render_scale: int = SettingsManager.render_scale
	var previous_anti_aliasing: int = SettingsManager.anti_aliasing
	var previous_shadow_quality: int = SettingsManager.shadow_quality
	var previous_overlay_mode: int = (
		SettingsManager.performance_overlay_mode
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

	SettingsManager.window_resolution = (
		SettingsManager.resolve_window_resolution(
			get_selected_resolution()
		)
	)

	SettingsManager.render_scale = render_scale_option.get_selected_id()
	SettingsManager.anti_aliasing = anti_aliasing_option.get_selected_id()
	SettingsManager.shadow_quality = shadow_quality_option.get_selected_id()
	SettingsManager.performance_overlay_mode = (
		performance_overlay_option.get_selected_id()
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
		SettingsManager.window_resolution = previous_window_resolution
		SettingsManager.render_scale = previous_render_scale
		SettingsManager.anti_aliasing = previous_anti_aliasing
		SettingsManager.performance_overlay_mode = (
			previous_overlay_mode
		)

		refresh_controls()

		status_label.text = "Unable to save settings."
		return

	SettingsManager.apply_audio_settings()
	SettingsManager.apply_display_settings()
	SettingsManager.performance_overlay_changed.emit(
		SettingsManager.performance_overlay_mode
	)

	setup_resolution_options(
		SettingsManager.window_resolution
	)

	if bindings_have_changed():
		var binding_error: Error = (
			KeybindManager.save_bindings(
				pending_bindings
			)
		)

		if binding_error != OK:
			refresh_controls()

			status_label.text = (
				"Settings saved, but key bindings failed."
			)

			return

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
	# Refresh available sizes for the current monitor, keeping staged changes.
	setup_resolution_options(get_selected_resolution())
	show_category(display_page, display_button)
	refresh_controls()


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


func setup_resolution_options(preferred_resolution: Vector2i) -> void:
	available_window_resolutions = (
		SettingsManager.get_available_window_resolutions()
	)

	resolution_option.clear()

	for resolution in available_window_resolutions:
		resolution_option.add_item(
			"%d × %d" % [resolution.x, resolution.y]
		)

	var selected_index := available_window_resolutions.find(
		preferred_resolution
	)

	if selected_index < 0:
		selected_index = available_window_resolutions.find(
			SettingsManager.get_default_window_resolution()
		)

	if selected_index < 0 and not available_window_resolutions.is_empty():
		selected_index = 0

	resolution_option.select(selected_index)


func get_selected_resolution() -> Vector2i:
	var selected_index := resolution_option.selected

	if (
		selected_index >= 0
		and selected_index < available_window_resolutions.size()
	):
		return available_window_resolutions[selected_index]

	return SettingsManager.get_default_window_resolution()


func _on_resolution_changed(_index: int) -> void:
	refresh_controls()


func setup_render_scale_options() -> void:
	render_scale_option.clear()

	for scale_percent in SettingsManager.RENDER_SCALES:
		var option_text: String = "%d%%" % scale_percent

		if scale_percent == 100:
			option_text += " (Native)"

		render_scale_option.add_item(option_text, scale_percent)

	var selected_index := render_scale_option.get_item_index(
		SettingsManager.render_scale
	)

	if selected_index < 0:
		selected_index = render_scale_option.get_item_index(
			SettingsManager.DEFAULT_RENDER_SCALE
		)

	render_scale_option.select(selected_index)

	render_scale_option.tooltip_text = (
		"Lower values reduce 3D detail to improve GPU performance. "
		+ "The UI remains at its normal resolution."
	)

	render_scale_option.item_selected.connect(_on_render_scale_changed)


func _on_render_scale_changed(_index: int) -> void:
	refresh_controls()


func setup_anti_aliasing_options() -> void:
	anti_aliasing_option.clear()

	for mode in SettingsManager.ANTI_ALIASING_OPTIONS:
		anti_aliasing_option.add_item(
			SettingsManager.ANTI_ALIASING_OPTIONS[mode],
			mode
		)

	var selected_index := anti_aliasing_option.get_item_index(
		SettingsManager.anti_aliasing
	)

	if selected_index < 0:
		selected_index = anti_aliasing_option.get_item_index(
			SettingsManager.DEFAULT_ANTI_ALIASING
		)

	anti_aliasing_option.select(selected_index)

	anti_aliasing_option.tooltip_text = (
		"Smooths jagged edges. FXAA and SMAA are lightweight; "
		+ "MSAA preserves sharp geometry; TAA can produce ghosting in motion."
	)

	anti_aliasing_option.item_selected.connect(_on_anti_aliasing_changed)


func _on_anti_aliasing_changed(_index: int) -> void:
	refresh_controls()


func setup_shadow_quality_options() -> void:
	shadow_quality_option.clear()

	for level in SettingsManager.SHADOW_QUALITY_OPTIONS:
		shadow_quality_option.add_item(
			SettingsManager.SHADOW_QUALITY_OPTIONS[level],
			level
		)

	var selected_index := shadow_quality_option.get_item_index(
		SettingsManager.shadow_quality
	)

	if selected_index < 0:
		selected_index = shadow_quality_option.get_item_index(
			SettingsManager.DEFAULT_SHADOW_QUALITY
		)

	shadow_quality_option.select(selected_index)

	shadow_quality_option.tooltip_text = (
		"Controls shadow-map resolution and filtering. "
		+ "Ultra uses larger shadow atlases and more graphics memory."
	)

	shadow_quality_option.item_selected.connect(_on_shadow_quality_changed)


func _on_shadow_quality_changed(_index: int) -> void:
	refresh_controls()


func setup_graphics_preset_options() -> void:
	graphics_preset_option.clear()

	for preset_id in SettingsManager.GRAPHICS_PRESET_OPTIONS:
		graphics_preset_option.add_item(
			SettingsManager.GRAPHICS_PRESET_OPTIONS[preset_id],
			preset_id
		)

	# Custom describes a combination that does not match a named preset.
	# It is a status, not an operation which changes individual settings.
	var custom_index := graphics_preset_option.get_item_index(
		SettingsManager.GraphicsPreset.CUSTOM
	)
	graphics_preset_option.set_item_disabled(custom_index, true)

	graphics_preset_option.tooltip_text = (
		"Changes 3D render scale, anti-aliasing and shadow quality only. "
		+ "Apply to save the new settings."
	)

	graphics_preset_option.item_selected.connect(_on_graphics_preset_changed)
	refresh_graphics_preset()


func refresh_graphics_preset() -> void:
	var preset_id: int = SettingsManager.find_graphics_preset(
		render_scale_option.get_selected_id(),
		anti_aliasing_option.get_selected_id(),
		shadow_quality_option.get_selected_id()
	)

	graphics_preset_option.select(
		graphics_preset_option.get_item_index(preset_id)
	)


func _on_graphics_preset_changed(_index: int) -> void:
	var preset_id := graphics_preset_option.get_selected_id()

	if not SettingsManager.GRAPHICS_PRESETS.has(preset_id):
		refresh_graphics_preset()
		return

	# Update the staged dropdown values; the manager is only changed by Apply.
	var values: Vector3i = SettingsManager.GRAPHICS_PRESETS[preset_id]

	render_scale_option.select(
		render_scale_option.get_item_index(values.x)
	)

	anti_aliasing_option.select(
		anti_aliasing_option.get_item_index(values.y)
	)

	shadow_quality_option.select(
		shadow_quality_option.get_item_index(values.z)
	)

	refresh_controls()

func setup_performance_overlay_options() -> void:
	performance_overlay_option.clear()

	for mode_id in SettingsManager.PERFORMANCE_OVERLAY_OPTIONS:
		var mode_name: String = (
			SettingsManager.PERFORMANCE_OVERLAY_OPTIONS[mode_id]
		)

		performance_overlay_option.add_item(
			mode_name,
			int(mode_id)
		)

	var selected_index: int = (
		performance_overlay_option.get_item_index(
			SettingsManager.performance_overlay_mode
		)
	)

	if selected_index >= 0:
		performance_overlay_option.select(selected_index)
	else:
		performance_overlay_option.select(0)

	performance_overlay_option.item_selected.connect(
		_on_performance_overlay_selected
	)


func _on_performance_overlay_selected(
	_index: int
) -> void:
	refresh_controls()


func _on_overlay_mode_changed(mode: int) -> void:
	var selected_index: int = (
		performance_overlay_option.get_item_index(mode)
	)

	if selected_index >= 0:
		performance_overlay_option.select(selected_index)

	refresh_controls()

func build_keybind_rows() -> void:
	keybind_rows.clear()

	for child in keybind_list.get_children():
		keybind_list.remove_child(child)
		child.queue_free()

	for action in KeybindManager.ACTIONS:
		var row := (
			KEYBIND_ROW_SCENE.instantiate() as KeybindRow
		)

		var display_name: String = (
			KeybindManager.ACTIONS[action]
		)

		var binding: InputEvent = (
			pending_bindings.get(action, null)
		)

		row.setup(
			action,
			display_name,
			binding
		)

		keybind_list.add_child(row)

		row.rebind_requested.connect(
			_on_rebind_requested
		)

		keybind_rows[action] = row


func refresh_keybind_rows() -> void:
	for action in keybind_rows:
		var row: KeybindRow = keybind_rows[action]

		row.set_binding(
			pending_bindings.get(action, null)
		)


func bindings_have_changed() -> bool:
	for action in KeybindManager.ACTIONS:
		var pending: InputEvent = (
			pending_bindings.get(action, null)
		)

		var active: InputEvent = (
			KeybindManager.get_binding(action)
		)

		if pending == null and active == null:
			continue

		if not KeybindManager.events_match(
			pending,
			active
		):
			return true

	return false

func _on_rebind_requested(row: KeybindRow) -> void:
	if listening_row != null:
		cancel_rebinding()

	listening_row = row

	KeybindManager.is_rebinding = true

	listening_row.set_listening(true)

	listening_row.binding_button.release_focus()

	apply_button.disabled = true

	status_label.text = (
		"Press a key or mouse button. Escape to cancel."
	)


func cancel_rebinding() -> void:
	if is_instance_valid(listening_row):
		listening_row.set_listening(false)

	listening_row = null

	KeybindManager.is_rebinding = false

	refresh_controls()

func _input(event: InputEvent) -> void:
	if listening_row == null:
		return

	if event is InputEventKey:
		if not event.pressed or event.echo:
			return

		get_viewport().set_input_as_handled()

		if event.keycode == KEY_ESCAPE:
			cancel_rebinding()
			return

		var new_event := InputEventKey.new()

		if event.physical_keycode != KEY_NONE:
			new_event.physical_keycode = (
				event.physical_keycode
			)
		else:
			new_event.physical_keycode = event.keycode

		assign_binding(new_event)

	elif event is InputEventMouseButton:
		if not event.pressed:
			return

		get_viewport().set_input_as_handled()

		var new_event := InputEventMouseButton.new()

		new_event.button_index = event.button_index

		assign_binding(new_event)

func assign_binding(event: InputEvent) -> void:
	if not is_instance_valid(listening_row):
		return

	if not KeybindManager.is_valid_binding(event):
		status_label.text = "Unsupported input."
		return

	var action: String = String(
		listening_row.action_name
	)

	var conflict: String = KeybindManager.find_conflict(
		action,
		event,
		pending_bindings
	)

	if not conflict.is_empty():
		var conflicting_name: String = (
			KeybindManager.ACTIONS[conflict]
		)

		status_label.text = (
			"Already assigned to %s. Try another key."
			% conflicting_name
		)

		return

	pending_bindings[action] = event

	listening_row.set_binding(event)

	cancel_rebinding()

func _exit_tree() -> void:
	KeybindManager.is_rebinding = false

func update_binding_tooltips() -> void:
	performance_overlay_option.tooltip_text = (
		KeybindManager.format_prompt(
			"Display performance statistics. Press "
			+ "{toggle_performance_overlay} to cycle modes."
		)
	)
