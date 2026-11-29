extends CanvasLayer

@export var race_manager: Node

@onready var timer_label: Label = $Panel/Margin/Stats/Timer
@onready var checkpoint_label: Label = $Panel/Margin/Stats/CheckpointProgress
@onready var lap_label: Label = $Panel/Margin/Stats/LapProgress

func _process(_delta: float) -> void:
	if not is_instance_valid(race_manager):
		return

	timer_label.text = race_manager.get_formatted_time()

	checkpoint_label.text = "CHECKPOINTS: %d / %d" % [
		race_manager.next_checkpoint - 1,
		race_manager.total_checkpoints
	]
	
	if race_manager.race_state == 2:
		lap_label.text = "RACE COMPLETE"
		lap_label.modulate = Color("#39E887")
	else:
		lap_label.text = "LAP %d / %d" % [
			race_manager.current_lap,
			race_manager.total_laps
		]
		lap_label.modulate = Color.WHITE
