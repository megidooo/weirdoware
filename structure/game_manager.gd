extends Node

var hub : PackedScene = preload("res://structure/hub/main.tscn")
var interface_jeu : CanvasLayer = preload("res://structure/Interface/interface.tscn").instantiate()

var jeux: Array[PackedScene] = []
var vies := 3
var score := 0
var nombre_avant_speedup :=4
var difficulte := Globales.Difficulte.NORMALE

var _timer: SceneTreeTimer

func brancher_chrono(g: MiniJeu) -> void:
	g.chrono_demande.connect(func(): _demarrer_chrono(g))
	g.fin.connect(func(_v): _arreter_chrono(g), CONNECT_ONE_SHOT)
	if g.chrono_lance:               
		_demarrer_chrono(g)

func _demarrer_chrono(g: MiniJeu) -> void:
	var duree: float = g.durees[g.difficulte]
	_timer = get_tree().create_timer(duree)
	_timer.timeout.connect(g.temps_ecoule)
	interface_jeu.demarrer(_timer, duree)


func _arreter_chrono(g: MiniJeu) -> void:
	if _timer and _timer.timeout.is_connected(g.temps_ecoule):
		_timer.timeout.disconnect(g.temps_ecoule)
	_timer = null
	interface_jeu.arreter()

func _ready():
	add_child(interface_jeu)
	interface_jeu.arreter()
	interface_jeu.montrer_stats(false)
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
		await get_tree().create_timer(4.).timeout
		var resultat: Globales.Resultat = await lancer_un_jeu(jeux.pick_random())
		match resultat:
			Globales.Resultat.VICTOIRE:
				score += 1
				interface_jeu.maj_score(score)
				##Le speedup
				if score % nombre_avant_speedup == 0: 
					difficulte =min(Globales.Difficulte.size()-1,(difficulte+1)) as Globales.Difficulte
					print("vitesse ",Globales.Difficulte.keys()[difficulte])
			Globales.Resultat.DEFAITE:
				vies -= 1
				interface_jeu.maj_vies(vies)
			Globales.Resultat.RIEN:
				pass
			
		interface_jeu.montrer_stats(true);
		print("score = ",str(score)," vies = ",str(vies));
		get_tree().change_scene_to_packed(hub)
	game_over()       

func lancer_un_jeu(scene: PackedScene) -> Globales.Resultat:
	interface_jeu.montrer_stats(false);
	var g: MiniJeu = scene.instantiate()
	g.difficulte = difficulte
	brancher_chrono(g)
	get_tree().current_scene.queue_free()
	get_tree().root.add_child(g)
	get_tree().current_scene = g
	return await g.fin
	
func game_over() -> void:
	print('t nul')
