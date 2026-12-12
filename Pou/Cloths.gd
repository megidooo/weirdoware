extends Area2D

signal depose(cloth)

@export var item : clothsItem

var drag : = false
var off : = Vector2.ZERO
var position_depart : Vector2

func _ready() -> void:
	add_to_group("cloths")
	position_depart = global_position
	$SpriteCloth.texture = item.sprite
	var forme = RectangleShape2D.new()
	forme.size = item.sprite.get_size()
	$CollisionShape2D.shape = forme

func _input_event(_viewport, event, _shape_idx) -> void :
	if event is InputEventMouseButton \
	and event.button_index == MOUSE_BUTTON_LEFT \
	and event.pressed:
		drag = true
		off = global_position - get_global_mouse_position()
		z_index = 100
		
func _input(event):
	if drag \
	and event is InputEventMouseButton \
	and event.button_index == MOUSE_BUTTON_LEFT \
	and not event.pressed:
		drag = false
		z_index = 0
		depose.emit(self)
		print("lâché : ", item.nom)
		
	
func retour():
	var tw = create_tween()
	tw.tween_property(self, "global_position", position_depart, 0.2)
	
func _process(delta: float) -> void:
	if drag:
		global_position = get_global_mouse_position() + off
		
