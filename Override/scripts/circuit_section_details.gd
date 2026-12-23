extends PanelContainer

@export var circuit_data: CircuitData
@export var initial_gate_index: int = -1

@onready var section_title: Label = $Margin/Content/SectionTitle
@onready var section_route: Label = $Margin/Content/SectionRoute

@onready var best_value: Label = (
	$Margin/Content/Stats/BestSection/Value
)

@onready var pb_value: Label = (
	$Margin/Content/Stats/PBSection/Value
)

@onready var potential_saving: Label = (
	$Margin/Content/PotentialSaving
)


func _ready() -> void:
	show_gate(initial_gate_index)


func set_circuit(data: CircuitData) -> void:
	circuit_data = data

	if is_node_ready():
		clear_selection()


func show_gate(gate_index: int) -> void:
	if circuit_data == null or gate_index < 0:
		clear_selection()
		return

	if gate_index > circuit_data.total_checkpoints:
		clear_selection()
		return

	var section_index := gate_index

	if gate_index == 0:
		section_index = circuit_data.total_checkpoints + 1

	section_title.text = "SECTION %02d" % section_index

	section_route.text = get_section_route(section_index)

	var record_key := circuit_data.get_record_key()
	
	print("SECTION PANEL KEY | ", record_key)

	print(
		"AVAILABLE SECTION BESTS | ",
		SaveManager.get_section_bests(record_key)
	)

	var best_time := SaveManager.get_section_best(
		record_key,
		section_index
	)

	var pb_time := get_pb_section_time(
		record_key,
		section_index
	)
	
	var pb_section_total := get_pb_section_total(
		record_key,
		section_index
	)

	best_value.text = format_time(best_time)
	pb_value.text = format_time(pb_time)

	if best_time <= 0.0:
		potential_saving.text = (
			"Complete a race to record section times."
		)

	elif pb_time <= 0.0 or pb_section_total <= 0.0:
		potential_saving.text = (
			"No saved splits for personal best."
		)

	else:
		var ideal_section_total := (
			best_time * circuit_data.total_laps
		)

		var saving := maxf(
			pb_section_total - ideal_section_total,
			0.0
		)

		potential_saving.text = (
			"Potential race saving: %.3fs" % saving
		)


func get_section_route(section_index: int) -> String:
	if section_index == 1:
		return "Start → Checkpoint 01"

	if section_index == circuit_data.total_checkpoints + 1:
		return "Checkpoint %02d → Finish" % (
			circuit_data.total_checkpoints
		)

	return "Checkpoint %02d → Checkpoint %02d" % [
		section_index - 1,
		section_index
	]


func get_pb_section_time(
	record_key: String,
	section_index: int
) -> float:
	var times := SaveManager.get_personal_best_sections(
		record_key
	)

	var sections_per_lap := circuit_data.total_checkpoints + 1

	if times.size() != sections_per_lap * circuit_data.total_laps:
		return -1.0

	var best_time: float = -1.0

	for lap in range(circuit_data.total_laps):
		var index := lap * sections_per_lap + section_index - 1

		var time := times[index]

		if best_time < 0.0 or time < best_time:
			best_time = time

	return best_time

func get_pb_section_total(
	record_key: String,
	section_index: int
) -> float:
	var times := SaveManager.get_personal_best_sections(
		record_key
	)

	var sections_per_lap := (
		circuit_data.total_checkpoints + 1
	)

	if times.size() != sections_per_lap * circuit_data.total_laps:
		return -1.0

	var total_time: float = 0.0

	for lap in range(circuit_data.total_laps):
		var index := (
			lap * sections_per_lap
			+ section_index - 1
		)

		var time: float = float(times[index])

		if time <= 0.0 or not is_finite(time):
			return -1.0

		total_time += time

	return total_time

func format_time(time: float) -> String:
	if time <= 0.0:
		return "--:--.---"

	var total_ms := roundi(time * 1000.0)

	var minutes := floori(total_ms / 60000.0)
	var seconds := floori((total_ms % 60000) / 1000.0)
	var milliseconds := total_ms % 1000

	return "%02d:%02d.%03d" % [
		minutes,
		seconds,
		milliseconds
	]


func clear_selection() -> void:
	section_title.text = "SECTION DETAILS"

	section_route.text = "Select a checkpoint on the map."

	best_value.text = "--:--.---"
	pb_value.text = "--:--.---"

	potential_saving.text = ""
