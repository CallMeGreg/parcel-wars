extends Node
## Contact sheets of the items, props and bosses. The window stays small; the picture comes from a viewport of any size.
##
##   Godot --path game res://tests/models_sheet.tscn -- --what=items --out=/some/where/items.png --size=1600x900
##
## what:  items | props | hulks | names (with --names=item_coffee,wall) | road (the real camera, with --names)
## turn, pitch: how the models are seen. cols, gap=1.4x1.5: the grid. spin=4: every model from that many sides. fit=1: each fills its cell.

const PLAIN := Transform3D.IDENTITY

var a := {what = "items", out = "", size = "1600x900", outline = "0.03", bg = "cfd6df"}
var _count := {}


func _ready() -> void:
	for arg in OS.get_cmdline_user_args():
		var pair := arg.trim_prefix("--").split("=", true, 1)
		if pair.size() == 2:
			a[pair[0]] = pair[1]
	var size := String(a.size).split("x")
	var view := SubViewport.new()
	view.size = Vector2i(int(size[0]), int(size[1]))
	view.own_world_3d = true
	view.msaa_3d = Viewport.MSAA_4X
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(view)
	if a.what == "road":
		_road(view)
	else:
		_sheet(view)
	for i in 6:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	view.get_texture().get_image().save_png(a.out)
	for n: String in _count:
		print("%-18s %5d" % [n, _count[n]])
	get_tree().quit()


func _entries() -> Array:
	match String(a.what):
		"items": return Array(Items.HAS)
		"props": return ["gate_blue", "gate_red", "gate_small", "=wall", "=roller", "coin_crate", "coin", "=courier", "=copter", "=copter_blue",
			"goose", "ball", "rocket", "bomb_parcel", "parcel_small", "=thief"]
		"hulks": return ["=forklift", "=forklift_open", "truck_van", "truck_tanker", "truck_tow", "=carrier", "=sender", "=sender_roar"]
	return Array(String(a.names).split(","))


## What a name stands for: one model, or (with "=") several put together the way the game does it.
func _pieces(entry: String) -> Array:
	match entry:
		"=wall":
			return [["wall", PLAIN], ["wall", _at(0, 0, -1.5)], ["wall_end", _at(0, 0, 0.75)]]
		"=roller":
			return [["roller_body", PLAIN], ["roller_drum", Transform3D(PLAIN.basis, RoadProps.ROLLER_DRUM)]]
		"=courier":
			var out := [["courier_body", PLAIN], ["parcel_small", Transform3D(PLAIN.basis, RoadProps.COURIER_PARCEL)]]
			for r: Vector3 in RoadProps.ROTORS:
				out.append(["courier_rotor", Transform3D(Basis(Vector3.UP, r.x * 2.0), r)])
			return out
		"=copter":
			return [["copter_body", PLAIN], ["copter_rotor", Transform3D(PLAIN.basis, RoadProps.COPTER_ROTOR)], ["copter_tail", Transform3D(PLAIN.basis,
					RoadProps.COPTER_TAIL)]]
		"=copter_blue":
			var flip := Basis(Vector3.UP, PI)
			return [["copter_blue_body", PLAIN], ["copter_rotor", Transform3D(flip, flip * RoadProps.COPTER_ROTOR)], ["copter_tail", Transform3D(flip,
					flip * RoadProps.COPTER_TAIL)]]
		"=thief":
			return [["thief", PLAIN], ["thief_rotor", Transform3D(PLAIN.basis, RoadProps.THIEF_ROTOR)]]
		"=forklift":
			var out := [["forklift_body", PLAIN], ["forklift_fork", PLAIN]]
			for i in 3:
				out.append(["forklift_box", Transform3D(PLAIN.basis, Hulks.FORKLIFT_BOX + Vector3(0, i * Hulks.FORKLIFT_BOX_STEP, 0))])
			return out
		"=forklift_open":
			return [["forklift_body", PLAIN], ["forklift_fork", PLAIN]]
		"=carrier":
			var out := [["carrier_body", PLAIN], ["carrier_eye", Transform3D(PLAIN.basis, Hulks.CARRIER_EYE)]]
			for r: Vector3 in Hulks.CARRIER_ROTORS:
				out.append(["carrier_rotor", Transform3D(Basis(Vector3.UP, r.x + r.z), r)])
			return out
		"=sender", "=sender_roar":
			var roar := 1.0 if entry.ends_with("roar") else 0.0
			var right := Transform3D(Basis(Vector3.RIGHT, deg_to_rad(-80.0 * roar)), Hulks.SENDER_SHOULDER)
			var left := Transform3D(Basis(Vector3.RIGHT, deg_to_rad(-25.0 * roar)), Hulks.SENDER_SHOULDER)
			return [["sender_body", PLAIN], ["sender_jaw", Transform3D(Basis(Vector3.RIGHT, deg_to_rad(20.0 * roar)), Hulks.SENDER_JAW)],
				["sender_arm", right], ["sender_arm", Transform3D(Basis.from_scale(Vector3(-1, 1, 1)), Vector3.ZERO) * left]]
	return [[entry, PLAIN]]


