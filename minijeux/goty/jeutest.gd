extends MiniJeu

@export var zoin: Node2D


func _ready() -> void:

	# Le button declenche la victoire
	
	$Button.pressed.connect(func():
		if resoudre():
			anim_victoire()
	)

# Cette fonction sert à déclencher des trucs au débuts
func commencer() -> void:
	pass

func temps_ecoule() -> void:
	if resoudre():
		anim_defaite();

func anim_victoire():
	var time :=0.0
	var amp := 100.
	var speed :=10.0
	var start_pos :=zoin.position; 
	while time < 1.:
		time+=get_process_delta_time()
		zoin.position= start_pos+ Vector2(cos(time*speed),sin(time*speed))*amp 
		await get_tree().process_frame
	victoire()

func anim_defaite():
	var time :=0.0
	var start_pos :=zoin.position; 
	while time < 1.:
		time+=get_process_delta_time()
		zoin.position= start_pos+ Vector2(0.,time*100.) 
		await get_tree().process_frame
	defaite()
