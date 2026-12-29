class_name HulkView
extends Node3D
## Draws a boss: puts its parts together and moves them the way the boss is doing (`Boss.act`).

var view: BattleView
var boss: Boss
var _parts := {}  ## name -> node
var _bodies: Array[MeshInstance3D] = []
var _t := 0.0
var _fall := -1.0
var _wrecks: Array = []  ## trucks that are blowing up: [node, age, spin]
var _beams: Array[MeshInstance3D] = []
var _last := Vector3.ZERO


func _init(view_: BattleView, boss_: Boss) -> void:
	view = view_
	boss = boss_
	match boss.id:
		"forklift":
			var n := _group("forklift")
			_add(n, "forklift_body")
			_add(n, "forklift_fork")
			for i in 3:
				_add(n, "forklift_box", Hulks.FORKLIFT_BOX + Vector3(0, i * Hulks.FORKLIFT_BOX_STEP, 0), "box%d" % i)
		"convoy":
			for p in boss.parts:
				_add(_group(p.id), "truck_" + p.id)
		"carrier":
			var n := _group("carrier")
			_add(n, "carrier_body")
			_add(n, "carrier_eye", Hulks.CARRIER_EYE, "eye")
			for i in 4:
				_add(n, "carrier_rotor", Hulks.CARRIER_ROTORS[i], "rotor%d" % i)
			for i in 2:
				var m := MeshInstance3D.new()
				var plane := PlaneMesh.new()
				plane.size = Vector2(2.7, 34.0)
				plane.subdivide_depth = 20
				m.mesh = plane
				var mat := ShaderMaterial.new()
				mat.shader = preload("res://shaders/beam.gdshader")
				mat.render_priority = 2
				m.material_override = mat
				m.visible = false
				m.extra_cull_margin = 60.0
				add_child(m)
				_beams.append(m)
		"sender":
			var n := _group("sender")
			_add(n, "sender_body")
			_add(n, "sender_jaw", Hulks.SENDER_JAW, "jaw")
			_add(n, "sender_arm", Hulks.SENDER_SHOULDER, "right")
			var left := _add(n, "sender_arm", Hulks.SENDER_SHOULDER * Vector3(-1, 1, 1), "left")
			left.scale.x = -1.0


func _group(name_: String) -> Node3D:
	var n := Node3D.new()
	add_child(n)
	_parts[name_] = n
	return n


func _add(to: Node3D, mesh_name: String, at := Vector3.ZERO, name_ := "") -> MeshInstance3D:
	var m := Models.thing(mesh_name, 0.045)
	m.position = at
	to.add_child(m)
	_bodies.append(m)
	if name_ != "":
		_parts[name_] = m
	return m


func _glow(nodes: Array, amount: float, color := Color.WHITE) -> void:
	for m: MeshInstance3D in nodes:
		if is_instance_valid(m):
			(m.material_override as ShaderMaterial).set_shader_parameter("glow", Color(color, amount))


func tick(dt: float) -> void:
	_t += dt
	_blow_up(dt)
	if _fall >= 0.0:
		_falling(dt)
		return
	match boss.id:
		"forklift": _forklift(dt)
		"convoy": _convoy(dt)
		"carrier": _carrier(dt)
		"sender": _sender(dt)


