class_name Bits
extends MultiMeshInstance3D
## Everything that flies off: chunks, sparks, puffs, confetti. A bit is set once and flies by itself in the shader, so a thousand of
## them cost nothing per frame.

enum { CHUNK, PUFF, SPARK, PAPER }
const MOST := 900

var now := 0.0
var scrolled := 0.0
var calm := false  ## fewer of them, for "reduce effects"
var _next := 0
var _mat := ShaderMaterial.new()


func _init() -> void:
	var t := Toy.new()
	t.ink = false
	t.box(Vector3.ZERO, Vector3.ONE, Color.WHITE, 0.12)
	# The shader needs UV corners for the round ones, so the mesh is a cube whose UV cover its front.
	var cube := BoxMesh.new()
	cube.size = Vector3.ONE
	multimesh = MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.use_colors = true
	multimesh.use_custom_data = true
	multimesh.mesh = _shape()
	multimesh.instance_count = MOST
	for i in MOST:
		multimesh.set_instance_transform(i, Transform3D(Basis(Vector3.ZERO, Vector3.ZERO, Vector3(-99, 1, 0)), Vector3.ZERO))
	_mat.shader = preload("res://shaders/bits.gdshader")
	material_override = _mat
	custom_aabb = AABB(Vector3(-60, -60, -120), Vector3(120, 120, 160))


## A cube with a square's UV on every face.
static func _shape() -> ArrayMesh:
	var s := SurfaceTool.new()
	s.begin(Mesh.PRIMITIVE_TRIANGLES)
	for f in 6:
		var axis := f / 2
		var dir := 1.0 if f % 2 == 0 else -1.0
		var n := Vector3.ZERO
		n[axis] = dir
		var u := Vector3.ZERO
		u[(axis + 1) % 3] = 1.0
		var w := n.cross(u)
		for k: Vector2 in [Vector2(-1, -1), Vector2(1, 1), Vector2(1, -1), Vector2(-1, -1), Vector2(-1, 1), Vector2(1, 1)]:
			s.set_normal(n)
			s.set_uv(k * 0.5 + Vector2(0.5, 0.5))
			s.add_vertex((n + u * k.x + w * k.y) * 0.5)
	return s.commit()


func tick(dt: float, scroll: float) -> void:
	now += dt
	scrolled += scroll
	_mat.set_shader_parameter("now", now)
	_mat.set_shader_parameter("scrolled", scrolled)


func one(kind: int, at: Vector3, v: Vector3, color: Color, size: float, life: float, gravity := 9.0, spin := 8.0) -> void:
	multimesh.set_instance_transform(_next, Transform3D(Basis(v, Vector3(gravity, spin, size), Vector3(now, life, kind)), at))
	multimesh.set_instance_color(_next, color)
	multimesh.set_instance_custom_data(_next, Color(scrolled, 0, 0, 0))
	_next = (_next + 1) % MOST


## n bits in all directions, upwards more than down.
func burst(kind: int, at: Vector3, n: int, speed: float, colors: Array, size := 0.12, life := 0.7, gravity := 11.0) -> void:
	if calm:
		n = ceili(n * 0.4)
	for i in n:
		var a := randf() * TAU
		var up := randf_range(0.35, 1.0)
		var v := Vector3(cos(a), 0.0, sin(a)) * speed * randf_range(0.3, 1.0) + Vector3.UP * speed * up
		one(kind, at, v, colors[randi() % colors.size()], size * randf_range(0.6, 1.3), life * randf_range(0.7, 1.2), gravity, randf_range(-14.0, 14.0))
