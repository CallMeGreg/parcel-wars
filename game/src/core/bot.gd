class_name Bot
extends RefCounted
## Plays the real game. Used to balance it, to test it, and to walk the road behind the title.
##
## `mind` is how it treats parcels:
##   random   takes what comes
##   self     wants what helps its own side, never looks at the other belt
##   both     weighs what a parcel does for it against what it would do for them
## `hands` is skill, 0 to 1: how fast it reacts, how well it aims and how far ahead it looks.

## What a copy of a parcel is worth: [on your belt, to them on theirs]. Measured with tools/balance/weigh.py; below zero on theirs means
## you are better off when they have it.
const VALUE := {
	coffee = [9, 14], hats = [8, 13], weights = [7, 19], flyers = [15, 16], dynamite = [13, -3], party = [1, -4], empty = [0, 0],
	sauce = [6, 8], fireworks = [14, 8], bandage = [6, 11], gloves = [6, 5], ice = [5, 10], dolls = [9, 18], needles = [6, 10],
	marksman = [5, 10], magnet = [-2, -10], muscle = [11, 7], clover = [5, 8], jumbo = [5, 26], offers = [17, 6], rubber = [5, 5],
	chopper = [13, 14], bricks = [6, 12], goose = [8, -8], sticker = [5, 6], mirror = [7, 8], megaphone = [11, 11], ticking = [-5, -8],
	chain = [-8, -6],
}

var mind := "both"
var care := 0.6  ## how much `both` minds what they get; between 0.3 and 1 the win rates are within each other's noise
var hands := 0.8
var rng := RandomNumberGenerator.new()
var goal := 0.0
var _wait := 0.0
var run: Run  ## set by fight(), so that it can look at both belts
var _want := {}  ## parcel -> how much opening it is worth in this wave
var _wave := -1


func _init(mind_ := "both", hands_ := 0.8, seed_ := 1) -> void:
	mind = mind_
	hands = hands_
	rng.seed = seed_


# --- on the road --------------------------------------------------------------------------------------------------------------------

## The direction to walk in, -1 to 1. Call it every step.
func walk(b: Battle, dt: float) -> float:
	_wait -= dt
	if _wait <= 0.0:
		_wait = lerpf(0.34, 0.1, hands) * rng.randf_range(0.8, 1.2)
		goal = _look(b)
	var off := goal - b.squad_x
	var slack := lerpf(0.4, 0.14, hands)
	if absf(off) < slack:
		return 0.0
	return clampf(off * 3.0, -1.0, 1.0)


func wants_chaos(b: Battle) -> bool:
	if not b.can_chaos():
		return false
	var near := 0
	for i in b.fn:
		if b.fd[i] < 17.0:
			near += 1
	return near > 10 + b.wave or (b.boss != null and b.boss.act in ["stunned", "walk", "drive", "hover"] and near > 2) or b.people() < 5


