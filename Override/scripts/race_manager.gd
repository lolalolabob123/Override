extends Node

enum RaceState {
	WAITING,
	RACING,
	FINISHED
}

enum Medal {
	NONE,
	BRONZE,
	SILVER,
	GOLD
}

signal race_started
signal race_finished(final_time: float)
signal race_reset
signal checkpoint_reached(checkpoint_index: int)
signal lap_completed(lap_number: int, lap_time: float)
signal section_completed(
	lap_number: int,
	section_index: int,
	section_time: float
)

@export var track_id: String = "movement_test"
@export var circuit_data: CircuitData
@export var total_checkpoints: int = 3
@export_range(1, 10) var total_laps: int = 3

@export_group("Medal Targets")
@export_range(1, 10) var medal_laps: int = 3
@export var bronze_medal_time: float = 0.0
@export var silver_medal_time: float = 0.0
@export var gold_medal_time: float = 0.0

var race_state: RaceState = RaceState.WAITING
var elapsed_time: float = 0.0
var next_checkpoint: int = 1
var current_lap: int = 1
var lap_start_time: float = 0.0
var lap_times: Array[float] = []
var section_start_time: float = 0.0
var section_times: Array[float] = []
var last_section_time: float = -1.0
var last_section_index: int = 0
var has_checkpoint_spawn: bool = false
var checkpoint_spawn: Transform3D = Transform3D.IDENTITY
var personal_best: float = -1.0
var personal_best_save_failed: bool = false
var previous_personal_best: float = -1.0
var is_new_personal_best: bool = false
var section_bests: Dictionary = {}

var last_section_best: float = -1.0
var last_section_delta: float = 0.0

var has_section_comparison: bool = false
var is_new_section_best: bool = false

var checkpoint_respawn_count: int = 0

func _enter_tree() -> void:
	if circuit_data == null:
		return

	track_id = circuit_data.track_id
	total_checkpoints = circuit_data.total_checkpoints
	total_laps = circuit_data.total_laps

	medal_laps = circuit_data.total_laps

	bronze_medal_time = circuit_data.bronze_time
	silver_medal_time = circuit_data.silver_time
	gold_medal_time = circuit_data.gold_time

func _physics_process(delta: float) -> void:
	if race_state == RaceState.RACING:
		elapsed_time += delta

func start_race() -> void:
	if race_state != RaceState.WAITING:
		return

	elapsed_time = 0.0
	next_checkpoint = 1

	current_lap = 1
	checkpoint_respawn_count = 0
	lap_start_time = 0.0
	lap_times.clear()
	reset_section_timing()
	
	section_bests = SaveManager.get_section_bests(
		get_record_key()
	)
	
	has_checkpoint_spawn = false
	checkpoint_spawn = Transform3D.IDENTITY

	race_state = RaceState.RACING
	race_started.emit()

func finish_race() -> void:
	if race_state != RaceState.RACING:
		return

	if not all_checkpoints_completed():
		return

	race_state = RaceState.FINISHED

	update_race_records()
	print_verbose("MEDAL | ", Medal.keys()[get_medal_for_time(elapsed_time)])

	race_finished.emit(elapsed_time)

func reset_race() -> void:
	elapsed_time = 0.0
	next_checkpoint = 1

	current_lap = 1
	checkpoint_respawn_count = 0
	lap_start_time = 0.0
	lap_times.clear()
	reset_section_timing()
	
	has_checkpoint_spawn = false
	checkpoint_spawn = Transform3D.IDENTITY
	
	race_state = RaceState.WAITING
	
	is_new_personal_best = false
	previous_personal_best = -1.0
	personal_best_save_failed = false

	race_reset.emit()

func get_formatted_time() -> String:
	return format_time(elapsed_time)


func format_time(time: float) -> String:
	var total_ms: int = roundi(maxf(time, 0.0) * 1000.0)

	var minutes: int = floori(total_ms / 60000.0)
	var seconds: int = floori((total_ms % 60000) / 1000.0)
	var milliseconds: int = total_ms % 1000

	return "%02d:%02d.%03d" % [
		minutes,
		seconds,
		milliseconds
	]

func reach_checkpoint(
	checkpoint_index: int,
	spawn: Transform3D
) -> void:
	print_verbose(
		"CHECKPOINT ATTEMPT",
		" | Received: ", checkpoint_index,
		" | Expected: ", next_checkpoint,
		" | Lap: ", current_lap,
		" | Race state: ", race_state
	)

	if race_state != RaceState.RACING:
		print_verbose("CHECKPOINT REJECTED | Race not running")
		return

	if checkpoint_index != next_checkpoint:
		print_verbose("CHECKPOINT REJECTED | Incorrect sequence")
		return

	if checkpoint_index > total_checkpoints:
		print_verbose("CHECKPOINT REJECTED | Invalid index")
		return

	save_checkpoint_spawn(spawn)

	next_checkpoint += 1

	print_verbose(
		"CHECKPOINT ACCEPTED | ", checkpoint_index,
		" | Progress: ", next_checkpoint - 1,
		"/", total_checkpoints
	)

	complete_section(checkpoint_index)

	checkpoint_reached.emit(checkpoint_index)

func all_checkpoints_completed() -> bool:
	return next_checkpoint > total_checkpoints

