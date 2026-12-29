class_name People
## The people. Same bodies on both sides; only the colours and what they carry differ. Yours face up the road (-z), theirs face you.

const HAS := ["soldier", "captain_pip", "captain_moose", "captain_dash", "captain_fuse", "captain_penny", "captain_mix",
	"grunt", "grunt_far", "runner", "pitcher", "brute", "doorman", "pirate", "drummer", "mini", "marksman", "muscle",
	"wear_hats", "wear_party", "wear_dynamite", "wear_bandage", "wear_clover", "wear_dolls", "wear_gloves", "wear_coffee"]

const BODY := 0.0
const FOOT_L := 1.0
const FOOT_R := 2.0
const HAND_L := 3.0
const HAND_R := 4.0
const HEAD := 5.0


static func build(t: Toy, name: String) -> void:
	match name:
		"soldier": _soldier(t, "")
		"grunt": _red(t)
		"grunt_far": _far(t)
		"runner": _runner(t)
		"pitcher": _pitcher(t)
		"brute": _brute(t)
		"doorman": _doorman(t)
		"pirate": _pirate(t)
		"drummer": _drummer(t)
		"mini": _red(t, 0.66)
		"marksman": _marksman(t)
		"muscle": _muscle(t)
		_:
			if name.begins_with("captain_"):
				_soldier(t, name.trim_prefix("captain_"))
			else:
				_wear(t, name.trim_prefix("wear_"))


static func _feet(t: Toy, color: Color, wide := 0.13, size := 1.0) -> void:
	t.part = FOOT_L
	t.ball(Vector3(-wide, 0.07, 0.0), Vector3(0.10, 0.075, 0.15) * size, color, 8, 5)
	t.part = FOOT_R
	t.ball(Vector3(wide, 0.07, 0.0), Vector3(0.10, 0.075, 0.15) * size, color, 8, 5)
	t.part = BODY


