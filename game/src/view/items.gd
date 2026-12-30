class_name Items
## What is in the parcels: one object each, about a metre across, centred on the origin. It floats over its parcel and turns, so every
## side is painted, but the front (+z) is the one for the icon.

const HAS := ["item_coffee", "item_hats", "item_weights", "item_flyers", "item_dynamite", "item_party", "item_empty", "item_sauce",
	"item_fireworks", "item_bandage", "item_gloves", "item_ice", "item_tent", "item_dolls", "item_needles", "item_marksman", "item_magnet",
	"item_muscle", "item_clover", "item_jumbo", "item_offers", "item_rubber", "item_chopper", "item_bricks", "item_goose",
	"item_sticker", "item_mirror", "item_megaphone", "item_ticking", "item_chain"]

const LEATHER := Color("7a4a30")
const GLASS := Color("b9ecf7")
const DUSK := Color("6d4a2a")  ## the inside of a cardboard box
const LINE := Color("14172f")  ## painted outlines, as dark as the real ones

enum { ROUND, FLAT, OPEN }  ## how a rope ends

## Round shapes get this many times as many sides. The icons are drawn with more than the game needs.
static var fine := 1


static func build(t: Toy, name: String) -> void:
	match name.trim_prefix("item_"):
		"coffee": _coffee(t)
		"hats": _hats(t)
		"weights": _weights(t)
		"flyers": _flyers(t)
		"dynamite": _dynamite(t)
		"party": _party(t)
		"empty": _empty(t)
		"sauce": _sauce(t)
		"fireworks": _fireworks(t)
		"bandage": _bandage(t)
		"gloves": _gloves(t)
		"ice": _ice(t)
		"tent": _tent(t)
		"dolls": _dolls(t)
		"needles": _needles(t)
		"marksman": _marksman(t)
		"magnet": _magnet(t)
		"muscle": _muscle(t)
		"clover": _clover(t)
		"jumbo": _jumbo(t)
		"offers": _offers(t)
		"rubber": _rubber(t)
		"chopper": _chopper(t)
		"bricks": _bricks(t)
		"goose": _goose(t)
		"sticker": _sticker(t)
		"mirror": _mirror(t)
		"megaphone": _megaphone(t)
		"ticking": _ticking(t)
		"chain": _chain(t)


static func _coffee(t: Toy) -> void:
	t.push(Vector3(-0.01, -0.11, 0), Vector3(0, 0, -5), Vector3.ONE * 0.92)
	t.lathe(PackedVector2Array([Vector2(0, -0.50), Vector2(0.23, -0.50), Vector2(0.255, -0.47), Vector2(0.345, 0.14)]), Paint.WHITE, 18)
	t.lathe(PackedVector2Array([Vector2(0.27, -0.345), Vector2(0.304, -0.335), Vector2(0.307, -0.315), Vector2(0.354, -0.005), Vector2(0.357, 0.015),
			Vector2(0.33, 0.025)]), [LINE, LINE, Paint.WOOD, LINE, LINE], 18)
	t.gloss = 0.3
	t.lathe(PackedVector2Array([Vector2(0.34, 0.10), Vector2(0.395, 0.12), Vector2(0.395, 0.19), Vector2(0.345, 0.22), Vector2(0.32, 0.31), Vector2(0.27, 0.33),
			Vector2(0.25, 0.29), Vector2(0, 0.29)]), LEATHER, 18)
	t.gloss = 0.0
	for side in 2:
		t.push(Vector3.ZERO, Vector3(0, 180 * side, 0))
		emblem(t, bolt(0.31), Paint.YELLOW, Vector3(0, -0.16, 0.336), Vector3(8, 0, 0), 0.026)
		t.pop()
	rope(t, curve([Vector3(0.0, 0.32, 0.02), Vector3(0.12, 0.42, 0.02), Vector3(0.05, 0.52, 0.02), Vector3(-0.07, 0.60, 0.02), Vector3(0.05, 0.74, 0.02)], 4),
			[0.03, 0.065, 0.07, 0.06, 0.01], Paint.WHITE, 8)
	t.pop()


static func _hats(t: Toy) -> void:
	t.push(Vector3(0, -0.14, -0.03))
	t.gloss = 0.4
	t.dome(Vector3(0, -0.04, 0), Vector3(0.43, 0.47, 0.47), Paint.YELLOW, 20, 6)
	# The brim reaches further out in front.
	t.push(Vector3(0, 0, 0.07), Vector3.ZERO, Vector3(1, 1, 1.16))
	t.lathe(PackedVector2Array([Vector2(0.38, -0.12), Vector2(0.50, -0.14), Vector2(0.545, -0.11), Vector2(0.50, -0.07), Vector2(0.38, 0.01)]), Paint.YELLOW, 22)
	t.pop()
	rope(t, arc(Vector3(0, -0.04, 0), Vector3(0, 0, 0.49), Vector3(0, 0.49, 0), 50, 160, 9), 0.09, Paint.ORANGE, 8)
	for x: float in [-0.23, 0.23]:
		rope(t, arc(Vector3(x, -0.04, 0), Vector3(0, 0, 0.415), Vector3(0, 0.405, 0), 34, 150, 7), 0.045, Paint.YELLOW, 6)
	t.gloss = 0.0
	# This side up.
	slab(t, Toy.round_rect(0.32, 0.29, 0.07, 2), 0.06, Paint.WHITE, 0.018, Vector3(0, 0.13, 0.465), Vector3(-22, 0, 0))
	decal(t, arrow(0.22, 0.22), Paint.INK, Vector3(0, 0.1415, 0.495), Vector3(-22, 0, 0))
	t.pop()


static func _weights(t: Toy) -> void:
	t.push(Vector3.ZERO, Vector3(0, 0, 16))
	t.tube(Vector3(-0.30, 0, 0), Vector3(0.30, 0, 0), 0.07, 0.07, Paint.STEEL, 10, 0.0)
	for s: float in [-1.0, 1.0]:
		t.push(Vector3.ZERO, Vector3(0, 0, -90.0 * s))
		t.gloss = 0.35
		t.lathe(PackedVector2Array([Vector2(0.05, 0.14), Vector2(0.10, 0.14), Vector2(0.12, 0.18), Vector2(0.30, 0.18), Vector2(0.35, 0.215), Vector2(0.35, 0.325),
				Vector2(0.30, 0.36), Vector2(0.23, 0.36), Vector2(0.255, 0.39), Vector2(0.255, 0.475), Vector2(0.215, 0.505), Vector2(0.11, 0.505), Vector2(0.10, 0.55),
				Vector2(0, 0.55)]), [Paint.YELLOW, Paint.YELLOW, Paint.STEEL_DARK, Paint.STEEL_DARK, Paint.STEEL_DARK, Paint.STEEL_DARK, Paint.STEEL_DARK, Paint.STEEL_DARK,
				Paint.STEEL_DARK, Paint.STEEL_DARK, Paint.STEEL_DARK, Paint.YELLOW, Paint.YELLOW], 18)
		t.pop()
	t.gloss = 0.0
	t.pop()


static func _flyers(t: Toy) -> void:
	t.push(Vector3.ZERO, Vector3(0, 0, -7))
	t.tube(Vector3(0, -0.56, 0), Vector3(0, 0.0, 0), 0.055, 0.055, Paint.WOOD, 8)
	slab(t, Toy.round_rect(1.08, 0.78, 0.14, 4), 0.13, Paint.GREEN, 0.03, Vector3(0, 0.16, 0))
	for side in 2:
		t.push(Vector3(0, 0.16, 0.0665 if side == 0 else -0.0665), Vector3(0, 180 * side, 0))
		decal(t, Toy.round_rect(0.94, 0.64, 0.09, 4), Paint.WHITE)
		# Someone, and one more.
		decal(t, disc(0.115, 0.0, 14), Paint.NAVY, Vector3(-0.22, 0.13, 0.003))
		decal(t, PackedVector2Array([Vector2(-0.20, -0.22), Vector2(0.20, -0.22), Vector2(0.19, -0.07), Vector2(0.13, 0.01), Vector2(0, 0.04), Vector2(-0.13, 0.01),
				Vector2(-0.19, -0.07)]), Paint.NAVY, Vector3(-0.22, -0.04, 0.003))
		decal(t, plus(0.38, 0.38), Paint.GREEN, Vector3(0.24, 0.0, 0.003))
		t.pop()
	t.pop()


static func _dynamite(t: Toy) -> void:
	t.push(Vector3(-0.01, -0.13, 0), Vector3(0, 0, 9), Vector3.ONE * 0.94)
	t.gloss = 0.25
	for k in 3:
		var x := (k - 1) * 0.225
		var z := 0.07 if k == 1 else -0.05
		var y := 0.04 if k == 1 else 0.0
		t.tube(Vector3(x, y - 0.42, z), Vector3(x, y + 0.36, z), 0.135, 0.135, Paint.RED, 13, 0.03)
		decal(t, disc(0.092, 0.0, 11), Paint.CREAM, Vector3(x, y + 0.363, z), Vector3(-90, 0, 0))
	t.gloss = 0.0
	slab(t, PackedVector2Array([Vector2(-0.39, 0.02), Vector2(-0.34, 0.17), Vector2(-0.20, 0.24), Vector2(0.20, 0.24), Vector2(0.34, 0.17), Vector2(0.39, 0.02),
			Vector2(0.37, -0.13), Vector2(0.25, -0.225), Vector2(-0.25, -0.225), Vector2(-0.37, -0.13)]), 0.17, Paint.INK, 0.03, Vector3(0, -0.05, 0), Vector3(90, 0, 0))
	rope(t, curve([Vector3(0, 0.38, 0.07), Vector3(0.0, 0.52, 0.07), Vector3(0.13, 0.57, 0.06), Vector3(0.24, 0.50, 0.05)], 3), 0.030, Paint.KRAFT_LIGHT, 6, OPEN)
	spark(t, Vector3(0.29, 0.49, 0.05), 0.25)
	t.pop()


