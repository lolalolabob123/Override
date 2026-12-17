@tool
extends Node3D

const BASE_LENGTH: float = 4.0
const MIN_LENGTH: float = 0.5

@export_range(0.5, 100.0, 0.1, "or_greater")
var pipe_length: float = BASE_LENGTH:
	set(value):
		pipe_length = maxf(value, MIN_LENGTH)

		if is_node_ready():
			apply_pipe_length()


func _ready() -> void:
	apply_pipe_length()


func apply_pipe_length() -> void:
	var model := get_node_or_null("Model") as Node3D
	var connection_end := get_node_or_null("ConnectionEnd") as Marker3D

	if model == null or connection_end == null:
		return

	var length_scale := pipe_length / BASE_LENGTH

	model.scale = Vector3(length_scale, 1.0, 1.0)

	connection_end.position = Vector3(pipe_length, 0.0, 0.0)
