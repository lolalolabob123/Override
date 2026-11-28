extends CharacterBody3D

@export_group("Movement")
@export var move_speed: float = 16.0
@export var ground_acceleration: float = 16.0
@export var ground_deceleration: float = 12.0
@export var gravity: float = 9.8
@export var ground_turn_speed: float = 3.0
@export var sharp_turn_braking: float = 10.0

@export_group("Jumping")
@export var jump_velocity: float = 6.0
@export var air_acceleration: float = 3.0
@export var air_turn_speed: float = 1.2

@export_group("Sliding")
@export var slide_min_speed: float = 8.0
@export var slide_stop_speed: float = 3.0
@export var slide_friction: float = 2.0
@export var slide_turn_speed: float = 1.0

var is_sliding: bool = false

@export var mouse_sensitivity: float = 0.002

var spawn_transform: Transform3D

@onready var head: Node3D = $Head
@onready var camera: Camera3D = $Head/Camera


func _ready() -> void:
	spawn_transform = global_transform
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

	if event is InputEventMouseButton:
		if event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

	if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		return

	if event is InputEventMouseMotion:
		rotate_y(-event.relative.x * mouse_sensitivity)

		head.rotate_x(-event.relative.y * mouse_sensitivity)

		head.rotation.x = clampf(
			head.rotation.x,
			deg_to_rad(-89.0),
			deg_to_rad(89.0)
		)

func _physics_process(delta: float) -> void:
	if global_position.y < -20.0 or Input.is_action_just_pressed("restart_race"):
		respawn()
		return

	apply_gravity(delta)
	update_slide_state()
	handle_movement(delta)
	handle_jump()
	move_and_slide()

func apply_gravity(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= gravity * delta

func handle_jump() -> void:
	if Input.is_action_just_pressed("jump") and is_on_floor():
		is_sliding = false
		velocity.y = jump_velocity

func handle_movement(delta: float) -> void:
	var input_dir: Vector2 = Input.get_vector(
		"move_left",
		"move_right",
		"move_forward",
		"move_backward"
	)

	var direction: Vector3 = (
		transform.basis * Vector3(input_dir.x, 0, input_dir.y)
	).normalized()

	var horizontal_velocity := Vector3(
		velocity.x,
		0,
		velocity.z
	)

	if is_sliding:
		horizontal_velocity = handle_slide_movement(
			horizontal_velocity,
			direction,
			delta
		)

	elif is_on_floor():
		horizontal_velocity = handle_ground_movement(
			horizontal_velocity,
			direction,
			delta
		)

	else:
		horizontal_velocity = handle_air_movement(
			horizontal_velocity,
			direction,
			delta
		)

	velocity.x = horizontal_velocity.x
	velocity.z = horizontal_velocity.z


func handle_ground_movement(
	horizontal_velocity: Vector3,
	direction: Vector3,
	delta: float
) -> Vector3:

	if direction == Vector3.ZERO:
		return horizontal_velocity.move_toward(
			Vector3.ZERO,
			ground_deceleration * delta
		)

	var speed: float = horizontal_velocity.length()

	if speed < 0.01:
		return direction * ground_acceleration * delta

	var current_direction := horizontal_velocity.normalized()

	var alignment: float = current_direction.dot(direction)

	var current_2d := Vector2(
		current_direction.x,
		current_direction.z
	)

	var target_2d := Vector2(
		direction.x,
		direction.z
	)

	var turn_angle: float = current_2d.angle_to(target_2d)
	var max_turn: float = ground_turn_speed * delta

	var new_2d := current_2d.rotated(
		clampf(turn_angle, -max_turn, max_turn)
	)

	var new_direction := Vector3(
		new_2d.x,
		0.0,
		new_2d.y
	).normalized()

	if alignment < 0.0:
		speed = move_toward(
			speed,
			0.0,
			sharp_turn_braking * -alignment * delta
		)
	elif speed < move_speed:
		speed = move_toward(
			speed,
			move_speed,
			ground_acceleration * delta
		)

	return new_direction * speed

func respawn() -> void:
	global_transform = spawn_transform
	velocity = Vector3.ZERO
	head.rotation = Vector3.ZERO
	is_sliding = false

func handle_air_movement(
	horizontal_velocity: Vector3,
	direction: Vector3,
	delta: float
) -> Vector3:

	if direction == Vector3.ZERO:
		return horizontal_velocity

	var speed: float = horizontal_velocity.length()

	if speed < 0.01:
		return direction * air_acceleration * delta

	var current_direction := horizontal_velocity.normalized()

	var current_2d := Vector2(
		current_direction.x,
		current_direction.z
	)

	var target_2d := Vector2(
		direction.x,
		direction.z
	)

	var turn_angle: float = current_2d.angle_to(target_2d)
	var max_turn: float = air_turn_speed * delta

	var new_2d := current_2d.rotated(
		clampf(turn_angle, -max_turn, max_turn)
	)

	var new_direction := Vector3(
		new_2d.x,
		0.0,
		new_2d.y
	).normalized()

	if speed < move_speed:
		speed = move_toward(
			speed,
			move_speed,
			air_acceleration * delta
		)

	return new_direction * speed

func update_slide_state() -> void:
	var horizontal_speed := Vector2(
		velocity.x,
		velocity.z
	).length()

	if not is_on_floor() or not Input.is_action_pressed("slide"):
		is_sliding = false
		return

	if is_sliding:
		if horizontal_speed <= slide_stop_speed:
			is_sliding = false
	elif horizontal_speed >= slide_min_speed:
		is_sliding = true

func handle_slide_movement(
	horizontal_velocity: Vector3,
	direction: Vector3,
	delta: float
) -> Vector3:

	var speed: float = horizontal_velocity.length()

	if speed < 0.01:
		return Vector3.ZERO

	var current_direction := horizontal_velocity.normalized()

	if direction != Vector3.ZERO:
		var current_2d := Vector2(
			current_direction.x,
			current_direction.z
		)

		var target_2d := Vector2(
			direction.x,
			direction.z
		)

		var turn_angle: float = current_2d.angle_to(target_2d)
		var max_turn: float = slide_turn_speed * delta

		var new_2d := current_2d.rotated(
			clampf(turn_angle, -max_turn, max_turn)
		)

		current_direction = Vector3(
			new_2d.x,
			0.0,
			new_2d.y
		).normalized()

	speed = move_toward(
		speed,
		0.0,
		slide_friction * delta
	)

	return current_direction * speed
