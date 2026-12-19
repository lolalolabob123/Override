extends Node

const SAVE_PATH: String = "user://race_records.cfg"
const BACKUP_PATH: String = "user://race_records_backup.cfg"
const TEMP_PATH: String = "user://race_records_temp.cfg"

var records := ConfigFile.new()

func _ready() -> void:
	var error := records.load(SAVE_PATH)

	if error == OK:
		return

	records.clear()

	if FileAccess.file_exists(BACKUP_PATH):
		var backup_error := records.load(BACKUP_PATH)

		if backup_error == OK:
			print("Race records recovered from backup.")
			return

		records.clear()
		push_warning("Unable to recover race records from backup.")

	if error != ERR_FILE_NOT_FOUND:
		push_warning("Unable to load race records.")


func get_personal_best(track_id: String) -> float:
	var value: Variant = records.get_value(
		"personal_bests",
		track_id,
		-1.0
	)

	if typeof(value) != TYPE_FLOAT and typeof(value) != TYPE_INT:
		return -1.0

	var best_time: float = float(value)

	if not is_finite(best_time) or best_time <= 0.0:
		return -1.0

	return best_time

func save_personal_best(
	track_id: String,
	race_time: float
) -> bool:

	if track_id.strip_edges().is_empty():
		push_warning("Cannot save a record without a track ID.")
		return false

	if not is_finite(race_time) or race_time <= 0.0:
		push_warning("Cannot save an invalid race time.")
		return false

	var previous_best: float = get_personal_best(track_id)

	if previous_best > 0.0 and race_time >= previous_best:
		return false

	var previous_value: Variant = null

	if records.has_section_key("personal_bests", track_id):
		previous_value = records.get_value(
			"personal_bests",
			track_id
		)

	records.set_value(
		"personal_bests",
		track_id,
		race_time
	)

	var error := save_records()

	if error != OK:
		records.set_value(
			"personal_bests",
			track_id,
			previous_value
		)

		push_error("Unable to save race records.")
		return false

	return true

func save_records() -> Error:
	var error := records.save(TEMP_PATH)

	if error != OK:
		return error

	var previous_records := ConfigFile.new()

	if previous_records.load(SAVE_PATH) == OK:
		var backup_error := previous_records.save(BACKUP_PATH)

		if backup_error != OK:
			return backup_error

	return DirAccess.rename_absolute(
		ProjectSettings.globalize_path(TEMP_PATH),
		ProjectSettings.globalize_path(SAVE_PATH)
	)
