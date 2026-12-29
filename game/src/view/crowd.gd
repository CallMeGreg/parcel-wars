class_name Crowd
extends MultiMeshInstance3D
## Many copies of one model, written anew every frame. put() for each, then flush().

const STRIDE := 20

var _buffer := PackedFloat32Array()
var _most := 0
var _n := 0


func _init(mesh_: Mesh, most: int, shader := "crowd", priority := 0) -> void:
	_most = most
	multimesh = MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.use_colors = true  # without it the Compatibility renderer multiplies by whatever is in memory
	multimesh.use_custom_data = true
	multimesh.mesh = mesh_
	multimesh.instance_count = most
	multimesh.visible_instance_count = 0
	_buffer.resize(most * STRIDE)
	_buffer.fill(1.0)
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/%s.gdshader" % shader)
	m.render_priority = priority
	material_override = m
	custom_aabb = AABB(Vector3(-60, -60, -120), Vector3(120, 120, 160))


## Upright, turned by `yaw`, squashed by `tall`.
func put(x: float, y: float, z: float, size: float, tall := 1.0, yaw := 0.0, a := 0.0, b := 0.0, c := 0.0, d := 0.0) -> void:
	if _n >= _most:
		return
	var o := _n * STRIDE
	_n += 1
	var co := size
	var si := 0.0
	if yaw != 0.0:
		co = cos(yaw) * size
		si = sin(yaw) * size
	_buffer[o] = co
	_buffer[o + 1] = 0.0
	_buffer[o + 2] = si
	_buffer[o + 3] = x
	_buffer[o + 4] = 0.0
	_buffer[o + 5] = size * tall
	_buffer[o + 6] = 0.0
	_buffer[o + 7] = y
	_buffer[o + 8] = -si
	_buffer[o + 9] = 0.0
	_buffer[o + 10] = co
	_buffer[o + 11] = z
	_buffer[o + 16] = a
	_buffer[o + 17] = b
	_buffer[o + 18] = c
	_buffer[o + 19] = d


## Any size along each axis; for shadows and streaks.
func lay(x: float, y: float, z: float, sx: float, sz: float, yaw := 0.0, a := 0.0) -> void:
	if _n >= _most:
		return
	var o := _n * STRIDE
	_n += 1
	var co := cos(yaw)
	var si := sin(yaw)
	_buffer[o] = co * sx
	_buffer[o + 1] = 0.0
	_buffer[o + 2] = si * sz
	_buffer[o + 3] = x
	_buffer[o + 4] = 0.0
	_buffer[o + 5] = 1.0
	_buffer[o + 6] = 0.0
	_buffer[o + 7] = y
	_buffer[o + 8] = -si * sx
	_buffer[o + 9] = 0.0
	_buffer[o + 10] = co * sz
	_buffer[o + 11] = z
	_buffer[o + 16] = a


func flush() -> void:
	if _n > 0 or multimesh.visible_instance_count > 0:
		multimesh.buffer = _buffer
	multimesh.visible_instance_count = _n
	visible = _n > 0
	_n = 0


## A flat square on the ground, one metre wide.
static func ground_quad() -> Mesh:
	var p := PlaneMesh.new()
	p.size = Vector2.ONE
	return p
