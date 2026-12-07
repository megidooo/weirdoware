extends MiniJeu

@export var zoin: Node2D

# Cette fonction sert à déclencher des trucs au débuts
func _ready() -> void:
	demarrer_chrono()

func temps_ecoule() -> void:
	zoin.fini= true
	zoin.perd()
	
