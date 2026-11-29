extends Node

enum RaceState {
	WAITING,
	RACING,
	FINISHED
}

signal race_started
signal race_finished(final_time: float)
signal race_reset
signal checkpoint_reached(checkpoint_index: int)

@export var total_checkpoints: int = 3

var race_state: RaceState = RaceState.WAITING
var elapsed_time: float = 0.0
var next_checkpoint: int = 1

func _physics_process(delta: float) -> void:
	if race_state == RaceState.RACING:
		elapsed_time += delta

func start_race() -> void:
	if race_state != RaceState.WAITING:
		return

	elapsed_time = 0.0
	next_checkpoint = 1
	race_state = RaceState.RACING

	race_started.emit()

func finish_race() -> void:
	if race_state != RaceState.RACING:
		return

	if not all_checkpoints_completed():
		return

	race_state = RaceState.FINISHED
	race_finished.emit(elapsed_time)

func reset_race() -> void:
	elapsed_time = 0.0
	next_checkpoint = 1
	race_state = RaceState.WAITING

	race_reset.emit()

func get_formatted_time() -> String:
	var total_ms := int(elapsed_time * 1000.0)
	var minutes := total_ms / 60000
	var seconds := (total_ms / 1000) % 60
	var milliseconds := total_ms % 1000

	return "%02d:%02d.%03d" % [
		minutes,
		seconds,
		milliseconds
	]
	
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("restart_race"):
		reset_race()

func reach_checkpoint(checkpoint_index: int) -> void:
	if race_state != RaceState.RACING:
		return

	if checkpoint_index != next_checkpoint:
		return

	if checkpoint_index > total_checkpoints:
		return

	next_checkpoint += 1

	checkpoint_reached.emit(checkpoint_index)

func all_checkpoints_completed() -> bool:
	return next_checkpoint > total_checkpoints
