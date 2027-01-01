extends CharacterBody3D

@export var race_manager: Node
@export var environment_manager: Node
@export var mouse_sensitivity: float = 0.002

@export_group("Movement")
@export var move_speed: float = 16.0
@export var max_horizontal_speed: float = 30.0
@export var ground_acceleration: float = 24.0
@export var ground_deceleration: float = 32.0
@export var gravity: float = 9.8

@export var ground_turn_speed: float = 6.5
@export var sharp_turn_braking: float = 30.0
@export var backward_braking: float = 48.0
@export var slide_braking: float = 25.0
@export var air_braking: float = 9.0

@export var precision_speed: float = 6.0
@export var precision_acceleration: float = 36.0

@export_group("Jumping")
@export var jump_velocity: float = 6.0
@export var fall_gravity_multiplier: float = 1.25
@export var air_acceleration: float = 3.0
@export var air_turn_speed: float = 1.5

@export_group("Sliding")
@export var slide_min_speed: float = 8.0
@export var slide_stop_speed: float = 3.0
@export var slide_turn_speed: float = 1.3
@export var slide_friction: float = 1.5

@export var slide_boost_multiplier: float = 1.3
@export var slide_boost_duration: float = 0.3
@export var slide_preserve_duration: float = 0.3
@export var slide_speed_limit: float = 24.0
@export var slide_boost_cooldown: float = 1.0

@export_group("Camera Effects")
@export var standing_camera_height: float = 1.6
@export var sliding_camera_height: float = 0.7

@export var normal_fov: float = 90.0
@export var sliding_fov: float = 100.0

@export var slide_camera_tilt: float = 3.0
@export var camera_transition_speed: float = 12.0

@export var grapple_fov_bonus: float = 4.0
@export var grapple_attach_fov_bonus: float = 4.0

@export_group("Movement Audio")
@export var slide_min_volume: float = -30.0
@export var slide_max_volume: float = -18.0
@export var slide_min_pitch: float = 0.85
@export var slide_max_pitch: float = 1.05
@export var audio_transition_speed: float = 12.0

@export_group("Wind Audio")
@export var wind_start_speed: float = 5.5
@export var wind_max_speed: float = 25.0
@export var wind_min_volume: float = -40.0
@export var wind_max_volume: float = -16.0
@export var wind_min_pitch: float = 0.85
@export var wind_max_pitch: float = 1.15
@export var wind_transition_speed: float = 5.0

@export_group("Collision")
@export var standing_height: float = 1.8
@export var sliding_height: float = 1.0

@export_group("Slopes")
@export var slope_min_angle: float = 3.0

@export var running_slope_acceleration: float = 12.0
@export var running_slope_speed_limit: float = 20.0

@export var sliding_slope_acceleration: float = 32.0
@export var sliding_slope_speed_limit: float = 28.0

@export_group("Edge Grinding")
@export var edge_grinding_enabled: bool = true
@export var edge_min_speed: float = 12.0
@export var edge_acceleration: float = 14.0
@export var edge_speed_limit: float = 30.0

@export_group("Grappling")
@export var grapple_range: float = 40.0
@export var grapple_acceleration: float = 30.0
@export var grapple_speed_limit: float = 30.0
@export var grapple_release_distance: float = 1.5
@export var grapple_cable_radius: float = 0.025
@export var grapple_obstruction_tolerance: float = 0.15
@export var grapple_air_turn_speed: float = 3.0
@export var grapple_attach_pull_multiplier: float = 2.0
@export var grapple_attach_pull_duration: float = 0.15

@export_range(0.0, 10.0, 0.1)
var grapple_steering_strength: float = 2.5

@export_range(0.0, 0.8, 0.05)
var grapple_initial_redirect: float = 0.3

@export_subgroup("Targeting Assistance")
@export var grapple_assist_enabled: bool = true
@export_range(0.0, 15.0, 0.5)
var grapple_assist_angle: float = 5.0

@export_group("Pulse Weapon")
@export var pulse_range: float = 100.0
@export var pulse_cooldown: float = 0.3
@export var pulse_beam_duration: float = 0.08
@export var pulse_beam_radius: float = 0.015
@export var pulse_impact_duration: float = 0.12
@export var pulse_impact_radius: float = 0.12
@export var pulse_color: Color = Color("#FFDA20")
@export var pulse_hit_duration: float = 0.15

@export_group("Air Diving")
@export var air_dive_acceleration: float = 55.0
@export var air_dive_max_speed: float = 25.0

@export_subgroup("Landing Conversion")
@export var dive_landing_boost_enabled: bool = true
@export var dive_landing_min_angle: float = 8.0
@export var dive_landing_min_speed: float = 8.0
@export var dive_landing_min_alignment: float = 0.7
@export var dive_landing_conversion: float = 0.35
@export var dive_landing_max_boost: float = 8.0

var is_sliding: bool = false
var slide_time: float = 0.0
var slide_entry_speed: float = 0.0
var slide_target_speed: float = 0.0
var slide_cooldown_remaining: float = 0.0
var detected_edge: String = "NONE"
var edge_debug: String = ""
var is_crouched: bool = false
var is_grinding: bool = false
var spawn_transform: Transform3D
var can_grapple: bool = false
var grapple_target: Vector3 = Vector3.ZERO
var grapple_distance: float = 0.0
var is_grappling: bool = false
var grapple_anchor: Vector3 = Vector3.ZERO
var pulse_cooldown_remaining: float = 0.0
var pulse_beam_remaining: float = 0.0
var pulse_impact_remaining: float = 0.0
var pulse_visual_start: Vector3 = Vector3.ZERO
var pulse_visual_end: Vector3 = Vector3.ZERO
var pulse_hit_remaining: float = 0.0
var has_pulse_target: bool = false
var grapple_attached_body: Node3D = null
var grapple_local_anchor: Vector3 = Vector3.ZERO
var is_diving: bool = false
var grapple_target_body: Node3D = null
var grapple_attach_pull_remaining: float = 0.0
var grapple_tension_mix: float = 0.0

