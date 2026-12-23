extends Control

@export var circuit: CircuitData

@onready var details: VBoxContainer = (
	$PageMargin/Content/Body/CircuitDetails/Margin/Content
)

@onready var circuit_title: Label = (
	details.get_node("CircuitTitle")
)

@onready var race_info: Label = (
	details.get_node("RaceInfo")
)

@onready var personal_best_label: Label = (
	details.get_node("Stats/PersonalBest/Value")
)

@onready var circuit_overview = (
	details.get_node("PreviewFrame/CircuitOverview")
)

@onready var best_medal_label: Label = (
	details.get_node("Stats/BestMedal/Value")
)

@onready var circuit_card: Button = (
	$PageMargin/Content/Body/CircuitList/TheComplexCard
)

@onready var card_medal_status: Label = (
	circuit_card.get_node("Margin/Content/MedalStatus")
)

@onready var back_button: Button = (
	$PageMargin/Content/Header/BackButton
)

@onready var start_race_button: Button = (
	details.get_node("StartRaceButton")
)

func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

	back_button.pressed.connect(_on_back_pressed)

	start_race_button.pressed.connect(
		_on_start_race_pressed
	)

	circuit_card.pressed.connect(
		_on_circuit_card_pressed
	)

	if circuit == null:
		start_race_button.disabled = true
		push_error("No circuit data assigned.")
		return

	update_circuit_details()

	circuit_card.set_pressed_no_signal(true)

	start_race_button.disabled = (
		circuit.race_scene_path.is_empty()
	)

	if not start_race_button.disabled:
		start_race_button.grab_focus()

func update_circuit_details() -> void:
	circuit_title.text = circuit.display_name

	race_info.text = "%d LAPS · %d CHECKPOINTS PER LAP" % [
		circuit.total_laps,
		circuit.total_checkpoints
	]

	circuit_overview.set_circuit(circuit)

	var personal_best: float = SaveManager.get_personal_best(
		circuit.get_record_key()
	)

	if personal_best < 0.0:
		personal_best_label.text = "--:--.---"
	else:
		personal_best_label.text = format_time(personal_best)
	
	update_medal_display(personal_best)


func format_time(seconds: float) -> String:
	var total_ms: int = roundi(seconds * 1000.0)

	var minutes: int = floori(total_ms / 60000.0)
	var secs: int = floori(total_ms / 1000.0) % 60
	var milliseconds: int = total_ms % 1000

	return "%02d:%02d.%03d" % [
		minutes,
		secs,
		milliseconds
	]

func update_medal_display(personal_best: float) -> void:
	var medal_name: String = circuit.get_medal_name(
		personal_best
	)

	var medal_color: Color = circuit.get_medal_color(
		personal_best
	)

	best_medal_label.text = medal_name

	best_medal_label.add_theme_color_override(
		"font_color",
		medal_color
	)

	if personal_best < 0.0:
		card_medal_status.text = "NOT COMPLETED"

	elif medal_name == "NONE":
		card_medal_status.text = "COMPLETED"

	else:
		card_medal_status.text = medal_name + " MEDAL"

	card_medal_status.add_theme_color_override(
		"font_color",
		medal_color
	)

func _on_back_pressed() -> void:
	get_tree().change_scene_to_file(
		"res://scenes/ui/main_menu.tscn"
	)


func _on_start_race_pressed() -> void:
	if circuit == null:
		return

	if circuit.race_scene_path.is_empty():
		return

	var result := get_tree().change_scene_to_file(
		circuit.race_scene_path
	)

	if result != OK:
		push_error("Failed to load circuit.")


func _on_circuit_card_pressed() -> void:
	circuit_card.set_pressed_no_signal(true)
