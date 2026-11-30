extends Control

@export var player: CharacterBody3D

@export_group("Appearance")
@export var crosshair_color: Color = Color.WHITE
@export var cooldown_color: Color = Color("#82909F")
@export var grapple_color: Color = Color("#58C4FF")
@export var pulse_target_color: Color = Color("#FFDA20")

@export var crosshair_gap: float = 5.0
@export var crosshair_length: float = 6.0
@export var crosshair_thickness: float = 2.0
@export var centre_dot_radius: float = 1.5

@export var grapple_bracket_size: float = 16.0
@export var grapple_bracket_length: float = 5.0

var pulse_ready: bool = true
var grapple_ready: bool = false
var pulse_target_available: bool = false

func _process(_delta: float) -> void:
	if not is_instance_valid(player):
		return

	var new_pulse_ready: bool = (
		player.get("pulse_cooldown_remaining") <= 0.0
	)

	var new_grapple_ready: bool = (
		player.get("can_grapple") == true
		or player.get("is_grappling") == true
	)

	var new_pulse_target: bool = (
		player.get("has_pulse_target") == true
	)

	if (
		new_pulse_ready != pulse_ready
		or new_grapple_ready != grapple_ready
		or new_pulse_target != pulse_target_available
	):
		pulse_ready = new_pulse_ready
		grapple_ready = new_grapple_ready
		pulse_target_available = new_pulse_target

		queue_redraw()

func draw_inner_crosshair(center: Vector2) -> void:
	var color: Color = crosshair_color

	if not pulse_ready:
		color = cooldown_color

	elif pulse_target_available:
		color = pulse_target_color

	draw_circle(
		center,
		centre_dot_radius,
		color
	)

	var directions: Array[Vector2] = [
		Vector2.UP,
		Vector2.DOWN,
		Vector2.LEFT,
		Vector2.RIGHT
	]

	for direction in directions:
		var start := center + direction * crosshair_gap

		var end := center + direction * (
			crosshair_gap + crosshair_length
		)

		draw_line(
			start,
			end,
			color,
			crosshair_thickness,
			true
		)

func draw_grapple_brackets(center: Vector2) -> void:
	if not grapple_ready:
		return

	for x in [-1.0, 1.0]:
		for y in [-1.0, 1.0]:
			var corner := center + Vector2(
				x,
				y
			) * grapple_bracket_size

			draw_line(
				corner,
				corner + Vector2(
					-x * grapple_bracket_length,
					0.0
				),
				grapple_color,
				1.5,
				true
			)

			draw_line(
				corner,
				corner + Vector2(
					0.0,
					-y * grapple_bracket_length
				),
				grapple_color,
				1.5,
				true
			)

func _draw() -> void:
	var center := size / 2.0

	draw_inner_crosshair(center)
	draw_grapple_brackets(center)