@onready var head: Node3D = $Head
@onready var camera: Camera3D = $Head/Camera
@onready var slide_audio: AudioStreamPlayer = $MovementAudio/SlideAudio
@onready var wind_audio: AudioStreamPlayer = $MovementAudio/WindAudio
@onready var grapple_attach_audio: AudioStreamPlayer = $MovementAudio/GrappleAttachAudio
@onready var grapple_tension_audio: AudioStreamPlayer = $MovementAudio/GrappleTensionAudio
@onready var grapple_release_audio: AudioStreamPlayer = $MovementAudio/GrappleReleaseAudio
@onready var pulse_fire_audio: AudioStreamPlayer = $MovementAudio/PulseFireAudio
@onready var pulse_impact_audio: AudioStreamPlayer3D = $MovementAudio/PulseImpactAudio
@onready var pulse_switch_audio: AudioStreamPlayer = $MovementAudio/PulseSwitchAudio
@onready var collision_shape: CollisionShape3D = $CollisionShape3D
@onready var stand_check: ShapeCast3D = $StandCheck
@onready var edge_detector: Node3D = $EdgeDetector
@onready var centre_ray: RayCast3D = $EdgeDetector/CentreRay
@onready var left_ray: RayCast3D = $EdgeDetector/LeftRay
@onready var right_ray: RayCast3D = $EdgeDetector/RightRay
@onready var front_left_ray: RayCast3D = $EdgeDetector/FrontLeftRay
@onready var front_right_ray: RayCast3D = $EdgeDetector/FrontRightRay
@onready var rear_left_ray: RayCast3D = $EdgeDetector/RearLeftRay
@onready var rear_right_ray: RayCast3D = $EdgeDetector/RearRightRay
@onready var grapple_ray: RayCast3D = $Head/Camera/GrappleRay
@onready var grapple_cable: MeshInstance3D = $GrappleCable
@onready var grapple_origin: Marker3D = $Head/Camera/GrappleOrigin
@onready var pulse_ray: RayCast3D = $Head/Camera/PulseRay
@onready var pulse_beam: MeshInstance3D = $PulseBeam
@onready var pulse_impact: MeshInstance3D = $PulseImpact

@export var grapple_tension_volume_db: float = -6.0
@export var grapple_tension_fade_in: float = 0.06
@export var grapple_tension_fade_out: float = 0.10

var pulse_material: StandardMaterial3D

func _ready() -> void:
	spawn_transform = global_transform
	
	if is_instance_valid(race_manager):
		race_manager.race_reset.connect(_on_race_reset)
	
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

	collision_shape.shape = collision_shape.shape.duplicate()
	
	centre_ray.add_exception(self)
	left_ray.add_exception(self)
	right_ray.add_exception(self)
	front_left_ray.add_exception(self)
	front_right_ray.add_exception(self)
	rear_left_ray.add_exception(self)
	rear_right_ray.add_exception(self)
	
	grapple_ray.add_exception(self)
	
	grapple_ray.set_collision_mask_value(1, true)
	grapple_ray.set_collision_mask_value(2, true)
	grapple_ray.set_collision_mask_value(3, true)
	
	grapple_ray.target_position = Vector3(
		0.0,
		0.0,
		-grapple_range
	)
	
	var cable_mesh := CylinderMesh.new()

	cable_mesh.top_radius = grapple_cable_radius
	cable_mesh.bottom_radius = grapple_cable_radius
	cable_mesh.height = 1.0
	cable_mesh.radial_segments = 8

	grapple_cable.mesh = cable_mesh
	grapple_cable.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	var cable_material := StandardMaterial3D.new()
	cable_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	cable_material.albedo_color = Color("#58C4FF")
	cable_material.emission_enabled = true
	cable_material.emission = Color("#58C4FF")

	grapple_cable.material_override = cable_material
	grapple_cable.visible = false
	
	pulse_ray.add_exception(self)

	pulse_ray.target_position = Vector3(
		0.0,
		0.0,
		-pulse_range
	)
	
	setup_pulse_visuals()
	
	SettingsManager.accessibility_settings_changed.connect(
		apply_accessibility_effects
	)
	
	pulse_impact_audio.top_level = true

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

	if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		return

	if event is InputEventMouseMotion:
		var effective_sensitivity: float = (
			mouse_sensitivity * SettingsManager.mouse_sensitivity
		)

		rotate_y(
			-event.screen_relative.x * effective_sensitivity
		)

		var vertical_input: float = (
			-event.screen_relative.y * effective_sensitivity
		)

		if SettingsManager.invert_y:
			vertical_input *= -1.0

		head.rotate_x(vertical_input)

		head.rotation.x = clampf(
			head.rotation.x,
			deg_to_rad(-89.0),
			deg_to_rad(89.0)
		)

