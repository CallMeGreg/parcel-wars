class_name RoadProps
## What stands on the road, rolls along it or flies over it. Things on the ground have their origin on it, in the middle. Things in the
## air (courier, helicopter, thief, ball, rocket, bombs, the small parcel) have it in the middle of their body.

const HAS := ["gate_blue", "gate_red", "gate_small", "wall", "wall_end", "roller_body", "roller_drum", "coin_crate", "coin",
	"courier_body", "courier_rotor", "parcel_small", "copter_body", "copter_blue_body", "copter_rotor", "copter_tail",
	"goose", "ball", "rocket", "bomb_parcel", "thief", "thief_rotor"]

## Where the loose parts go.
const ROLLER_DRUM := Vector3(0, 0.85, 0.55)  ## turns around x, radius 0.85
const ROTORS := [Vector3(-0.55, 0.32, -0.45), Vector3(0.55, 0.32, -0.45), Vector3(-0.55, 0.32, 0.45), Vector3(0.55, 0.32, 0.45)]
const COURIER_PARCEL := Vector3(0, -0.62, 0)
const COPTER_ROTOR := Vector3(0, 0.62, 0)  ## turns around y
const COPTER_TAIL := Vector3(0.10, 0.36, -1.16)  ## turns around x; for the blue one, which faces -z: (-0.10, 0.36, 1.16)
const THIEF_ROTOR := Vector3(0, 0.66, 0)
const THIEF_HOLDS := Vector3(0, -1.20, 0)  ## where the ground of a crate at 0.55 of its size belongs

const CONCRETE := Color("cfd3df")
const LINE := Items.LINE


static func build(t: Toy, name: String) -> void:
	match name:
		"gate_blue": _gate(t, Paint.BLUE, Paint.BLUE_DARK, Paint.BLUE_LIGHT)
		"gate_red": _gate(t, Paint.RED, Paint.RED_DARK, Paint.RED_LIGHT)
		"gate_small": _gate_small(t)
		"wall": _wall(t)
		"wall_end": _wall_end(t)
		"roller_body": _roller(t)
		"roller_drum": _drum(t)
		"coin_crate": _coin_crate(t)
		"coin": _coin(t)
		"courier_body": _courier(t)
		"courier_rotor": _rotor(t, 0.36, Paint.NAVY, Paint.WHITE)
		"parcel_small": _parcel(t)
		"copter_body": _copter(t, Paint.RED, Paint.RED_DARK)
		"copter_blue_body":
			t.push(Vector3.ZERO, Vector3(0, 180, 0))
			_copter(t, Paint.BLUE, Paint.BLUE_DARK)
			t.pop()
		"copter_rotor": _copter_rotor(t)
		"copter_tail": _copter_tail(t)
		"goose": Items.goose(t)
		"ball": _ball(t)
		"rocket": _rocket(t)
		"bomb_parcel": _bomb(t)
		"thief": _thief(t)
		"thief_rotor": _rotor(t, 0.60, Paint.RED_DARK, Paint.WHITE)


# --- on the ground -------------------------------------------------------------------------------------------------------------------

## The frame of a gate. Lamps on ours, horns on theirs: the side can be told without the colour.
static func _gate(t: Toy, main: Color, dark: Color, light: Color) -> void:
	Items.block(t, Vector3(0, 1.47, 0), Vector3(2.30, 0.16, 0.17), main, 0.045)
	Items.decal(t, Items.rect(2.06, 0.035), light, Vector3(0, 1.495, 0.0865))
	for s: float in [-1.0, 1.0]:
		Items.block(t, Vector3(1.23 * s, 0.07, 0), Vector3(0.42, 0.15, 0.56), Paint.STEEL_DARK, 0.05)
		Items.block(t, Vector3(1.23 * s, 0.24, 0), Vector3(0.26, 0.22, 0.29), dark, 0.05)
		Items.block(t, Vector3(1.23 * s, 0.80, 0), Vector3(0.18, 1.20, 0.20), main, 0.05)
		Items.decal(t, Items.rect(0.035, 0.94), light, Vector3(1.23 * s - 0.03, 0.86, 0.1015))
		Items.block(t, Vector3(1.23 * s, 1.47, 0), Vector3(0.29, 0.25, 0.30), dark, 0.06)
		if main == Paint.RED:
			Items.rope(t, Items.curve([Vector3(1.24 * s, 1.56, 0), Vector3(1.36 * s, 1.70, 0), Vector3(1.33 * s, 1.92, 0.02)], 3), [0.095, 0.075, 0.012], Paint.CREAM, 8,
					Items.OPEN)
		else:
			t.gloss = 0.7
			t.ball(Vector3(1.23 * s, 1.69, 0), Vector3.ONE * 0.12, Paint.YELLOW, 10, 7)
			t.gloss = 0.0


