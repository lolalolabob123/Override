extends CanvasLayer

@export var race_manager: Node

@onready var timer_label: Label = $Panel/Margin/Stats/Timer
@onready var checkpoint_label: Label = $Panel/Margin/Stats/CheckpointProgress

func _process(_delta: float) -> void:
	if not is_instance_valid(race_manager):
		return

	timer_label.text = race_manager.get_formatted_time()

	checkpoint_label.text = "CHECKPOINTS: %d / %d" % [
		race_manager.next_checkpoint - 1,
		race_manager.total_checkpoints
	]
