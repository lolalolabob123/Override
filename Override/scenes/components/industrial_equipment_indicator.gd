extends Node3D

@export_group("Animation")

@export var animation_enabled: bool = true

@export_range(1.0, 15.0, 0.1)
var pulse_period: float = 4.0

@export_range(0.0, 5.0, 0.05)
var minimum_energy: float = 0.35

@export_range(0.0, 5.0, 0.05)
var maximum_energy: float = 1.0

@export var randomise_phase: bool = true

var indicator_material: StandardMaterial3D
var elapsed_time: float = 0.0

@onready var indicator_lens: MeshInstance3D = $IndicatorLens


func _ready() -> void:
	var source_material := (
		indicator_lens.get_active_material(0)
		as StandardMaterial3D
	)

	if source_material == null:
		push_warning("EquipmentIndicator: Material missing.")
		set_process(false)
		return

	indicator_material = (
		source_material.duplicate()
		as StandardMaterial3D
	)

	indicator_lens.material_override = indicator_material

	indicator_material.emission_enabled = true
	indicator_material.emission_energy_multiplier = maximum_energy

	if randomise_phase:
		elapsed_time = randf() * pulse_period

	set_process(animation_enabled)


func _process(delta: float) -> void:
	elapsed_time = fposmod(
		elapsed_time + delta,
		pulse_period
	)

	var phase := elapsed_time / pulse_period

	var pulse := (
		sin(phase * TAU) + 1.0
	) / 2.0

	indicator_material.emission_energy_multiplier = lerpf(
		minimum_energy,
		maximum_energy,
		pulse
	)