## The light one, for a small number: bent out of a single pipe.
static func _gate_small(t: Toy) -> void:
	Items.rope(t, PackedVector3Array([Vector3(-1.19, 0.08, 0), Vector3(-1.19, 0.86, 0), Vector3(-1.15, 0.95, 0), Vector3(-1.06, 0.99, 0), Vector3(1.06, 0.99, 0),
			Vector3(1.15, 0.95, 0), Vector3(1.19, 0.86, 0), Vector3(1.19, 0.08, 0)]), 0.062, Paint.BLUE, 8, Items.OPEN)
	for s: float in [-1.0, 1.0]:
		Items.block(t, Vector3(1.19 * s, 0.05, 0), Vector3(0.22, 0.11, 0.50), Paint.BLUE_DARK, 0.04)
		Items.rope(t, PackedVector3Array([Vector3(1.19 * s, 0.34, 0), Vector3(1.19 * s, 0.50, 0)]), 0.088, Paint.BLUE_DARK, 8, Items.FLAT)


## One piece of a divider, a metre and a half along z. Open at both ends, so a row of them has no seams but the painted joint.
static func _wall(t: Toy) -> void:
	var side := PackedVector2Array([Vector2(0.125, 0.0), Vector2(0.125, 0.13), Vector2(0.078, 0.30), Vector2(0.066, 0.54), Vector2(0.045, 0.575)])
	var line := side.duplicate()
	for k in range(side.size() - 1, -1, -1):
		line.append(Vector2(-side[k].x, side[k].y))
	for part: Array in [[-0.75, -0.71, LINE], [-0.71, 0.75, CONCRETE]]:
		var v := PackedVector3Array()
		var n := PackedVector3Array()
		var tri := PackedInt32Array()
		for k in line.size() - 1:
			var d := line[k + 1] - line[k]
			var out := Vector3(d.y, -d.x, 0).normalized()
			for p: Vector2 in [line[k], line[k + 1]]:
				for z: float in [part[0], part[1]]:
					v.append(Vector3(p.x, p.y, z))
					n.append(out)
			var i := k * 4
			Items._tri(v, n, tri, i, i + 1, i + 2)
			Items._tri(v, n, tri, i + 1, i + 3, i + 2)
		t._add(v, n, part[2], tri)
	Items.rope(t, PackedVector3Array([Vector3(0, 0.79, -0.75), Vector3(0, 0.79, 0.75)]), 0.055, Paint.YELLOW, 8, Items.OPEN)
	Items.block(t, Vector3(0, 0.65, 0), Vector3(0.075, 0.22, 0.12), Paint.STEEL_DARK, 0.02)
	Items.rope(t, PackedVector3Array([Vector3(0, 0.79, -0.10), Vector3(0, 0.79, 0.10)]), 0.068, LINE, 8, Items.OPEN)


## Goes on the front end of a wall: its origin is where the wall stops.
static func _wall_end(t: Toy) -> void:
	t.push(Vector3(0, 0, -0.14))
	Items.block(t, Vector3(0, 0.06, 0), Vector3(0.62, 0.14, 0.60), Paint.STEEL_DARK, 0.045)
	Items.block(t, Vector3(0, 0.52, 0), Vector3(0.50, 0.92, 0.42), Paint.YELLOW, 0.06)
	Items.stripes(t, 0.42, 0.78, Vector3(0, 0.55, 0.2115), Vector3.ZERO, 0.30)
	Items.stripes(t, 0.42, 0.32, Vector3(0, 0.9815, 0), Vector3(-90, 0, 0), 0.30)
	t.gloss = 0.8
	t.lathe(PackedVector2Array([Vector2(0.13, 0.97), Vector2(0.13, 1.02), Vector2(0.115, 1.03), Vector2(0.11, 1.12), Vector2(0.07, 1.19), Vector2(0, 1.21)]),
			[Paint.INK, Paint.INK, Paint.ORANGE, Paint.ORANGE, Paint.ORANGE], 10)
	t.gloss = 0.0
	t.pop()


