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

@onready var unsaved_dialog: ConfirmationDialog = (
	$UnsavedChangesDialog
)

var has_unsaved_changes: bool = false

const DISPLAY_CONFIRMATION_SECONDS: int = 15

@onready var display_dialog: ConfirmationDialog = (
	$DisplayConfirmationDialog
)

@onready var revert_timer: Timer = (
	$DisplayConfirmationDialog/RevertTimer
)

var display_preview_active: bool = false
var display_deadline_ms: int = 0
var exit_after_confirmation: bool = false

var original_window_mode: int = 0
var original_window_size: Vector2i = Vector2i.ZERO
var original_window_position: Vector2i = Vector2i.ZERO

# HUD category
@onready var hud_button: Button = (
	category_list.get_node("HUDButton")
)

@onready var hud_page: VBoxContainer = (
	content.get_node("Pages/HUDPage")
)

# HUD visibility
@onready var race_hud_toggle: CheckButton = (
	hud_page.get_node("RaceHUDRow/RaceHUDToggle")
)

@onready var speed_hud_toggle: CheckButton = (
	hud_page.get_node("SpeedHUDRow/SpeedHUDToggle")
)

@onready var crosshair_toggle: CheckButton = (
	hud_page.get_node("CrosshairRow/CrosshairToggle")
)

@onready var tutorials_toggle: CheckButton = (
	hud_page.get_node("TutorialsRow/TutorialsToggle")
)

@onready var split_times_toggle: CheckButton = (
	hud_page.get_node("SplitTimesRow/SplitTimesToggle")
)

@onready var input_display_toggle: CheckButton = (
	hud_page.get_node("InputDisplayRow/InputDisplayToggle")
)

# Speed units
@onready var speed_units_option: OptionButton = (
	hud_page.get_node("SpeedUnitsRow/SpeedUnitsOption")
)

# HUD opacity
@onready var hud_opacity_slider: HSlider = (
	hud_page.get_node("HUDOpacityRow/HUDOpacitySlider")
)

@onready var hud_opacity_value: Label = (
	hud_page.get_node("HUDOpacityRow/HUDOpacityValue")
)

# HUD scale
@onready var hud_scale_slider: HSlider = (
	hud_page.get_node("HUDScaleRow/HUDScaleSlider")
)

@onready var hud_scale_value: Label = (
	hud_page.get_node("HUDScaleRow/HUDScaleValue")
)

# Accessibility category
@onready var accessibility_button: Button = (
	category_list.get_node("AccessibilityButton")
)

@onready var accessibility_page: VBoxContainer = (
	content.get_node("Pages/AccessibilityPage")
)

# Accessibility toggles
@onready var reduce_flashes_toggle: CheckButton = (
	accessibility_page.get_node(
		"ReduceFlashesRow/ReduceFlashesToggle"
	)
)

@onready var reduce_motion_toggle: CheckButton = (
	accessibility_page.get_node(
		"ReduceMotionRow/ReduceMotionToggle"
	)
)

@onready var high_contrast_toggle: CheckButton = (
	accessibility_page.get_node(
		"HighContrastRow/HighContrastToggle"
	)
)

# Crosshair settings
@onready var crosshair_colour_option: OptionButton = (
	accessibility_page.get_node(
		"CrosshairColourRow/CrosshairColourOption"
	)
)

@onready var crosshair_size_slider: HSlider = (
	accessibility_page.get_node(
		"CrosshairSizeRow/CrosshairSizeSlider"
	)
)

@onready var crosshair_size_value: Label = (
	accessibility_page.get_node(
		"CrosshairSizeRow/CrosshairSizeValue"
	)
)

# Input modes
@onready var grapple_mode_option: OptionButton = (
	accessibility_page.get_node(
		"GrappleModeRow/GrappleModeOption"
	)
)

@onready var slide_mode_option: OptionButton = (
	accessibility_page.get_node(
		"SlideModeRow/SlideModeOption"
	)
)

# Tutorial duration
@onready var tutorial_duration_slider: HSlider = (
	accessibility_page.get_node(
		"TutorialDurationRow/TutorialDurationSlider"
	)
)

@onready var tutorial_duration_value: Label = (
	accessibility_page.get_node(
		"TutorialDurationRow/TutorialDurationValue"
	)
)

