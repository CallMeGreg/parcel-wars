class_name Models
## Every model of the game by name, built the first time it is asked for. Units are metres; people face the camera (+z) unless noted.

static var _kept := {}


static func get_mesh(name: String) -> ArrayMesh:
	if not _kept.has(name):
		var t := Toy.new()
		People.build(t, name) if People.HAS.has(name) else Goods.build(t, name)
		_kept[name] = t.mesh()
	return _kept[name]
