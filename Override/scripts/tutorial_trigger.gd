extends Area3D

@export_group("Tutorial Settings")
@export var tutorial_hud: TutorialHUD
@export_multiline var message: String = "SPACE — Jump"
@export var display_duration: float = 4.0
@export var trigger_once: bool = true

var has_triggered: bool = false


func _ready() -> void:
	print("TUTORIAL READY | ", name, " | Position: ", global_position)
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node3D) -> void:
	print("TUTORIAL ENTERED | ", name, " | Body: ", body.name)
	
	if not body.is_in_group("player"):
		return

	if trigger_once and has_triggered:
		return

	if not is_instance_valid(tutorial_hud):
		return

	if not tutorial_hud.tutorials_enabled:
		return
	
	print("TUTORIAL DISPLAYED | ", name)
	
	tutorial_hud.show_prompt(
		message,
		display_duration
	)

	has_triggered = true