func _physics_process(delta: float) -> void:
	if Input.is_action_just_pressed("restart_race"):
		if is_instance_valid(race_manager):
			race_manager.reset_race()
		else:
			respawn()

		return

	if Input.is_action_just_pressed("restart_checkpoint"):
		respawn(true)
		return

	if global_position.y < -20.0:
		respawn(true)
		return

	apply_gravity(delta)
	update_slide_state(delta)
	handle_grapple_input()
	handle_movement(delta)
	handle_jump()
	update_posture()
	apply_grapple_acceleration(delta)
	
	apply_air_dive(delta)
	apply_horizontal_speed_limit()

	var was_on_floor := is_on_floor()
	var was_diving := is_diving
	var impact_velocity := velocity

	move_and_slide()

	if not was_on_floor and is_on_floor():
		apply_dive_landing_boost(
			impact_velocity,
			was_diving
		)

	update_edge_detection()
	
	update_grapple_target()
	update_pulse_target()
	handle_pulse_input(delta)

func apply_gravity(delta: float) -> void:
	if is_on_floor():
		if not is_grappling:
			velocity.y = 0.0
		return

	var gravity_multiplier: float = 1.0

	if velocity.y < 0.0 and not is_grappling and not is_diving:
		gravity_multiplier = fall_gravity_multiplier

	velocity.y -= gravity * gravity_multiplier * delta

func handle_jump() -> void:
	if Input.is_action_just_pressed("jump") and is_on_floor():
		if (is_crouched or is_sliding) and not can_stand():
			return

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
	
	var braking_backwards := (
	input_dir.y > 0.0
	and is_zero_approx(input_dir.x)
	and horizontal_velocity.dot(direction) < 0.0
	and not is_grappling
)

	if braking_backwards:
		var braking_strength := backward_braking

		if is_sliding:
			braking_strength = slide_braking

			# Prevent the slide boost from fighting the brake.
			slide_time = maxf(
				slide_time,
				slide_boost_duration + slide_preserve_duration
			)

		elif not is_on_floor():
			braking_strength = air_braking

		horizontal_velocity = horizontal_velocity.move_toward(
			Vector3.ZERO,
			braking_strength * delta
		)

		velocity.x = horizontal_velocity.x
		velocity.z = horizontal_velocity.z
		return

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

	# Brake when no movement input is held.
	if direction == Vector3.ZERO:
		return horizontal_velocity.move_toward(
			Vector3.ZERO,
			ground_deceleration * delta
		)

	var speed: float = horizontal_velocity.length()

	# Responsive movement at lower speeds.
	if speed < precision_speed:
		var new_velocity := horizontal_velocity.move_toward(
			direction * move_speed,
			precision_acceleration * delta
		)

		return apply_slope_acceleration(
			new_velocity,
			delta
		)

	var current_direction := horizontal_velocity.normalized()

	var alignment := current_direction.dot(direction)

	# Actively brake when opposing current momentum.
	if alignment < -0.5:
		return horizontal_velocity.move_toward(
			Vector3.ZERO,
			sharp_turn_braking * delta
		)

	# Rotate towards the desired movement direction.
	var current_2d := Vector2(
		current_direction.x,
		current_direction.z
	)

	var target_2d := Vector2(
		direction.x,
		direction.z
	)

	var turn_angle := current_2d.angle_to(target_2d)
	var max_turn := ground_turn_speed * delta

	var new_2d := current_2d.rotated(
		clampf(turn_angle, -max_turn, max_turn)
	)

	var new_direction := Vector3(
		new_2d.x,
		0.0,
		new_2d.y
	).normalized()

	# Reduce speed during sharper directional changes.
	if alignment < 0.5:
		speed = move_toward(
			speed,
			0.0,
			sharp_turn_braking * (0.5 - alignment) * delta
		)

	# Accelerate without removing boosted momentum.
	elif speed < move_speed:
		speed = move_toward(
			speed,
			move_speed,
			ground_acceleration * delta
		)

	return apply_slope_acceleration(
		new_direction * speed,
		delta
	)

func _on_race_reset() -> void:
	respawn(false)

func respawn(use_checkpoint: bool = false) -> void:
	if use_checkpoint and is_instance_valid(race_manager):
		race_manager.register_checkpoint_respawn()
	
	if use_checkpoint and is_instance_valid(environment_manager):
		environment_manager.restore_snapshot()
	
	if (
		use_checkpoint
		and is_instance_valid(race_manager)
		and race_manager.has_checkpoint_spawn
	):
		global_transform = race_manager.checkpoint_spawn
	else:
		global_transform = spawn_transform

	velocity = Vector3.ZERO
	head.rotation = Vector3.ZERO

	is_sliding = false
	is_diving = false
	slide_time = 0.0
	slide_entry_speed = 0.0
	slide_target_speed = 0.0
	slide_cooldown_remaining = 0.0
	
	head.position.y = standing_camera_height
	camera.fov = SettingsManager.field_of_view
	camera.rotation.z = 0.0
	
	slide_audio.stop()
	slide_audio.volume_db = -60.0
	slide_audio.pitch_scale = 1.0
	
	wind_audio.stop()
	wind_audio.volume_db = wind_min_volume
	wind_audio.pitch_scale = wind_min_pitch
	
	grapple_attach_audio.stop()
	
	grapple_tension_audio.stop()
	grapple_tension_audio.volume_db = -60.0
	grapple_tension_mix = 0.0
	
	pulse_fire_audio.stop()
	pulse_impact_audio.stop()
	pulse_switch_audio.stop()
	
	set_crouched(false)
	
	# Reset edge detection.
	detected_edge = "NONE"
	edge_debug = ""
	is_grinding = false
	
	# Reset grappling
	stop_grapple(false)
	grapple_release_audio.stop()
	
	can_grapple = false
	grapple_target = Vector3.ZERO
	grapple_distance = 0.0
	grapple_target_body = null
	
	grapple_cable.hide()
	
	pulse_cooldown_remaining = 0.0
	pulse_hit_remaining = 0.0
	pulse_beam_remaining = 0.0
	pulse_impact_remaining = 0.0
	pulse_beam.hide()
	pulse_impact.hide()
	has_pulse_target = false
	pulse_visual_start = Vector3.ZERO
	pulse_visual_end = Vector3.ZERO
	
	is_diving = false
	reset_physics_interpolation()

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
	var turn_speed: float = air_turn_speed

	if is_grappling:
		turn_speed = grapple_air_turn_speed

	var max_turn: float = turn_speed * delta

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

