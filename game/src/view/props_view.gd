class_name PropsView
extends Node3D
## The things on the road, one small scene each, matched to the battle's props by uid.

const K := Battle.Kind
var view: BattleView
var hulk: HulkView
var _nodes := {}  ## uid -> Node3D
var _seen := {}


func _init(view_: BattleView) -> void:
	view = view_


func clear() -> void:
	for n: Node3D in _nodes.values():
		n.queue_free()
	_nodes.clear()
	if hulk:
		hulk.queue_free()
		hulk = null


func tick(dt: float) -> void:
	var b := view.battle
	_seen.clear()
	for p in b.props:
		if p.kind == K.BOSS:
			continue
		_seen[p.uid] = true
		var n: Node3D = _nodes.get(p.uid)
		if n == null:
			n = _make(p)
			_nodes[p.uid] = n
			add_child(n)
		_update(p, n, dt)
	for uid: int in _nodes.keys():
		if not _seen.has(uid):
			_nodes[uid].queue_free()
			_nodes.erase(uid)
	if b.boss:
		if hulk == null:
			hulk = HulkView.new(view, b.boss)
			add_child(hulk)
		hulk.tick(dt)


func boss_event(e: Array) -> void:
	if hulk:
		hulk.react(e)


func _part(n: Node3D, mesh_name: String, at := Vector3.ZERO, part_name := "") -> MeshInstance3D:
	var m := Models.thing(mesh_name)
	m.position = at
	if part_name != "":
		m.name = part_name
	n.add_child(m)
	return m


func _glass(n: Node3D, w: float, h: float, y: float) -> void:
	var q := QuadMesh.new()
	q.size = Vector2(w, h)
	var m := MeshInstance3D.new()
	m.name = "Glass"
	m.mesh = q
	m.position = Vector3(0, y, 0)
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://shaders/gate.gdshader")
	mat.render_priority = 1
	m.material_override = mat
	m.extra_cull_margin = 60.0
	n.add_child(m)


func _make(p: Battle.Prop) -> Node3D:
	var n := Node3D.new()
	match p.kind:
		K.GATE:
			var small := p.value == p.top
			n.set_meta("small", small)
			n.set_meta("sign", 0)
			_glass(n, 2.36, 0.86 if small else 1.28, 0.52 if small else 0.80)
		K.PARCEL:
			_part(n, "crate", Vector3.ZERO, "Crate")
			var item := _part(n, "item_" + p.id, Vector3(0, 2.05, 0), "Item")
			item.scale = Vector3.ONE * 1.05
			var disc := MeshInstance3D.new()
			disc.name = "Disc"
			var plane := PlaneMesh.new()
			plane.size = Vector2.ONE * 1.7
			disc.mesh = plane
			disc.position.y = 1.36
			var mat := ShaderMaterial.new()
			mat.shader = preload("res://shaders/disc.gdshader")
			mat.render_priority = 1
			disc.material_override = mat
			disc.extra_cull_margin = 60.0
			n.add_child(disc)
		K.BARREL:
			_part(n, "barrel", Vector3.ZERO, "Barrel")
		K.WALL:
			var pieces := maxi(1, roundi(p.hd * 2.0 / 1.5))
			for i in pieces:
				_part(n, "wall", Vector3(0, 0, p.hd - 0.75 - i * p.hd * 2.0 / pieces))
			_part(n, "wall_end", Vector3(0, 0, p.hd))
		K.ROLLER:
			_part(n, "roller_body")
			_part(n, "roller_drum", RoadProps.ROLLER_DRUM, "Drum")
		K.COINS:
			_part(n, "coin_crate", Vector3.ZERO, "Crate")
		K.COURIER:
			_part(n, "courier_body", Vector3.ZERO, "Body")
			for i in 4:
				_part(n, "courier_rotor", RoadProps.ROTORS[i], "Rotor%d" % i)
			_part(n, "parcel_small", RoadProps.COURIER_PARCEL)
			var item := _part(n, "item_" + p.id, Vector3(0, 0.95, 0), "Item")
			item.scale = Vector3.ONE * 0.7
		K.COPTER:
			_part(n, "copter_body", Vector3.ZERO, "Body")
			_part(n, "copter_rotor", RoadProps.COPTER_ROTOR, "Rotor0")
			_part(n, "copter_tail", RoadProps.COPTER_TAIL, "Tail")
	return n


func _shine(m: MeshInstance3D, p: Battle.Prop) -> void:
	(m.material_override as ShaderMaterial).set_shader_parameter("glow", Color(1, 1, 1, clampf(p.flash * 8.0, 0.0, 0.7)))


