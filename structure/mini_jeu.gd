class_name MiniJeu extends Node

signal fin(victoire: bool)

@export var texte_debut := "Fais un truc !"        # Le texte qui s'affiche au début du mini-jeu
@export var durees := [10.,5.,3] #Durees pour les trois vitesses   

@export var vitesse := Globales.Vitesse.NORMALE  #vitesse du timer
var _done := false
var _resolu := false

func commencer() -> void: pass            # fonction à override 
func temps_ecoule() -> void: pass    

#fonctions à appeler pour finir le jeu
func victoire() -> void: _terminer(true)
func defaite() -> void: _terminer(false)

func _terminer(vic: bool) -> void:
	if _done: return
	_done = true
	fin.emit(vic)

func resoudre() -> bool:
	if _resolu:
		return false
	_resolu = true
	return true
	
##si le jeu est lancé seul 
func _notification(what: int) -> void:
	if what == NOTIFICATION_READY and get_tree().current_scene == self:
		_lancer_seul.call_deferred()

func _lancer_seul() -> void:
	fin.connect(func(v: bool): print("fin : ", "victoire" if v else "défaite"))
	commencer()
	await get_tree().create_timer(durees[vitesse]).timeout
	temps_ecoule()