func update_slide_state(delta: float) -> void:
	slide_cooldown_remaining = maxf(
		0.0,
		slide_cooldown_remaining - delta
	)

	if is_grappling or not is_on_floor():
		is_sliding = false
		return

	var horizontal_speed: float = Vector2(
		velocity.x,
		velocity.z
	).length()

	if SettingsManager.is_slide_toggle():
		if Input.is_action_just_pressed("slide"):
			if is_sliding:
				is_sliding = false

			elif horizontal_speed >= slide_min_speed:
				start_slide(horizontal_speed)

		if is_sliding and horizontal_speed <= slide_stop_speed:
			is_sliding = false

		return

	# Standard hold behaviour
	if not Input.is_action_pressed("slide"):
		is_sliding = false
		return

	if is_sliding:
		if horizontal_speed <= slide_stop_speed:
			is_sliding = false

	elif horizontal_speed >= slide_min_speed:
		start_slide(horizontal_speed)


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

	slide_time += delta

	if slide_time <= slide_boost_duration:
		var boost_acceleration: float = (
			(slide_target_speed - slide_entry_speed)
			/ slide_boost_duration
		)

		if speed < slide_target_speed:
			speed = minf(
				speed + boost_acceleration * delta,
				slide_target_speed
			)

	elif slide_time > slide_boost_duration + slide_preserve_duration:
		speed = move_toward(
			speed,
			0.0,
			slide_friction * delta
		)

	var final_velocity := current_direction * speed

	final_velocity = apply_slope_acceleration(
		final_velocity,
		delta
	)

	final_velocity = apply_edge_acceleration(
		final_velocity,
		delta
	)

	return final_velocity

func start_slide(horizontal_speed: float) -> void:
	is_sliding = true
	slide_time = 0.0
	slide_entry_speed = horizontal_speed
	slide_target_speed = horizontal_speed

	if slide_cooldown_remaining <= 0.0:
		slide_target_speed = maxf(
			horizontal_speed,
			minf(
				horizontal_speed * slide_boost_multiplier,
				slide_speed_limit
			)
		)

		slide_cooldown_remaining = slide_boost_cooldown
	else:
		slide_time = slide_boost_duration + slide_preserve_duration

func update_camera_effects(delta: float) -> void:
	var target_height: float = (
		sliding_camera_height if is_crouched
		else standing_camera_height
	)

	var effects_strength: float = (
		SettingsManager.get_effective_camera_strength()
	)

	var target_fov: float = SettingsManager.field_of_view

	if is_sliding:
		target_fov += (
			(sliding_fov - normal_fov) * effects_strength
		)

	if is_grappling:
		target_fov += (
			grapple_fov_bonus * effects_strength
		)

	if grapple_attach_pull_remaining > 0.0:
		target_fov += (
			grapple_attach_fov_bonus * effects_strength
		)

	var target_tilt: float = (
		deg_to_rad(slide_camera_tilt) * effects_strength
		if is_sliding
		else 0.0
	)

	var weight: float = (
		1.0 - exp(-camera_transition_speed * delta)
	)

	head.position.y = lerpf(
		head.position.y,
		target_height,
		weight
	)

	camera.fov = lerpf(
		camera.fov,
		target_fov,
		weight
	)

	camera.rotation.z = lerpf(
		camera.rotation.z,
		target_tilt,
		weight
	)

func _process(delta: float) -> void:
	update_camera_effects(delta)
	update_slide_audio(delta)
	update_wind_audio(delta)
	update_grapple_tension_audio(delta)
	update_grapple_anchor()
	update_grapple_cable()
	update_pulse_visuals(delta)

func update_slide_audio(delta: float) -> void:
	var speed := Vector2(
		velocity.x,
		velocity.z
	).length()

	var speed_ratio := clampf(
		speed / slide_speed_limit,
		0.0,
		1.0
	)

	var target_volume: float = -60.0
	var target_pitch: float = 1.0

	if is_sliding:
		target_volume = lerpf(
			slide_min_volume,
			slide_max_volume,
			speed_ratio
		)

		target_pitch = lerpf(
			slide_min_pitch,
			slide_max_pitch,
			speed_ratio
		)

		if not slide_audio.playing:
			slide_audio.volume_db = -60.0
			slide_audio.play()

	var weight := 1.0 - exp(
		-audio_transition_speed * delta
	)

	slide_audio.volume_db = lerpf(
		slide_audio.volume_db,
		target_volume,
		weight
	)

	slide_audio.pitch_scale = lerpf(
		slide_audio.pitch_scale,
		target_pitch,
		weight
	)

	if not is_sliding and slide_audio.volume_db <= -55.0:
		slide_audio.stop()

