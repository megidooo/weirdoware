extends Node2D

signal complet

@onready var zones := {
	"chapeau": $Chapeau,
	"haut": $Haut,
	"bas": $Bas,
	"pied": $Pied,
}
@onready var sprites := {
	"chapeau": $SpriteChapeau,
	"haut": $SpriteHaut,
	"bas": $SpriteBas,
	"pied": $SpritePied,
}

# slot -> le vêtement (nœud Cloths) actuellement porté
var portes := {}

# Retourne true si le vêtement a été accepté
func essayer_equiper(cloth: Area2D) -> bool:
	var slot : String = cloth.item.slot
	print("ca marche")
	if not zones[slot].overlaps_area(cloth):
		return false
	
	# Si un vêtement est déjà porté sur ce slot, on le renvoie à sa place
	if portes.has(slot):
		portes[slot].retour()
		portes[slot].show()
	
	portes[slot] = cloth
	sprites[slot].texture = cloth.item.sprite
	cloth.hide()   # le vêtement du "placard" disparaît, le sprite du mannequin le remplace
	
	if portes.size() == zones.size():         # ← AJOUT : les 4 slots sont remplis
		complet.emit()
	return true
