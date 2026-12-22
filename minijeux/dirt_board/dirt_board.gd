extends Node2D

var shot = false
@export var mouse : CharacterBody2D
var obj = preload("res://minijeux/dirt_board/temp/ball.tscn")
#OR
@onready var sprite2d = $Icon

func _process(delta: float) -> void:
	mouse.position = get_viewport().get_mouse_position()

func _input(event):
	# Mouse in viewport coordinates.
	#if event is InputEventMouseButton:
		#print("Mouse Click/Unclick at: ", event.position)
	#if shot == true:
		#print("bravo")
	if event is InputEventMouseButton && shot == true:
		print("touch to ", mouse.position)
		var position = mouse.position 
		var instance = obj.instantiate()
		add_child(instance)
		instance.position = position
		#sprite2d = Sprite2D.new() 


func _on_area_2d_body_shape_entered(body_rid: RID, body: Node2D, body_shape_index: int, local_shape_index: int) -> void:
	shot = true
	print(shot)


#func _on_area_2d_mouse_shape_exited(shape_idx: int) -> void:
	#shot = false
	#print(shot)


func _on_area_2d_body_shape_exited(body_rid: RID, body: Node2D, body_shape_index: int, local_shape_index: int) -> void:
	shot = false
	print(shot)
