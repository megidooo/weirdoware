extends MiniJeu

#Les durées du timer pour chaque difficulté sont exposées dans le node 
# avec la difficulté de debug


# les trois scales pour les trois difficultés
@export var scale :Array[float]= [1,0.5,0.1]

func _ready() -> void:
	
	await get_tree().create_timer(2.).timeout
	##on cache le message après deux secondes
	$Message.visible = false
	
	##puis on lance le chrono
	demarrer_chrono()
	

func temps_ecoule() -> void:
	if resoudre():
		defaite()
