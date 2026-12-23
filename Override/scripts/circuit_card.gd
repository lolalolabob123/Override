class_name CircuitCard
extends Button

@export var circuit_data: CircuitData

@onready var circuit_index: Label = (
	$Margin/Content/CircuitIndex
)

@onready var circuit_name: Label = (
	$Margin/Content/CircuitName
)

@onready var medal_status: Label = (
	$Margin/Content/MedalStatus
)


func _ready() -> void:
	refresh_card()


func set_circuit(data: CircuitData) -> void:
	circuit_data = data

	if is_node_ready():
		refresh_card()


func refresh_card() -> void:
	if circuit_data == null:
		return

	circuit_index.text = "CIRCUIT %02d" % (
		circuit_data.circuit_number
	)

	circuit_name.text = circuit_data.display_name

	var personal_best := SaveManager.get_personal_best(
		circuit_data.get_record_key()
	)

	var medal_name := circuit_data.get_medal_name(
		personal_best
	)

	var medal_color := circuit_data.get_medal_color(
		personal_best
	)

	if personal_best < 0.0:
		medal_status.text = "NOT COMPLETED"

	elif medal_name == "NONE":
		medal_status.text = "COMPLETED"

	else:
		medal_status.text = medal_name + " MEDAL"

	medal_status.add_theme_color_override(
		"font_color",
		medal_color
	)
