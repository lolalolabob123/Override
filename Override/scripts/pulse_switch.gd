extends StaticBody3D

signal state_changed(active: bool)

@export var starts_active: bool = false
@export var purpose: String = "TRACK CONTROL"

@export_group("Appearance")
@export var inactive_color: Color = Color("#E88759")
@export var active_color: Color = Color("#39E887")

var is_active: bool = false
var indicator_material: StandardMaterial3D

@onready var indicator: MeshInstance3D = $Indicator
@onready var state_label: Label3D = $StateLabel
@onready var purpose_label: Label3D = $PurposeLabel


func _ready() -> void:
	add_to_group("track_switches")
	indicator_material = StandardMaterial3D.new()

	indicator_material.shading_mode = (
		BaseMaterial3D.SHADING_MODE_UNSHADED
	)

	indicator_material.emission_enabled = true
	indicator.material_override = indicator_material

	is_active = starts_active

	update_visuals()
	purpose_label.text = purpose

func receive_pulse() -> bool:
	var previous_state := is_active

	set_active(not is_active)

	return is_active != previous_state

func set_active(active: bool) -> void:
	if is_active == active:
		return

	is_active = active

	update_visuals()

	state_changed.emit(is_active)


func reset_switch() -> void:
	set_active(starts_active)


func update_visuals() -> void:
	var color := active_color if is_active else inactive_color

	indicator_material.albedo_color = color
	indicator_material.emission = color

	state_label.text = "ON" if is_active else "OFF"
