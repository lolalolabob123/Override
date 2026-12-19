extends Node3D

var status_material: StandardMaterial3D

@onready var status_lights: Array[MeshInstance3D] = [
	$LeftLight,
	$RightLight,
	$UpperLight,
	$LeftFrontLight,
	$RightFrontLight,
	$UpperFrontLight
]

@onready var checkpoint_label: Label3D = $CheckpointLabel


func _ready() -> void:
	status_material = StandardMaterial3D.new()

	status_material.shading_mode = (
		BaseMaterial3D.SHADING_MODE_UNSHADED
	)

	status_material.emission_enabled = true
	status_material.emission_energy_multiplier = 1.0

	for light in status_lights:
		light.material_override = status_material

	var inactive_color := Color("#82909F")

	status_material.albedo_color = inactive_color
	status_material.emission = inactive_color
	checkpoint_label.modulate = inactive_color


func set_status(color: Color, checkpoint_index: int) -> void:
	status_material.albedo_color = color
	status_material.emission = color

	checkpoint_label.modulate = color
	checkpoint_label.text = "%02d" % checkpoint_index