## Scores places to stand and returns the best.
func _look(b: Battle) -> float:
	var r := maxf(b.squad_r, 0.55)
	var best := b.squad_x
	var best_score := -1e9
	var fire := Battle.volley(b.sn) * b.fire_rate * b.power
	var kills_a_second := fire / maxf(b.base_hp * b.h_hp, 0.1)
	for step in 19:
		var x := -4.05 + step * 0.45
		if x < b.x_min - 0.2 or x > b.x_max + 0.2:
			continue
		var score := -absf(x - b.squad_x) * 0.35 + rng.randf() * lerpf(4.0, 0.5, hands)
		# What would the shots meet first?
		var wall := 1e9
		for p in b.props:
			if p.gone or p.holder > 0:
				continue
			var off := absf(p.x - x)
			match p.kind:
				Battle.Kind.GATE:
					var secs := p.d / b.road
					if off < p.hw and p.d > -0.2:
						if secs < 3.4:
							score += p.value * (5.0 if p.value > 0 else 7.0) * (1.25 - secs * 0.25)
						if p.value > 0 and p.value < p.top and p.d < b.reach and secs > 0.4:
							score += 2.4
						if p.value < 0:
							score -= 3.0  # don't shoot it up for them
						if p.value < p.top:
							wall = minf(wall, p.d)
				Battle.Kind.PARCEL:
					if off < p.hw + r * 0.3 and p.d > 0.6 and p.d < b.reach + 4.0:
						var want := _worth(b, p.id)
						var secs := p.d / b.road
						var need := p.hp / maxf(fire * 0.8, 0.1)
						if want > 0.0 and need < secs + 0.3:
							score += want * (1.7 if need > secs * 0.45 else 1.1) * (1.4 if p.hp < p.max_hp else 1.0)
						elif want < 0.0:
							score += want
						if off < p.hw:
							wall = minf(wall, p.d)
				Battle.Kind.COURIER:
					if off < p.hw + r * 0.3 and p.d < b.reach:
						score += _fear(b, p.id) * lerpf(0.4, 1.3, hands)
				Battle.Kind.COINS:
					if off < p.hw and p.d < b.reach and p.d > 1.0:
						score += 4.0
						wall = minf(wall, p.d)
				Battle.Kind.BARREL:
					if off < r + 0.5 and p.d < 5.0:
						score -= 14.0
				Battle.Kind.ROLLER:
					if off < p.hw + r and p.d < 26.0:
						score -= 60.0
				Battle.Kind.COPTER:
					if off < p.hw and p.d < b.reach:
						score += 9.0
				Battle.Kind.BOSS:
					if off < p.hw + r * 0.4:
						score += 13.0 + (7.0 if p.id == "tow" else 0.0)
						wall = minf(wall, p.d - p.hd)
		# Who is in front, and how soon are they here?
		var crowd := 0.0
		for i in b.fn:
			var d := b.fd[i]
			if d > b.reach + 6.0 or d < -0.5:
				continue
			var off := absf(b.fx[i] - x)
			if off < r * 0.85 + 0.35 and d < wall:
				var w := 1.0 / (0.32 + d * 0.085)
				if b.ftype[i] == Content.Foe.BRUTE:
					w *= 5.0
				elif b.ftype[i] == Content.Foe.PITCHER or b.ftype[i] == Content.Foe.MARKSMAN:
					w *= 3.5
				elif b.ftype[i] == Content.Foe.PIRATE or b.ftype[i] == Content.Foe.DRUMMER:
					w *= 5.0
				elif b.ftype[i] == Content.Foe.THIEF:
					w *= 40.0
				crowd += w
		score += minf(crowd, kills_a_second * 1.6 + 4.0) * 1.15
		# Things that are about to land.
		for l: Dictionary in b.lobs:
			if absf(l.x - x) < l.r + r * 0.55 and l.time - l.t < 1.1:
				score -= l.take * 3.2 * lerpf(0.3, 1.0, hands)
		if b.boss:
			for w: Dictionary in b.boss.warnings:
				if absf(w.x - x) < w.w + r * 0.6:
					score -= 45.0 * lerpf(0.4, 1.0, hands)
		for i in b.fn:
			if b.ftype[i] == Content.Foe.MARKSMAN and b.fstate[i] % 2 == 1 and absf(b.faim[i] - x) < 0.45 + r * 0.4:
				score -= 10.0 * hands
		if b.boss and b.boss.act == "charge" and absf(b.boss.x - x) < 1.4 + r:
			score -= 70.0
		if score > best_score:
			best_score = score
			best = x
	return best


## What signing for a parcel is worth right now.
func _worth(b: Battle, id: String) -> float:
	if _wave != b.wave:
		_wave = b.wave
		_want = {}
	if not _want.has(id):
		var v := 0.0
		match mind:
			"random": v = rng.randf_range(-6.0, 22.0)
			"self": v = (_gain(run, id, _stack(b)) if run else float(VALUE[id][0])) + 3.0
			_: v = _gain(run, id, _stack(b)) + care * _their_gain(run, id, _stack(b)) if run else float(VALUE[id][0] + VALUE[id][1])
		_want[id] = v
	return _want[id]


func _fear(_b: Battle, id: String) -> float:
	match mind:
		"random": return 4.0
		"self": return 1.0
	return care * _their_gain(run, id, _stack(_b)) if run else float(VALUE[id][1])


static func _stack(b: Battle) -> int:
	return Content.ZONES[Content.zone(b.wave)].stack


static func _harm(belt: Array) -> float:
	var v := 0.0
	for p: Dictionary in belt:
		v += float(VALUE[p.id][1]) * [0.0, 0.8, 1.9, 3.0, 4.1, 5.0][clampi(p.lv, 0, 5)]
	return v


## Dangerous parcels make each other worse, so the fourth one hurts more than the first.
static func _dread(belt: Array) -> float:
	var h := _harm(belt)
	return h + maxf(h, 0.0) * maxf(h, 0.0) / 160.0


## What they gain from one more of it, with whatever it pushes off their belt taken into account.
static func _their_gain(r: Run, id: String, lv := 1) -> float:
	var after := r.theirs.duplicate(true)
	Belts.push(after, r.their_places(), id, lv, r.junk())
	return _dread(after) - _dread(r.theirs)