func _at(x: float, y: float, z: float) -> Transform3D:
	return Transform3D(Basis.IDENTITY, Vector3(x, y, z))


func _mesh(name: String) -> ArrayMesh:
	var t := Toy.new()
	if name.begins_with("item_"):
		Items.build(t, name)
	elif People.HAS.has(name):
		People.build(t, name)
	elif Hulks.HAS.has(name):
		Hulks.build(t, name)
	else:
		RoadProps.build(t, name)
	_count[name] = t.triangles()
	return t.mesh()


func _stand(parent: Node3D, entry: String, where: Vector3, turn: float, tilt := 0.0) -> Node3D:
	var root := Node3D.new()
	root.position = where
	root.rotation_degrees = Vector3(tilt, turn, 0)
	parent.add_child(root)
	for piece: Array in _pieces(entry):
		var m := MeshInstance3D.new()
		m.mesh = _mesh(piece[0])
		m.transform = piece[1]
		var mat := ShaderMaterial.new()
		mat.shader = load("res://shaders/toon.gdshader")
		mat.set_shader_parameter("outline", float(a.outline))
		m.material_override = mat
		m.extra_cull_margin = 100.0
		root.add_child(m)
	return root


## Scales and moves what stands there so that it fills its cell, as the camera sees it.
func _fit(root: Node3D, cam: Basis, cell: Vector2, middle: Vector3) -> void:
	var low := Vector2.INF
	var high := -Vector2.INF
	for m: MeshInstance3D in root.get_children():
		var where: Transform3D = Transform3D(root.basis, Vector3.ZERO) * m.transform
		for v: Vector3 in m.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
			var w := where * v
			var seen := Vector2(w.dot(cam.x), w.dot(cam.y))
			low = low.min(seen)
			high = high.max(seen)
	var k := minf(cell.x / (high.x - low.x), cell.y / (high.y - low.y))
	var c := (low + high) * 0.5
	root.scale = Vector3.ONE * k
	root.position = middle - (cam.x * c.x + cam.y * c.y) * k
	for m: MeshInstance3D in root.get_children():
		(m.material_override as ShaderMaterial).set_shader_parameter("outline", float(a.outline) * maxf(k, 0.6))


func _sheet(view: SubViewport) -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(String(a.bg))
	var world := WorldEnvironment.new()
	world.environment = env
	view.add_child(world)
	RenderingServer.global_shader_parameter_set("bend", 0.0)
	RenderingServer.global_shader_parameter_set("haze_range", Vector2(900, 1000))
	var names := _entries()
	var spin := int(a.get("spin", "1"))
	var kind := String(a.what)
	var cols := int(a.get("cols", "8" if kind == "items" else ("4" if kind == "hulks" else "6")))
	var gap := String(a.get("gap", "1.35x1.35" if kind == "items" else ("6.4x6.0" if kind == "hulks" else "3.2x3.0"))).split("x")
	var g := Vector2(float(gap[0]), float(gap[1]))
	var turn := float(a.get("turn", "-20"))
	var pitch := float(a.get("pitch", "-22"))
	var total := names.size() * spin
	var rows := ceili(float(total) / cols)
	var root := Node3D.new()
	view.add_child(root)
	var cam := Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = maxf(rows * g.y, cols * g.x * view.size.y / view.size.x) * 1.02
	cam.rotation_degrees.x = pitch
	cam.far = 200.0
	view.add_child(cam)
	# The grid lies in the picture plane, so rows never overlap whatever the pitch.
	for i in total:
		var spot := Vector2((i % cols - (cols - 1) * 0.5) * g.x, -(i / cols - (rows - 1) * 0.5) * g.y)
		var low := float(a.get("low", "0" if kind == "items" else "0.36"))
		var it := _stand(root, names[i / spin], cam.basis.x * spot.x + cam.basis.y * (spot.y - g.y * low), turn + 360.0 * (i % spin) / spin)
		if a.has("fit"):
			_fit(it, cam.basis, g * 0.90, cam.basis.x * spot.x + cam.basis.y * spot.y)
	cam.position = cam.basis.z * 60.0
	cam.current = true


## The camera, light and road of the game, to judge things at the size they will have.
func _road(view: SubViewport) -> void:
	var stage := Stage.new()
	view.add_child(stage)
	stage.set_zone(String(a.get("zone", "first")))
	stage.fit()
	var names := _entries()
	var ahead := String(a.get("ahead", "6")).split(",")
	var lift := float(a.get("lift", "0"))
	for i in names.size():
		var across := String(a.get("across", "-3,0,3")).split(",")
		_stand(stage, names[i], Vector3(float(across[i % across.size()]), lift, -float(ahead[mini(i / across.size(), ahead.size() - 1)])), float(a.get("turn", "0")))
