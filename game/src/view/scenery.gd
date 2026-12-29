class_name Scenery
extends Node3D
## What passes by beside the road. Repeating things (rails, posts, cables) are one block that jumps back by its own length; single
## things drift past and start again at the horizon.

const AHEAD := 100.0

var _repeat: Array = []  ## [node, length]
var _drift: Array = []  ## [node, speed, loop length]
var _spin: Array = []


func _init(zone: String) -> void:
	call("_" + zone)


func tick(dt: float, scroll: float) -> void:
	for r: Array in _repeat:
		r[0].position.z = fmod(r[0].position.z + scroll, r[1])
	for d: Array in _drift:
		d[0].position.z += scroll * d[1]
		if d[0].position.z > 26.0:
			d[0].position.z -= d[2]
	for s: Node3D in _spin:
		s.rotate_y(dt * 0.6)


func _material(outline := 0.035) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = preload("res://shaders/toon.gdshader")
	m.set_shader_parameter("outline", outline)
	return m


## Copies of a model along the road, one block long enough to reach the horizon and one length more.
func _row(t: Toy, length: float, both_sides := true, outline := 0.035) -> void:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = t.mesh()
	var n := ceili(AHEAD / length) + 2
	mm.instance_count = n * (2 if both_sides else 1)
	for i in n:
		var z := 18.0 - i * length
		mm.set_instance_transform(i, Transform3D(Basis.IDENTITY, Vector3(0, 0, z)))
		if both_sides:
			mm.set_instance_transform(n + i, Transform3D(Basis(Vector3.UP, PI), Vector3(0, 0, z)))
	var node := MultiMeshInstance3D.new()
	node.multimesh = mm
	node.material_override = _material(outline)
	node.custom_aabb = AABB(Vector3(-80, -80, -140), Vector3(160, 160, 200))
	add_child(node)
	_repeat.append([node, length])


func _place(t: Toy, at: Vector3, speed := 1.0, loop := 120.0, outline := 0.05) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = t.mesh()
	m.position = at
	m.material_override = _material(outline)
	m.extra_cull_margin = 100.0
	add_child(m)
	_drift.append([m, speed, loop])
	return m


# --- First Class: a bridge over a sunny sea -----------------------------------------------------------------------------------------