func update_wind_audio(delta: float) -> void:
	var speed := Vector2(
		velocity.x,
		velocity.z
	).length()

	var speed_ratio := clampf(
		inverse_lerp(
			wind_start_speed,
			wind_max_speed,
			speed
		),
		0.0,
		1.0
	)

	var target_volume := lerpf(
		wind_min_volume,
		wind_max_volume,
		speed_ratio
	)

	var target_pitch := lerpf(
		wind_min_pitch,
		wind_max_pitch,
		speed_ratio
	)

	var weight := 1.0 - exp(
		-wind_transition_speed * delta
	)

	if speed > wind_start_speed and not wind_audio.playing:
		wind_audio.volume_db = wind_min_volume
		wind_audio.play()

	wind_audio.volume_db = lerpf(
		wind_audio.volume_db,
		target_volume,
		weight
	)

	wind_audio.pitch_scale = lerpf(
		wind_audio.pitch_scale,
		target_pitch,
		weight
	)

	if speed <= wind_start_speed and wind_audio.volume_db <= wind_min_volume + 2.0:
		wind_audio.stop()

func update_grapple_tension_audio(delta: float) -> void:
	var target_mix: float = 1.0 if is_grappling else 0.0

	var fade_duration: float = (
		grapple_tension_fade_in if is_grappling
		else grapple_tension_fade_out
	)

	if is_grappling and not grapple_tension_audio.playing:
		grapple_tension_audio.volume_db = -60.0
		grapple_tension_audio.play()

	grapple_tension_mix = move_toward(
		grapple_tension_mix,
		target_mix,
		delta / maxf(fade_duration, 0.001)
	)

	var target_gain: float = db_to_linear(
		grapple_tension_volume_db
	)

	grapple_tension_audio.volume_db = linear_to_db(
		maxf(grapple_tension_mix * target_gain, 0.001)
	)

	if not is_grappling and grapple_tension_mix <= 0.0:
		grapple_tension_audio.stop()

func set_crouched(crouched: bool) -> void:
	is_crouched = crouched

	var target_height: float = (
		sliding_height if is_crouched
		else standing_height
	)

	var capsule := collision_shape.shape as CapsuleShape3D

	capsule.height = target_height
	collision_shape.position.y = target_height / 2.0

func update_posture() -> void:
	if is_sliding:
		if not is_crouched:
			set_crouched(true)

	elif is_crouched and can_stand():
		set_crouched(false)

func can_stand() -> bool:
	stand_check.force_shapecast_update()
	return not stand_check.is_colliding()

func apply_slope_acceleration(
	horizontal_velocity: Vector3,
	delta: float
) -> Vector3:

	if not is_on_floor():
		return horizontal_velocity

	var floor_normal := get_floor_normal()

	var slope_angle := rad_to_deg(
		floor_normal.angle_to(Vector3.UP)
	)

	if slope_angle < slope_min_angle:
		return horizontal_velocity

	var downhill := Vector3.DOWN.slide(floor_normal)
	downhill.y = 0.0

	var slope_strength := downhill.length()

	if slope_strength < 0.001:
		return horizontal_velocity

	var downhill_direction := downhill.normalized()
	var speed := horizontal_velocity.length()

	if speed < 0.01:
		return horizontal_velocity

	var movement_direction := horizontal_velocity.normalized()

	var alignment := maxf(
		movement_direction.dot(downhill_direction),
		0.0
	)

	var acceleration_strength := (
		sliding_slope_acceleration if is_sliding
		else running_slope_acceleration
	)

	var speed_limit := (
		sliding_slope_speed_limit if is_sliding
		else running_slope_speed_limit
	)

	var acceleration := (
		acceleration_strength
		* slope_strength
		* alignment
	)

	if speed < speed_limit:
		speed = minf(
			speed + acceleration * delta,
			speed_limit
		)

	return movement_direction * speed

func update_edge_detection() -> void:
	detected_edge = "NONE"
	is_grinding = false
	
	if not edge_grinding_enabled:
		edge_debug = "Grinding disabled"
		return

	if not is_on_floor():
		edge_debug = "Airborne"
		return

	if not is_sliding:
		edge_debug = "Edge detection inactive"
		return

	edge_debug = "Below grinding speed"

	var horizontal_velocity := Vector3(
		velocity.x,
		0.0,
		velocity.z
	)

	if horizontal_velocity.length() < maxf(edge_min_speed, 0.1):
		return

	edge_detector.look_at(
		edge_detector.global_position
		+ horizontal_velocity.normalized(),
		Vector3.UP
	)

	centre_ray.force_raycast_update()
	left_ray.force_raycast_update()
	right_ray.force_raycast_update()

	front_left_ray.force_raycast_update()
	front_right_ray.force_raycast_update()
	rear_left_ray.force_raycast_update()
	rear_right_ray.force_raycast_update()
	
	edge_debug = "C:%s L:%s R:%s\nFL:%s FR:%s RL:%s RR:%s" % [
	int(centre_ray.is_colliding()),
	int(left_ray.is_colliding()),
	int(right_ray.is_colliding()),
	int(front_left_ray.is_colliding()),
	int(front_right_ray.is_colliding()),
	int(rear_left_ray.is_colliding()),
	int(rear_right_ray.is_colliding())
	]

	var centre_ground := centre_ray.is_colliding()
	var left_ground := left_ray.is_colliding()
	var right_ground := right_ray.is_colliding()

	if not centre_ground:
		return

	if left_ground and not right_ground:
		detected_edge = "RIGHT"

		is_grinding = (
			front_left_ray.is_colliding()
			and rear_left_ray.is_colliding()
			and not front_right_ray.is_colliding()
			and not rear_right_ray.is_colliding()
		)

	elif right_ground and not left_ground:
		detected_edge = "LEFT"

		is_grinding = (
			front_right_ray.is_colliding()
			and rear_right_ray.is_colliding()
			and not front_left_ray.is_colliding()
			and not rear_left_ray.is_colliding()
		)