## The steamroller. It is nobody's, it has no driver, and it is in a bad mood.
static func _roller(t: Toy) -> void:
	# The fork that holds the drum.
	for s: float in [-1.0, 1.0]:
		var arm := PackedVector2Array([Vector2(-0.70, 1.01), Vector2(-0.45, 1.01), Vector2(0.10, 1.37), Vector2(0.80, 1.81), Vector2(0.80, 1.41), Vector2(0.42, 1.17),
				Vector2(-0.45, 0.69), Vector2(-0.70, 0.69)])
		Items.slab(t, arm, 0.17, Paint.YELLOW, 0.04, Vector3(1.24 * s, 0, 0), Vector3(0, 90, 0))
		t.push(Vector3(1.33 * s, 0.85, 0.55), Vector3(0, 0, -90.0 * s))
		t.lathe(PackedVector2Array([Vector2(0.20, -0.02), Vector2(0.17, 0.05), Vector2(0, 0.06)]), Paint.INK, 12)
		t.pop()
		# Rear wheels.
		t.push(Vector3(0.80 * s, 0.56, -1.30), Vector3(0, 0, -90.0 * s))
		t.lathe(PackedVector2Array([Vector2(0.46, 0.0), Vector2(0.56, 0.06), Vector2(0.56, 0.34), Vector2(0.48, 0.42), Vector2(0.28, 0.42), Vector2(0.24, 0.36),
				Vector2(0, 0.36)]), [Paint.INK, Paint.INK, Paint.INK, Paint.INK, Paint.YELLOW, Paint.YELLOW], 16)
		t.pop()
	# The nose, with a face on it.
	Items.block(t, Vector3(0, 1.36, -0.86), Vector3(1.80, 1.12, 1.02), Paint.YELLOW, 0.13)
	Items.stripes(t, 1.52, 0.80, Vector3(0, 1.9215, -0.86), Vector3(-90, 0, 0), 0.52)
	Items.block(t, Vector3(0, 0.72, -1.20), Vector3(1.30, 0.40, 1.40), Paint.STEEL_DARK, 0.06)
	scowl(t, Vector3(0, 1.62, -0.35), 0.40, 0.23, Paint.YELLOW)
	var mouth := PackedVector2Array([Vector2(-0.44, -0.10), Vector2(0.44, -0.10), Vector2(0.36, 0.10), Vector2(-0.36, 0.10)])
	Items.emblem(t, mouth, Paint.STEEL_DARK, Vector3(0, 1.17, -0.35), Vector3.ZERO, 0.035, 0.03)
	for k in 5:
		Items.decal(t, Items.rect(0.095, 0.13), Paint.WHITE, Vector3((k - 2) * 0.145, 1.17, -0.318))
	# Seat, wheel, roof. No driver.
	Items.block(t, Vector3(0, 1.30, -1.72), Vector3(0.70, 0.75, 0.16), Paint.INK, 0.05, Vector3(-10, 0, 0))
	for s: float in [-1.0, 1.0]:
		for z: float in [-1.98, -0.62]:
			Items.rope(t, PackedVector3Array([Vector3(0.74 * s, 1.0, z), Vector3(0.74 * s, 2.28, z)]), 0.05, Paint.INK, 6, Items.OPEN)
	Items.block(t, Vector3(0, 2.32, -1.32), Vector3(1.86, 0.15, 1.62), Paint.YELLOW, 0.06)
	Items.stripes(t, 1.70, 0.24, Vector3(0, 2.3965, -0.68), Vector3(-90, 0, 0), 0.34)
	Items.decal(t, mark(0.95), Paint.INK, Vector3(0, 2.3965, -1.42), Vector3(-90, 0, 0))
	t.gloss = 0.8
	t.lathe(PackedVector2Array([Vector2(0.14, 2.38), Vector2(0.14, 2.44), Vector2(0.115, 2.45), Vector2(0.105, 2.56), Vector2(0, 2.63)]),
			[Paint.INK, Paint.INK, Paint.ORANGE, Paint.ORANGE], 10, Vector3(0.70, 0, -0.95))
	t.gloss = 0.0
	# A chimney.
	Items.rope(t, PackedVector3Array([Vector3(-0.66, 1.85, -0.50), Vector3(-0.66, 2.20, -0.50)]), [0.085, 0.085], Paint.STEEL_DARK, 8, Items.FLAT)


## The company's mark: it delivers to both sides.
static func mark(w: float) -> PackedVector2Array:
	var p := PackedVector2Array()
	for q: Vector2 in [Vector2(-0.5, 0), Vector2(-0.24, -0.26), Vector2(-0.24, -0.10), Vector2(0.24, -0.10), Vector2(0.24, -0.26), Vector2(0.5, 0), Vector2(0.24, 0.26),
			Vector2(0.24, 0.10), Vector2(-0.24, 0.10), Vector2(-0.24, 0.26)]:
		p.append(q * w)
	return p


## Two angry headlights on a side that faces +z: `apart` is half the way between them, `r` how big they are.
static func scowl(t: Toy, at: Vector3, apart: float, r: float, lid: Color, light := Color("fff2b8")) -> void:
	for s: float in [-1.0, 1.0]:
		t.push(at + Vector3(apart * s, 0, 0))
		t.push(Vector3.ZERO, Vector3(90, 0, 0))
		t.lathe(PackedVector2Array([Vector2(r, -0.02), Vector2(r, r * 0.30), Vector2(r * 0.84, r * 0.42), Vector2(r * 0.80, r * 0.30), Vector2(0, r * 0.30)]),
				[Paint.INK, Paint.INK, Paint.INK, light], 16)
		t.pop()
		Items.decal(t, Items.disc(r * 0.76, 0.0, 14), light, Vector3(0, 0, r * 0.32), Vector3.ZERO, true)
		Items.decal(t, Items.disc(r * 0.30, r * 0.36, 10), Paint.INK, Vector3(-r * 0.16 * s, -r * 0.20, r * 0.34))
		# The lid comes down towards the middle.
		Items.block(t, Vector3(r * 0.06 * s, r * 0.68, r * 0.36), Vector3(r * 2.35, r * 0.80, r * 0.52), lid, r * 0.14, Vector3(0, 0, 20.0 * s))
		t.pop()


