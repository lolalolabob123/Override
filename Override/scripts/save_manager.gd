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

func is_valid_record_time(value: Variant) -> bool:
	if typeof(value) != TYPE_FLOAT and typeof(value) != TYPE_INT:
		return false

	var time: float = float(value)

	return is_finite(time) and time > 0.0


func get_section_bests(record_key: String) -> Dictionary:
	var stored: Variant = records.get_value(
		"section_bests",
		record_key,
		{}
	)

	var result: Dictionary = {}

	if typeof(stored) != TYPE_DICTIONARY:
		return result

	for index in stored:
		if typeof(index) != TYPE_INT:
			continue

		if index > 0 and is_valid_record_time(stored[index]):
			result[index] = float(stored[index])

	return result


func get_section_best(
	record_key: String,
	section_index: int
) -> float:
	var bests := get_section_bests(record_key)

	return float(bests.get(section_index, -1.0))


func get_personal_best_sections(
	record_key: String
) -> Array[float]:
	var result: Array[float] = []

	var stored: Variant = records.get_value(
		"personal_best_splits",
		record_key,
		{}
	)

	if typeof(stored) != TYPE_DICTIONARY:
		return result

	var saved_time: Variant = stored.get("race_time", -1.0)

	if not is_valid_record_time(saved_time):
		return result

	if float(saved_time) != get_personal_best(record_key):
		return result

	var times: Variant = stored.get("sections", [])

	if typeof(times) != TYPE_ARRAY:
		return result

	for time in times:
		if not is_valid_record_time(time):
			result.clear()
			return result

		result.append(float(time))

	return result

func save_completed_race(
	record_key: String,
	race_time: float,
	section_times: Array[float],
	sections_per_lap: int,
	race_laps: int
) -> Error:

	if record_key.strip_edges().is_empty():
		return ERR_INVALID_PARAMETER

	if not is_valid_record_time(race_time):
		return ERR_INVALID_PARAMETER

	if sections_per_lap <= 0 or race_laps <= 0:
		return ERR_INVALID_PARAMETER

	if section_times.size() != sections_per_lap * race_laps:
		return ERR_INVALID_PARAMETER

	for time in section_times:
		if not is_valid_record_time(time):
			return ERR_INVALID_PARAMETER

	var changes: Dictionary = {}

	var previous_best := get_personal_best(record_key)

	if previous_best < 0.0 or race_time < previous_best:
		changes["personal_bests"] = race_time

		changes["personal_best_splits"] = {
			"race_time": race_time,
			"sections": section_times.duplicate()
		}

	var bests := get_section_bests(record_key)
	var sections_changed: bool = false

	for i in range(section_times.size()):
		var section_index := (i % sections_per_lap) + 1

		var time := section_times[i]

		var previous_section_best: float = bests.get(
			section_index,
			-1.0
		)

		if previous_section_best < 0.0 or time < previous_section_best:
			bests[section_index] = time
			sections_changed = true

	if sections_changed:
		changes["section_bests"] = bests

	if changes.is_empty():
		return OK

	var previous_values: Dictionary = {}

	for section in changes:
		previous_values[section] = null

		if records.has_section_key(section, record_key):
			previous_values[section] = records.get_value(
				section,
				record_key
			)

		records.set_value(
			section,
			record_key,
			changes[section]
		)

	var error := save_records()

	if error != OK:
		for section in previous_values:
			records.set_value(
				section,
				record_key,
				previous_values[section]
			)

		push_error("Unable to save completed race records.")

	return error
