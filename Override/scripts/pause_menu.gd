extends CanvasLayer

const SETTINGS_SCENE: PackedScene = preload(
	"res://scenes/ui/settings_menu.tscn"
)

@export var race_manager: Node

@onready var overlay: Control = $Overlay

@onready var content: VBoxContainer = (
	$Overlay/Center/Panel/Margin/Content
)

@onready var resume_button: Button = (
	content.get_node("ResumeButton")
)

@onready var settings_button: Button = (
	content.get_node("SettingsButton")
)

@onready var restart_button: Button = (
	content.get_node("RestartButton")
)

@onready var main_menu_button: Button = (
	content.get_node("MainMenuButton")
)

var previous_mouse_mode: Input.MouseMode
var settings_menu = null

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS

	overlay.hide()

	resume_button.pressed.connect(resume_game)

	settings_button.disabled = false
	settings_button.pressed.connect(open_settings)
	restart_button.disabled = not is_instance_valid(
		race_manager
	)

	restart_button.pressed.connect(restart_race)

	main_menu_button.disabled = false
	main_menu_button.pressed.connect(return_to_main_menu)
	
	print("PAUSE MENU READY | ", get_path())


func _input(event: InputEvent) -> void:
	if KeybindManager.is_rebinding:
		return
	
	if (
		get_tree().paused
		and not overlay.visible
		and not is_instance_valid(settings_menu)
	):
		return

	if event.is_action_pressed("pause"):
		if is_instance_valid(settings_menu):
			close_settings()

		elif overlay.visible:
			resume_game()

		elif not get_tree().paused:
			pause_game()

		get_viewport().set_input_as_handled()

func pause_game() -> void:
	previous_mouse_mode = Input.mouse_mode

	get_tree().paused = true

	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

	overlay.show()

	resume_button.grab_focus()


func resume_game() -> void:
	overlay.hide()

	get_tree().paused = false

	Input.mouse_mode = previous_mouse_mode

func open_settings() -> void:
	if is_instance_valid(settings_menu):
		return

	settings_menu = SETTINGS_SCENE.instantiate()
	settings_menu.opened_from_pause = true

	settings_menu.process_mode = Node.PROCESS_MODE_ALWAYS

	settings_menu.back_requested.connect(close_settings)

	overlay.hide()

	add_child(settings_menu)


func close_settings() -> void:
	if not is_instance_valid(settings_menu):
		return

	settings_menu.hide()
	settings_menu.queue_free()
	settings_menu = null

	overlay.show()

	settings_button.grab_focus()

func restart_race() -> void:
	if not is_instance_valid(race_manager):
		push_error("RaceManager has not been assigned.")
		return

	resume_game()

	race_manager.reset_race()

func return_to_main_menu() -> void:
	var tree := get_tree()

	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

	tree.paused = false

	var error := tree.change_scene_to_file(
		"res://scenes/ui/main_menu.tscn"
	)

	if error != OK:
		tree.paused = true
		push_error("Unable to load main menu.")
