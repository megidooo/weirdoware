extends MiniJeu

@export var zoin: Node2D

# Cette fonction sert à déclencher des trucs au débuts
func commencer() -> void:
	pass

func temps_ecoule() -> void:
	zoin.fini= true
	zoin.perd()
	
