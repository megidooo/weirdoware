extends Sprite2D

signal drawn_count_update(count: int)

@export var main: AnimatedSprite2D

var image: Image
var tex: ImageTexture
var drawing := false
var last_pos := Vector2i.ZERO

var brush_color := Color.WHITE
var brush_radius := 3


var drawn_count := 0: 
	set(value):
		if value ==drawn_count:
			return
		drawn_count = value
		drawn_count_update.emit(drawn_count)


func _ready():
	centered = false
	position = Vector2.ZERO
	_create_canvas(Vector2i(get_viewport_rect().size))
	get_viewport().size_changed.connect(_on_viewport_resized)

func _create_canvas(size: Vector2i):
	var new_image := Image.create(size.x, size.y, false, Image.FORMAT_RGBA8)
	new_image.fill(Color(0.,0.,0.,0.))
	if image:
		# keep existing drawing when the window is resized
		new_image.blit_rect(image, Rect2i(Vector2i.ZERO, image.get_size()), Vector2i.ZERO)
	image = new_image
	tex = ImageTexture.create_from_image(image)
	texture = tex

func _on_viewport_resized():
	var new_size := Vector2i(get_viewport_rect().size)
	if new_size != image.get_size():
		_create_canvas(new_size)

func _input(event):
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and visible:
		drawing = event.pressed
		if drawing:
			last_pos = Vector2i(get_local_mouse_position())
			_stamp(last_pos)
			tex.update(image)
			main.play("ecrit")
		else:
			main.play("idle")

	elif event is InputEventMouseMotion and drawing:
		var pos := Vector2i(get_local_mouse_position())
		_draw_line_pixels(last_pos, pos)
		last_pos = pos
		tex.update(image)

func _draw_line_pixels(from: Vector2i, to: Vector2i):
	var dist := Vector2(from).distance_to(Vector2(to))
	var steps := maxi(int(ceil(dist)), 1)
	for i in range(steps + 1):
		var p := Vector2(from).lerp(Vector2(to), float(i) / steps)
		_stamp(Vector2i(p.round()))



func _stamp(center: Vector2i):
	for y in range(-brush_radius, brush_radius + 1):
		for x in range(-brush_radius, brush_radius + 1):
			if x * x + y * y <= brush_radius * brush_radius:
				var px := center + Vector2i(x, y)
				if px.x >= 0 and px.y >= 0 and px.x < image.get_width() and px.y < image.get_height():
					var was_drawn := image.get_pixelv(px).a > 0.0
					var will_be_drawn := brush_color.a > 0.0
					if will_be_drawn and not was_drawn:
						drawn_count += 1
					elif was_drawn and not will_be_drawn:
						drawn_count -= 1  # eraser removed a pixel
					image.set_pixelv(px, brush_color)
