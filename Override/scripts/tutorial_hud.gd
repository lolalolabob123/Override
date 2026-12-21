extends CanvasLayer

@export_group("Tutorial Settings")
@export var tutorials_enabled: bool = true
@export var show_startup_prompt: bool = true
@export var fade_in_duration: float = 0.15
@export var fade_out_duration: float = 0.25

@onready var prompt_panel: PanelContainer = $Root/PromptPosition/PromptPanel
@onready var prompt_label: Label = $Root/PromptPosition/PromptPanel/Padding/PromptLabel

var prompt_tween: Tween


func _ready() -> void:
	prompt_panel.hide()

	if show_startup_prompt:
		show_prompt(
			"W A S D — Move  •  Mouse — Look",
			5.0
		)


func show_prompt(message: String, duration: float = 4.0) -> void:
	if not tutorials_enabled:
		return

	if prompt_tween != null and prompt_tween.is_valid():
		prompt_tween.kill()

	prompt_label.text = message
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
