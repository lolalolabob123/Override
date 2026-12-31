extends CanvasLayer

@export var race_manager: Node
@export var gameplay_huds: Array[CanvasLayer] = []


@onready var panel: PanelContainer = $Panel
@onready var backdrop: ColorRect = $Backdrop

@onready var final_time_label: Label = (
	$Panel/Margin/Content/FinalTime
)

@onready var lap_times_container: VBoxContainer = (
	$Panel/Margin/Content/LapTimes
)

@onready var fastest_lap_label: Label = (
	$Panel/Margin/Content/FastestLap
)

@onready var personal_best_label: Label = (
	$Panel/Margin/Content/PersonalBest
)

@onready var time_difference_label: Label = (
	$Panel/Margin/Content/TimeDifference
)

@onready var medal_label: Label = (
	$Panel/Margin/Content/MedalLabel
)

@onready var next_medal_label: Label = (
	$Panel/Margin/Content/NextMedalTarget
)

@onready var checkpoint_restarts_label: Label = (
	$Panel/Margin/Content/CheckpointRestarts
)

var hidden_gameplay_huds: Array[CanvasLayer] = []

var results_active: bool = false

@onready var retry_button: Button = (
	$Panel/Margin/Content/RetryButton
)

@onready var select_button: Button = (
	$Panel/Margin/Content/SelectButton
)

@onready var menu_button: Button = (
	$Panel/Margin/Content/MenuButton
)

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	
	KeybindManager.bindings_changed.connect(
		update_binding_prompts
	)

	update_binding_prompts()

	panel.hide()
	backdrop.hide()

	retry_button.pressed.connect(_on_retry_pressed)

	select_button.pressed.connect(
		_on_select_pressed
	)

	menu_button.pressed.connect(
		_on_menu_pressed
	)

	if not is_instance_valid(race_manager):
		push_warning("RaceResults: RaceManager not assigned.")
		return

	race_manager.race_finished.connect(
		_on_race_finished
	)

	race_manager.race_reset.connect(
		_on_race_reset
	)

func _on_race_finished(final_time: float) -> void:
	results_active = true

	final_time_label.text = race_manager.format_time(
		final_time
	)

	checkpoint_restarts_label.text = (
		"CHECKPOINT RESTARTS: %d"
		% race_manager.checkpoint_respawn_count
	)

	update_medal_display(final_time)
	update_next_medal_display(final_time)

	populate_lap_times()
	update_personal_best_display()

	hide_gameplay_huds()

	backdrop.show()
	panel.show()

	get_tree().paused = true

	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

	retry_button.grab_focus()

func _on_race_reset() -> void:
	if results_active:
		results_active = false

		get_tree().paused = false

		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

	restore_gameplay_huds()

	backdrop.hide()
	panel.hide()

	clear_lap_times()

	fastest_lap_label.text = "FASTEST LAP: --"

func create_lap_row(
	lap_number: int,
	lap_time: float,
	is_fastest: bool
) -> void:
	var row := HBoxContainer.new()

	var lap_label := Label.new()
	lap_label.text = "LAP %d" % lap_number
	lap_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL

	var time_label := Label.new()
	time_label.text = race_manager.format_time(lap_time)
	time_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT

	lap_label.add_theme_font_size_override("font_size", 18)
	time_label.add_theme_font_size_override("font_size", 18)

	if is_fastest:
		lap_label.modulate = Color("#39E887")
		time_label.modulate = Color("#39E887")

	row.add_child(lap_label)
	row.add_child(time_label)

	lap_times_container.add_child(row)

func clear_lap_times() -> void:
	for child in lap_times_container.get_children():
		lap_times_container.remove_child(child)
		child.queue_free()

func populate_lap_times() -> void:
	clear_lap_times()

	var lap_times: Array[float] = race_manager.lap_times

	if lap_times.is_empty():
		fastest_lap_label.text = "FASTEST LAP: --"
		return

	var fastest_time: float = lap_times.min()
	var fastest_index: int = lap_times.find(fastest_time)

	for i in range(lap_times.size()):
		create_lap_row(
			i + 1,
			lap_times[i],
			i == fastest_index
		)

	fastest_lap_label.text = "FASTEST LAP: %s" % (
		race_manager.format_time(fastest_time)
	)