func complete_lap() -> void:
	print_verbose(
		"LAP COMPLETION ATTEMPT",
		" | Lap: ", current_lap,
		" | Checkpoints: ", next_checkpoint - 1,
		"/", total_checkpoints
	)

	if race_state != RaceState.RACING:
		print_verbose("LAP REJECTED | Race not running")
		return

	if not all_checkpoints_completed():
		print_verbose(
			"LAP REJECTED | Missing checkpoint ",
			next_checkpoint
		)
		return

	print_verbose("LAP ACCEPTED | ", current_lap)
	
	complete_section(total_checkpoints + 1)

	var completed_lap := current_lap
	var lap_time := elapsed_time - lap_start_time

	lap_times.append(lap_time)

	if current_lap >= total_laps:
		finish_race()
		lap_completed.emit(completed_lap, lap_time)
		return

	current_lap += 1
	next_checkpoint = 1
	lap_start_time = elapsed_time

	lap_completed.emit(completed_lap, lap_time)


func cross_start_finish() -> void:
	match race_state:
		RaceState.WAITING:
			start_race()

		RaceState.RACING:
			complete_lap()

func save_checkpoint_spawn(spawn: Transform3D) -> void:
	checkpoint_spawn = spawn
	has_checkpoint_spawn = true

func get_record_key() -> String:
	return "%s_%d_laps" % [track_id, total_laps]

func update_race_records() -> void:
	var record_key := get_record_key()
	
	print_verbose("RACE RECORD KEY | ", record_key)

	personal_best_save_failed = false

	previous_personal_best = SaveManager.get_personal_best(
		record_key
	)

	personal_best = previous_personal_best

	is_new_personal_best = (
		previous_personal_best < 0.0
		or elapsed_time < previous_personal_best
	)

	var error := SaveManager.save_completed_race(
		record_key,
		elapsed_time,
		section_times,
		total_checkpoints + 1,
		total_laps
	)

	if error != OK:
		personal_best_save_failed = is_new_personal_best

		push_warning(
			"Unable to save completed race records: "
			+ str(error)
		)

		return

	personal_best = SaveManager.get_personal_best(
		record_key
	)

	section_bests = SaveManager.get_section_bests(
		record_key
	)

	print_verbose(
		"STORED SECTION BESTS | ",
		section_bests
	)

	print_verbose(
		"PB SPLITS STORED | ",
		SaveManager.get_personal_best_sections(
			record_key
		).size()
	)

func reset_section_timing() -> void:
	section_start_time = 0.0
	section_times.clear()

	last_section_time = -1.0
	last_section_index = 0
	
	last_section_best = -1.0
	last_section_delta = 0.0

	has_section_comparison = false
	is_new_section_best = false

func complete_section(section_index: int) -> void:
	var section_time := elapsed_time - section_start_time

	section_times.append(section_time)

	last_section_time = section_time
	last_section_index = section_index
	
	update_section_best(
	section_index,
	section_time
	)
	
	section_start_time = elapsed_time

	section_completed.emit(
		current_lap,
		section_index,
		section_time
	)

	print_verbose(
		"LAP %d | SECTION %d | %s" % [
			current_lap,
			section_index,
			format_time(section_time)
		]
	)

func update_section_best(
	section_index: int,
	section_time: float
) -> void:
	var previous_best: float = section_bests.get(
		section_index,
		-1.0
	)

	has_section_comparison = previous_best >= 0.0

	is_new_section_best = (
		not has_section_comparison
		or section_time < previous_best
	)

	last_section_delta = 0.0

	if has_section_comparison:
		last_section_delta = (
			section_time - previous_best
		)

	if is_new_section_best:
		section_bests[section_index] = section_time

	last_section_best = section_bests[section_index]

func register_checkpoint_respawn() -> void:
	if race_state != RaceState.RACING:
		return

	checkpoint_respawn_count += 1

	print_verbose(
		"CHECKPOINT RESPAWNS | ",
		checkpoint_respawn_count
	)

func get_medal_for_time(time: float) -> Medal:
	if time <= 0.0 or total_laps != medal_laps:
		return Medal.NONE

	if circuit_data != null:
		match circuit_data.get_medal_name(time):
			"GOLD":
				return Medal.GOLD

			"SILVER":
				return Medal.SILVER

			"BRONZE":
				return Medal.BRONZE

		return Medal.NONE

	if gold_medal_time > 0.0 and time <= gold_medal_time:
		return Medal.GOLD

	if silver_medal_time > 0.0 and time <= silver_medal_time:
		return Medal.SILVER

	if bronze_medal_time > 0.0 and time <= bronze_medal_time:
		return Medal.BRONZE

	return Medal.NONE

func get_medal_name(time: float) -> String:
	return str(Medal.keys()[get_medal_for_time(time)])

func get_next_medal_target(time: float) -> Dictionary:
	if time <= 0.0 or total_laps != medal_laps:
		return {}

	if bronze_medal_time > 0.0 and time > bronze_medal_time:
		return {
			"name": "BRONZE",
			"time": bronze_medal_time
		}

	if silver_medal_time > 0.0 and time > silver_medal_time:
		return {
			"name": "SILVER",
			"time": silver_medal_time
		}

	if gold_medal_time > 0.0 and time > gold_medal_time:
		return {
			"name": "GOLD",
			"time": gold_medal_time
		}

	return {}