func _update(p: Battle.Prop, n: Node3D, dt: float) -> void:
	var b := view.battle
	n.position = Vector3(p.x, 0, -p.d)
	match p.kind:
		K.GATE:
			_gate(p, n)
		K.PARCEL:
			var held := p.holder > 0
			n.position.y = 1.4 if held else 0.0
			var crate := n.get_node("Crate") as MeshInstance3D
			_shine(crate, p)
			crate.scale = Vector3.ONE * (0.55 if held else 1.0 - clampf(p.flash, 0.0, 0.1) * 0.5)
			var item := n.get_node("Item") as MeshInstance3D
			item.position.y = (1.35 if held else 2.12) + sin(b.time * 2.6 + p.x) * 0.09
			item.rotation.y = sin(b.time * 1.7 + p.x) * 0.55
			(n.get_node("Disc") as Node3D).visible = not held
			if not held:
				view.shadow(p.x + 0.22, -p.d - 0.2, 2.6, 1.9, true)
				view.digits.write(str(ceili(p.hp)), n.position + Vector3(0, 0.56, 0.62), 0.62)
				if p.value > 1:
					view.digits.write("%dx" % p.value, n.position + Vector3(0.78, 2.35, 0.5), 0.5, Paint.YELLOW, view.stage.camera.basis)
		K.BARREL:
			var barrel := n.get_node("Barrel") as MeshInstance3D
			_shine(barrel, p)
			if p.speed > 0.0:
				barrel.rotation = Vector3(-p.d * 2.2, 0, PI * 0.5)
				barrel.position = Vector3(0.5, 0.45, 0)
			view.shadow(p.x + 0.12, -p.d - 0.1, 1.25, 1.0)
		K.WALL:
			view.shadow(p.x + 0.2, -p.d, 0.7, p.hd * 2.0 + 0.4, true)
		K.ROLLER:
			(n.get_node("Drum") as Node3D).rotate_x(dt * 9.0)
			n.position.y = absf(sin(b.time * 31.0)) * 0.03
			view.shadow(p.x + 0.3, -p.d - 0.3, 3.6, 3.8, true)
			if randf() < 0.5:
				view.bits.one(Bits.PUFF, Vector3(p.x + randf_range(-1.2, 1.2), 0.2, -p.d + 1.2), Vector3(0, 0.8, 1.5), Color("efe4d6"), 0.4, 0.5, 0.0)
		K.COINS:
			_shine(n.get_node("Crate") as MeshInstance3D, p)
			view.shadow(p.x + 0.16, -p.d - 0.12, 1.8, 1.3, true)
		K.COURIER:
			var up := 2.3 if p.t > 0.7 else lerpf(0.9, 2.3, smoothstep(0.0, 0.7, p.t))
			n.position.y = up + sin(b.time * 5.0) * 0.12
			n.rotation.x = -0.32 if p.t > 0.7 else 0.0
			_shine(n.get_node("Body") as MeshInstance3D, p)
			for i in 4:
				(n.get_node("Rotor%d" % i) as Node3D).rotate_y(dt * 37.0)
			view.shadow(p.x + 0.8, -p.d, 1.5, 1.3)
			var item := n.get_node("Item") as Node3D
			item.rotation.y = b.time * 2.0
			# How much is left before it lets go.
			view.digits.write(str(ceili(p.hp)), n.position + Vector3(0, 1.75, 0.2), 0.42, Paint.YELLOW, view.stage.camera.basis)
		K.COPTER:
			n.position.y = 2.9 + sin(b.time * 2.4) * 0.2
			n.rotation = Vector3(0.16, clampf((b.squad_x - p.x) * 0.1, -0.5, 0.5), clampf((b.squad_x - p.x) * -0.06, -0.3, 0.3))
			_shine(n.get_node("Body") as MeshInstance3D, p)
			(n.get_node("Rotor0") as Node3D).rotate_y(dt * 33.0)
			(n.get_node("Tail") as Node3D).rotate_x(dt * 40.0)
			view.shadow(p.x + 0.9, -p.d, 2.4, 1.6)


func _gate(p: Battle.Prop, n: Node3D) -> void:
	var side := 1 if p.value > 0 else -1
	var small: bool = n.get_meta("small")
	if n.get_meta("sign") != side:
		n.set_meta("sign", side)
		if n.has_node("Frame"):
			n.get_node("Frame").free()
		_part(n, "gate_small" if small else ("gate_blue" if side > 0 else "gate_red"), Vector3.ZERO, "Frame")
	var glass := n.get_node("Glass") as MeshInstance3D
	var mat := glass.material_override as ShaderMaterial
	mat.set_shader_parameter("glass", Color(0.20, 0.52, 1.0, 0.60) if side > 0 else Color(1.0, 0.25, 0.20, 0.62))
	mat.set_shader_parameter("level", p.fill if p.value < p.top else (0.0 if small else 1.0))
	mat.set_shader_parameter("flash", clampf(p.flash * 3.0, 0.0, 0.35))
	n.scale = Vector3.ONE * (1.0 + clampf(p.flash, 0.0, 0.09) * 0.25)
	var text := ("+%d" % p.value) if side > 0 else str(p.value)
	view.digits.write(text, n.position + Vector3(0, 0.52 if small else 0.80, 0.10), 0.50 if small else 0.78)
	view.shadow(p.x + 0.18, -p.d - 0.12, 2.7, 0.6, true)
