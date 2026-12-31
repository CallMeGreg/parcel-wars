extends Boss
## Wave 20. A walking heap of everything you refused. It has a few moves of its own; the rest comes from their belt. Now and then it
## throws one of those parcels back on the road: sign for it, and the thing is yours and the Sender has one move less.

const STAY := 18.5

var body: Battle.Prop
var turn := 0
var lanes: Array = []
var again := false  ## chaos level 6: the second slam lands where you ran to
var small := false  ## the one that pops out of the big one, if they have Nesting Dolls
var healed := false
var shell := 0.0  ## Hard Hats: what the first hits of a phase go into


func begin() -> void:
	patience = 125.0
	max_hp = health(40.0)
	hp = max_hp
	d = 60.0
	body = part("body", 0.0, d, 2.2 if not battle.them.has("jumbo") else 2.7, 1.4, max_hp)
	_shell()


## Its own moves and the ones their belt gives it, as it is right now.
func moves() -> Array:
	var out := ["slam", "rain", "slam"]
	for id_: String in battle.them:
		match id_:
			"fireworks": out.append("rockets")
			"dynamite": out.append("barrels")
			"marksman": out.append("lines")
			"gloves", "weights", "bricks": out.append("slam")
			"flyers", "offers", "tent": out.append("crowd")
			"rubber", "sauce": out.append("rain")
	return out


func signed(p: Battle.Prop) -> void:
	if p.state != Battle.RETURNED:
		return
	# It hurts to lose something.
	battle.say([Battle.Ev.BOSS, "lost", x, d, p.id])
	hit(body, max_hp * 0.03 * p.value)


func _shell() -> void:
	if battle.them.has("hats"):
		shell = max_hp * 0.05 * int(battle.them.hats)


## A Mix-Up has the hats too.
func shelled() -> bool:
	return shell > 0.0 and not battle.borrowed


func hit(p: Battle.Prop, dmg: float) -> void:
	if shelled():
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
	var fast := haste() * (1.0 + 0.22 * (phase - 1)) * (0.85 if battle.them.has("bricks") else 1.0)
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
				var can := moves()
				_move("returns" if turn % 3 == 2 and _can_return() else can[(turn + battle.rng.randi() % 2) % can.size()])
		"slam":
			if act_t > 1.2:
				battle.say([Battle.Ev.BOSS, "slam", x, d, lanes.duplicate()])
				for l: int in lanes:
					strike(lane(l), 1.4, 4 + phase * 2)
					battle.say([Battle.Ev.BOOM, lane(l), 1.5, 2.0, "boss"])
				again = battle.chaos_level >= 6 and not again
				if again:
					_move("slam")
				else:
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
			var from := b.theirs.filter(func(p: Dictionary) -> bool: return p.id not in ["empty", "sticker", "ticking", "chain"])
			var back_: Dictionary = from[b.rng.randi() % from.size()]
			b.theirs.erase(back_)
			b._change()
			var p := b.add_parcel(lane(b.rng.randi() % 3), d - 2.0, back_.id, back_.lv)
			p.state = Battle.RETURNED
			p.hp *= 0.42
			p.max_hp = p.hp
			b.say([Battle.Ev.BOSS, "returns", p.x, p.d, p.id])
			go("walk")


## One at a time, and only if there is something to give back.
func _can_return() -> bool:
	return battle.theirs.any(func(p: Dictionary) -> bool: return p.id not in ["empty", "sticker", "ticking", "chain"]) \
			and not battle.props.any(func(p: Battle.Prop) -> bool: return p.kind in [Battle.Kind.PARCEL, Battle.Kind.COURIER])