## One of yours: seen from behind nearly all the time, so the back is the interesting side.
static func _soldier(t: Toy, captain: String) -> void:
	var suit := Paint.BLUE
	var dark := Paint.BLUE_DARK
	var big := captain != ""
	_feet(t, Paint.NAVY)
	t.part = BODY
	t.ball(Vector3(0, 0.38, 0), Vector3(0.25, 0.29, 0.21), suit, 10, 7)
	# The satchel: everyone here is a little bit post office.
	t.box(Vector3(0, 0.40, 0.21), Vector3(0.30, 0.28, 0.14), Paint.KRAFT, 0.03)
	t.ink = false
	t.box(Vector3(0, 0.40, 0.285), Vector3(0.06, 0.285, 0.01), Paint.TAPE, 0.004)
	t.ink = true
	t.part = HAND_L
	t.ball(Vector3(-0.20, 0.42, -0.20), Vector3.ONE * 0.075, dark, 7, 5)
	t.part = HAND_R
	t.ball(Vector3(0.22, 0.42, -0.16), Vector3.ONE * 0.075, dark, 7, 5)
	t.part = BODY
	# The blaster, long enough to be seen past the helmet.
	t.box(Vector3(0.06, 0.47, -0.30), Vector3(0.12, 0.13, 0.34), Paint.STEEL_DARK, 0.03)
	t.tube(Vector3(0.06, 0.49, -0.42), Vector3(0.06, 0.49, -0.66), 0.045, 0.055, Paint.YELLOW, 8, 0.01)
	t.part = HEAD
	t.ball(Vector3(0, 0.80, 0), Vector3(0.23, 0.22, 0.22), Paint.SKIN, 10, 7)
	match captain:
		"":
			t.dome(Vector3(0, 0.82, 0.01), Vector3(0.275, 0.25, 0.27), suit, 12, 5)
			t.lathe(PackedVector2Array([Vector2(0.27, 0.80), Vector2(0.315, 0.80), Vector2(0.315, 0.84), Vector2(0.27, 0.86)]), dark, 12)
		"pip":
			t.dome(Vector3(0, 0.82, 0.01), Vector3(0.28, 0.25, 0.27), Paint.YELLOW, 12, 5)
			t.lathe(PackedVector2Array([Vector2(0.27, 0.80), Vector2(0.32, 0.80), Vector2(0.32, 0.84), Vector2(0.27, 0.86)]), Paint.ORANGE, 12)
			t.tube(Vector3(0.16, 1.02, 0.08), Vector3(0.20, 1.34, 0.12), 0.012, 0.012, Paint.INK, 5, 0.0)
			t.ball(Vector3(0.20, 1.36, 0.12), Vector3.ONE * 0.055, Paint.RED, 7, 5)
		"moose":
			t.dome(Vector3(0, 0.82, 0.01), Vector3(0.28, 0.26, 0.27), Paint.WOOD, 12, 5)
			for s: float in [-1.0, 1.0]:
				t.tube(Vector3(0.18 * s, 0.98, 0.02), Vector3(0.40 * s, 1.12, 0.02), 0.045, 0.04, Paint.CREAM, 7)
				t.tube(Vector3(0.38 * s, 1.10, 0.02), Vector3(0.44 * s, 1.32, 0.02), 0.045, 0.03, Paint.CREAM, 7)
				t.tube(Vector3(0.36 * s, 1.11, 0.02), Vector3(0.54 * s, 1.17, 0.02), 0.04, 0.03, Paint.CREAM, 7)
		"dash":
			t.dome(Vector3(0, 0.82, 0.01), Vector3(0.28, 0.25, 0.27), Paint.WHITE, 12, 5)
			t.box(Vector3(0, 1.03, 0.04), Vector3(0.07, 0.07, 0.46), Paint.RED, 0.03)
			t.box(Vector3(0, 0.84, -0.22), Vector3(0.40, 0.12, 0.10), Paint.INK, 0.04)
			t.prism(PackedVector2Array([Vector2(0, 0.08), Vector2(0.42, 0.02), Vector2(0.0, -0.08)]), 0.03, Paint.RED, Vector3(0.02, 0.62, 0.26), Vector3(0, -80, 0))
		"fuse":
			t.lathe(PackedVector2Array([Vector2(0.27, 0.80), Vector2(0.30, 0.84), Vector2(0.24, 1.06), Vector2(0.0, 1.08)]), Paint.RED, 12)
			t.lathe(PackedVector2Array([Vector2(0.302, 0.86), Vector2(0.285, 0.93)]), Paint.WHITE, 12)
			t.tube(Vector3(0, 1.07, 0), Vector3(0.06, 1.24, 0.04), 0.018, 0.018, Paint.KRAFT_LIGHT, 5, 0.0)
			t.ball(Vector3(0.07, 1.28, 0.04), Vector3.ONE * 0.06, Paint.YELLOW, 7, 5)
		"penny":
			t.dome(Vector3(0, 0.80, 0.02), Vector3(0.29, 0.29, 0.29), Paint.ORANGE, 12, 5, 0.62)
			t.ball(Vector3(0, 1.08, 0.12), Vector3.ONE * 0.12, Paint.ORANGE, 9, 6)
			t.box(Vector3(0, 0.99, -0.12), Vector3(0.36, 0.05, 0.22), Paint.GREEN, 0.02, Vector3(18, 0, 0))
		"mix":
			t.dome(Vector3(0, 0.90, 0.01), Vector3(0.24, 0.24, 0.24), Paint.INK, 12, 5)
			t.lathe(PackedVector2Array([Vector2(0.0, 0.88), Vector2(0.42, 0.88), Vector2(0.42, 0.92), Vector2(0.24, 0.93)]), Paint.INK, 14)
			t.lathe(PackedVector2Array([Vector2(0.245, 0.92), Vector2(0.245, 0.98)]), Paint.RED, 12)
			t.box(Vector3(0, 0.56, 0.02), Vector3(0.50, 0.12, 0.44), Paint.KRAFT_LIGHT, 0.05)
	if big:
		# A captain can be found in any crowd.
		t.part = BODY
		t.prism(Toy.star(5, 0.13, 0.06), 0.03, Paint.YELLOW, Vector3(0, 0.42, 0.30))