static func _party(t: Toy) -> void:
	t.push(Vector3(0.03, 0.0, 0), Vector3(0, 0, -13))
	var top := 0.40
	t.lathe(PackedVector2Array([Vector2(0.37, -0.42), Vector2(0.03, top)]), Paint.PINK, 20)
	slab(t, scallop(11, 0.44, 0.35, 3), 0.10, Paint.YELLOW, 0.03, Vector3(0, -0.42, 0), Vector3(90, 0, 0))
	# Dots, leaning with the cone.
	for row in 3:
		var y: float = [-0.24, -0.02, 0.17][row]
		var r := 0.37 - 0.34 * (y + 0.42) / (top + 0.42)
		var n: int = [6, 5, 3][row]
		for k in n:
			var a := TAU * (k + row * 0.5) / n + 0.25
			decal(t, disc([0.075, 0.062, 0.05][row], 0.0, 10), [Paint.WHITE, Paint.YELLOW, Paint.WHITE][row], Vector3(sin(a) * (r + 0.006), y, cos(a) * (r + 0.006)),
					Vector3(-22, rad_to_deg(a), 0))
	t.ball(Vector3(0, top + 0.05, 0), Vector3.ONE * 0.125, Paint.YELLOW, 12, 8)
	t.pop()
	var bits := [[Vector3(-0.42, 0.30, 0.05), Paint.TEAL, 20.0], [Vector3(-0.30, 0.02, -0.16), Paint.PURPLE, -35.0], [Vector3(0.47, 0.06, 0.10), Paint.GREEN, 40.0],
			[Vector3(0.42, 0.44, -0.06), Paint.ORANGE, 12.0]]
	for b: Array in bits:
		block(t, b[0], Vector3(0.13, 0.085, 0.05), b[1], 0.018, Vector3(20, 25, b[2]))


static func _empty(t: Toy) -> void:
	t.push(Vector3(0, -0.04, 0), Vector3.ZERO, Vector3.ONE * 0.88)
	t.push(Vector3(0, -0.34, 0.02), Vector3(14, 0, 0))
	var w := 0.82
	var h := 0.42
	var d := 0.62
	block(t, Vector3(0, -h * 0.5 + 0.02, 0), Vector3(w, 0.05, d), DUSK, 0.015)
	for s: float in [-1.0, 1.0]:
		block(t, Vector3(0, 0, s * (d * 0.5 - 0.02)), Vector3(w, h, 0.045), Paint.KRAFT, 0.016)
		block(t, Vector3(s * (w * 0.5 - 0.02), 0, 0), Vector3(0.045, h, d), Paint.KRAFT, 0.016)
		# The inside is darker.
		decal(t, rect(w - 0.10, h - 0.02), DUSK, Vector3(0, 0, -s * (d * 0.5 - 0.048)), Vector3(0, 0.0 if s > 0.0 else 180.0, 0))
		decal(t, rect(d - 0.10, h - 0.02), DUSK, Vector3(-s * (w * 0.5 - 0.048), 0, 0), Vector3(0, 90.0 * s, 0))
		# Flaps.
		t.push(Vector3(s * w * 0.5, h * 0.5, 0), Vector3(0, 0, s * 24.0))
		block(t, Vector3(s * 0.14, 0, 0), Vector3(0.29, 0.04, d - 0.03), Paint.KRAFT_LIGHT, 0.014)
		t.pop()
	t.push(Vector3(0, h * 0.5, d * 0.5), Vector3(58, 0, 0))
	block(t, Vector3(0, 0, 0.13), Vector3(w - 0.03, 0.04, 0.27), Paint.KRAFT_LIGHT, 0.014)
	t.pop()
	t.push(Vector3(0, h * 0.5, -d * 0.5), Vector3(20, 0, 0))
	block(t, Vector3(0, 0, -0.13), Vector3(w - 0.03, 0.04, 0.27), Paint.KRAFT, 0.014)
	t.pop()
	t.pop()
	# The only thing in it was a moth.
	t.push(Vector3(0.12, 0.44, 0.0), Vector3(16, -10, -20), Vector3.ONE * 1.35)
	t.ball(Vector3(0, 0, 0.012), Vector3(0.036, 0.12, 0.036), LEATHER, 8, 6)
	for s: float in [-1.0, 1.0]:
		t.push(Vector3.ZERO, Vector3(0, -24.0 * s, 0))
		slab(t, PackedVector2Array([Vector2(0.02 * s, -0.02), Vector2(0.08 * s, -0.10), Vector2(0.20 * s, -0.09), Vector2(0.21 * s, 0.0), Vector2(0.27 * s, 0.10),
				Vector2(0.24 * s, 0.17), Vector2(0.12 * s, 0.14), Vector2(0.02 * s, 0.06)]), 0.035, Paint.CREAM, 0.012)
		decal(t, disc(0.040, 0.0, 8), Paint.WOOD, Vector3(0.17 * s, 0.065, 0.02))
		t.pop()
	t.pop()
	t.pop()


static func _sauce(t: Toy) -> void:
	t.push(Vector3(-0.03, 0, 0), Vector3(0, 0, -8))
	t.gloss = 0.4
	t.lathe(PackedVector2Array([Vector2(0, -0.54), Vector2(0.22, -0.54), Vector2(0.26, -0.50), Vector2(0.262, -0.42), Vector2(0.264, -0.40), Vector2(0.264, 0.0),
			Vector2(0.262, 0.02), Vector2(0.245, 0.08), Vector2(0.19, 0.16), Vector2(0.11, 0.22), Vector2(0.10, 0.32)]),
			[Paint.RED, Paint.RED, Paint.RED, LINE, Paint.WHITE, LINE, Paint.RED, Paint.RED, Paint.RED, Paint.RED], 18)
	t.lathe(PackedVector2Array([Vector2(0.10, 0.27), Vector2(0.135, 0.29), Vector2(0.135, 0.40), Vector2(0.11, 0.42), Vector2(0.055, 0.44), Vector2(0.04, 0.54),
			Vector2(0, 0.55)]), Paint.GREEN, 14)
	t.gloss = 0.0
	for side in 2:
		t.push(Vector3(0, -0.20, 0), Vector3(0, 180 * side, 0))
		emblem(t, flame(0.36), Paint.ORANGE, Vector3(0, 0, 0.264), Vector3.ZERO, 0.026)
		decal(t, shifted(flame(0.20), Vector2(0.005, -0.05)), Paint.YELLOW, Vector3(0, 0, 0.290), Vector3.ZERO, true)
		t.pop()
	t.pop()
	# One chilli, leaning on it.
	t.gloss = 0.4
	rope(t, curve([Vector3(0.36, -0.10, 0.10), Vector3(0.40, -0.24, 0.13), Vector3(0.34, -0.40, 0.18), Vector3(0.16, -0.50, 0.24)], 4), [0.075, 0.10, 0.075, 0.012],
			Color("e0322c"), 8)
	t.gloss = 0.0
	rope(t, PackedVector3Array([Vector3(0.355, -0.10, 0.10), Vector3(0.345, -0.05, 0.095), Vector3(0.37, 0.04, 0.09)]), [0.075, 0.035, 0.022], Paint.GREEN, 7)


static func _fireworks(t: Toy) -> void:
	t.push(Vector3(0.06, 0.03, 0), Vector3(0, 0, -33))
	block(t, Vector3(0, -0.40, 0), Vector3(0.085, 0.52, 0.085), Paint.WOOD, 0.02)
	t.gloss = 0.3
	t.lathe(PackedVector2Array([Vector2(0, -0.26), Vector2(0.19, -0.26), Vector2(0.22, -0.235), Vector2(0.22, -0.17), Vector2(0.22, -0.145), Vector2(0.22, 0.18),
			Vector2(0, 0.18)]), [Paint.YELLOW, Paint.YELLOW, Paint.YELLOW, LINE, Paint.TEAL, Paint.TEAL], 18)
	t.lathe(PackedVector2Array([Vector2(0, 0.16), Vector2(0.28, 0.16), Vector2(0.30, 0.19), Vector2(0.0, 0.60)]), Paint.PINK, 18)
	t.gloss = 0.0
	for side in 2:
		t.push(Vector3.ZERO, Vector3(0, 180 * side, 0))
		emblem(t, Toy.star(5, 0.15, 0.070), Paint.WHITE, Vector3(0, 0.01, 0.222), Vector3.ZERO, 0.026)
		t.pop()
	rope(t, curve([Vector3(-0.10, -0.25, 0.05), Vector3(-0.13, -0.34, 0.06), Vector3(-0.21, -0.37, 0.06)], 3), 0.030, Paint.KRAFT_LIGHT, 6, OPEN)
	spark(t, Vector3(-0.27, -0.39, 0.06), 0.21)
	t.pop()
	# How it ends.
	slab(t, Toy.star(5, 0.19, 0.088), 0.10, Paint.YELLOW, 0.028, Vector3(-0.32, 0.27, 0.0), Vector3(0, 12, 14))


static func _bandage(t: Toy) -> void:
	var skin := Color("f3b184")
	var hole := Color("c07f56")
	for k in 2:
		t.push(Vector3(0, 0, -0.06 + 0.12 * k), Vector3(0, 0, -45.0 + 90.0 * k))
		slab(t, Toy.round_rect(1.22, 0.37, 0.18, 5), 0.13, skin, 0.04)
		var side := 1.0 if k == 1 else -1.0
		t.push(Vector3(0, 0, 0.0665 * side), Vector3(0, 0.0 if k == 1 else 180.0, 0))
		decal(t, Toy.round_rect(0.41, 0.33, 0.07, 2), hole)
		decal(t, Toy.round_rect(0.37, 0.29, 0.05, 2), Color("ffe3c6"), Vector3(0, 0, 0.003))
		t.push(Vector3(0, 0, 0.006), Vector3(0, 0, -45.0 * side))
		decal(t, heart(0.21, 14), Paint.RED, Vector3(0, -0.11, 0))
		t.pop()
		t.pop()
		for face: float in [0.0, 180.0]:
			t.push(Vector3.ZERO, Vector3(0, face, 0))
			for x: float in [-0.46, -0.31, 0.31, 0.46]:
				for y: float in [-0.075, 0.075]:
					decal(t, disc(0.030, 0.0, 7), hole, Vector3(x, y, 0.0665))
			t.pop()
		t.pop()


static func _gloves(t: Toy) -> void:
	t.push(Vector3(0.02, 0.0, 0), Vector3(0, 0, 10))
	var dark := Color("6a3fd0")
	t.lathe(PackedVector2Array([Vector2(0, -0.54), Vector2(0.225, -0.54), Vector2(0.255, -0.51), Vector2(0.235, -0.24), Vector2(0.20, -0.18)]), Paint.WHITE, 16)
	t.lathe(PackedVector2Array([Vector2(0.245, -0.44), Vector2(0.268, -0.43), Vector2(0.260, -0.34), Vector2(0.235, -0.33)]), Paint.YELLOW, 16)
	t.gloss = 0.7
	t.ball(Vector3(0.03, 0.12, 0.0), Vector3(0.385, 0.40, 0.30), Paint.PURPLE, 18, 12)
	# The knuckles roll over the front.
	t.ball(Vector3(0.05, 0.26, 0.13), Vector3(0.335, 0.26, 0.25), Paint.PURPLE, 16, 10)
	rope(t, curve([Vector3(-0.20, -0.14, 0.13), Vector3(-0.33, 0.02, 0.18), Vector3(-0.30, 0.19, 0.22)], 4), [0.12, 0.135, 0.105], Paint.PURPLE, 10)
	t.gloss = 0.0
	# The seam under the knuckles.
	t.ink = false
	rope(t, curve([Vector3(-0.17, 0.06, 0.295), Vector3(0.06, 0.0, 0.325), Vector3(0.30, 0.07, 0.235)], 4), 0.018, dark, 5)
	t.ink = true
	t.pop()


