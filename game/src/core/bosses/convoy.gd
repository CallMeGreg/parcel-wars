extends Boss
## Wave 10. Three trucks, one per lane. The van lets runners out, the tanker rolls barrels down its lane, the tow truck repairs the
## other two. They come closer all the time, and the last one drives angry. (From chaos level 6 on they change lanes.)

const JOBS := ["van", "tanker", "tow"]

var timers := {van = 4.0, tanker = 6.0, tow = 0.0}
var shuffle_t := 7.0
var passing := {}  ## the uid of a truck that pulls out to change lanes -> seconds left


func begin() -> void:
	max_hp = 0.0
	d = 58.0
	var order := JOBS.duplicate()
	for i in range(2, 0, -1):
		var j := battle.rng.randi() % (i + 1)
		var t: String = order[i]
		order[i] = order[j]
		order[j] = t
	for i in 3:
		var p := part(order[i], lane(i), d + i * 1.5, 1.2, 1.5, health(8.2 if order[i] != "tow" else 6.4))
		max_hp += p.hp
	hp = max_hp


func hit(p: Battle.Prop, dmg: float) -> void:
	if p.gone:
		return
	p.hp -= dmg
	battle.say([Battle.Ev.HIT, p.x, p.d - p.hd, false])
	if p.hp <= 0.0:
		p.gone = true
		p.state = 9
		parts.erase(p)
		battle.booms.append({t = 0.0, x = p.x, d = p.d, r = 3.0, dmg = battle.base_hp * 8.0, people = 0, source = "ours"})
		battle.say([Battle.Ev.BOSS, "part", p.x, p.d, p.id])
		for i in 4:
			battle.drop_coin(p.x, minf(p.d, 16.0), 1)
		x = p.x
		d = p.d
	hp = 0.0
	for q in parts:
		hp += q.hp
	if parts.is_empty() and not beaten:
		fall()


func step(dt: float) -> void:
	if beaten:
		return
	act_t += dt
	age_warnings(dt)
	if act == "enter":
		d = move_toward(d, 21.0, 12.0 * dt)
		if d <= 21.0:
			go("drive")
	else:
		d = maxf(d - 0.13 * dt * battle.h_speed, 12.0)
	var angry := parts.size() == 1
	var fast := battle.h_rate * (1.7 if angry else 1.0)
	if battle.chaos_level >= 6 and act != "enter" and not angry:
		shuffle_t -= dt
		if shuffle_t <= 0.0:
			shuffle_t = 8.0
			var a := parts[battle.rng.randi() % parts.size()]
			var others := parts.filter(func(q: Battle.Prop) -> bool: return q != a)
			var b: Battle.Prop = others[battle.rng.randi() % others.size()]
			var l := a.lane
			a.lane = b.lane
			b.lane = l
			passing = {a.uid: 1.6}
			battle.say([Battle.Ev.BOSS, "swap", a.x, a.d])
	for i in parts.size():
		var p := parts[i]
		var out := 0.0
		if passing.has(p.uid):
			passing[p.uid] -= dt
			if passing[p.uid] > 0.0:
				out = 5.0  # drops back, so that they don't drive through each other
		var want := d + out + sin(battle.time * 0.7 + p.lane * 2.1) * 1.2
		p.d = move_toward(p.d, want, 12.0 * dt)
		p.x = move_toward(p.x, clampf(battle.squad_x, -3.0, 3.0) if angry else lane(p.lane), (1.5 if angry else 3.4) * dt)
		if act == "enter":
			continue
		timers[p.id] -= dt * fast
		match p.id:
			"van":
				if timers.van <= 0.0:
					timers.van = 5.2
					battle.spawn_group({type = Content.Foe.RUNNER, n = 5 + battle.wave / 4, x = p.x, d = p.d - 1.8, w = 1.4, file = true})
			"tanker":
				if timers.tanker <= 0.0:
					timers.tanker = 4.4
					var b := battle.add_prop(Battle.Kind.BARREL, p.x, p.d - 2.0, 0.46, 0.46, battle.pace * 0.3)
					b.speed = 5.0
			"tow":
				for q in parts:
					if q != p and q.hp < q.max_hp:
						q.hp = minf(q.hp + q.max_hp * 0.022 * dt * fast, q.max_hp)
				if angry and timers.tow <= 0.0:
					timers.tow = 2.4
					battle.throw(p.x, p.d, battle.squad_x, 0.0, 1.2, 1.3, 4, true)
