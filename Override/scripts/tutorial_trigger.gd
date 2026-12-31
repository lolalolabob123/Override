extends Area3D

@export_group("Tutorial Settings")
@export var tutorial_hud: TutorialHUD
@export_multiline var message: String = "{jump} — Jump"
@export var display_duration: float = 4.0
@export var trigger_once: bool = true

var has_triggered: bool = false


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node3D) -> void:
	if not body.is_in_group("player"):
		return

	if trigger_once and has_triggered:
		return

	if not is_instance_valid(tutorial_hud):
		return

	if not tutorial_hud.tutorials_enabled:
		return
	
	tutorial_hud.show_prompt(
		message,
		display_duration
	)

	has_triggered = true
