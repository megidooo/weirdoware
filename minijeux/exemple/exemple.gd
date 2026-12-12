extends MiniJeu

#Les durées du timer pour chaque difficulté sont exposées dans le node 
# avec la difficulté de debug


# les trois scales pour les trois difficultés
@export var scale :Array[float]= [1,0.5,0.1]

@onready var bouton: Button = $Button

func _ready() -> void:
	
	#on définit la scale de notre bouton selon la difficulté
	bouton.scale= Vector2.ONE*scale[difficulte] #difficulte va de 0 à 2
	
	await get_tree().create_timer(2.).timeout
	##on cache le message après deux secondes
	$Message.visible = false
	
	##puis on lance le chrono
	demarrer_chrono()
	
	$Button.pressed.connect(func():
		if resoudre(): #vérifie que le mini jeu n'a pas déjà atteint une résolution (temps_écoulé, défaite)
			await anim_victoire()
			victoire()) 

func temps_ecoule() -> void:
	if resoudre():
		await anim_defaite()
		defaite()


##pour terminer le jeu sans influence sur le score ou les vies:
##terminer(Globales.Resultat.RIEN)

func anim_victoire():
	var time :=0.0
	var amp := 100.
	var speed :=10.0
	var start_pos :=bouton.position; 
	while time < 1.:
		time+=get_process_delta_time()
		bouton.position= start_pos+ Vector2(cos(time*speed),sin(time*speed))*amp 
		await get_tree().process_frame
	return
	
func anim_defaite():
	var time :=0.0
	var start_pos :=bouton.position; 
	while time < 1.:
		time+=get_process_delta_time()
		bouton.position= start_pos+ Vector2(0.,time*1000.) 
		await get_tree().process_frame
	return
