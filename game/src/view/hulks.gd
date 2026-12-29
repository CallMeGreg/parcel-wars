class_name Hulks
## The four bosses: the delivery company's machines, driven by the wrong people. They face the player (+z) and are seen from some way
## off and above, so everything that matters is big, in front and high up. Origin on the ground, in the middle, unless noted.

const HAS := ["forklift_body", "forklift_fork", "forklift_box", "truck_van", "truck_tanker", "truck_tow",
	"carrier_body", "carrier_rotor", "carrier_eye", "sender_body", "sender_arm", "sender_jaw"]

## Where the loose parts go.
const FORKLIFT_BOX := Vector3(0, 0.12, 1.66)  ## the lowest crate of the stack
const FORKLIFT_BOX_STEP := 0.95
const CARRIER_EYE := Vector3(0, -0.12, 1.18)
const CARRIER_ROTORS := [Vector3(-1.86, 1.02, -1.16), Vector3(1.86, 1.02, -1.16), Vector3(-1.86, 1.02, 1.16), Vector3(1.86, 1.02, 1.16)]
const SENDER_SIZE := 0.92
const SENDER_SHOULDER := Vector3(1.80, 3.20, 0.14) * SENDER_SIZE  ## the right arm; mirror x for the left one
const SENDER_JAW := Vector3(0, 3.163, 0.825) * SENDER_SIZE  ## the hinge: turn around x, more is wider open

const LINE := Items.LINE
const DARK := Color("2a1420")  ## what is inside a mouth
const HEAD := Vector3(0, 3.84, 0.78)  ## of the last boss
const HEAD_SIZE := 1.08
const HEAD_TILT := -13.0  ## it looks up at you


static func build(t: Toy, name: String) -> void:
	match name:
		"forklift_body": _forklift(t)
		"forklift_fork": _fork(t)
		"forklift_box": _crate(t)
		"truck_van": _van(t)
		"truck_tanker": _tanker(t)
		"truck_tow": _tow(t)
		"carrier_body": _carrier(t)
		"carrier_rotor": _carrier_rotor(t)
		"carrier_eye": _carrier_eye(t)
		"sender_body", "sender_arm", "sender_jaw":
			t.push(Vector3.ZERO, Vector3.ZERO, Vector3.ONE * SENDER_SIZE)
			match name:
				"sender_body": _sender(t)
				"sender_arm": _sender_arm(t)
				"sender_jaw": _sender_jaw(t)
			t.pop()


static func _wheel(t: Toy, at: Vector3, r: float, w: float, hub: Color) -> void:
	var s := signf(at.x) if at.x != 0.0 else 1.0
	t.push(at, Vector3(0, 0, -90.0 * s))
	t.lathe(PackedVector2Array([Vector2(r * 0.7, -w * 0.5), Vector2(r * 0.90, -w * 0.5), Vector2(r, -w * 0.32), Vector2(r, w * 0.32), Vector2(r * 0.90, w * 0.5),
			Vector2(r * 0.60, w * 0.5), Vector2(r * 0.54, w * 0.40), Vector2(r * 0.20, w * 0.40), Vector2(r * 0.16, w * 0.52), Vector2(0, w * 0.52)]),
			[Paint.INK, Paint.INK, Paint.INK, Paint.INK, Paint.INK, hub, hub, Paint.INK, Paint.INK], 16)
	t.pop()


## A row of teeth between two points of a side that faces +z; they hang down from it, or stand up with a negative `long`.
static func _teeth(t: Toy, from: Vector3, to: Vector3, n: int, long: float, color := Paint.WHITE) -> void:
	var step := (to - from) / n
	for k in n:
		var a := from + step * k
		var w := absf(step.x) * 0.92
		var h := long * (1.0 if k % 2 == 0 else 0.78)
		Items.decal(t, PackedVector2Array([Vector2(0, 0), Vector2(w, 0), Vector2(w * 0.5, -h)]), color, a, Vector3.ZERO, true)


## A tall van with its mouth open. The tongue is the ramp they come running down.
static func _van(t: Toy) -> void:
	for s: float in [-1.0, 1.0]:
		for z: float in [1.02, -1.08]:
			_wheel(t, Vector3(1.04 * s, 0.44, z), 0.44, 0.34, Paint.ORANGE)
	Items.block(t, Vector3(0, 1.82, -0.10), Vector3(2.26, 2.50, 3.10), Paint.KRAFT, 0.22)
	Items.block(t, Vector3(0, 0.64, -0.10), Vector3(2.32, 0.30, 3.16), Paint.NAVY, 0.08)
	for s: float in [-1.0, 1.0]:
		Items.decal(t, Items.rect(3.0, 0.20), Paint.ORANGE, Vector3(1.1315 * s, 1.62, -0.10), Vector3(0, 90 * s, 0))
		Items.decal(t, RoadProps.mark(1.5), Paint.NAVY, Vector3(1.1315 * s, 2.28, -0.20), Vector3(0, 90 * s, 0))
	Items.decal(t, RoadProps.mark(1.55), Paint.NAVY, Vector3(0, 3.0715, -0.35), Vector3(-90, 0, 0))
	# Lights along the top.
	Items.block(t, Vector3(0, 3.08, 1.02), Vector3(1.70, 0.20, 0.36), Paint.ORANGE, 0.07)
	for k in 5:
		Items.decal(t, Items.disc(0.062, 0.0, 9), Color("fff2b8"), Vector3((k - 2) * 0.33, 3.08, 1.2015), Vector3.ZERO, true)
	# The windscreen, in two halves that do not like you.
	for s: float in [-1.0, 1.0]:
		Items.emblem(t, PackedVector2Array([Vector2(0.07 * s, 1.98), Vector2(0.90 * s, 1.94), Vector2(0.94 * s, 2.66), Vector2(0.07 * s, 2.30)]), Color("fff2b8"),
				Vector3(0, 0, 1.45), Vector3.ZERO, 0.055, 0.03)
		Items.decal(t, Items.disc(0.115, 0.155, 11), Paint.INK, Vector3(0.40 * s, 2.13, 1.483))
		Items.block(t, Vector3(0.53 * s, 2.58, 1.52), Vector3(1.10, 0.20, 0.22), Paint.NAVY, 0.06, Vector3(0, 0, 21.0 * s))
		# Mirrors, for ears.
		Items.block(t, Vector3(1.24 * s, 2.36, 1.22), Vector3(0.30, 0.10, 0.10), Paint.NAVY, 0.03)
		Items.block(t, Vector3(1.42 * s, 2.26, 1.22), Vector3(0.17, 0.50, 0.26), Paint.NAVY, 0.055)
		Items.decal(t, Items.disc(0.115, 0.0, 11), Color("fff2b8"), Vector3(0.98 * s, 1.02, 1.4815), Vector3.ZERO, true)
	# The mouth, and who is in it.
	Items.emblem(t, Toy.round_rect(1.60, 0.96, 0.14, 3), DARK, Vector3(0, 1.30, 1.45), Vector3.ZERO, 0.06, 0.03)
	for e: Array in [[-0.44, 1.18, 0.9], [0.02, 1.32, 0.8], [0.46, 1.14, 1.0]]:
		for s: float in [-1.0, 1.0]:
			Items.decal(t, Items.shifted(PackedVector2Array([Vector2(-0.075, 0.0), Vector2(0.0, -0.06), Vector2(0.075, -0.02),
					Vector2(0.075, 0.075)]) if s > 0.0 else PackedVector2Array([Vector2(0.075, 0.0), Vector2(0.0, -0.06), Vector2(-0.075, -0.02), Vector2(-0.075, 0.075)]),
					Vector2(0.10 * s, 0)), Paint.YELLOW, Vector3(e[0], e[1], 1.485), Vector3.ZERO, true)
	Items.rope(t, PackedVector3Array([Vector3(-0.86, 1.76, 1.52), Vector3(0.86, 1.76, 1.52)]), 0.115, Paint.ORANGE, 9)
	_teeth(t, Vector3(-0.74, 1.70, 1.56), Vector3(0.74, 1.70, 1.56), 6, 0.24)
	t.push(Vector3(0, 0.84, 1.42), Vector3(37, 0, 0))
	Items.slab(t, PackedVector2Array([Vector2(-0.56, 0.0), Vector2(0.56, 0.0), Vector2(0.62, -0.94), Vector2(0.44, -1.22), Vector2(0.0, -1.31), Vector2(-0.44, -1.22),
			Vector2(-0.62, -0.94)]), 0.10, Color("ff6b74"), 0.035, Vector3.ZERO, Vector3(-90, 0, 0))
	Items.decal(t, Items.rect(0.07, 0.94), Color("d2404e"), Vector3(0, 0.0515, 0.56), Vector3(-90, 0, 0))
	t.pop()


