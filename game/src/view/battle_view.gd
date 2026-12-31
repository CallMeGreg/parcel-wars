class_name BattleView
extends Node3D
## Draws a Battle. Reads its arrays every frame and its events once; never changes anything in it.

const K := Battle.Kind
const F := Content.Foe
const Ev := Battle.Ev
const FOE_MESH := {F.GRUNT: "grunt", F.RUNNER: "runner", F.PITCHER: "pitcher", F.BRUTE: "brute", F.DOORMAN: "doorman", F.PIRATE: "pirate",
	F.DRUMMER: "drummer", F.MINI: "mini", F.MARKSMAN: "marksman"}
const FOE_MOST := {F.GRUNT: 260, F.RUNNER: 200, F.PITCHER: 24, F.BRUTE: 24, F.DOORMAN: 24, F.PIRATE: 16, F.DRUMMER: 16, F.MINI: 220, F.MARKSMAN: 16}
## Size and lift of hats and the like on bigger and smaller people.
const FIT := {F.GRUNT: [1.0, 0.0], F.RUNNER: [0.86, 0.02], F.PITCHER: [1.05, 0.0], F.BRUTE: [1.35, 0.44], F.DOORMAN: [1.05, 0.0], F.PIRATE: [1.0, 0.0],
	F.DRUMMER: [1.18, 0.34], F.MINI: [0.66, 0.0], F.MARKSMAN: [1.05, 0.05]}
const WEAR := ["hats", "party", "dynamite", "bandage", "clover", "dolls", "gloves", "coffee"]
const FAR_GRUNT := 27.0

var battle: Battle
var stage: Stage
var bits := Bits.new()
var digits := Digits.new()
var props: PropsView

var _foes := {}
var _far: Crowd
var _wear := {}
var _wear_you := {}
var _people: Crowd
var _captain: Crowd
var _muscle: Crowd
var _shadows: Crowd
var _shots: Crowd
var _lucky: Crowd
var _rockets: Crowd
var _flashes: Crowd
var _coins: Crowd
var _balls: Crowd
var _marks: Array[MeshInstance3D] = []
var _marks_used := 0
var _rings: Array = []  ## [node, age, life, size]
var _tracers: Array = []  ## [from, to, age, color]
var _kick := PackedFloat32Array()  ## the last cooldown per person; a jump means they have just fired
var _fired := PackedFloat32Array()
var _walked := 0.0
var _parcels_at: Array = []
var _goose: MeshInstance3D
var _copter: Node3D
var _copter_rotor: MeshInstance3D
var _copter_tail: MeshInstance3D
var _copter_from := Vector3.ZERO  ## where theirs came over to you, and how long ago
var _copter_t := 9.0
var _thieves := {}  ## uid -> node
var _bombs: Crowd
var _flying: Crowd
var _joy := 9.0  ## seconds since you got something new: everybody hops as they put it on
var _their_joy := 9.0


func _init(stage_: Stage) -> void:
	stage = stage_
	for type: int in FOE_MESH:
		_foes[type] = _crowd(FOE_MESH[type], FOE_MOST[type])
	_far = _crowd("grunt_far", 300)
	_people = _crowd("soldier", Battle.MAX_PEOPLE)
	_captain = _crowd("captain_pip", 1)
	_muscle = _crowd("muscle", 1)
	for id: String in WEAR:
		_wear[id] = _crowd("wear_" + id, 320)
		_wear_you[id] = _crowd("wear_" + id, Battle.MAX_PEOPLE * (2 if id == "hats" else 1))
	_shadows = Crowd.new(Crowd.ground_quad(), 700, "blob", -2)
	add_child(_shadows)
	var streak := PlaneMesh.new()
	streak.size = Vector2(0.20, 1.05)
	_shots = _light(streak, Battle.MAX_SHOTS, Color("ffae1f"))
	var wide := PlaneMesh.new()
	wide.size = Vector2(0.34, 1.35)
	_lucky = _light(wide, 160, Color("2fd46a"))
	_rockets = _light(wide, 120, Color("ff5a2a"))
	var flash := PlaneMesh.new()
	flash.size = Vector2(0.44, 0.62)
	_flashes = _light(flash, Battle.MAX_PEOPLE, Color("ffc23a"))
	_coins = _crowd("coin", 160)
	_balls = _crowd("ball", 48)
	_flying = _crowd("rocket", 32)
	_bombs = _crowd("bomb_parcel", 32)
	for c: Crowd in [_coins, _balls, _flying, _bombs]:
		(c.material_override as ShaderMaterial).set_shader_parameter("stride", 0.0)
	add_child(bits)
	add_child(digits)
	props = PropsView.new(self)
	add_child(props)
	for i in 14:
		var m := MeshInstance3D.new()
		m.mesh = Crowd.ground_quad()
		var mat := ShaderMaterial.new()
		mat.shader = preload("res://shaders/mark.gdshader")
		mat.render_priority = -1
		m.material_override = mat
		m.extra_cull_margin = 60.0
		m.visible = false
		add_child(m)
		_marks.append(m)
	for i in 14:
		var m := MeshInstance3D.new()
		var p := PlaneMesh.new()
		p.size = Vector2.ONE * 2.0
		m.mesh = p
		var mat := ShaderMaterial.new()
		mat.shader = preload("res://shaders/mark.gdshader")
		mat.set_shader_parameter("kind", 3)
		mat.render_priority = 1
		m.material_override = mat
		m.extra_cull_margin = 60.0
		m.visible = false
		add_child(m)
		_rings.append([m, 1.0, 1.0, 1.0])
	_kick.resize(Battle.MAX_PEOPLE)
	_fired.resize(Battle.MAX_PEOPLE)


