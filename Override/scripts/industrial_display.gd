extends Node3D

@onready var display_text: Label3D = $DisplayText

@onready var status_strip: MeshInstance3D = (
	$Model/Industrial_Display_01/Display_Status_Strip
)

var status_material: StandardMaterial3D


func _ready() -> void:
	status_material = StandardMaterial3D.new()
	status_material.roughness = 0.3
	status_material.emission_enabled = true
	status_material.emission_energy_multiplier = 1.5

	status_strip.material_override = status_material

	set_display(display_text.text, display_text.modulate)


func set_display(message: String, color: Color) -> void:
	display_text.text = message
	display_text.modulate = color

	if is_instance_valid(status_material):
		status_material.albedo_color = color
		status_material.emission = color
