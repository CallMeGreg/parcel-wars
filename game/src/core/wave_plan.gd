class_name WavePlan
## Writes a wave: what comes up the road, in which lane, and when it reaches the squad. The same inputs always give the same wave.
##
## Everything is placed by its arrival time, because that is what a player feels. `_road` and `_foes` turn it into a spawn.

const L := Battle.LANES
const GRUNT := Content.Foe.GRUNT
const RUNNER := Content.Foe.RUNNER
## Parcels that bring somebody along: who, how many seconds apart, and when the first one appears.
const EXTRA := {fireworks = [Content.Foe.PITCHER, 8.0, 1.0], muscle = [Content.Foe.BRUTE, 9.0, 4.0], marksman = [Content.Foe.MARKSMAN, 9.0, 2.0]}

var wave := 1
var speed := 4.0
var rng := RandomNumberGenerator.new()
var spawns: Array = []
var parcels: Array = []  ## [{id, lane}] for the manifest
var crowd := 40.0
var recipe := {}


## setup: {wave, recipe (id), parcels ([ids]), them ({id: level}), seed}
static func make(setup: Dictionary) -> Dictionary:
	var w := WavePlan.new()
	w.wave = setup.wave
	w.speed = Content.ZONES[Content.zone(w.wave)].speed
	w.rng.seed = setup.seed
	w.crowd = Tune.crowd(w.wave)
	if setup.get("gentle", false) and w.wave <= 5:
		w.crowd *= 0.82  # a first run, before anybody has learned anything
	var out := {name = "", spawns = w.spawns, parcels = w.parcels}
	if Content.BOSS_WAVES.has(w.wave):
		out.boss = Content.BOSS_WAVES[w.wave]
		out.name = Content.BOSSES[out.boss].name
		w._boss(out.boss, setup.parcels)
	else:
		w.recipe = Content.RECIPES[setup.recipe]
		out.name = w.recipe.name
		out.recipe = setup.recipe
		match setup.recipe:
			"first_steps": w._first_steps()
			"special": w._special(setup.parcels)
			_: w._wave(setup.parcels)
	w._extras(setup.them)
	w.spawns.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.t < b.t)
	return out


# --- placing ------------------------------------------------------------------------------------------------------------------------

func _place(s: Dictionary, at: float, closing: float) -> void:
	var d := at * closing
	s.t = maxf(0.0, (d - Battle.FAR) / closing)
	s.d = minf(d, Battle.FAR)
	spawns.append(s)


func _road(what: String, at: float, x: float, more := {}) -> void:
	var s := {what = what, x = x}
	s.merge(more)
	_place(s, at, speed)


func _foes(type: int, at: float, n: int, x: float, w := 2.6, file := false) -> void:
	if n <= 0:
		return
	var stats: Dictionary = Content.FOES[type]
	_place({what = "foes", type = type, n = n, x = x, w = w, file = file}, at, speed + float(stats.walk))


## A block of the horde with the recipe's share of runners at its head.
func _horde(at: float, share: float, x: float, w := 2.6) -> void:
	var n := crowd * share
	var quick: float = recipe.get("runners", 0.0)
	_foes(RUNNER, at - 0.8, roundi(n * quick * 1.4), x, minf(w, 2.6), w < 3.0)
	_foes(GRUNT, at, roundi(n * (1.0 - quick)), x, w)


func _gate(at: float, lane: int, value: int) -> void:
	_road("gate", at, L[lane], {value = value})


## A lane of small gates, one after the other, like the ad. They are as high as they get, so shots go through.
func _gate_run(at: float, lane: int, n: int, value := 1) -> void:
	for i in n:
		_road("gate", at + i * 1.7 / speed, L[lane], {value = value, top = value})


## The delivery: parcels side by side.
func _delivery(at: float, ids: Array, lanes: Array) -> void:
	for i in ids.size():
		_road("parcel", at, L[lanes[i]], {id = ids[i]})
		parcels.append({id = ids[i], lane = lanes[i]})


func _wall(from: float, to: float, side: int) -> void:
	_road("wall", from, 1.5 * side, {len = (to - from) * speed})


func _lanes() -> Array:
	var a := [0, 1, 2]
	for i in range(2, 0, -1):
		var j := rng.randi() % (i + 1)
		var t: int = a[i]
		a[i] = a[j]
		a[j] = t
	return a


