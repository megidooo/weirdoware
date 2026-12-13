extends Node2D

const ENEMY_SCENE := preload("res://minijeux/ruee/giletjaune.tscn")

@export var spawn_interval := 1.2
@export var offset_y := 200.0   # keyboard top + a little margin

func _ready() -> void:
	var timer := Timer.new()
	timer.wait_time = spawn_interval
	timer.autostart = true
	timer.timeout.connect(_spawn)
	add_child(timer)

func _spawn() -> void:
	var enemy := ENEMY_SCENE.instantiate()
	enemy.global_position = Vector2(position.x, randf_range(position.y-offset_y, position.y+offset_y))
	get_parent().add_child(enemy)