static func _ice(t: Toy) -> void:
	var cold := Color("5fd6ee")
	var deep := Color("2ea9cf")
	t.push(Vector3(0, 0, 0), Vector3(0, 0, -11))
	slab(t, Toy.round_rect(0.15, 0.46, 0.07, 3), 0.10, Paint.TAPE, 0.03, Vector3(0, -0.36, 0))
	var body := PackedVector2Array([Vector2(-0.31, -0.13), Vector2(-0.26, -0.20), Vector2(0.26, -0.20), Vector2(0.31, -0.13)])
	for k in 13:
		var a := PI * k / 12.0
		body.append(Vector2(cos(a) * 0.31, 0.25 + sin(a) * 0.31))
	# Someone had a bite.
	for b: Array in [[Vector2(0.30, 0.50), 0.13], [Vector2(0.33, 0.33), 0.12], [Vector2(0.14, 0.58), 0.10]]:
		body = Geometry2D.clip_polygons(body, shifted(disc(b[1], 0.0, 14), b[0]))[0]
	t.gloss = 0.5
	slab(t, body, 0.26, [cold, cold], 0.075)
	t.gloss = 0.0
	for side in 2:
		t.push(Vector3.ZERO, Vector3(0, 180 * side, 0))
		var s := 1.0 if side == 0 else -1.0
		for x: float in [-0.105, 0.105]:
			var top := 0.40 if x * s < 0.0 else 0.24
			decal(t, Toy.round_rect(0.07, top + 0.08, 0.034, 3), deep, Vector3(x, (top - 0.08) * 0.5, 0.1315))
		decal(t, Toy.round_rect(0.05, 0.20, 0.024, 3), Paint.WHITE, Vector3(-0.205 * s, 0.24, 0.1315), Vector3.ZERO, true)
		t.pop()
	# It drips.
	t.gloss = 0.5
	rope(t, PackedVector3Array([Vector3(0.17, -0.17, 0.02), Vector3(0.17, -0.25, 0.02), Vector3(0.17, -0.31, 0.02)]), [0.045, 0.04, 0.055], cold, 7)
	t.gloss = 0.0
	t.pop()


static func _tent(t: Toy) -> void:
	var cloth := Color("2f9e8f")
	var lining := Color("8fdcc9")
	t.push(Vector3(0, -0.04, 0), Vector3.ZERO, Vector3.ONE * 0.95)
	# Two walls that lean on each other.
	for s: float in [-1.0, 1.0]:
		t.push(Vector3(0.27 * s, -0.02, 0), Vector3(0, 0, 34.0 * s))
		block(t, Vector3.ZERO, Vector3(0.075, 0.98, 0.92), cloth, 0.03)
		block(t, Vector3(0, -0.42, 0), Vector3(0.115, 0.13, 0.96), Paint.YELLOW, 0.03)
		emblem(t, Toy.star(5, 0.21, 0.095), Paint.YELLOW, Vector3(0.0375 * s, 0.03, 0), Vector3(0, 90 * s, 0))
		t.pop()
	t.tube(Vector3(0, 0.375, -0.49), Vector3(0, 0.375, 0.49), 0.075, 0.075, cloth, 10, 0.03)
	for side in 2:
		t.push(Vector3.ZERO, Vector3(0, 180 * side, 0))
		# It is dark in there, but nobody is alone.
		slab(t, PackedVector2Array([Vector2(-0.52, -0.40), Vector2(0.52, -0.40), Vector2(0, 0.38)]), 0.05, LINE, 0.01, Vector3(0, 0, 0.36))
		for eyes: Vector2 in [Vector2(0.0, 0.0), Vector2(-0.145, -0.225), Vector2(0.155, -0.255)]:
			for x: float in [-0.066, 0.066]:
				var at := Vector3(eyes.x + x, eyes.y, 0.387)
				decal(t, disc(0.058, 0.074, 12), Paint.WHITE, at, Vector3.ZERO, true)
				decal(t, disc(0.027, 0.038, 10), LINE, at + Vector3(0.012, -0.010, 0.002))
		# The door, thrown open.
		for s: float in [-1.0, 1.0]:
			slab(t, PackedVector2Array([Vector2(0.0, 0.36), Vector2(0.55 * s, -0.41), Vector2(0.42 * s, -0.41), Vector2(0.34 * s, -0.17), Vector2(0.10 * s, 0.15)]), 0.05,
					lining, 0.016, Vector3(0, 0, 0.415), Vector3.ZERO)
		t.pop()
	t.tube(Vector3(0, 0.40, 0.0), Vector3(0, 0.78, 0.0), 0.028, 0.028, Paint.WOOD, 8)
	slab(t, PackedVector2Array([Vector2(0.02, 0.0), Vector2(0.33, -0.10), Vector2(0.02, -0.21)]), 0.045, Paint.ORANGE, 0.014, Vector3(0, 0.76, 0.0), Vector3(0, 18, 0))
	t.pop()


## Origin at the feet, one metre high.
static func doll(t: Toy, coat: Color, scarf: Color, trim: Color, segs := 16) -> void:
	t.gloss = 0.35
	t.lathe(PackedVector2Array([Vector2(0, 0), Vector2(0.27, 0), Vector2(0.325, 0.05), Vector2(0.36, 0.16), Vector2(0.37, 0.27), Vector2(0.335, 0.42), Vector2(0.27, 0.54),
			Vector2(0.245, 0.59), Vector2(0.27, 0.67), Vector2(0.285, 0.76), Vector2(0.255, 0.87), Vector2(0.165, 0.96), Vector2(0, 1.0)]),
			[trim, trim, trim, coat, coat, coat, scarf, scarf, scarf, scarf, scarf, scarf], segs)
	t.gloss = 0.0
	t.ball(Vector3(0, 0.745, 0.11), Vector3(0.215, 0.185, 0.195), Paint.CREAM, segs - 3, 8)
	t.ink = false
	for s: float in [-1.0, 1.0]:
		# Hair, parted in the middle.
		t.push(Vector3(0.095 * s, 0.855, 0.205), Vector3(0, 24.0 * s, -36.0 * s))
		t.ball(Vector3.ZERO, Vector3(0.130, 0.062, 0.075), LEATHER, 8, 4)
		t.pop()
		decal(t, disc(0.030, 0.045, 9), Paint.INK, Vector3(0.082 * s, 0.745, 0.298), Vector3(0, 24.0 * s, 0))
		decal(t, disc(0.042, 0.030, 8), Paint.PINK, Vector3(0.137 * s, 0.680, 0.262), Vector3(18, 42.0 * s, 0))
	decal(t, disc(0.036, 0.020, 8), Paint.RED, Vector3(0, 0.660, 0.290), Vector3(26, 0, 0))
	# The apron and its flower.
	t.ball(Vector3(0, 0.27, 0.115), Vector3(0.250, 0.225, 0.275), Paint.CREAM, segs - 4, 7)
	t.ink = true
	for k in 5:
		var a := TAU * k / 5.0 + PI * 0.5
		decal(t, disc(0.075, 0.0, 8), trim, Vector3(cos(a) * 0.092, 0.275 + sin(a) * 0.092, 0.396 - 0.006 * absf(cos(a))), Vector3(-10.0 * sin(a), 14.0 * cos(a), 0))
	decal(t, disc(0.055, 0.0, 8), coat, Vector3(0, 0.275, 0.412))


static func _dolls(t: Toy) -> void:
	t.push(Vector3(-0.13, -0.55, -0.06), Vector3(0, 8, 0), Vector3.ONE * 1.10)
	doll(t, Paint.ORANGE, Paint.YELLOW, Paint.PINK)
	t.pop()
	t.push(Vector3(0.33, -0.55, 0.20), Vector3(0, 4, 0), Vector3.ONE * 0.58)
	doll(t, Paint.TEAL, Paint.YELLOW, Paint.PINK, 12)
	t.pop()


static func _needles(t: Toy) -> void:
	var wool := Color("ee66a6")
	var dark := Color("bd3f80")
	var c := Vector3(-0.02, -0.12, 0)
	var r := 0.38
	for s: float in [-1.0, 1.0]:
		var top := c + Vector3(0.46 * s, 0.62, -0.05 * s)
		t.tube(c + Vector3(-0.36 * s, -0.46, 0.05 * s), top, 0.012, 0.045, Paint.WOOD, 7, 0.0)
		t.ball(top, Vector3.ONE * 0.09, Paint.TEAL, 9, 6)
	t.ball(c, Vector3.ONE * r, wool, 16, 9)
	# Wound one way, and then a few times across.
	t.push(c, Vector3(24, 0, 22))
	t.ink = false
	for y: float in [-0.27, -0.16, -0.05, 0.06, 0.17, 0.28]:
		t.torus(Vector3(0, y, 0), sqrt(r * r - y * y), 0.017, dark, 0, 360, 14, 4)
	t.ink = true
	t.pop()
	t.push(c, Vector3(-28, 0, -62))
	var band := PackedVector2Array([Vector2(r - 0.05, -0.17)])
	for y: float in [-0.165, -0.055, 0.055, 0.165]:
		band.append(Vector2(sqrt((r + 0.03) * (r + 0.03) - y * y), y))
	band.append(Vector2(r - 0.05, 0.17))
	t.lathe(band, wool, 18)
	t.ink = false
	for y: float in [-0.055, 0.055]:
		t.torus(Vector3(0, y, 0), sqrt((r + 0.03) * (r + 0.03) - y * y), 0.015, dark, 0, 360, 18, 4)
	t.ink = true
	t.pop()
	rope(t, curve([Vector3(0.20, -0.42, 0.12), Vector3(0.36, -0.51, 0.16), Vector3(0.50, -0.43, 0.10), Vector3(0.44, -0.33, 0.02)], 3), 0.038, wool, 6)


