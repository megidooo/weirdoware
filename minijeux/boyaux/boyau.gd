extends Node2D
@onready var ligne: Line2D = $Line2D
@onready var chemin: Path2D = $Path2D
var nombre_points := 100
var segment : float
const longueur := 1000.
const iterations:=30
const largeur_ligne := 10. 
var pos := PackedVector2Array()
var prev := PackedVector2Array()
var grabbed := -1

var tension := 0.0
var enchevetrement := 0.0
var _tension_brute := 0.0

var polygones: Array[PackedVector2Array] = [] 

func _ready():
	var courbe := chemin.curve
	var longueur_courbe := courbe.get_baked_length()

	segment = longueur_courbe / (nombre_points - 1)

	for i in nombre_points:
		var local_pt := courbe.sample_baked(i * segment)
		pos.append(chemin.global_transform * local_pt)
	prev = pos.duplicate()
	ligne.width = largeur_ligne
	
	for node in $Obstacles.get_children():
		if node is Polygon2D:
			var world_pos := PackedVector2Array()
			for v in node.polygon:
				world_pos.append(node.global_transform * v)
			polygones.append(world_pos)
	

func _input(event):
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			var souris := get_global_mouse_position()
			var distance_min_grab := 30.0
			for i in nombre_points:
				var d := pos[i].distance_to(souris)
				if d < distance_min_grab:
					distance_min_grab = d
					grabbed = i
		else:
			grabbed = -1

func _physics_process(_delta):
	for i in nombre_points:
		##damping
		var vel := (pos[i] - prev[i])*0.98
		prev[i] = pos[i]
		pos[i] += vel

	# Contraintes
	for _k in iterations:
		if grabbed != -1:
			pos[grabbed] = get_global_mouse_position()
		for i in nombre_points - 1:
			var delta := pos[i + 1] - pos[i]
			var dist := delta.length()
			if dist == 0.0:
				continue
			if _k == 0:
				_tension_brute += absf(dist - segment) / segment
			var diff := (dist - segment) / dist * 0.5
			pos[i] += delta * diff
			pos[i + 1] -= delta * diff
		_resoudre_forme()

	ligne.points = pos
	
	# Tension: average stretch, scaled to roughly 0..1, then smoothed
	var t := clampf(_tension_brute / (nombre_points - 1) * 20.0, 0.0, 1.0)
	tension = lerpf(tension, t, 0.2)
	_tension_brute = 0.0

	# Enchevetrement toutes les 3 frames
	if Engine.get_physics_frames() % 3 == 0:
		var e := clampf(_compter_croisements() / 10.0, 0.0, 1.0)
		enchevetrement = lerpf(enchevetrement, e, 0.15)
		

func _compter_croisements() -> int:
	var n := 0
	for i in nombre_points - 1:
		for j in range(i + 2, nombre_points - 1):   # skip neighbours
			if Geometry2D.segment_intersects_segment(pos[i], pos[i + 1], pos[j], pos[j + 1]) != null:
				n += 1
	return n

func _resoudre_forme():
	var rayon := largeur_ligne * 0.5
	for poly in polygones:
		for i in nombre_points:
			var p := pos[i]
			var proche := _point_plus_proche(poly, p)
			var distance := p.distance_to(proche)
			if Geometry2D.is_point_in_polygon(p, poly):
				# si le point de la corde est dans le polygone, on l'éjecte
				var out := (proche - p).normalized() if distance > 0.001 else Vector2.UP
				pos[i] = proche + out * rayon
			elif distance < rayon:
				#si le point est à l'extérieur mais que le rayon dépasse, on le décalle
				pos[i] = proche + (p - proche) / distance * rayon

func _point_plus_proche(poly: PackedVector2Array, p: Vector2) -> Vector2:
	var best := Vector2.ZERO
	var best_d := INF
	var n := poly.size()
	for i in n:
		var c := Geometry2D.get_closest_point_to_segment(p, poly[i], poly[(i + 1) % n])
		var d := p.distance_squared_to(c)
		if d < best_d:
			best_d = d
			best = c
	return best
