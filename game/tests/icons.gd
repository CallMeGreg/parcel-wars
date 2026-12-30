extends Node
## Draws the icons: every parcel and every captain as a picture of 256 by 256 with nothing behind it.
##
##   Godot --path game --resolution 320x200 res://tests/icons.tscn
##   Godot --path game --resolution 320x200 res://tests/icons.tscn -- --only=goose,captain_pip --out=/some/where --sheet=/some/where/sheet.png
##
## The models are the ones of the game with twice as many sides. The line around them is drawn afterwards, from the shape alone, so it is
## equally thick everywhere and a little thicker than in the game.

const SIZE := 256
const FINE := 4  ## how many times larger they are drawn
const FILL := 0.88
const RIM := 9.0  ## pixels of outline around the shape
const LINES := 5.4  ## pixels of outline inside it

## How each one is seen: turned (a negative turn shows its lit side), from above, leaning.
const ANGLES := {
	coffee = [-18, 18, 0], hats = [-30, 16, 0], weights = [-17, 16, 0], flyers = [-14, 10, 0], dynamite = [-20, 20, 0], party = [-16, 14, 0],
	empty = [-24, 28, 0], sauce = [-10, 14, 0], fireworks = [-12, 12, 0], bandage = [-12, 10, 0], gloves = [-14, 12, 0], ice = [-24, 14, 0], tent = [-22, 12, 0],
	dolls = [-10, 12, 0], needles = [-10, 12, 0], marksman = [-36, 12, 0], magnet = [-20, 16, 0], muscle = [-8, 10, 0], clover = [-12, 12, 0],
	jumbo = [-4, 16, 0], offers = [-14, 12, 0], rubber = [-10, 18, 0], chopper = [-56, 16, 0], bricks = [-26, 24, 0], goose = [-42, 12, 0],
	sticker = [-14, 10, 0], mirror = [-14, 10, 0], megaphone = [-2, 12, 0], ticking = [-24, 20, 0], chain = [-14, 14, 0],
	captain = [-14, 5, 0],
}

const RIM_SHADER := "
shader_type canvas_item;
uniform sampler2D shape;
uniform vec4 ink;
uniform float radius;
void fragment() {
	vec2 px = TEXTURE_PIXEL_SIZE;
	float near = texture(shape, UV).a;
	for (int ring = 1; ring <= 8; ring++) {
		float r = radius * float(ring) / 8.0;
		for (int k = 0; k < 28; k++) {
			float a = 6.2831853 * (float(k) + 0.5 * float(ring % 2)) / 28.0;
			near = max(near, texture(shape, UV + vec2(cos(a), sin(a)) * r * px).a);
		}
	}
	vec4 c = texture(TEXTURE, UV);
	float a = max(smoothstep(0.3, 0.7, near), c.a);
	COLOR = vec4(c.rgb + ink.rgb * (1.0 - c.a), a);
}"


## The kit with twice as many sides, or more.
class Smooth extends Toy:
	var times := 2

	func ball(center: Vector3, radii: Vector3, color: Color, segs := 12, rings := 8) -> Toy:
		return super(center, radii, color, segs * times, rings * times)

	func dome(center: Vector3, radii: Vector3, color: Color, segs := 14, rings := 5, down := 0.5) -> Toy:
		return super(center, radii, color, segs, rings * times, down)

	func lathe(profile: PackedVector2Array, color: Variant, segs := 14, center := Vector3.ZERO) -> Toy:
		return super(profile, color, segs * times, center)

	func torus(center: Vector3, big: float, small: float, color: Color, from := 0.0, to := 360.0, segs := 18, sides := 8) -> Toy:
		return super(center, big, small, color, from, to, segs * times, sides * times)


var a := {out = "res://assets/parcels"}
var _color: SubViewport
var _shape: SubViewport
var _final: SubViewport
var _done := {}


