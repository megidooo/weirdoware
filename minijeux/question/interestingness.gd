extends ProgressBar
@export var main : Node2D

func _on_canvas_drawn_count_update(count: int) -> void:
	value = count/main.win_pixel_amount*100