func apply_edge_acceleration(
	horizontal_velocity: Vector3,
	delta: float
) -> Vector3:
	
	if not edge_grinding_enabled:
		return horizontal_velocity

	if not is_grinding or not is_sliding or not is_on_floor():
		return horizontal_velocity

	var speed := horizontal_velocity.length()

	if speed < edge_min_speed or speed < 0.01:
		return horizontal_velocity

	if speed >= edge_speed_limit:
		return horizontal_velocity

	var new_speed := minf(
		speed + edge_acceleration * delta,
		edge_speed_limit
	)

	return horizontal_velocity.normalized() * new_speed

func update_grapple_target() -> void:
	can_grapple = false
	grapple_target = Vector3.ZERO
	grapple_distance = 0.0
	grapple_target_body = null

	grapple_ray.force_raycast_update()

	# Direct crosshair hits always take priority.
	if grapple_ray.is_colliding():
		var collider := grapple_ray.get_collider()

		if is_valid_grapple_target(collider):
			set_grapple_target(
				collider as Node3D,
				grapple_ray.get_collision_point()
			)
			return

	# Search nearby visible targets.
	if grapple_assist_enabled:
		find_assisted_grapple_target()

func start_grapple() -> void:
	update_grapple_target()

	if not can_grapple:
		return

	if not is_instance_valid(grapple_target_body):
		return

	grapple_attached_body = grapple_target_body
	grapple_anchor = grapple_target

	grapple_local_anchor = grapple_attached_body.to_local(
		grapple_anchor
	)

	is_grappling = true
	is_sliding = false
	is_grinding = false
	
	grapple_attach_pull_remaining = grapple_attach_pull_duration
	
	apply_initial_grapple_redirect()
	grapple_attach_audio.stop()	
	grapple_attach_audio.play()

func stop_grapple(play_release_sound: bool = true) -> void:
	if is_grappling and play_release_sound:
		grapple_release_audio.stop()
		grapple_release_audio.play()
	
	is_grappling = false
	grapple_anchor = Vector3.ZERO

	grapple_attached_body = null
	grapple_local_anchor = Vector3.ZERO
	
	grapple_attach_pull_remaining = 0.0

func handle_grapple_input() -> void:
	if SettingsManager.is_grapple_toggle():
		if Input.is_action_just_pressed("grapple"):
			if is_grappling:
				stop_grapple()
			else:
				start_grapple()

		return

	# Standard hold behaviour
	if Input.is_action_just_pressed("grapple"):
		start_grapple()

	if not Input.is_action_pressed("grapple"):
		if is_grappling:
			stop_grapple()

func apply_grapple_acceleration(delta: float) -> void:
	if not is_grappling:
		return

	update_grapple_anchor()

	if not is_grappling:
		return

	if is_grapple_obstructed():
		stop_grapple()
		return

	var offset := grapple_anchor - camera.global_position
	var distance := offset.length()

	if distance <= grapple_release_distance:
		stop_grapple()
		return

	var grapple_direction := offset.normalized()
	var previous_speed := velocity.length()

	var pull_acceleration: float = grapple_acceleration

	if grapple_attach_pull_remaining > 0.0:
		pull_acceleration *= grapple_attach_pull_multiplier
		grapple_attach_pull_remaining = maxf(
			0.0,
			grapple_attach_pull_remaining - delta
		)

	velocity += grapple_direction * pull_acceleration * delta

	var speed_limit := maxf( 
		previous_speed,
		grapple_speed_limit
	)

	velocity = velocity.limit_length(speed_limit)
	
	redirect_grapple_momentum(
		grapple_anchor - camera.global_position,
		delta
	)

func update_grapple_cable() -> void:
	if not is_grappling:
		grapple_cable.visible = false
		return

	var start := grapple_origin.global_position
	var end := grapple_anchor

	var offset := end - start
	var distance := offset.length()

	if distance < 0.01:
		grapple_cable.visible = false
		return

	grapple_cable.visible = true

	grapple_cable.global_position = (start + end) / 2.0

	var cable_mesh := grapple_cable.mesh as CylinderMesh
	cable_mesh.height = distance

	var cable_direction := offset.normalized()

	grapple_cable.global_basis = Basis(
		Quaternion(Vector3.UP, cable_direction)
	)

func is_grapple_obstructed() -> bool:
	if not is_grappling:
		return false

	var origin := camera.global_position
	var space_state := get_world_3d().direct_space_state

	var query := PhysicsRayQueryParameters3D.create(
		origin,
		grapple_anchor,
		grapple_ray.collision_mask
	)

	query.exclude = [get_rid()]

	var result := space_state.intersect_ray(query)

	if result.is_empty():
		return false

	var hit_position: Vector3 = result["position"]

	return hit_position.distance_to(
		grapple_anchor
	) > grapple_obstruction_tolerance

func fire_pulse() -> void:
	pulse_cooldown_remaining = pulse_cooldown
	
	pulse_fire_audio.pitch_scale = randf_range(0.96, 1.04)
	pulse_fire_audio.play()

	pulse_ray.force_raycast_update()

	var start := grapple_origin.global_position
	var end := pulse_ray.to_global(
		pulse_ray.target_position
	)

	pulse_impact_remaining = 0.0
	pulse_impact.hide()

	if pulse_ray.is_colliding():
		var collider := pulse_ray.get_collider()
		
		if is_instance_valid(collider):
			if collider.has_method("receive_pulse"):
				var result: Variant = collider.call("receive_pulse")

				if result is bool and result:
					pulse_hit_remaining = pulse_hit_duration
					pulse_switch_audio.play()

		end = pulse_ray.get_collision_point()
		
		pulse_impact_audio.global_position = end
		pulse_impact_audio.pitch_scale = randf_range(0.92, 1.08)
		pulse_impact_audio.play()

		pulse_impact.global_position = (
			end + pulse_ray.get_collision_normal() * 0.05
		)

		pulse_impact_remaining = pulse_impact_duration
		pulse_impact.scale = Vector3.ONE * 0.65
		
		if not SettingsManager.reduce_flashes:
			pulse_impact.show()
		else:
			pulse_impact.hide()
			pulse_impact_remaining = 0.0

		print_verbose("PULSE HIT: ", collider)

	else:
		print_verbose("PULSE MISSED")

	show_pulse_beam(start, end)

