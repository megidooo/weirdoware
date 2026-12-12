extends CharacterBody2D

signal reached_goal

@export var speed := 90.0
@export var detour_hold := 0.3   # seconds to keep detouring after the last contact

var detour_y := 0.0      # -1 = go up, 1 = go down, 0 = straight
var detour_timer := 0.0

func _ready() -> void:
	add_to_group("enemies")
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING   # top-down, no floor/gravity
	collision_layer = 0
	collision_mask = 0
	set_collision_layer_value(3, true)
	set_collision_mask_value(2, true)

func _physics_process(delta: float) -> void:
	var vp := get_viewport_rect().size

	detour_timer -= delta
	if detour_timer <= 0.0:
		detour_y = 0.0

	velocity = Vector2(speed, detour_y * speed)
	move_and_slide()

	for i in get_slide_collision_count():
		var col := get_slide_collision(i)
		var n := col.get_normal()

		if n.x < -0.5:
			# a wall blocks the way: start a detour toward the nearer side
			if detour_y == 0.0:
				var c := col.get_collider()
				var wall_y := global_position.y
				if c and c.has_method("get_center"):
					wall_y = c.get_center().y
				if is_equal_approx(wall_y, global_position.y):
					detour_y = [-1.0, 1.0].pick_random()
				else:
					detour_y = -1.0 if global_position.y < wall_y else 1.0
			detour_timer = detour_hold
		elif n.y > 0.5 and detour_y < 0.0:
			detour_y = 1.0               # hit a wall above, go the other way
			detour_timer = detour_hold
		elif n.y < -0.5 and detour_y > 0.0:
			detour_y = -1.0              # hit a wall below, go the other way
			detour_timer = detour_hold

	# don't detour off the screen
	if detour_y < 0.0 and global_position.y < 16.0:
		detour_y = 1.0
	elif detour_y > 0.0 and global_position.y > vp.y - 16.0:
		detour_y = -1.0

	if global_position.x > vp.x + 20.0:
		reached_goal.emit()
		queue_free()

func die() -> void:
	queue_free()   # add particles or a sound here later

func _draw() -> void:
	draw_circle(Vector2.ZERO, 16.0, Color.TOMATO)