func _crowd(mesh_name: String, most: int) -> Crowd:
	var c := Crowd.new(Models.get_mesh(mesh_name), most)
	add_child(c)
	return c


## A crowd of light streaks: coloured through the mesh, since the instances carry no colour.
func _light(mesh_: PlaneMesh, most: int, color: Color) -> Crowd:
	var a := mesh_.get_mesh_arrays()
	var paint := PackedColorArray()
	paint.resize(a[Mesh.ARRAY_VERTEX].size())
	paint.fill(color)
	a[Mesh.ARRAY_COLOR] = paint
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
	var c := Crowd.new(m, most, "shot", 3)
	add_child(c)
	return c


## Shows a new battle.
func show_battle(b: Battle) -> void:
	battle = b
	_walked = 0.0
	props.clear()
	for m in _marks:
		m.visible = false
	_captain.multimesh.mesh = Models.get_mesh("captain_" + b.captain)
	if _goose:
		_goose.queue_free()
		_goose = null
	_joy = 9.0
	_their_joy = 9.0
	_copter_t = 9.0
	_show_copter(b.you.has("chopper"))


func _show_copter(on: bool) -> void:
	if on == (_copter != null):
		return
	if not on:
		_copter.queue_free()
		_copter = null
		return
	_copter = Node3D.new()
	_copter.add_child(Models.thing("copter_blue_body"))
	_copter_rotor = Models.thing("copter_rotor")
	_copter_rotor.position = RoadProps.COPTER_ROTOR
	_copter.add_child(_copter_rotor)
	_copter_tail = Models.thing("copter_tail")
	_copter_tail.position = RoadProps.COPTER_TAIL * Vector3(-1, 1, -1)
	_copter.add_child(_copter_tail)
	_copter.scale = Vector3.ONE * 0.8
	add_child(_copter)


## Beside the squad, or still on its way there.
func _copter_at() -> Vector3:
	return _copter_from.lerp(Vector3(battle.copter_x, 2.9 + sin(battle.time * 3.0) * 0.12, 0.4), smoothstep(0.0, 0.8, _copter_t))


func _hop(t: float, phase: float) -> float:
	var u := t - phase * 0.2
	return absf(sin(u * TAU * 1.8)) * 0.6 * (1.0 - u * 1.8) if u > 0.0 and u < 0.55 else 0.0


## Once per frame, after the battle has moved on.
func tick(dt: float) -> void:
	if battle == null:
		return
	var scroll := battle.walked - _walked
	_walked = battle.walked
	stage.tick(dt, scroll, battle.squad_x)
	bits.tick(dt, scroll)
	for e: Array in battle.events:
		_react(e)
	_joy += dt
	_their_joy += dt
	_copter_t += dt
	_show_copter(battle.you.has("chopper"))
	_marks_used = 0
	digits.begin()
	_parcels_at.clear()
	for p in battle.props:
		if p.kind == K.PARCEL or p.kind == K.COINS:
			_parcels_at.append(p)
	_draw_foes()
	_draw_squad(dt)
	_draw_shots(dt)
	_draw_air(dt)
	props.tick(dt)
	_draw_marks()
	digits.end()
	_shadows.flush()


