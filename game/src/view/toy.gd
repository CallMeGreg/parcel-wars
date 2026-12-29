class_name Toy
extends RefCounted
## Builds a model out of simple rounded shapes, painted with vertex colours. Every shape brings its own outline: the same triangles
## turned inside out, which the shader pushes outwards and paints with ink. So a model with outlines is still one draw.
##
## UV.x = 1 on outlines, UV.y = gloss, UV2.x = body part (see crowd.gdshader).

var part := 0.0
var gloss := 0.0
var ink := true
var at := Transform3D.IDENTITY

var _v := PackedVector3Array()
var _n := PackedVector3Array()
var _c := PackedColorArray()
var _uv := PackedVector2Array()
var _uv2 := PackedVector2Array()
var _i := PackedInt32Array()
var _stack: Array[Transform3D] = []


## Everything until pop() is moved, turned (degrees) and scaled.
func push(move := Vector3.ZERO, turn := Vector3.ZERO, size := Vector3.ONE) -> Toy:
	_stack.push_back(at)
	var b := Basis.from_euler(turn * PI / 180.0).scaled_local(size)
	at = at * Transform3D(b, move)
	return self


func pop() -> Toy:
	at = _stack.pop_back()
	return self


func mesh() -> ArrayMesh:
	var a := []
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = _v
	a[Mesh.ARRAY_NORMAL] = _n
	a[Mesh.ARRAY_COLOR] = _c
	a[Mesh.ARRAY_TEX_UV] = _uv
	a[Mesh.ARRAY_TEX_UV2] = _uv2
	a[Mesh.ARRAY_INDEX] = _i
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
	return m


func triangles() -> int:
	return _i.size() / 3


func _add(v: PackedVector3Array, n: PackedVector3Array, colors: Variant, tri: PackedInt32Array) -> void:
	var from := _v.size()
	var normal_basis := at.basis.inverse().transposed()
	var flip := at.basis.determinant() < 0.0
	var uv := Vector2(0.0, gloss)
	var uv2 := Vector2(part, 0.0)
	var one: bool = colors is Color
	for k in v.size():
		_v.append(at * v[k])
		_n.append((normal_basis * n[k]).normalized())
		_c.append(colors if one else colors[k])
		_uv.append(uv)
		_uv2.append(uv2)
	for k in range(0, tri.size(), 3):
		_i.append(from + tri[k])
		_i.append(from + tri[k + (2 if flip else 1)])
		_i.append(from + tri[k + (1 if flip else 2)])
	if not ink:
		return
	# The outline needs one normal per corner, or it would tear open at sharp edges.
	var sums := {}
	for k in v.size():
		var key := (v[k] * 2000.0).round()
		sums[key] = sums.get(key, Vector3.ZERO) + n[k]
	var hull := _v.size()
	for k in v.size():
		_v.append(_v[from + k])
		_n.append((normal_basis * (sums[(v[k] * 2000.0).round()] as Vector3)).normalized())
		_c.append(Color.BLACK)
		_uv.append(Vector2(1.0, 0.0))
		_uv2.append(uv2)
	for k in range(0, tri.size(), 3):
		_i.append(hull + tri[k])
		_i.append(hull + tri[k + (1 if flip else 2)])
		_i.append(hull + tri[k + (2 if flip else 1)])


## An ellipsoid.
func ball(center: Vector3, radii: Vector3, color: Color, segs := 12, rings := 8) -> Toy:
	var v := PackedVector3Array()
	var n := PackedVector3Array()
	var t := PackedInt32Array()
	for r in rings + 1:
		var a := PI * r / rings
		for s in segs + 1:
			var b := TAU * s / segs
			var u := Vector3(sin(a) * cos(b), cos(a), sin(a) * sin(b))
			v.append(center + u * radii)
			n.append((u / radii).normalized())
	for r in rings:
		for s in segs:
			var i := r * (segs + 1) + s
			if r > 0:
				t.append_array([i, i + segs + 1, i + 1])
			if r < rings - 1:
				t.append_array([i + 1, i + segs + 1, i + segs + 2])
	_add(v, n, color, t)
	return self


