extends Node

const SAVE_PATH: String = "user://race_records.cfg"

var records := ConfigFile.new()


func _ready() -> void:
	var error := records.load(SAVE_PATH)

	if error != OK and error != ERR_FILE_NOT_FOUND:
		push_warning("Unable to load race records.")


func get_personal_best(track_id: String) -> float:
	return float(
		records.get_value("personal_bests", track_id, -1.0)
	)


func save_personal_best(
	track_id: String,
	race_time: float
) -> void:
	records.set_value(
		"personal_bests",
		track_id,
		race_time
	)

	var error := records.save(SAVE_PATH)

	if error != OK:
		push_error("Unable to save race records.")