func handle_pulse_input(delta: float) -> void:
	pulse_cooldown_remaining = maxf(
		pulse_cooldown_remaining - delta,
		0.0
	)
	
	pulse_hit_remaining = maxf(
		pulse_hit_remaining - delta,
		0.0
	)

	if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		return

	if pulse_cooldown_remaining > 0.0:
		return

	if Input.is_action_just_pressed("fire"):
		fire_pulse()

func setup_pulse_visuals() -> void:
	var beam_mesh := CylinderMesh.new()

	beam_mesh.top_radius = pulse_beam_radius
	beam_mesh.bottom_radius = pulse_beam_radius
	beam_mesh.height = 1.0
	beam_mesh.radial_segments = 8

	pulse_beam.mesh = beam_mesh

	var impact_mesh := SphereMesh.new()

	impact_mesh.radius = pulse_impact_radius
	impact_mesh.height = pulse_impact_radius * 2.0
	impact_mesh.radial_segments = 12
	impact_mesh.rings = 6

	pulse_impact.mesh = impact_mesh

	pulse_material = StandardMaterial3D.new()

	pulse_material.shading_mode = (
		BaseMaterial3D.SHADING_MODE_UNSHADED
	)

	pulse_beam.material_override = pulse_material
	pulse_impact.material_override = pulse_material

	apply_accessibility_effects()

	pulse_beam.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	pulse_impact.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	pulse_beam.hide()
	pulse_impact.hide()
	
	pulse_beam.top_level = true
	pulse_impact.top_level = true

func show_pulse_beam(
	start: Vector3,
	end: Vector3
) -> void:
	var offset := end - start
	var distance := offset.length()

	if distance < 0.01:
		return

	pulse_visual_start = start
	pulse_visual_end = end

	pulse_beam_remaining = pulse_beam_duration
	pulse_beam.show()

	var beam_mesh := pulse_beam.mesh as CylinderMesh
	beam_mesh.height = distance

	pulse_beam.global_position = (start + end) / 2.0

	pulse_beam.global_basis = Basis(
		Quaternion(Vector3.UP, offset.normalized())
	)

func update_pulse_visuals(delta: float) -> void:
	if pulse_beam_remaining > 0.0:
		pulse_beam_remaining = maxf(
			pulse_beam_remaining - delta,
			0.0
		)

		pulse_beam.global_position = (
			pulse_visual_start + pulse_visual_end
		) / 2.0

		pulse_beam.global_basis = Basis(
			Quaternion(
				Vector3.UP,
				(pulse_visual_end - pulse_visual_start).normalized()
			)
		)

		if pulse_beam_remaining <= 0.0:
			pulse_beam.hide()

	if pulse_impact_remaining > 0.0:
		pulse_impact_remaining = maxf(
			pulse_impact_remaining - delta,
			0.0
		)
		
		var impact_progress := 1.0 - clampf(
			pulse_impact_remaining / maxf(pulse_impact_duration, 0.001),
			0.0,
			1.0
		)
		
		var impact_scale: float
		
		if impact_progress < 0.25:
			impact_scale = lerpf(
				0.65,
				1.25,
				impact_progress / 0.25
			)
		else:
			impact_scale = lerpf(
				1.25,
				0.05,
				(impact_progress - 0.25) / 0.75
			)
		
		pulse_impact.scale = Vector3.ONE * impact_scale

		if pulse_impact_remaining <= 0.0:
			pulse_impact.hide()

func update_pulse_target() -> void:
	has_pulse_target = false

	pulse_ray.force_raycast_update()

	if not pulse_ray.is_colliding():
		return

	var collider := pulse_ray.get_collider()

	if is_instance_valid(collider):
		has_pulse_target = collider.has_method(
			"receive_pulse"
		)

func update_grapple_anchor() -> void:
	if not is_grappling:
		return

	if not is_instance_valid(grapple_attached_body):
		stop_grapple()
		return

	grapple_anchor = grapple_attached_body.to_global(
		grapple_local_anchor
	)

func apply_air_dive(delta: float) -> void:
	if is_on_floor() or is_grappling:
		is_diving = false
		return

	if SettingsManager.is_slide_toggle():
		if Input.is_action_just_pressed("slide"):
			is_diving = not is_diving

	else:
		if Input.is_action_just_pressed("slide"):
			is_diving = true

		if not Input.is_action_pressed("slide"):
			is_diving = false

	if not is_diving:
		return

	velocity.y = maxf(
		velocity.y - air_dive_acceleration * delta,
		-air_dive_max_speed
	)

func redirect_grapple_momentum(
	direction: Vector3,
	delta: float
) -> void:
	var speed := velocity.length()

	if speed < 0.1:
		return

	if direction.length_squared() < 0.0001:
		return

	var current_direction := velocity.normalized()

	var steering_weight := 1.0 - exp(
		-grapple_steering_strength * delta
	)

	var new_direction := current_direction.lerp(
		direction.normalized(),
		steering_weight
	)

	if new_direction.length_squared() < 0.0001:
		return

	velocity = new_direction.normalized() * speed