func _forklift(dt: float) -> void:
	var n: Node3D = _parts.forklift
	var b: RefCounted = boss
	var at := Vector3(boss.x, 0, -boss.d)
	var way := at - _last
	_last = at
	n.position = at
	var tilt := 0.0
	var buzz := 0.02
	match boss.act:
		"aim":
			buzz = 0.10
			tilt = -0.10 * minf(boss.act_t, 1.0)
			_puffs(at + Vector3(0, 0.3, -1.6), 0.7)
		"charge":
			tilt = 0.10
			buzz = 0.06
			_puffs(at + Vector3(randf_range(-1.2, 1.2), 0.2, -1.4), 1.0)
		"stunned":
			tilt = 0.05 * sin(_t * 9.0)
			if randf() < 0.3:
				view.bits.burst(Bits.SPARK, at + Vector3(0, 3.0, 0.4), 2, 2.4, [Paint.YELLOW, Color.WHITE], 0.14, 0.5)
	n.scale = Vector3.ONE * 1.12
	n.rotation = Vector3(tilt, clampf(-way.x * 2.4, -0.5, 0.5), sin(_t * 40.0) * buzz * 0.3)
	n.position.y = absf(sin(_t * 33.0)) * buzz
	var boxes: int = b.stack.value if b.stack else 0
	for i in 3:
		var box: Node3D = _parts["box%d" % i]
		box.visible = i < boxes
		box.rotation.z = sin(_t * 7.0 + i) * 0.012 * i
	_glow([n.get_child(0), n.get_child(1)], clampf(b.body.flash * 8.0, 0.0, 0.6))
	if b.stack:
		_glow([_parts.box0, _parts.box1, _parts.box2], clampf(b.stack.flash * 8.0, 0.0, 0.6))
		view.digits.write(str(ceili(b.stack.hp)), at + Vector3(0, 1.5, 3.05), 0.72)
	view.shadow(boss.x + 0.35, -boss.d - 0.3, 4.0, 4.8, true)


func _puffs(at: Vector3, chance: float) -> void:
	if randf() < chance:
		view.bits.one(Bits.PUFF, at, Vector3(randf_range(-0.6, 0.6), 1.2, -1.0), Color("e9ddd2"), 0.5, 0.5, 0.0)


func _convoy(dt: float) -> void:
	for p in boss.parts:
		var n: Node3D = _parts[p.id]
		n.position = Vector3(p.x, absf(sin(_t * 21.0 + p.lane)) * 0.05, -p.d)
		n.scale = Vector3.ONE * 1.1
		n.rotation = Vector3(0, sin(_t * 1.3 + p.lane) * 0.05, sin(_t * 17.0 + p.lane) * 0.012)
		_glow(n.get_children(), clampf(p.flash * 8.0, 0.0, 0.6))
		view.shadow(p.x + 0.35, -p.d - 0.3, 3.6, 5.2, true)
		view.digits.write(str(ceili(p.hp)), Vector3(p.x, 0.75, -p.d + 2.3), 0.66, Color.WHITE, view.stage.camera.basis)
		if p.id == "tow" and boss.parts.size() > 1 and randf() < 0.12:
			for q in boss.parts:
				if q != p and q.hp < q.max_hp:
					view.bits.one(Bits.SPARK, Vector3(q.x + randf_range(-1, 1), 2.6, -q.d), Vector3(0, 1.6, 0), Color("7dff9a"), 0.2, 0.7, 0.0)


## Trucks that are done for fly off the road. The last one takes the boss with it, so this goes on when the boss has fallen.
func _blow_up(dt: float) -> void:
	for w: Array in _wrecks:
		w[1] += dt
		var n: Node3D = w[0]
		n.position += Vector3(w[2] * 5.0, 6.0 - w[1] * 22.0, -3.0) * dt
		n.rotation += Vector3(-2.2, 1.0, w[2] * 3.0) * dt
		if w[1] > 1.4:
			n.visible = false


