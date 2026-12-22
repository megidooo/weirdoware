extends MiniJeu

@export var Follow : PathFollow2D
var forward = true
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
