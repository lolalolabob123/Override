extends Control

const KEY_SIZE: Vector2 = Vector2(36, 36)

const ACTIVE_COLOR: Color = Color("#39d9b0")
const INACTIVE_COLOR: Color = Color("#303840")
const BORDER_COLOR: Color = Color("#626c76")
const BACKGROUND_COLOR: Color = Color("#171c21")

var mouse_motion: Vector2 = Vector2.ZERO


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	custom_minimum_size = Vector2(284, 172)
	SettingsManager.hud_settings_changed.connect(
		apply_hud_settings
	)

	resized.connect(update_input_pivot)

	apply_hud_settings()


func _process(delta: float) -> void:
	mouse_motion = mouse_motion.lerp(
		Vector2.ZERO,
		1.0 - exp(-12.0 * delta)
	)

	queue_redraw()


func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
			mouse_motion += event.relative

func _draw() -> void:
	draw_rect(
		Rect2(Vector2.ZERO, Vector2(284, 172)),
		BACKGROUND_COLOR
	)

	# Movement
	draw_key("move_forward", Vector2(50, 10))
	draw_key("move_left", Vector2(10, 50))
	draw_key("move_backward", Vector2(50, 50))
	draw_key("move_right", Vector2(90, 50))

	# Jumping and sliding
	draw_key(
		"slide",
		Vector2(10, 90),
		Vector2(48, 36)
	)

	draw_key(
		"jump",
		Vector2(62, 90),
		Vector2(104, 36)
	)

	# Restart controls
	draw_key("restart_race", Vector2(130, 10))
	draw_key("restart_checkpoint", Vector2(130, 50))

	# Abilities
	draw_key("fire", Vector2(180, 10), Vector2(44, 36))
	draw_key("grapple", Vector2(230, 10), Vector2(44, 36))

	draw_mouse_motion()

func draw_key(
	action: String,
	key_position: Vector2,
	key_size: Vector2 = KEY_SIZE
) -> void:
	var key_text: String = KeybindManager.get_binding_text(
		action
	).to_upper()

	var pressed: bool = Input.is_action_pressed(action)

	var background: Color = (
		ACTIVE_COLOR if pressed else INACTIVE_COLOR
	)

	var text_color: Color = (
		Color("#102c26") if pressed else Color.WHITE
	)

	var rect := Rect2(key_position, key_size)

	draw_rect(rect, background)
	draw_rect(rect, BORDER_COLOR, false, 1.0)

	var font: Font = ThemeDB.fallback_font
	var font_size: int = 13
	
	while font_size > 8:
		var measured_size := font.get_string_size(
			key_text,
			HORIZONTAL_ALIGNMENT_LEFT,
			-1,
			font_size
		)

		if measured_size.x <= key_size.x - 4.0:
			break

		font_size -= 1

	var text_size := font.get_string_size(
		key_text,
		HORIZONTAL_ALIGNMENT_LEFT,
		-1,
		font_size
	)

	var text_position := key_position + Vector2(
		(key_size.x - text_size.x) / 2.0,
		(key_size.y + font.get_ascent(font_size)
			- font.get_descent(font_size)) / 2.0
	)

	draw_string(
		font,
		text_position,
		key_text,
		HORIZONTAL_ALIGNMENT_LEFT,
		-1,
		font_size,
		text_color
	)


func draw_mouse_motion() -> void:
	var center := Vector2(227, 101)
	var radius: float = 36.0

	draw_circle(center, radius, INACTIVE_COLOR)
	draw_arc(center, radius, 0.0, TAU, 48, BORDER_COLOR, 1.0)

	draw_line(
		center - Vector2(radius, 0),
		center + Vector2(radius, 0),
		BORDER_COLOR
	)

	draw_line(
		center - Vector2(0, radius),
		center + Vector2(0, radius),
		BORDER_COLOR
	)

	var offset := (mouse_motion * 0.35).limit_length(radius - 5.0)

	draw_line(center, center + offset, ACTIVE_COLOR, 2.0)
	draw_circle(center + offset, 5.0, ACTIVE_COLOR)

	draw_string(
		ThemeDB.fallback_font,
		Vector2(180, 153),
		"MOUSE MOTION",
		HORIZONTAL_ALIGNMENT_LEFT,
		-1,
		12,
		Color.WHITE
	)

func update_input_pivot() -> void:
	pivot_offset = size


func apply_hud_settings() -> void:
	visible = SettingsManager.show_input_display

	modulate.a = SettingsManager.hud_opacity

	update_input_pivot()

	scale = Vector2.ONE * SettingsManager.hud_scale

	set_process(visible)
	set_process_input(visible)

	if not visible:
		mouse_motion = Vector2.ZERO
	else:
		queue_redraw()
