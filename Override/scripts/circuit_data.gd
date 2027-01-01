class_name CircuitData
extends Resource

@export_group("Circuit")
@export var circuit_number: int = 1
@export var track_id: String = ""
@export var display_name: String = ""
@export_file("*.tscn") var race_scene_path: String
@export var preview_image: Texture2D
@export var map_scene: PackedScene

@export_group("Race Configuration")
@export var total_laps: int = 3
@export var total_checkpoints: int = 3

@export_group("Medal Targets")
@export var bronze_time: float = 150.0
@export var silver_time: float = 120.0
@export var gold_time: float = 108.0


func get_record_key() -> String:
	return RaceRules.get_record_key(
		track_id,
		total_laps
	)

func get_medal_name(time: float) -> String:
	return RaceRules.get_medal_name(
		time,
		bronze_time,
		silver_time,
		gold_time
	)

func get_medal_color(time: float) -> Color:
	match get_medal_name(time):
		"GOLD":
			return Color("#FFD34E")

		"SILVER":
			return Color("#C3CDD7")

		"BRONZE":
			return Color("#CD9B69")

	return Color("#82909F")