func _ready() -> void:
	for arg in OS.get_cmdline_user_args():
		var pair := arg.trim_prefix("--").split("=", true, 1)
		if pair.size() == 2:
			a[pair[0]] = pair[1]
	RenderingServer.global_shader_parameter_set("bend", 0.0)
	RenderingServer.global_shader_parameter_set("haze_range", Vector2(900, 1000))
	_color = _studio()
	_shape = _studio()
	_final = SubViewport.new()
	_final.size = Vector2i.ONE * SIZE * FINE
	_final.transparent_bg = true
	_final.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(_final)
	var card := TextureRect.new()
	card.texture = _color.get_texture()
	card.size = Vector2.ONE * SIZE * FINE
	var shader := Shader.new()
	shader.code = RIM_SHADER
	var mat := ShaderMaterial.new()
	mat.shader = shader
	mat.set_shader_parameter("shape", _shape.get_texture())
	mat.set_shader_parameter("ink", Color(0.07, 0.075, 0.16))
	mat.set_shader_parameter("radius", RIM * FINE)
	card.material = mat
	_final.add_child(card)
	Items.fine = 2
	var names: Array = Content.PARCELS.keys()
	for id: String in Content.CAPTAINS:
		names.append("captain_" + id)
	if a.has("only"):
		names = Array(String(a.only).split(","))
	var folder := ProjectSettings.globalize_path(a.out)
	DirAccess.make_dir_recursive_absolute(folder)
	for id: String in names:
		await _draw(id)
		_done[id].save_png(folder.path_join(id + ".png"))
	print("%d icons in %s" % [names.size(), folder])
	Items.fine = 1
	if a.has("sheet"):
		_sheet(names).save_png(a.sheet)
	get_tree().quit()


func _studio() -> SubViewport:
	var v := SubViewport.new()
	v.size = Vector2i.ONE * SIZE * FINE
	v.own_world_3d = true
	v.transparent_bg = true
	v.msaa_3d = Viewport.MSAA_4X
	v.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(v)
	var cam := Camera3D.new()
	cam.name = "Camera"
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	v.add_child(cam)
	cam.current = true
	return v


func _draw(id: String) -> void:
	var captain := id.begins_with("captain_")
	var angle: Array = ANGLES["captain" if captain else id]
	var turn := Basis.from_euler(Vector3(0, deg_to_rad(angle[0]), deg_to_rad(angle[2])))
	var cam := Basis.from_euler(Vector3(deg_to_rad(-angle[1]), 0, 0))
	var meshes: Array[ArrayMesh] = []
	if captain:
		meshes = Faces.bust(Smooth.new(), Smooth.new(), id.trim_prefix("captain_"))
	else:
		var t := Smooth.new()
		Items.build(t, "item_" + id)
		meshes.append(t.mesh())
	# Faces want the light from the front.
	RenderingServer.global_shader_parameter_set("sun", (Vector3(-0.42, 0.40, 0.82) if captain else Vector3(-0.45, 0.78, 0.44)).normalized())
	# Frame the paint, not the outline.
	var low := Vector2.INF
	var high := -Vector2.INF
	for m in meshes:
		var arrays := m.surface_get_arrays(0)
		var points: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var uv: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV]
		for k in points.size():
			if uv[k].x < 0.5:
				var w := turn * points[k]
				var seen := Vector2(w.dot(cam.x), w.dot(cam.y))
				low = low.min(seen)
				high = high.max(seen)
	var most := maxf(high.x - low.x, high.y - low.y)
	var middle := (low + high) * 0.5
	var junk: Array[Node] = []
	for v: SubViewport in [_color, _shape]:
		var c := v.get_node("Camera") as Camera3D
		c.size = most * SIZE / (SIZE * FILL - RIM * 2.0)
		c.basis = cam
		c.position = cam.x * middle.x + cam.y * middle.y + cam.z * 20.0
		for m in meshes:
			var node := MeshInstance3D.new()
			node.mesh = m
			node.basis = turn
			var mat := ShaderMaterial.new()
			mat.shader = load("res://shaders/toon.gdshader")
			mat.set_shader_parameter("outline", LINES * c.size / SIZE if v == _color else 0.0)
			node.material_override = mat
			v.add_child(node)
			junk.append(node)
	for i in 4:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var img := _final.get_texture().get_image()
	img.convert(Image.FORMAT_RGBA8)
	for i in 2:
		img.shrink_x2()
	_done[id] = img
	for n in junk:
		n.free()


