extends CanvasLayer

@export var player: CharacterBody3D

var peak_speed: float = 0.0

@onready var speed_label: Label = $Panel/Margin/Stats/Speed
@onready var horizontal_label: Label = $Panel/Margin/Stats/HorizontalSpeed
@onready var vertical_label: Label = $Panel/Margin/Stats/VerticalSpeed
@onready var peak_label: Label = $Panel/Margin/Stats/PeakSpeed
@onready var state_label: Label = $Panel/Margin/Stats/MovementState
@onready var edge_label: Label = $Panel/Margin/Stats/EdgeState
@onready var grapple_label: Label = $Panel/Margin/Stats/GrappleState

func _process(_delta: float) -> void:
	if not is_instance_valid(player):
		return

	var horizontal_speed: float = Vector2(
		player.velocity.x,
		player.velocity.z
	).length()

	var speed_kmh: float = horizontal_speed * 3.6

	peak_speed = maxf(peak_speed, speed_kmh)

	speed_label.text = "%.1f km/h" % speed_kmh

	horizontal_label.text = "Horizontal: %.2f m/s" % horizontal_speed

	vertical_label.text = "Vertical: %.2f m/s" % player.velocity.y

	peak_label.text = "Peak: %.1f km/h" % peak_speed

	if player.get("is_grinding") == true:
		state_label.text = "State: GRINDING"
		state_label.modulate = Color("#39E887")
	
	elif player.get("is_diving") == true:
		state_label.text = "State: DIVING"
		state_label.modulate = Color("#B58CFF")

	elif player.get("is_sliding") == true:
		state_label.text = "State: SLIDING"
		state_label.modulate = Color("#39d9b0")

	elif player.get("is_crouched") == true:
		state_label.text = "State: CROUCHED"
		state_label.modulate = Color("#e5b65c")

	elif player.is_on_floor():
		state_label.text = "State: GROUNDED"
		state_label.modulate = Color.WHITE

	else:
		state_label.text = "State: AIRBORNE"
		state_label.modulate = Color("#589dfa")
	
	var edge: String = str(player.get("detected_edge"))

	edge_label.text = "Edge: " + edge + "\n" + str(player.get("edge_debug"))

	edge_label.modulate = (
		Color.WHITE if edge == "NONE"
		else Color("#e5b65c")
	)
	
	if player.get("is_grappling") == true:
		grapple_label.text = "Grapple: ATTACHED"
		grapple_label.modulate = Color("#589DFA")

	elif player.get("can_grapple") == true:
		grapple_label.text = "Grapple: READY (%.1f m)" % float(
			player.get("grapple_distance")
		)
		grapple_label.modulate = Color("#39E887")

	else:
		grapple_label.text = "Grapple: NO TARGET"
		grapple_label.modulate = Color.WHITE
