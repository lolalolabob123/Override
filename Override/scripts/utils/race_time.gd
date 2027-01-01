class_name RaceTime
extends RefCounted


static func format_seconds(time: float) -> String:
	if not is_finite(time) or time < 0.0:
		return "--:--.---"

	var total_ms: int = roundi(time * 1000.0)

	var minutes: int = floori(total_ms / 60000.0)
	var seconds: int = floori((total_ms % 60000) / 1000.0)
	var milliseconds: int = total_ms % 1000

	return "%02d:%02d.%03d" % [
		minutes,
		seconds,
		milliseconds
	]
