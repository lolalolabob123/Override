extends Control

@export var player: CharacterBody3D

@export_group("Appearance")
@export var crosshair_color: Color = Color.WHITE
@export var cooldown_color: Color = Color("#82909F")
@export var grapple_color: Color = Color("#58C4FF")
@export var pulse_target_color: Color = Color("#FFB347")
@export var pulse_hit_color: Color = Color("#39E887")
@export var pulse_hit_gap: float = 9.0
@export var pulse_hit_length: float = 6.0
@export var pulse_hit_thickness: float = 2.5

@export var pulse_target_gap: float = 3.0
@export var pulse_target_length: float = 8.0
@export var pulse_target_thickness: float = 2.5

@export var crosshair_gap: float = 5.0
@export var crosshair_length: float = 6.0
@export var crosshair_thickness: float = 2.0
@export var centre_dot_radius: float = 1.5

@export var grapple_bracket_size: float = 16.0
@export var grapple_bracket_length: float = 5.0

@export_group("Accessibility")

@export var outline_thickness: float = 1.5
@export var outline_dot_padding: float = 1.25

var pulse_ready: bool = true
var grapple_ready: bool = false
var pulse_target_available: bool = false
var pulse_hit_confirmed: bool = false

func _ready() -> void:
	SettingsManager.hud_settings_changed.connect(
		apply_hud_settings
	)

	SettingsManager.accessibility_settings_changed.connect(
		apply_hud_settings
	)

	resized.connect(update_crosshair_pivot)

	apply_hud_settings()

func update_crosshair_pivot() -> void:
	pivot_offset = size * 0.5


func apply_hud_settings() -> void:
	visible = SettingsManager.show_crosshair

	modulate.a = SettingsManager.hud_opacity

	crosshair_color = (
		SettingsManager.get_crosshair_colour()
	)

	update_crosshair_pivot()

	scale = Vector2.ONE * SettingsManager.crosshair_size

	queue_redraw()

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

	var new_pulse_hit: bool = (
		player.get("pulse_hit_remaining") > 0.0
	)

	if (
		new_pulse_ready != pulse_ready
		or new_grapple_ready != grapple_ready
		or new_pulse_target != pulse_target_available
		or new_pulse_hit != pulse_hit_confirmed
	):
		pulse_ready = new_pulse_ready
		grapple_ready = new_grapple_ready
		pulse_target_available = new_pulse_target
		pulse_hit_confirmed = new_pulse_hit

		queue_redraw()

func draw_inner_crosshair(center: Vector2) -> void:
	var color: Color = crosshair_color
	var gap: float = crosshair_gap
	var length: float = crosshair_length
	var thickness: float = crosshair_thickness

	if not pulse_ready:
		color = cooldown_color

	elif pulse_target_available:
		color = pulse_target_color
		gap = pulse_target_gap
		length = pulse_target_length
		thickness = pulse_target_thickness

	# Centre dot outline
	if SettingsManager.high_contrast:
		draw_circle(
			center,
			centre_dot_radius + outline_dot_padding,
			get_outline_colour(color),
			true,
			-1.0,
			true
		)

	# Centre dot
	draw_circle(
		center,
		centre_dot_radius,
		color,
		true,
		-1.0,
		true
	)

	var directions: Array[Vector2] = [
		Vector2.UP,
		Vector2.DOWN,
		Vector2.LEFT,
		Vector2.RIGHT
	]

	for direction in directions:
		var start := center + direction * gap
		var end := center + direction * (gap + length)

		draw_accessible_line(
			start,
			end,
			color,
			thickness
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

			draw_accessible_line(
				corner,
				corner + Vector2(
					-x * grapple_bracket_length,
					0.0
				),
				grapple_color,
				1.5
			)

			draw_accessible_line(
				corner,
				corner + Vector2(
					0.0,
					-y * grapple_bracket_length
				),
				grapple_color,
				1.5
			)

func draw_pulse_hit_marker(center: Vector2) -> void:
	if not pulse_hit_confirmed:
		return

	for x in [-1.0, 1.0]:
		for y in [-1.0, 1.0]:
			var direction := Vector2(x, y).normalized()

			var start := center + direction * pulse_hit_gap

			var end := center + direction * (
				pulse_hit_gap + pulse_hit_length
			)

			draw_accessible_line(
				start,
				end,
				pulse_hit_color,
				pulse_hit_thickness
			)
func _draw() -> void:
	var center := size / 2.0

	draw_inner_crosshair(center)
	draw_grapple_brackets(center)
	draw_pulse_hit_marker(center)

func get_outline_colour(
	foreground: Color
) -> Color:
	if foreground.srgb_to_linear().get_luminance() > 0.179:
		return Color.BLACK

	return Color.WHITE

func draw_accessible_line(
	start: Vector2,
	end: Vector2,
	line_colour: Color,
	thickness: float
) -> void:
	if SettingsManager.high_contrast:
		var direction := (end - start).normalized()

		var outline_colour := get_outline_colour(
			line_colour
		)

		draw_line(
			start - direction * outline_thickness,
			end + direction * outline_thickness,
			outline_colour,
			thickness + outline_thickness * 2.0,
			true
		)

	draw_line(
		start,
		end,
		line_colour,
		thickness,
		true
	)