## A barrel on wheels that spits barrels.
static func _tanker(t: Toy) -> void:
	for s: float in [-1.0, 1.0]:
		for z: float in [1.0, -0.40, -1.30]:
			_wheel(t, Vector3(0.96 * s, 0.42, z), 0.42, 0.36, Paint.YELLOW)
	Items.block(t, Vector3(0, 0.72, -0.10), Vector3(1.60, 0.34, 3.20), Paint.NAVY, 0.07)
	t.push(Vector3(0, 1.86, 0), Vector3(90, 0, 0))
	t.gloss = 0.35
	t.lathe(PackedVector2Array([Vector2(0, -1.68), Vector2(0.70, -1.62), Vector2(1.05, -1.40), Vector2(1.16, -1.10), Vector2(1.16, -0.62), Vector2(1.16, -0.24),
			Vector2(1.16, 0.58), Vector2(1.16, 0.96), Vector2(1.10, 1.18), Vector2(0.90, 1.38), Vector2(0.55, 1.49), Vector2(0, 1.52)]),
			[Paint.RED_DARK, Paint.RED, Paint.RED, Paint.RED, Paint.YELLOW, Paint.RED, Paint.YELLOW, Paint.RED, Paint.RED, Paint.RED, Paint.RED], 24)
	t.gloss = 0.0
	t.pop()
	# Black on the yellow ring, all the way round.
	for k in 9:
		t.push(Vector3(0, 1.86, 0.77), Vector3(0, 0, 40.0 * k))
		Items.decal(t, PackedVector2Array([Vector2(-0.30, -0.19), Vector2(0.06, -0.19), Vector2(0.30, 0.19), Vector2(-0.06, 0.19)]), Paint.INK, Vector3(0, 1.166, 0),
				Vector3(-90, 0, 0))
		t.pop()
	# The lid with the valve.
	t.lathe(PackedVector2Array([Vector2(0.40, 2.92), Vector2(0.40, 3.08), Vector2(0.34, 3.13), Vector2(0, 3.13)]), Paint.NAVY, 14, Vector3(0, 0, -0.45))
	t.torus(Vector3(0, 3.26, -0.45), 0.20, 0.045, Paint.YELLOW, 0, 360, 12, 5)
	Items.rope(t, PackedVector3Array([Vector3(0, 3.10, -0.45), Vector3(0, 3.26, -0.45)]), 0.05, Paint.YELLOW, 6)
	RoadProps.scowl(t, Vector3(0, 2.26, 1.49), 0.42, 0.34, Paint.RED_DARK)
	# A warning, for what it is worth.
	Items.emblem(t, PackedVector2Array([Vector2(0, -0.24), Vector2(0.24, 0), Vector2(0, 0.24), Vector2(-0.24, 0)]), Paint.WHITE, Vector3(0, 2.80, 1.10), Vector3(-52, 0, 0),
			0.03, 0.03)
	Items.decal(t, Items.flame(0.27), Paint.ORANGE, Vector3(0, 2.82, 1.125), Vector3(-52, 0, 0))
	# The next one is ready.
	Items.emblem(t, Toy.round_rect(1.44, 0.90, 0.38, 5), DARK, Vector3(0, 1.28, 1.46), Vector3.ZERO, 0.09, 0.10, 0.50)
	t.push(Vector3(0, 1.18, 1.50), Vector3(0, 0, -90))
	t.lathe(PackedVector2Array([Vector2(0, -0.56), Vector2(0.28, -0.56), Vector2(0.33, -0.18), Vector2(0.33, 0.18), Vector2(0.28, 0.56), Vector2(0, 0.56)]),
			[Paint.RED_DARK, Paint.RED, Paint.YELLOW, Paint.RED, Paint.RED_DARK], 14)
	t.pop()
	_teeth(t, Vector3(-0.54, 1.70, 1.70), Vector3(0.54, 1.70, 1.70), 5, 0.24)
	for y: float in [0.34, 0.62]:
		Items.rope(t, PackedVector3Array([Vector3(-0.42, y, 1.42 + (0.86 - y) * 1.08), Vector3(0.42, y, 1.42 + (0.86 - y) * 1.08)]), 0.045, Paint.STEEL_DARK, 5, Items.OPEN)
	for s: float in [-1.0, 1.0]:
		Items.rope(t, PackedVector3Array([Vector3(0.42 * s, 0.86, 1.42), Vector3(0.42 * s, 0.10, 2.24)]), 0.075, Paint.STEEL_DARK, 7)


