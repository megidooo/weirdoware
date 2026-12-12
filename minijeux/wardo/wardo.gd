extends MiniJeu

@export var player : CharacterBody2D
@export var jump_impulse = 0.2

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.

#
## Called every frame. 'delta' is the elapsed time since the previous frame.
#func _process(delta: float) -> void:
	#pass
	#if Input.is_action_just_pressed("jump"):
		#print("jump")
		#player.position.y += 400.0
#
#func _physics_process(delta: float) -> void:
	#if player.is_on_floor() and Input.is_action_just_pressed("jump"):
		#player.position.y += jump_impulse