func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	
	unsaved_dialog.add_button(
		"DISCARD",
		true,
		"discard"
	)

	unsaved_dialog.confirmed.connect(
		_on_apply_and_exit
	)

	unsaved_dialog.custom_action.connect(
		_on_unsaved_dialog_action
	)

	unsaved_dialog.canceled.connect(
		_on_unsaved_dialog_cancelled
	)
	
	display_dialog.confirmed.connect(
		_on_display_confirmed
	)

	display_dialog.canceled.connect(
		_on_display_reverted
	)

	revert_timer.timeout.connect(
		_on_revert_timer_timeout
	)

	display_dialog.process_mode = Node.PROCESS_MODE_ALWAYS
	revert_timer.process_mode = Node.PROCESS_MODE_ALWAYS

	revert_timer.wait_time = 1.0
	revert_timer.one_shot = false
	revert_timer.ignore_time_scale = true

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
				and child != hud_button
				and child != accessibility_button
			)

	fov_slider.set_value_no_signal(
		SettingsManager.field_of_view
	)

	fov_slider.value_changed.connect(
		_on_fov_changed
	)
	
	hud_button.pressed.connect(_on_hud_pressed)

	setup_hud_controls()
	
	accessibility_button.pressed.connect(
		_on_accessibility_pressed
	)

	setup_accessibility_controls()
	
	setup_accessibility_tooltips()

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
	crosshair_size_value.text = "%d%%" % roundi(
		crosshair_size_slider.value * 100.0
	)

	tutorial_duration_value.text = "%d%%" % roundi(
		tutorial_duration_slider.value * 100.0
	)
	
	hud_opacity_value.text = "%d%%" % roundi(
		hud_opacity_slider.value * 100.0
	)

	hud_scale_value.text = "%d%%" % roundi(
		hud_scale_slider.value * 100.0
	)
	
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
		or hud_settings_changed()
		or accessibility_settings_changed()
	)

	refresh_graphics_preset()
	has_unsaved_changes = has_changes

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
	
	elif hud_page.visible:
		reset_hud_controls()
	
	elif accessibility_page.visible:
		reset_accessibility_controls()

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
	request_apply(false)


func apply_changes() -> bool:
	var previous_hud_settings: Dictionary = (
		get_current_hud_settings()
	)

	var hud_changed: bool = hud_settings_changed()
	
	var previous_accessibility_settings: Dictionary = (
		get_current_accessibility_settings()
	)

	var accessibility_changed: bool = (
		accessibility_settings_changed()
	)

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
	
	apply_hud_controls()
	apply_accessibility_controls()

	var error := SettingsManager.save_settings()

	if error != OK:
		restore_hud_settings(previous_hud_settings)
		
		restore_accessibility_settings(
			previous_accessibility_settings
		)
		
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
		SettingsManager.shadow_quality = previous_shadow_quality
		SettingsManager.performance_overlay_mode = (
			previous_overlay_mode
		)

		refresh_controls()

		status_label.text = "Unable to save settings."
		return false

	SettingsManager.apply_audio_settings()
	SettingsManager.apply_display_settings()
	
	if hud_changed:
		SettingsManager.notify_hud_settings_changed()

	if accessibility_changed:
		SettingsManager.notify_accessibility_settings_changed()
	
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

			return false

	refresh_controls()

	status_label.text = "Settings saved."
	
	return true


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
	request_back()


func request_back() -> void:
	if display_preview_active:
		return
	
	if listening_row != null:
		cancel_rebinding()
		return

	if unsaved_dialog.visible:
		return

	refresh_controls()

	if has_unsaved_changes:
		unsaved_dialog.popup_centered(
			Vector2i(520, 180)
		)
		return

	exit_settings()


func exit_settings() -> void:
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

	if display_preview_active:
		display_preview_active = false
		restore_original_display()

func update_binding_tooltips() -> void:
	performance_overlay_option.tooltip_text = (
		KeybindManager.format_prompt(
			"Display performance statistics. Press "
			+ "{toggle_performance_overlay} to cycle modes."
		)
	)

func _on_apply_and_exit() -> void:
	request_apply(true)


func _on_unsaved_dialog_action(
	action: StringName
) -> void:
	if action == &"discard":
		unsaved_dialog.hide()
		exit_settings()


func _on_unsaved_dialog_cancelled() -> void:
	back_button.grab_focus()

