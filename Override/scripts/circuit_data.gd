class_name CircuitData
extends Resource

@export_group("Circuit")
@export var circuit_number: int = 1
@export var track_id: String = ""
@export var display_name: String = ""
@export var race_scene: PackedScene
@export var preview_image: Texture2D

@export_group("Race Configuration")
@export var total_laps: int = 3
@export var total_checkpoints: int = 3

@export_group("Medal Targets")
@export var bronze_time: float = 150.0
@export var silver_time: float = 120.0
@export var gold_time: float = 108.0


func get_record_key() -> String:
	return "%s_%d_laps" % [track_id, total_laps]
