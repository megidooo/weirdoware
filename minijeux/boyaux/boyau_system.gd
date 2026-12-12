extends MiniJeu
@export	var orchestrator : Node2D
func _ready():
	demarrer_chrono()

func temps_ecoule() -> void:
	if resoudre():
		defaite()

func _on_orchestrator_pitch_atteint() -> void:
	if resoudre():
		victoire()
