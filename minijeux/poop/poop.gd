extends MiniJeu

@export var Follow : PathFollow2D
@export var pigeon : Sprite2D
var forward = true
var dirt = preload("res://minijeux/poop/dirt.tscn")
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if forward == false:
		Follow.progress_ratio -= 0.01
	if forward == true:
		Follow.progress_ratio += 0.01
	
	if Follow.progress_ratio >= 0.95:
		forward = false
	if Follow.progress_ratio <= 0.05:
		forward = true

func _input(event: InputEvent) -> void:
	if Input.is_action_just_pressed("action"):
		var position = Follow.position
		print("proute")
		var instance = dirt.instantiate()
		add_child(instance)
		instance.position = position