static func _marksman(t: Toy) -> void:
	t.push(Vector3(0, -0.10, -0.04))
	t.push(Vector3.ZERO, Vector3(90, 0, 0))
	t.gloss = 0.35
	t.lathe(PackedVector2Array([Vector2(0, -0.50), Vector2(0.20, -0.50), Vector2(0.225, -0.47), Vector2(0.225, -0.34), Vector2(0.16, -0.26), Vector2(0.16, -0.04),
			Vector2(0.38, 0.22), Vector2(0.41, 0.26), Vector2(0.41, 0.42), Vector2(0.39, 0.45), Vector2(0.35, 0.45), Vector2(0.345, 0.38), Vector2(0, 0.38)]),
			[Paint.INK, Paint.STEEL_DARK, Paint.YELLOW, Paint.STEEL_DARK, Paint.STEEL_DARK, Paint.STEEL_DARK, Paint.STEEL_DARK, Paint.STEEL_DARK, Paint.STEEL_DARK,
			Paint.STEEL_DARK, LINE, GLASS], 20)
	t.gloss = 0.0
	t.pop()
	# What it looks at.
	decal(t, PackedVector2Array([Vector2(-0.26, 0.05), Vector2(-0.17, 0.05), Vector2(0.0, 0.26), Vector2(-0.07, 0.29)]), Paint.WHITE, Vector3(0, 0, 0.385), Vector3.ZERO,
			true)
	for k in 4:
		decal(t, shifted(rect(0.046, 0.25), Vector2(0, 0.215).rotated(PI * 0.5 * k), 90.0 * k), LINE, Vector3(0, 0, 0.387))
		for d: float in [0.17, 0.26]:
			decal(t, shifted(rect(0.13, 0.034), Vector2(0, d).rotated(PI * 0.5 * k), 90.0 * k), LINE, Vector3(0, 0, 0.387))
	decal(t, disc(0.058, 0.0, 12), Paint.RED, Vector3(0, 0, 0.389), Vector3.ZERO, true)
	# The beret makes it a person.
	t.push(Vector3(0.03, 0.42, 0.18), Vector3(6, 0, -15))
	t.ball(Vector3(0.02, 0.06, 0), Vector3(0.40, 0.135, 0.34), Paint.GREEN, 16, 8)
	rope(t, PackedVector3Array([Vector3(0.0, 0.17, 0), Vector3(-0.03, 0.27, 0)]), [0.05, 0.045], Paint.GREEN, 7)
	t.lathe(PackedVector2Array([Vector2(0.27, -0.07), Vector2(0.31, -0.06), Vector2(0.31, 0.0), Vector2(0.27, 0.02)]), LEATHER, 16)
	t.pop()
	t.pop()


static func _magnet(t: Toy) -> void:
	t.push(Vector3(-0.04, -0.06, 0), Vector3(0, 0, -28))
	horseshoe(t)
	t.pop()
	# Something it could not resist.
	t.push(Vector3(0.24, 0.42, 0.02), Vector3(0, 24, -20))
	coin(t, 0.17)
	t.pop()


## A coin standing upright, facing z.
static func coin(t: Toy, r: float) -> void:
	t.gloss = 0.5
	slab(t, disc(r, 0.0, 18), r * 0.42, Paint.GOLD, r * 0.12)
	t.gloss = 0.0
	for side in 2:
		t.push(Vector3.ZERO, Vector3(0, 180 * side, 0))
		decal(t, disc(r * 0.72, 0.0, 16), Color("e8921a"), Vector3(0, 0, r * 0.215))
		decal(t, Toy.star(5, r * 0.60, r * 0.28), Color("ffe07a"), Vector3(0, 0, r * 0.225), Vector3.ZERO, true)
		t.pop()


static func _muscle(t: Toy) -> void:
	t.push(Vector3(-0.02, 0.02, 0))
	# Upper arm, forearm, and the part between them that people come to see.
	rope(t, curve([Vector3(0.34, -0.36, 0), Vector3(0.05, -0.38, 0.02), Vector3(-0.27, -0.36, 0.02)], 2), [0.21, 0.20, 0.17], Paint.SKIN, 11)
	t.ball(Vector3(0.07, -0.17, 0.03), Vector3(0.255, 0.235, 0.20), Paint.SKIN, 15, 9)
	rope(t, curve([Vector3(-0.29, -0.38, 0.02), Vector3(-0.34, -0.10, 0.03), Vector3(-0.21, 0.20, 0.03)], 3), [0.165, 0.175, 0.12], Paint.SKIN, 11)
	# The fist.
	t.ball(Vector3(-0.13, 0.34, 0.03), Vector3(0.20, 0.185, 0.175), Paint.SKIN, 12, 8)
	for k in 4:
		rope(t, PackedVector3Array([Vector3(-0.02, 0.45 - k * 0.075, 0.13 - k * 0.012), Vector3(0.055, 0.44 - k * 0.075, 0.05)]), 0.052, Paint.SKIN, 6)
	rope(t, PackedVector3Array([Vector3(-0.17, 0.31, 0.19), Vector3(-0.03, 0.35, 0.21)]), 0.05, Paint.SKIN, 6)
	# A sleeve that gave up.
	t.push(Vector3(0.36, -0.35, 0), Vector3(0, 0, 90))
	t.lathe(PackedVector2Array([Vector2(0, -0.14), Vector2(0.21, -0.14), Vector2(0.25, -0.10), Vector2(0.265, 0.05), Vector2(0.23, 0.07)]), Paint.YELLOW, 14)
	t.pop()
	for side in 2:
		emblem(t, heart(0.19, 14), Paint.RED, Vector3(0.10, -0.27, 0.222 if side == 0 else -0.162), Vector3(0, 180 * side, 0), 0.0, 0.012)
	t.pop()


static func _clover(t: Toy) -> void:
	var dark := Color("23914f")
	t.push(Vector3(0, 0.06, 0), Vector3(0, 0, 8))
	rope(t, curve([Vector3(0, -0.02, -0.02), Vector3(0.05, -0.28, -0.03), Vector3(0.0, -0.46, 0.0), Vector3(-0.09, -0.60, 0.02)], 4), [0.045, 0.04, 0.055], dark, 7)
	t.gloss = 0.25
	for k in 4:
		t.push(Vector3.ZERO, Vector3(0, 0, 45.0 + 90.0 * k))
		t.push(Vector3.ZERO, Vector3(9.0, 13.0 if k % 2 == 0 else -13.0, 0))
		slab(t, heart(0.53, 18), 0.15, Paint.GREEN, 0.055, Vector3(0, 0.0, 0))
		for side in 2:
			decal(t, PackedVector2Array([Vector2(-0.026, 0.04), Vector2(0.026, 0.04), Vector2(0.008, 0.29), Vector2(-0.008, 0.29)]), Color("7fdc9b"),
					Vector3(0, 0, 0.077 * (1.0 if side == 0 else -1.0)), Vector3(0, 180 * side, 0))
		t.pop()
		t.pop()
	t.gloss = 0.0
	t.pop()


static func _jumbo(t: Toy) -> void:
	t.push(Vector3(-0.02, -0.05, 0), Vector3(0, 0, -4), Vector3.ONE * 0.93)
	t.gloss = 0.25
	t.lathe(PackedVector2Array([Vector2(0, -0.54), Vector2(0.25, -0.54), Vector2(0.28, -0.51), Vector2(0.285, -0.46), Vector2(0.287, -0.44), Vector2(0.363, 0.085),
			Vector2(0.366, 0.105), Vector2(0.375, 0.16)]), [Paint.WHITE, Paint.WHITE, Paint.WHITE, LINE, Paint.ORANGE, LINE, Paint.WHITE], 20)
	t.lathe(PackedVector2Array([Vector2(0.36, 0.14), Vector2(0.43, 0.15), Vector2(0.43, 0.22), Vector2(0.38, 0.24), Vector2(0.36, 0.30), Vector2(0.33, 0.32),
			Vector2(0, 0.32)]), GLASS, 20)
	t.gloss = 0.0
	rope(t, PackedVector3Array([Vector3(0.05, 0.30, 0), Vector3(0.06, 0.42, 0), Vector3(0.07, 0.54, 0), Vector3(0.17, 0.60, 0.01), Vector3(0.29, 0.645, 0.02)]), 0.055,
			[Paint.PINK, Paint.WHITE, Paint.PINK, Paint.WHITE], 8, FLAT)
	# As big as it gets.
	var x := Geometry2D.merge_polygons(shifted(rect(0.10, 0.37), Vector2.ZERO, 32), shifted(rect(0.10, 0.37), Vector2.ZERO, -32))[0]
	var l := PackedVector2Array([Vector2(-0.10, 0.17), Vector2(-0.10, -0.17), Vector2(0.11, -0.17), Vector2(0.11, -0.07), Vector2(0.005, -0.07), Vector2(0.005, 0.17)])
	for side in 2:
		t.push(Vector3(0, -0.18, 0), Vector3(0, 180 * side, 0))
		emblem(t, x, Paint.WHITE, Vector3(-0.140, 0, 0.302), Vector3(8, -24, 0), 0.028, 0.03, 0.09)
		emblem(t, l, Paint.WHITE, Vector3(0.140, 0, 0.302), Vector3(8, 24, 0), 0.028, 0.03, 0.09)
		t.pop()
	t.pop()


static func _offers(t: Toy) -> void:
	t.push(Vector3(-0.04, 0.0, 0), Vector3(0, 0, 7))
	slab(t, rect(0.74, 0.92), 0.05, Paint.PAPER, 0.012)
	for y: float in [-0.46, 0.46]:
		t.tube(Vector3(-0.41, y, 0.05 * signf(y)), Vector3(0.41, y, 0.05 * signf(y)), 0.075, 0.075, Paint.TAPE, 10, 0.02)
	for side in 2:
		t.push(Vector3.ZERO, Vector3(0, 180 * side, 0))
		decal(t, rect(0.42, 0.075), Paint.NAVY, Vector3(-0.06, 0.29, 0.027))
		for k in 3:
			decal(t, rect([0.56, 0.56, 0.36][k], 0.045), Paint.STEEL, Vector3([0.0, 0.0, -0.10][k], 0.155 - k * 0.105, 0.027))
		t.pop()
	# The seal, with two ribbons.
	for s: float in [-1.0, 1.0]:
		slab(t, PackedVector2Array([Vector2(-0.055, 0), Vector2(0.055, 0), Vector2(0.055, -0.25), Vector2(0, -0.19), Vector2(-0.055, -0.25)]), 0.03, Paint.RED_DARK, 0.008,
				Vector3(-0.17 + 0.05 * s, -0.27, 0.045), Vector3(0, 0, 17 * s))
	slab(t, scallop(9, 0.165, 0.14, 3), 0.08, Paint.RED, 0.025, Vector3(-0.17, -0.23, 0.07))
	decal(t, Toy.star(5, 0.085, 0.04), Paint.RED_LIGHT, Vector3(-0.17, -0.23, 0.112))
	t.pop()
	# Sign here.
	t.push(Vector3(0.10, -0.30, 0.13), Vector3(0, 0, -38))
	t.gloss = 0.4
	t.lathe(PackedVector2Array([Vector2(0.012, -0.02), Vector2(0.045, 0.12), Vector2(0.065, 0.12), Vector2(0.075, 0.20), Vector2(0.075, 0.42), Vector2(0.09, 0.42),
			Vector2(0.09, 0.48), Vector2(0.075, 0.48), Vector2(0.065, 0.72), Vector2(0, 0.74)]), [Paint.YELLOW, Paint.NAVY, Paint.NAVY, Paint.NAVY, Paint.YELLOW,
			Paint.YELLOW, Paint.YELLOW, Paint.NAVY, Paint.NAVY], 12)
	t.gloss = 0.0
	t.pop()


