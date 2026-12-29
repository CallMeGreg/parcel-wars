extends Boss
## Wave 20. A walking heap of everything you refused. It has a few moves of its own; the rest it takes from their belt.

const STAY := 18.5

var body: Battle.Prop
var turn := 0
var lanes: Array = []
var moves: Array = ["slam", "rain", "slam", "returns"]
var small := false  ## the one that pops out of the big one, if they have Nesting Dolls
var healed := false
var shell := 0.0  ## Hard Hats: what the first hits of a phase go into


func begin() -> void:
	max_hp = health(38.0)
	hp = max_hp
	d = 60.0
	body = part("body", 0.0, d, 2.2 if not battle.them.has("jumbo") else 2.7, 1.4, max_hp)
	for id_: String in battle.them:
		match id_:
			"fireworks": moves.append("rockets")
			"dynamite": moves.append("barrels")
			"marksman": moves.append("lines")
			"gloves", "weights", "bricks": moves.append("slam")
			"flyers", "offers": moves.append("crowd")
			"rubber", "sauce": moves.append("rain")
	_shell()


func _shell() -> void:
	if battle.them.has("hats"):
		shell = max_hp * 0.05 * int(battle.them.hats)


func hit(p: Battle.Prop, dmg: float) -> void:
	if shell > 0.0:
		shell -= dmg
		battle.say([Battle.Ev.CLINK, p.x, p.d - p.hd])
		return
	if battle.them.has("party") and battle.rng.randf() < 0.01 * battle.yours("party") / 4.0:
		battle.drop_coin(p.x, minf(p.d, 16.0), 1)
	super(p, dmg)
	var want := 3 if hp < max_hp * 0.33 else (2 if hp < max_hp * 0.66 else 1)
	if want > phase and not beaten:
		phase = want
		_shell()
		warnings.clear()
		go("roar")
		battle.say([Battle.Ev.BOSS, "phase", x, d, phase])


func fall() -> void:
	if battle.them.has("bandage") and not healed:
		healed = true
		hp = max_hp * 0.08 * int(battle.them.bandage)
		body.hp = hp
		battle.say([Battle.Ev.REVIVE, x, d, false])
		return
	if battle.them.has("dolls") and not small:
		small = true
		healed = true
		hp = max_hp * (0.10 + 0.05 * int(battle.them.dolls))
		max_hp = hp
		body.hw = 1.1
		body.hp = hp
		phase = 3
		go("roar")
		battle.say([Battle.Ev.DOLL, x, d, false])
		battle.say([Battle.Ev.BOSS, "small", x, d])
		return
	super()


func step(dt: float) -> void:
	if beaten:
		return
	act_t += dt
	age_warnings(dt)
	var fast := battle.h_rate * (1.0 + 0.22 * (phase - 1)) * (0.85 if battle.them.has("bricks") else 1.0)
	match act:
		"enter":
			d = move_toward(d, STAY, 9.0 * dt)
			if d <= STAY:
				go("walk")
		"roar":
			if act_t > 1.3:
				go("walk")
		"walk":
			x = move_toward(x, clampf(battle.squad_x, -2.6, 2.6) * 0.8, 1.7 * dt * battle.h_speed)
			d = move_toward(d, STAY - phase * 1.5, 3.0 * dt)
			if act_t > 1.75 / fast:
				turn += 1
				_move(moves[(turn + battle.rng.randi() % 2) % moves.size()])
		"slam":
			if act_t > 1.2:
				battle.say([Battle.Ev.BOSS, "slam", x, d, lanes.duplicate()])
				for l: int in lanes:
					strike(lane(l), 1.4, 4 + phase * 2)
					battle.say([Battle.Ev.BOOM, lane(l), 1.5, 2.0, "boss"])
				go("walk")
		"lines":
			if act_t > 1.0:
				for w: float in lanes:
					battle.say([Battle.Ev.BEAM, x, d, w])
					strike(w, 0.5, 4)
				go("walk")
	body.x = x
	body.d = d


func _move(name: String) -> void:
	var b := battle
	match name:
		"slam":
			lanes = [their_lane()]
			if phase >= 2:
				lanes.append((lanes[0] + 1 + b.rng.randi() % 2) % 3)
			for l: int in lanes:
				warn(lane(l), 1.45, 1.2)
			go("slam")
		"lines":
			lanes = []
			for i in 1 + phase:
				lanes.append(clampf(b.squad_x + (i - phase * 0.5) * 1.5, -4.0, 4.0))
			for w: float in lanes:
				warn(w, 0.3, 1.0, "line")
			go("lines")
		"rain":
			for i in 3 + phase * 2:
				b.throw(x, d, clampf(b.squad_x + rnd(-3.2, 3.2), -4.0, 4.0), rnd(-0.6, 0.6), 1.15 + i * 0.13, 1.1, 3 + phase, false)
			go("walk")
		"rockets":
			for i in 2 + phase:
				b.throw(x, d, clampf(b.squad_x + rnd(-1.4, 1.4), -4.0, 4.0), 0.0, 1.1 + i * 0.3, 1.5, 4 + phase, true)
			go("walk")
		"barrels":
			for i in 3:
				var p := b.add_prop(Battle.Kind.BARREL, lane(i) + rnd(-0.6, 0.6), d - 2.5 - i * 1.5, 0.46, 0.46, b.pace * 0.2)
				p.speed = 5.0
			go("walk")
		"crowd":
			b.spawn_group({type = Content.Foe.GRUNT, n = 14 + phase * 4, x = x, d = d - 2.0, w = 5.0})
			go("walk")
		"returns":
			# Throws one of the parcels back on the road. Sign for it, or it goes round again.
			if not b.them.is_empty() and b.props.filter(func(p: Battle.Prop) -> bool: return p.kind == Battle.Kind.PARCEL).is_empty():
				var ids := b.them.keys()
				var back_: String = ids[b.rng.randi() % ids.size()]
				b.add_parcel(lane(b.rng.randi() % 3), d - 2.0, back_)
			go("walk")
