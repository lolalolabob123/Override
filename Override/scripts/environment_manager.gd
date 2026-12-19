extends Node

@export var race_manager: Node

var switch_snapshot: Dictionary = {}
var platform_snapshot: Dictionary = {}

var has_snapshot: bool = false

func _ready() -> void:
	if not is_instance_valid(race_manager):
		return

	race_manager.race_reset.connect(
		reset_environment
	)

	race_manager.race_started.connect(
		_on_race_started
	)

	race_manager.checkpoint_reached.connect(
		_on_checkpoint_reached
	)

	race_manager.lap_completed.connect(
		_on_lap_completed
	)

func reset_environment() -> void:
	var switches := get_tree().get_nodes_in_group(
		"track_switches"
	)

	for track_switch in switches:
		track_switch.reset_switch()

	var platforms := get_tree().get_nodes_in_group(
		"track_platforms"
	)

	for platform in platforms:
		platform.reset_platform()
	
	switch_snapshot.clear()
	platform_snapshot.clear()

	has_snapshot = false

func capture_snapshot() -> void:
	switch_snapshot.clear()
	platform_snapshot.clear()

	var switches := get_tree().get_nodes_in_group(
		"track_switches"
	)

	for track_switch in switches:
		switch_snapshot[track_switch.get_instance_id()] = (
			track_switch.get("is_active")
		)

	var platforms := get_tree().get_nodes_in_group(
		"track_platforms"
	)

	for platform in platforms:
		platform_snapshot[platform.get_instance_id()] = (
			platform.capture_state()
		)

	has_snapshot = true

func restore_snapshot() -> void:
	if not has_snapshot:
		reset_environment()
		return

	var switches := get_tree().get_nodes_in_group(
		"track_switches"
	)

	for track_switch in switches:
		var id := track_switch.get_instance_id()

		if switch_snapshot.has(id):
			track_switch.set_active(
				switch_snapshot[id]
			)

	var platforms := get_tree().get_nodes_in_group(
		"track_platforms"
	)

	for platform in platforms:
		var id := platform.get_instance_id()

		if platform_snapshot.has(id):
			platform.restore_state(
				platform_snapshot[id]
			)

func _on_checkpoint_reached(_index: int) -> void:
	capture_snapshot()


func _on_lap_completed(
	_lap_number: int,
	_lap_time: float
) -> void:
	if race_manager.race_state == 1:
		capture_snapshot()

func _on_race_started() -> void:
	reset_environment()
	capture_snapshot()
