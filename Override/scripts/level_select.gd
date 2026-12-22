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

@onready var circuit_preview: TextureRect = (
	details.get_node("PreviewFrame/CircuitPreview")
)


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

	if circuit == null:
		push_error("No circuit data assigned.")
		return

	update_circuit_details()


func update_circuit_details() -> void:
	circuit_title.text = circuit.display_name

	race_info.text = "%d LAPS · %d CHECKPOINTS PER LAP" % [
		circuit.total_laps,
		circuit.total_checkpoints
	]

	circuit_preview.texture = circuit.preview_image

	var personal_best: float = SaveManager.get_personal_best(
		circuit.get_record_key()
	)

	if personal_best < 0.0:
		personal_best_label.text = "--:--.---"
	else:
		personal_best_label.text = format_time(personal_best)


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
