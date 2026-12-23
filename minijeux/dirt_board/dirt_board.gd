extends MiniJeu

var shot = false
@export var mouse : CharacterBody2D
@export var cooldown : Timer
@export var shot_anim : AnimatedSprite2D
var cooldown_bool = false
var obj = preload("res://minijeux/dirt_board/temp/ball.tscn")

#OR
@onready var sprite2d = $Icon

func _ready() -> void:
	cooldown_stop.connect(stop_cooldown)

func _process(delta: float) -> void:
	mouse.position = get_viewport().get_mouse_position()

func _input(event):
	# Mouse in viewport coordinates.
	#if event is InputEventMouseButton:
		#print("Mouse Click/Unclick at: ", event.position)
	#if shot == true:
		#print("bravo")
	if event is InputEventMouseButton && shot == true && cooldown_bool == false:
		print("touch to ", mouse.position)
		shot_anim.play("shot")
		position = mouse.position 
		#var instance = obj.instantiate()
		#add_child(instance)
		#instance.position = position
		#sprite2d = Sprite2D.new() 
		cooldown.start()
		cooldown_bool = true
var position 

func _on_area_2d_body_shape_entered(body_rid: RID, body: Node2D, body_shape_index: int, local_shape_index: int) -> void:
	shot = true
	print(shot)


func _on_area_2d_body_shape_exited(body_rid: RID, body: Node2D, body_shape_index: int, local_shape_index: int) -> void:
	shot = false
	print(shot)

signal cooldown_stop

func _on_cooldown_timeout() -> void:
	print("OUEEE")
	cooldown.stop()
	cooldown_stop.emit()
	var instance = obj.instantiate()
	add_child(instance)
	instance.position = position

func stop_cooldown():
	cooldown_bool = false
	shot_anim.play("default")