## The drum: centred on its axle, which runs along x. Somebody was in the way.
static func _drum(t: Toy) -> void:
	var r := 0.85
	t.push(Vector3.ZERO, Vector3(0, 0, -90))
	t.lathe(PackedVector2Array([Vector2(0, -1.10), Vector2(0.24, -1.10), Vector2(0.26, -1.04), Vector2(0.70, -1.04), Vector2(0.74, -1.10), Vector2(0.81, -1.10),
			Vector2(r, -1.06), Vector2(r, 1.06), Vector2(0.81, 1.10), Vector2(0.74, 1.10), Vector2(0.70, 1.04), Vector2(0.26, 1.04), Vector2(0.24, 1.10),
			Vector2(0, 1.10)]), [Paint.INK, Paint.STEEL_DARK, Paint.STEEL_DARK, Paint.STEEL_DARK, Paint.STEEL, Paint.STEEL, Color("bcc4d6"), Paint.STEEL, Paint.STEEL,
			Paint.STEEL_DARK, Paint.STEEL_DARK, Paint.STEEL_DARK, Paint.INK], 26)
	t.pop()
	# Welds.
	for k in 6:
		for x: float in [-0.99, 0.99]:
			Items.drape(t, Items.shifted(Items.rect(0.13, 0.40), Vector2(x, k * TAU * r / 6.0)), Paint.YELLOW if k % 2 == 0 else Paint.INK, Items.on_drum(r + 0.006),
					Vector2(0.2, 0.14))
	_flat(t, r, Vector2(-0.42, 0.35), 16.0, Paint.RED, Paint.RED_DARK, true)
	_flat(t, r, Vector2(0.38, 2.15), -24.0, Paint.BLUE, Paint.BLUE_DARK, false)
	_flat(t, r, Vector2(-0.10, 3.95), 170.0, Paint.RED, Paint.RED_DARK, true)


## Someone who did not get out of the way in time.
static func _flat(t: Toy, r: float, at: Vector2, turn: float, suit: Color, dark: Color, horns: bool) -> void:
	var shapes := [Items.disc(0.24, 0.27, 14), Items.shifted(Items.disc(0.225, 0.21, 14), Vector2(0, 0.36))]
	for s: float in [-1.0, 1.0]:
		shapes.append(Items.shifted(Items.disc(0.20, 0.085, 10), Vector2(0.28 * s, 0.10), 28.0 * s))
		shapes.append(Items.shifted(Items.disc(0.10, 0.19, 10), Vector2(0.15 * s, -0.27), 20.0 * s))
		if horns:
			shapes.append(PackedVector2Array([Vector2(0.06 * s, 0.50), Vector2(0.20 * s, 0.44), Vector2(0.24 * s, 0.70)]))
	var body := Items.joined(shapes)
	var cell := Vector2(2.0, 0.16)
	Items.drape(t, Items.shifted(Geometry2D.offset_polygon(body, 0.028)[0], at, turn), LINE, Items.on_drum(r + 0.007), cell)
	Items.drape(t, Items.shifted(body, at, turn), suit, Items.on_drum(r + 0.011), cell)
	var spin := deg_to_rad(turn)
	Items.drape(t, Items.shifted(Items.disc(0.165, 0.135, 12), at + Vector2(0, 0.35).rotated(spin), turn), Paint.CREAM if horns else Paint.SKIN, Items.on_drum(r + 0.015),
			cell)
	for s: float in [-1.0, 1.0]:
		for lean: float in [45.0, -45.0]:
			Items.drape(t, Items.shifted(Items.rect(0.115, 0.030), at + Vector2(0.075 * s, 0.375).rotated(spin), turn + lean), Paint.INK, Items.on_drum(r + 0.019), cell)
	Items.drape(t, Items.shifted(Items.disc(0.045, 0.035, 8), at + Vector2(0, 0.275).rotated(spin), turn), dark, Items.on_drum(r + 0.019), cell)


## A strongbox that is too small for what is in it.
static func _coin_crate(t: Toy) -> void:
	Items.block(t, Vector3(0, 0.33, 0), Vector3(1.26, 0.58, 0.82), Paint.NAVY, 0.05)
	for s: float in [-1.0, 1.0]:
		Items.block(t, Vector3(0.53 * s, 0.33, 0), Vector3(0.15, 0.63, 0.88), Paint.YELLOW, 0.035)
		Items.block(t, Vector3(0, 0.63, 0.40 * s), Vector3(1.34, 0.11, 0.12), Paint.YELLOW, 0.035)
		Items.block(t, Vector3(0.61 * s, 0.63, 0), Vector3(0.12, 0.11, 0.70), Paint.YELLOW, 0.035)
	Items.emblem(t, Toy.star(5, 0.20, 0.095), Paint.YELLOW, Vector3(0, 0.32, 0.41), Vector3.ZERO, 0.0)
	t.gloss = 0.3
	t.ball(Vector3(0, 0.60, 0), Vector3(0.52, 0.22, 0.32), Paint.GOLD, 12, 6)
	t.gloss = 0.0
	for c: Array in [[Vector3(-0.32, 0.74, 0.14), Vector3(-62, 14, 10)], [Vector3(0.30, 0.76, 0.10), Vector3(-48, -20, -12)],
			[Vector3(0.0, 0.84, 0.05), Vector3(-26, 8, 8)], [Vector3(-0.16, 0.80, -0.16), Vector3(-70, -30, 0)], [Vector3(0.20, 0.79, -0.18), Vector3(-34, 34, 16)]]:
		t.push(c[0], c[1])
		_disc_coin(t, 0.17, 11)
		t.pop()


