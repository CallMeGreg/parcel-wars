extends Node
## Draws the app's icon from the game's own shapes: one head, half of it yours and half of it theirs, and the one parcel both of them hold.
## The test app has the goose for the other half, and a hazard frame.
##
##   Godot --path game --resolution 320x200 res://tests/app_icon.tscn -- --icon=prod --size=2048 --out=/some/where/icon.png
##
## tools/art/icons.py turns the pictures into files. The icon is made of layers. Each one covers those before it and has a single thick line
## around all of it, so the icon can still be read at the size of a finger tip.

const Portraits := preload("res://tests/icons.gd")
const Faces := Portraits.Faces

const LINE := Color(0.07, 0.075, 0.16)
const RIM := 0.0145  ## the line around a layer, in icon widths
const LINES := 0.0063  ## the ones inside it, in metres
const HOOD := Faces.SIZE * 1.03
const CUT := 0.022  ## how far the cut swings to either side

const RAYS := "
shader_type canvas_item;
uniform vec4 near;
uniform vec4 far;
uniform float shine;
uniform float px;
varying vec2 at;
void vertex() {
	at = VERTEX / px;
}
void fragment() {
	vec2 d = at - vec2(0.5, 0.48);
	float r = length(d);
	float soft = 14.0 / (px * max(r, 0.001));
	float ray = smoothstep(-soft, soft, sin((atan(d.y, d.x) + 0.12) * 10.0));
	COLOR = vec4(mix(mix(near.rgb, far.rgb, smoothstep(0.0, 0.8, r)), vec3(1.0), ray * shine), 1.0);
}"

const STRIPES := "
shader_type canvas_item;
uniform vec4 one;
uniform vec4 two;
uniform float px;
varying vec2 at;
void vertex() {
	at = VERTEX / px;
}
void fragment() {
	float soft = 6.5 / px;
	COLOR = vec4(mix(one.rgb, two.rgb, smoothstep(-soft, soft, 0.25 - abs(fract((at.x + at.y) / 0.124 + 0.25) - 0.5))), 1.0);
}"

var a := {icon = "prod", size = "2048", out = "/tmp/icon.png"}
var _px := 0.0
var _icon: SubViewport


func _ready() -> void:
	for arg in OS.get_cmdline_user_args():
		var pair := arg.trim_prefix("--").split("=", true, 1)
		if pair.size() == 2:
			a[pair[0]] = pair[1]
	var test: bool = a.icon == "test"
	_px = float(a.size)
	_icon = SubViewport.new()
	_icon.size = Vector2i.ONE * int(_px)
	_icon.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(_icon)
	RenderingServer.global_shader_parameter_set("bend", 0.0)
	RenderingServer.global_shader_parameter_set("haze_range", Vector2(900, 1000))
	# Faces want the light from the front. Warm shadows keep skin from going grey, cool ones suit feathers.
	RenderingServer.global_shader_parameter_set("sun", Vector3(-0.42, 0.52, 0.80).normalized())
	RenderingServer.global_shader_parameter_set("shade", Color(0.74, 0.77, 0.93) if test else Color(0.84, 0.70, 0.80))
	Items.fine = 4
	_compose(test)
	for i in 10:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	_icon.get_texture().get_image().save_png(a.out)
	get_tree().quit()


func _compose(test: bool) -> void:
	var cut := PackedVector2Array()
	for i in 8:
		cut.append(Vector2(0.5 + (CUT if i % 2 == 0 else -CUT), i / 7.0))
	var left := cut + PackedVector2Array([Vector2(0, 1), Vector2(0, 0)])
	var right := cut + PackedVector2Array([Vector2(1, 1), Vector2(1, 0)])
	if test:
		_hazard()
		cut[0] = cut[0].lerp(cut[1], 0.7)  # it starts inside the frame
	else:
		_rays(left, Color("4f97ff"), Color("1a5be3"), 0.13)
		_rays(right, Color("ff6b59"), Color("d42a24"), 0.13)

	var you := _shapes()
	_shoulders(you, Paint.BLUE)
	_pip(you)
	# Lower Pip and raise each rival so their eyes sit closer to the same height.
	_layer(you, Transform3D(Basis.IDENTITY, Vector3(-0.016, -0.022 if test else -0.013, 0)), left)
	var them := _shapes()
	if test:
		Items.goose_neck(them)
		_layer(them, Transform3D(Basis.from_euler(Vector3(deg_to_rad(8.0), 0, 0)).scaled(Vector3.ONE * 1.66), Vector3(0, -0.709, -0.16)), right)
	else:
		_shoulders(them, Paint.RED)
		_grunt(them)
		_layer(them, Transform3D(Basis.IDENTITY, Vector3(0.016, 0.009, 0)), right)
	_line(cut, 0.018)

	var box := _shapes()
	_parcel(box, Vector3(0, 0.315, 0.40), Vector3(0.62, 0.42, 0.36))
	_layer(box)
	var hands := _shapes()
	for s: float in [-1.0, 1.0]:
		hands.ball(Vector3(0.262 * s, 0.418, 0.590), Vector3(0.082, 0.074, 0.064), Paint.BLUE_DARK if s < 0.0 else (Paint.WHITE if test else Paint.RED_DARK), 10, 8)
	_layer(hands)