func _unhandled_input(event: InputEvent) -> void:
	if listening_row != null:
		return

	if display_preview_active:
		return

	if unsaved_dialog.visible:
		return

	if event.is_action_pressed("pause"):
		get_viewport().set_input_as_handled()
		request_back()

func display_settings_changed() -> bool:
	var selected_mode: int = (
		window_mode_option.get_selected_id()
	)

	var selected_resolution: Vector2i = (
		get_selected_resolution()
	)

	if selected_mode != SettingsManager.window_mode:
		return true

	if selected_mode == DisplayServer.WINDOW_MODE_WINDOWED:
		return (
			selected_resolution
			!= SettingsManager.window_resolution
		)

	return false

func request_apply(should_exit: bool) -> void:
	if display_preview_active:
		return

	if listening_row != null:
		return

	if display_settings_changed():
		start_display_preview(should_exit)
		return

	if apply_changes() and should_exit:
		exit_settings()

func start_display_preview(should_exit: bool) -> void:
	display_preview_active = true
	exit_after_confirmation = should_exit

	original_window_mode = DisplayServer.window_get_mode()
	original_window_size = DisplayServer.window_get_size()
	original_window_position = DisplayServer.window_get_position()

	var selected_mode: int = (
		window_mode_option.get_selected_id()
	)

	var selected_resolution: Vector2i = (
		get_selected_resolution()
	)

	SettingsManager.preview_display_settings(
		selected_mode,
		selected_resolution
	)

	await get_tree().process_frame

	if not display_preview_active:
		return

	if selected_mode == DisplayServer.WINDOW_MODE_WINDOWED:
		SettingsManager.set_runtime_window_resolution(
			SettingsManager.resolve_window_resolution(
				selected_resolution
			)
		)

	display_deadline_ms = (
		Time.get_ticks_msec()
		+ DISPLAY_CONFIRMATION_SECONDS * 1000
	)

	update_display_countdown()

	display_dialog.popup_centered(
		Vector2i(520, 180)
	)

	display_dialog.get_cancel_button().grab_focus()

	revert_timer.start()

func update_display_countdown() -> void:
	var remaining_ms: int = (
		display_deadline_ms - Time.get_ticks_msec()
	)

	var seconds_remaining: int = maxi(
		0,
		ceili(remaining_ms / 1000.0)
	)

	display_dialog.dialog_text = (
		"Your display settings will revert in %d seconds."
		% seconds_remaining
	)


func _on_revert_timer_timeout() -> void:
	if not display_preview_active:
		revert_timer.stop()
		return

	if Time.get_ticks_msec() >= display_deadline_ms:
		_on_display_reverted()
		return

	update_display_countdown()

func _on_display_confirmed() -> void:
	if not display_preview_active:
		return

	if Time.get_ticks_msec() >= display_deadline_ms:
		_on_display_reverted()
		return

	revert_timer.stop()

	display_dialog.hide()

	display_preview_active = false

	var should_exit: bool = exit_after_confirmation
	exit_after_confirmation = false

	var success: bool = apply_changes()

	if not success:
		if display_settings_changed():
			restore_original_display()

		return

	if should_exit:
		exit_settings()
	else:
		back_button.grab_focus()

func _on_display_reverted() -> void:
	if not display_preview_active:
		return

	revert_timer.stop()

	display_dialog.hide()

	display_preview_active = false
	exit_after_confirmation = false

	restore_original_display()

	var mode_index: int = (
		window_mode_option.get_item_index(
			SettingsManager.window_mode
		)
	)

	if mode_index >= 0:
		window_mode_option.select(mode_index)

	setup_resolution_options(
		SettingsManager.window_resolution
	)

	refresh_controls()

	status_label.text = (
		"Display settings reverted. Other changes are unsaved."
		if has_unsaved_changes
		else "Display settings reverted."
	)

	back_button.grab_focus()

func restore_original_display() -> void:
	SettingsManager.set_runtime_window_mode(
		original_window_mode
	)

	if original_window_mode == (
		DisplayServer.WINDOW_MODE_WINDOWED
	):
		DisplayServer.window_set_size(
			original_window_size
		)

		DisplayServer.window_set_position(
			original_window_position
		)

func _on_hud_pressed() -> void:
	show_category(hud_page, hud_button)