func _first() -> void:
	var steel := Color("e8604c")
	var pale := Color("efe7ea")
	# Parapet with a rail.
	var t := Toy.new()
	t.box(Vector3(4.98, 0.18, 0), Vector3(0.46, 0.62, 3.0), pale, 0.06)
	t.box(Vector3(4.98, 0.80, -1.2), Vector3(0.13, 0.66, 0.13), steel, 0.03)
	t.box(Vector3(4.98, 0.80, 0.3), Vector3(0.13, 0.66, 0.13), steel, 0.03)
	t.box(Vector3(4.98, 1.12, 0), Vector3(0.15, 0.12, 3.02), steel, 0.04)
	t.box(Vector3(4.98, 0.78, 0), Vector3(0.08, 0.08, 3.02), steel, 0.03)
	t.box(Vector3(4.9, -0.55, 0), Vector3(0.5, 0.9, 3.02), Color("b9aec4"), 0.04)
	_row(t, 3.0)
	# Towers with the main cables hanging between them.
	t = Toy.new()
	t.box(Vector3(6.0, 1.6, 0), Vector3(1.0, 20.0, 1.3), steel, 0.12)
	t.box(Vector3(6.0, 11.8, 0), Vector3(1.4, 0.7, 1.7), steel, 0.1)
	t.box(Vector3(6.0, -5.2, 0), Vector3(2.0, 5.0, 2.6), pale, 0.2)
	t.ink = false
	t.box(Vector3(6.0, 9.4, 0.67), Vector3(0.5, 2.6, 0.02), Color("c74a3a"), 0.004)
	t.ink = true
	var span := 36.0
	var last := Vector3(6.0, 11.6, 0)
	for k in range(1, 13):
		var u := float(k) / 12.0
		var next := Vector3(6.0 - 0.6 * sin(u * PI), 11.6 - 9.4 * (1.0 - pow(absf(u * 2.0 - 1.0), 2.0)), -span * u)
		t.tube(last, next, 0.11, 0.11, steel, 6, 0.0)
		if k < 12:
			t.tube(next, Vector3(5.1, 1.1, next.z), 0.035, 0.035, pale, 5, 0.0)
		last = next
	_row(t, span)
	# Islands, boats, clouds.
	for i in 5:
		t = Toy.new()
		var r := RandomNumberGenerator.new()
		r.seed = i + 3
		t.ball(Vector3(0, -0.4, 0), Vector3(7, 1.1, 5), Color("f4dc9b"), 14, 6)
		t.ball(Vector3(0.6, 0.1, -0.4), Vector3(5.2, 2.2, 3.6), Color("4fbf6c"), 12, 6)
		t.ball(Vector3(-1.8, 0.6, 0.2), Vector3(2.6, 2.4, 2.2), Color("3fae62"), 11, 6)
		for k in 3:
			var x := r.randf_range(-3, 3)
			t.tube(Vector3(x, 1.0, 0.6), Vector3(x + 0.5, 4.0, 0.6), 0.22, 0.16, Paint.WOOD, 7)
			for leaf in 5:
				var a := leaf * TAU / 5.0
				t.ball(Vector3(x + 0.5 + cos(a) * 0.9, 4.0, 0.6 + sin(a) * 0.9), Vector3(0.95, 0.22, 0.5), Color("35a457"), 8, 4)
		var side := -1.0 if i % 2 == 0 else 1.0
		_place(t, Vector3(side * r.randf_range(17, 30), -6.6, -26.0 * i), 0.8, 130.0, 0.08)
	for i in 3:
		t = Toy.new()
		t.box(Vector3(0, 0.5, 0), Vector3(1.6, 0.9, 4.4), Paint.WHITE, 0.3)
		t.box(Vector3(0, 0.25, 0), Vector3(1.7, 0.3, 4.5), Paint.BLUE, 0.12)
		t.tube(Vector3(0, 0.9, 0.3), Vector3(0, 5.6, 0.3), 0.08, 0.06, Paint.WOOD, 6)
		t.prism(PackedVector2Array([Vector2(0.15, 1.4), Vector2(2.2, 1.5), Vector2(0.15, 5.3)]), 0.06, [Paint.WHITE, Paint.YELLOW, Paint.PINK][i], Vector3(0, 0, 0.3), Vector3(0, 90, 0))
		_place(t, Vector3([-11.0, 13.0, -14.0][i], -6.8, -20.0 - 41.0 * i), 0.7, 125.0, 0.06)
	_clouds(7, Paint.WHITE)


func _clouds(n: int, color: Color) -> void:
	var r := RandomNumberGenerator.new()
	r.seed = 11
	for i in n:
		var t := Toy.new()
		t.ink = false
		for k in 5:
			t.ball(Vector3((k - 2) * 2.0, r.randf_range(0, 0.8), 0), Vector3(2.2, 1.5, 1.5) * r.randf_range(0.8, 1.2), color, 10, 6)
		var side := -1.0 if i % 2 == 0 else 1.0
		_place(t, Vector3(side * r.randf_range(10, 42), r.randf_range(5.0, 13.0), -30.0 - i * 12.0), 0.12, 120.0, 0.0)


# --- Express: a desert highway at sunset ---------------------------------------------------------------------------------------------

