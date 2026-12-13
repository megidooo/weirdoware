extends Area2D

signal depose(cloth)

@export var item : clothsItem
static var en_cours : Area2D = null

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
	if en_cours != null:      # ← AJOUT : un autre vêtement est déjà tenu
		return
	if event is InputEventMouseButton \
	and event.button_index == MOUSE_BUTTON_LEFT \
	and event.pressed:
		drag = true
		en_cours = self       # ← AJOUT
		off = global_position - get_global_mouse_position()
		z_index = 100
				
func _input(event):
	if drag \
	and event is InputEventMouseButton \
	and event.button_index == MOUSE_BUTTON_LEFT \
	and not event.pressed:
		drag = false
		en_cours = null       # ← AJOUT
		z_index = 0
		depose.emit(self)		
	
func retour():
	var tw = create_tween()
	tw.tween_property(self, "global_position", position_depart, 0.2)

func bloquer() -> void:
	input_pickable = false      # plus aucun clic détecté
	if drag:
		en_cours = null                    # si le joueur tenait ce vêtement, on le repose
		drag = false
		z_index = 0
		retour()
			
func _process(delta: float) -> void:
	if drag:
		global_position = get_global_mouse_position() + off
		