func setup_hud_controls() -> void:
	speed_units_option.clear()

	for unit_id in SettingsManager.SPEED_UNIT_OPTIONS:
		speed_units_option.add_item(
			SettingsManager.SPEED_UNIT_OPTIONS[unit_id],
			unit_id
		)

	load_hud_controls()

	race_hud_toggle.toggled.connect(_on_hud_toggle_changed)
	speed_hud_toggle.toggled.connect(_on_hud_toggle_changed)
	crosshair_toggle.toggled.connect(_on_hud_toggle_changed)
	tutorials_toggle.toggled.connect(_on_hud_toggle_changed)
	split_times_toggle.toggled.connect(_on_hud_toggle_changed)
	input_display_toggle.toggled.connect(_on_hud_toggle_changed)

	speed_units_option.item_selected.connect(
		_on_speed_units_changed
	)

	hud_opacity_slider.value_changed.connect(
		_on_hud_slider_changed
	)

	hud_scale_slider.value_changed.connect(
		_on_hud_slider_changed
	)

func load_hud_controls() -> void:
	race_hud_toggle.set_pressed_no_signal(
		SettingsManager.show_race_hud
	)

	speed_hud_toggle.set_pressed_no_signal(
		SettingsManager.show_speed_hud
	)

	crosshair_toggle.set_pressed_no_signal(
		SettingsManager.show_crosshair
	)

	tutorials_toggle.set_pressed_no_signal(
		SettingsManager.show_tutorials
	)

	split_times_toggle.set_pressed_no_signal(
		SettingsManager.show_split_times
	)

	input_display_toggle.set_pressed_no_signal(
		SettingsManager.show_input_display
	)

	speed_units_option.select(
		speed_units_option.get_item_index(
			SettingsManager.speed_unit
		)
	)

	hud_opacity_slider.set_value_no_signal(
		SettingsManager.hud_opacity
	)

	hud_scale_slider.set_value_no_signal(
		SettingsManager.hud_scale
	)

func _on_hud_toggle_changed(_enabled: bool) -> void:
	refresh_controls()


func _on_hud_slider_changed(_value: float) -> void:
	refresh_controls()


func _on_speed_units_changed(_index: int) -> void:
	refresh_controls()

func hud_settings_changed() -> bool:
	return (
		race_hud_toggle.button_pressed
			!= SettingsManager.show_race_hud

		or speed_hud_toggle.button_pressed
			!= SettingsManager.show_speed_hud

		or crosshair_toggle.button_pressed
			!= SettingsManager.show_crosshair

		or tutorials_toggle.button_pressed
			!= SettingsManager.show_tutorials

		or split_times_toggle.button_pressed
			!= SettingsManager.show_split_times

		or input_display_toggle.button_pressed
			!= SettingsManager.show_input_display

		or speed_units_option.get_selected_id()
			!= SettingsManager.speed_unit

		or not is_equal_approx(
			hud_opacity_slider.value,
			SettingsManager.hud_opacity
		)

		or not is_equal_approx(
			hud_scale_slider.value,
			SettingsManager.hud_scale
		)
	)

func reset_hud_controls() -> void:
	race_hud_toggle.set_pressed_no_signal(
		SettingsManager.DEFAULT_SHOW_RACE_HUD
	)

	speed_hud_toggle.set_pressed_no_signal(
		SettingsManager.DEFAULT_SHOW_SPEED_HUD
	)

	crosshair_toggle.set_pressed_no_signal(
		SettingsManager.DEFAULT_SHOW_CROSSHAIR
	)

	tutorials_toggle.set_pressed_no_signal(
		SettingsManager.DEFAULT_SHOW_TUTORIALS
	)

	split_times_toggle.set_pressed_no_signal(
		SettingsManager.DEFAULT_SHOW_SPLIT_TIMES
	)

	input_display_toggle.set_pressed_no_signal(
		SettingsManager.DEFAULT_SHOW_INPUT_DISPLAY
	)

	speed_units_option.select(
		speed_units_option.get_item_index(
			SettingsManager.DEFAULT_SPEED_UNIT
		)
	)

	hud_opacity_slider.set_value_no_signal(
		SettingsManager.DEFAULT_HUD_OPACITY
	)

	hud_scale_slider.set_value_no_signal(
		SettingsManager.DEFAULT_HUD_SCALE
	)