## It puts the other two back together: a crane, a cross and a spanner between its teeth.
static func _tow(t: Toy) -> void:
	var dark := Color("23854c")
	for s: float in [-1.0, 1.0]:
		for z: float in [0.92, -1.08]:
			_wheel(t, Vector3(1.02 * s, 0.48, z), 0.48, 0.38, Paint.YELLOW)
		Items.block(t, Vector3(0.98 * s, 1.02, 0.92), Vector3(0.44, 0.22, 1.16), dark, 0.08)
	Items.block(t, Vector3(0, 0.74, -0.10), Vector3(1.66, 0.50, 3.10), Paint.NAVY, 0.08)
	# Bonnet, cabin, bed.
	Items.block(t, Vector3(0, 1.12, 0.96), Vector3(1.64, 0.76, 1.14), Paint.GREEN, 0.15)
	Items.block(t, Vector3(0, 1.62, -0.05), Vector3(1.92, 1.06, 1.12), Paint.GREEN, 0.18)
	Items.emblem(t, PackedVector2Array([Vector2(-0.78, -0.20), Vector2(0.78, -0.20), Vector2(0.68, 0.24), Vector2(-0.68, 0.24)]), Items.GLASS, Vector3(0, 1.82, 0.51),
			Vector3.ZERO, 0.05, 0.03)
	Items.decal(t, PackedVector2Array([Vector2(-0.50, -0.20), Vector2(-0.24, -0.20), Vector2(0.02, 0.24), Vector2(-0.24, 0.24)]), Paint.WHITE, Vector3(0, 1.82, 0.542),
			Vector3.ZERO, true)
	Items.block(t, Vector3(0, 1.10, -1.12), Vector3(2.06, 0.34, 1.10), Paint.NAVY, 0.07)
	# Bumper and mouth.
	Items.block(t, Vector3(0, 0.50, 1.56), Vector3(2.24, 0.32, 0.30), Paint.YELLOW, 0.07)
	Items.stripes(t, 2.10, 0.22, Vector3(0, 0.50, 1.7115), Vector3.ZERO, 0.32)
	Items.emblem(t, PackedVector2Array([Vector2(-0.66, -0.20), Vector2(0.66, -0.20), Vector2(0.56, 0.20), Vector2(-0.56, 0.20)]), DARK, Vector3(0, 0.96, 1.53),
			Vector3.ZERO, 0.045, 0.03)
	_teeth(t, Vector3(-0.56, 1.16, 1.565), Vector3(0.56, 1.16, 1.565), 6, 0.20)
	_teeth(t, Vector3(-0.62, 0.77, 1.565), Vector3(0.62, 0.77, 1.565), 6, -0.16)
	RoadProps.scowl(t, Vector3(0, 1.58, 1.36), 0.56, 0.32, dark)
	# The spanner.
	t.push(Vector3(0, 0.95, 1.74), Vector3(0, 0, -7))
	Items.block(t, Vector3.ZERO, Vector3(1.76, 0.17, 0.12), Paint.STEEL, 0.04)
	for s: float in [-1.0, 1.0]:
		var jaw := Items.disc(0.27, 0.0, 14)
		jaw = Geometry2D.clip_polygons(jaw, Items.shifted(Items.rect(0.34, 0.19), Vector2(0.20, 0.0)))[0]
		Items.slab(t, Items.shifted(jaw, Vector2(1.02 * s, 0), 18.0 if s > 0.0 else 198.0), 0.13, Paint.STEEL, 0.035)
	t.pop()
	# The sign on the roof: it mends.
	Items.block(t, Vector3(-0.50, 2.20, -0.02), Vector3(0.18, 0.20, 0.18), Paint.NAVY, 0.04)
	Items.slab(t, Items.disc(0.46, 0.0, 20), 0.16, Paint.WHITE, 0.04, Vector3(-0.50, 2.70, 0.0))
	Items.decal(t, Items.plus(0.66, 0.36), Paint.GREEN, Vector3(-0.50, 2.70, 0.082), Vector3.ZERO, true)
	Items.decal(t, Items.plus(0.66, 0.36), Paint.GREEN, Vector3(-0.50, 2.70, -0.082), Vector3(0, 180, 0), true)
	# The crane, with its hook out in front.
	Items.block(t, Vector3(0.36, 1.50, -1.12), Vector3(0.66, 0.60, 0.70), Paint.YELLOW, 0.09)
	var foot := Vector3(0.36, 1.66, -1.10)
	var tip := Vector3(0.62, 3.26, 0.40)
	var way := (tip - foot).normalized()
	var side := way.cross(Vector3.BACK).normalized()
	t._stack.push_back(t.at)
	t.at = t.at * Transform3D(Basis(side, way, side.cross(way)), foot)
	var long := foot.distance_to(tip)
	Items.block(t, Vector3(0, long * 0.5, 0), Vector3(0.26, long, 0.26), Paint.YELLOW, 0.05)
	for k in 5:
		Items.decal(t, PackedVector2Array([Vector2(-0.10, -0.12), Vector2(0.10, 0.02), Vector2(0.10, 0.16), Vector2(-0.10, 0.02)]), Paint.INK,
				Vector3(0, 0.34 + k * 0.40, 0.1315))
	t.at = t._stack.pop_back()
	t.push(tip, Vector3(0, 90, 90))
	t.lathe(PackedVector2Array([Vector2(0.0, -0.18), Vector2(0.21, -0.18), Vector2(0.21, 0.18), Vector2(0, 0.18)]), Paint.NAVY, 12)
	t.pop()
	Items.rope(t, PackedVector3Array([tip + Vector3(0, 0, 0.18), tip + Vector3(0, -0.52, 0.20)]), 0.035, Paint.INK, 5, Items.OPEN)
	Items.block(t, tip + Vector3(0, -0.56, 0.20), Vector3(0.20, 0.18, 0.18), Paint.RED, 0.05)
	Items.rope(t, Items.curve([tip + Vector3(0, -0.64, 0.20), tip + Vector3(0.0, -0.78, 0.20), tip + Vector3(0.17, -0.94, 0.20), tip + Vector3(0.0, -1.10, 0.20),
			tip + Vector3(-0.18, -0.98, 0.20), tip + Vector3(-0.17, -0.86, 0.20)], 2), [0.06, 0.07, 0.08, 0.075, 0.05, 0.02], Paint.STEEL, 8)