func _express() -> void:
	var rock := Color("c9674a")
	var t := Toy.new()
	t.box(Vector3(4.95, 0.35, 0), Vector3(0.10, 0.9, 0.10), Paint.KRAFT_LIGHT, 0.02)
	t.box(Vector3(4.93, 0.62, 0), Vector3(0.09, 0.30, 3.0), Color("d9d3dc"), 0.03)
	t.box(Vector3(4.93, 0.62, 1.5), Vector3(0.11, 0.12, 0.10), Paint.RED, 0.02)
	_row(t, 3.0)
	t = Toy.new()
	t.tube(Vector3(6.6, -1.2, 0), Vector3(6.6, 6.2, 0), 0.13, 0.10, Paint.WOOD, 7)
	t.box(Vector3(6.6, 5.5, 0), Vector3(2.0, 0.16, 0.16), Paint.WOOD, 0.03)
	for x: float in [5.8, 7.4]:
		t.tube(Vector3(x, 5.58, 0), Vector3(x, 5.86, 0), 0.07, 0.05, Paint.TEAL, 6)
		var last := Vector3(x, 5.8, 0)
		for k in range(1, 7):
			var u := k / 6.0
			var next := Vector3(x, 5.8 - 1.0 * (1.0 - pow(u * 2.0 - 1.0, 2.0)), -15.0 * u)
			t.ink = false
			t.tube(last, next, 0.03, 0.03, Paint.INK, 4, 0.0)
			t.ink = true
			last = next
	_row(t, 15.0)
	var r := RandomNumberGenerator.new()
	r.seed = 5
	for i in 8:
		t = Toy.new()
		var w := r.randf_range(4.0, 9.0)
		var h := r.randf_range(6.0, 15.0)
		t.lathe(PackedVector2Array([Vector2(w * 1.35, -2.0), Vector2(w * 1.05, h * 0.30), Vector2(w * 0.86, h * 0.34), Vector2(w * 0.80, h * 0.92), Vector2(w * 0.70, h), Vector2(0, h)]),
				[rock.darkened(0.12), Color("e58a5c"), rock, Color("e58a5c"), Color("f0a271")], 9)
		_place(t, Vector3((-1.0 if i % 2 == 0 else 1.0) * r.randf_range(24, 46), -7.0, -17.0 * i), 0.7, 136.0, 0.10)
	for i in 10:
		t = Toy.new()
		t.tube(Vector3(0, 0, 0), Vector3(0, 3.0, 0), 0.42, 0.36, Color("3f9e6a"), 9, 0.3)
		t.tube(Vector3(0.3, 1.2, 0), Vector3(1.0, 1.3, 0), 0.22, 0.24, Color("3f9e6a"), 8, 0.1)
		t.tube(Vector3(1.0, 1.15, 0), Vector3(1.0, 2.4, 0), 0.25, 0.20, Color("3f9e6a"), 8, 0.15)
		if i % 2 == 0:
			t.tube(Vector3(-0.3, 0.8, 0), Vector3(-0.9, 0.9, 0), 0.20, 0.22, Color("3f9e6a"), 8, 0.1)
			t.tube(Vector3(-0.9, 0.75, 0), Vector3(-0.9, 1.8, 0), 0.23, 0.18, Color("3f9e6a"), 8, 0.15)
		var side := -1.0 if i % 2 == 0 else 1.0
		_place(t, Vector3(side * r.randf_range(8.5, 15.0), -7.0 + 5.2, -12.5 * i), 1.0, 125.0, 0.05)
	_billboard(Vector3(-9.5, -2.0, -34), "ad")
	_billboard(Vector3(10.0, -2.0, -92), "ad")
	# The ground is close to the road here, so the edge falls away in dunes.
	for i in 12:
		t = Toy.new()
		t.ink = false
		t.ball(Vector3.ZERO, Vector3(7.5, 2.4, 9.0), Color("eda868") if i % 3 else Color("e29a5d"), 12, 6)
		_place(t, Vector3((-1.0 if i % 2 == 0 else 1.0) * r.randf_range(10.5, 13.0), -2.9, -10.5 * i), 1.0, 126.0, 0.0)
	_clouds(4, Color("ffd2b0"))