func get_current_hud_settings() -> Dictionary:
	return {
		"show_race_hud": SettingsManager.show_race_hud,
		"show_speed_hud": SettingsManager.show_speed_hud,
		"show_crosshair": SettingsManager.show_crosshair,
		"show_tutorials": SettingsManager.show_tutorials,
		"show_split_times": SettingsManager.show_split_times,
		"show_input_display": SettingsManager.show_input_display,
		"speed_unit": SettingsManager.speed_unit,
		"hud_opacity": SettingsManager.hud_opacity,
		"hud_scale": SettingsManager.hud_scale
	}

func apply_hud_controls() -> void:
	SettingsManager.show_race_hud = (
		race_hud_toggle.button_pressed
	)

	SettingsManager.show_speed_hud = (
		speed_hud_toggle.button_pressed
	)

	SettingsManager.show_crosshair = (
		crosshair_toggle.button_pressed
	)

	SettingsManager.show_tutorials = (
		tutorials_toggle.button_pressed
	)

	SettingsManager.show_split_times = (
		split_times_toggle.button_pressed
	)

	SettingsManager.show_input_display = (
		input_display_toggle.button_pressed
	)

	SettingsManager.speed_unit = (
		speed_units_option.get_selected_id()
	)

	SettingsManager.hud_opacity = hud_opacity_slider.value
	SettingsManager.hud_scale = hud_scale_slider.value

func restore_hud_settings(previous: Dictionary) -> void:
	for setting in previous:
		SettingsManager.set(
			setting,
			previous[setting]
		)

func _on_accessibility_pressed() -> void:
	show_category(
		accessibility_page,
		accessibility_button
	)


func setup_accessibility_controls() -> void:
	crosshair_colour_option.clear()
	grapple_mode_option.clear()
	slide_mode_option.clear()

	for colour_id in SettingsManager.CROSSHAIR_COLOUR_OPTIONS:
		crosshair_colour_option.add_item(
			SettingsManager.CROSSHAIR_COLOUR_OPTIONS[colour_id],
			colour_id
		)

	for mode_id in SettingsManager.ACTION_INPUT_MODE_OPTIONS:
		var mode_name: String = (
			SettingsManager.ACTION_INPUT_MODE_OPTIONS[mode_id]
		)

		grapple_mode_option.add_item(mode_name, mode_id)
		slide_mode_option.add_item(mode_name, mode_id)

	load_accessibility_controls()

	reduce_flashes_toggle.toggled.connect(
		_on_accessibility_toggle_changed
	)

	reduce_motion_toggle.toggled.connect(
		_on_accessibility_toggle_changed
	)

	high_contrast_toggle.toggled.connect(
		_on_accessibility_toggle_changed
	)

	crosshair_colour_option.item_selected.connect(
		_on_accessibility_option_changed
	)

	grapple_mode_option.item_selected.connect(
		_on_accessibility_option_changed
	)

	slide_mode_option.item_selected.connect(
		_on_accessibility_option_changed
	)

	crosshair_size_slider.value_changed.connect(
		_on_accessibility_slider_changed
	)

	tutorial_duration_slider.value_changed.connect(
		_on_accessibility_slider_changed
	)

func load_accessibility_controls() -> void:
	reduce_flashes_toggle.set_pressed_no_signal(
		SettingsManager.reduce_flashes
	)

	reduce_motion_toggle.set_pressed_no_signal(
		SettingsManager.reduce_motion
	)

	high_contrast_toggle.set_pressed_no_signal(
		SettingsManager.high_contrast
	)

	crosshair_colour_option.select(
		crosshair_colour_option.get_item_index(
			SettingsManager.crosshair_colour
		)
	)

	crosshair_size_slider.set_value_no_signal(
		SettingsManager.crosshair_size
	)

	grapple_mode_option.select(
		grapple_mode_option.get_item_index(
			SettingsManager.grapple_mode
		)
	)

	slide_mode_option.select(
		slide_mode_option.get_item_index(
			SettingsManager.slide_mode
		)
	)

	tutorial_duration_slider.set_value_no_signal(
		SettingsManager.tutorial_duration
	)

func _on_accessibility_toggle_changed(
	_enabled: bool
) -> void:
	refresh_controls()


func _on_accessibility_option_changed(
	_index: int
) -> void:
	refresh_controls()


func _on_accessibility_slider_changed(
	_value: float
) -> void:
	refresh_controls()

