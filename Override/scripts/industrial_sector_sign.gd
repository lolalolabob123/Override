@tool
extends Node3D

@export_group("References")

@export var sector_label: Label3D:
	set(value):
		sector_label = value
		request_update()


@export_group("Sign Appearance")

@export var sign_text: String = "03 / PROCESSING":
	set(value):
		sign_text = value
		request_update()

@export_range(0.004, 0.025, 0.001)
var text_pixel_size: float = 0.012:
	set(value):
		text_pixel_size = value
		request_update()


func _ready() -> void:
	update_sign.call_deferred()


func request_update() -> void:
	if is_node_ready():
		update_sign.call_deferred()


func update_sign() -> void:
	if not is_instance_valid(sector_label):
		push_warning(
			"%s: Sector Label reference missing." % name
		)
		return

	sector_label.text = sign_text
	sector_label.pixel_size = text_pixel_size

	if not Engine.is_editor_hint():
		print_verbose("SECTOR SIGN | ", name, " | ", sector_label.text)
