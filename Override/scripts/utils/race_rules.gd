class_name RaceRules
extends RefCounted


static func get_record_key(
	track_id: String,
	total_laps: int
) -> String:
	return "%s_%d_laps" % [
		track_id,
		total_laps
	]


static func get_medal_name(
	time: float,
	bronze_time: float,
	silver_time: float,
	gold_time: float
) -> String:
	if not is_finite(time) or time <= 0.0:
		return "NONE"

	if gold_time > 0.0 and time <= gold_time:
		return "GOLD"

	if silver_time > 0.0 and time <= silver_time:
		return "SILVER"

	if bronze_time > 0.0 and time <= bronze_time:
		return "BRONZE"

	return "NONE"