static func _face(t: Toy, y: float, z: float, k := 1.0) -> void:
	t.ball(Vector3(0, y, z), Vector3(0.195, 0.165, 0.12) * k, Paint.CREAM, 10, 6)
	t.ink = false
	for s: float in [-1.0, 1.0]:
		t.ball(Vector3(0.075 * s * k, y + 0.01 * k, z + 0.105 * k), Vector3(0.036, 0.055, 0.03) * k, Paint.INK, 7, 5)
		t.box(Vector3(0.08 * s * k, y + 0.085 * k, z + 0.105 * k), Vector3(0.11, 0.032, 0.03) * k, Paint.INK, 0.008, Vector3(0, 0, 24.0 * s))
	t.box(Vector3(0, y - 0.075 * k, z + 0.10 * k), Vector3(0.10, 0.035, 0.03) * k, Paint.WHITE, 0.008)
	t.ink = true


static func _horns(t: Toy, y: float, k := 1.0) -> void:
	for s: float in [-1.0, 1.0]:
		t.tube(Vector3(0.13 * s, y, 0.0) * Vector3(k, 1, k), Vector3(0.19 * s * k, y + 0.17 * k, 0.0), 0.055 * k, 0.012 * k, Paint.CREAM, 7, 0.004)


## One of theirs.
static func _red(t: Toy, k := 1.0, suit := Paint.RED, horns := true) -> void:
	t.push(Vector3.ZERO, Vector3.ZERO, Vector3.ONE * k)
	_feet(t, Paint.RED_DARK)
	t.ball(Vector3(0, 0.38, 0), Vector3(0.25, 0.29, 0.21), suit, 10, 7)
	t.part = HAND_L
	t.ball(Vector3(-0.29, 0.44, 0.10), Vector3.ONE * 0.08, Paint.RED_DARK, 7, 5)
	t.part = HAND_R
	t.ball(Vector3(0.29, 0.44, 0.10), Vector3.ONE * 0.08, Paint.RED_DARK, 7, 5)
	t.part = HEAD
	t.ball(Vector3(0, 0.82, 0), Vector3(0.265, 0.245, 0.24), suit, 11, 7)
	_face(t, 0.80, 0.14)
	if horns:
		_horns(t, 1.01)
	t.pop()


## The same from far away: a tenth of the triangles.
static func _far(t: Toy) -> void:
	t.ball(Vector3(0, 0.38, 0), Vector3(0.25, 0.31, 0.21), Paint.RED, 7, 4)
	t.part = HEAD
	t.ball(Vector3(0, 0.82, 0), Vector3(0.265, 0.245, 0.24), Paint.RED, 7, 4)
	t.ink = false
	t.ball(Vector3(0, 0.80, 0.16), Vector3(0.19, 0.155, 0.10), Paint.CREAM, 6, 4)
	t.ink = true


static func _runner(t: Toy) -> void:
	t.push(Vector3.ZERO, Vector3(8, 0, 0), Vector3(0.84, 0.92, 0.84))
	_red(t, 1.0, Paint.ORANGE, false)
	t.part = HEAD
	t.lathe(PackedVector2Array([Vector2(0.262, 0.90), Vector2(0.28, 0.93), Vector2(0.262, 0.96)]), Paint.WHITE, 11)
	t.tube(Vector3(0, 1.02, -0.05), Vector3(0, 1.22, -0.26), 0.07, 0.02, Paint.RED_DARK, 7)
	t.pop()


static func _pitcher(t: Toy) -> void:
	_red(t, 1.05)
	t.part = HEAD
	t.dome(Vector3(0, 0.90, 0), Vector3(0.29, 0.24, 0.27), Paint.WHITE, 11, 4)
	t.box(Vector3(0, 0.93, 0.28), Vector3(0.32, 0.035, 0.20), Paint.RED_DARK, 0.015)
	t.part = HAND_R
	t.ball(Vector3(0.36, 0.66, 0.10), Vector3.ONE * 0.16, Paint.WHITE, 9, 6)
	t.ink = false
	t.torus(Vector3(0.36, 0.66, 0.10), 0.155, 0.012, Paint.RED, 0, 360, 12, 4)
	t.ink = true