## The upper half of an ellipsoid, open below: helmets, domes.
func dome(center: Vector3, radii: Vector3, color: Color, segs := 14, rings := 5, down := 0.5) -> Toy:
	var profile := PackedVector2Array()
	for r in rings + 1:
		var a := PI * down * (1.0 - float(r) / rings)
		profile.append(Vector2(sin(a), cos(a)))
	push(center, Vector3.ZERO, radii)
	lathe(profile, color, segs)
	pop()
	return self


## A box with rounded edges.
func box(center: Vector3, size: Vector3, color: Color, bevel := 0.05, turn := Vector3.ZERO) -> Toy:
	var h := size * 0.5
	bevel = minf(bevel, minf(h.x, minf(h.y, h.z)) * 0.98)
	var inner := h - Vector3.ONE * bevel
	var v := PackedVector3Array()
	var n := PackedVector3Array()
	var t := PackedInt32Array()
	for f in 6:
		var axis := f / 2
		var dir := 1.0 if f % 2 == 0 else -1.0
		var u := (axis + 1) % 3
		var w := (axis + 2) % 3
		var from := v.size()
		for i in 4:
			for j in 4:
				var p := Vector3.ZERO
				p[axis] = h[axis] * dir
				p[u] = [-h[u], -inner[u], inner[u], h[u]][i]
				p[w] = [-h[w], -inner[w], inner[w], h[w]][j]
				var core := p.clamp(-inner, inner)
				var out := (p - core).normalized()
				v.append(core + out * bevel)
				n.append(out)
		for i in 3:
			for j in 3:
				var a := from + i * 4 + j
				if dir > 0.0:
					t.append_array([a, a + 1, a + 4, a + 1, a + 5, a + 4])
				else:
					t.append_array([a, a + 4, a + 1, a + 1, a + 4, a + 5])
	push(center, turn)
	_add(v, n, color, t)
	pop()
	return self


## Turns a profile (x = radius, y = height, from bottom to top) around the y axis. `color` may be one colour or one per step.
func lathe(profile: PackedVector2Array, color: Variant, segs := 14, center := Vector3.ZERO) -> Toy:
	var v := PackedVector3Array()
	var n := PackedVector3Array()
	var c := PackedColorArray()
	var t := PackedInt32Array()
	var steps := profile.size() - 1
	var flat := PackedVector2Array()
	for k in steps:
		var d := profile[k + 1] - profile[k]
		flat.append(Vector2(d.y, -d.x).normalized())
	for k in steps:
		var n0 := flat[k]
		var n1 := flat[k]
		if k > 0 and flat[k - 1].dot(flat[k]) > 0.72:
			n0 = (flat[k - 1] + flat[k]).normalized()
		if k < steps - 1 and flat[k + 1].dot(flat[k]) > 0.72:
			n1 = (flat[k + 1] + flat[k]).normalized()
		var paint: Color = color if color is Color else color[mini(k, color.size() - 1)]
		var from := v.size()
		for s in segs + 1:
			var a := TAU * s / segs
			var dir := Vector3(cos(a), 0.0, sin(a))
			v.append(center + dir * profile[k].x + Vector3.UP * profile[k].y)
			n.append((dir * n0.x + Vector3.UP * n0.y).normalized())
			c.append(paint)
			v.append(center + dir * profile[k + 1].x + Vector3.UP * profile[k + 1].y)
			n.append((dir * n1.x + Vector3.UP * n1.y).normalized())
			c.append(paint)
		for s in segs:
			var i := from + s * 2
			if profile[k].x > 0.0001:
				t.append_array([i, i + 2, i + 1])
			if profile[k + 1].x > 0.0001:
				t.append_array([i + 2, i + 3, i + 1])
	_add(v, n, c, t)
	return self