# --- the crowds ---------------------------------------------------------------------------------------------------------------------

func _draw_foes() -> void:
	var b := battle
	var frozen := b.breath > 0.0 or (b.chaos_t > 0.0 and b.captain == "dash")
	var worn: Array = []
	for id: String in WEAR:
		if b.them.has(id):
			worn.append(id)
	var gold_on := b.chaos_t > 0.0 and b.captain == "penny"
	for i in b.fn:
		var type := b.ftype[i]
		if type == F.THIEF:
			continue
		var x := b.fx[i]
		var d := b.fd[i]
		var y := 0.0
		for p: Battle.Prop in _parcels_at:
			var ox := absf(x - p.x) - p.hw
			var od := absf(d - p.d) - p.hd
			if ox < 0.35 and od < 0.7:
				y = maxf(y, 1.32 * smoothstep(0.35, -0.05, ox) * smoothstep(0.7, 0.0, od))
		var size := b.fr[i] / float(Content.FOES[type].r)
		if _their_joy < 0.8 and d > Battle.DRESSED - 4.0:
			y += _hop(_their_joy, b.fphase[i])
		var state := 0.0
		if b.fflags[i] & Battle.GOLD and gold_on:
			state = 3.0
		elif b.fburn[i] > 0.0:
			state = 1.0
		elif b.fslow[i] > 0.0 and b.chill > 0.0:
			state = 2.0
		var moving := 0.15 if frozen or state == 3.0 else 1.0
		var flash := clampf(b.fflash[i] * 9.0, 0.0, 1.0)
		var squash := 1.0 - 0.16 * flash
		var phase := b.fphase[i]
		var turn := clampf((b.squad_x - x) * 0.09, -0.5, 0.5) if d < 14.0 else 0.0
		if type == F.PIRATE and b.fstate[i] == 1:
			turn = PI
		if type == F.GRUNT and d > FAR_GRUNT:
			_far.put(x, y, -d, size, squash, turn, phase, flash, state, moving)
		else:
			(_foes[type] as Crowd).put(x, y, -d, size, squash, turn, phase, flash, state, moving)
		if d < 44.0:
			var s := b.fr[i] * 2.7
			_shadows.lay(x + 0.14 * size, 0.03 + y, -d - 0.10, s, s * 0.8)
		if worn.is_empty() or d > 46.0:
			continue
		var fit: Array = FIT[type]
		var k: float = size * fit[0]
		var lift: float = fit[1] * size + y
		for id: String in worn:
			match id:
				"hats":
					if b.fhat[i] == 0:
						continue
				"dynamite":
					if b.fflags[i] & Battle.DYNAMITE == 0:
						continue
				"dolls":
					if b.fflags[i] & Battle.DOLL == 0:
						continue
				"bandage":
					if b.fflags[i] & Battle.REVIVE == 0:
						continue
				"party":
					if (type == F.GRUNT or type == F.RUNNER) and b.fflags[i] & Battle.COIN == 0 and phase > 0.5:
						continue
				"coffee", "clover":
					if d > 30.0:
						continue
			(_wear[id] as Crowd).put(x, lift, -d, k, squash, turn, phase, flash, state, moving)
	for type: int in _foes:
		(_foes[type] as Crowd).flush()
	_far.flush()
	for id: String in WEAR:
		(_wear[id] as Crowd).flush()