# --- in the Depot -------------------------------------------------------------------------------------------------------------------

## What a parcel adds to your belt, minus what has to go for it.
func _gain(r: Run, id: String, lv := 1) -> float:
	var v: float = VALUE[id][0]
	var at := Belts.find(r.belt, id)
	if at >= 0:
		return v * mini(lv, Content.MOST - int(r.belt[at].lv))
	if r.belt.size() >= r.places:
		return maxf(v * lv - _weakest(r)[1], 0.0)
	return v * lv


func shop(run_: Run) -> void:
	run = run_
	if mind == "random":
		for i in run.shelf.size():
			if rng.randf() < 0.5:
				run.buy(i)
		while not run.hand.is_empty():
			if rng.randf() < 0.5 and run.belt.size() > 0:
				run.place(0, rng.randi() % run.belt.size())
			if not run.hand.is_empty():
				run.sell(run.hand, 0)
		if rng.randf() < 0.5:
			run.hire()
		return
	_make_room(run)
	for turn in 7:
		var best := -1
		var best_v := 0.0
		for i in run.shelf.size():
			var o: Dictionary = run.shelf[i]
			if o.sold or o.price > run.coins:
				continue
			var v := _gain(run, o.id, o.lv)
			if mind == "both" and o.red:
				v += care * _their_gain(run, o.id, o.lv)
			v -= o.price * 0.55
			if v > best_v:
				best_v = v
				best = i
		if best >= 0:
			run.buy(best)
			_make_room(run)
		elif run.shuffle_price() <= maxi(3, run.coins / 9) and run.coins > 14 and run.wave > 1:
			run.shuffle_shelf()
		else:
			break
	for turn in 3:
		_use_counter(run)
	while run.people < run.room * 0.7 and run.hire_price() <= run.coins * 0.6 and run.hired < 4:
		run.hire()


func _use_counter(_r: Run) -> void:
	if run.counter.is_empty() or run.coins < run.counter.price:
		return
	match run.counter.what:
		"raise":
			var best := -1
			for i in run.belt.size():
				if run.belt[i].lv < Content.MOST and VALUE[run.belt[i].id][0] > 7 and (best < 0 or VALUE[run.belt[i].id][0] > VALUE[run.belt[best].id][0]):
					best = i
			if best >= 0:
				run.use_counter(best)
		"recall":
			if mind != "both":
				return
			var best := -1
			var best_v := 9.0
			for i in run.theirs.size():
				var v: float = VALUE[run.theirs[i].id][1] * run.theirs[i].lv
				if v > best_v:
					best = i
					best_v = v
			if best >= 0:
				run.use_counter(best)
		"strap":
			run.use_counter()


## [index, value] of the parcel on the belt that is missed least.
func _weakest(r: Run) -> Array:
	var best := 0
	var best_v := 1e9
	for i in r.belt.size():
		var v: float = VALUE[r.belt[i].id][0] * r.belt[i].lv
		if v < best_v:
			best = i
			best_v = v
	return [best, best_v]


func _make_room(_r: Run) -> void:
	while not run.hand.is_empty():
		var p: Dictionary = run.hand[0]
		var weak := _weakest(run)
		if VALUE[p.id][0] * p.lv > weak[1]:
			run.place(0, weak[0])
			p = run.hand[0]
		# Selling arms them; a bot that thinks about both belts bins what would hurt.
		if mind == "both" and _their_gain(run, p.id, p.lv) > 4.0:
			run.bin(run.hand, 0)
		else:
			run.sell(run.hand, 0)


# --- whole runs ---------------------------------------------------------------------------------------------------------------------

## Plays a wave without a view. Returns the battle.
func fight(run_: Run, dt := 1.0 / 30.0) -> Battle:
	run = run_
	_wave = -1
	var b := Battle.new(run.leave())
	b.quiet = true
	var steps := 0
	while not b.done and steps < 14000:
		b.move = walk(b, dt)
		if wants_chaos(b):
			b.start_chaos()
		b.step(dt)
		steps += 1
	if not b.done:
		b.done = true
		b.won = false
		push_warning("a wave never ended: seed %d wave %d, foes %d, props %d, boss %s, first foe %s" % [run.seed_, run.wave, b.fn, b.props.size(), b.boss.act if b.boss else "-",
			{type = b.ftype[0], x = b.fx[0], d = b.fd[0], hp = b.fhp[0], state = b.fstate[0], t = b.ft[0], touch = b.ftouch[0], slow = b.fslow[0], flags = b.fflags[0], squad = b.squad_x, sn = b.sn} if b.fn > 0 else {}])
	run.finish(b)
	b.boss = null
	return b
