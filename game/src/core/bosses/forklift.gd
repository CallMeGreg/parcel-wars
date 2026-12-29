extends Boss
## Wave 5. Carries a stack of crates in front of it. Break the stack to reach the driver; he fetches another one. Now and then it
## lines up with a lane and charges. (From chaos level 6 on it turns round and charges again.)

const STAY := 17.5

var stack: Battle.Prop
var body: Battle.Prop
var target := 1
var rounds := 0
var loads := 0
var struck := 0.0
var again := false


func begin() -> void:
	max_hp = health(13.5)
	hp = max_hp
	d = 58.0
	body = part("body", 0.0, d, 1.25, 0.9, max_hp)
	_load()


func _load() -> void:
	# Each load is lighter than the one before, so a small squad gets through in the end.
	stack = part("stack", x, d - 1.6, 1.25, 0.6, health(3.0 * pow(0.8, loads)))
	loads += 1
	stack.value = 3


func hit(p: Battle.Prop, dmg: float) -> void:
	if p == stack:
		p.hp -= dmg
		var left := ceili(p.hp / p.max_hp * 3.0)
		if left < p.value:
			p.value = left
			battle.say([Battle.Ev.CRUSH, p.x, p.d, 0])
			battle.drop_coin(p.x, p.d, 1)
		if p.hp <= 0.0:
			p.gone = true
			p.state = 9
			parts.erase(p)
			stack = null
			if act != "charge":
				go("stunned")
		return
	super(p, dmg)


func step(dt: float) -> void:
	if beaten:
		return
	act_t += dt
	age_warnings(dt)
	var fast := battle.h_rate * (1.0 + battle.time / 110.0)  # it loses patience
	match act:
		"enter":
			d = move_toward(d, STAY, 11.0 * dt)
			if d <= STAY:
				go("line_up")
		"line_up":
			# Follows you, half-heartedly, and throws something.
			x = move_toward(x, clampf(battle.squad_x, -3.0, 3.0), 2.3 * dt)
			d = move_toward(d, STAY, 9.0 * dt)
			if act_t > 1.6 / fast:
				rounds += 1
				if rounds % 3 == 0:
					target = their_lane()
					go("aim")
					warn(lane(target), 1.45, 1.25)
				else:
					battle.throw(x, d, clampf(battle.squad_x + rnd(-0.4, 0.4), -4.0, 4.0), 0.0, 1.25, 1.2, 3, true, 0)
					go("line_up")
		"aim":
			x = move_toward(x, lane(target), 7.0 * dt)
			if act_t > 1.25:
				go("charge")
				struck = 0.0
		"charge":
			d -= 25.0 * dt
			if d < battle.squad_r + 2.2:
				struck -= dt
				if struck <= 0.0:
					struck = 0.12
					strike(x, 1.4, 1)
			for j in battle.fn:
				if absf(battle.fx[j] - x) < 1.4 and absf(battle.fd[j] - d) < 1.6:
					battle._fell(j, "roller")
			if d < -1.5:
				go("reverse")
		"reverse":
			d = move_toward(d, STAY, 15.0 * dt)
			if d >= STAY:
				again = battle.chaos_level >= 6 and stack != null and not again
				if again:
					target = their_lane()
					warn(lane(target), 1.45, 1.25)
					go("aim")
				else:
					go("line_up" if stack else "fetch")
		"stunned":
			# The driver in the open. This is when to shoot.
			x = move_toward(x, clampf(battle.squad_x, -3.0, 3.0), 0.7 * dt)
			if act_t > 5.0:
				go("fetch")
		"fetch":
			d = move_toward(d, 30.0, 14.0 * dt)
			if d >= 30.0 and act_t > 0.8:
				_load()
				go("line_up")
	body.x = x
	body.d = d
	if stack:
		stack.x = x
		stack.d = d - 1.6