static func _brute(t: Toy) -> void:
	t.part = FOOT_L
	t.ball(Vector3(-0.30, 0.12, 0.0), Vector3(0.20, 0.13, 0.27), Paint.RED_DARK, 9, 6)
	t.part = FOOT_R
	t.ball(Vector3(0.30, 0.12, 0.0), Vector3(0.20, 0.13, 0.27), Paint.RED_DARK, 9, 6)
	t.part = BODY
	t.ball(Vector3(0, 0.88, 0), Vector3(0.66, 0.72, 0.52), Paint.RED, 14, 10)
	t.ball(Vector3(0, 0.78, 0.20), Vector3(0.46, 0.48, 0.38), Paint.RED_LIGHT, 12, 8)
	t.part = HAND_L
	t.ball(Vector3(-0.74, 0.78, 0.18), Vector3(0.23, 0.30, 0.24), Paint.RED_DARK, 9, 7)
	t.part = HAND_R
	t.ball(Vector3(0.74, 0.78, 0.18), Vector3(0.23, 0.30, 0.24), Paint.RED_DARK, 9, 7)
	t.part = HEAD
	t.ball(Vector3(0, 1.56, 0.08), Vector3(0.36, 0.32, 0.32), Paint.RED, 12, 8)
	_face(t, 1.52, 0.26, 1.35)
	for s: float in [-1.0, 1.0]:
		t.tube(Vector3(0.26 * s, 1.72, 0.06), Vector3(0.46 * s, 1.90, 0.06), 0.09, 0.07, Paint.CREAM, 8)
		t.tube(Vector3(0.45 * s, 1.88, 0.06), Vector3(0.44 * s, 2.12, 0.10), 0.07, 0.012, Paint.CREAM, 8, 0.004)


static func _doorman(t: Toy) -> void:
	_red(t, 1.05)
	t.part = HAND_R
	t.push(Vector3(0, 0.66, 0.40), Vector3(-6, 0, 0))
	t.box(Vector3.ZERO, Vector3(1.42, 1.30, 0.11), Paint.TEAL, 0.035)
	t.ink = false
	for x: float in [-0.34, 0.34]:
		for y: float in [-0.31, 0.31]:
			t.box(Vector3(x, y, 0.06), Vector3(0.50, 0.44, 0.02), Color("178a88"), 0.008)
	t.ink = true
	t.ball(Vector3(0.56, 0.0, 0.10), Vector3.ONE * 0.075, Paint.YELLOW, 8, 6)
	t.box(Vector3(0, 0.30, 0.075), Vector3(0.26, 0.12, 0.02), Paint.KRAFT_LIGHT, 0.008)
	t.pop()


static func _pirate(t: Toy) -> void:
	_red(t, 1.0, Paint.RED, false)
	t.part = HEAD
	t.dome(Vector3(0, 0.88, 0), Vector3(0.285, 0.21, 0.265), Paint.INK, 11, 4)
	t.lathe(PackedVector2Array([Vector2(0.27, 0.87), Vector2(0.30, 0.89), Vector2(0.27, 0.93)]), Paint.WHITE, 11)
	t.box(Vector3(0.075, 0.82, 0.265), Vector3(0.12, 0.10, 0.03), Paint.INK, 0.02)
	t.tube(Vector3(-0.22, 0.90, -0.12), Vector3(-0.40, 0.78, -0.24), 0.05, 0.02, Paint.INK, 6)