func _much(key: String, per: float) -> int:
	var k: float = recipe.get(key, 0.0)
	return roundi(k * (1.0 + wave / per)) if k > 0.0 else 0


# --- waves --------------------------------------------------------------------------------------------------------------------------

## Wave 1: nothing can go wrong for a while. One lane has people in it, another has them.
func _first_steps() -> void:
	_gate_run(3.4, 2, 3)
	_foes(GRUNT, 7.6, 8, L[0])
	_gate(10.8, 0, 1)
	_foes(GRUNT, 13.0, 12, L[1])
	_gate_run(14.2, 0, 3)
	_foes(GRUNT, 19.0, 20, 0.0, 6.0)


## Wave 2: the first two parcels. There is time for one, and the last crowd of the wave has the other one by then.
func _special(ids: Array) -> void:
	_gate(3.4, 1, 2)
	_foes(GRUNT, 7.2, 10, L[1])
	_delivery(10.4, ids, [0, 2])
	_foes(GRUNT, 15.2, 12, L[0])
	_foes(GRUNT, 16.0, 10, L[2])
	_gate_run(18.0, 1, 3)
	_foes(GRUNT, 25.5, 20, 0.0, 7.0)


## The order of things matters: the delivery comes early enough for a courier to reach the last and largest crowd. So a wave ends
## with what you refused in the middle of it.
func _wave(ids: Array) -> void:
	var g := Tune.gate(wave)
	var total := Tune.length(wave)
	crowd *= recipe.get("crowd", 1.0)
	var a := _lanes()
	var u := total / 40.0  # stretches the beats of a 40 second wave

	# Opening: a few of them in one lane, people in another.
	_horde(4.6 * u + 1.0, 0.08, L[a[0]])
	_gate(3.6 * u + 0.8, a[1], g)

	# First beat: they come down two lanes, the third has a gate in it.
	_horde(10.4 * u, 0.14, L[a[2]])
	_horde(11.9 * u, 0.09, L[a[0]])
	_gate(9.6 * u, a[1], g)
	if recipe.has("minus") or (wave >= 7 and rng.randf() < 0.35):
		_gate(9.2 * u, a[2], -(g + wave / 3))
	elif rng.randf() < 0.5:
		_gate(9.2 * u, a[2], maxi(g - 1, 1))  # in front of a crowd: take it, or they will
	if recipe.has("coins") or rng.randf() < 0.4:
		_road("coins", 13.8 * u, L[a[1]], {value = 3 + wave / 6})

	# The delivery, with somebody behind it and somebody in the lane that has none.
	var b := _lanes()
	var fork := 16.5 * u
	var twice := recipe.has("twice") and ids.size() >= 4
	if ids.size() > 0:
		_delivery(fork, ids.slice(0, 2) if twice else ids, b)
	if ids.size() >= 3 and not twice:
		_horde(fork + 1.0, 0.12, L[b[0]])
		_horde(fork + 2.6, 0.12, L[b[1]])
	else:
		_horde(fork - 1.0, 0.12, L[b[2]])
		_horde(fork + 1.8, 0.10, L[b[rng.randi() % 2]])
	if recipe.has("walls") or (wave >= 8 and rng.randf() < 0.25):
		var side := -1 if rng.randf() < 0.5 else 1
		_wall(fork - 1.2, fork + 2.2, side)
		if wave >= 11 or recipe.get("walls", 0.0) >= 1.0:
			_wall(fork - 1.2, fork + 2.2, -side)
	_foes(Content.Foe.PIRATE, fork - 3.4, _much("pirates", 7.0), L[b[0]], 5.0)

	# Second beat: whatever this recipe is about.
	var c := _lanes()
	var mid := 25.5 * u
	if twice:
		_delivery(mid - 1.5, ids.slice(2), [c[0], c[2]])
	_horde(mid, 0.14, L[c[0]])
	_horde(mid + 1.2, 0.09, L[c[2]])
	_gate(mid - 1.6, c[1], g + 1)
	var big := _much("brutes", 6.0)
	for i in big:
		_foes(Content.Foe.BRUTE, mid + 1.0 + i * 1.7, 1, L[c[(i + 2) % 3]], 1.0)
	var doors := _much("doormen", 7.0)
	for i in doors:
		var x: float = L[c[i % 3]]
		_foes(Content.Foe.DOORMAN, mid - 1.0 + i * 1.3, 1, x, 1.0)
		_foes(GRUNT, mid - 0.7 + i * 1.3, roundi(crowd * 0.05), x, 1.6)
	for i in _much("barrels", 5.0) * 2:
		_road("barrel", rng.randf_range(7.0, total - 5.0), L[rng.randi() % 3] + rng.randf_range(-0.9, 0.9))
	for i in _much("rollers", 9.0):
		_place({what = "roller", x = L[c[i % 3]]}, mid + 3.5 + i * 5.0, speed + 5.0)
	for i in _much("drummers", 9.0):
		_foes(Content.Foe.DRUMMER, mid + 0.4 + i * 6.0, 1, L[c[i % 3]], 1.0)
	var arms: int = recipe.get("pitchers", 0) + (wave / 7 if recipe.has("pitchers") else 0)
	if wave >= 5:
		arms = maxi(arms, 1 + wave / 12)  # always somebody who makes you move
	for i in arms:
		_foes(Content.Foe.PITCHER, 8.0 * u + i * 6.0 * u, 1, L[rng.randi() % 3] + rng.randf_range(-0.8, 0.8), 1.0)

	# The end: everyone else, over the whole road, with one lane of small gates to be greedy in.
	var last := total - 4.5
	_gate_run(last - 3.2, c[2], 4 + wave / 7, 1 + wave / 10)
	_horde(last - 2.4, 0.09, L[c[1]])
	_horde(last, 0.32, 0.0, 8.2)


