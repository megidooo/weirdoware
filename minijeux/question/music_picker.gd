extends AudioStreamPlayer
@export var manager :Node2D

@export var musiques : Array[AudioStream]
func _ready():
	stream = musiques[manager.difficulte]
	play()
