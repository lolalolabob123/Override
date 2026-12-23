extends Control

@export var play_scene: PackedScene

@onready var play_button: Button = $MenuColumn/PlayButton
@onready var settings_button: Button = $MenuColumn/SettingsButton
@onready var quit_button: Button = $MenuColumn/QuitButton

func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

	play_button.pressed.connect(_on_play_pressed)
	settings_button.pressed.connect(_on_settings_pressed)
	quit_button.pressed.connect(_on_quit_pressed)

	settings_button.disabled = false

	play_button.grab_focus()

func _on_play_pressed() -> void:
	if play_scene == null:
		push_error("Play scene has not been assigned.")
		return

	get_tree().change_scene_to_packed(play_scene)

func _on_settings_pressed() -> void:
	get_tree().change_scene_to_file(
		"res://scenes/ui/settings_menu.tscn"
	)

func _on_quit_pressed() -> void:
	get_tree().quit()
