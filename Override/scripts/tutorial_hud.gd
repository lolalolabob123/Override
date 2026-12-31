extends CanvasLayer
class_name TutorialHUD

@export_group("Tutorial Settings")
@export var tutorials_enabled: bool = true
@export var show_startup_prompt: bool = true
@export var fade_in_duration: float = 0.15
@export var fade_out_duration: float = 0.25
@export var minimum_display_time: float = 2.0

@onready var prompt_panel: PanelContainer = $Root/PromptPosition/PromptPanel
@onready var prompt_label: Label = $Root/PromptPosition/PromptPanel/Padding/PromptLabel
@onready var prompt_position: CenterContainer = (
	$Root/PromptPosition
)

var prompt_tween: Tween
var prompt_started_at: int = 0
var pending_prompt_tween: Tween
var current_prompt_template: String = ""

func _ready() -> void:
	prompt_panel.hide()
	
	SettingsManager.hud_settings_changed.connect(
		apply_hud_settings
	)

	prompt_position.resized.connect(
		update_tutorial_pivot
	)

	apply_hud_settings()

	KeybindManager.bindings_changed.connect(
		_refresh_prompt_text
	)
	
	SettingsManager.accessibility_settings_changed.connect(
		_refresh_prompt_text
	)

	if show_startup_prompt:
		show_prompt(
			"{move_forward}{move_left}{move_backward}{move_right} — Move  •  Mouse — Look  •  {jump} — Jump",
			5.0
		)

func _display_prompt(message: String, duration: float = 4.0) -> void:
	if not tutorials_enabled:
		return
	
	prompt_started_at = Time.get_ticks_msec()

	if prompt_tween != null and prompt_tween.is_valid():
		prompt_tween.kill()

	current_prompt_template = message
	_refresh_prompt_text()
	prompt_panel.modulate.a = 0.0
	prompt_panel.show()

	prompt_tween = create_tween()

	prompt_tween.tween_property(
		prompt_panel,
		"modulate:a",
		1.0,
		fade_in_duration
	)

	var adjusted_duration: float = (
		SettingsManager.get_adjusted_tutorial_duration(
			duration
		)
	)

	prompt_tween.tween_interval(adjusted_duration)

	prompt_tween.tween_property(
		prompt_panel,
		"modulate:a",
		0.0,
		fade_out_duration
	)

	prompt_tween.tween_callback(prompt_panel.hide)

func show_prompt(message: String, duration: float = 4.0) -> void:
	if not tutorials_enabled:
		return

	if pending_prompt_tween != null and pending_prompt_tween.is_valid():
		pending_prompt_tween.kill()

	var elapsed := float(
		Time.get_ticks_msec() - prompt_started_at
	) / 1000.0

	var adjusted_minimum: float = (
		SettingsManager.get_adjusted_tutorial_duration(
			minimum_display_time
		)
	)

	if prompt_panel.visible and elapsed < adjusted_minimum:
		pending_prompt_tween = create_tween()

		pending_prompt_tween.tween_interval(
			adjusted_minimum - elapsed
		)

		pending_prompt_tween.tween_callback(
			_display_prompt.bind(message, duration)
		)

		return

	_display_prompt(message, duration)

func _refresh_prompt_text() -> void:
	var message: String = current_prompt_template

	var slide_instruction: String = (
		"Press"
		if SettingsManager.is_slide_toggle()
		else "Hold"
	)

	var grapple_instruction: String = (
		"Press"
		if SettingsManager.is_grapple_toggle()
		else "Hold"
	)

	var grapple_release: String = (
		"Press again to detach"
		if SettingsManager.is_grapple_toggle()
		else "Release to detach"
	)

	message = message.replace(
		"{slide_instruction}",
		slide_instruction
	)

	message = message.replace(
		"{grapple_instruction}",
		grapple_instruction
	)

	message = message.replace(
		"{grapple_release}",
		grapple_release
	)

	prompt_label.text = KeybindManager.format_prompt(
		message
	)

func update_tutorial_pivot() -> void:
	prompt_position.pivot_offset = Vector2(
		prompt_position.size.x * 0.5,
		prompt_position.size.y
	)


func apply_hud_settings() -> void:
	tutorials_enabled = SettingsManager.show_tutorials

	prompt_position.modulate.a = (
		SettingsManager.hud_opacity
	)

	update_tutorial_pivot()

	prompt_position.scale = (
		Vector2.ONE * SettingsManager.hud_scale
	)

	if not tutorials_enabled:
		clear_active_prompt()


func clear_active_prompt() -> void:
	if prompt_tween != null and prompt_tween.is_valid():
		prompt_tween.kill()

	if (
		pending_prompt_tween != null
		and pending_prompt_tween.is_valid()
	):
		pending_prompt_tween.kill()

	prompt_panel.hide()

	current_prompt_template = ""
	prompt_started_at = 0