## A cylinder or cone from `a` to `b`.
func tube(a: Vector3, b: Vector3, ra: float, rb: float, color: Color, segs := 12, bevel := 0.02) -> Toy:
	var h := a.distance_to(b)
	bevel = minf(bevel, h * 0.4)
	var p := PackedVector2Array([Vector2(0, 0)])
	if ra > bevel:
		p.append_array([Vector2(ra - bevel, 0), Vector2(ra, bevel)])
	if rb > bevel:
		p.append_array([Vector2(rb, h - bevel), Vector2(rb - bevel, h)])
	p.append(Vector2(0, h))
	var up := (b - a).normalized()
	var side := up.cross(Vector3.FORWARD if absf(up.z) < 0.9 else Vector3.RIGHT).normalized()
	_stack.push_back(at)
	at = at * Transform3D(Basis(side, up, side.cross(up)), a)
	lathe(p, color, segs)
	at = _stack.pop_back()
	return self


## A ring, or a piece of one (degrees), lying in the xz plane.
func torus(center: Vector3, big: float, small: float, color: Color, from := 0.0, to := 360.0, segs := 18, sides := 8) -> Toy:
	var v := PackedVector3Array()
	var n := PackedVector3Array()
	var t := PackedInt32Array()
	for s in segs + 1:
		var a := deg_to_rad(lerpf(from, to, float(s) / segs))
		var dir := Vector3(cos(a), 0.0, sin(a))
		for k in sides + 1:
			var b := TAU * k / sides
			var out := dir * cos(b) + Vector3.UP * sin(b)
			v.append(center + dir * big + out * small)
			n.append(out)
	for s in segs:
		for k in sides:
			var i := s * (sides + 1) + k
			t.append_array([i, i + 1, i + sides + 1, i + 1, i + sides + 2, i + sides + 1])
	_add(v, n, color, t)
	return self


## A flat shape with thickness, standing in the xy plane and facing z. Points run counter-clockwise.
func prism(points: PackedVector2Array, depth: float, color: Color, center := Vector3.ZERO, turn := Vector3.ZERO) -> Toy:
	if Geometry2D.is_polygon_clockwise(points):
		points = points.duplicate()
		points.reverse()
	var v := PackedVector3Array()
	var n := PackedVector3Array()
	var t := PackedInt32Array()
	var cut := Geometry2D.triangulate_polygon(points)
	var h := depth * 0.5
	for face in 2:
		var z := h if face == 0 else -h
		var from := v.size()
		for p in points:
			v.append(Vector3(p.x, p.y, z))
			n.append(Vector3(0, 0, signf(z)))
		for k in range(0, cut.size(), 3):
			var a := points[cut[k]]
			var b := points[cut[k + 1]]
			var c := points[cut[k + 2]]
			var ccw := (b - a).cross(c - a) > 0.0
			var order := [0, 2, 1] if ccw == (face == 0) else [0, 1, 2]
			for o: int in order:
				t.append(from + cut[k + o])
	for k in points.size():
		var a := points[k]
		var b := points[(k + 1) % points.size()]
		var out := (b - a).orthogonal().normalized() * -1.0
		var side := Vector3(-out.x, -out.y, 0.0) if (b - a).cross(-out) > 0.0 else Vector3(out.x, out.y, 0.0)
		var from := v.size()
		v.append_array([Vector3(a.x, a.y, h), Vector3(b.x, b.y, h), Vector3(a.x, a.y, -h), Vector3(b.x, b.y, -h)])
		for i in 4:
			n.append(side)
		t.append_array([from, from + 2, from + 1, from + 1, from + 2, from + 3])
	push(center, turn)
	_add(v, n, color, t)
	pop()
	return self


static func star(points: int, outer: float, inner: float) -> PackedVector2Array:
	var p := PackedVector2Array()
	for k in points * 2:
		var a := PI * k / points + PI * 0.5
		p.append(Vector2(cos(a), sin(a)) * (outer if k % 2 == 0 else inner))
	return p


static func round_rect(w: float, h: float, r: float, steps := 4) -> PackedVector2Array:
	var p := PackedVector2Array()
	for corner in 4:
		var c := Vector2((w * 0.5 - r) * (1 if corner in [0, 3] else -1), (h * 0.5 - r) * (1 if corner < 2 else -1))
		for k in steps + 1:
			var a := (corner + float(k) / steps) * PI * 0.5
			p.append(c + Vector2(cos(a), sin(a)) * r)
	return p
