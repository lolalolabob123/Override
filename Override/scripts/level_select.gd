extends Control

const CIRCUIT_CARD_SCENE = preload(
	"res://scenes/ui/circuit_card.tscn"
)

@export var circuits: Array[CircuitData] = []

var circuit: CircuitData
var circuit_cards: Array[CircuitCard] = []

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

@onready var circuit_list: VBoxContainer = (
	$PageMargin/Content/Body/CircuitListScroll/CircuitList
)

@onready var back_button: Button = (
	$PageMargin/Content/Header/BackButton
)

@onready var start_race_button: Button = (
	details.get_node("StartRaceButton")
)

@onready var theoretical_best_label: Label = (
	details.get_node("Stats/TheoreticalBest/Value")
)

func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

	back_button.pressed.connect(_on_back_pressed)

	start_race_button.pressed.connect(
		_on_start_race_pressed
	)

	start_race_button.disabled = true

	build_circuit_list()

	if not circuit_cards.is_empty():
		select_circuit(circuit_cards[0])
	else:
		circuit_overview.set_circuit(null)
		circuit_title.text = "NO CIRCUITS AVAILABLE"
		race_info.text = ""
		personal_best_label.text = "--:--.---"
		theoretical_best_label.text = "--:--.---"
		best_medal_label.text = "--"

	if not start_race_button.disabled:
		start_race_button.grab_focus()
	else:
		back_button.grab_focus()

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
	update_theoretical_best()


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


func _on_circuit_card_pressed(card: CircuitCard) -> void:
	select_circuit(card)

func select_circuit(card: CircuitCard) -> void:
	circuit = card.circuit_data

	for item in circuit_cards:
		item.set_pressed_no_signal(item == card)

	update_circuit_details()

	start_race_button.disabled = (
		circuit.race_scene_path.is_empty()
	)

func update_theoretical_best() -> void:
	theoretical_best_label.text = "--:--.---"

	if circuit == null:
		return

	var section_bests: Dictionary = (
		SaveManager.get_section_bests(
			circuit.get_record_key()
		)
	)

	var sections_per_lap: int = (
		circuit.total_checkpoints + 1
	)

	var theoretical_lap: float = 0.0

	for section_index in range(1, sections_per_lap + 1):
		var section_time: float = float(
			section_bests.get(section_index, -1.0)
		)

		if section_time <= 0.0 or not is_finite(section_time):
			return

		theoretical_lap += section_time

	var theoretical_race: float = (
		theoretical_lap * circuit.total_laps
	)

	theoretical_best_label.text = format_time(
		theoretical_race
	)

func build_circuit_list() -> void:
	for data in circuits:
		if data == null:
			continue

		var card := (
			CIRCUIT_CARD_SCENE.instantiate() as CircuitCard
		)

		card.toggle_mode = true
		card.set_pressed_no_signal(false)
		card.set_circuit(data)

		circuit_list.add_child(card)

		card.pressed.connect(
			_on_circuit_card_pressed.bind(card)
		)

		circuit_cards.append(card)