func update_personal_best_display() -> void:
	var best: float = race_manager.personal_best
	var previous: float = race_manager.previous_personal_best

	if best < 0.0:
		personal_best_label.text = "PERSONAL BEST: --"
	else:
		personal_best_label.text = "PERSONAL BEST: %s" % (
			race_manager.format_time(best)
		)

	if race_manager.personal_best_save_failed:
		time_difference_label.text = "NEW BEST\nRECORD NOT SAVED"
		time_difference_label.modulate = Color("#E88759")
		return

	if previous < 0.0:
		time_difference_label.text = "FIRST RECORD SET"
		time_difference_label.modulate = Color("#39E887")
		return

	var difference: float = race_manager.elapsed_time - previous

	if race_manager.is_new_personal_best:
		time_difference_label.text = (
			"NEW PERSONAL BEST\n%.3fs" % difference
		)

		time_difference_label.modulate = Color("#39E887")

	elif is_zero_approx(difference):
		time_difference_label.text = "PERSONAL BEST MATCHED"
		time_difference_label.modulate = Color.WHITE

	else:
		time_difference_label.text = (
			"BEHIND PERSONAL BEST\n+%.3fs" % difference
		)

		time_difference_label.modulate = Color("#E88759")

func hide_gameplay_huds() -> void:
	hidden_gameplay_huds.clear()

	for hud in gameplay_huds:
		if is_instance_valid(hud) and hud.visible:
			hidden_gameplay_huds.append(hud)
			hud.hide()


func restore_gameplay_huds() -> void:
	for hud in hidden_gameplay_huds:
		if is_instance_valid(hud):
			hud.show()

	hidden_gameplay_huds.clear()

func update_medal_display(final_time: float) -> void:
	var medal_name: String = race_manager.get_medal_name(final_time)

	match medal_name:
		"BRONZE":
			medal_label.text = "BRONZE MEDAL"
			medal_label.modulate = Color("#CD9B69")

		"SILVER":
			medal_label.text = "SILVER MEDAL"
			medal_label.modulate = Color("#C3CDD7")

		"GOLD":
			medal_label.text = "GOLD MEDAL"
			medal_label.modulate = Color("#FFD34E")

		_:
			medal_label.text = "NO MEDAL EARNED"
			medal_label.modulate = Color("#A9B9C8")

func update_next_medal_display(final_time: float) -> void:
	var target: Dictionary = (
		race_manager.get_next_medal_target(final_time)
	)

	if target.is_empty():
		if race_manager.get_medal_name(final_time) == "GOLD":
			next_medal_label.text = "HIGHEST MEDAL REACHED"

			next_medal_label.modulate = Color("#FFD34E")

			next_medal_label.show()
		else:
			next_medal_label.hide()

		return

	var target_time: float = float(target["time"])

	var improvement: float = maxf(
		final_time - target_time,
		0.0
	)

	next_medal_label.text = (
		"NEXT: %s — %s\nImprove by %.3fs"
		% [
			str(target["name"]),
			race_manager.format_time(target_time),
			improvement
		]
	)

	next_medal_label.modulate = Color("#A9B9C8")
	next_medal_label.show()

func _input(event: InputEvent) -> void:
	if KeybindManager.is_rebinding:
		return
	
	if not results_active:
		return

	if event.is_action_pressed("restart_race"):
		get_viewport().set_input_as_handled()

		_on_retry_pressed()


func _on_retry_pressed() -> void:
	if not results_active:
		return

	if not is_instance_valid(race_manager):
		push_error("Unable to restart race.")
		return

	race_manager.reset_race()


func _on_select_pressed() -> void:
	change_menu_scene(
		"res://scenes/ui/level_select.tscn"
	)


func _on_menu_pressed() -> void:
	change_menu_scene(
		"res://scenes/ui/main_menu.tscn"
	)


func change_menu_scene(scene_path: String) -> void:
	if not results_active:
		return

	var tree := get_tree()

	var error := tree.change_scene_to_file(
		scene_path
	)

	if error != OK:
		push_error(
			"Unable to load scene: " + scene_path
		)
		return

	tree.paused = false

	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func update_binding_prompts() -> void:
	retry_button.text = (
		"RETRY RACE [%s]" %
		KeybindManager.get_binding_text("restart_race")
	)
