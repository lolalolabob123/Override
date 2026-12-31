extends CanvasLayer

const UPDATE_INTERVAL: float = 0.25

const COLOR_GOOD: Color = Color("#39E887")
const COLOR_WARNING: Color = Color("#FFD34E")
const COLOR_LOW: Color = Color("#E88759")

@onready var panel: PanelContainer = $Panel

@onready var fps_label: Label = (
	$Panel/Margin/Content/FPSLabel
)

@onready var detailed_stats: VBoxContainer = (
	$Panel/Margin/Content/DetailedStats
)

@onready var frame_time_label: Label = (
	detailed_stats.get_node("FrameTimeLabel")
)

@onready var draw_calls_label: Label = (
	detailed_stats.get_node("DrawCallsLabel")
)

@onready var primitives_label: Label = (
	detailed_stats.get_node("PrimitivesLabel")
)

var update_timer: float = 0.0
var current_mode: int = 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS

	SettingsManager.performance_overlay_changed.connect(
		apply_mode
	)

	apply_mode(
		SettingsManager.performance_overlay_mode
	)


func _input(event: InputEvent) -> void:
	if KeybindManager.is_rebinding:
		return

	if event.is_action_pressed(
		"toggle_performance_overlay"
	):
		SettingsManager.cycle_performance_overlay()

		get_viewport().set_input_as_handled()

func apply_mode(mode: int) -> void:
	current_mode = mode

	panel.visible = (
		mode != SettingsManager.PerformanceOverlayMode.OFF
	)

	detailed_stats.visible = (
		mode == SettingsManager.PerformanceOverlayMode.DETAILED
	)

	set_process(panel.visible)

	update_timer = 0.0

	if panel.visible:
		update_statistics()

	panel.reset_size.call_deferred()


func _process(delta: float) -> void:
	update_timer += delta

	if update_timer < UPDATE_INTERVAL:
		return

	update_timer = 0.0

	update_statistics()


func update_statistics() -> void:
	var fps: int = roundi(
		Engine.get_frames_per_second()
	)

	fps_label.text = "%d FPS" % fps

	update_fps_colour(fps)

	if not detailed_stats.visible:
		return

	var frame_time: float = 0.0

	if fps > 0:
		frame_time = 1000.0 / float(fps)

	var draw_calls: int = int(
		Performance.get_monitor(
			Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME
		)
	)

	var primitives: int = int(
		Performance.get_monitor(
			Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME
		)
	)

	frame_time_label.text = (
		"Frame time: %.2f ms" % frame_time
	)

	draw_calls_label.text = (
		"Draw calls: %d" % draw_calls
	)

	primitives_label.text = (
		"Primitives: %d" % primitives
	)


func update_fps_colour(fps: int) -> void:
	var colour: Color = COLOR_GOOD

	if fps < 30:
		colour = COLOR_LOW

	elif fps < 60:
		colour = COLOR_WARNING

	fps_label.add_theme_color_override(
		"font_color",
		colour
	)
