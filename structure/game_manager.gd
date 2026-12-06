extends Node

var hub : PackedScene = preload("res://structure/hub/main.tscn")
var interface_jeu : CanvasLayer = preload("res://structure/Interface/interface.tscn").instantiate()

var jeux: Array[PackedScene] = []
var vies := 3
var score := 0
var nombre_avant_speedup :=4
var vitesse := Globales.Vitesse.NORMALE

func _ready():
	add_child(interface_jeu)
	interface_jeu.arreter()
	interface_jeu.maj_vies(vies)
	interface_jeu.maj_score(score)
	##Cherche les jeux dans le dossier minijeux et les met dans une liste
	for dir in DirAccess.get_directories_at("res://minijeux"):
		if dir.begins_with("_"): continue
		var path := "res://minijeux/%s/main.tscn" % dir
		if ResourceLoader.exists(path): jeux.append(load(path))
	print(str(len(jeux))+" jeux trouvés")

func lancer() -> void:
	
	while vies > 0:
		await get_tree().create_timer(2.).timeout
		var victoire: bool = await lancer_un_jeu(jeux.pick_random())
		if victoire:
			score += 1
			
			interface_jeu.maj_score(score)
			##Le speedup
			if score % nombre_avant_speedup == 0: 
				vitesse =min(Globales.Vitesse.size()-1,(vitesse+1)) as Globales.Vitesse
				print("vitesse ",Globales.Vitesse.keys()[vitesse])
		else:
			vies -= 1
			interface_jeu.maj_vies(vies)
			
		print("score = ",str(score)," vies = ",str(vies));
		get_tree().change_scene_to_packed(hub)
	game_over()       

func lancer_un_jeu(scene: PackedScene) -> bool:
	interface_jeu.montrer_stats(false);
	var g: MiniJeu = scene.instantiate()
	g.vitesse = vitesse
	get_tree().current_scene.queue_free()
	get_tree().root.add_child(g)
	get_tree().current_scene = g
	g.commencer()
	var duree : float =g.durees[vitesse]
	var timer := get_tree().create_timer(duree)
	timer.timeout.connect(g.temps_ecoule)
	interface_jeu.demarrer(timer,duree)
	
	var victoire: bool = await g.fin
	timer.timeout.disconnect(g.temps_ecoule)
	interface_jeu.arreter()
	interface_jeu.montrer_stats(true);

	return victoire
	
func game_over() -> void:
	print('t nul')
