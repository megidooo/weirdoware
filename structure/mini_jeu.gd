class_name MiniJeu extends Node

signal fin(victoire: bool)
signal chrono_demande

@export var durees := [10.,5.,3] #Durees pour les trois vitesses   
var chrono_lance := false

@export var difficulte := Globales.Difficulte.NORMALE  
var _resolu := false
var _se_ferme := false
func temps_ecoule() -> void: pass    

#fonctions à appeler pour finir le jeu
func victoire() -> void: terminer(Globales.Resultat.VICTOIRE)
func defaite() -> void: terminer(Globales.Resultat.DEFAITE)


func demarrer_chrono() -> void:
	if _resolu:
		return
	chrono_lance = true
	chrono_demande.emit()

func terminer(resultat: Globales.Resultat) -> void:
	if _se_ferme: return
	_se_ferme = true
	fin.emit(resultat)

func resoudre() -> bool:
	if _resolu:
		return false
	_resolu = true
	return true
	
func _notification(what: int) -> void:
	if what != NOTIFICATION_READY: 
		return
	if get_tree().current_scene == self:     # standalone 
		fin.connect(func(r: Globales.Resultat): print("fin : ", Globales.Resultat.find_key(r)))
		GameManager.brancher_chrono(self)    