func _draw_squad(dt: float) -> void:
	var b := battle
	var lean := clampf(-b.squad_v * 0.05, -0.45, 0.45)
	var hop := 1.0 if not b.done else 0.35
	var state := 0.0
	if b.slow_t > 0.0 and b.them.has("ice"):
		state = 2.0
	var ahead := 0.0
	for i in b.sn:
		var x := b.sx[i]
		var z := -b.sd[i] - ahead
		var age := b.time - b.sborn[i]
		var size := 1.0 if b.shp[i] < 2 else 1.32
		if b.smini[i] == 1:
			size *= 0.66
		var tall := 1.0
		var y := 0.0
		if age < 0.35:
			# Newcomers drop in and land with a squash.
			var u := age / 0.35
			y = (1.0 - u) * (1.0 - u) * 2.2
			tall = 1.0 + 0.35 * sin(u * PI) - 0.3 * smoothstep(0.75, 1.0, u) * (1.0 - smoothstep(0.95, 1.0, u))
		if b.scool[i] > _kick[i] + 0.02 and not b.done:
			_fired[i] = 0.05
		_kick[i] = b.scool[i]
		if _fired[i] > 0.0:
			_fired[i] -= dt
			z += 0.06
			_flashes.lay(x + 0.06, 0.52, z - 0.92, 1.0, 1.0)
		var burn := 1.0 if b.sfire[i] > 0.0 else state
		var phase := fmod(i * 0.377, 1.0)
		if _joy < 0.8:
			y += _hop(_joy, phase)
		var flash := 0.0 if b.last_stand <= 0.0 else 0.35 + 0.35 * sin(b.time * 20.0)
		if i == 0:
			_captain.put(x, y, z, size * 1.12, tall, lean, phase, flash, burn, hop)
		else:
			_people.put(x, y, z, size, tall, lean, phase, flash, burn, hop)
		_shadows.lay(x + 0.15, 0.03, z - 0.12, 0.86 * size, 0.70 * size)
		for id: String in WEAR:
			if not b.you.has(id):
				continue
			match id:
				"hats":
					if b.shat[i] == 0:
						continue
				"dolls", "bandage":
					if phase > b.mine(id) / 100.0:
						continue
				"dynamite":
					continue  # the satchel is in the way
			var k := size * (1.12 if i == 0 else 1.0)
			(_wear_you[id] as Crowd).put(x, y, z, k, tall, lean + PI, phase, flash, burn, hop)
			if id == "hats" and b.shat[i] > 1:
				(_wear_you[id] as Crowd).put(x, y + 0.19 * k * tall, z, k, tall, lean + PI, phase, flash, burn, hop)
	_captain.flush()
	_people.flush()
	_flashes.flush()
	for id: String in WEAR:
		(_wear_you[id] as Crowd).flush()
	if b.muscle > 0:
		var z := -(b.squad_r + 0.9)
		_muscle.put(b.squad_x, 0.0, z, 1.0, 1.0, lean, 0.3, 0.0, 0.0, hop)
		_shadows.lay(b.squad_x + 0.2, 0.03, z - 0.2, 2.0, 1.5)
		digits.write(str(b.muscle), Vector3(b.squad_x, 2.25, z), 0.42, Paint.BLUE_LIGHT, stage.camera.basis)
	_muscle.flush()
	if b.sn > 0:
		# The number everything is about.
		var full := b.people() >= b.room
		digits.write(str(b.people()), Vector3(b.squad_x, 2.35 + b.squad_r * 0.10, -b.squad_r * 0.2), 0.86, Color("fff2b8") if full else Color.WHITE, stage.camera.basis)
	if _copter and b.sn > 0:
		var to := _copter_at()
		_copter.position = to
		_copter.rotation.z = clampf((b.squad_x + 0.9 - b.copter_x) * -0.12, -0.4, 0.4)
		_copter_rotor.rotate_y(dt * 31.0)
		_copter_tail.rotate_x(dt * 40.0)
		_shadows.lay(to.x + 0.5, 0.03, to.z - 0.4, 2.0, 1.2)


func _draw_shots(dt: float) -> void:
	var b := battle
	for i in b.bn:
		var c := _shots if b.bkind[i] == 0 else (_lucky if b.bkind[i] == 1 else _rockets)
		c.lay(b.bx[i], 0.55, -b.bd[i], 1.0, 1.0, -b.bvx[i] / Battle.SHOT_SPEED)
		if b.bkind[i] == 2 and randf() < 0.5:
			bits.one(Bits.PUFF, Vector3(b.bx[i], 0.55, -b.bd[i] + 0.5), Vector3(randf_range(-0.4, 0.4), 0.6, 1.0), Color("fff0dd"), 0.16, 0.35, 0.0)
	for i in range(_tracers.size() - 1, -1, -1):
		var t: Array = _tracers[i]
		t[2] += dt
		if t[2] > 0.09:
			_tracers.remove_at(i)
			continue
		var from: Vector3 = t[0]
		var to: Vector3 = t[1]
		var mid := (from + to) * 0.5
		var flat := Vector2(to.x - from.x, to.z - from.z)
		_lucky.lay(mid.x, mid.y, mid.z, t[3], flat.length() / 1.35, atan2(flat.x, flat.y))
	_shots.flush()
	_lucky.flush()
	_rockets.flush()