## Fewer sides than the one in the items: there can be a hundred of these.
static func _coin(t: Toy) -> void:
	t.push(Vector3(0, 0.21, 0))
	_disc_coin(t, 0.21, 13)
	t.pop()


static func _disc_coin(t: Toy, r: float, n: int) -> void:
	t.gloss = 0.5
	Items.slab(t, Items.disc(r, 0.0, n), r * 0.44, Paint.GOLD, r * 0.12)
	t.gloss = 0.0
	for side in 2:
		t.push(Vector3(0, 0, r * (0.225 if side == 0 else -0.225)), Vector3(0, 180 * side, 0))
		Items.decal(t, Items.disc(r * 0.74, 0.0, n), Color("e8921a"))
		Items.decal(t, Toy.star(5, r * 0.64, r * 0.30), Color("ffe58c"), Vector3(0, 0, r * 0.012), Vector3.ZERO, true)
		t.pop()


# --- in the air ----------------------------------------------------------------------------------------------------------------------

static func _parcel(t: Toy) -> void:
	Items.block(t, Vector3.ZERO, Vector3(0.72, 0.66, 0.70), Paint.KRAFT, 0.045)
	Items.decal(t, Items.rect(0.15, 0.68), Paint.TAPE, Vector3(0, 0.3315, 0), Vector3(-90, 0, 0))
	for side in 2:
		t.push(Vector3.ZERO, Vector3(0, 180 * side, 0))
		Items.decal(t, Items.rect(0.15, 0.20), Paint.TAPE, Vector3(0, 0.215, 0.3515))
		Items.decal(t, Items.rect(0.26, 0.20), Paint.PAPER, Vector3(0.15, -0.14, 0.3515))
		Items.decal(t, Items.rect(0.18, 0.035), Paint.INK, Vector3(0.15, -0.10, 0.353))
		Items.decal(t, Items.rect(0.12, 0.035), Paint.INK, Vector3(0.12, -0.165, 0.353))
		t.pop()


static func _rotor(t: Toy, r: float, hub: Color, blade: Color) -> void:
	var arm := PackedVector2Array([Vector2(r * 0.10, -r * 0.09), Vector2(r * 0.80, -r * 0.20), Vector2(r * 0.94, -r * 0.13), Vector2(r * 0.94, r * 0.13),
			Vector2(r * 0.80, r * 0.20), Vector2(r * 0.10, r * 0.09)])
	for k in 3:
		t.push(Vector3.ZERO, Vector3(0, 120 * k, 0))
		Items.slab(t, arm, 0.035, blade, 0.012, Vector3.ZERO, Vector3(-78, 0, 0))
		t.pop()
	t.lathe(PackedVector2Array([Vector2(r * 0.17, -0.04), Vector2(r * 0.19, 0.0), Vector2(r * 0.15, 0.06), Vector2(0, 0.09)]), hub, 9)


## It does not take sides. It has a parcel and an address.
static func _courier(t: Toy) -> void:
	Items.block(t, Vector3(0, 0.0, 0), Vector3(0.86, 0.36, 0.70), Paint.KRAFT, 0.09)
	Items.block(t, Vector3(0, 0.02, 0), Vector3(0.89, 0.09, 0.73), Paint.YELLOW, 0.03)
	Items.block(t, Vector3(0, 0.20, 0), Vector3(0.60, 0.13, 0.52), Paint.NAVY, 0.05)
	Items.decal(t, mark(0.44), Paint.WHITE, Vector3(0, 0.2665, 0), Vector3(-90, 0, 0))
	for at: Vector3 in ROTORS:
		var s := signf(at.x)
		var f := signf(at.z)
		Items.rope(t, PackedVector3Array([Vector3(0.34 * s, 0.08, 0.26 * f), Vector3(at.x, 0.17, at.z)]), 0.062, Paint.NAVY, 7, Items.OPEN)
		t.lathe(PackedVector2Array([Vector2(0, 0.06), Vector2(0.10, 0.06), Vector2(0.125, 0.10), Vector2(0.125, 0.19), Vector2(0.115, 0.27), Vector2(0, 0.28)]),
				[Paint.INK, Paint.INK, Paint.YELLOW, Paint.NAVY, Paint.NAVY], 9, Vector3(at.x, 0, at.z))
	# A kind face. It sees everyone the same way.
	for side in 2:
		t.push(Vector3.ZERO, Vector3(0, 180 * side, 0))
		if side == 0:
			Items.slab(t, Toy.round_rect(0.62, 0.26, 0.12, 3), 0.08, Paint.INK, 0.025, Vector3(0, 0.01, 0.36))
			for s: float in [-1.0, 1.0]:
				Items.decal(t, Items.disc(0.082, 0.098, 12), Paint.WHITE, Vector3(0.145 * s, 0.01, 0.4015), Vector3.ZERO, true)
				Items.decal(t, Items.disc(0.044, 0.058, 10), Paint.INK, Vector3(0.130 * s, 0.022, 0.403))
				Items.decal(t, Items.disc(0.017, 0.019, 6), Paint.WHITE, Vector3(0.147 * s, 0.045, 0.4045), Vector3.ZERO, true)
		else:
			Items.decal(t, Items.rect(0.34, 0.20), Paint.PAPER, Vector3(0, -0.02, 0.366))
			Items.decal(t, mark(0.26), Paint.NAVY, Vector3(0, -0.02, 0.3675))
			for s: float in [-1.0, 1.0]:
				Items.decal(t, Items.disc(0.05, 0.0, 9), Paint.ORANGE, Vector3(0.30 * s, -0.02, 0.366), Vector3.ZERO, true)
		t.pop()
	# Claws, made for boxes of seventy centimetres.
	for s: float in [-1.0, 1.0]:
		for z: float in [-0.19, 0.19]:
			Items.rope(t, PackedVector3Array([Vector3(0.26 * s, -0.15, z), Vector3(0.43 * s, -0.30, z), Vector3(0.44 * s, -0.66, z), Vector3(0.33 * s, -0.80, z)]),
					[0.055, 0.05, 0.045, 0.03], Paint.NAVY, 6)
	# An aerial, so that it can be told where to go.
	Items.rope(t, PackedVector3Array([Vector3(-0.17, 0.26, -0.14), Vector3(-0.20, 0.46, -0.18)]), 0.018, Paint.INK, 5, Items.OPEN)
	t.ball(Vector3(-0.20, 0.48, -0.18), Vector3.ONE * 0.05, Paint.YELLOW, 7, 5)