# --- Drawing -------------------------------------------------------------------------------------------------------------------------
# Places on the icon go from 0 to 1.

func _shapes() -> Toy:
	var t := Portraits.Smooth.new()
	t.times = 4
	return t


## Puts what has been built on the icon, or on the part of it inside `clip`.
func _layer(t: Toy, place := Transform3D.IDENTITY, clip := _whole()) -> void:
	var mesh := t.mesh()
	var card := _area(clip, Portraits.RIM_SHADER, {shape = _studio(mesh, place, 0.0), ink = LINE, radius = RIM * _px})
	card.texture = _studio(mesh, place, LINES)
	card.uv = card.polygon


func _studio(mesh: ArrayMesh, place: Transform3D, outline: float) -> ViewportTexture:
	var v := SubViewport.new()
	v.size = _icon.size
	v.own_world_3d = true
	v.transparent_bg = true
	v.msaa_3d = Viewport.MSAA_8X
	v.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(v)
	var m := MeshInstance3D.new()
	m.mesh = mesh
	m.transform = place
	m.material_override = Models.toon(outline)
	v.add_child(m)
	var cam := Camera3D.new()
	cam.fov = 20.0
	v.add_child(cam)
	cam.look_at_from_position(Vector3(0, 1.0, 2.86), Vector3(0, 0.785, 0))
	cam.current = true
	return v.get_texture()


func _whole() -> PackedVector2Array:
	return PackedVector2Array([Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)])


func _scaled(points: PackedVector2Array) -> PackedVector2Array:
	return Transform2D.IDENTITY.scaled(Vector2.ONE * _px) * points


func _area(points: PackedVector2Array, code: String, values: Dictionary) -> Polygon2D:
	var shader := Shader.new()
	shader.code = code
	var mat := ShaderMaterial.new()
	mat.shader = shader
	for k: String in values:
		mat.set_shader_parameter(k, values[k])
	var p := Polygon2D.new()
	p.polygon = _scaled(points)
	p.material = mat
	_icon.add_child(p)
	return p


func _line(points: PackedVector2Array, wide: float, closed := false) -> void:
	var l := Line2D.new()
	l.points = _scaled(points)
	l.closed = closed
	l.width = wide * _px
	l.default_color = LINE
	l.sharp_limit = 8.0
	l.begin_cap_mode = Line2D.LINE_CAP_BOX
	l.end_cap_mode = Line2D.LINE_CAP_BOX
	l.antialiased = true
	_icon.add_child(l)


func _rays(points: PackedVector2Array, near: Color, far: Color, shine: float) -> void:
	_area(points, RAYS, {near = near, far = far, shine = shine, px = _px})


## Stripes all round, and a yellow middle with corners like those of the icon itself.
func _hazard() -> void:
	_area(_whole(), STRIPES, {one = Paint.YELLOW, two = Paint.INK, px = _px})
	var middle := PackedVector2Array()
	for k in 180:
		var way := Vector2.from_angle(TAU * k / 180.0)
		middle.append(Vector2(0.5, 0.5) + way.sign() * Vector2(pow(absf(way.x), 0.42), pow(absf(way.y), 0.42)) * 0.415)
	_rays(middle, Color("ffe06a"), Color("ffb71a"), 0.20)
	_line(middle, 0.014, true)


# --- Shapes --------------------------------------------------------------------------------------------------------------------------

## A spot of paint on a round side, `at` in degrees around and up.
func _spot(t: Toy, center: Vector3, radii: Vector3, at: Vector2, size: Vector2, color: Color, lift := 1.004, turn := 0.0) -> void:
	Items.drape(t, Items.shifted(Items.disc(size.x, size.y, 56), at, turn), color, Items.on_ball(center, radii * lift), Vector2(5, 5), true)


