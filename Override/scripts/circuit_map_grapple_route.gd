class_name CircuitMapGrappleRoute
extends Node

@export var route_points: Array[Node3D] = []


func _ready() -> void:
	add_to_group("circuit_map_grapple_route")