## Centred on its body. The mast ends at COPTER_ROTOR.
static func _copter(t: Toy, main: Color, dark: Color) -> void:
	var c := Vector3(0, -0.02, 0.18)
	var size := Vector3(0.50, 0.46, 0.64)
	t.gloss = 0.35
	t.ball(c, size, main, 18, 11)
	Items.rope(t, PackedVector3Array([Vector3(0, 0.08, -0.25), Vector3(0, 0.17, -0.66), Vector3(0, 0.30, -1.10)]), [0.30, 0.16, 0.10], main, 9, Items.OPEN)
	t.gloss = 0.0
	Items.slab(t, PackedVector2Array([Vector2(-0.16, -0.14), Vector2(0.16, -0.06), Vector2(0.25, 0.46), Vector2(0.02, 0.46)]), 0.11, dark, 0.03, Vector3(0, 0.28, -1.12),
			Vector3(0, 90, 0))
	Items.slab(t, PackedVector2Array([Vector2(-0.40, -0.09), Vector2(0.40, -0.09), Vector2(0.33, 0.11), Vector2(-0.33, 0.11)]), 0.07, dark, 0.02, Vector3(0, 0.22, -0.92),
			Vector3(-90, 0, 0))
	# The canopy is its face: high up, since everyone sees it from above.
	var pane_c := Vector3(0, 0.12, 0.31)
	var pane := Vector3(0.425, 0.375, 0.53)
	t.gloss = 0.5
	t.ball(pane_c, pane, Color("d5f4fb"), 14, 9)
	t.gloss = 0.0
	var on := Items.on_ball(pane_c, pane * 1.012)
	var over := Items.on_ball(pane_c, pane * 1.022)
	for s: float in [-1.0, 1.0]:
		Items.drape(t, PackedVector2Array([Vector2(3 * s, 16), Vector2(8 * s, 1), Vector2(24 * s, -5), Vector2(42 * s, 0), Vector2(53 * s, 18), Vector2(52 * s, 42)]),
				Paint.INK, on, Vector2(13, 13))
		Items.drape(t, PackedVector2Array([Vector2(8 * s, 15), Vector2(12 * s, 5), Vector2(24 * s, 0), Vector2(39 * s, 4), Vector2(48 * s, 19), Vector2(48 * s, 35)]),
				Paint.WHITE, over, Vector2(13, 13), true)
		Items.drape(t, Items.shifted(Items.disc(6.5, 7.5, 9), Vector2(23 * s, 11)), Paint.INK, Items.on_ball(pane_c, pane * 1.030), Vector2(13, 13))
		Items.rope(t, PackedVector3Array([_on(over, Vector2(1 * s, 16)), _on(over, Vector2(27 * s, 31)), _on(over, Vector2(56 * s, 47))]), [0.05, 0.072, 0.05], dark, 6)
	# Teeth, painted on. They help.
	var nose := Items.on_ball(c, size * 1.012)
	var jaw := Items.on_ball(c, size * 1.022)
	Items.drape(t, PackedVector2Array([Vector2(-62, 2), Vector2(-32, -9), Vector2(0, -12), Vector2(32, -9), Vector2(62, 2), Vector2(48, -26), Vector2(22, -38),
			Vector2(-22, -38), Vector2(-48, -26)]), Paint.INK, nose, Vector2(15, 12))
	for k in 6:
		var x := (k - 2.5) * 17.0
		var top := -12.5 + absf(x) * 0.17
		Items.drape(t, PackedVector2Array([Vector2(x - 8.0, top), Vector2(x + 8.0, top), Vector2(x * 0.97, top - 14.0)]), Paint.WHITE, jaw, Vector2(16, 14), true)
	# Stripes, stars and an engine: what ours shows us.
	for s: float in [-1.0, 1.0]:
		Items.drape(t, PackedVector2Array([Vector2(118 * s, -70), Vector2(134 * s, -70), Vector2(134 * s, 60), Vector2(118 * s, 60)]), Paint.WHITE, nose, Vector2(16, 15))
		Items.drape(t, Items.shifted(Toy.star(5, 21, 10), Vector2(88 * s, 2)), Paint.WHITE, nose, Vector2(14, 14))
		Items.rope(t, PackedVector3Array([Vector3(0.17 * s, 0.38, -0.20), Vector3(0.20 * s, 0.38, -0.50), Vector3(0.27 * s, 0.42, -0.62)]), 0.065, Paint.STEEL_DARK, 6,
				Items.FLAT)
	t.ball(Vector3(0, 0.34, -0.12), Vector3(0.27, 0.17, 0.36), dark, 11, 6)
	# Someone has to wind it up.
	Items.rope(t, PackedVector3Array([Vector3(0.40, 0.02, -0.12), Vector3(0.66, 0.02, -0.12)]), 0.06, Paint.YELLOW, 6, Items.OPEN)
	for z: float in [-0.12, 0.12]:
		t.push(Vector3(0.70, 0.02, -0.12 + z), Vector3(0, 0, 90))
		t.torus(Vector3.ZERO, 0.095, 0.048, Paint.YELLOW, 0, 360, 9, 5)
		t.pop()
	# Mast and skids.
	t.lathe(PackedVector2Array([Vector2(0.10, 0.40), Vector2(0.07, 0.50), Vector2(0.06, 0.63)]), Paint.STEEL_DARK, 8)
	for s: float in [-1.0, 1.0]:
		Items.rope(t, PackedVector3Array([Vector3(0.38 * s, -0.68, -0.45), Vector3(0.38 * s, -0.68, 0.50), Vector3(0.38 * s, -0.62, 0.68), Vector3(0.38 * s, -0.50, 0.78)]),
				0.062, Paint.STEEL_DARK, 6)
		for z: float in [-0.12, 0.40]:
			Items.rope(t, PackedVector3Array([Vector3(0.38 * s, -0.68, z), Vector3(0.24 * s, -0.36, z)]), 0.048, Paint.STEEL_DARK, 5, Items.OPEN)


