extends Node

signal speech_finished

const RATE := 22050.0
const BANDS := [[0,225],[225,450],[450,700],[700,1000],[1000,1400],
	[1400,2000],[2000,2700],[2700,3800],[3800,5400],[5400,7500]]
const ZERO := [0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0]
const VBAR := [0.6,0.3,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0]

# g = 10 band gains, v = buzz level, n = hiss level, d = duration (s)
# bands:        0    1    2    3    4    5    6    7    8    9
const PH := {
	# vowels
	"AA": {"g":[0.3,0.4,0.8,1.0,0.7,0.3,0.2,0.1,0.0,0.0], "v":1.0, "n":0.0, "d":0.13},
	"AE": {"g":[0.3,0.3,0.7,0.9,0.3,0.8,0.3,0.2,0.0,0.0], "v":1.0, "n":0.0, "d":0.13},
	"AH": {"g":[0.3,0.3,0.9,0.8,0.6,0.2,0.2,0.1,0.0,0.0], "v":1.0, "n":0.0, "d":0.10},
	"AO": {"g":[0.3,0.6,0.9,0.7,0.2,0.1,0.0,0.0,0.0,0.0], "v":1.0, "n":0.0, "d":0.13},
	"EH": {"g":[0.3,0.4,1.0,0.3,0.2,0.8,0.4,0.2,0.0,0.0], "v":1.0, "n":0.0, "d":0.11},
	"IH": {"g":[0.3,0.8,0.5,0.2,0.1,0.6,0.7,0.3,0.0,0.0], "v":1.0, "n":0.0, "d":0.09},
	"IY": {"g":[0.3,1.0,0.2,0.1,0.1,0.3,1.0,0.5,0.1,0.0], "v":1.0, "n":0.0, "d":0.13},
	"OW": {"g":[0.3,0.7,0.9,0.5,0.2,0.1,0.0,0.0,0.0,0.0], "v":1.0, "n":0.0, "d":0.15},
	"UW": {"g":[0.3,1.0,0.5,0.4,0.1,0.0,0.0,0.0,0.0,0.0], "v":1.0, "n":0.0, "d":0.13},
	# glides / liquids / nasals
	"W":  {"g":[0.3,0.9,0.5,0.2,0.0,0.0,0.0,0.0,0.0,0.0], "v":1.0, "n":0.0, "d":0.07},
	"Y":  {"g":[0.2,0.7,0.1,0.0,0.0,0.3,0.8,0.3,0.0,0.0], "v":1.0, "n":0.0, "d":0.07},
	"L":  {"g":[0.3,0.6,0.4,0.2,0.1,0.5,0.1,0.0,0.0,0.0], "v":1.0, "n":0.0, "d":0.08},
	"R":  {"g":[0.3,0.3,0.7,0.4,0.2,0.5,0.1,0.0,0.0,0.0], "v":1.0, "n":0.0, "d":0.09},
	"M":  {"g":[0.8,0.6,0.1,0.0,0.0,0.1,0.0,0.0,0.0,0.0], "v":1.0, "n":0.0, "d":0.09},
	"N":  {"g":[0.7,0.5,0.1,0.0,0.0,0.3,0.1,0.0,0.0,0.0], "v":1.0, "n":0.0, "d":0.09},
	"NG": {"g":[0.7,0.6,0.1,0.1,0.1,0.0,0.0,0.0,0.0,0.0], "v":1.0, "n":0.0, "d":0.09},
	# fricatives
	"S":  {"g":[0,0,0,0,0,0,0.1,0.4,1.0,1.0], "v":0.0, "n":1.0, "d":0.11},
	"Z":  {"g":[0.2,0,0,0,0,0,0.1,0.3,0.7,0.7], "v":0.6, "n":0.6, "d":0.10},
	"SH": {"g":[0,0,0,0,0,0.1,0.8,1.0,0.5,0.1], "v":0.0, "n":1.0, "d":0.11},
	"F":  {"g":[0,0,0,0,0.1,0.2,0.3,0.4,0.5,0.5], "v":0.0, "n":0.6, "d":0.09},
	"V":  {"g":[0.2,0,0,0,0.1,0.2,0.3,0.3,0.4,0.4], "v":0.7, "n":0.3, "d":0.08},
	"TH": {"g":[0,0,0,0,0,0.1,0.2,0.4,0.5,0.4], "v":0.0, "n":0.5, "d":0.09},
	"HH": {"g":[0.2,0.3,0.6,0.6,0.5,0.4,0.3,0.2,0.1,0.0], "v":0.0, "n":0.7, "d":0.07},
	# stops: "g" is the burst spectrum, "v" > 0 means voiced
	"P":  {"stop":true, "g":[0.6,0.8,0.5,0.2,0,0,0,0,0,0], "v":0.0},
	"B":  {"stop":true, "g":[0.6,0.8,0.5,0.2,0,0,0,0,0,0], "v":1.0},
	"T":  {"stop":true, "g":[0,0,0,0,0,0.2,0.6,1.0,1.0,0.8], "v":0.0},
	"D":  {"stop":true, "g":[0,0,0,0,0,0.2,0.6,1.0,1.0,0.8], "v":1.0},
	"K":  {"stop":true, "g":[0,0,0.3,0.6,1.0,0.8,0.3,0,0,0], "v":0.0},
	"G":  {"stop":true, "g":[0,0,0.3,0.6,1.0,0.8,0.3,0,0,0], "v":1.0},
	# pause
	"_":  {"g":ZERO, "v":0.0, "n":0.0, "d":0.08},
}