func _carrier(dt: float) -> void:
	var n: Node3D = _parts.carrier
	var way := boss.x - _last.x
	_last.x = boss.x
	n.scale = Vector3.ONE * 1.1
	n.position = Vector3(boss.x, 3.7 + sin(_t * 1.8) * 0.25, -boss.d)
	n.rotation = Vector3(0.10 + 0.04 * sin(_t * 1.1), 0, clampf(-way * 6.0, -0.28, 0.28))
	var eye: MeshInstance3D = _parts.eye
	var squad := view.battle.squad_x
	eye.rotation = Vector3(0.42, clampf((squad - boss.x) * 0.10, -0.6, 0.6), 0)
	var charge := 0.0
	if boss.act == "charge_beam":
		charge = clampf(boss.act_t / 1.35, 0.0, 1.0)
		eye.rotation += Vector3(randf_range(-0.05, 0.05), randf_range(-0.05, 0.05), 0) * charge
	elif boss.act == "beam":
		charge = 1.0
	for i in 4:
		(_parts["rotor%d" % i] as Node3D).rotate_y(dt * (24.0 if i % 2 == 0 else -24.0))
	var b: RefCounted = boss
	_glow([n.get_child(0)], clampf(b.body.flash * 8.0, 0.0, 0.5))
	_glow([eye], maxf(charge * 0.8, clampf(b.body.flash * 8.0, 0.0, 0.5)), Color("ffb080") if charge > 0.0 else Color.WHITE)
	view.shadow(boss.x + 1.2, -boss.d, 6.4, 4.6, true)
	var k := 0
	for i in 3:
		if i == b.safe or k >= 2:
			continue
		var m := _beams[k]
		k += 1
		m.visible = boss.act == "beam"
		m.position = Vector3(Battle.LANES[i], 0.35, -13.0)
		m.scale.x = clampf(boss.act_t * 9.0, 0.1, 1.0) * (1.0 - smoothstep(0.7, 0.85, boss.act_t))
		if m.visible and randf() < 0.7:
			view.bits.burst(Bits.SPARK, Vector3(Battle.LANES[i] + randf_range(-1.2, 1.2), 0.2, randf_range(-20, 0)), 2, 4.0, [Paint.ORANGE, Color("fff2c0")], 0.16, 0.4)


func _sender(dt: float) -> void:
	var n: Node3D = _parts.sender
	var b: RefCounted = boss
	var size := 0.66 if b.small else 1.18
	n.scale = n.scale.lerp(Vector3.ONE * size, 1.0 - exp(-6.0 * dt))
	var stomp := sin(_t * (4.2 if boss.act == "enter" else 2.6))
	n.position = Vector3(boss.x, absf(stomp) * 0.18, -boss.d)
	n.rotation = Vector3(0.03 * sin(_t * 1.7), clampf((view.battle.squad_x - boss.x) * 0.06, -0.3, 0.3), stomp * 0.035)
	var jaw := 4.0 + 4.0 * sin(_t * 2.2)
	var right := -14.0 + 16.0 * stomp
	var left := -14.0 - 16.0 * stomp
	var out := 0.0
	match boss.act:
		"slam":
			var u := boss.act_t / 1.2
			var up := lerpf(-20.0, -172.0, smoothstep(0.0, 0.55, u))
			right = lerpf(up, -62.0, smoothstep(0.88, 1.0, u))
			left = right if b.lanes.size() > 1 else left
			if b.lanes.size() == 1 and Battle.LANES[b.lanes[0]] < boss.x - 0.5:
				left = right
				right = -14.0
			jaw = 20.0 * smoothstep(0.6, 1.0, u)
		"roar":
			jaw = 26.0 + 5.0 * sin(_t * 38.0)
			right = -50.0
			left = -50.0
			out = 38.0
			n.position += Vector3(randf_range(-0.06, 0.06), 0, 0)
			if randf() < 0.6:
				view.bits.burst(Bits.PAPER, n.position + Vector3(0, 3.4, 1.4), 2, 7.0, BattleView.PAPERS + BattleView.KRAFTS, 0.22, 1.2, 3.0)
		"lines":
			jaw = 14.0
			right = -84.0
			left = -84.0
	var r: Node3D = _parts.right
	var l: Node3D = _parts.left
	r.rotation_degrees = r.rotation_degrees.lerp(Vector3(right, 0, out), 1.0 - exp(-18.0 * dt))
	l.rotation_degrees = l.rotation_degrees.lerp(Vector3(left, 0, -out), 1.0 - exp(-18.0 * dt))
	(_parts.jaw as Node3D).rotation_degrees.x = jaw
	_glow(_bodies, clampf(b.body.flash * 8.0, 0.0, 0.42), Color("ffe071") if b.shell > 0.0 else Color.WHITE)
	view.shadow(boss.x + 0.5, -boss.d - 0.3, 6.4 * size, 4.4 * size, true)