## The mother of all couriers. Centred on its hull; the eye and the rotors are separate.
static func _carrier(t: Toy) -> void:
	Items.block(t, Vector3.ZERO, Vector3(3.20, 1.20, 2.40), Paint.KRAFT, 0.32)
	Items.block(t, Vector3(0, -0.10, 0), Vector3(3.30, 0.30, 2.50), Paint.YELLOW, 0.09)
	for side in 4:
		t.push(Vector3.ZERO, Vector3(0, 90 * side, 0))
		var w := 2.60 if side % 2 == 0 else 1.80
		Items.stripes(t, w, 0.22, Vector3(0, -0.10, 1.2515 if side % 2 == 0 else 1.6515), Vector3.ZERO, 0.36)
		t.pop()
	Items.block(t, Vector3(0, 0.62, -0.10), Vector3(2.40, 0.34, 1.80), Paint.NAVY, 0.13)
	Items.decal(t, RoadProps.mark(1.30), Paint.WHITE, Vector3(0, 0.7915, 0.42), Vector3(-90, 0, 0))
	# The bridge. Someone is home, which says how big all this is.
	Items.block(t, Vector3(0, 1.02, -0.45), Vector3(1.36, 0.52, 0.76), Paint.KRAFT_LIGHT, 0.09)
	Items.block(t, Vector3(0, 1.32, -0.45), Vector3(1.52, 0.12, 0.92), Paint.RED_DARK, 0.045)
	for k in 5:
		Items.decal(t, Items.rect(0.16, 0.20), Color("fff0a8"), Vector3((k - 2) * 0.25, 1.04, -0.068), Vector3.ZERO, true)
	Items.rope(t, PackedVector3Array([Vector3(-0.46, 1.36, -0.56), Vector3(-0.46, 2.02, -0.56)]), 0.035, Paint.STEEL, 5, Items.OPEN)
	Items.slab(t, PackedVector2Array([Vector2(0, 0.17), Vector2(0.62, 0.02), Vector2(0, -0.15)]), 0.05, Paint.RED, 0.015, Vector3(-0.44, 1.86, -0.56))
	t.gloss = 0.8
	t.lathe(PackedVector2Array([Vector2(0.13, 1.37), Vector2(0.13, 1.44), Vector2(0.10, 1.45), Vector2(0.09, 1.57), Vector2(0, 1.63)]),
			[Paint.INK, Paint.INK, Paint.RED, Paint.RED], 10, Vector3(0.46, 0, -0.40))
	t.gloss = 0.0
	# The socket, and a brow like a garage door.
	t.push(CARRIER_EYE, Vector3(90, 0, 0))
	t.lathe(PackedVector2Array([Vector2(0.98, -0.30), Vector2(0.98, 0.10), Vector2(0.92, 0.20), Vector2(0.76, 0.24), Vector2(0.70, 0.16), Vector2(0.66, -0.05)]),
			[Paint.NAVY, Paint.NAVY, Paint.STEEL_DARK, Paint.INK, Paint.INK], 26)
	t.pop()
	for s: float in [-1.0, 1.0]:
		Items.block(t, CARRIER_EYE + Vector3(0.50 * s, 0.70, 0.36), Vector3(1.12, 0.40, 0.62), Paint.RED, 0.11, Vector3(0, 0, 17.0 * s))
		# Windows beside it, too small for the size of it.
		for k in 2:
			Items.decal(t, Items.rect(0.15, 0.20), Color("fff0a8"), Vector3((1.12 + k * 0.24) * s, 0.27, 1.2015), Vector3.ZERO, true)
	# Arms, motors, and rings that keep the fingers of the curious.
	for at: Vector3 in CARRIER_ROTORS:
		var s := signf(at.x)
		var f := signf(at.z)
		Items.rope(t, PackedVector3Array([Vector3(1.30 * s, 0.28, 0.75 * f), Vector3(at.x, 0.50, at.z)]), 0.17, Paint.NAVY, 8, Items.OPEN)
		t.lathe(PackedVector2Array([Vector2(0, 0.24), Vector2(0.20, 0.24), Vector2(0.29, 0.34), Vector2(0.29, 0.56), Vector2(0.29, 0.68), Vector2(0.24, 0.92),
				Vector2(0, 0.96)]), [Paint.INK, Paint.INK, Paint.NAVY, Paint.YELLOW, Paint.NAVY, Paint.NAVY], 12, Vector3(at.x, 0, at.z))
		t.torus(at, 1.00, 0.075, Paint.YELLOW, 0, 360, 22, 5)
		for a: float in [0.0, PI * 0.5]:
			var d := Vector3(cos(a), 0, sin(a)) * 0.98
			t.ink = false
			Items.rope(t, PackedVector3Array([at + Vector3(0, -0.16, 0) - d, at + Vector3(0, -0.16, 0), at + Vector3(0, -0.16, 0) + d]), 0.035, Paint.NAVY, 4, Items.OPEN)
			t.ink = true
	# What it takes your parcels with.
	Items.block(t, Vector3(0, -0.72, 0.10), Vector3(1.90, 0.34, 1.50), Paint.NAVY, 0.10)
	for s: float in [-1.0, 1.0]:
		Items.rope(t, PackedVector3Array([Vector3(0.86 * s, -0.66, 0.62), Vector3(1.46 * s, -1.02, 0.98), Vector3(1.50 * s, -1.56, 1.10), Vector3(1.05 * s, -1.96, 1.16),
				Vector3(0.80 * s, -1.98, 1.16)]), [0.17, 0.16, 0.14, 0.11, 0.05], Paint.STEEL, 8)
		t.ball(Vector3(1.47 * s, -1.03, 0.98), Vector3.ONE * 0.22, Paint.YELLOW, 10, 7)
	# The hatch, open.
	t.push(Vector3(0, -0.86, 0.86), Vector3(16, 0, 0))
	Items.block(t, Vector3(0, -0.34, 0), Vector3(1.40, 0.66, 0.10), Paint.YELLOW, 0.035)
	Items.stripes(t, 1.28, 0.54, Vector3(0, -0.34, 0.0515), Vector3.ZERO, 0.40)
	t.pop()


static func _carrier_rotor(t: Toy) -> void:
	var arm := PackedVector2Array([Vector2(0.10, -0.08), Vector2(0.72, -0.18), Vector2(0.89, -0.12), Vector2(0.89, 0.12), Vector2(0.72, 0.18), Vector2(0.10, 0.08)])
	for k in 3:
		t.push(Vector3.ZERO, Vector3(0, 120 * k, 0))
		t.push(Vector3.ZERO, Vector3(-78, 0, 0))
		Items.slab(t, arm, 0.05, Paint.WHITE, 0.016)
		for side in 2:
			Items.decal(t, PackedVector2Array([Vector2(0.68, -0.155), Vector2(0.87, -0.105), Vector2(0.87, 0.105), Vector2(0.68, 0.155)]), Paint.RED,
					Vector3(0, 0, 0.0265 if side == 0 else -0.0265), Vector3(0 if side == 0 else 180, 0, 0))
		t.pop()
		t.pop()
	t.lathe(PackedVector2Array([Vector2(0.17, -0.08), Vector2(0.20, 0.0), Vector2(0.15, 0.11), Vector2(0, 0.15)]), Paint.NAVY, 10)