func _billboard(at: Vector3, _what: String) -> void:
	var t := Toy.new()
	for x: float in [-1.6, 1.6]:
		t.box(Vector3(x, 1.8, 0), Vector3(0.22, 4.0, 0.22), Paint.STEEL_DARK, 0.04)
	t.box(Vector3(0, 5.0, 0), Vector3(5.4, 3.0, 0.24), Paint.PAPER, 0.06)
	t.box(Vector3(0, 5.0, 0.10), Vector3(5.0, 2.6, 0.12), Paint.BLUE, 0.04)
	t.box(Vector3(-1.2, 4.9, 0.2), Vector3(1.5, 1.3, 0.16), Paint.KRAFT, 0.06)
	t.box(Vector3(-1.2, 4.9, 0.29), Vector3(0.25, 1.3, 0.02), Paint.TAPE, 0.004)
	t.prism(PackedVector2Array([Vector2(0.2, 0.25), Vector2(1.2, 0.25), Vector2(1.2, 0.6), Vector2(2.0, 0.0), Vector2(1.2, -0.6), Vector2(1.2, -0.25), Vector2(0.2, -0.25)]), 0.08, Paint.YELLOW, Vector3(0, 4.9, 0.2))
	_place(t, at, 1.0, 125.0, 0.05)


# --- Overnight: a city that does not sleep ---------------------------------------------------------------------------------------------

func _night() -> void:
	var t := Toy.new()
	t.box(Vector3(4.98, 0.10, 0), Vector3(0.46, 0.50, 3.0), Color("4b4880"), 0.05)
	t.box(Vector3(4.98, 0.75, 0), Vector3(0.10, 0.80, 0.10), Color("6d69b0"), 0.02)
	t.ink = false
	t.box(Vector3(4.98, 1.10, 0), Vector3(0.10, 0.10, 3.02), Color("ff62b0"), 0.03)
	t.box(Vector3(4.98, 0.82, 0), Vector3(0.06, 0.06, 3.02), Color("4fe0ff"), 0.02)
	t.ink = true
	_row(t, 3.0)
	t = Toy.new()
	t.tube(Vector3(6.3, -1, 0), Vector3(6.3, 6.4, 0), 0.12, 0.09, Color("3b3870"), 7)
	t.tube(Vector3(6.3, 6.3, 0), Vector3(4.3, 6.9, 0), 0.08, 0.06, Color("3b3870"), 6)
	t.ink = false
	t.box(Vector3(4.2, 6.82, 0), Vector3(0.9, 0.12, 0.4), Color("ffe9a8"), 0.04)
	t.ink = true
	_row(t, 18.0)
	var r := RandomNumberGenerator.new()
	r.seed = 21
	var neon := [Color("ff4fa3"), Color("37d6ff"), Color("ffd04a"), Color("9b6bff"), Color("4dffb8")]
	for i in 18:
		t = Toy.new()
		var w := r.randf_range(5.0, 8.5)
		var h := r.randf_range(12.0, 30.0)
		var wall := Color("2a2560").lerp(Color("3c2f7d"), r.randf())
		t.box(Vector3(0, h * 0.5 - 8.0, 0), Vector3(w, h, w), wall, 0.08)
		t.ink = false
		var face := -1.0 if i % 2 == 0 else 1.0
		for row in int(h / 1.9):
			for col in 4:
				if r.randf() < 0.52:
					var lit: Color = Color("ffe28a") if r.randf() < 0.7 else neon[r.randi() % 5]
					t.box(Vector3((col - 1.5) * w * 0.22, -7.0 + row * 1.9, w * 0.5 + 0.02), Vector3(w * 0.13, 0.85, 0.02), lit, 0.004)
					t.box(Vector3(-face * (w * 0.5 + 0.02), -7.0 + row * 1.9, (col - 1.5) * w * 0.22), Vector3(0.02, 0.85, w * 0.13), lit, 0.004)
		if i % 3 == 0:
			var c: Color = neon[i % 5]
			t.box(Vector3(-face * (w * 0.5 + 0.5), h * 0.30 - 4.0, w * 0.3), Vector3(0.9, 4.6, 0.24), c, 0.08)
			t.box(Vector3(-face * (w * 0.5 + 0.5), h * 0.30 - 4.0, w * 0.3 + 0.13), Vector3(0.6, 4.2, 0.03), c.lightened(0.6), 0.01)
		t.ink = true
		_place(t, Vector3(face * r.randf_range(12.5, 18.0) , 0, -7.2 * i), 1.0, 130.0, 0.05)