static func _drummer(t: Toy) -> void:
	_red(t, 1.18)
	t.part = HEAD
	t.lathe(PackedVector2Array([Vector2(0.24, 1.10), Vector2(0.25, 1.10), Vector2(0.23, 1.52), Vector2(0.0, 1.54)]), Paint.RED_DARK, 11)
	t.lathe(PackedVector2Array([Vector2(0.255, 1.12), Vector2(0.252, 1.18)]), Paint.YELLOW, 11)
	t.ball(Vector3(0, 1.62, 0.06), Vector3(0.07, 0.14, 0.07), Paint.WHITE, 7, 5)
	t.part = BODY
	t.push(Vector3(0, 0.52, 0.42), Vector3(68, 0, 0))
	t.lathe(PackedVector2Array([Vector2(0, -0.17), Vector2(0.30, -0.17), Vector2(0.32, -0.12), Vector2(0.30, -0.10), Vector2(0.30, 0.10), Vector2(0.32, 0.12), Vector2(0.30, 0.17), Vector2(0, 0.17)]),
			[Paint.CREAM, Paint.YELLOW, Paint.YELLOW, Paint.WHITE, Paint.YELLOW, Paint.YELLOW, Paint.CREAM], 14)
	t.pop()
	t.part = HAND_L
	t.tube(Vector3(-0.32, 0.56, 0.18), Vector3(-0.12, 0.74, 0.52), 0.025, 0.02, Paint.WOOD, 6)
	t.part = HAND_R
	t.tube(Vector3(0.32, 0.56, 0.18), Vector3(0.12, 0.74, 0.52), 0.025, 0.02, Paint.WOOD, 6)


static func _marksman(t: Toy) -> void:
	_red(t, 1.05, Paint.RED_DARK, false)
	t.part = HEAD
	t.ball(Vector3(0.05, 1.05, 0), Vector3(0.31, 0.10, 0.28), Paint.INK, 11, 5)
	t.ball(Vector3(0.05, 1.15, 0), Vector3.ONE * 0.035, Paint.INK, 6, 4)
	t.part = BODY
	t.tube(Vector3(0.12, 0.62, 0.10), Vector3(0.12, 0.62, 0.95), 0.045, 0.035, Paint.STEEL_DARK, 8)
	t.tube(Vector3(0.12, 0.73, 0.18), Vector3(0.12, 0.73, 0.46), 0.05, 0.06, Paint.STEEL, 8)
	t.box(Vector3(0.12, 0.58, 0.06), Vector3(0.10, 0.16, 0.30), Paint.WOOD, 0.03)


## Yours, hired by mail.
static func _muscle(t: Toy) -> void:
	t.part = FOOT_L
	t.ball(Vector3(-0.27, 0.12, 0.0), Vector3(0.18, 0.13, 0.25), Paint.NAVY, 9, 6)
	t.part = FOOT_R
	t.ball(Vector3(0.27, 0.12, 0.0), Vector3(0.18, 0.13, 0.25), Paint.NAVY, 9, 6)
	t.part = BODY
	t.ball(Vector3(0, 0.82, 0), Vector3(0.60, 0.62, 0.44), Paint.BLUE, 14, 9)
	t.box(Vector3(0, 0.40, 0), Vector3(0.86, 0.14, 0.72), Paint.NAVY, 0.05)
	t.part = HAND_L
	t.ball(Vector3(-0.70, 0.90, -0.10), Vector3(0.24, 0.32, 0.26), Paint.SKIN, 9, 7)
	t.ball(Vector3(-0.66, 0.54, -0.34), Vector3.ONE * 0.19, Paint.SKIN, 9, 7)
	t.part = HAND_R
	t.ball(Vector3(0.70, 0.90, -0.10), Vector3(0.24, 0.32, 0.26), Paint.SKIN, 9, 7)
	t.ball(Vector3(0.66, 0.54, -0.34), Vector3.ONE * 0.19, Paint.SKIN, 9, 7)
	t.part = HEAD
	t.ball(Vector3(0, 1.44, 0), Vector3(0.27, 0.26, 0.26), Paint.SKIN, 11, 7)
	t.dome(Vector3(0, 1.50, 0.02), Vector3(0.29, 0.20, 0.28), Paint.BLUE_DARK, 12, 4)


