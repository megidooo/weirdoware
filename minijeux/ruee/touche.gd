@tool
extends StaticBody2D

@export var physical_code: int = KEY_A:
	set(v):
		physical_code = v
		if is_inside_tree():
			_refresh()
@export var key_size := 64.0:
	set(v):
		key_size = v
		if is_inside_tree():
			_refresh()

@onready var shape: CollisionShape2D = $CollisionShape2D
@onready var rect: ColorRect = $ColorRect
@onready var label: Label = $Label

var zone: Area2D

func _ready() -> void:
	_refresh()
	if Engine.is_editor_hint():
		return
	collision_layer = 0
	collision_mask = 0
	set_collision_layer_value(2, true)
	_make_zone()
	shape.disabled = true

func _refresh() -> void:
	var s := Vector2(key_size, key_size)
	rect.position = Vector2.ZERO
	rect.size = s
	label.position = Vector2.ZERO
	label.size = s
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_color_override("font_color", Color.BLACK)

	var rs := RectangleShape2D.new()
	rs.size = s
	shape.shape = rs
	shape.position = s / 2.0

	var layout_code := DisplayServer.keyboard_get_keycode_from_physical(physical_code)
	label.text = _key_text(layout_code)
	label.clip_text = true
	label.autowrap_mode = TextServer.AUTOWRAP_OFF
	label.add_theme_font_size_override("font_size", int(key_size * 0.4))

func _key_text(code: int) -> String:
	# printable keys: Godot keycodes equal the ASCII value (letters are uppercase)
	if code >= 33 and code <= 126:
		return char(code)
	if code == KEY_NONE:
		return "?"
	# non-printable keys (Shift, Enter...): use the name, shortened
	return OS.get_keycode_string(code).substr(0, 3)

func _make_zone() -> void:
	zone = Area2D.new()
	zone.collision_layer = 0
	zone.collision_mask = 0
	zone.set_collision_mask_value(3, true)
	var zs := CollisionShape2D.new()
	var zr := RectangleShape2D.new()
	zr.size = Vector2(key_size, key_size)
	zs.shape = zr
	zs.position = zr.size / 2.0
	zone.add_child(zs)
	add_child(zone)

func press() -> void:
	shape.set_deferred("disabled", false)
	rect.color = Color.CORNFLOWER_BLUE
	for body in zone.get_overlapping_bodies():
		if body.is_in_group("enemies"):
			body.die()

func release() -> void:
	shape.set_deferred("disabled", true)
	rect.color = Color.WHITE

func get_center() -> Vector2:
	return global_position + rect.size / 2.0
