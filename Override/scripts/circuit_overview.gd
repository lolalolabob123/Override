extends HBoxContainer

@export var circuit_data: CircuitData

@onready var map_viewer = $MapColumn/CircuitMapViewer
@onready var section_details = $CircuitSectionDetails


func _ready() -> void:
	map_viewer.gate_selected.connect(
		_on_gate_selected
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

func _on_gate_selected(gate_index: int) -> void:
	section_details.show_gate(gate_index)

	var section_index: int = gate_index

	if gate_index == 0 and circuit_data != null:
		section_index = circuit_data.total_checkpoints + 1

	map_viewer.highlight_section(section_index)