func accessibility_settings_changed() -> bool:
	return (
		reduce_flashes_toggle.button_pressed
			!= SettingsManager.reduce_flashes

		or reduce_motion_toggle.button_pressed
			!= SettingsManager.reduce_motion

		or high_contrast_toggle.button_pressed
			!= SettingsManager.high_contrast

		or crosshair_colour_option.get_selected_id()
			!= SettingsManager.crosshair_colour

		or not is_equal_approx(
			crosshair_size_slider.value,
			SettingsManager.crosshair_size
		)

		or grapple_mode_option.get_selected_id()
			!= SettingsManager.grapple_mode

		or slide_mode_option.get_selected_id()
			!= SettingsManager.slide_mode

		or not is_equal_approx(
			tutorial_duration_slider.value,
			SettingsManager.tutorial_duration
		)
	)

func reset_accessibility_controls() -> void:
	reduce_flashes_toggle.set_pressed_no_signal(
		SettingsManager.DEFAULT_REDUCE_FLASHES
	)

	reduce_motion_toggle.set_pressed_no_signal(
		SettingsManager.DEFAULT_REDUCE_MOTION
	)

	high_contrast_toggle.set_pressed_no_signal(
		SettingsManager.DEFAULT_HIGH_CONTRAST
	)

	crosshair_colour_option.select(
		crosshair_colour_option.get_item_index(
			SettingsManager.DEFAULT_CROSSHAIR_COLOUR
		)
	)

	crosshair_size_slider.set_value_no_signal(
		SettingsManager.DEFAULT_CROSSHAIR_SIZE
	)

	grapple_mode_option.select(
		grapple_mode_option.get_item_index(
			SettingsManager.DEFAULT_GRAPPLE_MODE
		)
	)

	slide_mode_option.select(
		slide_mode_option.get_item_index(
			SettingsManager.DEFAULT_SLIDE_MODE
		)
	)

	tutorial_duration_slider.set_value_no_signal(
		SettingsManager.DEFAULT_TUTORIAL_DURATION
	)

func get_current_accessibility_settings() -> Dictionary:
	return {
		"reduce_flashes": SettingsManager.reduce_flashes,
		"reduce_motion": SettingsManager.reduce_motion,
		"high_contrast": SettingsManager.high_contrast,
		"crosshair_colour": SettingsManager.crosshair_colour,
		"crosshair_size": SettingsManager.crosshair_size,
		"grapple_mode": SettingsManager.grapple_mode,
		"slide_mode": SettingsManager.slide_mode,
		"tutorial_duration": SettingsManager.tutorial_duration
	}

func apply_accessibility_controls() -> void:
	SettingsManager.reduce_flashes = (
		reduce_flashes_toggle.button_pressed
	)

	SettingsManager.reduce_motion = (
		reduce_motion_toggle.button_pressed
	)

	SettingsManager.high_contrast = (
		high_contrast_toggle.button_pressed
	)

	SettingsManager.crosshair_colour = (
		crosshair_colour_option.get_selected_id()
	)

	SettingsManager.crosshair_size = (
		crosshair_size_slider.value
	)

	SettingsManager.grapple_mode = (
		grapple_mode_option.get_selected_id()
	)

	SettingsManager.slide_mode = (
		slide_mode_option.get_selected_id()
	)

	SettingsManager.tutorial_duration = (
		tutorial_duration_slider.value
	)

func restore_accessibility_settings(
	previous: Dictionary
) -> void:
	for setting in previous:
		SettingsManager.set(
			setting,
			previous[setting]
		)

func setup_accessibility_tooltips() -> void:
	reduce_flashes_toggle.tooltip_text = (
		"Reduces the intensity of flashing visual effects."
	)

	reduce_motion_toggle.tooltip_text = (
		"Disables additional camera movement effects "
		+ "without changing your saved camera strength."
	)

	high_contrast_toggle.tooltip_text = (
		"Adds a contrasting outline to the crosshair."
	)

	crosshair_colour_option.tooltip_text = (
		"Changes the colour of the main crosshair."
	)

	crosshair_size_slider.tooltip_text = (
		"Adjusts the crosshair size independently "
		+ "of the HUD scale setting."
	)

	grapple_mode_option.tooltip_text = (
		"Hold to remain attached or press once "
		+ "to attach and again to release."
	)

	slide_mode_option.tooltip_text = (
		"Choose whether sliding requires holding "
		+ "or tapping the slide button."
	)

	tutorial_duration_slider.tooltip_text = (
		"Adjusts how long tutorial prompts remain visible."
	)