## One great eye, looking along +z. Centred on itself, so it can look wherever it likes.
static func _carrier_eye(t: Toy) -> void:
	var r := 0.70
	t.gloss = 0.5
	t.ball(Vector3.ZERO, Vector3.ONE * r, Color("fff1cf"), 20, 13)
	t.gloss = 0.0
	for ring: Array in [[43.0, Paint.RED_DARK, 1.012, 20], [37.0, Paint.RED, 1.024, 20], [25.0, Color("ff8a4a"), 1.036, 16], [17.0, Paint.INK, 1.048, 14]]:
		Items.drape(t, Items.disc(ring[0], 0.0, ring[3]), ring[1], Items.on_ball(Vector3.ZERO, Vector3.ONE * r * ring[2]), Vector2(11, 11))
	Items.drape(t, Items.shifted(Items.disc(8.0, 7.0, 9), Vector2(-14, 16)), Paint.WHITE, Items.on_ball(Vector3.ZERO, Vector3.ONE * r * 1.060), Vector2(11, 11), true)


## Everything you refused, in a heap, on two legs.
static func _sender(t: Toy) -> void:
	var light := Paint.KRAFT_LIGHT
	var mid := Paint.KRAFT
	var deep := Color("bd8a50")
	t.ink = false
	Items.block(t, Vector3(0, 2.35, -0.25), Vector3(2.60, 2.70, 1.20), Items.DUSK, 0.10)
	t.ink = true
	# Legs.
	parcel(t, Vector3(-0.98, 0.32, 0.26), Vector3(1.12, 0.62, 1.34), Vector3(0, 9, 0), deep, "label:0.22:-0.06:0.42")
	parcel(t, Vector3(1.00, 0.32, 0.22), Vector3(1.10, 0.62, 1.34), Vector3(0, -7, 0), mid, "glass:-0.28:-0.02:0.46")
	parcel(t, Vector3(-0.92, 0.94, 0.0), Vector3(0.94, 0.70, 0.96), Vector3(0, -6, 3), light)
	parcel(t, Vector3(0.92, 0.94, 0.0), Vector3(0.94, 0.70, 0.96), Vector3(0, 7, -3), deep)
	# The belly says what this is about.
	parcel(t, Vector3(0.0, 1.80, 0.36), Vector3(2.02, 1.36, 1.40), Vector3(-6, 0, -2), light)
	for p in hand(1.08):
		Items.decal(t, p, Paint.RED, Vector3(0.02, 1.52, 1.112), Vector3(-6, 0, 5))
	parcel(t, Vector3(-1.34, 2.02, 0.0), Vector3(0.84, 0.92, 1.10), Vector3(0, 9, 5), deep, "up:-0.06:0.02:0.56")
	parcel(t, Vector3(1.34, 2.02, 0.0), Vector3(0.84, 0.92, 1.10), Vector3(0, -8, -6), Paint.TEAL, "", Paint.YELLOW)
	# Letters that never got out.
	for l: Array in [[Vector3(-0.98, 2.62, 0.62), 28.0], [Vector3(1.06, 2.55, 0.62), -34.0], [Vector3(-1.98, 2.50, 0.30), 64.0], [Vector3(-0.30, 4.62, -0.40), 16.0],
			[Vector3(1.20, 1.36, 0.52), -70.0]]:
		_letter(t, l[0], 0.52, 0.42, l[1] + 180.0)
	parcel(t, Vector3(-2.02, 3.62, -0.30), Vector3(0.46, 0.36, 0.46), Vector3(0, 24, -12), mid)
	parcel(t, Vector3(0.98, 3.72, 0.20), Vector3(0.44, 0.34, 0.40), Vector3(0, -20, 6), Paint.PINK, "", Paint.WHITE)
	# Shoulders.
	parcel(t, Vector3(-1.36, 3.00, 0.0), Vector3(1.40, 1.10, 1.36), Vector3(0, 7, 9), mid, "stamp:-0.34:0.12:0.44")
	parcel(t, Vector3(1.36, 2.98, 0.0), Vector3(1.40, 1.10, 1.36), Vector3(0, -6, -8), light)
	parcel(t, Vector3(0.05, 3.40, -0.62), Vector3(1.70, 1.30, 0.90), Vector3(8, 0, 2), deep)
	parcel(t, Vector3(-0.66, 4.24, -0.62), Vector3(0.80, 0.56, 0.70), Vector3(0, 14, -6), Paint.PAPER, "", Paint.RED)
	parcel(t, Vector3(0.62, 4.22, -0.70), Vector3(0.92, 0.50, 0.70), Vector3(0, -10, 5), mid)
	# The goose was never going to stay in its box.
	parcel(t, Vector3(-1.56, 3.78, -0.04), Vector3(0.86, 0.56, 0.86), Vector3(0, 16, 8), light, "no:0.22:-0.02:0.26")
	t.push(Vector3(-1.62, 3.58, -0.02), Vector3(0, 12, 6), Vector3.ONE * 1.25)
	Items.goose_neck(t)
	t.pop()
	# Other things nobody wanted.
	t.push(Vector3(1.56, 3.62, 0.02), Vector3(6, -14, -13), Vector3.ONE * 1.12)
	t.gloss = 0.4
	t.dome(Vector3.ZERO, Vector3(0.44, 0.42, 0.46), Paint.YELLOW, 14, 4)
	t.lathe(PackedVector2Array([Vector2(0.38, -0.03), Vector2(0.55, -0.04), Vector2(0.56, 0.0), Vector2(0.42, 0.07)]), Paint.YELLOW, 14)
	t.gloss = 0.0
	Items.rope(t, Items.arc(Vector3.ZERO, Vector3(0, 0, 0.46), Vector3(0, 0.43, 0), 22, 158, 6), 0.075, Paint.ORANGE, 6, Items.OPEN)
	t.pop()
	t.push(Vector3(1.02, 1.20, 0.96), Vector3(-8, -10, -150), Vector3.ONE * 0.80)
	Items.horseshoe(t)
	t.pop()
	for lean: float in [38.0, -52.0]:
		Items.slab(t, Toy.round_rect(0.84, 0.25, 0.12, 3), 0.06, Color("f3b184"), 0.02, Vector3(1.50, 2.98, 0.74 + 0.0004 * lean), Vector3(0, -6, lean))
	t.push(Vector3(1.40, 4.62, -0.86), Vector3(-6, -8, -14), Vector3.ONE * 1.05)
	Items._flyers(t)
	t.pop()
	_sender_head(t)


