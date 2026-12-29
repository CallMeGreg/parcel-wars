class_name Models
## Every model of the game by name, built the first time it is asked for.

const SHELVES := ["res://src/view/people.gd", "res://src/view/items.gd", "res://src/view/props.gd", "res://src/view/hulks.gd"]

static var _kept := {}
static var _where := {}


static func names() -> Array:
	if _where.is_empty():
		for path: String in SHELVES:
			var shelf: GDScript = load(path)
			for n: String in shelf.HAS:
				_where[n] = shelf
	return _where.keys()


static func get_mesh(name: String) -> ArrayMesh:
	if not _kept.has(name):
		names()
		var t := Toy.new()
		if _where.has(name):
			_where[name].build(t, name)
		else:
			Goods.build(t, name)
		_kept[name] = t.mesh()
	return _kept[name]


static func toon(outline := 0.035) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = preload("res://shaders/toon.gdshader")
	m.set_shader_parameter("outline", outline)
	return m


## A single object with its own material, so it can flash by itself.
static func thing(name: String, outline := 0.035) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = get_mesh(name)
	m.material_override = toon(outline)
	m.extra_cull_margin = 60.0
	return m
