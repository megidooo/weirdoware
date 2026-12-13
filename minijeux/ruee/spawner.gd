extends Node2D

@export var groupes_difficulte: Array[GroupeEnnemis] = []
var gilets_jaunes: Array[PackedScene]
@export var spawn_interval := 1.2
@export var offset_y := 200.0

@export var zone_fin: Node2D
@export var manager:Node2D

var timer: Timer

func _ready() -> void:
	gilets_jaunes = groupes_difficulte[manager.difficulte].mobs
	zone_fin.ennemi_entre.connect(_stop_spawning)
	manager.temps_fini.connect(_stop_spawning)

func _spawn() -> void:
	var choisi: Node2D = gilets_jaunes.pick_random().instantiate()
	zone_fin.ennemi_entre.connect(choisi._on_ennemi_entre)
	manager.temps_fini.connect(choisi._on_temps_fini)

	choisi.global_position = Vector2(position.x, randf_range(position.y - offset_y, position.y + offset_y))
	get_parent().add_child(choisi)

func _on_main_start_game() -> void:
	if timer:
		timer.queue_free()   # avoid stacking timers if the game restarts
	timer = Timer.new()
	timer.wait_time = spawn_interval
	timer.autostart = true
	timer.timeout.connect(_spawn)
	add_child(timer)

func _stop_spawning() -> void:
	if timer:
		timer.stop()
