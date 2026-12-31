extends CanvasLayer

@export var race_manager: Node
@onready var race_panel: PanelContainer = $Panel

@onready var timer_label: Label = $Panel/Margin/Stats/Timer
@onready var checkpoint_label: Label = $Panel/Margin/Stats/CheckpointProgress
@onready var lap_label: Label = $Panel/Margin/Stats/LapProgress
@onready var section_panel: PanelContainer = $SectionPanel

@onready var section_label: Label = (
	$SectionPanel/Margin/Stats/SectionTime
)

@onready var section_best_label: Label = (
	$SectionPanel/Margin/Stats/SectionBest
)

@onready var section_delta_label: Label = (
	$SectionPanel/Margin/Stats/SectionDelta
)

func _ready() -> void:
	SettingsManager.hud_settings_changed.connect(
		apply_hud_settings
	)

	section_panel.resized.connect(
		update_section_pivot
	)

	apply_hud_settings()


func apply_hud_settings() -> void:
	race_panel.visible = SettingsManager.show_race_hud

	var opacity: float = SettingsManager.hud_opacity
	var hud_size: float = SettingsManager.hud_scale

	race_panel.modulate.a = opacity
	section_panel.modulate.a = opacity

	race_panel.scale = Vector2.ONE * hud_size

	update_section_pivot()

	section_panel.scale = Vector2.ONE * hud_size

	if is_instance_valid(race_manager):
		update_section_comparison()


func update_section_pivot() -> void:
	section_panel.pivot_offset = Vector2(
		section_panel.size.x,
		0.0
	)

func _process(_delta: float) -> void:
	if not is_instance_valid(race_manager):
		return

	timer_label.text = race_manager.get_formatted_time()

	checkpoint_label.text = "CHECKPOINTS: %d / %d" % [
		race_manager.next_checkpoint - 1,
		race_manager.total_checkpoints
	]
	
	if race_manager.race_state == 2:
		lap_label.text = "RACE COMPLETE"
		lap_label.modulate = Color("#39E887")
	else:
		lap_label.text = "LAP %d / %d" % [
			race_manager.current_lap,
			race_manager.total_laps
		]
		lap_label.modulate = Color.WHITE
	
	if race_manager.last_section_time < 0.0:
		section_label.text = "SECTION: --:--.---"
		section_label.modulate = Color.WHITE
	else:
		section_label.text = "SECTION %02d: %s" % [
			race_manager.last_section_index,
			race_manager.format_time(
				race_manager.last_section_time
			)
		]

		section_label.modulate = Color("#58C4FF")
		
	update_section_comparison()

func update_section_comparison() -> void:
	if not SettingsManager.show_race_hud:
		section_panel.hide()
		return

	if race_manager.last_section_time < 0.0:
		section_panel.hide()
		return

	section_panel.show()

	section_best_label.visible = (
		SettingsManager.show_split_times
	)

	section_delta_label.visible = (
		SettingsManager.show_split_times
	)

	section_best_label.text = "BEST: %s" % (
		race_manager.format_time(
			race_manager.last_section_best
		)
	)

	if not race_manager.has_section_comparison:
		section_delta_label.text = "FIRST RECORD"
		section_delta_label.modulate = Color("#39E887")
		return

	var delta: float = race_manager.last_section_delta

	section_delta_label.text = "%+.3fs" % delta

	if delta < 0.0:
		section_delta_label.modulate = Color("#39E887")

	elif delta > 0.0:
		section_delta_label.modulate = Color("#E88759")

	else:
		section_delta_label.modulate = Color.WHITE