static func _sender_head(t: Toy) -> void:
	t.push(HEAD, Vector3(HEAD_TILT, 0, 0), Vector3.ONE * HEAD_SIZE)
	t.ink = false
	Items.block(t, Vector3(0, 0.10, -0.02), Vector3(1.40, 1.10, 1.00), DARK, 0.05)
	Items.block(t, Vector3(0, -0.72, -0.06), Vector3(1.08, 0.70, 0.80), DARK, 0.05)
	t.ink = true
	# What looks out between the boxes.
	for s: float in [-1.0, 1.0]:
		for ring: Array in [[1.26, Paint.ORANGE, 0.484], [1.0, Paint.YELLOW, 0.492], [0.58, Color("fffbe0"), 0.500]]:
			var eye := PackedVector2Array()
			for q: Vector2 in [Vector2(-0.24, -0.14), Vector2(0.20, -0.16), Vector2(0.28, 0.0), Vector2(0.27, 0.22), Vector2(-0.24, 0.06)]:
				eye.append(Vector2(q.x * s, q.y) * ring[0])
			Items.decal(t, eye, ring[1], Vector3(0.42 * s, 0.05, ring[2]), Vector3.ZERO, true)
		parcel(t, Vector3(0.48 * s, 0.50, 0.40), Vector3(1.04, 0.36, 0.52), Vector3(0, -4 * s, 15 * s), Paint.KRAFT if s > 0.0 else Color("bd8a50"))
		parcel(t, Vector3(0.68 * s, -0.40, 0.36), Vector3(0.64, 0.42, 0.58), Vector3(0, 9 * s, -4 * s), Paint.KRAFT_LIGHT if s > 0.0 else Paint.KRAFT,
				"label:0.05:-0.04:0.28" if s < 0.0 else "bars:0.02:-0.04:0.32")
		# Two mailing tubes make a fine pair of horns.
		Items.rope(t, PackedVector3Array([Vector3(0.52 * s, 0.98, -0.12), Vector3(0.70 * s, 1.30, -0.16), Vector3(0.86 * s, 1.60, -0.20), Vector3(0.90 * s, 1.68, -0.21)]),
				0.16, [Paint.KRAFT_LIGHT, Color("d9b27a"), Paint.RED], 12, Items.FLAT)
	parcel(t, Vector3(0, -0.14, 0.50), Vector3(0.28, 0.56, 0.38), Vector3(0, 0, 2), Paint.KRAFT)
	parcel(t, Vector3(0, 0.90, 0.0), Vector3(1.52, 0.48, 1.06), Vector3(0, 3, -2), Paint.KRAFT_LIGHT)
	# It is somebody's birthday.
	t.push(Vector3(0.08, 1.10, 0.16), Vector3(10, 0, -11))
	t.lathe(PackedVector2Array([Vector2(0.29, 0.0), Vector2(0.275, 0.05), Vector2(0.18, 0.30), Vector2(0.145, 0.40), Vector2(0.02, 0.74)]),
			[Paint.YELLOW, Paint.PINK, Paint.WHITE, Paint.PINK], 14)
	t.ball(Vector3(0, 0.79, 0), Vector3.ONE * 0.11, Paint.YELLOW, 9, 6)
	t.pop()
	# The mouth: a fire, and teeth made of letters.
	Items.decal(t, Items.rect(1.06, 0.66), Paint.RED_DARK, Vector3(0, -0.86, 0.360), Vector3.ZERO, true)
	Items.decal(t, Toy.round_rect(0.88, 0.50, 0.20, 3), Paint.ORANGE, Vector3(0, -0.92, 0.368), Vector3.ZERO, true)
	Items.decal(t, Toy.round_rect(0.56, 0.30, 0.13, 3), Paint.YELLOW, Vector3(0, -0.98, 0.376), Vector3.ZERO, true)
	Items.block(t, Vector3(0, -0.54, 0.40), Vector3(1.10, 0.12, 0.46), Color("bd8a50"), 0.03)
	for k in 4:
		_letter(t, Vector3((k - 1.5) * 0.30, -0.56, 0.62 - 0.02 * (k % 2)), 0.27, 0.32 if k % 2 == 0 else 0.25, 0.0)
	t.pop()


## A letter for a tooth: it hangs by its top edge, or stands on it with `turn` at 180.
static func _letter(t: Toy, at: Vector3, w: float, h: float, turn: float) -> void:
	t.push(at, Vector3(0, 0, turn))
	Items.slab(t, PackedVector2Array([Vector2(-w, 0) * 0.5, Vector2(w, 0) * 0.5, Vector2(w * 0.5, -h * 0.55), Vector2(0, -h), Vector2(-w * 0.5, -h * 0.55)]), 0.06,
			Paint.WHITE, 0.015)
	Items.decal(t, PackedVector2Array([Vector2(-w * 0.42, -h * 0.10), Vector2(-w * 0.32, -h * 0.10), Vector2(0, -h * 0.42), Vector2(w * 0.32, -h * 0.10),
			Vector2(w * 0.42, -h * 0.10), Vector2(0, -h * 0.56)]), Color("b9c2d6"), Vector3(0, 0, 0.0315))
	t.pop()


## The lower jaw, from the hinge forward. At rest the mouth is half open.
static func _sender_jaw(t: Toy) -> void:
	t.push(Vector3.ZERO, Vector3(HEAD_TILT, 0, 0), Vector3.ONE * HEAD_SIZE)
	parcel(t, Vector3(0, -0.78, 0.50), Vector3(1.28, 0.24, 1.02), Vector3.ZERO, Paint.KRAFT)
	for s: float in [-1.0, 1.0]:
		Items.block(t, Vector3(0.60 * s, -0.60, 0.46), Vector3(0.13, 0.34, 0.96), Color("bd8a50"), 0.03)
		Items.block(t, Vector3(0.63 * s, -0.34, 0.02), Vector3(0.15, 0.82, 0.28), Paint.KRAFT, 0.035)
	parcel(t, Vector3(0, -0.66, 0.98), Vector3(1.34, 0.42, 0.16), Vector3(-4, 0, 0), Paint.KRAFT_LIGHT, "no:-0.42:-0.02:0.24,mark:0.38:-0.02:0.36")
	# A tongue of red tape.
	Items.rope(t, PackedVector3Array([Vector3(0.05, -0.60, 0.10), Vector3(0.05, -0.52, 0.55), Vector3(0.06, -0.42, 0.93), Vector3(0.07, -0.49, 1.12),
			Vector3(0.08, -0.76, 1.16)]), 0.18, Color("ff6b74"), 8, Items.ROUND, 0.30)
	for k in 4:
		if k != 2:
			_letter(t, Vector3((k - 1.5) * 0.33, -0.48, 1.0), 0.27, 0.27 if k % 2 == 0 else 0.21, 180.0)
	t.pop()


