extends Area3D

enum GateType {
	START,
	FINISH,
	CHECKPOINT
}

@export var gate_type: GateType = GateType.START
@export var checkpoint_index: int = 1
@export var race_manager: Node
@export var player: CharacterBody3D

@onready var gate_visual: MeshInstance3D = $GateVisual
@onready var gate_label: Label3D = $GateLabel


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	update_visuals()


func update_visuals() -> void:
	var color: Color = Color.WHITE

	match gate_type:
		GateType.START:
			color = Color("#39E887")
			gate_label.text = "START"

		GateType.FINISH:
			color = Color("#589DFA")
			gate_label.text = "FINISH"

		GateType.CHECKPOINT:
			color = Color("#FFDA20")
			gate_label.text = "CHECKPOINT %d" % checkpoint_index

	var material := StandardMaterial3D.new()

	material.albedo_color = color
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.emission_enabled = true
	material.emission = color

	gate_visual.material_override = material
	gate_label.modulate = color

func _on_body_entered(body: Node3D) -> void:
	if body != player:
		return

	if not is_instance_valid(race_manager):
		return

	match gate_type:
		GateType.START:
			race_manager.start_race()

		GateType.FINISH:
			race_manager.finish_race()

		GateType.CHECKPOINT:
			race_manager.reach_checkpoint(
				checkpoint_index
			)