# crude letter-to-sound rules, checked in order (digraphs first)
const RULES := [
	["sh","SH"],["ch","T SH"],["th","TH"],["ph","F"],["ck","K"],["ng","NG"],["qu","K W"],
	["oo","UW"],["ee","IY"],["ea","IY"],["ai","EH IY"],["ay","EH IY"],["oa","OW"],
	["ou","AA UW"],["ow","OW"],["oy","AO IY"],
	["a","AE"],["e","EH"],["i","IH"],["o","AA"],["u","AH"],["y","IY"],
	["b","B"],["c","K"],["d","D"],["f","F"],["g","G"],["h","HH"],["j","D SH"],
	["k","K"],["l","L"],["m","M"],["n","N"],["p","P"],["r","R"],["s","S"],
	["t","T"],["v","V"],["w","W"],["x","K S"],["z","Z"],
]

class Biquad:
	var b0:float; var b1:float; var b2:float; var a1:float; var a2:float
	var z1:float = 0.0; var z2:float = 0.0
	func setup(center:float, q:float, rate:float) -> void:
		var w := TAU * center / rate
		var alpha := sin(w) / (2.0 * q)
		var a0 := 1.0 + alpha
		b0 = alpha / a0; b1 = 0.0; b2 = -alpha / a0
		a1 = -2.0 * cos(w) / a0; a2 = (1.0 - alpha) / a0
	func process(x:float) -> float:
		var y := b0 * x + z1
		z1 = b1 * x - a1 * y + z2
		z2 = b2 * x - a2 * y
		return y


# ---- public parameters (write these from other scripts) ----
var volume := 0.5            # 0..1 linear
var tone_enabled := true     # false = silence when not speaking
var tone_pitch := 120.0      # Hz, 70..250
var tone_f1 := 2.5           # 0..9
var tone_f2 := 4.5           # 0..9
var tone_width := 1.0        # 0.5..2
var tone_tilt := -0.4        # -1..1
var tone_breath := 0.0       # 0..1
var tone_vibrato := 0.008    # 0..0.05
var tone_softness := 0.6     # 0..1
var base_pitch := 150.0      # speech pitch
var speed := 1.0             # speech duration multiplier (>1 = slower)
var speaking := false        # read-only: true while a phrase is playing

# ---- internals ----
var filters: Array[Biquad] = []
var gain := PackedFloat32Array()
var target_gain := PackedFloat32Array()
var playback: AudioStreamGeneratorPlayback
var player: AudioStreamPlayer

var queue: Array = []
var left := 0
var smooth := 0.003
var buzz_t := 0.0
var noise_t := 0.0
var buzz_l := 0.0
var noise_l := 0.0
var pitch_t := 120.0
var pitch_cur := 120.0
var phase := 0.0
var vib := 0.0
var lp := 0.0
var lp_c := 1.0

func _ready() -> void:
	for b in BANDS:
		var lo := maxf(b[0], 60.0)
		var hi: float = b[1]
		var f := Biquad.new()
		f.setup(sqrt(lo * hi), sqrt(lo * hi) / (hi - lo), RATE)
		filters.append(f)
		gain.append(0.0)
		target_gain.append(0.0)

	var gen := AudioStreamGenerator.new()
	gen.mix_rate = RATE
	gen.buffer_length = 0.15
	player = AudioStreamPlayer.new()
	add_child(player)
	player.stream = gen
	player.play()
	playback = player.get_stream_playback()

func _process(_dt: float) -> void:
	if not speaking:
		if tone_enabled:
			_update_tone()
		else:
			_silence()
	_fill()

# ---------- public API ----------

## Say a phrase now, interrupting the drone. Prefix with "/" for raw phonemes.
## pitch < 0 means "use the current tone_pitch".
func speak(text: String, pitch: float = -1.0) -> void:
	base_pitch = pitch if pitch > 0.0 else tone_pitch
	var phs: Array = []
	var question := text.strip_edges().ends_with("?")
	if text.begins_with("/"):
		for s in text.substr(1).strip_edges().to_upper().split(" ", false):
			phs.append(s)
	else:
		for tok in text.to_lower().split(" ", false):
			var word: String = tok
			var tail := ""
			while word != "" and word.right(1) in ",.?!":
				tail = word.right(1) + tail
				word = word.left(word.length() - 1)
			phs.append_array(_g2p(word))
			phs.append("_")
			if tail.contains(","): phs.append("_")
			if tail.contains(".") or tail.contains("?") or tail.contains("!"):
				phs.append("_"); phs.append("_")
	_build(phs, question)
	speaking = not queue.is_empty()