## The right arm, hanging from the shoulder at the origin; mirror x for the left one.
static func _sender_arm(t: Toy) -> void:
	parcel(t, Vector3(0.16, -0.04, 0.0), Vector3(1.00, 0.90, 1.10), Vector3(0, -5, -9), Color("bd8a50"))
	parcel(t, Vector3(0.24, -0.84, 0.02), Vector3(0.72, 0.80, 0.76), Vector3(0, 8, 3), Paint.KRAFT_LIGHT)
	Items.block(t, Vector3(0.25, -1.24, 0.05), Vector3(0.80, 0.20, 0.84), Paint.RED, 0.035, Vector3(0, 6, 2))
	parcel(t, Vector3(0.26, -1.70, 0.10), Vector3(0.90, 0.84, 0.92), Vector3(0, -7, -2), Paint.KRAFT, "bars:0:-0.10:0.50")
	Items.block(t, Vector3(0.26, -2.10, 0.14), Vector3(0.98, 0.17, 1.00), Paint.YELLOW, 0.035)
	Items.stripes(t, 0.90, 0.13, Vector3(0.26, -2.10, 0.6415), Vector3.ZERO, 0.24)
	# The fist.
	parcel(t, Vector3(0.24, -2.60, 0.22), Vector3(1.24, 0.92, 1.18), Vector3(0, 4, 0), Paint.KRAFT_LIGHT)
	for k in 4:
		var x := 0.24 + (k - 1.5) * 0.32
		Items.block(t, Vector3(x, -2.54 - 0.02 * (k % 2), 0.92), Vector3(0.30, 0.50, 0.34), Paint.KRAFT if k % 2 == 0 else Color("bd8a50"), 0.05,
				Vector3(-6, 0, 2.0 * (k - 1.5)))
		Items.decal(t, Items.rect(0.30, 0.09), Paint.RED, Vector3(x, -2.44 - 0.02 * (k % 2), 1.108), Vector3(-6, 0, 2.0 * (k - 1.5)))
	Items.block(t, Vector3(-0.46, -2.66, 0.66), Vector3(0.34, 0.36, 0.66), Paint.KRAFT, 0.055, Vector3(0, 16, 0))


# --- 1: the Forklift -----------------------------------------------------------------------------------------------------------------

static func _forklift(t: Toy) -> void:
	for s: float in [-1.0, 1.0]:
		_wheel(t, Vector3(1.12 * s, 0.54, 0.30), 0.54, 0.40, Paint.YELLOW)
		_wheel(t, Vector3(1.02 * s, 0.42, -1.15), 0.42, 0.34, Paint.YELLOW)
	# The body, with a mouth full of radiator.
	Items.block(t, Vector3(0, 0.86, -0.32), Vector3(1.90, 0.98, 2.30), Paint.YELLOW, 0.15)
	Items.block(t, Vector3(0, 0.44, 0.82), Vector3(1.86, 0.34, 0.30), Paint.YELLOW, 0.06)
	Items.stripes(t, 1.74, 0.24, Vector3(0, 0.44, 0.9715), Vector3.ZERO, 0.30)
	Items.emblem(t, PackedVector2Array([Vector2(-0.60, -0.19), Vector2(0.60, -0.19), Vector2(0.50, 0.19), Vector2(-0.50, 0.19)]), Paint.INK, Vector3(0, 0.90, 0.83),
			Vector3.ZERO, 0.0, 0.02)
	_teeth(t, Vector3(-0.49, 1.09, 0.856), Vector3(0.49, 1.09, 0.856), 5, 0.20)
	_teeth(t, Vector3(-0.56, 0.71, 0.854), Vector3(0.56, 0.71, 0.854), 6, -0.13)
	# Its counterweight is a parcel nobody came for.
	parcel(t, Vector3(0, 1.62, -1.22), Vector3(1.86, 0.90, 0.72), Vector3.ZERO, Paint.KRAFT)
	t.gloss = 0.4
	Items.rope(t, PackedVector3Array([Vector3(-0.46, 2.26, -1.20), Vector3(0.46, 2.26, -1.20)]), 0.20, Paint.RED, 10)
	t.gloss = 0.0
	# The driver.
	t.push(Vector3(0, 0.98, -0.26), Vector3.ZERO, Vector3.ONE * 1.42)
	People._red(t)
	t.part = 0.0
	t.dome(Vector3(0, 0.97, 0.0), Vector3(0.20, 0.15, 0.20), Paint.NAVY, 10, 3)
	Items.block(t, Vector3(0, 0.99, 0.20), Vector3(0.28, 0.04, 0.16), Paint.NAVY, 0.015, Vector3(12, 0, 0))
	t.pop()
	Items.block(t, Vector3(0, 1.44, 0.46), Vector3(1.60, 0.30, 0.46), Paint.NAVY, 0.08)
	t.push(Vector3(0, 1.62, 0.22), Vector3(38, 0, 0))
	t.torus(Vector3.ZERO, 0.32, 0.055, Paint.INK, 0, 360, 14, 5)
	t.pop()
	# The cage over his head.
	for s: float in [-1.0, 1.0]:
		for z: float in [0.56, -0.94]:
			Items.rope(t, PackedVector3Array([Vector3(0.86 * s, 1.30, z), Vector3(0.94 * s, 2.80, z * 0.94)]), 0.075, Paint.NAVY, 6, Items.OPEN)
		Items.block(t, Vector3(0.98 * s, 2.84, -0.14), Vector3(0.18, 0.16, 1.80), Paint.NAVY, 0.05)
	for k in 4:
		Items.block(t, Vector3(0, 2.84, -0.92 + k * 0.36), Vector3(1.84, 0.10, 0.19), Paint.YELLOW, 0.035)
	# Its eyes sit on the roof, where they can see over the load.
	Items.block(t, Vector3(0, 2.88, 0.66), Vector3(2.16, 0.26, 0.34), Paint.NAVY, 0.07)
	Items.stripes(t, 0.62, 0.16, Vector3(0, 2.88, 0.8315), Vector3.ZERO, 0.20, Paint.YELLOW)
	RoadProps.scowl(t, Vector3(0, 3.12, 0.70), 0.68, 0.33, Paint.RED)
	t.gloss = 0.8
	t.lathe(PackedVector2Array([Vector2(0.15, 2.98), Vector2(0.15, 3.05), Vector2(0.12, 3.06), Vector2(0.11, 3.20), Vector2(0, 3.28)]),
			[Paint.INK, Paint.INK, Paint.ORANGE, Paint.ORANGE], 10, Vector3(0, 0, 0.66))
	t.gloss = 0.0


## The mast and the fork, in front of the body. It can go up and down.
static func _fork(t: Toy) -> void:
	for s: float in [-1.0, 1.0]:
		Items.block(t, Vector3(0.70 * s, 1.02, 1.02), Vector3(0.15, 1.92, 0.18), Paint.STEEL_DARK, 0.04)
		Items.block(t, Vector3(0.70 * s, 0.52, 1.17), Vector3(0.24, 0.90, 0.12), Paint.STEEL, 0.035)
		Items.block(t, Vector3(0.70 * s, 0.09, 1.70), Vector3(0.26, 0.08, 1.10), Paint.STEEL, 0.03)
		Items.block(t, Vector3(0.70 * s, 0.09, 2.18), Vector3(0.27, 0.085, 0.26), Paint.RED, 0.03)
	for y: float in [0.34, 0.72]:
		Items.block(t, Vector3(0, y, 1.10), Vector3(1.70, 0.13, 0.12), Paint.STEEL_DARK, 0.035)
	Items.block(t, Vector3(0, 1.94, 1.02), Vector3(1.62, 0.14, 0.20), Paint.STEEL_DARK, 0.04)


