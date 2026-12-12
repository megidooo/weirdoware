extends MiniJeu

@export var questions :Array[String]= ["How to end suffering ?","What is a human ?", "How to make the revolution right now ?"]

@export var canvas : Node2D
@export var hand : Node2D
@export var gauge : ProgressBar
@export var question : Label

@export var win_pixel_amount : float

func _ready() -> void:
	
	canvas.visible= false
	hand.visible = false
	gauge.visible = false
	question.text = questions.pick_random()
	await get_tree().create_timer(2.).timeout
	question.visible = false
	canvas.visible= true
	hand.visible = true
	gauge.visible = true

	demarrer_chrono()
	

func temps_ecoule() -> void:
	if resoudre():
		defaite()
func _on_canvas_drawn_count_update(count: int) -> void:
	if count>=win_pixel_amount:
		if resoudre():
			print(count)
			victoire()