static func _rubber(t: Toy) -> void:
	t.push(Vector3(0, 0.09, 0), Vector3.ZERO, Vector3(1.06, 0.93, 1.06))
	t.push(Vector3.ZERO, Vector3(18, 0, 38))
	t.gloss = 0.8
	var p := PackedVector2Array()
	for k in 13:
		var a := PI * (1.0 - k / 12.0)
		p.append(Vector2(sin(a), cos(a)) * 0.42)
	t.lathe(p, [Paint.PINK, Paint.PINK, Paint.PINK, Paint.YELLOW, Paint.YELLOW, Paint.TEAL, Paint.TEAL, Paint.YELLOW, Paint.YELLOW, Paint.PINK, Paint.PINK, Paint.PINK], 22)
	t.gloss = 0.0
	t.pop()
	t.pop()
	# Where it just hit the ground.
	t.push(Vector3(0, -0.44, 0), Vector3.ZERO, Vector3(1, 0.8, 1))
	t.torus(Vector3.ZERO, 0.30, 0.035, Paint.WHITE, 0, 360, 18, 5)
	t.pop()
	for k in 4:
		rope(t, arc(Vector3(0, -0.47, 0), Vector3(0.50, 0, 0), Vector3(0, 0, 0.50), 90 * k + 18, 90 * k + 72, 5), [0.02, 0.036, 0.02], Paint.WHITE, 5)


static func _chopper(t: Toy) -> void:
	var hull := Color("7e93bd")
	var dark := Color("4f628c")
	t.push(Vector3(0, -0.02, 0.12))
	t.gloss = 0.4
	t.ball(Vector3(0, -0.06, 0.05), Vector3(0.29, 0.26, 0.38), hull, 15, 9)
	rope(t, curve([Vector3(0, 0.0, -0.14), Vector3(0, 0.05, -0.38), Vector3(0, 0.13, -0.62)], 2), [0.17, 0.095, 0.06], hull, 8)
	t.gloss = 0.9
	t.ball(Vector3(0, 0.045, 0.205), Vector3(0.205, 0.170, 0.255), GLASS, 13, 8)
	t.gloss = 0.0
	slab(t, PackedVector2Array([Vector2(-0.10, -0.08), Vector2(0.09, -0.04), Vector2(0.13, 0.26), Vector2(0.0, 0.26)]), 0.07, Paint.YELLOW, 0.02, Vector3(0, 0.15, -0.62),
			Vector3(0, 90, 0))
	# A stripe along the belly.
	t.ink = false
	t.ball(Vector3(0, -0.155, 0.05), Vector3(0.283, 0.050, 0.374), Paint.WHITE, 15, 4)
	t.ink = true
	# Rotor.
	t.tube(Vector3(0, 0.14, 0.0), Vector3(0, 0.38, 0.0), 0.06, 0.05, dark, 6, 0.0)
	t.push(Vector3(0, 0.40, 0.0), Vector3(0, -14, 0))
	slab(t, Toy.round_rect(1.24, 0.17, 0.08, 2), 0.055, Paint.WHITE, 0.018, Vector3.ZERO, Vector3(90, 0, 0))
	t.ball(Vector3(0, 0.03, 0), Vector3(0.095, 0.075, 0.095), Paint.YELLOW, 8, 5)
	t.pop()
	# Skids.
	for s: float in [-1.0, 1.0]:
		rope(t, PackedVector3Array([Vector3(0.23 * s, -0.46, -0.24), Vector3(0.23 * s, -0.46, 0.26), Vector3(0.23 * s, -0.42, 0.36), Vector3(0.23 * s, -0.34, 0.43)]),
				0.042, dark, 5)
		for z: float in [-0.10, 0.20]:
			rope(t, PackedVector3Array([Vector3(0.23 * s, -0.46, z), Vector3(0.14 * s, -0.24, z)]), 0.034, dark, 5, OPEN)
	# It is only a toy: someone has to wind it up.
	rope(t, PackedVector3Array([Vector3(0.24, -0.05, -0.06), Vector3(0.40, -0.05, -0.06)]), 0.042, Paint.YELLOW, 6, OPEN)
	for z: float in [-0.085, 0.085]:
		t.push(Vector3(0.43, -0.05, -0.06 + z), Vector3(0, 0, 90))
		t.torus(Vector3.ZERO, 0.066, 0.036, Paint.YELLOW, 0, 360, 9, 5)
		t.pop()
	t.pop()


static func _bricks(t: Toy) -> void:
	var clay := [Color("cc5a3a"), Color("b64b30"), Color("dd7048")]
	var spots := [[Vector3(-0.285, -0.19, 0.02), 4.0], [Vector3(0.285, -0.19, -0.02), -5.0], [Vector3(0.02, 0.16, 0.0), 14.0]]
	for k in 3:
		t.push(spots[k][0], Vector3(0, spots[k][1], 0))
		block(t, Vector3.ZERO, Vector3(0.56, 0.33, 0.42), clay[k], 0.04)
		for x: float in [-0.165, 0.0, 0.165]:
			decal(t, disc(0.058, 0.0, 10), Color("7a2f20"), Vector3(x, 0.1665, 0), Vector3(-90, 0, 0))
		for side in 2:
			decal(t, Toy.round_rect(0.38, 0.15, 0.04, 2), clay[k].darkened(0.17), Vector3(0, 0, 0.2115 if side == 0 else -0.2115), Vector3(0, 180 * side, 0))
		t.pop()


## Origin between the feet, facing +z, a metre high. Body parts for the waddle: feet 1 and 2, neck and head 5.
static func goose(t: Toy) -> void:
	var shade := Color("dbe3ee")
	for s: float in [-1.0, 1.0]:
		t.part = 1.0 if s < 0.0 else 2.0
		rope(t, PackedVector3Array([Vector3(0.13 * s, 0.04, -0.01), Vector3(0.12 * s, 0.24, -0.03)]), 0.036, Paint.ORANGE, 6, OPEN)
		slab(t, PackedVector2Array([Vector2(-0.03, 0.06), Vector2(0.03, 0.06), Vector2(0.11, -0.14), Vector2(0.04, -0.11), Vector2(0, -0.17), Vector2(-0.04, -0.11),
				Vector2(-0.11, -0.14)]), 0.06, Paint.ORANGE, 0.02, Vector3(0.135 * s, 0.03, 0), Vector3(-90, 8.0 * s, 0))
	t.part = 0.0
	t.ball(Vector3(0, 0.40, -0.06), Vector3(0.27, 0.24, 0.35), Paint.WHITE, 14, 9)
	rope(t, PackedVector3Array([Vector3(0, 0.46, -0.26), Vector3(0, 0.55, -0.41), Vector3(0, 0.67, -0.50)]), [0.17, 0.11, 0.02], Paint.WHITE, 8, OPEN)
	for s: float in [-1.0, 1.0]:
		t.push(Vector3(0.235 * s, 0.44, -0.09), Vector3(14, -8.0 * s, -10.0 * s))
		t.ball(Vector3.ZERO, Vector3(0.075, 0.155, 0.28), shade, 9, 6)
		t.pop()
	t.part = 5.0
	goose_neck(t)
	t.part = 0.0


static func _goose(t: Toy) -> void:
	t.push(Vector3(0, -0.57, 0.0), Vector3.ZERO, Vector3.ONE * 1.05)
	goose(t)
	t.pop()
	for k in t._uv2.size():
		t._uv2[k] = Vector2.ZERO


static func _sticker(t: Toy) -> void:
	var way := Vector2(cos(deg_to_rad(-48.0)), sin(deg_to_rad(-48.0)))
	var along := Vector2(-way.y, way.x)
	var c := 0.30
	var half := PackedVector2Array([way * c + along * 2.0, way * c - along * 2.0, way * (c - 4.0) - along * 2.0, way * (c - 4.0) + along * 2.0])
	var full := scallop(13, 0.54, 0.485, 3)
	slab(t, Geometry2D.intersect_polygons(full, half)[0], 0.10, [Paint.WHITE, Paint.WHITE, Paint.TAPE], 0.02)
	decal(t, Geometry2D.intersect_polygons(disc(0.43, 0.0, 26), half)[0], LINE, Vector3(0, 0, 0.0512))
	decal(t, Geometry2D.intersect_polygons(disc(0.41, 0.0, 26), half)[0], Paint.PURPLE, Vector3(0, 0, 0.0525))
	emblem(t, arrow(0.45, 0.50, 0.46, 0.52), Paint.YELLOW, Vector3(-0.05, 0.04, 0.054), Vector3.ZERO, 0.03, 0.03)
	decal(t, arrow(0.40, 0.46), Paint.KRAFT_DARK, Vector3(-0.05, 0.02, -0.0515), Vector3(0, 180, 0))
	# The corner that has come off already.
	var flap := PackedVector2Array()
	for p in Geometry2D.clip_polygons(full, half)[0]:
		flap.append(Vector2(p.dot(along), p.dot(way) - c))
	t.push(Vector3(way.x * c, way.y * c, 0.05), Vector3(0, 0, rad_to_deg(along.angle())))
	t.push(Vector3.ZERO, Vector3(28, 0, 0))
	slab(t, flap, 0.045, [Paint.TAPE, Paint.WHITE], 0.012, Vector3(0, 0, 0.01))
	t.pop()
	t.pop()


static func _mirror(t: Toy) -> void:
	t.push(Vector3(-0.03, -0.03, 0), Vector3(0, 0, -20), Vector3.ONE * 0.87)
	t.gloss = 0.4
	slab(t, disc(0.37, 0.425, 26), 0.14, Paint.PURPLE, 0.045, Vector3(0, 0.13, 0))
	t.lathe(PackedVector2Array([Vector2(0, -0.64), Vector2(0.09, -0.62), Vector2(0.125, -0.55), Vector2(0.090, -0.42), Vector2(0.080, -0.36), Vector2(0.135, -0.31),
			Vector2(0.135, -0.27), Vector2(0.09, -0.22)]), [Paint.PURPLE, Paint.PURPLE, Paint.PURPLE, Paint.PURPLE, Paint.YELLOW, Paint.YELLOW, Paint.YELLOW], 12)
	# Vain, too.
	slab(t, heart(0.36, 18), 0.20, Paint.PINK, 0.045, Vector3(0, 0.40, 0))
	for s: float in [-1.0, 1.0]:
		t.ball(Vector3(0.345 * s, 0.30, 0), Vector3(0.075, 0.075, 0.09), Paint.YELLOW, 9, 6)
	t.gloss = 0.0
	decal(t, disc(0.300, 0.350, 24), Paint.YELLOW, Vector3(0, 0.13, 0.0715))
	var glass := disc(0.258, 0.308, 24)
	decal(t, glass, GLASS, Vector3(0, 0.13, 0.073), Vector3.ZERO, true)
	for x: float in [-0.13, 0.03]:
		var w := 0.11 if x < 0.0 else 0.05
		for piece in Geometry2D.intersect_polygons(glass, PackedVector2Array([Vector2(x - 0.18, -0.4), Vector2(x - 0.18 + w, -0.4), Vector2(x + 0.18 + w, 0.4),
				Vector2(x + 0.18, 0.4)])):
			decal(t, piece, Paint.WHITE, Vector3(0, 0.13, 0.0745), Vector3.ZERO, true)
	slab(t, Toy.star(5, 0.19, 0.09), 0.04, Paint.YELLOW, 0.012, Vector3(0, 0.13, -0.075), Vector3(0, 180, 0))
	t.pop()


