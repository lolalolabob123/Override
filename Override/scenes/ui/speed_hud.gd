extends CanvasLayer

@export var player: CharacterBody3D

@onready var speed_value: Label = (
	$Panel/Margin/Stats/SpeedRow/SpeedValue
)

@onready var speed_bar: ProgressBar = (
	$Panel/Margin/Stats/SpeedBar
)


func _process(_delta: float) -> void:
	if not is_instance_valid(player):
		return

	var horizontal_speed: float = Vector2(
		player.velocity.x,
		player.velocity.z
	).length()

	var speed_kmh: float = horizontal_speed * 3.6

	speed_value.text = str(roundi(speed_kmh))
	speed_bar.value = speed_kmh