## All of them at full size, and at the size of a finger tip on a label and on cardboard.
func _sheet(names: Array) -> Image:
	var cols := 9
	var rows := ceili(float(names.size()) / cols)
	var w := cols * SIZE
	var small := 44
	var strip := small + 16
	var per := floori(float(w - 16) / strip)
	var lines := ceili(float(names.size()) / per)
	var out := Image.create(w, rows * SIZE + lines * strip * 2 + 32, false, Image.FORMAT_RGBA8)
	out.fill(Color("cfd6df"))
	for i in names.size():
		out.blend_rect(_done[names[i]], Rect2i(0, 0, SIZE, SIZE), Vector2i(i % cols, i / cols) * SIZE)
	for k in 2:
		var top := rows * SIZE + 8 + k * (lines * strip + 8)
		out.fill_rect(Rect2i(0, top, w, lines * strip), [Paint.PAPER, Paint.KRAFT][k])
		for i in names.size():
			var img: Image = _done[names[i]].duplicate()
			img.shrink_x2()
			img.resize(small, small, Image.INTERPOLATE_LANCZOS)
			out.blend_rect(img, Rect2i(0, 0, small, small), Vector2i(16 + (i % per) * strip, top + 8 + (i / per) * strip))
	return out


## The captains from the front. In the game they only ever show their backs, so their faces live here: the hats are the ones of the game,
## pushed back a little, on a bigger head.
class Faces:
	const HAIR := Color("7a4a30")
	const LIPS := Color("7a1f2b")
	const HEAD := Vector3(0, 0.79, 0)
	const SIZE := Vector3(0.265, 0.245, 0.235)
	const HAT := {pip = 0.095, moose = 0.095, dash = 0.075, fuse = 0.09, penny = 0.02, mix = 0.045}

	static func bust(hat: Toy, t: Toy, id: String) -> Array[ArrayMesh]:
		People.build(hat, "captain_" + id)
		_hat_only(hat, HAT[id])
		_shoulders(t, id)
		t.ball(HEAD, SIZE, Paint.SKIN, 11, 8)
		match id:
			"pip": _pip(t)
			"moose": _moose(t)
			"dash": _dash(t)
			"fuse": _fuse(t)
			"penny": _penny(t)
			"mix": _mix(t)
		return [hat.mesh(), t.mesh()]

	## Of the whole captain, keeps what belongs to the head, without the head itself, turned round and lifted.
	static func _hat_only(t: Toy, lift: float) -> void:
		var skin := 0
		var first := -1
		for k in t._v.size():
			if is_equal_approx(t._uv2[k].x, People.HEAD) and t._c[k].is_equal_approx(Paint.SKIN):
				first = k if first < 0 else first
				skin += 1
		var kept := PackedInt32Array()
		for k in range(0, t._i.size(), 3):
			var v := t._i[k]
			# A shape and its outline follow each other. Collars and scarves are done again below.
			if is_equal_approx(t._uv2[v].x, People.HEAD) and (v < first or v >= first + skin * 2) and t._v[v].y > 0.71:
				kept.append_array([v, t._i[k + 1], t._i[k + 2]])
		var used := {}
		for v in kept:
			used[v] = true
		t._i = kept
		for k in t._v.size():
			t._v[k] = Vector3(-t._v[k].x, t._v[k].y + lift, -t._v[k].z) if used.has(k) else HEAD
			t._n[k] = Vector3(-t._n[k].x, t._n[k].y, -t._n[k].z)

	static func _shoulders(t: Toy, id: String) -> void:
		var wide := 1.24 if id == "moose" else 1.0
		t.push(Vector3.ZERO, Vector3.ZERO, Vector3(wide, 1, 1))
		t.lathe(PackedVector2Array([Vector2(0, 0.385), Vector2(0.23, 0.385), Vector2(0.26, 0.41), Vector2(0.255, 0.48), Vector2(0.21, 0.56), Vector2(0.15, 0.61),
				Vector2(0, 0.64)]), Paint.BLUE, 14)
		for s: float in [-1.0, 1.0]:
			t.ball(Vector3(0.225 * s, 0.475, 0), Vector3(0.090, 0.090, 0.105), Paint.BLUE, 9, 7)
		t.pop()
		# The strap of the satchel, and the star that says who is in charge.
		if id not in ["mix", "penny"]:
			Items.rope(t, Items.curve([Vector3(-0.20 * wide, 0.575, 0.06), Vector3(-0.09 * wide, 0.50, 0.225), Vector3(0.04 * wide, 0.435, 0.260),
					Vector3(0.07 * wide, 0.415, 0.262)], 3), 0.045, Paint.KRAFT, 7, Items.OPEN, 0.4, Vector3(0.3, 0.4, 1))
		Items.emblem(t, Toy.star(5, 0.070, 0.033), Paint.YELLOW, Vector3(0.150 * wide, 0.478, 0.205), Vector3(-26, 30, 0), 0.016, 0.02)

	## A place on the face and how the skin lies there.
	static func _at(x: float, y: float, out := 0.0, size := SIZE) -> Array:
		var u := Vector2(x / size.x, (y - HEAD.y) / size.y)
		var z := sqrt(maxf(0.0, 1.0 - u.length_squared())) * size.z
		var n := (Vector3(x, y - HEAD.y, z) / (size * size)).normalized()
		return [Vector3(x, y, z) + n * (0.006 + out), Vector3(rad_to_deg(-asin(n.y)), rad_to_deg(atan2(n.x, n.z)), 0)]

	static func _put(t: Toy, shape: PackedVector2Array, color: Color, x: float, y: float, out := 0.0, roll := 0.0, glow := false, size := SIZE) -> void:
		var spot := _at(x, y, out, size)
		Items.decal(t, Items.shifted(shape, Vector2.ZERO, roll), color, spot[0], spot[1], glow)

	static func _eye(t: Toy, x: float, y: float, w: float, h: float) -> void:
		_put(t, Items.disc(w, h, 14), Paint.INK, x, y, 0.004)
		_put(t, Items.disc(w * 0.36, 0.0, 8), Paint.WHITE, x + w * 0.32, y + h * 0.40, 0.009, 0.0, true)

	static func _brow(t: Toy, x: float, y: float, w: float, h: float, roll: float, color := HAIR, out := 0.014) -> void:
		var spot := _at(x, y, out)
		t.ink = false
		Items.slab(t, Toy.round_rect(w, h, h * 0.48, 3), 0.04, color, 0.010, spot[0], spot[1] + Vector3(0, 0, roll))
		t.ink = true

	static func _blush(t: Toy, x := 0.172, y := 0.715) -> void:
		for s: float in [-1.0, 1.0]:
			_put(t, Items.disc(0.042, 0.028, 10), Color("ff9f8c"), x * s, y, 0.002)

	## An open mouth, flat on top.
	static func _grin(t: Toy, x: float, y: float, w: float, h: float, roll := 0.0, teeth := 0.42) -> void:
		var p := PackedVector2Array()
		for k in 11:
			var a := PI + PI * k / 10.0
			p.append(Vector2(cos(a) * w * 0.5, sin(a) * h))
		_put(t, p, LIPS, x, y, 0.005, roll)
		var top := PackedVector2Array()
		for q in p:
			top.append(Vector2(q.x * 0.90, maxf(q.y * 0.94, -h * teeth)))
		_put(t, top, Paint.WHITE, x, y - 0.003, 0.010, roll, true)

	static func _smile(t: Toy, points: Array, thick := 0.013) -> void:
		var line: Array = []
		for p: Vector2 in points:
			line.append(_at(p.x, p.y, 0.0)[0])
		t.ink = false
		Items.rope(t, Items.curve(line, 4), thick, LIPS, 6)
		t.ink = true

	## First day, first helmet, can't believe it.
	static func _pip(t: Toy) -> void:
		_blush(t)
		for s: float in [-1.0, 1.0]:
			_eye(t, 0.098 * s, 0.800, 0.048, 0.066)
			_brow(t, 0.108 * s, 0.893, 0.075, 0.022, -10.0 * s)
			for q: Vector2 in [Vector2(0.140, 0.728), Vector2(0.172, 0.744), Vector2(0.160, 0.708)]:
				_put(t, Items.disc(0.0075, 0.0, 6), Color("b9704c"), q.x * s, q.y, 0.006)
		_grin(t, 0.0, 0.722, 0.165, 0.088)
		_put(t, Items.rect(0.016, 0.034), LIPS, 0.0, 0.704, 0.013)

	## Carries the piano and the man who plays it.
	static func _moose(t: Toy) -> void:
		for s: float in [-1.0, 1.0]:
			_eye(t, 0.108 * s, 0.812, 0.034, 0.042)
			_brow(t, 0.112 * s, 0.876, 0.135, 0.046, -5.0 * s)
			# A moustache with room for two.
			Items.rope(t, Items.curve([Vector3(0.0, 0.722, 0.262), Vector3(0.095 * s, 0.712, 0.255), Vector3(0.190 * s, 0.662, 0.185),
					Vector3(0.232 * s, 0.700, 0.135)], 3), [0.044, 0.060, 0.044, 0.010], HAIR, 8)
		t.ink = false
		t.ball(Vector3(0, 0.768, 0.250), Vector3(0.056, 0.044, 0.046), Color("ffb184"), 9, 6)
		t.ink = true

	## Already there.
	static func _dash(t: Toy) -> void:
		for s: float in [-1.0, 1.0]:
			_eye(t, 0.098 * s, 0.786, 0.043, 0.050)
			_brow(t, 0.100 * s, 0.842, 0.125, 0.034, 15.0 * s, Paint.INK)
		_grin(t, 0.040, 0.712, 0.150, 0.056, 13.0, 0.9)
		_put(t, Items.rect(0.090, 0.034), Color("e79a68"), -0.172, 0.722, 0.006, -28.0)
		_put(t, Items.rect(0.030, 0.034), Color("ffe3c6"), -0.172, 0.722, 0.009, -28.0)
		t.torus(Vector3(0, 0.575, 0), 0.180, 0.066, Paint.RED, 0, 360, 14, 6)

	## Has had two accidents, both on purpose.
	static func _fuse(t: Toy) -> void:
		_put(t, Items.scallop(5, 0.075, 0.056, 3), Color("a08a7c"), 0.180, 0.722, 0.002)
		_put(t, Items.scallop(5, 0.042, 0.030, 3), Color("a08a7c"), -0.190, 0.790, 0.002)
		for e: Array in [[0.102, 0.808, 0.066, 0.074, 0.028], [-0.100, 0.798, 0.048, 0.046, 0.022]]:
			_put(t, Items.disc(e[2] + 0.012, e[3] + 0.012, 18), Paint.INK, e[0], e[1], 0.003)
			_put(t, Items.disc(e[2], e[3], 18), Paint.WHITE, e[0], e[1], 0.008, 0.0, true)
			_put(t, Items.disc(e[4], e[4] * 1.1, 12), Paint.INK, e[0] * 0.94, e[1], 0.013)
		_brow(t, 0.118, 0.910, 0.105, 0.032, 20.0, Paint.INK)
		_brow(t, -0.110, 0.868, 0.060, 0.030, -14.0, Paint.INK)
		_grin(t, 0.0, 0.716, 0.225, 0.084, 0.0, 1.0)
		for x: float in [-0.066, -0.022, 0.022, 0.066]:
			_put(t, Items.rect(0.009, 0.060 if absf(x) < 0.05 else 0.046), LIPS, x, 0.690 if absf(x) < 0.05 else 0.695, 0.014)

	## Knows what everything costs.
	static func _penny(t: Toy) -> void:
		# Her hair goes all the way round; the face looks out of it.
		var c := Vector3(0, 0.758, 0.135)
		var r := Vector3(0.228, 0.200, 0.195)
		t.ball(c, r, Paint.SKIN, 12, 9)
		var on := func(x: float, y: float, out: float) -> Vector3:
			var u := Vector2(x / r.x, (y - c.y) / r.y)
			return Vector3(x, y, c.z + sqrt(maxf(0.0, 1.0 - u.length_squared())) * r.z + out)
		for s: float in [-1.0, 1.0]:
			var spot: Vector3 = on.call(0.098 * s, 0.785, 0.0)
			Items.decal(t, Items.disc(0.080, 0.0, 20), Paint.INK, spot + Vector3(0, 0, 0.012), Vector3(-4, 16.0 * s, 0))
			Items.decal(t, Items.disc(0.064, 0.0, 20), Color("eefafd"), spot + Vector3(0, 0, 0.017), Vector3(-4, 16.0 * s, 0), true)
			Items.decal(t, Items.disc(0.030, 0.040, 12), Paint.INK, spot + Vector3(-0.006 * s, -0.006, 0.023), Vector3(-4, 16.0 * s, 0))
			Items.decal(t, Items.disc(0.012, 0.0, 8), Paint.WHITE, spot + Vector3(-0.006 * s + 0.010, 0.012, 0.027), Vector3(-4, 16.0 * s, 0), true)
			Items.decal(t, Items.disc(0.034, 0.022, 9), Color("ff9f8c"), on.call(0.150 * s, 0.690, 0.006), Vector3(16, 34.0 * s, 0))
		Items.rope(t, PackedVector3Array([on.call(-0.026, 0.790, 0.016), on.call(0.026, 0.790, 0.016)]), 0.010, Paint.INK, 5, Items.OPEN)
		t.ink = false
		Items.rope(t, Items.curve([on.call(-0.048, 0.672, 0.004), on.call(0.004, 0.656, 0.004), on.call(0.058, 0.684, 0.004)], 4), 0.013, LIPS, 6)
		t.ink = true
		# A pencil behind the ear, for when it adds up.
		Items.rope(t, PackedVector3Array([Vector3(0.255, 0.70, 0.06), Vector3(0.330, 0.875, 0.16), Vector3(0.352, 0.927, 0.19), Vector3(0.370, 0.968, 0.213)]),
				[0.032, 0.032, 0.032, 0.004], [Paint.YELLOW, Paint.CREAM, Paint.CREAM], 6, Items.FLAT)
		for s: float in [-1.0, 1.0]:
			Items.slab(t, PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.115 * s, 0.045), Vector2(0.118 * s, -0.040), Vector2(0.050 * s, -0.080)]), 0.035,
					Paint.WHITE, 0.010, Vector3(0.004 * s, 0.560, 0.205), Vector3(-26, 12.0 * s, 0))

	## One lens for each side.
	static func _mix(t: Toy) -> void:
		var lens := PackedVector2Array([Vector2(-0.092, 0.050), Vector2(0.092, 0.050), Vector2(0.088, -0.012), Vector2(0.050, -0.058), Vector2(-0.040, -0.058),
				Vector2(-0.084, -0.016)])
		for s: float in [-1.0, 1.0]:
			var spot: Vector3 = _at(0.112 * s, 0.790, 0.016)[0]
			Items.emblem(t, lens, Paint.RED if s > 0.0 else Paint.BLUE, spot, Vector3(0, 20.0 * s, 0), 0.016, 0.014, 0.03)
			Items.decal(t, PackedVector2Array([Vector2(-0.060, -0.006), Vector2(-0.036, -0.040), Vector2(-0.008, 0.036), Vector2(-0.040, 0.036)]), Color(1, 1, 1),
					spot + Vector3(0.004 * s, 0, 0.0165), Vector3(0, 20.0 * s, 0), true)
		Items.rope(t, PackedVector3Array([_at(-0.030, 0.812, 0.016)[0], _at(0.030, 0.812, 0.016)[0]]), 0.013, Paint.INK, 5, Items.OPEN)
		_brow(t, 0.130, 0.880, 0.110, 0.028, 14.0, Paint.INK)
		_smile(t, [Vector2(-0.045, 0.682), Vector2(0.020, 0.674), Vector2(0.095, 0.712)])
		# The collar is up, of course.
		for s: float in [-1.0, 1.0]:
			Items.slab(t, PackedVector2Array([Vector2(0.015 * s, -0.125), Vector2(0.21 * s, 0.0), Vector2(0.285 * s, 0.135), Vector2(0.17 * s, 0.090),
					Vector2(0.05 * s, 0.020)]), 0.05, Paint.KRAFT_LIGHT, 0.014, Vector3(0, 0.555, 0.205), Vector3(-10, 26.0 * s, 0))