static func _megaphone(t: Toy) -> void:
	t.push(Vector3(-0.12, -0.02, -0.08), Vector3(0, -20, -72))
	# The grip hangs below the middle.
	rope(t, curve([Vector3(0.10, -0.08, 0), Vector3(0.30, -0.12, 0), Vector3(0.44, -0.17, 0)], 2), [0.075, 0.07, 0.08], Paint.ORANGE, 8)
	t.gloss = 0.3
	t.lathe(PackedVector2Array([Vector2(0, -0.44), Vector2(0.115, -0.44), Vector2(0.14, -0.41), Vector2(0.14, -0.27), Vector2(0.165, -0.23), Vector2(0.19, -0.02),
			Vector2(0.255, 0.16), Vector2(0.335, 0.27), Vector2(0.385, 0.29), Vector2(0.40, 0.33), Vector2(0.375, 0.36), Vector2(0.325, 0.345), Vector2(0.17, 0.20),
			Vector2(0, 0.10)]), [Paint.INK, Paint.STEEL_DARK, Paint.STEEL_DARK, Paint.WHITE, Paint.WHITE, Paint.WHITE, Paint.WHITE, Paint.ORANGE, Paint.ORANGE,
			Paint.ORANGE, Paint.ORANGE, LEATHER, Paint.INK], 20)
	t.gloss = 0.0
	for k in 3:
		var a := deg_to_rad([38.0, 0.0, -38.0][k])
		var d := Vector3(sin(a), cos(a), 0.0)
		rope(t, PackedVector3Array([d * 0.53, d * [0.66, 0.72, 0.66][k]]), 0.05, Paint.YELLOW, 7)
	t.pop()


static func _ticking(t: Toy) -> void:
	t.push(Vector3(0, -0.24, -0.04))
	block(t, Vector3.ZERO, Vector3(0.92, 0.54, 0.62), Paint.KRAFT, 0.04)
	for x: float in [-0.30, 0.30]:
		block(t, Vector3(x, 0, 0), Vector3(0.10, 0.565, 0.645), Paint.INK, 0.02)
	t.pop()
	clock(t, Vector3(0, 0.10, 0.27), 0.33)


## An alarm clock seen from the front.
static func clock(t: Toy, at: Vector3, r: float) -> void:
	t.push(at)
	for s: float in [-1.0, 1.0]:
		t.push(Vector3.ZERO, Vector3(0, 0, -36.0 * s))
		t.gloss = 0.6
		t.dome(Vector3(0, r * 0.98, 0), Vector3(r * 0.42, r * 0.36, r * 0.42), Paint.YELLOW, 12, 4)
		t.gloss = 0.0
		t.pop()
	rope(t, PackedVector3Array([Vector3(0, r * 0.9, 0), Vector3(0, r * 1.28, 0)]), r * 0.07, Paint.INK, 6, OPEN)
	t.ball(Vector3(0, r * 1.30, 0), Vector3(r * 0.17, r * 0.10, r * 0.12), Paint.INK, 8, 5)
	t.gloss = 0.3
	slab(t, disc(r, 0.0, 22), r * 0.62, Paint.RED, r * 0.14)
	t.gloss = 0.0
	for side in 2:
		t.push(Vector3(0, 0, r * (0.31 if side == 0 else -0.31)), Vector3(0, 180 * side, 0))
		decal(t, disc(r * 0.80, 0.0, 22), LINE, Vector3(0, 0, 0.002))
		decal(t, disc(r * 0.74, 0.0, 22), Paint.WHITE, Vector3(0, 0, 0.004), Vector3.ZERO, true)
		for k in 4:
			decal(t, shifted(rect(r * 0.11, r * 0.15), Vector2(0, r * 0.57).rotated(PI * 0.5 * k), 90.0 * k), Paint.INK, Vector3(0, 0, 0.006))
		# Five to.
		decal(t, shifted(rect(r * 0.12, r * 0.42), Vector2(-r * 0.09, r * 0.15), 32), Paint.INK, Vector3(0, 0, 0.007))
		decal(t, shifted(rect(r * 0.12, r * 0.56), Vector2(0, r * 0.22)), Paint.RED, Vector3(0, 0, 0.009))
		decal(t, disc(r * 0.11, 0.0, 10), Paint.INK, Vector3(0, 0, 0.011))
		t.pop()
	t.pop()


static func _chain(t: Toy) -> void:
	t.push(Vector3.ZERO, Vector3(0, 0, 6), Vector3.ONE * 0.91)
	slab(t, Toy.round_rect(1.08, 0.74, 0.05, 2), 0.13, Paint.PAPER, 0.03)
	var line := Paint.KRAFT
	for side in 2:
		t.push(Vector3.ZERO, Vector3(0, 180 * side, 0))
		if side == 0:
			decal(t, PackedVector2Array([Vector2(-0.51, 0.34), Vector2(-0.45, 0.34), Vector2(0, -0.02), Vector2(0.45, 0.34), Vector2(0.51, 0.34), Vector2(0, -0.085)]),
					line, Vector3(0, 0, 0.067))
			for s: float in [-1.0, 1.0]:
				decal(t, PackedVector2Array([Vector2(0.51 * s, -0.34), Vector2(0.45 * s, -0.34), Vector2(0.14 * s, -0.03), Vector2(0.18 * s, -0.005)]), line,
						Vector3(0, 0, 0.0665))
		else:
			decal(t, rect(0.17, 0.21), Paint.RED, Vector3(0.38, 0.20, 0.067))
			for k in 2:
				decal(t, rect(0.42, 0.05), Paint.NAVY, Vector3(-0.12, 0.23 - k * 0.09, 0.067))
		t.pop()
	# The chain goes all the way round.
	var steel := Color("a9b4c8")
	t.push(Vector3.ZERO, Vector3(0, 0, -14))
	t.gloss = 0.4
	for side in 2:
		t.push(Vector3.ZERO, Vector3(0, 180 * side, 0))
		for k in 5:
			var x := (k - 2) * 0.235
			if k == 2 and side == 0:
				continue
			_link(t, Vector3(x, 0, 0.115), Vector3(90 if k % 2 == 0 else 22, 0, 0), steel)
		_link(t, Vector3(0.565, 0, 0.0), Vector3(90, 90, 0), steel)
		t.pop()
	t.gloss = 0.0
	t.pop()
	# The lock.
	t.push(Vector3(0, -0.05, 0.17))
	t.push(Vector3(0, 0.10, 0), Vector3(-90, 0, 0))
	t.torus(Vector3.ZERO, 0.105, 0.034, steel, 180, 360, 9, 6)
	t.pop()
	block(t, Vector3(0, -0.04, 0), Vector3(0.36, 0.29, 0.15), Paint.YELLOW, 0.045)
	decal(t, disc(0.045, 0.0, 10), Paint.INK, Vector3(0, -0.01, 0.0765))
	decal(t, rect(0.042, 0.10), Paint.INK, Vector3(0, -0.07, 0.0765))
	t.pop()
	t.pop()


static func _link(t: Toy, at: Vector3, turn: Vector3, color: Color) -> void:
	t.push(at, turn, Vector3(1.35, 1.0, 0.86))
	t.torus(Vector3.ZERO, 0.095, 0.040, color, 0, 360, 10, 4)
	t.pop()


## A sign that stands out a little from the side it sits on, with a painted outline: that of a slab would sink in. `line` 0 is none.
static func emblem(t: Toy, points: PackedVector2Array, color: Color, center := Vector3.ZERO, turn := Vector3.ZERO, line := 0.024, lift := 0.022, deep := 0.06) -> void:
	var was := t.ink
	t.ink = false
	t.push(center, turn)
	if line > 0.0:
		for p in Geometry2D.offset_polygon(points, line, Geometry2D.JOIN_MITER):
			_relief(t, p, LINE, lift * 0.45, deep, 0.0)
	_relief(t, points, color, lift, deep, lift * 0.4)
	t.pop()
	t.ink = was


## A slab without a back.
static func _relief(t: Toy, points: PackedVector2Array, color: Color, front: float, deep: float, bevel: float) -> void:
	if Geometry2D.is_polygon_clockwise(points):
		points = points.duplicate()
		points.reverse()
	var m := points.size()
	var v := PackedVector3Array()
	var n := PackedVector3Array()
	var tri := PackedInt32Array()
	for k in m:
		var a := points[k] - points[(k + m - 1) % m]
		var b := points[(k + 1) % m] - points[k]
		var out := (Vector2(a.y, -a.x).normalized() + Vector2(b.y, -b.x).normalized()).normalized()
		var p := points[k] - out * bevel
		v.append_array([Vector3(p.x, p.y, front), Vector3(points[k].x, points[k].y, front - bevel), Vector3(points[k].x, points[k].y, front - deep)])
		n.append_array([Vector3.BACK, Vector3(out.x, out.y, 0.0), Vector3(out.x, out.y, 0.0)])
	var cut := Geometry2D.triangulate_polygon(points)
	for k in range(0, cut.size(), 3):
		_tri(v, n, tri, cut[k] * 3, cut[k + 1] * 3, cut[k + 2] * 3)
	for k in m:
		var j := (k + 1) % m
		for s in 2:
			_tri(v, n, tri, k * 3 + s, j * 3 + s, k * 3 + s + 1)
			_tri(v, n, tri, j * 3 + s, j * 3 + s + 1, k * 3 + s + 1)
	t._add(v, n, color, tri)


## A spiky flash, the same from every side.
static func spark(t: Toy, at: Vector3, size: float, tip := Paint.ORANGE) -> void:
	t.push(at, Vector3(14, 20, 8))
	var g := 0.618
	var ways: Array[Vector3] = []
	for a: float in [-1.0, 1.0]:
		for b: float in [-g, g]:
			ways.append_array([Vector3(0, a, b), Vector3(a, b, 0), Vector3(b, 0, a)])
	for k in ways.size():
		var w := ways[k].normalized()
		var side := w.cross(Vector3(0.3, 0.9, 0.2)).normalized()
		var over := w.cross(side)
		var v := PackedVector3Array()
		var n := PackedVector3Array()
		var c := PackedColorArray()
		var tri := PackedInt32Array()
		var long := size * (1.0 if k % 2 == 0 else 0.82)
		for s in 6:
			var a := TAU * s / 5.0
			var out := side * cos(a) + over * sin(a)
			for ring: Array in [[0.12, 0.42, Paint.WHITE], [0.56, 0.21, Paint.YELLOW], [1.0, 0.0, tip]]:
				v.append(w * long * ring[0] + out * size * ring[1])
				n.append((out + w * 0.5).normalized())
				c.append(ring[2])
		for s in 5:
			var i := s * 3
			_tri(v, n, tri, i, i + 3, i + 1)
			_tri(v, n, tri, i + 1, i + 3, i + 4)
			_tri(v, n, tri, i + 1, i + 4, i + 2)
		t._add(v, n, c, tri)
	t.pop()