## Who comes along because of a parcel on their belt, when it goes from level `had` to `now`. `quick` brings them one after the other,
## for a parcel that arrives in the middle of a wave.
static func extras(id: String, had: int, now: int, from: float, g: RandomNumberGenerator, quick := false) -> Array:
	var out := []
	if id == "chopper":
		if had == 0:
			out.append({what = "copter", by = id, t = from, x = 0.0, d = Battle.FAR})
		return out
	if not EXTRA.has(id):
		return out
	var type: int = EXTRA[id][0]
	for i in int(Content.value(id, "them", now)) - int(Content.value(id, "them", had)):
		out.append({what = "foes", by = id, type = type, n = 1, x = L[g.randi() % 3] + (g.randf_range(-0.8, 0.8) if type != Content.Foe.BRUTE else 0.0), w = 1.0,
			t = from + i * (2.5 if quick else float(EXTRA[id][1])), d = Battle.FAR})
	return out


## The parcel that brings somebody like that along.
static func brought_by(type: int) -> String:
	return EXTRA.keys().filter(func(id: String) -> bool: return EXTRA[id][0] == type)[0]


## What their belt adds to any wave.
func _extras(them: Dictionary) -> void:
	for id: String in them:
		spawns.append_array(extras(id, 0, them[id], 4.0 if id == "chopper" else float(EXTRA.get(id, [0, 0, 0])[2]), rng))


## Boss waves: the boss runs itself; this is what comes with it.
func _boss(id: String, ids: Array) -> void:
	recipe = {}
	var g := Tune.gate(wave)
	_gate(3.4, 0, g)
	_gate(3.4, 2, g)
	match id:
		"forklift":
			_horde(9.0, 0.10, L[1])
			for i in 9:
				_horde(16.0 + i * 8.5, 0.10, L[i % 3])
				_gate(14.0 + i * 8.5, (i + 1) % 3, g)
		"convoy":
			for i in 9:
				_gate(12.0 + i * 9.0, (i * 2) % 3, g + 1)
				_horde(15.0 + i * 9.0, 0.07, L[(i + 1) % 3])
		"carrier":
			for i in 10:
				_gate(12.0 + i * 9.0, (i * 2 + 1) % 3, g + 1)
				_horde(14.0 + i * 8.0, 0.065, L[(i + 2) % 3])
		"sender":
			for i in 13:
				_gate(10.0 + i * 8.0, (i * 2) % 3, g + 2)
				_horde(13.0 + i * 8.0, 0.08, L[(i + 1) % 3])
	if ids.size() > 0:
		_delivery(22.0, ids, _lanes())
