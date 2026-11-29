extends CSGBox3D

@export var player: CharacterBody3D

@export var inactive_color: Color = Color("#FFDA20")
@export var active_color: Color = Color("#39E887")
@export var detected_color: Color = Color("#FF8C32")

@onready var left_guide: MeshInstance3D = $LeftEdgeGuide
@onready var right_guide: MeshInstance3D = $RightEdgeGuide

var left_material: StandardMaterial3D
var right_material: StandardMaterial3D


func _ready() -> void:
	left_material = left_guide.get_active_material(0).duplicate() as StandardMaterial3D
	right_material = right_guide.get_active_material(0).duplicate() as StandardMaterial3D

	left_guide.material_override = left_material
	right_guide.material_override = right_material

func _process(_delta: float) -> void:
	if not is_instance_valid(player):
		return

	var edge: String = str(player.get("detected_edge"))
	var local_position := to_local(player.global_position)

	var near_platform := (
		absf(local_position.z) <= size.z / 2.0
		and absf(local_position.x) <= size.x / 2.0
		and absf(local_position.y - size.y / 2.0) < 0.3
	)

	var left_active := (
		near_platform
		and edge != "NONE"
		and local_position.x < 0.0
	)

	var right_active := (
		near_platform
		and edge != "NONE"
		and local_position.x > 0.0
	)

	var grinding: bool = player.get("is_grinding") == true

	update_material(left_material, left_active, grinding)
	update_material(right_material, right_active, grinding)


func update_material(
	material: StandardMaterial3D,
	active: bool,
	grinding: bool
) -> void:

	var color := inactive_color

	if active:
		color = active_color if grinding else detected_color

	material.albedo_color = color
	material.emission_enabled = true
	material.emission = color

func create_guide_material(
	guide: MeshInstance3D
) -> StandardMaterial3D:

	var material := guide.material_override as StandardMaterial3D

	if material == null:
		material = StandardMaterial3D.new()
	else:
		material = material.duplicate() as StandardMaterial3D

	material.albedo_color = inactive_color
	material.emission_enabled = true
	material.emission = inactive_color

	return material
