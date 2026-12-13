extends Area2D

signal ennemi_entre



func _on_body_entered(body: Node2D) -> void:
	ennemi_entre.emit()
