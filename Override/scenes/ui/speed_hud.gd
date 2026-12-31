extends CanvasLayer

@export var player: CharacterBody3D

@onready var panel: PanelContainer = $Panel

@onready var speed_value: Label = (
	$Panel/Margin/Stats/SpeedRow/SpeedValue
)

@onready var speed_unit_label: Label = (
	$Panel/Margin/Stats/SpeedRow/SpeedUnit
)

@onready var speed_bar: ProgressBar = (
	$Panel/Margin/Stats/SpeedBar
)


func _ready() -> void:
	SettingsManager.hud_settings_changed.connect(
		apply_hud_settings
	)

	panel.resized.connect(update_panel_pivot)

	apply_hud_settings()


func apply_hud_settings() -> void:
	panel.visible = SettingsManager.show_speed_hud

	panel.modulate.a = SettingsManager.hud_opacity

	update_panel_pivot()

	panel.scale = (
		Vector2.ONE * SettingsManager.hud_scale
	)

	speed_unit_label.text = (
		SettingsManager.get_speed_unit_label()
	)

	update_speed_display()


func update_panel_pivot() -> void:
	panel.pivot_offset = Vector2(
		0.0,
		panel.size.y
	)


func _process(_delta: float) -> void:
	if not panel.visible:
		return

	update_speed_display()


func update_speed_display() -> void:
	if not is_instance_valid(player):
		return

	var horizontal_speed: float = Vector2(
		player.velocity.x,
		player.velocity.z
	).length()

	var displayed_speed: float = (
		SettingsManager.convert_speed(horizontal_speed)
	)

	speed_value.text = str(roundi(displayed_speed))

	# Keep the progress bar consistent across all units.
	speed_bar.value = horizontal_speed * 3.6