func _draw_air(dt: float) -> void:
	var b := battle
	for c: Array in b.coins:
		var y: float = 0.32 + (absf(sin(c[5] * 9.0)) * 0.9 * maxf(0.0, 1.0 - c[5] * 1.6))
		var up := 0.0
		if c[6] > 0.0:
			# On its way to you: up from the road, and down again where the squad begins.
			var left := Vector2(b.squad_x - c[0], c[1]).length() - b.squad_r
			up = minf(c[6] * 0.14, 2.4) * clampf(left * 0.2, 0.0, 1.0)
			y += up
			if randf() < dt * 40.0:
				bits.one(Bits.SPARK, Vector3(c[0], y, -c[1]), Vector3(randf_range(-0.4, 0.4), 0.4, 0.0), Paint.GOLD, 0.12, 0.35, 0.0)
		_coins.put(c[0], y - 0.2, -c[1], 1.0 + up * 0.25, 1.0, c[5] * 7.0 + c[0] + c[6] * 0.3)
		_shadows.lay(c[0] + 0.08, 0.03, -c[1], 0.5, 0.4)
	_coins.flush()
	for l: Dictionary in b.lobs:
		var u: float = l.t / l.time
		var x := lerpf(l.x0, l.x, u)
		var z := -lerpf(l.d0, l.d, u)
		var high: float = 1.0 + sin(u * PI) * (2.0 + l.time * 3.6)
		if l.rocket:
			(_bombs if l.time > 1.22 and u > 0.0 and l.d0 > 20.0 else _flying).put(x, high, z, 1.25, 1.0, b.time * 5.0)
		else:
			_balls.put(x, high, z, 1.0, 1.0, b.time * 9.0)
		_shadows.lay(x, 0.03, z, 0.6, 0.5)
		mark(0, l.x, -l.d, l.r * 2.0, l.r * 2.0, u, Paint.RED)
		if l.rocket and randf() < 0.6:
			bits.one(Bits.PUFF, Vector3(x, high, z), Vector3.ZERO, Color("ffd9a0"), 0.2, 0.4, 0.0)
	for m: Dictionary in b.booms:
		if m.source == "ours" and m.t > 0.05 and b.chaos_t > 0.0 and b.captain == "fuse":
			_bombs.put(m.x, 0.3 + m.t * 26.0, -m.d, 1.2, 1.0, b.time * 6.0 + m.x)
			_shadows.lay(m.x, 0.03, -m.d, 1.3, 1.1)
	_balls.flush()
	_flying.flush()
	_bombs.flush()
	_draw_thieves(dt)
	for i in b.fn:
		if b.ftype[i] == F.MARKSMAN and b.fstate[i] % 2 == 1:
			var u := clampf(1.0 - b.ft[i] / 1.5, 0.0, 1.0)
			var far := b.fd[i]
			mark(2, b.faim[i], -far * 0.5, 0.5, far + 2.0, u, Paint.RED)
	if not b.goose.is_empty():
		if _goose == null:
			_goose = Models.thing("goose")
			add_child(_goose)
		var g: Dictionary = b.goose
		var at := Vector3(g.x, absf(sin(b.time * 14.0)) * 0.12, -g.d)
		var way := at - _goose.position
		if way.length() > 0.02:
			_goose.rotation.y = lerp_angle(_goose.rotation.y, atan2(way.x, way.z), 1.0 - exp(-12.0 * dt))
		_goose.position = at
		_goose.rotation.z = sin(b.time * 14.0) * 0.12
		_goose.visible = g.d < Battle.FAR
		_shadows.lay(g.x + 0.1, 0.03, -g.d, 0.9, 0.8)
	elif _goose:
		_goose.queue_free()
		_goose = null
	for r: Array in _rings:
		if r[1] >= r[2]:
			continue
		r[1] += dt
		var node: MeshInstance3D = r[0]
		var u: float = minf(r[1] / r[2], 1.0)
		node.visible = u < 1.0
		node.scale = Vector3.ONE * r[3] * (0.25 + 0.75 * (1.0 - pow(1.0 - u, 3.0)))
		(node.material_override as ShaderMaterial).set_shader_parameter("t", u)
	if b.boss:
		for w: Dictionary in b.boss.warnings:
			var u: float = w.t / w.time
			if w.kind != "beam":
				mark(1 if w.kind == "stripes" else 2, w.x, -22.0, w.w * 2.0, 56.0, u, Paint.RED)
	for p in b.props:
		if p.kind == K.ROLLER and p.d > 3.0:
			mark(1, p.x, -p.d * 0.5, 2.7, p.d, 0.6, Paint.RED)


