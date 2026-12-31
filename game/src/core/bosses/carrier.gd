extends Boss
## Wave 15. A courier drone the size of a house. Sweeps two lanes at once with light, fires four missiles at you one after the other, and
## sends a thief for the parcels on your belt. The light and the missiles never come together.

const STAY := 18.0
const MISSILES := 4
const RELOAD := 1.0  ## seconds from one missile to the next, however angry it is: time to step aside
const FLIGHT := 1.2

var body: Battle.Prop
var turn := 0
var safe := 1
var beam_t := 0.0
var fired := 0
var drift := 0.0


func begin() -> void:
	max_hp = health(15.5)
	hp = max_hp
	d = 60.0
	body = part("body", 0.0, d, 2.3, 1.2, max_hp)


func step(dt: float) -> void:
	if beaten:
		return
	act_t += dt
	age_warnings(dt)
	var fast := haste() * (1.35 if hp < max_hp * 0.4 else 1.0)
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
						if battle.chaos_level >= 6:
							_thief()
						go("hover")
					_:
						fired = 0
						go("volley")
						_missile()
		"volley":
			# It thinks of something else only when the last one has landed.
			x = move_toward(x, sin(drift) * 2.6, 3.0 * dt)
			if fired < MISSILES:
				if act_t >= fired * RELOAD:
					_missile()
			elif act_t > (MISSILES - 1) * RELOAD + FLIGHT:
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


## Aimed at where you are now. A ring shows the place until it lands.
func _missile() -> void:
	fired += 1
	battle.throw(x, d, clampf(battle.squad_x + rnd(-0.4, 0.4), -4.0, 4.0), rnd(-0.3, 0.3), FLIGHT, 1.05, 3, true, 0)


## Takes a parcel off your belt. Shot down, the thief drops it and it is yours again; if it gets away, they get one copy of it, however
## many you had. (From chaos level 6 on there are two of them at a time.)
func _thief() -> void:
	var b := battle
	var can := b.belt.filter(func(p: Dictionary) -> bool: return p.id != "empty" and not b.taken.has(p.id))
	if can.is_empty():
		return
	var id_: String = can[b.rng.randi() % can.size()].id
	b.taken[id_] = true
	b._change()
	var j := b.add_foe(Content.Foe.THIEF, clampf(b.squad_x + (0.0 if b.taken.size() == 1 else (2.2 if b.squad_x < 0.0 else -2.2)), -4.0, 4.0), 1.5, true)
	if j < 0:
		return
	b.fhp[j] = b.pace * 1.3
	b.fmax[j] = b.fhp[j]
	b.fstate[j] = 1
	var p := b.add_prop(Battle.Kind.PARCEL, b.fx[j], 1.5, 0.8, 0.5, 1.0)
	p.id = id_
	p.value = 1
	p.holder = b.fuid[j]
	b.say([Battle.Ev.BOSS, "thief", b.squad_x, 1.5, id_])
