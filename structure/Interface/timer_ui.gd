extends CanvasLayer

@onready var barre: ProgressBar = $Barre
var timer: SceneTreeTimer


func demarrer(t: SceneTreeTimer, duree: float) -> void:
	timer = t
	barre.max_value = duree
	barre.show()


func arreter() -> void:
	timer = null
	barre.hide()


func _process(_delta: float) -> void:
	if timer:
		barre.value = timer.time_left