## What a belt makes everybody wear. One size: heads are the same on both sides.
static func _wear(t: Toy, id: String) -> void:
	t.part = HEAD
	match id:
		"hats":
			t.dome(Vector3(0, 0.90, 0), Vector3(0.315, 0.25, 0.30), Paint.YELLOW, 11, 4)
			t.lathe(PackedVector2Array([Vector2(0.29, 0.885), Vector2(0.37, 0.89), Vector2(0.36, 0.93), Vector2(0.29, 0.95)]), Paint.YELLOW, 11)
			t.box(Vector3(0, 1.12, 0), Vector3(0.09, 0.09, 0.46), Paint.ORANGE, 0.03)
		"party":
			t.tube(Vector3(0, 1.0, 0), Vector3(0.03, 1.48, 0), 0.19, 0.0, Paint.PINK, 9, 0.004)
			t.ink = false
			t.lathe(PackedVector2Array([Vector2(0.155, 1.12), Vector2(0.135, 1.19)]), Paint.YELLOW, 9)
			t.lathe(PackedVector2Array([Vector2(0.095, 1.27), Vector2(0.072, 1.33)]), Paint.WHITE, 9)
			t.ink = true
			t.ball(Vector3(0.03, 1.50, 0), Vector3.ONE * 0.065, Paint.YELLOW, 7, 5)
		"dynamite":
			t.part = BODY
			for x: float in [-0.10, 0.0, 0.10]:
				t.tube(Vector3(x, 0.26, -0.26), Vector3(x, 0.74, -0.26), 0.055, 0.055, Paint.RED if x == 0.0 else Color("e0322c"), 7)
			t.box(Vector3(0, 0.50, -0.27), Vector3(0.34, 0.09, 0.14), Paint.INK, 0.02)
			t.tube(Vector3(0, 0.74, -0.26), Vector3(0.06, 1.0, -0.34), 0.014, 0.014, Paint.KRAFT_LIGHT, 5, 0.0)
			t.ball(Vector3(0.06, 1.03, -0.34), Vector3.ONE * 0.05, Paint.YELLOW, 6, 4)
		"bandage":
			t.lathe(PackedVector2Array([Vector2(0.272, 0.90), Vector2(0.295, 0.93), Vector2(0.285, 1.0), Vector2(0.24, 1.03)]), Paint.WHITE, 11)
			t.ink = false
			for side: float in [-1.0, 1.0]:
				t.ball(Vector3(0.12 + 0.022 * side, 0.985, 0.262), Vector3(0.032, 0.032, 0.02), Paint.RED, 7, 5)
			t.prism(PackedVector2Array([Vector2(-0.05, 0.012), Vector2(0.0, -0.055), Vector2(0.05, 0.012)]), 0.03, Paint.RED, Vector3(0.12, 0.975, 0.262))
			t.ink = true
		"clover":
			t.tube(Vector3(0, 1.04, 0), Vector3(0.02, 1.20, 0), 0.018, 0.018, Paint.GREEN, 5, 0.0)
			for k in 4:
				var a := k * PI * 0.5 + PI * 0.25
				t.ball(Vector3(0.02 + cos(a) * 0.09, 1.28 + sin(a) * 0.09, 0), Vector3(0.085, 0.085, 0.035), Paint.GREEN, 7, 5)
		"dolls":
			t.part = BODY
			t.lathe(PackedVector2Array([Vector2(0.262, 0.36), Vector2(0.272, 0.40), Vector2(0.262, 0.44)]), Paint.YELLOW, 11)
		"gloves":
			t.part = HAND_L
			t.ball(Vector3(-0.30, 0.46, 0.14), Vector3(0.15, 0.16, 0.16), Paint.PURPLE, 8, 6)
			t.part = HAND_R
			t.ball(Vector3(0.30, 0.46, 0.14), Vector3(0.15, 0.16, 0.16), Paint.PURPLE, 8, 6)
		"coffee":
			t.part = HAND_R
			t.lathe(PackedVector2Array([Vector2(0, 0.46), Vector2(0.065, 0.46), Vector2(0.09, 0.66), Vector2(0.095, 0.70), Vector2(0, 0.71)]),
					[Paint.WHITE, Paint.WHITE, Paint.WOOD, Paint.INK], 8, Vector3(0.31, 0.0, 0.16))
