extends Boss
## Wave 15. A courier drone the size of a house. Sweeps two lanes at once with light, bombs the third, and sends a thief for the
## parcels on your belt.

const STAY := 18.0

var body: Battle.Prop
var turn := 0
var safe := 1
var beam_t := 0.0
var drift := 0.0


func begin() -> void:
	max_hp = health(18.0)
	hp = max_hp
	d = 60.0
	body = part("body", 0.0, d, 2.3, 1.2, max_hp)


func step(dt: float) -> void:
	if beaten:
		return
	act_t += dt
	age_warnings(dt)
	var fast := battle.h_rate * (1.35 if hp < max_hp * 0.4 else 1.0)
	drift += dt * 0.55 * battle.h_speed
	match act:
		"enter":
			d = move_toward(d, STAY, 12.0 * dt)
			if d <= STAY:
				go("hover")
		"hover":
			x = move_toward(x, sin(drift) * 2.6, 3.0 * dt)
			if act_t > 2.1 / fast:
				turn += 1
				match turn % 6:
					1, 3, 5:
						safe = battle.rng.randi() % 3
						for i in 3:
							if i != safe:
								warn(lane(i), 1.4, 1.35)
						go("charge_beam")
					2:
						_thief()
						go("hover")
					_:
						for i in 4:
							battle.throw(x, d, clampf(battle.squad_x + (i - 1.5) * 2.0, -4.0, 4.0), rnd(-0.3, 0.3), 1.2 + i * 0.18, 1.05, 3, true, 0)
						go("hover")
		"charge_beam":
			x = move_toward(x, lane(safe) * -0.5, 4.0 * dt)
			if act_t > 1.35:
				beam_t = 0.0
				go("beam")
				for i in 3:
					if i != safe:
						warn(lane(i), 1.4, 0.85, "beam")
				battle.say([Battle.Ev.BOSS, "beam", lane(safe), d])
		"beam":
			beam_t -= dt
			if beam_t <= 0.0:
				beam_t = 0.2
				for i in 3:
					if i != safe:
						strike(lane(i), 1.4, 3)
			if act_t > 0.85:
				go("hover")
	body.x = x
	body.d = d


## Takes a parcel off your belt. Shot down, the thief drops it and it is yours again; if it gets away, it is theirs.
func _thief() -> void:
	var b := battle
	var ids := b.you.keys().filter(func(id_: String) -> bool: return id_ != "empty" and not b.taken.has(id_))
	if ids.is_empty():
		return
	var id_: String = ids[b.rng.randi() % ids.size()]
	b.taken[id_] = b.you[id_]
	b.you.erase(id_)
	b.tune()
	var j := b.add_foe(Content.Foe.THIEF, b.squad_x, 1.5, true)
	if j < 0:
		return
	b.fhp[j] = b.pace * 1.3
	b.fmax[j] = b.fhp[j]
	b.fstate[j] = 1
	var p := b.add_prop(Battle.Kind.PARCEL, b.squad_x, 1.5, 0.8, 0.5, 1.0)
	p.id = id_
	p.holder = b.fuid[j]
	b.say([Battle.Ev.BOSS, "thief", b.squad_x, 1.5, id_])
