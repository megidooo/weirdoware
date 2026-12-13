extends Node2D

@export var cloth_scene : PackedScene            # à glisser depuis l'inspecteur : Cloths.tscn
@export_dir var dossier_items : String = "res://items"
@export var nombre : int = 4
@export var depart : Vector2 = Vector2(100, 500) # position du premier vêtement
@export var espacement : float = 150.0           # écart entre les vêtements

@onready var mannequin = $Mannequin

func _ready() -> void:
	spawn_vetements()

func charger_items() -> Array[clothsItem]:
	var items : Array[clothsItem] = []
	for fichier in DirAccess.get_files_at(dossier_items):
		# Dans un jeu exporté, les fichiers deviennent "xxx.tres.remap"
		fichier = fichier.trim_suffix(".remap")
		if fichier.ends_with(".tres"):
			var res = load(dossier_items.path_join(fichier))
			if res is clothsItem:
				items.append(res)
	return items

func spawn_vetements() -> void:
	var items = charger_items()
	items.shuffle()
	for i in min(nombre, items.size()):
		var cloth = cloth_scene.instantiate()
		cloth.item = items[i]          # AVANT add_child, car Cloths._ready() utilise item
		add_child(cloth)
		cloth.scale = Vector2(0.5, 0.5)
		var pos = depart + Vector2(i * espacement, 0)
		cloth.global_position = pos
		cloth.position_depart = pos    # sinon "retour()" ramènerait le vêtement à (0,0)
		cloth.depose.connect(_on_cloth_depose)

func _on_cloth_depose(cloth) -> void:
	if not mannequin.essayer_equiper(cloth):
		cloth.retour()
