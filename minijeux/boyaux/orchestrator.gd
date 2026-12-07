extends Node

signal pitch_atteint

var _etait_superieur :=false

@export	var voder : Node2D
@export	var boyau : Node2D
@export	var pitch_slider : HSlider

func _process(_delta: float) -> void:
	
	pitch_slider.value = boyau.enchevetrement
	if boyau.enchevetrement>0.95 and not _etait_superieur:
		pitch_atteint.emit()
		
	voder.tone_pitch= remap(boyau.enchevetrement,0.,1.,70.,250.);

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_SPACE:
			voder.speak("what am i gonna do ???")
			
#voice.tone_pitch  = lerpf(70.0, 250.0, v)
#voice.tone_f1     = v * 9.0
#voice.tone_f2     = v * 9.0
#voice.tone_width  = lerpf(0.5, 2.0, v)
#voice.tone_tilt   = v * 2.0 - 1.0
#voice.tone_breath = v
#voice.tone_vibrato = v * 0.05