## Paint on a curved side: a flat shape cut into small cells, each laid down by `place`, which turns a point of the shape into
## [position, normal].
static func drape(t: Toy, points: PackedVector2Array, color: Color, place: Callable, cell: Vector2, glow := false) -> void:
	var was := t.ink
	t.ink = false
	var low := points[0]
	var high := points[0]
	for p in points:
		low = low.min(p)
		high = high.max(p)
	var v := PackedVector3Array()
	var n := PackedVector3Array()
	var tri := PackedInt32Array()
	var up := t.at.basis.transposed() * Vector3(-0.2, 1.0, 0.2)
	for i in ceili((high.x - low.x) / cell.x):
		for j in ceili((high.y - low.y) / cell.y):
			var from := low + Vector2(i, j) * cell
			var frame := PackedVector2Array([from, from + Vector2(cell.x, 0), from + cell, from + Vector2(0, cell.y)])
			for piece in Geometry2D.intersect_polygons(points, frame):
				var base := v.size()
				for p in piece:
					var spot: Array = place.call(p)
					v.append(spot[0])
					n.append(spot[1])
				var cut := Geometry2D.triangulate_polygon(piece)
				for k in range(0, cut.size(), 3):
					_tri(v, n, tri, base + cut[k], base + cut[k + 1], base + cut[k + 2])
				if glow:
					for k in range(base, v.size()):
						n[k] = up
	t._add(v, n, color, tri)
	t.ink = was


## For drape: degrees around and up an ellipsoid, 0/0 is the front.
static func on_ball(center: Vector3, radii: Vector3) -> Callable:
	return func(p: Vector2) -> Array:
		var a := deg_to_rad(p.x)
		var e := deg_to_rad(p.y)
		var u := Vector3(sin(a) * cos(e), sin(e), cos(a) * cos(e))
		return [center + u * radii, (u / radii).normalized()]


## For drape: metres along and around a cylinder that lies along x.
static func on_drum(r: float) -> Callable:
	return func(p: Vector2) -> Array:
		var u := Vector3(0, sin(p.y / r), cos(p.y / r))
		return [u * r + Vector3(p.x, 0, 0), u]


## Several shapes that overlap, as one.
static func joined(shapes: Array) -> PackedVector2Array:
	var out: PackedVector2Array = shapes[0]
	for k in range(1, shapes.size()):
		out = Geometry2D.merge_polygons(out, shapes[k])[0]
	return out


## The part that has the opinions. Starts in the chest, at 0.42 up.
static func goose_neck(t: Toy) -> void:
	rope(t, curve([Vector3(0, 0.42, 0.14), Vector3(0, 0.58, 0.26), Vector3(0, 0.74, 0.21), Vector3(0, 0.90, 0.17)], 2), [0.17, 0.115, 0.095, 0.10], Paint.WHITE, 9, OPEN)
	# Chin up: it looks down on you, and does not think much of what it sees.
	t.push(Vector3(0, 0.94, 0.19), Vector3(-14, 0, 0))
	t.ball(Vector3.ZERO, Vector3(0.165, 0.155, 0.185), Paint.WHITE, 13, 8)
	rope(t, PackedVector3Array([Vector3(0, -0.02, 0.12), Vector3(0, -0.03, 0.23), Vector3(0, -0.05, 0.35)]), [0.095, 0.078, 0.034], Paint.ORANGE, 8, ROUND, 0.62)
	t.ink = false
	for s: float in [-1.0, 1.0]:
		t.push(Vector3(0.100 * s, 0.028, 0.130), Vector3(0, 38.0 * s, 0))
		t.ball(Vector3(0, -0.004, 0), Vector3(0.048, 0.050, 0.026), Paint.INK, 9, 6)
		# Lids at half mast, and brows that agree with them.
		t.push(Vector3(0, 0.004, 0.002), Vector3(0, 0, 20.0 * s))
		t.dome(Vector3.ZERO, Vector3(0.056, 0.056, 0.036), Color("dbe3ee"), 9, 3)
		block(t, Vector3(0.0, 0.063 + (0.012 if s > 0.0 else 0.0), 0.004), Vector3(0.108, 0.028, 0.034), Paint.INK, 0.012)
		t.pop()
		t.pop()
	t.ink = true
	t.pop()


static func horseshoe(t: Toy) -> void:
	var shape := PackedVector2Array()
	for k in 12 * fine + 1:
		var a := PI + PI * k / (12.0 * fine)
		shape.append(Vector2(cos(a), sin(a)) * 0.44)
	shape.append_array([Vector2(0.44, 0.24), Vector2(0.19, 0.24)])
	for k in 8 * fine + 1:
		var a := TAU - PI * k / (8.0 * fine)
		shape.append(Vector2(cos(a), sin(a)) * 0.19)
	shape.append_array([Vector2(-0.19, 0.24), Vector2(-0.44, 0.24)])
	t.gloss = 0.3
	slab(t, shape, 0.30, Paint.RED, 0.055)
	for x: float in [-0.315, 0.315]:
		block(t, Vector3(x, 0.33, 0), Vector3(0.25, 0.20, 0.30), Color("dfe5ee"), 0.045)
	t.gloss = 0.0


# --- Shapes the kit does not have ---------------------------------------------------------------------------------------------------
# Also used by props.gd and hulks.gd.

static var _block_tris := PackedInt32Array()


## One triangle, wound so that it faces the way the normals of its corners point.
static func _tri(v: PackedVector3Array, n: PackedVector3Array, out: PackedInt32Array, a: int, b: int, c: int) -> void:
	if (v[b] - v[a]).cross(v[c] - v[a]).dot(n[a] + n[b] + n[c]) > 0.0:
		out.append_array([a, c, b])
	else:
		out.append_array([a, b, c])


## A box with one bevel all round: 44 triangles where Toy.box has 108, for things made of many boxes.
static func block(t: Toy, center: Vector3, size: Vector3, color: Color, bevel := 0.04, turn := Vector3.ZERO) -> void:
	var h := size * 0.5
	var b := minf(bevel, minf(h.x, minf(h.y, h.z)) * 0.98)
	var v := PackedVector3Array()
	var n := PackedVector3Array()
	for c in 8:
		var s := Vector3(1 if c & 1 else -1, 1 if c & 2 else -1, 1 if c & 4 else -1)
		for axis in 3:
			var p := s * (h - Vector3.ONE * b)
			p[axis] = s[axis] * h[axis]
			var out := Vector3.ZERO
			out[axis] = s[axis]
			v.append(p)
			n.append(out)
	if _block_tris.is_empty():
		for axis in 3:
			var u: int = 1 << ((axis + 1) % 3)
			var w: int = 1 << ((axis + 2) % 3)
			for side in 2:
				var c := side << axis
				_tri(v, n, _block_tris, c * 3 + axis, (c | u) * 3 + axis, (c | w) * 3 + axis)
				_tri(v, n, _block_tris, (c | u) * 3 + axis, (c | u | w) * 3 + axis, (c | w) * 3 + axis)
			# The four edges that run along this axis.
			var p := (axis + 1) % 3
			var q := (axis + 2) % 3
			for k in 4:
				var c: int = (u if k & 1 else 0) | (w if k & 2 else 0)
				var d: int = c | (1 << axis)
				_tri(v, n, _block_tris, c * 3 + p, d * 3 + p, d * 3 + q)
				_tri(v, n, _block_tris, c * 3 + p, d * 3 + q, c * 3 + q)
		for c in 8:
			_tri(v, n, _block_tris, c * 3, c * 3 + 1, c * 3 + 2)
	t.push(center, turn)
	t._add(v, n, color, _block_tris)
	t.pop()


## A round rope through all points. `radius` is a number or a list that is spread over the length; `color` is one colour or a list, one
## per stretch between two points. `flat` squeezes it across `up`: a strap. The ends are round, flat, or open where they are out of sight.
static func rope(t: Toy, points: PackedVector3Array, radius: Variant, color: Variant, sides := 7, ends := ROUND, flat := 1.0, up := Vector3.UP) -> void:
	sides *= fine
	var last := points.size() - 1
	var rings: Array = []  # [center, radius, lean of the normal along the line, point it belongs to]
	var ways := PackedVector3Array()
	for k in last + 1:
		ways.append((points[mini(k + 1, last)] - points[maxi(k - 1, 0)]).normalized())
	var r := PackedFloat32Array()
	for k in last + 1:
		if radius is Array:
			var at: float = float(k) / last * (radius.size() - 1)
			r.append(lerpf(radius[int(at)], radius[mini(int(at) + 1, radius.size() - 1)], at - int(at)))
		else:
			r.append(radius)
	for k in last + 1:
		var a := maxi(k - 1, 0)
		var b := mini(k + 1, last)
		var lean := -(r[b] - r[a]) / maxf(points[a].distance_to(points[b]), 0.001)
		for side in 2:
			var end := k == (0 if side == 0 else last) and r[k] > 0.004 and ends != OPEN
			if side == 1:
				rings.append([points[k], r[k], lean, k])
			if end:
				var out := ways[k] * (r[k] if side == 1 else -r[k]) * (1.0 if ends == ROUND else 0.0)
				var tilt := (1.0 if ends == ROUND else 9.0) * (1.0 if side == 1 else -1.0)
				var cap := [[points[k] + out * 0.60, r[k] * (0.72 if ends == ROUND else 0.9), tilt, k], [points[k] + out * 0.92, 0.0, 9.0 * signf(tilt), k]]
				if side == 0:
					cap.reverse()
				rings.append_array(cap)
	var v := PackedVector3Array()
	var n := PackedVector3Array()
	var c := PackedColorArray()
	var tri := PackedInt32Array()
	var side := ways[0].cross(up)
	if side.length() < 0.05:
		side = ways[0].cross(Vector3.RIGHT)
	side = side.normalized()
	for i in rings.size():
		var ring: Array = rings[i]
		var way := ways[ring[3]]
		side = (side - way * side.dot(way)).normalized()
		var over := side.cross(way)
		var paint: Color = color if color is Color else color[clampi(ring[3], 0, color.size() - 1)]
		var before: Color = color if color is Color else color[clampi(ring[3] - 1, 0, color.size() - 1)]
		# A change of colour needs a clean edge, so every ring is there twice: once for the stretch behind it, once for the one ahead.
		for copy in 2:
			for s in sides + 1:
				var a := TAU * s / sides
				var out := (side * cos(a) + over * sin(a) / flat).normalized()
				v.append(ring[0] + (side * cos(a) + over * sin(a) * flat) * ring[1])
				n.append((out + way * ring[2]).normalized())
				c.append(before if copy == 0 else paint)
	var row := (sides + 1) * 2
	for i in rings.size() - 1:
		for s in sides:
			var p := i * row + sides + 1 + s
			var q := (i + 1) * row + s
			if rings[i][1] > 0.0001:
				_tri(v, n, tri, p, p + 1, q)
			if rings[i + 1][1] > 0.0001:
				_tri(v, n, tri, p + 1, q + 1, q)
	t._add(v, n, c, tri)


