extends CharacterBody2D

signal reached_goal

@export var speed := 120.0
@export var slowed_speed := 60.0
@export var detour_hold := 0.3
@export var accel := 400.0
@export var throw_gravity := 1800.0
@onready var anim := $AnimationPlayer
@onready var anim2D := $AnimatedSprite2D

var current_speed := 0.0

var detour_y := 0.0
var detour_timer := 0.0

var stop := false
var flying := false
var throw_vel := Vector2.ZERO

func _ready() -> void:
	add_to_group("enemies")
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	collision_layer = 0
	collision_mask = 0
	set_collision_layer_value(3, true)
	set_collision_mask_value(2, true)
	current_speed = speed

func _physics_process(delta: float) -> void:
	if flying:
		_fly(delta)
		return
	if stop:
		return

	var vp := get_viewport_rect().size
	detour_timer -= delta
	if detour_timer <= 0.0:
		detour_y = 0.0
	var target := slowed_speed if detour_y != 0.0 else speed
	current_speed = move_toward(current_speed, target, accel * delta)

	velocity = Vector2(1.0, detour_y).normalized() * current_speed
	move_and_slide()

	for i in get_slide_collision_count():
		var col := get_slide_collision(i)
		var n := col.get_normal()

		if n.x < -0.5:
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
			detour_y = 1.0
			detour_timer = detour_hold
		elif n.y < -0.5 and detour_y > 0.0:
			detour_y = -1.0
			detour_timer = detour_hold

	if detour_y < 0.0 and global_position.y < 16.0:
		detour_y = 1.0
	elif detour_y > 0.0 and global_position.y > vp.y - 16.0:
		detour_y = -1.0

	if global_position.x > vp.x + 20.0:
		reached_goal.emit()
		queue_free()

func _fly(delta: float) -> void:
	throw_vel.y += throw_gravity * delta
	global_position += throw_vel * delta

	var vp := get_viewport_rect().size
	var fell_out := global_position.y > vp.y + 100.0 and throw_vel.y > 0.0
	var side_out := global_position.x < -100.0 or global_position.x > vp.x + 100.0
	if fell_out or side_out:
		queue_free()

func _on_ennemi_entre() -> void:
	anim.play("jump")
	anim.seek(randf() * anim.current_animation_length, true)
	anim2D.pause()
	anim2D.frame = 0
	stop = true

func _on_temps_fini() -> void:
	if flying:
		return
	stop = true
	collision_mask = 0
	anim.stop()

	await get_tree().create_timer(randf_range(0.0, 0.4)).timeout   # staggered start

	# upward kick + random sideways push
	throw_vel = Vector2(randf_range(-600.0, 600.0), randf_range(-1000.0, -600.0))
	flying = true
