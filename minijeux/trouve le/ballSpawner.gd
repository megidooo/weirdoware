extends Node2D
@export var mini_jeu: MiniJeu

@export var cible_texture: Texture2D
@export var autres_textures: Array[Texture2D]= []

@export var nombre_balles :Array[int]= [50,100,200]
var nombre
@export var rayon :=30.
@export var vitesse_balles :Array[float]= [30.,60.,200.]
var vitesse

var cible : RigidBody2D
var fini := false

var balles: Array[RigidBody2D]= []
var balle_mat:= PhysicsMaterial.new()


func _ready() -> void:
	#on ajuste le nombre de balles et leur vitesse à la difficulté
	nombre = nombre_balles[mini_jeu.difficulte]
	vitesse = vitesse_balles[mini_jeu.difficulte]

	randomize()
	balle_mat.bounce = 1.0
	balle_mat.friction =0.0
	_murs()
	for i in nombre:
		var texture: Texture2D = cible_texture if i ==0 else autres_textures.pick_random()
		var balle:= _balle(texture)
		if i == 0:
			cible = balle
		balles.append(balle)
		add_child(balle)
	

# Cette fonction sert à déclencher des trucs au débuts
func _murs() -> void:
	var s := get_viewport_rect().size
	var t := 200.0
	_mur(Vector2(s.x / 2, -t / 2), Vector2(s.x + t * 2, t))
	_mur(Vector2(s.x / 2, s.y + t / 2), Vector2(s.x + t * 2, t))
	_mur(Vector2(-t / 2, s.y / 2), Vector2(t, s.y + t * 2))
	_mur(Vector2(s.x + t / 2, s.y / 2), Vector2(t, s.y + t * 2))

func _mur(pos: Vector2, size: Vector2) -> void:
	var mur := StaticBody2D.new()
	mur.position = pos
	mur.physics_material_override = balle_mat
	mur.collision_layer = 1
	mur.collision_mask = 0
	var shape:= CollisionShape2D.new()
	var rect:= RectangleShape2D.new()
	rect.size = size
	shape.shape = rect
	mur.add_child(shape)
	add_child(mur)

func _balle(texture: Texture2D) -> RigidBody2D:
	var viewport_taille := get_viewport_rect().size
	var balle := RigidBody2D.new()
	balle.position = Vector2(
		randf_range(rayon, viewport_taille.x - rayon),
		randf_range(rayon, viewport_taille.y - rayon))
	balle.gravity_scale = 0.0
	balle.lock_rotation = true
	balle.can_sleep = false
	balle.linear_damp_mode = RigidBody2D.DAMP_MODE_REPLACE
	balle.linear_damp = 0.0
	balle.physics_material_override = balle_mat
	balle.continuous_cd = RigidBody2D.CCD_MODE_CAST_RAY
	balle.linear_velocity = Vector2.from_angle(randf() * TAU) * vitesse
	
	balle.collision_layer = 2
	balle.collision_mask = 1
	
	var shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = rayon
	shape.shape = circle
	balle.add_child(shape)

	var sprite := Sprite2D.new()
	sprite.texture = texture
	sprite.scale = Vector2.ONE*(rayon*2.)/ maxf(texture.get_width(), texture.get_height())
	balle.add_child(sprite)
	return balle
	
func _physics_process(_delta: float) -> void:
	for balle in balles:
		var vel := balle.linear_velocity
		if vel.length() < 1.0:
			vel = Vector2.from_angle(randf() * TAU)
		balle.linear_velocity = vel.normalized() * vitesse
		if fini:
			balle.linear_velocity = Vector2.ZERO
	
func _unhandled_input(event: InputEvent) -> void:
	if(fini):
		return
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var p := get_global_mouse_position()
		for i in range(balles.size() -1,-1,-1):
			if balles[i].global_position.distance_to(p)<= rayon :
				fini= true
				if balles[i] == cible: 
					_gagne()
				else: 
					perd()
				return
		
func _gagne():
	if not mini_jeu.resoudre(): return
	fini = true
	_supprimer_autres()
	await(_anim_victoire())
	mini_jeu.victoire()
func perd():
	if not mini_jeu.resoudre(): return
	fini = true
	_supprimer_autres()
	await(_anim_defaite())
	mini_jeu.defaite()

func _supprimer_autres()-> void:
	for balle in balles:
		if balle!= cible:
			balle.queue_free()
	balles = [cible];

func _anim_victoire() -> void:
	var time :=0.0

	var speed :=10.0
	var zoin :Sprite2D =balles[0].get_child(1)
	var base:= zoin.scale
	while time < 2.:
		time+=get_process_delta_time()
		zoin.scale= base*Vector2(1.,1.+abs(cos(time*speed))) 
		await get_tree().process_frame
	return
func _anim_defaite() -> void:
	var time :=0.0
	var speed :=10.0
	var zoin :Sprite2D =balles[0].get_child(1)
	while time < 2.:
		time+=get_process_delta_time()
		zoin.rotation= time*speed; 
		await get_tree().process_frame
	return
