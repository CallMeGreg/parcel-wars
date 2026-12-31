class_name Boss
extends RefCounted
## What the four bosses share: parts that can be hit, warnings on the road, and a list of things to do next.
##
## A boss is one or more props of kind BOSS. Shots find them like any other prop and end up in hit().

var battle: Battle
var id := ""
var hp := 1.0
var max_hp := 1.0
var beaten := false
var x := 0.0
var d := 60.0
var phase := 1
var act := "enter"  ## what it is doing; the view picks its pose from this
var act_t := 0.0
var parts: Array[Battle.Prop] = []
var patience := 80.0  ## seconds until it starts to hurry
var tough := 1.0  ## what their upgrades have made of its health
## Danger that is about to happen: {x, w, t, time, kind}. The view paints it on the road.
var warnings: Array = []


static func make(id_: String, battle_: Battle) -> Boss:
	var b: Boss = load("res://src/core/bosses/%s.gd" % id_).new()
	b.id = id_
	b.battle = battle_
	b.tough = b.fed()
	b.begin()
	return b


func begin() -> void:
	pass


func step(_dt: float) -> void:
	pass


## A part was shot.
func hit(part: Battle.Prop, dmg: float) -> void:
	part.hp -= dmg
	hp -= dmg
	battle.say([Battle.Ev.HIT, part.x, part.d - part.hd, false])
	if hp <= 0.0 and not beaten:
		fall()


## A parcel was signed for during the fight.
func signed(_parcel: Battle.Prop) -> void:
	pass


func fall() -> void:
	beaten = true
	act = "fall"
	act_t = 0.0
	warnings.clear()
	for p in parts:
		p.state = 9
		p.gone = true
	battle.lobs.clear()
	for j in battle.fn:
		battle._fell(j, "roller")
	# Nobody else joins once it is down: the gates fall with it. All that is left on the road is its coins, always ahead of you.
	for p in battle.props:
		if p.kind == Battle.Kind.GATE and not p.gone:
			p.gone = true
			battle.say([Battle.Ev.CRUSH, p.x, p.d, p.uid])
	for i in 8 + battle.wave / 3:
		battle.drop_coin(x + battle.rng.randf_range(-1.5, 1.5), clampf(d, 4.0, 14.0), 1)
	battle.say([Battle.Ev.BOSS, "fall", x, d])


## Seconds of a good squad's fire, turned into health.
func health(seconds: float) -> float:
	return Tune.pace(battle.wave) * seconds * fed()


## A boss is fed by their belt: every parcel on it makes it tougher.
func fed() -> float:
	var n := 0
	for id_: String in battle.them:
		if Bot.VALUE[id_][1] > 0:
			n += int(battle.them[id_])
	return battle.h_hp * (1.0 + 0.025 * n)


## A Mix-Up takes that away and gives it back. The share of its health that is left stays the same.
func feed(on: bool) -> void:
	for p in parts:
		var k := p.tough if on else 1.0 / p.tough
		p.hp *= k
		p.max_hp *= k
	hp *= tough if on else 1.0 / tough
	max_hp *= tough if on else 1.0 / tough


func part(name: String, px: float, pd: float, hw: float, hd: float, health_: float) -> Battle.Prop:
	var p := battle.add_prop(Battle.Kind.BOSS, px, pd, hw, hd, health_)
	p.id = name
	p.tough = fed()
	parts.append(p)
	return p


## Bosses lose patience: a fight that drags on gets faster and faster.
func haste() -> float:
	return battle.h_rate * (1.0 + maxf(battle.time - patience, 0.0) / 80.0)


func go(name: String) -> void:
	act = name
	act_t = 0.0


## Paints a warning and returns it. `kind` is stripes, line or ring.
func warn(wx: float, w: float, secs: float, kind := "stripes") -> Dictionary:
	var note := {x = wx, w = w, t = 0.0, time = secs, kind = kind}
	warnings.append(note)
	battle.say([Battle.Ev.BOSS, "warn", wx, w])
	return note


func age_warnings(dt: float) -> void:
	for i in range(warnings.size() - 1, -1, -1):
		warnings[i].t += dt
		if warnings[i].t >= warnings[i].time:
			warnings.remove_at(i)


## Hits up to `take` people who stand within w of x.
func strike(sx: float, w: float, take: int) -> void:
	var b := battle
	for i in range(b.sn - 1, -1, -1):
		if take <= 0:
			break
		if i < b.sn and absf(b.sx[i] - sx) < w:
			b._take(i, "boss")
			take -= 1


## The lane the squad is in, 0 to 2.
func their_lane() -> int:
	return clampi(roundi(battle.squad_x / 3.0) + 1, 0, 2)


func lane(i: int) -> float:
	return Battle.LANES[i]


func rnd(a: float, b: float) -> float:
	return battle.rng.randf_range(a, b)