func _draw_thieves(dt: float) -> void:
	var b := battle
	var seen := {}
	for i in b.fn:
		if b.ftype[i] != F.THIEF:
			continue
		seen[b.fuid[i]] = true
		var n: Node3D = _thieves.get(b.fuid[i])
		if n == null:
			n = Models.thing("thief")
			var rotor := Models.thing("thief_rotor")
			rotor.position = RoadProps.THIEF_ROTOR
			n.add_child(rotor)
			add_child(n)
			_thieves[b.fuid[i]] = n
		n.position = Vector3(b.fx[i], 2.6 + sin(b.time * 6.0) * 0.12, -b.fd[i])
		n.rotation = Vector3(-0.2, PI + sin(b.time * 3.0) * 0.2, 0)
		(n.get_child(0) as Node3D).rotate_y(dt * 39.0)
		((n as MeshInstance3D).material_override as ShaderMaterial).set_shader_parameter("glow", Color(1, 1, 1, clampf(b.fflash[i] * 8.0, 0.0, 0.7)))
		_shadows.lay(b.fx[i] + 0.7, 0.03, -b.fd[i], 1.4, 1.2)
		digits.write(str(ceili(b.fhp[i])), n.position + Vector3(0, 1.2, 0), 0.5, Paint.YELLOW, stage.camera.basis)
	for uid: int in _thieves.keys():
		if not seen.has(uid):
			_thieves[uid].queue_free()
			_thieves.erase(uid)


## Paint on the road, valid for this frame.
func mark(kind: int, x: float, z: float, w: float, l: float, t: float, color: Color) -> void:
	if _marks_used >= _marks.size():
		return
	var m := _marks[_marks_used]
	_marks_used += 1
	m.visible = true
	m.position = Vector3(x, 0.05, z)
	m.scale = Vector3(w, 1.0, l)
	var mat := m.material_override as ShaderMaterial
	mat.set_shader_parameter("kind", kind)
	mat.set_shader_parameter("t", t)
	mat.set_shader_parameter("paint", color)


func _draw_marks() -> void:
	for i in range(_marks_used, _marks.size()):
		_marks[i].visible = false


func ring(at: Vector3, size: float, life := 0.4, color := Color.WHITE) -> void:
	var best: Array = _rings[0]
	for r: Array in _rings:
		if r[1] / r[2] > best[1] / best[2]:
			best = r
	best[1] = 0.0
	best[2] = life
	best[3] = size
	best[0].position = at + Vector3(0, 0.08, 0)
	(best[0].material_override as ShaderMaterial).set_shader_parameter("paint", color)


func shadow(x: float, z: float, w: float, l: float, square := false) -> void:
	_shadows.lay(x, 0.025, z, w, l, 0.0, 1.0 if square else 0.0)


# --- what happened ------------------------------------------------------------------------------------------------------------------

const REDS := [Color("f8463b"), Color("ff7566"), Color("b8241f"), Color("ffeccd")]
const BLUES := [Color("2f7cff"), Color("8cc0ff"), Color("ffffff")]
const KRAFTS := [Color("d3a263"), Color("ad7a43"), Color("e9c893"), Color("f0dcae")]
const FIRES := [Color("ffc928"), Color("ff8a1f"), Color("ff5a2a"), Color("fff2c0")]
const PAPERS := [Color("2f7cff"), Color("ffc928"), Color("ffffff"), Color("ff6fa8"), Color("35b56a")]