func set_grapple_target(
	body: Node3D,
	point: Vector3
) -> void:
	grapple_target_body = body
	grapple_target = point

	grapple_distance = camera.global_position.distance_to(
		point
	)

	can_grapple = true

func find_assisted_grapple_target() -> void:
	if grapple_assist_angle <= 0.0:
		return

	var origin := camera.global_position
	var forward := -camera.global_basis.z.normalized()
	var right := camera.global_basis.x.normalized()
	var up := camera.global_basis.y.normalized()

	var space_state := get_world_3d().direct_space_state

	var best_score: float = INF

	for ring in [0.5, 1.0]:
		var spread := tan(
			deg_to_rad(grapple_assist_angle * ring)
		)

		for i in range(8):
			var angle := TAU * float(i) / 8.0

			var direction := (
				forward
				+ right * cos(angle) * spread
				+ up * sin(angle) * spread
			).normalized()

			var query := PhysicsRayQueryParameters3D.create(
				origin,
				origin + direction * grapple_range,
				grapple_ray.collision_mask
			)

			query.exclude = [get_rid()]

			var result := space_state.intersect_ray(query)

			if result.is_empty():
				continue

			var collider = result["collider"]

			if not is_valid_grapple_target(collider):
				continue

			var point: Vector3 = result["position"]
			var distance := origin.distance_to(point)

			var aim_angle := forward.angle_to(
				(point - origin).normalized()
			)

			var score := (
				aim_angle
				+ distance / grapple_range * 0.01
			)

			if score < best_score:
				best_score = score

				set_grapple_target(
					collider as Node3D,
					point
				)

func apply_initial_grapple_redirect() -> void:
	var speed := velocity.length()

	if speed < 0.1:
		return

	var direction := (
		grapple_anchor - camera.global_position
	).normalized()

	var new_direction := velocity.normalized().lerp(
		direction,
		grapple_initial_redirect
	)

	if new_direction.length_squared() < 0.0001:
		return

	velocity = new_direction.normalized() * speed

func apply_horizontal_speed_limit() -> void:
	var horizontal_velocity := Vector3(
		velocity.x,
		0.0,
		velocity.z
	)

	horizontal_velocity = horizontal_velocity.limit_length(
		max_horizontal_speed
	)

	velocity.x = horizontal_velocity.x
	velocity.z = horizontal_velocity.z

func apply_dive_landing_boost(
	impact_velocity: Vector3,
	was_diving: bool
) -> void:
	is_diving = false

	if not dive_landing_boost_enabled:
		return

	if not was_diving or is_grappling:
		return

	if (
		not SettingsManager.is_slide_toggle()
		and not Input.is_action_pressed("slide")
	):
		return

	var downward_speed := maxf(
		-impact_velocity.y,
		0.0
	)

	if downward_speed < dive_landing_min_speed:
		return

	var floor_normal := get_floor_normal()

	var slope_angle := rad_to_deg(
		floor_normal.angle_to(Vector3.UP)
	)

	if slope_angle < dive_landing_min_angle:
		return

	var downhill := Vector3.DOWN.slide(floor_normal)
	downhill.y = 0.0

	if downhill.length_squared() < 0.0001:
		return

	var downhill_direction := downhill.normalized()

	var horizontal_velocity := Vector3(
		impact_velocity.x,
		0.0,
		impact_velocity.z
	)

	var entry_speed := horizontal_velocity.length()

	if entry_speed < slide_min_speed:
		return

	var movement_direction := horizontal_velocity.normalized()

	var alignment := movement_direction.dot(
		downhill_direction
	)

	if alignment < dive_landing_min_alignment:
		return

	var boost := minf(
		downward_speed
		* dive_landing_conversion
		* sin(deg_to_rad(slope_angle))
		* alignment,
		dive_landing_max_boost
	)

	var current_horizontal := Vector3(
		velocity.x,
		0.0,
		velocity.z
	)

	var speed_before_boost := current_horizontal.length()

	if speed_before_boost < 0.01:
		return

	var exit_speed := minf(
		speed_before_boost + boost,
		max_horizontal_speed
	)

	var new_horizontal := (
		current_horizontal.normalized() * exit_speed
	)

	velocity.x = new_horizontal.x
	velocity.z = new_horizontal.z

	start_slide(exit_speed)

	# Prevent the normal slide boost from stacking.
	slide_target_speed = exit_speed

	apply_horizontal_speed_limit()

	print_verbose(
		"DIVE LANDING | Before: %.2f | After: %.2f | Potential boost: +%.2f | Applied boost: +%.2f | Impact: %.2f m/s | Slope: %.1f | Alignment: %.2f"
		% [
			speed_before_boost * 3.6,
			exit_speed * 3.6,
			boost * 3.6,
			(exit_speed - speed_before_boost) * 3.6,
			downward_speed,
			slope_angle,
			alignment
		]
	)

func is_valid_grapple_target(collider: Object) -> bool:
	if not is_instance_valid(collider):
		return false

	if collider is CollisionObject3D:
		return collider.get_collision_layer_value(3)

	if collider is CSGShape3D:
		return collider.get_collision_layer_value(3)

	return false

func apply_accessibility_effects() -> void:
	if not is_instance_valid(pulse_material):
		return

	if SettingsManager.reduce_flashes:
		pulse_material.albedo_color = (
			pulse_color.darkened(0.45)
		)

		pulse_material.emission_enabled = false

		pulse_impact.hide()
		pulse_impact_remaining = 0.0

	else:
		pulse_material.albedo_color = pulse_color

		pulse_material.emission_enabled = true
		pulse_material.emission = pulse_color