## It takes a while for something this big to come down.
func _falling(dt: float) -> void:
	var before := _fall
	_fall += dt
	var n: Node3D
	for name_: String in ["forklift", "carrier", "sender"]:
		if _parts.has(name_):
			n = _parts[name_]
	if n:
		n.position.y = maxf(n.position.y - dt * _fall * (9.0 if boss.id == "carrier" else 1.6), -1.0 if boss.id != "carrier" else 0.7)
		n.rotation += Vector3(-0.35, 0.1, 0.35) * dt * minf(_fall * 2.0, 1.0)
		n.position.x += randf_range(-0.05, 0.05)
		if _fall > 1.5:
			n.scale *= exp(-5.0 * dt)
	var at := Vector3(boss.x, 1.5, -boss.d)
	if int(before * 9.0) != int(_fall * 9.0) and _fall < 1.7:
		var p := at + Vector3(randf_range(-2.2, 2.2), randf_range(-1.0, 2.5), 1.0)
		view.bits.burst(Bits.PUFF, p, 7, 3.4, BattleView.FIRES, 0.8, 0.5, 0.0)
		view.bits.burst(Bits.CHUNK, p, 12, 8.0, BattleView.KRAFTS + [Paint.NAVY, Paint.YELLOW, Paint.RED], 0.34, 1.3)
		view.stage.bump(0.5)
	if before < 1.5 and _fall >= 1.5:
		view.bits.burst(Bits.CHUNK, at, 60, 11.0, BattleView.KRAFTS + [Paint.NAVY, Paint.YELLOW], 0.4, 1.6)
		view.bits.burst(Bits.PAPER, at + Vector3.UP, 90, 11.0, BattleView.PAPERS, 0.3, 2.4, 2.4)
		view.bits.burst(Bits.PUFF, at, 16, 6.0, [Color("fff0dd"), Color("f0dcae")], 1.3, 0.8, 0.0)
		view.ring(Vector3(boss.x, 0, -boss.d), 9.0, 0.8, Paint.YELLOW)
		view.stage.bump(1.0)


func react(e: Array) -> void:
	match e[1]:
		"fall":
			_fall = 0.0
			for m in _beams:
				m.visible = false
		"part":
			if _parts.has(e[4]):
				_wrecks.append([_parts[e[4]], 0.0, 1.0 if float(e[2]) >= 0.0 else -1.0])
				view.bits.burst(Bits.CHUNK, Vector3(e[2], 1.5, -e[3]), 40, 9.0, [Paint.KRAFT, Paint.NAVY, Paint.RED, Paint.YELLOW], 0.36, 1.3)
				view.ring(Vector3(e[2], 0, -e[3]), 6.0, 0.6, Paint.ORANGE)
		"slam":
			for i: int in e[4]:
				view.ring(Vector3(Battle.LANES[i], 0, -1.0), 3.6, 0.5, Paint.RED_LIGHT)
				view.bits.burst(Bits.PUFF, Vector3(Battle.LANES[i], 0.2, -1.0), 14, 6.0, [Color("fff4e2"), Color("d9c8a6")], 0.7, 0.6, 0.0)
				view.bits.burst(Bits.CHUNK, Vector3(Battle.LANES[i], 0.3, -1.0), 12, 7.0, BattleView.KRAFTS, 0.3, 0.9)
		"phase", "small":
			view.bits.burst(Bits.CHUNK, Vector3(boss.x, 3.0, -boss.d + 1.0), 40, 9.0, BattleView.KRAFTS, 0.36, 1.4)
			view.ring(Vector3(boss.x, 0, -boss.d), 7.0, 0.7, Paint.RED)