func _react(e: Array) -> void:
	match e[0]:
		Ev.HIT:
			if randf() < 0.35:
				bits.one(Bits.SPARK, Vector3(e[1], 0.7, -e[2] + 0.4), Vector3(randf_range(-2, 2), 2.0, 2.0), Color("fff3b0"), 0.07, 0.18, 4.0)
		Ev.CLINK:
			bits.burst(Bits.SPARK, Vector3(e[1], 1.1, -e[2] + 0.3), 3, 3.0, [Color("ffe071"), Color.WHITE], 0.07, 0.25)
			bits.one(Bits.CHUNK, Vector3(e[1], 1.1, -e[2]), Vector3(randf_range(-2, 2), 5.0, -1.0), Paint.YELLOW, 0.26, 0.7, 14.0, 12.0)
		Ev.KILL:
			_kill(e)
		Ev.LOST:
			var at := Vector3(e[1], 0.6, -e[2])
			bits.burst(Bits.CHUNK, at, 7, 3.6, BLUES, 0.15, 0.7)
			bits.burst(Bits.PUFF, at, 3, 1.4, [Color("dfeaff")], 0.34, 0.45, 0.0)
			stage.bump(0.16)
		Ev.HAT_LOST, Ev.BLOCKED:
			bits.burst(Bits.SPARK, Vector3(e[1], 1.0, -e[2]), 4, 2.6, [Color.WHITE, Paint.YELLOW], 0.08, 0.3)
		Ev.GATE_YOU:
			var good: bool = e[3] > 0
			bits.burst(Bits.CHUNK, Vector3(e[1], 0.8, 0.0), 16, 5.0, BLUES if good else REDS, 0.16, 0.7)
			ring(Vector3(e[1], 0.0, 0.0), 2.4, 0.4, Paint.BLUE_LIGHT if good else Paint.RED_LIGHT)
		Ev.GATE_THEM:
			bits.burst(Bits.CHUNK, Vector3(e[1], 0.8, -e[2]), 14, 5.0, REDS, 0.18, 0.7)
			ring(Vector3(e[1], 0.0, -e[2]), 2.6, 0.45, Paint.RED)
		Ev.GATE_UP:
			bits.burst(Bits.SPARK, Vector3(e[1], 1.5, -e[2] + 0.2), 3, 2.0, [Paint.BLUE_LIGHT, Color.WHITE], 0.09, 0.3)
		Ev.OPENED:
			var at := Vector3(e[1], 0.8, -e[2])
			bits.burst(Bits.CHUNK, at, 20, 6.5, KRAFTS, 0.26, 0.9)
			bits.burst(Bits.PAPER, at + Vector3.UP * 0.5, 26, 6.0, PAPERS, 0.2, 1.5, 3.0)
			ring(Vector3(e[1], 0, -e[2]), 2.6, 0.45, Paint.YELLOW)
			stage.bump(0.25)
			_joy = 0.0
			bits.burst(Bits.PAPER, Vector3(battle.squad_x, 0.8, 0), 18, 4.5, PAPERS, 0.18, 1.1, 3.0)
			ring(Vector3(battle.squad_x, 0, 0), battle.squad_r + 1.6, 0.5, Paint.BLUE_LIGHT)
		Ev.DELIVERED:
			_their_joy = 0.0
			bits.burst(Bits.PAPER, Vector3(e[1], 2.0, -minf(e[2], 44.0)), 26, 6.0, REDS + [Color.WHITE], 0.34, 1.3, 3.0)
			ring(Vector3(e[1], 0, -minf(e[2], 44.0)), 6.0, 0.6, Paint.RED_LIGHT)
		Ev.DENIED:
			var at := Vector3(e[1], 2.2, -e[2])
			bits.burst(Bits.CHUNK, at, 18, 5.5, KRAFTS + [Paint.NAVY], 0.2, 0.9)
			bits.burst(Bits.PUFF, at, 6, 2.0, [Color("fff0dd")], 0.5, 0.5, 0.0)
			stage.bump(0.3)
		Ev.CRUSH:
			bits.burst(Bits.CHUNK, Vector3(e[1], 0.6, -e[2]), 12, 5.0, KRAFTS, 0.2, 0.8)
		Ev.BOOM:
			_boom(e[1], e[2], e[3], e[4])
		Ev.COIN_GOT:
			bits.burst(Bits.SPARK, Vector3(e[1], 0.6, -e[2]), 3, 2.0, [Paint.GOLD, Color("fff3b0")], 0.08, 0.3)
		Ev.LAND:
			var at := Vector3(e[1], 0.1, -e[2])
			bits.burst(Bits.PUFF, at, 8, 3.0, [Color("fff4e2"), Color("e8dccb")], 0.4, 0.45, 0.0)
			ring(at, e[3] * 1.2, 0.35, Color.WHITE if not e[4] else Paint.ORANGE)
			stage.bump(0.22 if not e[4] else 0.4)
			if e[4]:
				bits.burst(Bits.SPARK, at, 12, 5.0, FIRES, 0.16, 0.5)
		Ev.SNIPE:
			_tracers.append([Vector3(e[1], 0.7, 0.0), Vector3(e[1], 0.7, -46.0), 0.0, 1.8])
			stage.bump(0.12)
		Ev.BEAM:
			_tracers.append([Vector3(e[1], 0.7, -e[2]), Vector3(e[3], 0.7, 2.0), -0.06, 2.0])
			stage.bump(0.3)
		Ev.TRACER:
			_tracers.append([_copter_at() + Vector3(0, -0.2, -1.2), Vector3(e[3], 0.7, -e[4]), 0.03, 0.6])
		Ev.REVIVE:
			bits.burst(Bits.SPARK, Vector3(e[1], 0.5, -e[2]), 5, 2.4, [Color.WHITE, Color("9dffb0")], 0.1, 0.5, -2.0)
		Ev.DOLL:
			bits.burst(Bits.CHUNK, Vector3(e[1], 0.5, -e[2]), 3, 2.4, [Paint.YELLOW, Paint.PINK], 0.12, 0.4)
		Ev.DOOR:
			bits.burst(Bits.CHUNK, Vector3(e[1], 0.8, -e[2] + 0.4), 12, 5.0, [Paint.TEAL, Color("178a88"), Paint.YELLOW], 0.26, 0.9)
		Ev.GOLD:
			bits.burst(Bits.SPARK, Vector3(e[1], 0.9, -e[2]), 3, 1.8, [Paint.GOLD, Color("fff3b0")], 0.1, 0.4)
		Ev.JOIN:
			if e.size() > 4 and e[4] == "offer":
				bits.burst(Bits.PAPER, Vector3(e[2], 0.8, -e[3]), 5, 2.5, BLUES, 0.14, 0.7, 3.0)
		Ev.LENT:
			var copter: bool = e[3] == "copter"
			var at := Vector3(e[1], 2.9 if copter else 0.8, -e[2])
			bits.burst(Bits.PAPER, at, 16, 4.5, BLUES, 0.24, 1.0, 3.0)
			bits.burst(Bits.PUFF, at, 5, 2.2, [Color("dfeaff")], 0.5, 0.45, 0.0)
			if copter and _copter == null:
				_copter_from = at
				_copter_t = 0.0
		Ev.CHAOS:
			bits.burst(Bits.PAPER, Vector3(battle.squad_x, 1.0, 0), 60, 9.0, PAPERS, 0.26, 1.6, 4.0)
			ring(Vector3(battle.squad_x, 0, 0), 7.0, 0.7, Paint.YELLOW)
			stage.bump(0.9)
		Ev.BOSS:
			props.boss_event(e)