## One crate of the stack. Origin at its bottom.
static func _crate(t: Toy) -> void:
	Items.block(t, Vector3(0, 0.475, 0), Vector3(2.34, 0.90, 1.06), Paint.KRAFT, 0.03)
	for s: float in [-1.0, 1.0]:
		Items.block(t, Vector3(1.10 * s, 0.475, 0), Vector3(0.22, 0.95, 1.14), Paint.WOOD, 0.04)
		Items.block(t, Vector3(0, 0.475 + 0.385 * s, 0), Vector3(2.02, 0.17, 1.13), Paint.WOOD, 0.035)
	# The gaps between the boards.
	for face in 2:
		t.push(Vector3(0, 0.475, 0), Vector3(0, 180 * face, 0))
		for y: float in [-0.10, 0.10]:
			Items.decal(t, Items.rect(1.98, 0.030), Paint.KRAFT_DARK, Vector3(0, y, 0.5315))
		Items.decal(t, Items.disc(0.27, 0.0, 14), Paint.RED, Vector3(0, 0, 0.533))
		Items.decal(t, Items.shifted(RoadProps.mark(0.40), Vector2.ZERO), Paint.WHITE, Vector3(0, 0, 0.5345))
		for s: float in [-1.0, 1.0]:
			for y: float in [-0.385, 0.385]:
				Items.decal(t, Items.disc(0.036, 0.0, 6), LINE, Vector3(1.10 * s, y, 0.5715))
		t.pop()


# --- parcels, for everything that is made of them ------------------------------------------------------------------------------------

## A cardboard box with tape over the top and whatever is printed on the front: "hand", "glass", "up", "bars", "label", "stamp", "no",
## "mark", or several, each at its own place in the box's front ("hand:0.1:0.2").
static func parcel(t: Toy, at: Vector3, size: Vector3, turn := Vector3.ZERO, paint := Paint.KRAFT, prints := "", tape := Paint.TAPE) -> void:
	t.push(at, turn)
	Items.block(t, Vector3.ZERO, size, paint, minf(0.055, size[size.min_axis_index()] * 0.14))
	var h := size * 0.5
	var w := clampf(size.x * 0.17, 0.09, 0.20)
	Items.decal(t, Items.rect(w, size.z - 0.08), tape, Vector3(0, h.y + 0.002, 0), Vector3(-90, 0, 0))
	Items.decal(t, Items.rect(w, size.y * 0.30), tape, Vector3(0, h.y * 0.62, h.z + 0.002))
	for print_ in prints.split(",", false):
		var bits := print_.split(":")
		var where := Vector2(float(bits[1]), float(bits[2])) if bits.size() > 2 else Vector2.ZERO
		_print(t, bits[0], Vector3(where.x, where.y, h.z + 0.005), float(bits[3]) if bits.size() > 3 else minf(size.x, size.y) * 0.62)
	t.pop()


static func _print(t: Toy, what: String, at: Vector3, k: float) -> void:
	match what:
		"hand":
			for p in hand(k):
				Items.decal(t, p, Paint.RED, at)
		"up":
			for x: float in [-0.24, 0.24]:
				Items.decal(t, Items.arrow(k * 0.42, k * 0.70), Paint.INK, at + Vector3(x * k, k * 0.08, 0))
			Items.decal(t, Items.rect(k * 0.92, k * 0.09), Paint.INK, at + Vector3(0, -k * 0.40, 0))
		"glass":
			var g := PackedVector2Array()
			for q: Vector2 in [Vector2(-0.30, 0.5), Vector2(0.30, 0.5), Vector2(0.26, 0.12), Vector2(0.06, -0.06), Vector2(0.06, -0.38), Vector2(0.24, -0.5),
					Vector2(-0.24, -0.5), Vector2(-0.06, -0.38), Vector2(-0.06, -0.06), Vector2(-0.26, 0.12)]:
				g.append(q * k)
			Items.decal(t, g, Paint.RED, at)
		"bars":
			Items.decal(t, Items.rect(k, k * 0.62), Paint.PAPER, at)
			for b: Vector2 in [Vector2(-0.38, 0.08), Vector2(-0.24, 0.04), Vector2(-0.10, 0.10), Vector2(0.06, 0.04), Vector2(0.20, 0.08), Vector2(0.36, 0.06)]:
				Items.decal(t, Items.rect(b.y * k, k * 0.46), Paint.INK, at + Vector3(b.x * k, 0, 0.003))
		"label":
			Items.decal(t, Items.rect(k, k * 0.66), Paint.PAPER, at)
			for row in 3:
				Items.decal(t, Items.rect(k * [0.7, 0.5, 0.6][row], k * 0.08), Paint.INK if row == 0 else Paint.STEEL,
						at + Vector3(-k * [0.08, 0.18, 0.13][row], k * (0.18 - row * 0.18), 0.003))
		"stamp":
			Items.decal(t, Items.rect(k * 0.80, k), Paint.WHITE, at)
			Items.decal(t, Items.rect(k * 0.62, k * 0.82), Paint.TEAL, at + Vector3(0, 0, 0.003))
			Items.decal(t, Toy.star(5, k * 0.26, k * 0.12), Paint.YELLOW, at + Vector3(0, 0, 0.006))
		"no":
			for lean: float in [45.0, -45.0]:
				Items.decal(t, Items.shifted(Items.rect(k * 1.1, k * 0.22), Vector2.ZERO, lean), Paint.RED, at + Vector3(0, 0, 0.001 if lean > 0.0 else 0.0))
		"mark":
			Items.decal(t, RoadProps.mark(k), Paint.NAVY, at)


## The oldest stamp there is: a hand that points back where it came from.
static func hand(k: float) -> Array:
	var out := []
	for shape: Array in [[Vector2(0.50, 0.17), Vector2(0.50, -0.27), Vector2(0.36, -0.27), Vector2(0.36, 0.17)],
			[Vector2(0.33, 0.14), Vector2(0.33, -0.24), Vector2(0.10, -0.30), Vector2(-0.06, -0.28), Vector2(-0.09, -0.21), Vector2(-0.13, -0.10), Vector2(-0.12, 0.01),
			Vector2(-0.46, 0.02), Vector2(-0.50, 0.07), Vector2(-0.46, 0.13), Vector2(-0.06, 0.14), Vector2(-0.10, 0.22), Vector2(-0.06, 0.28), Vector2(0.02, 0.27),
			Vector2(0.12, 0.17)]]:
		var p := PackedVector2Array()
		for q: Vector2 in shape:
			p.append(q * k)
		out.append(p)
	return out