static func _on(place: Callable, p: Vector2) -> Vector3:
	return place.call(p)[0]


static func _copter_rotor(t: Toy) -> void:
	Items.slab(t, Toy.round_rect(2.10, 0.22, 0.10, 2), 0.06, Paint.WHITE, 0.018, Vector3(0, 0.05, 0), Vector3(-90, 0, 0))
	for s: float in [-1.0, 1.0]:
		Items.decal(t, Items.rect(0.20, 0.17), Paint.YELLOW, Vector3(0.86 * s, 0.082, 0), Vector3(-90, 0, 0))
	t.lathe(PackedVector2Array([Vector2(0.13, 0.0), Vector2(0.14, 0.09), Vector2(0.10, 0.15), Vector2(0, 0.17)]), Paint.STEEL_DARK, 10)


static func _copter_tail(t: Toy) -> void:
	for turn: float in [0.0, 90.0]:
		Items.slab(t, Toy.round_rect(0.11, 0.62, 0.05, 2), 0.04, Paint.WHITE, 0.012, Vector3(0.0001 * turn, 0, 0), Vector3(0, 90, turn))
	t.ball(Vector3(0.03, 0, 0), Vector3(0.05, 0.07, 0.07), Paint.STEEL_DARK, 8, 5)


static func _ball(t: Toy) -> void:
	t.gloss = 0.3
	t.ball(Vector3.ZERO, Vector3.ONE * 0.15, Paint.WHITE, 12, 8)
	t.gloss = 0.0
	t.ink = false
	for s: float in [-1.0, 1.0]:
		t.push(Vector3(0.085 * s, 0, 0), Vector3(0, 0, 90))
		t.torus(Vector3.ZERO, 0.125, 0.013, Paint.RED, 0, 360, 14, 4)
		t.pop()
	t.ink = true


## Falls nose first, so its flame is on top.
static func _rocket(t: Toy) -> void:
	t.gloss = 0.3
	t.lathe(PackedVector2Array([Vector2(0, -0.38), Vector2(0.155, -0.15), Vector2(0.14, -0.13), Vector2(0.10, -0.13)]), [Paint.YELLOW, Paint.YELLOW, Paint.ORANGE], 12)
	t.lathe(PackedVector2Array([Vector2(0.10, -0.14), Vector2(0.10, -0.06), Vector2(0.10, 0.02), Vector2(0.10, 0.10), Vector2(0.10, 0.18), Vector2(0.115, 0.22),
			Vector2(0, 0.22)]), [Paint.RED, Paint.WHITE, Paint.RED, Paint.WHITE, Paint.STEEL_DARK, Paint.INK], 12)
	t.gloss = 0.0
	for k in 3:
		t.push(Vector3.ZERO, Vector3(0, 120 * k + 30, 0))
		Items.slab(t, PackedVector2Array([Vector2(0.09, 0.0), Vector2(0.20, 0.13), Vector2(0.20, 0.26), Vector2(0.09, 0.19)]), 0.04, Paint.RED_DARK, 0.012)
		t.pop()
	Items.spark(t, Vector3(0, 0.28, 0), 0.14)


