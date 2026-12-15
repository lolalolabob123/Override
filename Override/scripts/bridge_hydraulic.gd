extends Node3D

@export var bridge: Node3D
@export var bridge_attachment_offset_y: float = -1.0
@export var piston_overlap: float = 0.15
@export_range(0.2, 0.8, 0.05)
var outer_extension_ratio: float = 0.55

@export var stage_overlap: float = 0.35

@onready var housing: MeshInstance3D = $BridgeHydraulicHousing01
@onready var piston: MeshInstance3D = $BridgeHydraulicPiston01
@onready var outer_piston: MeshInstance3D = (
	$BridgeHydraulicOuterPiston01
)

var original_piston_height: float


func _ready() -> void:
	if not is_instance_valid(bridge):
		push_warning("Hydraulic machinery: Bridge reference missing")
		set_process(false)
		return

	var piston_mesh := piston.mesh as CylinderMesh

	if piston_mesh == null or not housing.mesh is CylinderMesh:
		push_warning("Hydraulic machinery: Cylinder meshes required")
		set_process(false)
		return

	original_piston_height = piston_mesh.height

	update_piston()


func _process(_delta: float) -> void:
	update_piston()


func update_piston() -> void:
	if not is_instance_valid(bridge):
		return

	var housing_mesh := housing.mesh as CylinderMesh

	var housing_top: Vector3 = housing.to_global(
		Vector3(0, housing_mesh.height / 2.0, 0)
	)

	var bottom_y: float = housing_top.y - piston_overlap

	var top_y: float = (
		bridge.global_position.y + bridge_attachment_offset_y
	)

	var total_height: float = top_y - bottom_y

	if total_height <= 0.0:
		piston.hide()
		outer_piston.hide()
		return

	# Intermediate telescopic stage
	var outer_top_y: float = (
		bottom_y + total_height * outer_extension_ratio
	)

	# Inner telescopic stage
	var inner_bottom_y: float = maxf(
		bottom_y,
		outer_top_y - stage_overlap
	)

	update_piston_stage(
		outer_piston,
		housing_top,
		bottom_y,
		outer_top_y
	)

	update_piston_stage(
		piston,
		housing_top,
		inner_bottom_y,
		top_y
	)

func update_piston_stage(
	stage: MeshInstance3D,
	anchor: Vector3,
	bottom_y: float,
	top_y: float
) -> void:
	var cylinder := stage.mesh as CylinderMesh

	if cylinder == null:
		return

	var stage_height: float = top_y - bottom_y

	stage.visible = stage_height > 0.0

	if stage_height <= 0.0:
		return

	stage.scale.y = stage_height / cylinder.height

	stage.global_position = Vector3(
		anchor.x,
		(bottom_y + top_y) / 2.0,
		anchor.z
	)
