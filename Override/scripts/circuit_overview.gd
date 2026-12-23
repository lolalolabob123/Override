extends HBoxContainer

@export var circuit_data: CircuitData

@onready var map_viewer = $MapColumn/CircuitMapViewer
@onready var section_details = $CircuitSectionDetails


func _ready() -> void:
	map_viewer.gate_selected.connect(
		section_details.show_gate
	)

	set_circuit(circuit_data)


func set_circuit(data: CircuitData) -> void:
	circuit_data = data

	if not is_instance_valid(map_viewer):
		return

	section_details.set_circuit(circuit_data)

	if circuit_data == null:
		map_viewer.load_map(null)
		return

	map_viewer.load_map(circuit_data.map_scene)