# --- Dead Letter: where undeliverable mail ends up ------------------------------------------------------------------------------------

func _dead() -> void:
	var white := Color("fffdf6")
	var line := Color("c9cfe0")
	var r := RandomNumberGenerator.new()
	r.seed = 9
	# The edge of the road is torn.
	var t := Toy.new()
	for k in 6:
		var a := r.randf_range(-24, 24)
		t.box(Vector3(5.0 + r.randf_range(-0.05, 0.3), -0.06, -1.5 + k * 0.6), Vector3(0.7, 0.06, 0.62), white, 0.01, Vector3(0, a, 0))
	_row(t, 3.0, true, 0.03)
	# Heaps of letters.
	for i in 14:
		t = Toy.new()
		var n := 13
		for k in n:
			var h := k * 0.42
			var spread := 3.4 * (1.0 - k / float(n)) + 0.4
			var at := Vector3(r.randf_range(-spread, spread), h, r.randf_range(-spread, spread))
			var turn := Vector3(r.randf_range(-16, 16), r.randf_range(0, 360), r.randf_range(-16, 16))
			t.box(at, Vector3(2.7, 0.10, 1.8), white if k % 4 else Paint.KRAFT_LIGHT, 0.02, turn)
			t.ink = false
			t.push(at, turn)
			t.box(Vector3(0.95, 0.06, -0.5), Vector3(0.42, 0.02, 0.5), [Paint.RED, Paint.BLUE, line][k % 3], 0.004)
			t.box(Vector3(-0.3, 0.06, 0.2), Vector3(1.1, 0.02, 0.07), line, 0.004)
			t.box(Vector3(-0.3, 0.06, 0.4), Vector3(0.8, 0.02, 0.07), line, 0.004)
			t.pop()
			t.ink = true
		var side := -1.0 if i % 2 == 0 else 1.0
		_place(t, Vector3(side * r.randf_range(9.0, 17.0), -7.0 + r.randf_range(0.0, 2.6), -9.2 * i), 1.0, 128.0, 0.035)
	# Pigeonholes: walls of them, half full, up to where the light ends.
	for i in 8:
		t = Toy.new()
		t.box(Vector3(0, 6, 0), Vector3(8.0, 27, 1.6), Color("efe8d8"), 0.06)
		t.ink = false
		for row in 11:
			for col in 5:
				var dark := Color("d5cdbd") if r.randf() < 0.45 else Color("c4bbaa")
				t.box(Vector3((col - 2) * 1.5, -5.4 + row * 2.2, 0.80), Vector3(1.2, 1.8, 0.03), dark, 0.01)
				if r.randf() < 0.6:
					t.box(Vector3((col - 2) * 1.5, -5.9 + row * 2.2, 0.86), Vector3(0.95, r.randf_range(0.3, 1.0), 0.06), white if r.randf() < 0.8 else Paint.KRAFT_LIGHT, 0.01)
		t.ink = true
		var side := -1.0 if i % 2 == 0 else 1.0
		var m := _place(t, Vector3(side * 23.0, 0, -16.0 * i), 0.7, 130.0, 0.05)
		m.rotation_degrees.y = -side * 62.0