func _eye(t: Toy, x: float, y: float, w: float, h: float, light: Vector2, size: Vector3) -> void:
	Faces._put(t, Items.disc(w, h, 48), Paint.INK, x, y, 0.005, 0.0, false, size)
	Faces._put(t, Items.shifted(Items.disc(w * 0.36, 0.0, 28), light), Paint.WHITE, x, y, 0.009, 0.0, true, size)


func _shoulders(t: Toy, suit: Color) -> void:
	t.lathe(PackedVector2Array([Vector2(0, 0.20), Vector2(0.23, 0.20), Vector2(0.265, 0.36), Vector2(0.255, 0.48), Vector2(0.21, 0.56), Vector2(0.15, 0.61),
			Vector2(0, 0.64)]), suit, 14)
	for s: float in [-1.0, 1.0]:
		t.ball(Vector3(0.225 * s, 0.475, 0), Vector3(0.095, 0.095, 0.105), suit, 9, 7)


## Pip as on his portrait, with a shorter antenna: an icon has round corners.
func _pip(t: Toy) -> void:
	t.ball(Faces.HEAD, Faces.SIZE, Paint.SKIN, 12, 9)
	for s: float in [-1.0, 1.0]:
		Faces._put(t, Items.disc(0.044, 0.030, 40), Color("ff9f8c"), 0.178 * s, 0.712, 0.002)
		for q: Vector2 in [Vector2(0.144, 0.729), Vector2(0.178, 0.745), Vector2(0.166, 0.707)]:
			Faces._put(t, Items.disc(0.0075, 0.0, 16), Color("b9704c"), q.x * s, q.y, 0.006)
		_eye(t, 0.100 * s, 0.802, 0.052, 0.070, Vector2(0.0156, 0.0294), Faces.SIZE)
	# The grin.
	var w := 0.107
	var h := 0.111
	var mouth := PackedVector2Array()
	var teeth := PackedVector2Array()
	for k in 49:
		var q := Vector2.from_angle(PI + PI * k / 48.0) * Vector2(w, h)
		mouth.append(q)
		teeth.append(Vector2(q.x * 0.90, maxf(q.y * 0.94 - 0.003, -h * 0.44)))
	Faces._put(t, mouth, Faces.LIPS, 0.0, 0.724, 0.006)
	Faces._put(t, Geometry2D.intersect_polygons(mouth, Items.shifted(Items.disc(w * 0.62, h * 0.46, 40), Vector2(0, -h * 0.98)))[0], Color("ff7d7d"), 0.0, 0.724, 0.008)
	Faces._put(t, teeth, Paint.WHITE, 0.0, 0.724, 0.010, 0.0, true)
	Faces._put(t, Items.shifted(Items.rect(0.017, h * 0.42), Vector2(0, -h * 0.23)), Faces.LIPS, 0.0, 0.724, 0.013)

	var top := Vector3(-0.290, 1.170, 0)
	t.tube(Vector3(-0.17, 1.06, 0), top, 0.015, 0.015, Paint.INK, 6, 0.0)
	t.ball(top, Vector3.ONE * 0.05, Paint.RED, 9, 7)
	_spot(t, top, Vector3.ONE * 0.05, Vector2(-28, 30), Vector2(17, 13), Color("ffb3a6"), 1.01)
	var c := Vector3(0, 0.915, 0)
	var r := Vector3(0.285, 0.262, 0.275)
	t.dome(c, r, Paint.YELLOW, 14, 6)
	_spot(t, c, r, Vector2(-34, 47), Vector2(17, 8.5), Color("fff0a0"), 1.004, 24.0)
	_spot(t, c, r, Vector2(-4, 57), Vector2(5, 4), Color("fff0a0"))
	var brim := PackedVector2Array([Vector2(0.200, 0.892)])
	for k in 13:
		brim.append(Vector2(0.308, 0.919) + Vector2.from_angle(PI * (k / 12.0 - 0.5)) * Vector2(0.026, 0.028))
	brim.append(Vector2(0.270, 0.959))
	t.ink = false
	t.lathe(brim, Paint.ORANGE, 14)
	t.ink = true


