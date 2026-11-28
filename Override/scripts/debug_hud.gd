extends CanvasLayer

@export var player: CharacterBody3D

var peak_speed: float = 0.0

@onready var speed_label: Label = $Panel/Margin/Stats/Speed
@onready var horizontal_label: Label = $Panel/Margin/Stats/HorizontalSpeed
@onready var vertical_label: Label = $Panel/Margin/Stats/VerticalSpeed
@onready var peak_label: Label = $Panel/Margin/Stats/PeakSpeed
@onready var state_label: Label = $Panel/Margin/Stats/MovementState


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

	if player.is_on_floor():
		state_label.text = "State: GROUNDED"
	else:
		state_label.text = "State: AIRBORNE"