func _kill(e: Array) -> void:
	var at := Vector3(e[1], 0.6, -e[2])
	var type: int = e[3]
	var how: String = e[4]
	var near: bool = e[2] < 34.0
	if type == F.BRUTE:
		bits.burst(Bits.CHUNK, at + Vector3.UP * 0.5, 22, 6.0, REDS, 0.30, 1.0)
		bits.burst(Bits.PUFF, at, 6, 2.6, [Color("ffd9cf")], 0.6, 0.5, 0.0)
		stage.bump(0.4)
		return
	if how == "fire":
		bits.burst(Bits.PUFF, at, 3, 1.2, [Color("6a5570"), Color("ff9a4a")], 0.3, 0.5, -3.0)
		return
	if not near and randf() < 0.5:
		return
	bits.burst(Bits.CHUNK, at, 6 if near else 3, 4.2, REDS if type != F.RUNNER else [Paint.ORANGE, Paint.RED_LIGHT, Paint.CREAM], 0.16, 0.65)
	if near:
		bits.one(Bits.PUFF, at, Vector3(0, 0.8, 0), Color("ffe3dc"), 0.42, 0.28, 0.0)


func _boom(x: float, d: float, r: float, source: String) -> void:
	var at := Vector3(x, 0.4, -d)
	var big := r > 2.2
	bits.burst(Bits.PUFF, at, 10 if big else 5, r * 1.9, FIRES, r * 0.36, 0.42, 0.0)
	bits.burst(Bits.PUFF, at + Vector3.UP * 0.5, 5 if big else 2, r * 1.0, [Color("8d7c96"), Color("b5a6bd")], r * 0.22, 0.7, -1.5)
	bits.burst(Bits.SPARK, at, 12 if big else 5, r * 3.4, FIRES, 0.14, 0.5)
	ring(at, r * 1.25, 0.38, Color("fff0c0") if source != "theirs" else Paint.RED_LIGHT)
	if d < 22.0:
		stage.bump(0.55 if big else 0.22)
