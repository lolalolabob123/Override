extends Area3D

enum GateType {
	START,
	FINISH,
	CHECKPOINT,
	START_FINISH
}

@export var gate_type: GateType = GateType.START
@export var checkpoint_index: int = 1
@export var race_manager: Node
@export var player: CharacterBody3D
@export var industrial_display: Node3D

@export_group("Gate Colours")
@export var completed_color: Color = Color("#39E887")
@export var active_color: Color = Color("#FFDA20")
@export var inactive_color: Color = Color("#82909F")
@export var finish_color: Color = Color("#589DFA")

var gate_material: StandardMaterial3D

@onready var gate_visual: MeshInstance3D = $GateVisual
@onready var gate_label: Label3D = $GateLabel
@onready var respawn_point: Marker3D = $RespawnPoint

func _ready() -> void:
	body_entered.connect(_on_body_entered)

	gate_material = StandardMaterial3D.new()

	gate_material.shading_mode = (
		BaseMaterial3D.SHADING_MODE_UNSHADED
	)

	gate_material.emission_enabled = true
	gate_visual.material_override = gate_material

	if is_instance_valid(race_manager):
		race_manager.race_started.connect(update_visuals)
		race_manager.race_reset.connect(update_visuals)
		race_manager.checkpoint_reached.connect(_on_checkpoint_reached)
		race_manager.race_finished.connect(_on_race_finished)
		race_manager.lap_completed.connect(_on_lap_completed)

	update_visuals()

func update_visuals() -> void:
	var color: Color = inactive_color

	if not is_instance_valid(race_manager):
		return
	
	update_industrial_display.call_deferred()

	match gate_type:
		GateType.START:
			gate_label.text = "START"

			if race_manager.race_state == 0:
				color = completed_color

		GateType.CHECKPOINT:
			gate_label.text = "CHECKPOINT %d" % checkpoint_index

			if checkpoint_index < race_manager.next_checkpoint:
				color = completed_color

			elif (
				checkpoint_index == race_manager.next_checkpoint
				and race_manager.race_state == 1
			):
				color = active_color

		GateType.FINISH:
			gate_label.text = "FINISH"

			if race_manager.race_state == 2:
				color = completed_color

			elif (
				race_manager.race_state == 1
				and race_manager.all_checkpoints_completed()
			):
				color = finish_color
		
		GateType.START_FINISH:
			gate_label.text = "START / FINISH"

			if race_manager.race_state == 0:
				color = completed_color

			elif race_manager.race_state == 2:
				color = completed_color

			elif race_manager.all_checkpoints_completed():
				color = finish_color

				if race_manager.current_lap < race_manager.total_laps:
					gate_label.text = "NEXT LAP"
				else:
					gate_label.text = "FINISH"

			else:
				color = inactive_color

	gate_material.albedo_color = color
	gate_material.emission = color
	gate_label.modulate = color

func _on_body_entered(body: Node3D) -> void:
	if not body is CharacterBody3D:
		return

	print(
		"GATE ENTERED | ", name,
		" | Body: ", body.name
	)

	if not is_instance_valid(player):
		push_warning(
			"GATE REJECTED | %s | Player reference missing"
			% name
		)
		return

	if body != player:
		print(
			"GATE REJECTED | Wrong player",
			" | Expected: ", player.get_path(),
			" | Received: ", body.get_path()
		)
		return

	if not is_instance_valid(race_manager):
		push_warning(
			"GATE REJECTED | %s | RaceManager missing"
			% name
		)
		return

	print(
		"GATE ACCEPTED | ", name,
		" | Type: ", gate_type,
		" | Index: ", checkpoint_index,
		" | Manager: ", race_manager.get_path()
	)

	match gate_type:
		GateType.START:
			race_manager.start_race()

		GateType.FINISH:
			race_manager.finish_race()

		GateType.CHECKPOINT:
			race_manager.reach_checkpoint(
				checkpoint_index,
				respawn_point.global_transform
			)

		GateType.START_FINISH:
			var was_waiting: bool = race_manager.race_state == 0
			var previous_lap: int = race_manager.current_lap

			race_manager.cross_start_finish()

			if (
				was_waiting
				or race_manager.current_lap > previous_lap
			):
				race_manager.save_checkpoint_spawn(
					respawn_point.global_transform
				)

func _on_checkpoint_reached(_index: int) -> void:
	update_visuals()


func _on_race_finished(_final_time: float) -> void:
	update_visuals()

func _on_lap_completed(
	_lap_number: int,
	_lap_time: float
) -> void:
	update_visuals()

func update_industrial_display() -> void:
	if not is_instance_valid(industrial_display):
		return

	if not is_instance_valid(race_manager):
		return

	if gate_type != GateType.START_FINISH:
		return

	var message: String = ""
	var color: Color = Color("#D1DFE9")

	match race_manager.race_state:
		0: # WAITING
			message = "READY TO START"
			color = completed_color

		1: # RACING
			if race_manager.all_checkpoints_completed():
				if race_manager.current_lap < race_manager.total_laps:
					message = "NEXT LAP"
				else:
					message = "FINISH"

				color = finish_color
			else:
				message = "LAP %02d / %02d" % [
					race_manager.current_lap,
					race_manager.total_laps
				]

				color = Color("#D1DFE9")

		2: # FINISHED
			message = "RACE COMPLETE"
			color = completed_color

	industrial_display.call("set_display", message, color)
