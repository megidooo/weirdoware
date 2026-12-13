@tool
extends Node2D
@export var max_keys := 3
var pressed: Array = [] 
const KEY_SCENE := preload("res://minijeux/ruee/touche.tscn")
signal key_pressed 
const ROWS := [
	[KEY_1, KEY_2, KEY_3, KEY_4, KEY_5, KEY_6, KEY_7, KEY_8, KEY_9, KEY_0],
	[KEY_Q, KEY_W, KEY_E, KEY_R, KEY_T, KEY_Y, KEY_U, KEY_I, KEY_O, KEY_P],
	[KEY_A, KEY_S, KEY_D, KEY_F, KEY_G, KEY_H, KEY_J, KEY_K, KEY_L],
	[KEY_Z, KEY_X, KEY_C, KEY_V, KEY_B, KEY_N, KEY_M],
]
const ROW_OFFSETS := [0.0, 0.5, 0.75, 1.25]

@export var bounds_thickness := 32.0
@export var key_size := 64.0
@export var generate := false:
	set(value):
		if value and Engine.is_editor_hint() and is_inside_tree():
			_build()
		generate = false      # acts as a button

var keys := {}   # physical_keycode -> KeyWall

func _build() -> void:
	for child in get_children():
		child.free()
	for r in ROWS.size():
		for c in ROWS[r].size():
			var k = KEY_SCENE.instantiate()
			k.physical_code = ROWS[r][c]
			k.key_size = key_size
			k.position = Vector2((c + ROW_OFFSETS[r]) * key_size, r * key_size)
			add_child(k)
			k.owner = get_tree().edited_scene_root   # makes it saved in the scene
			k.name = "Key_%s" % OS.get_keycode_string(ROWS[r][c])

func _ready() -> void:
	if Engine.is_editor_hint():
		return
	for k in get_children():
		keys[k.physical_code] = k

func get_area() -> Rect2:
	return Rect2(global_position, Vector2(10.5 * key_size, ROWS.size() * key_size))

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and not event.echo:
		var code: int = event.physical_keycode
		if not keys.has(code):
			return
		if event.pressed:
			_press_key(code)
		else:
			_release_key(code)

func _press_key(code: int) -> void:
	key_pressed.emit()
	if code in pressed:
		return
	if pressed.size() >= max_keys:
		return                      # limit reached: ignore this press
	pressed.append(code)
	keys[code].press()

func _release_key(code: int) -> void:
	if code in pressed:             # only release keys that were actually active
		pressed.erase(code)
		keys[code].release()

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		for code in pressed.duplicate():
			_release_key(code)
