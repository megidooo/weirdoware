extends MiniJeu

# les trois scales pour les trois difficultés
@export var scale :Array[float]= [1,0.5,0.1]

@onready var mannequin = $Mannequin

@export_group("Base Scene")
@export var cloth_prefab : PackedScene
@export_dir var dossier_items : String = "res://items"
@export var zone_spawn : Control
@export var distance_min : float = 120.0
@export var item_size : Vector2 = Vector2(250, 250)

@export_group("Win Animation")
@export var win_bg : Node2D
@export var pos_end : Vector2 = Vector2(600, 300)
@export var trans_time : float = 1.0
@export var flash : ColorRect
@export var offset_time_end : float = 1.0

func _ready() -> void:
	spawn_vetements()
	mannequin.complet.connect(_on_mannequin_complet)
	demarrer_chrono()
	
func _on_mannequin_complet() -> void:
	if resoudre():
		bloquer_vetements() 
		await anim_victoire()
		victoire()

func temps_ecoule() -> void:
	if resoudre():
		bloquer_vetements() 
		await anim_defaite()
		defaite()

#_________Spawn des vetements_________________

func spawn_vetements() -> void:
	var items := choisir_items()
	var prises : Array[Vector2] = []
	for i in items.size():
		var cloth = cloth_prefab.instantiate()
		cloth.item = items[i]
		add_child(cloth)
		ajuster_taille(cloth)
		var pos := position_aleatoire(prises)
		prises.append(pos)
		cloth.global_position = pos
		cloth.position_depart = pos
		cloth.depose.connect(_on_cloth_depose)

func choisir_items() -> Array[clothsItem]:
	var par_slot := charger_items()
	var choisis : Array[clothsItem] = []
	for slot in par_slot:
		var liste : Array = par_slot[slot]
		if liste.is_empty():
			push_error("Aucun vêtement trouvé pour le slot : " + slot)
			continue
		choisis.append(liste.pick_random())              
	choisis.shuffle()
	return choisis

func charger_items() -> Dictionary:
	var par_slot := {"chapeau": [], "haut": [], "bas": [], "pied": []}
	for fichier in DirAccess.get_files_at(dossier_items):
		fichier = fichier.trim_suffix(".remap") 
		if fichier.ends_with(".tres"):
			var res = load(dossier_items.path_join(fichier))
			if res is clothsItem and par_slot.has(res.slot):
				par_slot[res.slot].append(res)
	return par_slot
	
func ajuster_taille(cloth) -> void:
	var taille_img : Vector2 = cloth.item.sprite.get_size()
	var facteur : float = min(item_size.x / taille_img.x, item_size.y / taille_img.y)
	cloth.scale = Vector2.ONE * facteur

func position_aleatoire(prises: Array[Vector2]) -> Vector2:
	var rect := zone_spawn.get_global_rect()
	var marge := item_size / 2.0
	rect = rect.grow_individual(-marge.x, -marge.y, -marge.x, -marge.y)
	var pos := rect.get_center()
	for essai in 30: 
		pos = Vector2(
			randf_range(rect.position.x, rect.end.x),
			randf_range(rect.position.y, rect.end.y))
		var libre := true
		for p in prises:
			if pos.distance_to(p) < distance_min:
				libre = false
				break
		if libre:
			break
	return pos
#_____________________________________________________

func _on_cloth_depose(cloth) -> void:
	if not mannequin.essayer_equiper(cloth):
		cloth.retour()
		
func bloquer_vetements() -> void:
	for cloth in get_tree().get_nodes_in_group("cloths"):
		cloth.bloquer()		
		
#________________End_______________________
func anim_victoire():
	if flash:
		flash.visible = true
		
	if win_bg != null:
		var tween := create_tween()
		tween.tween_property(win_bg, "global_position", pos_end, trans_time)\
			.set_trans(Tween.TransitionType.TRANS_QUAD).set_ease(Tween.EaseType.EASE_OUT)
		await tween.finished
	await get_tree().create_timer(offset_time_end).timeout
	
func anim_defaite():
	var time :=0.0
	while time < 1.:
		time+=get_process_delta_time()
		await get_tree().process_frame
	return