## A Grunt from close by: a hood with a face in it, and horns.
func _grunt(t: Toy) -> void:
	t.ball(Faces.HEAD, HOOD, Paint.RED, 12, 9)
	_spot(t, Faces.HEAD, HOOD, Vector2(-36, 44), Vector2(13, 7), Color("ff8d80"), 1.004, 24.0)
	for ring: Array in [[Vector2(49.5, 40.5), Color("a51d1a"), 1.004], [Vector2(46, 37), Paint.CREAM, 1.010]]:
		Items.drape(t, Items.shifted(Items.disc(ring[0].x, ring[0].y, 56), Vector2(0, -7)), ring[1], Items.on_ball(Faces.HEAD, HOOD * ring[2]), Vector2(5, 5))
	for s: float in [-1.0, 1.0]:
		_eye(t, 0.090 * s, 0.782, 0.044, 0.062, Vector2(0.0123, 0.0223), HOOD)
		var brow: Array = Faces._at(0.094 * s, 0.862, 0.004, HOOD)
		t.ink = false
		Items.slab(t, Toy.round_rect(0.158, 0.050, 0.022, 8), 0.05, Paint.INK, 0.010, brow[0], Vector3(brow[1].x, brow[1].y, 25.0 * s))
		t.ink = true
		var horn := []
		for k in 8:
			var along := k / 7.0
			var b := deg_to_rad(lerpf(-52.0, 38.0, along))
			horn.append(Vector3((0.050 + 0.205 * cos(b)) * s, 1.075 + 0.205 * sin(b) * (1.0 if b < 0.0 else 1.12) - 0.018 * along, 0.012 * along))
		Items.rope(t, Items.curve(horn, 2), [0.086, 0.082, 0.074, 0.063, 0.050, 0.036, 0.021, 0.007], Paint.CREAM, 9)
	Faces._put(t, Toy.round_rect(0.166, 0.068, 0.026, 10), Paint.INK, 0.0, 0.672, 0.006, 0.0, false, HOOD)
	Faces._put(t, Toy.round_rect(0.142, 0.045, 0.015, 10), Paint.WHITE, 0.0, 0.672, 0.009, 0.0, true, HOOD)
	for x: float in [-0.036, 0.0, 0.036]:
		Faces._put(t, Items.shifted(Items.rect(0.0085, 0.050), Vector2(x, 0)), Paint.INK, 0.0, 0.672, 0.012, 0.0, false, HOOD)


## A parcel with really round edges, and tape that follows them.
func _parcel(t: Toy, center: Vector3, size: Vector3) -> void:
	var b := 0.03
	var steps := 6
	var m := (steps + 1) * 2
	var inner := size * 0.5 - Vector3.ONE * b
	var v := PackedVector3Array()
	var n := PackedVector3Array()
	var tri := PackedInt32Array()
	for f in 6:
		var axis := f / 2
		var first := v.size()
		for i in m:
			for j in m:
				var p := Vector3.ZERO
				p[axis] = size[axis] * (0.5 if f % 2 == 0 else -0.5)
				for side: Array in [[(axis + 1) % 3, i], [(axis + 2) % 3, j]]:
					var reach := inner[side[0]] + b * tan(PI * 0.25 * (1.0 - float(mini(side[1], m - 1 - side[1])) / steps))
					p[side[0]] = -reach if side[1] <= steps else reach
				var core := p.clamp(-inner, inner)
				var out := (p - core).normalized()
				v.append(core + out * b)
				n.append(out)
		for i in m - 1:
			for j in m - 1:
				var q := first + i * m + j
				Items._tri(v, n, tri, q, q + 1, q + m)
				Items._tri(v, n, tri, q + 1, q + m + 1, q + m)
	t.push(center)
	t._add(v, n, Paint.KRAFT, tri)

	v.clear()
	n.clear()
	tri.clear()
	var line := [[Vector3(0, inner.y, -inner.z), Vector3.UP]]
	for k in 13:
		line.append([Vector3(0, inner.y, inner.z), Vector3.UP.rotated(Vector3.RIGHT, PI * k / 24.0)])
	line.append([Vector3(0, -inner.y, inner.z), Vector3.BACK])
	for spot: Array in line:
		for x: float in [-0.06, 0.06]:
			v.append(spot[0] + spot[1] * (b + 0.0025) + Vector3(x, 0, 0))
			n.append(spot[1])
	for i in 14:
		Items._tri(v, n, tri, i * 2, i * 2 + 1, i * 2 + 2)
		Items._tri(v, n, tri, i * 2 + 1, i * 2 + 3, i * 2 + 2)
	t.ink = false
	t._add(v, n, Paint.TAPE, tri)
	t.ink = true
	t.pop()