## A smooth line through all points.
static func curve(points: Array, steps := 4) -> PackedVector3Array:
	steps *= fine
	var out := PackedVector3Array()
	var last := points.size() - 1
	for k in last:
		var before: Vector3 = points[maxi(k - 1, 0)]
		var from: Vector3 = points[k]
		var to: Vector3 = points[k + 1]
		var after: Vector3 = points[mini(k + 2, last)]
		for s in steps:
			out.append(from.cubic_interpolate(to, before, after, float(s) / steps))
	out.append(points[last])
	return out


## Points on a piece of a circle in the plane of `u` and `w`, in degrees from `u` to `w`.
static func arc(center: Vector3, u: Vector3, w: Vector3, from: float, to: float, steps: int) -> PackedVector3Array:
	var out := PackedVector3Array()
	for k in steps + 1:
		var a := deg_to_rad(lerpf(from, to, float(k) / steps))
		out.append(center + u * cos(a) + w * sin(a))
	return out


## A flat shape with thickness and soft edges, standing in the xy plane and facing z. `color` is one colour or [front, edge, back].
static func slab(t: Toy, points: PackedVector2Array, depth: float, color: Variant, bevel := 0.025, center := Vector3.ZERO, turn := Vector3.ZERO) -> void:
	if Geometry2D.is_polygon_clockwise(points):
		points = points.duplicate()
		points.reverse()
	var m := points.size()
	var h := depth * 0.5
	bevel = minf(bevel, h * 0.98)
	var paints: Array = color if color is Array else [color, color, color]
	var outs := PackedVector2Array()
	for k in m:
		var d := points[(k + 1) % m] - points[k]
		outs.append(Vector2(d.y, -d.x).normalized())
	var inner := PackedVector2Array()
	for k in m:
		var o := outs[(k + m - 1) % m] + outs[k]
		o = o.normalized() if o.length() > 0.05 else outs[k]
		inner.append(points[k] - o * bevel / maxf(o.dot(outs[k]), 0.45))
	var v := PackedVector3Array()
	var n := PackedVector3Array()
	var c := PackedColorArray()
	var tri := PackedInt32Array()
	var cut := Geometry2D.triangulate_polygon(points)
	for side in 2:
		var z := h if side == 0 else -h
		var from := v.size()
		for p in inner:
			v.append(Vector3(p.x, p.y, z))
			n.append(Vector3(0, 0, signf(z)))
			c.append(paints[0 if side == 0 else mini(2, paints.size() - 1)])
		for k in range(0, cut.size(), 3):
			_tri(v, n, tri, from + cut[k], from + cut[k + 1], from + cut[k + 2])
	var edge: Color = paints[mini(1, paints.size() - 1)]
	for k in m:
		var j := (k + 1) % m
		var before := outs[(k + m - 1) % m]
		var after := outs[j]
		var a := (before + outs[k]).normalized() if before.dot(outs[k]) > 0.72 else outs[k]
		var b := (after + outs[k]).normalized() if after.dot(outs[k]) > 0.72 else outs[k]
		var from := v.size()
		for step in 4:
			var z: float = [h, h - bevel, bevel - h, -h][step]
			var flat := step == 0 or step == 3
			for end in 2:
				var p: Vector2 = (inner if flat else points)[k if end == 0 else j]
				var o := a if end == 0 else b
				v.append(Vector3(p.x, p.y, z))
				n.append(Vector3(0, 0, signf(z)) if flat else Vector3(o.x, o.y, 0))
				c.append(edge)
		for step in 3:
			var i := from + step * 2
			if step == 1 and h - bevel < 0.0005:
				continue
			_tri(v, n, tri, i, i + 1, i + 2)
			_tri(v, n, tri, i + 1, i + 3, i + 2)
	t.push(center, turn)
	t._add(v, n, c, tri)
	t.pop()


## Paint on a flat side: no thickness and no outline. Stands in the xy plane and faces +z. With `glow` it is lit from everywhere.
static func decal(t: Toy, points: PackedVector2Array, color: Color, center := Vector3.ZERO, turn := Vector3.ZERO, glow := false) -> void:
	var was := t.ink
	t.ink = false
	t.push(center, turn)
	var v := PackedVector3Array()
	var n := PackedVector3Array()
	var tri := PackedInt32Array()
	for p in points:
		v.append(Vector3(p.x, p.y, 0))
		n.append(Vector3.BACK)
	var cut := Geometry2D.triangulate_polygon(points)
	for k in range(0, cut.size(), 3):
		_tri(v, n, tri, cut[k], cut[k + 1], cut[k + 2])
	if glow:
		var up := t.at.basis.transposed() * Vector3(-0.2, 1.0, 0.2)
		for k in n.size():
			n[k] = up
	t._add(v, n, color, tri)
	t.pop()
	t.ink = was


## Black stripes for a yellow side: danger. Fills w by h in the xy plane.
static func stripes(t: Toy, w: float, h: float, center := Vector3.ZERO, turn := Vector3.ZERO, step := 0.24, color := Paint.INK, lean := 1.0) -> void:
	var frame := PackedVector2Array([Vector2(-w, -h) * 0.5, Vector2(w, -h) * 0.5, Vector2(w, h) * 0.5, Vector2(-w, h) * 0.5])
	var k := ceilf((w + h) * 0.5 / step) + 1.0
	for i in range(-int(k), int(k) + 1):
		var x := i * step
		var s := h * 0.5 * lean
		var band := PackedVector2Array([Vector2(x - s, -h * 0.5), Vector2(x - s + step * 0.5, -h * 0.5), Vector2(x + s + step * 0.5, h * 0.5), Vector2(x + s, h * 0.5)])
		for piece in Geometry2D.intersect_polygons(frame, band):
			decal(t, piece, color, center, turn)


static func rect(w: float, h: float) -> PackedVector2Array:
	return PackedVector2Array([Vector2(-w, -h) * 0.5, Vector2(w, -h) * 0.5, Vector2(w, h) * 0.5, Vector2(-w, h) * 0.5])


static func disc(rx: float, ry := 0.0, n := 14) -> PackedVector2Array:
	n *= fine
	var p := PackedVector2Array()
	for k in n:
		p.append(Vector2(cos(TAU * k / n) * rx, sin(TAU * k / n) * (ry if ry > 0.0 else rx)))
	return p


## A disc with a wavy edge: seals, rosettes, frills.
static func scallop(waves: int, outer: float, inner: float, steps := 3) -> PackedVector2Array:
	steps *= fine
	var p := PackedVector2Array()
	for k in waves * steps:
		var a := TAU * k / (waves * steps)
		p.append(Vector2(cos(a), sin(a)) * lerpf(inner, outer, absf(sin(a * waves * 0.5))))
	return p


## Its tip is at the origin, it points up. The points are evenly spread, so an inset never crosses itself.
static func heart(size: float, n := 16) -> PackedVector2Array:
	var line := PackedVector2Array()
	for k in 61:
		var a := PI * k / 60.0
		line.append(Vector2(-16.0 * pow(sin(a), 3.0), 13.0 * cos(a) - 5.0 * cos(2.0 * a) - 2.0 * cos(3.0 * a) - cos(4.0 * a) + 17.0) / 30.0 * size)
	var long := 0.0
	for k in 60:
		long += line[k].distance_to(line[k + 1])
	var half := PackedVector2Array([line[0]])
	var steps := n / 2 * fine
	var gone := 0.0
	for k in 60:
		gone += line[k].distance_to(line[k + 1])
		if gone >= long * half.size() / steps and half.size() < steps:
			half.append(line[k + 1])
	half.append(line[60])
	var p := half.duplicate()
	for k in range(half.size() - 2, 0, -1):
		p.append(Vector2(-half[k].x, half[k].y))
	return p


## Points up. `neck` is the width of the shaft and `head` the height of the head, as parts of the whole.
static func arrow(w: float, h: float, neck := 0.44, head := 0.52) -> PackedVector2Array:
	var y := h * 0.5 - h * head
	var x := w * 0.5 * neck
	return PackedVector2Array([Vector2(0, h * 0.5), Vector2(-w * 0.5, y), Vector2(-x, y), Vector2(-x, -h * 0.5), Vector2(x, -h * 0.5), Vector2(x, y), Vector2(w * 0.5, y)])


static func plus(w: float, arm := 0.34) -> PackedVector2Array:
	var o := w * 0.5
	var i := o * arm
	return PackedVector2Array([Vector2(i, i), Vector2(i, o), Vector2(-i, o), Vector2(-i, i), Vector2(-o, i), Vector2(-o, -i), Vector2(-i, -i), Vector2(-i, -o),
			Vector2(i, -o), Vector2(i, -i), Vector2(o, -i), Vector2(o, i)])


static func bolt(h: float) -> PackedVector2Array:
	var p := PackedVector2Array()
	for q: Vector2 in [Vector2(0.14, 0.5), Vector2(-0.27, -0.06), Vector2(-0.04, -0.06), Vector2(-0.14, -0.5), Vector2(0.27, 0.10), Vector2(0.04, 0.10)]:
		p.append(q * h)
	return p


static func flame(h: float) -> PackedVector2Array:
	var p := PackedVector2Array()
	for q: Vector2 in [Vector2(0.02, -0.50), Vector2(0.22, -0.46), Vector2(0.35, -0.32), Vector2(0.39, -0.12), Vector2(0.33, 0.06), Vector2(0.24, 0.19),
			Vector2(0.17, 0.02), Vector2(0.12, 0.22), Vector2(0.03, 0.38), Vector2(-0.10, 0.50), Vector2(-0.09, 0.30), Vector2(-0.18, 0.14), Vector2(-0.31, -0.02),
			Vector2(-0.36, -0.20), Vector2(-0.31, -0.37), Vector2(-0.17, -0.47)]:
		p.append(q * h)
	return p


static func shifted(points: PackedVector2Array, by: Vector2, turn := 0.0) -> PackedVector2Array:
	return Transform2D(deg_to_rad(turn), by) * points