## Falls from the sky and says so.
static func _bomb(t: Toy) -> void:
	Items.block(t, Vector3(0, -0.05, 0), Vector3(0.60, 0.50, 0.52), Paint.KRAFT, 0.045)
	Items.block(t, Vector3(0, -0.05, 0), Vector3(0.625, 0.10, 0.545), Paint.INK, 0.02)
	for x: float in [-0.20, 0.20]:
		Items.block(t, Vector3(x, -0.05, 0), Vector3(0.08, 0.525, 0.545), Paint.INK, 0.02)
	t.push(Vector3(0, 0.11, 0.255), Vector3(-24, 0, 0))
	Items.clock(t, Vector3.ZERO, 0.235)
	t.pop()
	Items.rope(t, PackedVector3Array([Vector3(0.0, 0.19, -0.12), Vector3(0.03, 0.31, -0.15), Vector3(0.12, 0.36, -0.15)]), 0.024, Paint.KRAFT_LIGHT, 6, Items.OPEN)
	Items.spark(t, Vector3(0.17, 0.37, -0.15), 0.15)


## A burglar with a propeller hat. Its claws fit a crate at 0.55 of its size, see THIEF_HOLDS.
static func _thief(t: Toy) -> void:
	var c := Vector3(0, 0.0, 0)
	var size := Vector3(0.50, 0.47, 0.45)
	# The shirt.
	var hoops := PackedVector2Array()
	var paints: Array[Color] = []
	for k in 10:
		var a := lerpf(PI, PI * 0.28, k / 9.0)
		hoops.append(Vector2(sin(a) * size.x, cos(a) * size.y + c.y))
		paints.append(Paint.WHITE if k % 2 == 1 else Paint.INK)
	t.push(Vector3.ZERO, Vector3.ZERO, Vector3(1, 1, size.z / size.x))
	t.lathe(hoops, paints, 18)
	# The cap, with something to fly with.
	t.lathe(PackedVector2Array([Vector2(0.40, 0.25), Vector2(0.455, 0.27), Vector2(0.450, 0.34), Vector2(0.40, 0.36), Vector2(0.34, 0.47), Vector2(0.20, 0.55),
			Vector2(0.06, 0.58), Vector2(0.055, 0.68)]), [Paint.RED_DARK, Paint.RED_DARK, Paint.RED_DARK, Paint.RED, Paint.RED, Paint.RED, Paint.STEEL_DARK], 18)
	t.pop()
	# The mask, knotted at the back.
	var on := Items.on_ball(c, size * 1.03)
	var over := Items.on_ball(c, size * 1.05)
	Items.drape(t, PackedVector2Array([Vector2(-180, 4), Vector2(-62, -2), Vector2(-30, -14), Vector2(0, 2), Vector2(30, -14), Vector2(62, -2), Vector2(180, 4),
			Vector2(180, 32), Vector2(-180, 32)]), Paint.INK, on, Vector2(18, 14))
	for s: float in [-1.0, 1.0]:
		Items.drape(t, PackedVector2Array([Vector2(7 * s, 8), Vector2(20 * s, -5), Vector2(38 * s, -2), Vector2(48 * s, 14), Vector2(44 * s, 24)]), Paint.YELLOW, over,
				Vector2(14, 14), true)
		Items.drape(t, Items.shifted(Items.disc(5.5, 7.0, 8), Vector2(28 * s + 4, 6)), Paint.INK, Items.on_ball(c, size * 1.065), Vector2(14, 14))
		Items.slab(t, PackedVector2Array([Vector2(0, 0.06), Vector2(0.34, 0.16), Vector2(0.27, 0.03), Vector2(0.36, -0.09), Vector2(0, -0.06)]), 0.055, Paint.INK, 0.015,
				Vector3(0.02 * s, 0.12, -0.45), Vector3(0, 90.0 + 38.0 * s, -20))
		# The grabber.
		for z: float in [-0.14, 0.14]:
			Items.rope(t, PackedVector3Array([Vector3(0.24 * s, -0.26, z), Vector3(0.62 * s, -0.42, z), Vector3(0.655 * s, -0.86, z), Vector3(0.50 * s, -0.98, z)]),
					[0.065, 0.06, 0.05, 0.03], Paint.RED_DARK, 6)
		t.ball(Vector3(0.62 * s, -0.42, 0), Vector3(0.095, 0.095, 0.21), Paint.STEEL_DARK, 9, 6)
	# A grin on one side.
	Items.drape(t, PackedVector2Array([Vector2(-14, -25), Vector2(14, -24), Vector2(33, -12), Vector2(30, -25), Vector2(14, -34), Vector2(-9, -33)]), Paint.INK, over,
			Vector2(14, 12))
	Items.drape(t, PackedVector2Array([Vector2(-7, -26.5), Vector2(14, -26), Vector2(27, -19), Vector2(24, -26), Vector2(13, -31), Vector2(-5, -30.5)]), Paint.WHITE,
			Items.on_ball(c, size * 1.065), Vector2(14, 12), true)
