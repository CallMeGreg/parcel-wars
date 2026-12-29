class_name Digits
extends MultiMeshInstance3D
## All the numbers standing in the world, in one draw. Call begin(), write() for each number, end().

const CHARS := "0123456789+-x?!/%k.MAX"
const WIDTH := {"0": 0.514, "1": 0.40, "2": 0.512, "3": 0.51, "4": 0.504, "5": 0.516, "6": 0.512, "7": 0.512, "8": 0.51, "9": 0.51, "+": 0.445,
	"-": 0.447, "x": 0.451, "?": 0.393, "!": 0.279, "/": 0.281, "%": 0.754, "k": 0.574, ".": 0.271, "M": 0.77, "A": 0.576, "X": 0.562}
const MOST := 160

var _n := 0


func _init() -> void:
	var quad := QuadMesh.new()
	quad.size = Vector2.ONE
	multimesh = MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.use_colors = true
	multimesh.use_custom_data = true
	multimesh.mesh = quad
	multimesh.instance_count = MOST
	multimesh.visible_instance_count = 0
	var m := ShaderMaterial.new()
	m.shader = preload("res://shaders/digits.gdshader")
	m.set_shader_parameter("atlas", preload("res://assets/art/digits.png"))
	m.render_priority = 2
	material_override = m
	custom_aabb = AABB(Vector3(-60, -60, -120), Vector3(120, 120, 160))


func begin() -> void:
	_n = 0


## Centred on `at`; `size` is the height of a character. `basis_` turns the whole number.
func write(text: String, at: Vector3, size: float, color := Color.WHITE, basis_ := Basis.IDENTITY) -> void:
	var wide := 0.0
	for ch in text:
		wide += WIDTH.get(ch, 0.5)
	var scale_ := size / 0.55  # a character fills a little over half of its cell
	var x := -wide * 0.5 * scale_
	for ch in text:
		if _n >= MOST:
			return
		var w: float = float(WIDTH.get(ch, 0.5)) * scale_
		multimesh.set_instance_transform(_n, Transform3D(basis_.scaled_local(Vector3.ONE * scale_), at + basis_.x * (x + w * 0.5) + basis_.z * 0.004 * _n))
		multimesh.set_instance_color(_n, color)
		multimesh.set_instance_custom_data(_n, Color(CHARS.find(ch), 0, 0, 0))
		_n += 1
		x += w


func end() -> void:
	multimesh.visible_instance_count = _n
