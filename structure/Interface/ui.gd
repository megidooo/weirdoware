extends CanvasLayer

@export var coeur_texture: Texture2D   
@onready var stats: Control = $Stats
@onready var coeurs: HBoxContainer = $Stats/Coeurs
@onready var score_label: Label = $Stats/Score
@onready var barre: ProgressBar = $Barre
var timer: SceneTreeTimer

func _ready() -> void:
	for i in Globales.Vies_Max:
		var c := TextureRect.new()
		c.texture = coeur_texture
		c.custom_minimum_size = Vector2(100, 100)
		c.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		c.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		c.mouse_filter = Control.MOUSE_FILTER_IGNORE
		coeurs.add_child(c)

func maj_vies(n: int) -> void:
	for i in coeurs.get_child_count():
		coeurs.get_child(i).modulate.a = 1.0 if i < n else 0.  

func maj_score(n: int) -> void:
	score_label.text = str(n)

func montrer_stats(montrer : bool) -> void:
	stats.visible=montrer
	
func demarrer(t: SceneTreeTimer, duree: float) -> void:
	timer = t
	barre.max_value = duree
	barre.show()


func arreter() -> void:
	timer = null
	barre.hide()


func _process(_delta: float) -> void:
	if timer:
		barre.value = timer.time_left
