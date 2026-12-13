extends MiniJeu

#Les durées du timer pour chaque difficulté sont exposées dans le node 
# avec la difficulté de debug
signal temps_fini

# les trois scales pour les trois difficultés
@export var scale :Array[float]= [1,0.5,0.1]

signal start_game

func _ready() -> void:
	$Message.visible = true
	await get_tree().create_timer(2.).timeout
	##on cache le message après deux secondes
	$Message.visible = false
	start_game.emit()	
	
	##puis on lance le chrono
	demarrer_chrono()
	

func temps_ecoule() -> void:
	if resoudre():
		temps_fini.emit()
		await get_tree().create_timer(4.).timeout
		victoire()


func _on_zone_fin_ennemi_entre() -> void:
	if resoudre():
		await get_tree().create_timer(4.).timeout
		defaite()