## Cut speech short and return to idle (no signal emitted).
func stop_speech() -> void:
	queue.clear()
	speaking = false
	left = 0

# ---------- tone ----------

func _update_tone() -> void:
	for i in 10:
		var a := (i - tone_f1) / tone_width
		var b := (i - tone_f2) / tone_width
		var g := exp(-a * a) + 0.7 * exp(-b * b)
		g *= 1.0 + tone_tilt * (i - 4.5) / 4.5
		target_gain[i] = clampf(g, 0.0, 1.0)
	buzz_t = 1.0 - tone_breath * 0.7
	noise_t = tone_breath
	smooth = 0.003
	pitch_t = tone_pitch

func _silence() -> void:
	for i in 10: target_gain[i] = 0.0
	buzz_t = 0.0
	noise_t = 0.0

# ---------- text -> phonemes ----------

func _g2p(word: String) -> Array:
	var out := []
	var w := word.to_lower()
	if w.length() > 3 and w.ends_with("e") and not w.ends_with("ee"):
		w = w.substr(0, w.length() - 1)
	var i := 0
	while i < w.length():
		var matched := false
		for r in RULES:
			var pat: String = r[0]
			if w.substr(i, pat.length()) == pat:
				if pat == "y" and i == 0:
					out.append("Y")
				else:
					for s in String(r[1]).split(" "):
						out.append(s)
				i += pat.length()
				matched = true
				break
		if not matched:
			i += 1
	return out

func _seg(g: Array, buzz: float, noise: float, dur: float, sm: float) -> Dictionary:
	return {"g": g, "b": buzz, "n": noise, "d": dur, "sm": sm, "p": 1.0}

func _build(phs: Array, question: bool) -> void:
	var q: Array = []
	for name in phs:
		if not PH.has(name):
			push_warning("unknown phoneme: " + str(name))
			continue
		var d: Dictionary = PH[name]
		if d.get("stop", false):
			var vo: float = d["v"]
			q.append(_seg(VBAR if vo > 0.0 else ZERO, vo * 0.5, 0.0, 0.05, 0.01))
			q.append(_seg(d["g"], 0.0, 1.0, 0.025, 0.03))
		else:
			q.append(_seg(d["g"], d["v"], d["n"], d["d"], 0.003))
	var n := maxi(q.size(), 1)
	for i in q.size():
		var prog := float(i) / n
		var m := 1.0 - 0.2 * prog
		if question and prog > 0.75:
			m += (prog - 0.75) * 2.0
		q[i]["p"] = m
	queue = q
	left = 0

func _next_segment() -> void:
	if queue.is_empty():
		if speaking:
			speaking = false
			speech_finished.emit()
		left = 256          # idle: _process drives the drone
		return
	var s: Dictionary = queue.pop_front()
	var g: Array = s["g"]
	for i in 10: target_gain[i] = g[i]
	buzz_t = s["b"]; noise_t = s["n"]
	smooth = s["sm"]
	pitch_t = base_pitch * s["p"]
	left = int(float(s["d"]) * speed * RATE)

# ---------- audio ----------

func _glottal(p: float) -> float:
	const TP := 0.4
	const TN := 0.16
	if p < TP:
		return 0.5 * (1.0 - cos(PI * p / TP))
	elif p < TP + TN:
		return cos(PI * 0.5 * (p - TP) / TN)
	return 0.0

func _fill() -> void:
	var n := playback.get_frames_available()
	for _i in n:
		if left <= 0:
			_next_segment()
		left -= 1
		buzz_l += (buzz_t - buzz_l) * smooth
		noise_l += (noise_t - noise_l) * smooth
		pitch_cur += (pitch_t - pitch_cur) * 0.0005
		vib += 5.5 / RATE
		var depth := 0.008 if speaking else tone_vibrato
		var f0 := pitch_cur * (1.0 + depth * sin(TAU * vib))
		phase = fmod(phase + f0 / RATE, 1.0)
		var buzz := _glottal(phase) * 2.0 - 0.6
		var hiss := randf() * 2.0 - 1.0
		var src := buzz * buzz_l + hiss * noise_l * 0.6
		var out := 0.0
		for i in filters.size():
			gain[i] += (target_gain[i] - gain[i]) * smooth
			out += filters[i].process(src) * gain[i]
		var lp_target := 1.0 if speaking else 0.7 - 0.55 * tone_softness
		lp_c += (lp_target - lp_c) * 0.001
		lp += (out - lp) * lp_c
		out = clampf(lp * 0.4 * volume, -1.0, 1.0)
		playback.push_frame(Vector2(out, out))
