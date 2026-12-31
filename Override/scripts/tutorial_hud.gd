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

var prompt_tween: Tween
var prompt_started_at: int = 0
var pending_prompt_tween: Tween
var current_prompt_template: String = ""

func _ready() -> void:
	prompt_panel.hide()

	KeybindManager.bindings_changed.connect(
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

	prompt_tween.tween_interval(duration)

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

	if prompt_panel.visible and elapsed < minimum_display_time:
		pending_prompt_tween = create_tween()

		pending_prompt_tween.tween_interval(
			minimum_display_time - elapsed
		)

		pending_prompt_tween.tween_callback(
			_display_prompt.bind(message, duration)
		)

		return

	_display_prompt(message, duration)

func _refresh_prompt_text() -> void:
	prompt_label.text = KeybindManager.format_prompt(
		current_prompt_template
	)
