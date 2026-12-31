class_name Battle
extends RefCounted
## One wave, played out. Knows nothing about nodes or drawing: step() moves the world on, the view reads the arrays, and `events`
## tells it what happened. Bots and tests run the same class without a view.
##
## Coordinates: x runs across the road (-HALF to HALF), d is the distance ahead of the squad's line. The squad stays at d = 0 and the
## road comes to it.

const HALF := 4.5
const LANES: Array[float] = [-3.0, 0.0, 3.0]
const FAR := 56.0
const SHOT_SPEED := 42.0

const DRESSED := 24.0  ## whoever is closer than this has no time to put anything on

const MAX_FOES := 460
const MAX_SHOTS := 420
const MAX_PEOPLE := 110
const COURIER_COINS := 1  ## in a courier you shoot down; Clay Pigeon adds to it
const COIN_RUSH := 45.0  ## how much faster a coin that flies to you gets every second
const GIANT := 1.42  ## how much bigger Jumbo Size makes one of them

const CELL := 0.75
const INV := 1.0 / CELL
const COLS := 14
const ROWS := 86
const COL0 := -5.25
const ROW0 := -4.0

enum Kind { GATE, PARCEL, BARREL, WALL, ROLLER, COINS, COURIER, COPTER, BOSS }
## What the view hears about. Each event is an array that starts with one of these.
enum Ev {
	KILL, HIT, CLINK, MISS, LOST, HAT_LOST, JOIN, GATE_YOU, GATE_THEM, GATE_UP, OPENED, UNCLAIMED, DELIVERED, DENIED, STOLEN, DROPPED,
	BOOM, COIN, COIN_GOT, THROW, LAND, SNIPE, BEAM, TRACER, CHAOS, CHAOS_END, CHAOS_READY, WALL_NEAR, ROLLER_NEAR, BOSS, REVIVE, DOLL,
	DOOR, SHOVE, HONK, LAST_STAND, GOLD, CRUSH, BLOCKED, FULL, LENT,
}
const DYNAMITE := 1
const COIN := 2
const DOLL := 4
const REVIVE := 8
const GOLD := 16
const BIG := 32  ## Jumbo Size
const MAIL := 64  ## came along with a parcel, not with the wave (see WavePlan.EXTRA)
const RETURNED := 5  ## the state of a parcel the last boss has thrown back


class Prop:
	extends RefCounted
	var kind: int
	var uid: int
	var x := 0.0
	var d := 0.0
	var hw := 1.0  ## half its width
	var hd := 0.5  ## half its depth
	var hp := 1.0
	var max_hp := 1.0
	var value := 0
	var top := 0  ## a gate's highest number
	var fill := 0.0  ## a gate's way to the next number, 0 to 1
	var need := 1.0
	var id := ""  ## the parcel inside, or a boss part
	var lane := 0
	var t := 0.0
	var state := 0
	var speed := 0.0
	var gone := false
	var holder := 0  ## the uid of the pirate who carries it
	var tough := 1.0  ## a boss part: what their upgrades have made of its health
	var flash := 0.0


var rng := RandomNumberGenerator.new()
var wave := 1
var time := 0.0
var walked := 0.0  ## how far the road has come
var events: Array = []
var quiet := false  ## without a view nobody collects the events

# --- both sides
## The belts, as parcels. Whatever is signed for goes on them at once, in the middle of the wave; Run takes them over afterwards.
var belt: Array = []
var theirs: Array = []
var spare: Array = []  ## signed for with a full belt: it works from your hands, and the Depot finds it a place
var fell: Array = []  ## what has dropped off their belt in this wave
var places := 99
var their_places := 99
var junk := 1
var wrap := 0
var their_extra := 0  ## copies they get on top of what is in the parcel
var borrowed := false  ## Mix-Up: for a while everything on their belt is yours, and they have nothing
var away: Array = []  ## whoever is with you for that while, as spawns: their helicopter, and the people who came along with a parcel
## What the belts amount to, {id: level}.
var you := {}
var them := {}
var stamps := {}
var captain := "pip"
var chaos_level := 0
var base_hp := 2.0
var pace := 11.0  ## the damage a second a squad on schedule deals at this wave; parcels and bosses are measured in it
var road := 4.0

# --- the squad
var move := 0.0  ## input, -1 to 1
var squad_x := 0.0
var squad_v := 0.0
var squad_r := 0.5
var x_min := -HALF + 0.35
var x_max := HALF - 0.35
var room := 25  ## how many people the squad can hold; the rest leave coins
var own_room := 25  ## the same without a Family Tent
var housed := 0  ## people a Family Tent has brought along in this wave
var sn := 0
var sx := PackedFloat32Array()
var sd := PackedFloat32Array()
var scool := PackedFloat32Array()
var sborn := PackedFloat32Array()
var shp := PackedInt32Array()
var shat := PackedInt32Array()
var smini := PackedInt32Array()
var sfire := PackedFloat32Array()  ## seconds until a burning one falls, 0 = not burning
var slow_t := 0.0
var shove_t := 0.0
var guard := 0  ## hits that cost nobody (captain, muscle, box fort)
var muscle := 0  ## hits the big guy in front still takes
var muscle_used := 0
var back := PackedFloat32Array()  ## people on their way back up
var spin := 0  ## counts shots, for rockets
var immune := 0.0
var last_stand := 0.0
var last_stand_used := false
var breath := 0.0
var breath_used := false
var recent_losses := PackedFloat32Array()
var snipe_t := 0.0
var copter_t := 0.0
var copter_x := 0.0

# --- the horde
var fn := 0
var fx := PackedFloat32Array()
var fd := PackedFloat32Array()
var fhp := PackedFloat32Array()
var fmax := PackedFloat32Array()
var fr := PackedFloat32Array()
var fwalk := PackedFloat32Array()
var fhome := PackedFloat32Array()
var fslow := PackedFloat32Array()
var fburn := PackedFloat32Array()
var fflash := PackedFloat32Array()
var fboost := PackedFloat32Array()
var ft := PackedFloat32Array()
var fphase := PackedFloat32Array()
var ftype := PackedInt32Array()
var ftouch := PackedInt32Array()
var fhat := PackedInt32Array()
var fflags := PackedInt32Array()
var fstate := PackedInt32Array()
var fuid := PackedInt32Array()
var fdead := PackedInt32Array()
var faim := PackedFloat32Array()
var ftough := PackedFloat32Array()  ## what their upgrades have made of its health, 1 for nothing

# --- shots
var bn := 0
var bx := PackedFloat32Array()
var bd := PackedFloat32Array()
var bvx := PackedFloat32Array()
var bdmg := PackedFloat32Array()
var bleft := PackedFloat32Array()
var bkind := PackedInt32Array()  ## 0 plain, 1 lucky, 2 rocket
var bpierce := PackedInt32Array()
var bbounce := PackedInt32Array()
var blast := PackedInt32Array()
var bdrawn := PackedInt32Array()  ## 1 for a shot their Magnet has got hold of

var props: Array[Prop] = []
var coins: Array = []  ## [x, d, vx, vd, value, age, rush]; rush is how fast it flies to you, 0 while it lies on the road
var lobs: Array = []  ## {x0, d0, x, d, t, time, r, take, rocket, bounce, track}
var booms: Array = []  ## {t, x, d, r, dmg, people, source}
var goose := {}
var boss: Boss = null

# --- the Special
var meter := 0.0
var meter_need := 60.0
var chaos_t := 0.0
var chaos_len := 6.0
var air_t := 0.0

# --- the plan and the outcome
var plan := {}
var _next := 0
var _spawns: Array = []
var done := false
var won := false
var end_t := 0.0
var kills := 0
var lost := 0
var purse := 0
var signed: Array = []
var delivered: Array = []
var denied: Array = []
var taken := {}  ## parcels a thief has lifted off your belt; shot down in time, they come back
var first_gate := true
var _uid := 1
var _tick := 0
var _biggest := 0.4
var _head := PackedInt32Array()
var _nxt := PackedInt32Array()
var _blockers: Array[Prop] = []
var _joined_by_offer := 0

# --- worked out from the belts in tune()
var run_speed := 8.2
var fire_rate := 1.0
var power := 1.0
var per_head := 0.0
var luck := 0.0
var pierce := 0
var bounce := 0
var rocket_every := 0
var ignite := 0.0
var chill := 0.0
var shoving := 1.0
var reach := 27.0
var gate_bonus := 0.0
var gate_plus := 0
var body := 1  ## hits one of your people takes
var your_hats := 0.0
var h_speed := 1.0
var h_hp := 1.0
var h_count := 1.0
var h_extra := 0
var h_hats := 0.0
var h_dynamite := 0.0
var h_party := 0.0
var h_dolls := 0.0
var h_revive := 0.0
var h_dodge := 0.0
var h_pull := 0.0
var h_crowd := 0.0
var h_rate := 1.0
var blast_size := 1.0


## setup: {wave, people, belt, theirs, places, their_places, junk, wrap, their_extra, captain, stamps, chaos, meter, plan, seed}. All but
## `plan` have defaults; tools may pass `you` and `them` as {id: level} instead of belts.
func _init(setup: Dictionary) -> void:
	wave = setup.get("wave", 1)
	belt = setup.get("belt", _as_belt(setup.get("you", {}))).duplicate(true)
	theirs = setup.get("theirs", _as_belt(setup.get("them", {}))).duplicate(true)
	for key: String in ["places", "their_places", "junk", "wrap", "their_extra"]:
		if setup.has(key):
			set(key, setup[key])
	captain = setup.get("captain", "pip")
	stamps = setup.get("stamps", {})
	chaos_level = setup.get("chaos", 0)
	meter = setup.get("meter", 0.0)
	rng.seed = setup.get("seed", 1)
	own_room = setup.get("room", 25)
	plan = setup.plan
	base_hp = Tune.foe_hp(wave)
	pace = Tune.pace(wave)
	road = Content.ZONES[Content.zone(wave)].speed
	for a: PackedFloat32Array in [fx, fd, fhp, fmax, fr, fwalk, fhome, fslow, fburn, fflash, fboost, ft, fphase, faim, ftough]:
		a.resize(MAX_FOES)
	for a: PackedInt32Array in [ftype, ftouch, fhat, fflags, fstate, fuid, fdead, _nxt]:
		a.resize(MAX_FOES)
	for a: PackedFloat32Array in [bx, bd, bvx, bdmg, bleft]:
		a.resize(MAX_SHOTS)
	for a: PackedInt32Array in [bkind, bpierce, bbounce, blast, bdrawn]:
		a.resize(MAX_SHOTS)
	for a: PackedFloat32Array in [sx, sd, scool, sborn, sfire]:
		a.resize(MAX_PEOPLE)
	for a: PackedInt32Array in [shp, shat, smini]:
		a.resize(MAX_PEOPLE)
	_head.resize(COLS * ROWS)
	_add_up()
	meter_need = Tune.meter(wave) / (1.0 + stamp("overtime") / 100.0) / (1.6 if captain == "mix" else 1.0)
	chaos_len = Content.CAPTAINS[captain].chaos
	guard = (4 if captain == "moose" else 0) + int(stamp("box_fort")) * belt.filter(func(p: Dictionary) -> bool: return p.id == "empty").size()
	muscle = int(mine("muscle"))
	housed = int(mine("tent"))
	var here: int = setup.get("people", 3)
	_join(maxi(mini(here + housed, room), here), 0.0, 0.0, true)
	_spawns = plan.spawns.duplicate()
	if plan.has("boss"):
		boss = Boss.make(plan.boss, self)
	if you.has("goose"):
		_new_goose(0, int(mine("goose")))
	elif them.has("goose"):
		_new_goose(1, int(yours("goose")))


static func _as_belt(levels: Dictionary) -> Array:
	return levels.keys().map(func(id: String) -> Dictionary: return Belts.parcel(id, levels[id]))


func _new_goose(side: int, bites: int) -> void:
	if goose.is_empty() or goose.left <= 0:
		goose = {x = 1.0 - side, d = 9.0 if side == 0 else 40.0, left = bites, t = 0.0, side = side, on = false}
	else:
		goose.left += bites


# --- the belts ----------------------------------------------------------------------------------------------------------------------

## What works for you: the belt without what a thief has got hold of, and what you hold in your hands.
func _held() -> Array:
	return belt.filter(func(p: Dictionary) -> bool: return not taken.has(p.id)) + spare


## A side's parcels as their labels tell them, by name (see Belts.counted). During a Mix-Up what the enemy has comes on top of yours.
func counted(side: String) -> Dictionary:
	var out := {}
	for p: Dictionary in Belts.counted(_held(), theirs, wrap) if side == "you" else Belts.counted(theirs, _held()):
		if borrowed and side == "you":
			p.plus = maxi(int(you.get(p.id, 0)) - p.lv, p.plus)
		out[p.id] = p
	return out


## What is on their belt, whoever it works for at the moment.
func _theirs() -> Dictionary:
	return Belts.effective(theirs, _held())


func _add_up() -> void:
	you = Belts.effective(_held(), theirs, wrap)
	them = _theirs()
	if borrowed:
		for id: String in them:
			you[id] = int(you.get(id, 0)) + int(them[id])
		them = {}
	tune()


## The belts have changed in the middle of the wave: everybody who can puts on what is new. `dress` is false when they only get back
## what they had.
func _change(dress := true) -> void:
	var was := you
	var were := them
	var h := {hats = your_hats, body = body, muscle = mine("muscle")}
	var o := {hats = h_hats, dynamite = h_dynamite, party = h_party, dolls = h_dolls, revive = h_revive, hp = h_hp}
	_add_up()
	# Yours, at once.
	if your_hats > h.hats:
		for i in sn:
			if smini[i] == 1:
				continue
			if shat[i] == 0 and _new(minf(h.hats, 1.0), minf(your_hats, 1.0)):
				shat[i] = 1
			if shat[i] == 1 and _new(maxf(h.hats - 1.0, 0.0), your_hats - 1.0):
				shat[i] = 2
	if body != h.body:
		_rebody()
	muscle = maxi(int(mine("muscle")) - muscle_used, 0)
	var moving_in := int(mine("tent")) - housed
	if moving_in > 0:
		housed += moving_in
		var came := _join(moving_in, squad_x, -1.0)
		if came > 0:
			say([Ev.JOIN, came, squad_x, 0.5, "tent"])
	if you.has("goose") and not was.has("goose"):
		if borrowed and goose.get("left", 0) > 0:
			goose.side = 0  # theirs, with the bites it has left
		else:
			_new_goose(0, int(mine("goose")))
	# Theirs: whoever is still far away puts it on, and everyone who comes after them.
	if not dress:
		return
	if them.has("goose") and not were.has("goose"):
		_new_goose(1, int(yours("goose")))
	for i in fn:
		if fdead[i] == 1 or fd[i] < DRESSED or ftype[i] == Content.Foe.THIEF:
			continue
		if _new(o.hats, h_hats):
			fhat[i] = 1
		if _new(o.dynamite, h_dynamite):
			fflags[i] |= DYNAMITE
		if _new(o.dolls, h_dolls):
			fflags[i] |= DOLL
		if _new(o.revive, h_revive):
			fflags[i] |= REVIVE
		if _new(o.party, h_party):
			fflags[i] |= COIN
		if h_hp > o.hp:
			fhp[i] *= h_hp / o.hp
			fmax[i] *= h_hp / o.hp
			ftough[i] *= h_hp / o.hp


## Does somebody without it have it now, after its share went from `a` to `b`?
func _new(a: float, b: float) -> bool:
	return b > a and rng.randf() < (b - a) / maxf(1.0 - a, 0.01)


## Jumbo Size came or went: two step into one, or one becomes two.
func _rebody() -> void:
	var i := 0
	if body == 2:
		while i < sn - 1:
			if smini[i] == 0 and shp[i] == 1 and smini[sn - 1] == 0:
				shp[i] = 2
				_remove_person(sn - 1)
			i += 1
	else:
		for j in range(sn - 1, -1, -1):
			if shp[j] == 2 and sn < MAX_PEOPLE:
				shp[j] = 1
				sx[sn] = sx[j]
				sd[sn] = sd[j]
				scool[sn] = rng.randf() * 0.2
				sborn[sn] = time
				shp[sn] = 1
				shat[sn] = 0
				smini[sn] = 0
				sfire[sn] = 0.0
				sn += 1
	_measure()


## Yours now. A parcel's first wave is the next one, whenever in this one it came.
func _sign_for(id: String, lv: int) -> void:
	signed.append(id)
	var known := Belts.find(belt, id) >= 0
	if not Belts.put(belt, places, id, lv):
		Belts.put(spare, 99, id, lv)
	elif not known:
		belt[-1].age = -1
	if id == "empty":
		guard += int(stamp("box_fort"))
	_change()


## Theirs now. `alone`: nobody comes along with it.
func _deliver(id: String, lv: int, alone := false) -> void:
	delivered.append(id)
	var had: int = _theirs().get(id, 0)
	fell.append_array(Belts.push(theirs, their_places, id, lv, junk))
	theirs[-1].age = -1
	_change()
	# People who come by mail are on their way at once.
	var now: int = _theirs().get(id, 0)
	if now > had and not alone:
		_more(WavePlan.extras(id, had, now, time + 0.5, rng, true))


## Adds spawns to the ones still to come.
func _more(spawns: Array) -> void:
	for s: Dictionary in spawns:
		var at := _next
		while at < _spawns.size() and _spawns[at].t < s.t:
			at += 1
		_spawns.insert(at, s)


## Your number for a parcel, 0 without it.
func mine(id: String) -> float:
	return Content.value(id, "you", you.get(id, 0))


## Their number for a parcel, 0 without it.
func yours(id: String) -> float:
	return Content.value(id, "them", them.get(id, 0))


func stamp(id: String) -> float:
	var lv: int = stamps.get(id, 0)
	return float(Content.STAMPS[id].you[lv - 1]) if lv > 0 else 0.0


## Turns what is on the two belts into numbers.
func tune() -> void:
	run_speed = 8.2 * (1.0 + mine("coffee") / 100.0) * (1.0 + stamp("light_feet") / 100.0) * (1.3 if captain == "dash" else 1.0)
	fire_rate = (1.0 + mine("coffee") / 100.0) * (1.0 + stamp("quick_hands") / 100.0)
	power = (1.0 + mine("weights") / 100.0) * (1.0 + mine("bricks") / 100.0) * (1.0 + stamp("sure_shot") / 100.0)
	if you.has("bricks"):
		run_speed *= 0.86
		fire_rate *= 0.86
	per_head = mine("megaphone") / 100.0
	luck = mine("clover") / 100.0
	pierce = int(mine("needles"))
	bounce = int(mine("rubber"))
	rocket_every = int(mine("fireworks"))
	ignite = mine("sauce") / 100.0
	chill = mine("ice") / 100.0
	shoving = maxf(mine("gloves"), 1.0)
	reach = 27.0 * (1.0 + stamp("long_reach") / 100.0)
	gate_bonus = mine("flyers") / 100.0
	gate_plus = -1 if chaos_level >= 5 else 0
	your_hats = mine("hats") / 100.0  # above 1 some wear two
	room = mini(own_room + int(mine("tent")), MAX_PEOPLE)
	body = 2 if you.has("jumbo") else 1
	if body == 2:
		power *= 1.0 + mine("jumbo") / 100.0
	blast_size = 1.33 if captain == "fuse" else 1.0

	h_speed = (1.0 + yours("coffee") / 100.0) * (0.82 if them.has("bricks") else 1.0)
	h_rate = 1.0 + yours("coffee") / 50.0
	h_hp = (1.0 + yours("weights") / 100.0) * (1.0 + yours("bricks") / 100.0)
	h_count = (1.0 + yours("flyers") / 100.0) * (1.0 - yours("chain") / 100.0)
	if chaos_level >= 8:
		h_count *= 1.15
	if them.has("jumbo"):
		h_hp *= 1.0 + yours("jumbo") / 100.0
		h_count *= 0.5
	h_extra = int(yours("tent"))
	h_hats = yours("hats") / 100.0
	h_dynamite = yours("dynamite") / 100.0
	h_party = yours("party") / 100.0
	h_dolls = yours("dolls") / 100.0
	h_revive = yours("bandage") / 100.0
	h_dodge = yours("clover") / 100.0
	h_pull = yours("magnet") / 100.0
	h_crowd = yours("megaphone") / 100.0


func say(event: Array) -> void:
	if not quiet:
		events.append(event)


## The number over the squad.
func people() -> int:
	var n := 0
	for i in sn:
		n += shp[i]
	return n


# --- one step -----------------------------------------------------------------------------------------------------------------------

func step(dt: float) -> void:
	if done:
		return
	_tick += 1
	time += dt
	var world := dt  # their time; Rush Order and Deep Breath slow it
	if chaos_t > 0.0 and captain == "dash":
		world *= 0.15
	if breath > 0.0:
		breath -= dt
		world *= 0.08
	_spawn()
	_chaos(dt)
	_squad(dt)
	var scroll := road * world
	if chaos_t > 0.0 and captain == "moose":
		scroll += 13.0 * dt
	walked += scroll
	_props(world, scroll)
	_grid()
	_foes(world, scroll)
	_fire(dt)
	_shots(dt)
	_helpers(dt, scroll)
	_lobs(world)
	_booms(dt)
	_coins(dt, scroll)
	if boss:
		boss.step(world)
	_sweep()
	_finish(dt)


func _spawn() -> void:
	while _next < _spawns.size() and _spawns[_next].t <= time:
		var s: Dictionary = _spawns[_next]
		_next += 1
		if borrowed and s.has("by"):
			away.append(s.duplicate())
			continue
		match s.what:
			"foes": spawn_group(s)
			"gate": add_gate(s.x, s.d, s.value, s.get("top", 0))
			"parcel": add_parcel(s.x, s.d, s.id)
			"barrel": add_prop(Kind.BARREL, s.x, s.d, 0.46, 0.46, pace * 0.12)
			"coins": add_prop(Kind.COINS, s.x, s.d, 0.7, 0.45, pace * 0.9).value = s.value
			"wall":
				var w := add_prop(Kind.WALL, s.x, s.d + s.len * 0.5, 0.12, s.len * 0.5, 1.0)
				w.value = 1
			"roller":
				var r := add_prop(Kind.ROLLER, s.x, s.d, 1.35, 0.8, 1.0)
				r.speed = 5.0
				say([Ev.ROLLER_NEAR, s.x])
			"copter": add_copter(s.x, s.d, s.get("left", 1.0))


func add_prop(kind: int, x: float, d: float, hw: float, hd: float, hp: float) -> Prop:
	var p := Prop.new()
	p.kind = kind
	p.uid = _uid
	_uid += 1
	p.x = x
	p.d = d
	p.hw = hw
	p.hd = hd
	p.hp = hp
	p.max_hp = hp
	p.lane = clampi(int(roundf(x / 3.0)) + 1, 0, 2)
	props.append(p)
	return p


func add_gate(x: float, d: float, value: int, top := 0) -> Prop:
	var p := add_prop(Kind.GATE, x, d, 1.32, 0.12, 1.0)
	p.value = value
	p.top = top if top != 0 else Tune.gate_top(value, wave)
	p.need = Tune.gate_need(wave) * (0.55 if captain == "pip" else 1.0)
	return p


func add_parcel(x: float, d: float, id: String, lv := 0) -> Prop:
	var hp := Tune.parcel_hp(wave)
	hp *= (1.2 if chaos_level >= 2 else 1.0) * (1.0 - stamp("opener") / 100.0)
	var p := add_prop(Kind.PARCEL, x, d, 1.02, 0.6, maxf(hp, 6.0))
	p.id = id
	p.value = lv if lv > 0 else int(Content.ZONES[Content.zone(wave)].stack)
	return p


## `left` is the share of its health it still has.
func add_copter(x := 0.0, d := FAR, left := 1.0) -> void:
	var p := add_prop(Kind.COPTER, x, d, 0.8, 0.8, pace * 5.0)
	p.hp *= left
	p.t = 2.0


## A group of foes: {type, n, x, w (width), d, shape}. The horde's parcels decide how many really come and what they wear. Whoever comes
## along with one says `by` which, and after a Mix-Up what is `left` of their health, how many they still `touch` and the `state` they were in.
func spawn_group(s: Dictionary) -> void:
	var type: int = s.type
	var n: int = s.n
	if type == Content.Foe.GRUNT:
		n += h_extra
	if type == Content.Foe.GRUNT or type == Content.Foe.RUNNER:
		n = maxi(1, roundi(n * h_count))
	var stats: Dictionary = Content.FOES[type]
	var w: float = s.get("w", 2.6)
	var gap: float = float(stats.r) * (2.15 if type != Content.Foe.RUNNER else 3.0) * (1.4 if them.has("jumbo") else 1.0)
	var across := maxi(1, int(w / gap))
	if s.get("file", false):
		across = mini(across, 2)
	for i in n:
		var row := i / across
		var in_row := mini(across, n - row * across)
		var x: float = s.x + (float(i % across) - (in_row - 1) * 0.5) * gap + rng.randf_range(-0.08, 0.08)
		var j := add_foe(type, x, s.d + row * gap * 0.95 + rng.randf_range(-0.12, 0.12))
		if j >= 0 and s.has("by"):
			fflags[j] |= MAIL
			fhp[j] *= s.get("left", 1.0)
			ftouch[j] = s.get("touch", ftouch[j])
			fstate[j] = s.get("state", 0)


func add_foe(type: int, x: float, d: float, minor := false) -> int:
	if fn >= MAX_FOES:
		return -1
	var stats: Dictionary = Content.FOES[type]
	var i := fn
	fn += 1
	fx[i] = clampf(x, -HALF + 0.3, HALF - 0.3)
	fd[i] = d
	var hp: float = base_hp * float(stats.hp) * h_hp
	if chaos_level >= 8 and type != Content.Foe.THIEF:
		hp *= 1.05
	fhp[i] = hp
	fmax[i] = hp
	var plain := type == Content.Foe.GRUNT or type == Content.Foe.RUNNER
	var big := GIANT if them.has("jumbo") and plain else 1.0
	fr[i] = float(stats.r) * big
	_biggest = maxf(_biggest, fr[i])
	fwalk[i] = float(stats.walk) * rng.randf_range(0.92, 1.08)
	fhome[i] = fx[i]
	fslow[i] = 0.0
	fburn[i] = 0.0
	fflash[i] = 0.0
	fboost[i] = 0.0
	ft[i] = rng.randf_range(0.4, 1.6)
	fphase[i] = rng.randf()
	faim[i] = 0.0
	ftough[i] = h_hp if type != Content.Foe.THIEF else 1.0
	ftype[i] = type
	ftouch[i] = int(stats.touch) * (2 if big > 1.0 else 1)
	fhat[i] = 1 if rng.randf() < h_hats and type != Content.Foe.THIEF else 0
	var flags := 0
	if not minor and type != Content.Foe.THIEF:
		if rng.randf() < h_dynamite:
			flags |= DYNAMITE
		if rng.randf() < h_dolls:
			flags |= DOLL
		if rng.randf() < h_revive:
			flags |= REVIVE
	if rng.randf() < h_party:
		flags |= COIN
	if big > 1.0:
		flags |= BIG
	fflags[i] = flags
	fstate[i] = 0
	fuid[i] = _uid
	_uid += 1
	fdead[i] = 0
	return i


# --- the squad ----------------------------------------------------------------------------------------------------------------------

## Adds people, as many as there is room for, and returns how many that were. With Jumbo Size one body holds two of them. Whoever is there
## at the start stays, even if the room for them is gone.
func _join(n: int, x := 0.0, d := 0.0, at_start := false) -> int:
	if not at_start:
		n = clampi(n, 0, maxi(room - people(), 0))
	for k in n:
		if body == 2 and sn > 0 and shp[sn - 1] == 1 and smini[sn - 1] == 0:
			shp[sn - 1] = 2
			continue
		if sn >= MAX_PEOPLE:
			break
		var i := sn
		sn += 1
		var slot := _slot(i)
		sx[i] = squad_x + slot.x if at_start else x + rng.randf_range(-0.8, 0.8)
		sd[i] = slot.y if at_start else d + rng.randf_range(-0.2, 0.6)
		scool[i] = rng.randf() * 0.4
		sborn[i] = time if not at_start else -9.0
		shp[i] = 1
		smini[i] = 0
		sfire[i] = 0.0
		shat[i] = _part(your_hats)
	_measure()
	return n


## Where the i-th of the squad stands: a sunflower pattern, so it fills from the middle and has no gaps at any size.
func _slot(i: int) -> Vector2:
	var r := 0.37 * sqrt(i + 0.05) * (1.32 if body == 2 else 1.0)
	var a := i * 2.399963
	return Vector2(cos(a) * r, sin(a) * r * 0.86)


func _measure() -> void:
	squad_r = 0.37 * sqrt(maxf(sn - 1, 0.0)) * (1.32 if body == 2 else 1.0) + 0.3


func _squad(dt: float) -> void:
	# Dividers beside the squad decide how far it can go.
	x_min = -HALF + 0.35
	x_max = HALF - 0.35
	for p in props:
		if p.kind == Kind.WALL and p.d - p.hd < 0.9 and p.d + p.hd > -0.7:
			if squad_x < p.x:
				x_max = minf(x_max, p.x - 0.35)
			else:
				x_min = maxf(x_min, p.x + 0.35)
	var slow := 1.0
	if slow_t > 0.0:
		slow_t -= dt
		slow = 1.0 - yours("ice") / 100.0
	var want := clampf(move, -1.0, 1.0) * run_speed * slow
	if shove_t > 0.0:
		shove_t -= dt
		want = squad_v * 0.9
	squad_v = move_toward(squad_v, want, (95.0 if absf(want) < absf(squad_v) else 72.0) * dt)
	squad_x += squad_v * dt
	if squad_x < x_min or squad_x > x_max:
		squad_x = clampf(squad_x, x_min, x_max)
		squad_v = 0.0

	# In a narrow lane the crowd stretches out behind its captain. The same goes for danger: whoever leads them clear of the
	# stripes takes everyone along, however many they are.
	var left := (x_min if x_min > -HALF + 0.4 else -HALF + 0.35) - 0.12
	var right := (x_max if x_max < HALF - 0.4 else HALF - 0.35) + 0.12
	if boss:
		for w: Dictionary in boss.warnings:
			if squad_x > w.x + w.w * 0.8:
				left = maxf(left, w.x + w.w + 0.1)
			elif squad_x < w.x - w.w * 0.8:
				right = minf(right, w.x - w.w - 0.1)
	for p in props:
		if p.kind == Kind.ROLLER and p.d < 20.0 and p.d > -2.5:
			if squad_x > p.x + p.hw * 0.8:
				left = maxf(left, p.x + p.hw + 0.1)
			elif squad_x < p.x - p.hw * 0.8:
				right = minf(right, p.x - p.hw - 0.1)
	if right - left < 1.2:
		var mid := clampf(squad_x, left, right) if right > left else squad_x
		left = mid - 0.6
		right = mid + 0.6
	var room := (right - left) * 0.5
	var squeeze := minf(1.0, room / maxf(squad_r, 0.01))
	var stretch := minf(1.0 / squeeze, 2.2)
	var middle := clampf(squad_x, left + minf(squad_r * squeeze, room), right - minf(squad_r * squeeze, room)) if squeeze < 1.0 else squad_x
	for i in sn:
		var slot := _slot(i)
		var tx := clampf(middle + slot.x * squeeze, left, right)
		if i == 0:
			tx = squad_x
		var follow := 1.0 - exp(-(20.0 - minf(i, 60) * 0.16) * dt)
		sx[i] = clampf(sx[i] + (tx - sx[i]) * follow, left, right)
		sd[i] += (slot.y * stretch - sd[i]) * follow
		if sfire[i] > 0.0:
			sfire[i] -= dt
			if sfire[i] <= 0.0:
				sfire[i] = 0.0
				if shp[i] > 0:
					_hit_person(i, "fire")
					break  # the arrays have moved
	if immune > 0.0:
		immune -= dt
	if last_stand > 0.0:
		last_stand -= dt
	for i in range(back.size() - 1, -1, -1):
		back[i] -= dt
		if back[i] <= 0.0:
			back.remove_at(i)
			_join(1, squad_x, -1.0)
			say([Ev.REVIVE, squad_x, -1.0, true])


## One hit lands on person i. True if somebody fell.
func _hit_person(i: int, how: String) -> bool:
	if immune > 0.0 or last_stand > 0.0 or done:
		return false
	if chaos_t > 0.0 and captain == "moose":
		return false
	if guard > 0 and how != "gate":
		guard -= 1
		say([Ev.BLOCKED, sx[i], sd[i]])
		return false
	if shat[i] > 0 and how != "gate":
		shat[i] -= 1
		say([Ev.HAT_LOST, sx[i], sd[i]])
		return false
	if i == 0 and sn > 1:
		i = 1 + rng.randi() % mini(sn - 1, 6)  # the captain falls last
	shp[i] -= 1
	lost += 1
	var x := sx[i]
	var d := sd[i]
	if shp[i] > 0:
		say([Ev.HAT_LOST, x, d])
		return false
	var mini_one := smini[i] == 1
	_remove_person(i)
	say([Ev.LOST, x, d, how])
	if how == "gate":
		return true
	recent_losses.append(time)
	if not mini_one:
		if rng.randf() < mine("dynamite") / 100.0:
			booms.append({t = 0.05, x = x, d = d + 0.6, r = 1.9, dmg = base_hp * 0.8, people = 0, source = "ours"})
		if you.has("party"):
			for k in int(mine("party")):
				drop_coin(x, d + 0.5, 1)
		var small := _part(mine("dolls") / 100.0)
		if small > 0 and sn < MAX_PEOPLE:
			for k in small:
				var j := sn
				_join(1, x, d)
				if sn > j:
					smini[j] = 1
					shp[j] = 1
					shat[j] = 0
					say([Ev.DOLL, x, d, true])
		elif rng.randf() < mine("bandage") / 100.0:
			back.append(1.6)
	for k in int(yours("offers")):
		if add_foe(Content.Foe.GRUNT, x + rng.randf_range(-0.8, 0.8), FAR + k * 0.7, true) >= 0:
			say([Ev.STOLEN, x, d, "person"])
	if them.has("ice"):
		slow_t = 2.0
	if sn == 0:
		return true
	if rng.randf() < yours("sauce") / 100.0 and how != "fire":
		var j := rng.randi() % sn
		if j > 0 or sn == 1:
			sfire[j] = 0.8
	if stamps.has("deep_breath") and not breath_used:
		while recent_losses.size() > 0 and recent_losses[0] < time - 1.0:
			recent_losses.remove_at(0)
		if recent_losses.size() >= 5:
			breath = stamp("deep_breath")
			breath_used = true
			say([Ev.CHAOS, "breath"])
	if sn == 1 and stamps.has("last_stand") and not last_stand_used:
		last_stand_used = true
		last_stand = stamp("last_stand")
		say([Ev.LAST_STAND])
	return true


func _remove_person(i: int) -> void:
	sn -= 1
	if i != sn:
		sx[i] = sx[sn]
		sd[i] = sd[sn]
		scool[i] = scool[sn]
		sborn[i] = sborn[sn]
		shp[i] = shp[sn]
		shat[i] = shat[sn]
		smini[i] = smini[sn]
		sfire[i] = sfire[sn]
	_measure()


## A hit from ahead that may be stopped by Muscle. True if it is used up.
func _take(i: int, how: String) -> void:
	if muscle > 0 and how != "fire":
		muscle -= 1
		muscle_used += 1
		say([Ev.BLOCKED, squad_x, squad_r + 0.9])
		return
	_hit_person(i, how)
	if sn > 0 and rng.randf() < yours("needles") / 100.0:
		_hit_person(rng.randi() % sn, how)


## Shots a second for a squad of n. Grows more slowly than n: the design's brake on snowballs and on death spirals.
static func volley(n: float) -> float:
	return 4.2 * pow(n, 0.55)


func _fire(dt: float) -> void:
	if sn == 0:
		return
	var rate := volley(sn) / sn * fire_rate
	if slow_t > 0.0:
		rate *= 1.0 - yours("ice") / 100.0
	if chaos_t > 0.0 and captain == "pip":
		rate *= 3.0
	if last_stand > 0.0:
		rate *= 5.0
	var hit := power * (1.0 + per_head * people())
	var wait := 1.0 / rate
	for i in sn:
		scool[i] -= dt
		if scool[i] > 0.0:
			continue
		scool[i] = maxf(scool[i] + wait * rng.randf_range(0.9, 1.1), 0.0)
		if bn >= MAX_SHOTS:
			continue
		var b := bn
		bn += 1
		bx[b] = sx[i]
		bd[b] = sd[i] + 0.45
		bvx[b] = rng.randf_range(-0.35, 0.35)
		bdmg[b] = hit * (0.5 if smini[i] == 1 else 1.0)
		bleft[b] = reach
		bkind[b] = 0
		bpierce[b] = pierce
		bbounce[b] = bounce
		blast[b] = 0
		bdrawn[b] = 1 if h_pull > 0.0 and rng.randf() < h_pull else 0
		spin += 1
		if rocket_every > 0 and spin % rocket_every == 0:
			bkind[b] = 2
		elif luck > 0.0 and rng.randf() < luck:
			bkind[b] = 1
			bdmg[b] *= 3.0


# --- shots --------------------------------------------------------------------------------------------------------------------------

func _shots(dt: float) -> void:
	_blockers.clear()
	for p in props:
		if p.gone or p.holder > 0:
			continue
		match p.kind:
			Kind.GATE:
				if p.value < p.top and p.d > 0.6:
					_blockers.append(p)
			Kind.PARCEL, Kind.BARREL, Kind.COINS, Kind.COPTER:
				if p.d > 0.4:
					_blockers.append(p)
			Kind.COURIER:
				if p.d > 0.8:
					_blockers.append(p)
			Kind.BOSS:
				if p.state != 9:
					_blockers.append(p)
	var move_d := SHOT_SPEED * dt
	var wide := _biggest + 0.12
	var b := bn - 1
	while b >= 0:
		var x := bx[b]
		var d := bd[b]
		if bdrawn[b] == 1 and (b + _tick) % 3 == 0:
			bvx[b] = _pull(x, d, bvx[b])
		x += bvx[b] * dt
		var nd := d + move_d
		bx[b] = x
		bd[b] = nd
		bleft[b] -= move_d
		var spent := bleft[b] <= 0.0 or x < -HALF - 0.6 or x > HALF + 0.6
		if not spent:
			for p in _blockers:
				if absf(x - p.x) < p.hw and nd > p.d - p.hd and d < p.d + p.hd and not p.gone:
					if bkind[b] == 2:
						_rocket(x, p.d - p.hd, bdmg[b])
					_hit_prop(p, bdmg[b])
					spent = true
					break
		if not spent:
			# The nearest foe on the way that this shot has not been through yet.
			var r0 := maxi(int((d - wide - ROW0) * INV), 0)
			var r1 := mini(int((nd + wide - ROW0) * INV), ROWS - 1)
			var c0 := maxi(int((x - wide - COL0) * INV), 0)
			var c1 := mini(int((x + wide - COL0) * INV), COLS - 1)
			var best := -1
			var best_d := 1e9
			for r in range(r0, r1 + 1):
				for c in range(c0, c1 + 1):
					var j := _head[r * COLS + c]
					while j >= 0:
						var rr := fr[j] + 0.1
						var fdj := fd[j]
						if fdj < best_d and fdj - rr < nd and fdj + rr > d and absf(fx[j] - x) < rr and fdead[j] == 0 and fuid[j] != blast[b]:
							best = j
							best_d = fdj
						j = _nxt[j]
			if best >= 0:
				spent = _strike(b, best)
		if spent:
			bn -= 1
			if b != bn:
				bx[b] = bx[bn]
				bd[b] = bd[bn]
				bvx[b] = bvx[bn]
				bdmg[b] = bdmg[bn]
				bleft[b] = bleft[bn]
				bkind[b] = bkind[bn]
				bpierce[b] = bpierce[bn]
				bbounce[b] = bbounce[bn]
				blast[b] = blast[bn]
				bdrawn[b] = bdrawn[bn]
		b -= 1


## Their Magnet: bends a shot towards the closest of them ahead.
func _pull(x: float, d: float, vx: float) -> float:
	var r := clampi(int((d + 3.0 - ROW0) * INV), 0, ROWS - 1)
	var best := 9.0
	for rr in range(r - 2, mini(r + 3, ROWS)):
		if rr < 0:
			continue
		for c in range(clampi(int((x - 1.6 - COL0) * INV), 0, COLS - 1), clampi(int((x + 1.6 - COL0) * INV), 0, COLS - 1) + 1):
			var j := _head[rr * COLS + c]
			if j >= 0 and absf(fx[j] - x) < absf(best):
				best = fx[j] - x
	if best > 8.0:
		return vx * 0.9
	return clampf(vx + signf(best) * 2.4, -4.5, 4.5)


## Shot b meets foe j. True if the shot is used up.
func _strike(b: int, j: int) -> bool:
	if bkind[b] == 2:
		_rocket(bx[b], fd[j], bdmg[b])
		return true
	var hit_uid := fuid[j]
	hurt(j, bdmg[b], bkind[b] == 1)
	if bpierce[b] > 0:
		bpierce[b] -= 1
		bdmg[b] *= 0.85
		blast[b] = hit_uid
		return false
	if bbounce[b] > 0:
		bbounce[b] -= 1
		bdmg[b] *= 0.65
		blast[b] = hit_uid
		var next := _neighbour(j, 2.6)
		if next < 0:
			return true
		# Straight into the next one: it keeps flying ahead, so the drift is worked out from how far that one is away.
		var ahead := maxf(fd[next] - fd[j], 0.35)
		bvx[b] = clampf((fx[next] - fx[j]) * SHOT_SPEED / ahead, -90.0, 90.0)
		bd[b] = fd[j]
		bx[b] = fx[j]
		bleft[b] = minf(bleft[b], 6.0)
		return false
	return true


## Somebody else within reach of foe j, preferably behind it.
func _neighbour(j: int, far: float) -> int:
	var c := clampi(int((fx[j] - COL0) * INV), 0, COLS - 1)
	var r := clampi(int((fd[j] - ROW0) * INV), 0, ROWS - 1)
	var best := -1
	var best_q := far * far
	for rr in range(r, mini(r + 4, ROWS)):
		for cc in range(maxi(c - 3, 0), mini(c + 4, COLS)):
			var k := _head[rr * COLS + cc]
			while k >= 0:
				if k != j and fdead[k] == 0 and fd[k] > fd[j] + 0.1:
					var q := (fx[k] - fx[j]) * (fx[k] - fx[j]) + (fd[k] - fd[j]) * (fd[k] - fd[j])
					if q < best_q:
						best_q = q
						best = k
				k = _nxt[k]
	return best


func _rocket(x: float, d: float, dmg: float) -> void:
	booms.append({t = 0.0, x = x, d = d, r = 1.65, dmg = dmg * 2.6 + base_hp * 0.25, people = 0, source = "ours"})


## Damage to one foe. `lucky` only for show.
func hurt(j: int, dmg: float, lucky := false, blast_ := false) -> void:
	if fdead[j] == 1:
		return
	if fhat[j] > 0 and not borrowed:
		fhat[j] = 0
		fflash[j] = 0.12
		say([Ev.CLINK, fx[j], fd[j]])
		return
	if h_dodge > 0.0 and not blast_ and rng.randf() < h_dodge:
		say([Ev.MISS, fx[j], fd[j]])
		return
	if h_crowd > 0.0:
		dmg /= 1.0 + h_crowd * clampf(fn / 110.0, 0.0, 1.0)
	if fflags[j] & GOLD:
		dmg *= 2.0
	elif chaos_t > 0.0 and captain == "penny":
		fflags[j] |= GOLD | (COIN if rng.randf() < 0.45 else 0)
		say([Ev.GOLD, fx[j], fd[j]])
	fhp[j] -= dmg
	fflash[j] = 0.1
	if fhp[j] <= 0.0:
		_fell(j, "boom" if blast_ else "shot", lucky)
		return
	say([Ev.HIT, fx[j], fd[j], lucky])
	var type := ftype[j]
	var heavy := type == Content.Foe.BRUTE or type == Content.Foe.DOORMAN
	if type == Content.Foe.DOORMAN and fhp[j] < fmax[j] / 6.0:
		ftype[j] = Content.Foe.GRUNT
		fr[j] = 0.34
		say([Ev.DOOR, fx[j], fd[j]])
	if not blast_:
		if fd[j] < 30.0:
			fd[j] += 0.055 * shoving * (0.2 if heavy else 1.0)
		if chill > 0.0:
			fslow[j] = 1.6
		if ignite > 0.0 and fburn[j] <= 0.0 and rng.randf() < ignite:
			fburn[j] = 3.2


func _fell(j: int, how: String, lucky := false) -> void:
	if fdead[j] == 1:
		return
	fdead[j] = 1
	kills += 1
	var x := fx[j]
	var d := fd[j]
	var type := ftype[j]
	var flags := fflags[j] if not borrowed else 0
	say([Ev.KILL, x, d, type, how, lucky, flags])
	if meter < 1.0 and chaos_t <= 0.0:
		meter += (4.0 if type == Content.Foe.BRUTE else 1.0) / meter_need
		if meter >= 1.0:
			meter = 1.0
			say([Ev.CHAOS_READY])
	if flags & COIN:
		drop_coin(x, d, 1)
	if type == Content.Foe.BRUTE or type == Content.Foe.DRUMMER:
		drop_coin(x, d, 1)
	if flags & DYNAMITE:
		booms.append({t = 0.09 + rng.randf() * 0.07, x = x, d = d, r = 1.5, dmg = base_hp * 0.13, people = 2, source = "theirs"})
	if type == Content.Foe.PIRATE or type == Content.Foe.THIEF:
		for p in props:
			if p.holder == fuid[j]:
				p.holder = 0
				p.x = clampf(LANES[clampi(roundi(x / 3.0) + 1, 0, 2)], -3.0, 3.0)
				p.d = d
				say([Ev.DROPPED, p.x, p.d, p.id])
				if type == Content.Foe.THIEF:
					p.gone = true
					taken.erase(p.id)
					_change()
	if how == "touch":
		return
	if flags & DOLL:
		var k := add_foe(Content.Foe.MINI, x, d + 0.1, true)
		if k >= 0:
			fhat[k] = 0
			say([Ev.DOLL, x, d, false])
	elif flags & REVIVE:
		var k := add_foe(Content.Foe.GRUNT if type != Content.Foe.RUNNER else type, x, d + 0.2, true)
		if k >= 0:
			fhp[k] = fmax[k] * 0.7
			fslow[k] = 0.9
			fhat[k] = 0
			say([Ev.REVIVE, x, d, false])
	if you.has("offers") and _joined_by_offer < 6 + 5 * int(you.offers) and rng.randf() < mine("offers") / 100.0:
		_joined_by_offer += 1
		_join(1, x, d)
		say([Ev.JOIN, 1, x, d, "offer"])


func _hit_prop(p: Prop, dmg: float) -> void:
	p.flash = 0.09
	match p.kind:
		Kind.GATE:
			p.fill += 1.0 / p.need
			if p.fill >= 1.0:
				p.fill -= 1.0
				p.value += 1
				if p.value == 0:
					p.value = 1
				say([Ev.GATE_UP, p.x, p.d, p.value, p.uid])
		Kind.PARCEL:
			p.hp -= dmg
			if p.hp <= 0.0:
				_open(p)
			else:
				say([Ev.HIT, p.x, p.d, false])
		Kind.BARREL:
			p.hp -= dmg
			if p.hp <= 0.0:
				_barrel(p)
		Kind.COINS:
			p.hp -= dmg
			if p.hp <= 0.0:
				p.gone = true
				for k in p.value:
					drop_coin(p.x + rng.randf_range(-0.6, 0.6), p.d, 1)
				say([Ev.CRUSH, p.x, p.d, p.uid])
		Kind.COURIER:
			p.hp -= dmg * (2.0 if stamps.has("skeet") else 1.0)
			if p.hp <= 0.0:
				p.gone = true
				denied.append(p.id)
				for k in COURIER_COINS + int(stamp("skeet")):
					drop_coin(p.x, p.d, 1)
				say([Ev.DENIED, p.x, p.d, p.id, p.uid])
		Kind.COPTER:
			p.hp -= dmg
			if p.hp <= 0.0:
				p.gone = true
				booms.append({t = 0.0, x = p.x, d = p.d, r = 2.4, dmg = base_hp * 3.0, people = 0, source = "ours"})
				say([Ev.CRUSH, p.x, p.d, p.uid])
		Kind.BOSS:
			var hit := dmg * (1.0 + stamp("big_game") / 100.0)
			if h_dodge > 0.0 and rng.randf() < h_dodge:
				say([Ev.MISS, p.x, p.d])
			else:
				boss.hit(p, hit)


func _open(p: Prop) -> void:
	p.gone = true
	_sign_for(p.id, p.value)
	say([Ev.OPENED, p.x, p.d, p.id, p.uid, Belts.find(belt, p.id) >= 0, p.value])
	if boss:
		boss.signed(p)


func _barrel(p: Prop) -> void:
	p.gone = true
	booms.append({t = 0.0, x = p.x, d = p.d, r = 2.7, dmg = base_hp * 6.0, people = 3 + wave / 4, source = "barrel"})
	say([Ev.CRUSH, p.x, p.d, p.uid])


# --- things on the road -------------------------------------------------------------------------------------------------------------

func _props(dt: float, scroll: float) -> void:
	for i in range(props.size() - 1, -1, -1):
		var p := props[i]
		if p.gone:
			props.remove_at(i)
			continue
		if p.flash > 0.0:
			p.flash -= dt
		if p.holder > 0 or p.kind == Kind.BOSS:
			continue
		if p.kind != Kind.COURIER and p.kind != Kind.COPTER:
			p.d -= scroll + p.speed * dt
		match p.kind:
			Kind.GATE:
				if p.d <= 0.0:
					if absf(squad_x - p.x) < p.hw + 0.12:
						_through_gate(p)
					elif p.d < -3.0:
						p.gone = true
				elif p.d < FAR - 1.0 and _tick % 2 == 0:
					_horde_gate(p)
			Kind.PARCEL:
				if chaos_t > 0.0 and captain == "moose" and p.d < squad_r + 0.6 and absf(p.x - squad_x) < p.hw + squad_r:
					_open(p)
				elif p.d < -1.6:
					_send(p)
			Kind.BARREL:
				if p.d < squad_r * 0.7 and p.d > -0.8 and absf(p.x - squad_x) < squad_r + 0.3:
					_barrel(p)
				elif p.d < -3.0:
					p.gone = true
			Kind.ROLLER:
				_roll(p, dt)
			Kind.COURIER:
				p.t += dt
				if p.t < 0.7:
					p.d = -1.6
				else:
					# Once it is out of reach it hurries, so that what it brings arrives while you still remember it.
					p.d += (9.0 if p.d < 28.0 else 18.0) * dt
					if p.d > 46.0:
						p.gone = true
						_deliver(p.id, p.value + their_extra, p.state == RETURNED)
						say([Ev.DELIVERED, p.x, p.d, p.id, p.uid, p.value + their_extra])
			Kind.COPTER:
				_copter(p, dt)
			_:
				if p.d + p.hd < -4.0:
					p.gone = true


## Nobody signed for it: a courier takes it to them. What was shot off the parcel stays off, so its number never goes up.
func _send(p: Prop) -> void:
	p.gone = true
	var c := add_prop(Kind.COURIER, p.x, -1.6, 0.75, 0.6, minf(p.hp, Tune.courier_hp(wave)))
	c.id = p.id
	c.value = p.value
	c.state = p.state
	say([Ev.UNCLAIMED, p.x, p.d, p.id, p.uid])


## Rounds by chance, so that a quarter of one person is somebody every fourth time.
func _part(v: float) -> int:
	return int(v) + (1 if rng.randf() < v - int(v) else 0)


func _through_gate(p: Prop) -> void:
	p.gone = true
	var n := p.value
	if n > 0:
		if first_gate and stamps.has("welcome"):
			n += _part(n * stamp("welcome") / 100.0)
		n = maxi(n + _part(n * gate_bonus) + (gate_plus if n > 1 else 0), 1)
		var came := _join(n, p.x, 1.2)
		first_gate = false
		if came > 0:
			say([Ev.JOIN, came, p.x, 0.5, "gate"])
		if came < n:
			# No room for them: every two leave a coin, and so does a single one.
			var paid := (n - came + 1) / 2
			for k in paid:
				drop_coin(p.x, 0.8, 1)
			say([Ev.FULL, paid, p.x, 0.5])
	else:
		for k in mini(-n, people() - 1):
			if sn > 0:
				_hit_person(sn - 1, "gate")
	say([Ev.GATE_YOU, p.x, p.d, n, p.uid])


## Gates don't pick sides: the first of the horde through one triggers it.
func _horde_gate(p: Prop) -> void:
	var r := clampi(int((p.d - ROW0) * INV), 0, ROWS - 1)
	for c in range(clampi(int((p.x - p.hw - COL0) * INV), 0, COLS - 1), clampi(int((p.x + p.hw - COL0) * INV), 0, COLS - 1) + 1):
		var j := _head[r * COLS + c]
		while j >= 0:
			if fdead[j] == 0 and fd[j] < p.d + 0.1 and fd[j] > p.d - 0.6 and absf(fx[j] - p.x) < p.hw and ftype[j] != Content.Foe.THIEF:
				p.gone = true
				var n := p.value
				if n > 0:
					for k in n:
						add_foe(Content.Foe.GRUNT, p.x + rng.randf_range(-1.1, 1.1), p.d - 0.4 + rng.randf_range(0.0, 1.0), true)
				else:
					_fell(j, "gate")
					var left := -n - 1
					for k in fn:
						if left <= 0:
							break
						if fdead[k] == 0 and absf(fx[k] - p.x) < 1.8 and absf(fd[k] - p.d) < 3.5 and ftype[k] != Content.Foe.BRUTE:
							_fell(k, "gate")
							left -= 1
				say([Ev.GATE_THEM, p.x, p.d, n, p.uid])
				return
			j = _nxt[j]


func _roll(p: Prop, dt: float) -> void:
	for j in fn:
		if fdead[j] == 0 and absf(fx[j] - p.x) < p.hw + 0.1 and absf(fd[j] - p.d) < p.hd + 0.2:
			_fell(j, "roller")
	for q in props:
		if q != p and not q.gone and q.kind in [Kind.BARREL, Kind.GATE, Kind.COINS, Kind.PARCEL] and q.holder == 0 \
				and absf(q.x - p.x) < 1.2 and absf(q.d - p.d) < p.hd:
			q.gone = true
			say([Ev.CRUSH, q.x, q.d, q.uid])
	p.t -= dt
	if p.t <= 0.0 and p.d < squad_r + p.hd and p.d > -squad_r - p.hd:
		for i in range(sn - 1, -1, -1):
			if absf(sx[i] - p.x) < p.hw and absf(sd[i] - p.d) < p.hd:
				_hit_person(i, "roller")
				p.t = 0.07
				break
	if p.d < -5.0:
		p.gone = true


func _copter(p: Prop, dt: float) -> void:
	var stay := 23.0
	p.d = move_toward(p.d, stay, 14.0 * dt)
	p.x = move_toward(p.x, clampf(squad_x, -3.2, 3.2), 1.9 * dt)
	p.t -= dt * h_rate
	if p.t <= 0.0 and p.d < stay + 1.0:
		p.t = yours("chopper") if them.has("chopper") else 4.0
		throw(p.x, p.d, squad_x, 0.0, 1.25, 1.25, 3 + wave / 6, true)


func drop_coin(x: float, d: float, value: int) -> void:
	coins.append([x, d, rng.randf_range(-1.6, 1.6), rng.randf_range(-0.5, 2.0), value, 0.0, 0.0])
	say([Ev.COIN, x, d])


## As long as they fight, you have to walk into a coin. Once the last of them has fallen, or the boss has, all that are left on the road
## take off and fly to you.
func _coins(dt: float, scroll: float) -> void:
	var pull := you.has("magnet")
	var over := boss.beaten if boss else end_t > 0.0
	var rest := 0.9 if boss else 0.4  # how long a new one lies there first; a boss takes a while to come down
	for i in range(coins.size() - 1, -1, -1):
		var c: Array = coins[i]
		var comes: bool = over or c[6] > 0.0
		c[5] += dt
		if comes and c[5] > rest + absf(c[2]) * 0.2:  # not all at once: the harder it was thrown, the later
			c[6] += COIN_RUSH * dt
			var way := Vector2(squad_x - c[0], -c[1]).limit_length(c[6] * dt)
			c[0] += way.x
			c[1] += way.y
		else:
			c[1] -= scroll
		if c[5] < 0.4:
			c[0] = clampf(c[0] + c[2] * dt, -HALF + 0.2, HALF - 0.2)
			c[1] += c[3] * dt
		var dx: float = squad_x - c[0]
		var near: bool = absf(dx) < squad_r + 1.0 and c[1] < squad_r + 1.2
		if near or (pull and c[5] > 0.5):
			var speed := 16.0 * dt
			c[0] += clampf(dx, -speed, speed)
			c[1] -= minf(speed, maxf(c[1], 0.0))
		if absf(dx) < squad_r + 0.35 and c[1] < squad_r * 0.7 + 0.35 and c[1] > -squad_r - 0.6:
			purse += c[4]
			say([Ev.COIN_GOT, c[0], c[1], c[4]])
			coins.remove_at(i)
		elif c[1] < -4.0 and not comes:
			coins.remove_at(i)


# --- the horde ----------------------------------------------------------------------------------------------------------------------

func _grid() -> void:
	_head.fill(-1)
	for i in fn:
		var c := clampi(int((fx[i] - COL0) * INV), 0, COLS - 1)
		var r := clampi(int((fd[i] - ROW0) * INV), 0, ROWS - 1)
		var k := r * COLS + c
		_nxt[i] = _head[k]
		_head[k] = i


func _foes(dt: float, scroll: float) -> void:
	var odd := _tick & 1
	var walls: Array[Prop] = []
	for p in props:
		if p.kind == Kind.WALL:
			walls.append(p)
	var stampede := chaos_t > 0.0 and captain == "moose"
	var near := squad_r + 1.0
	for i in fn:
		if fdead[i] == 1:
			continue
		var d := fd[i]
		var x := fx[i]
		var type := ftype[i]
		if fflash[i] > 0.0:
			fflash[i] -= dt
		if fburn[i] > 0.0:
			fburn[i] -= dt
			fhp[i] -= base_hp * 0.5 * dt
			if rng.randf() < 2.0 * dt:
				_spread(i)
			if fhp[i] <= 0.0:
				_fell(i, "fire")
				continue
		# How fast it comes closer, road and all. Coffee, bricks and ice work on that whole speed, or nobody would notice them.
		var walk := (fwalk[i] + road) * h_speed
		if fslow[i] > 0.0:
			fslow[i] -= dt
			walk *= 0.6 if chill <= 0.0 else 1.0 - chill
		walk -= road
		if fboost[i] > 0.0:
			fboost[i] -= dt
			walk = walk * 1.5 + 1.0
		if fflags[i] & GOLD and chaos_t > 0.0:
			walk = -road
		var goal := fhome[i]
		var side := 1.5
		match type:
			Content.Foe.PITCHER, Content.Foe.MARKSMAN:
				var line := (19.0 if type == Content.Foe.PITCHER else 23.0) + fphase[i] * 3.0
				if d < line and fstate[i] < 5:
					walk = -scroll / maxf(dt, 0.0001) + (line - 0.6 - d) * 0.0
					_shooter(i, dt)
			Content.Foe.DRUMMER:
				ft[i] -= dt
				if ft[i] <= 0.0:
					ft[i] = 0.2
					for j in fn:
						if j != i and absf(fd[j] - d) < 4.0 and absf(fx[j] - x) < 4.0:
							fboost[j] = 0.35
			Content.Foe.PIRATE, Content.Foe.THIEF:
				if _pirate(i, dt, scroll):
					continue
		if type == Content.Foe.PIRATE and fstate[i] == 0 and faim[i] != 0.0:
			goal = faim[i] - 100.0
			side = 5.0
		elif d < 15.0 and type != Content.Foe.PITCHER and type != Content.Foe.MARKSMAN:
			# Close enough to see you: they come to you, faster the closer they are.
			var hunt := 1.0 - d / 15.0
			goal = lerpf(goal, squad_x + clampf(fhome[i] - squad_x, -squad_r, squad_r) * 0.6, minf(hunt * 1.8, 1.0))
			side = 1.2 + 3.4 * hunt
		var step_x := clampf(goal - x, -side * dt, side * dt)
		var step_d := -walk * dt - scroll
		if stampede:
			step_d = -fwalk[i] * dt - scroll
		if d < 1.4 and not walls.is_empty() and _walled(x, walls):
			step_d = maxf(step_d, minf(0.15 - d, 0.0))  # stuck on the other side of a divider
		elif d < 2.2 and d > -4.0:
			# The last steps lead straight to the nearest of you.
			var to := Vector2(squad_x - x, -d)
			var far := to.length()
			if far > 0.01:
				to = to / far * (walk + road) * dt
				step_x = to.x
				step_d = to.y

		# Keep apart. Every foe looks round every other step.
		if (i & 1) == odd:
			var ri := fr[i]
			var c := clampi(int((x - COL0) * INV), 0, COLS - 1)
			var r := clampi(int((d - ROW0) * INV), 0, ROWS - 1)
			var px := 0.0
			var pd := 0.0
			for rr in range(maxi(r - 1, 0), mini(r + 2, ROWS)):
				for cc in range(maxi(c - 1, 0), mini(c + 2, COLS)):
					var j := _head[rr * COLS + cc]
					while j >= 0:
						if j != i:
							var dx := x - fx[j]
							var dd := d - fd[j]
							var gap := (ri + fr[j]) * 0.96
							var q := dx * dx + dd * dd
							if q < gap * gap:
								if q < 0.0001:
									dx = 0.01 if i > j else -0.01
									q = 0.0001
								var len := sqrt(q)
								var push := (gap - len) / len * (0.42 if fr[j] <= ri * 1.3 else 0.8)
								px += dx * push
								pd += dd * push
						j = _nxt[j]
			step_x += clampf(px, -0.12, 0.12)
			step_d += clampf(pd, -0.05, 0.12)
		x = clampf(x + step_x, -HALF + 0.25, HALF - 0.25)
		d += step_d
		for w in walls:
			if d > w.d - w.hd - 0.2 and d < w.d + w.hd + 0.2:
				if fx[i] < w.x:
					x = minf(x, w.x - 0.3)
				else:
					x = maxf(x, w.x + 0.3)
		fx[i] = x
		fd[i] = d

		if d < -6.0:
			fdead[i] = 1
		elif d < near and absf(x - squad_x) < near + 0.5 and sn > 0:
			_meet(i, stampede)


## Is there a divider between this foe and the squad, right at the squad's line?
func _walled(x: float, walls: Array[Prop]) -> bool:
	for w in walls:
		if w.d - w.hd < 0.9 and w.d + w.hd > -0.7 and (x < w.x) != (squad_x < w.x):
			return true
	return false


func _spread(i: int) -> void:
	if rng.randf() > 0.13 + 0.05 * int(you.get("sauce", 1)):
		return
	var c := clampi(int((fx[i] - COL0) * INV), 0, COLS - 1)
	var r := clampi(int((fd[i] - ROW0) * INV), 0, ROWS - 1)
	for rr in range(maxi(r - 1, 0), mini(r + 2, ROWS)):
		for cc in range(maxi(c - 1, 0), mini(c + 2, COLS)):
			var j := _head[rr * COLS + cc]
			while j >= 0:
				if j != i and fburn[j] <= 0.0 and fdead[j] == 0:
					fburn[j] = 3.2
					return
				j = _nxt[j]


## Foe i is close enough to touch somebody.
func _meet(i: int, stampede: bool) -> void:
	var r := fr[i] + 0.26
	var x := fx[i]
	var d := fd[i]
	if stampede:
		if d < squad_r + 0.8 and absf(x - squad_x) < squad_r + 0.7:
			_fell(i, "roller")
		return
	if muscle > 0 and absf(x - squad_x) < fr[i] + 0.75 and d < squad_r + 1.35:
		_touch(i, 0)
		return
	for k in sn:
		var dx := sx[k] - x
		var dd := sd[k] - d
		if dx * dx + dd * dd < r * r:
			_touch(i, k)
			return


func _touch(i: int, k: int) -> void:
	if ftouch[i] <= 0:
		return
	if fstate[i] == 7 and ft[i] > time:
		return
	_take(k, "touch")
	if them.has("gloves") and shove_t <= 0.0 and sn > 0:
		shove_t = 0.16
		squad_v = (1.0 if fx[i] < squad_x else -1.0) * yours("gloves") / 100.0 * 3.0 / 0.16
		say([Ev.SHOVE, squad_x])
	ftouch[i] -= 1
	# A wounded brute has less left to hit with.
	if ftype[i] == Content.Foe.BRUTE:
		ftouch[i] = mini(ftouch[i], ceili(6.0 * fhp[i] / fmax[i]))
	if ftouch[i] <= 0:
		_fell(i, "touch")
	else:
		fstate[i] = 7
		ft[i] = time + 0.13


func _shooter(i: int, dt: float) -> void:
	ft[i] -= dt * h_rate
	fslow[i] = 0.0
	if ftype[i] == Content.Foe.PITCHER:
		if ft[i] <= 0.0:
			ft[i] = 3.5
			fstate[i] += 1  # after five throws he walks on
			var rocket := them.has("fireworks")
			throw(fx[i], fd[i], clampf(squad_x + rng.randf_range(-0.5, 0.5), -4.0, 4.0), rng.randf_range(-0.3, 0.3),
					1.2, (1.6 if rocket else 1.0) + wave * 0.012, (5 if rocket else 2) + wave / 8 + sn / 14, rocket)
		return
	# Marksman: follows you with a line, holds it, fires.
	if fstate[i] % 2 == 0:
		if ft[i] <= 0.0:
			fstate[i] += 1
			ft[i] = 1.5
			faim[i] = squad_x
	else:
		if ft[i] > 0.65:
			faim[i] = move_toward(faim[i], squad_x, 5.0 * dt)
		if ft[i] <= 0.0:
			fstate[i] += 1
			ft[i] = 2.6
			if fstate[i] >= 5:
				fstate[i] = 0
			say([Ev.BEAM, fx[i], fd[i], faim[i]])
			var take := 3 + wave / 8 + sn / 16
			for k in range(sn - 1, -1, -1):
				if take > 0 and k < sn and absf(sx[k] - faim[i]) < 0.42:
					_take(k, "beam")
					take -= 1


## Moves a pirate towards a parcel, or home with one. True if that was all he did this step.
func _pirate(i: int, dt: float, scroll: float) -> bool:
	if fstate[i] == 1:
		fd[i] += (6.2 if ftype[i] == Content.Foe.PIRATE else 5.6) * h_speed * dt
		for p in props:
			if p.holder == fuid[i]:
				p.x = fx[i]
				p.d = fd[i]
				if fd[i] > FAR - 6.0:
					p.gone = true
					fdead[i] = 1
					_deliver(p.id, p.value + their_extra)
					say([Ev.DELIVERED, p.x, p.d, p.id, p.uid, p.value + their_extra])
				return true
		fstate[i] = 2
		return false
	if fstate[i] == 2:
		return false
	var best: Prop = null
	for p in props:
		if p.kind == Kind.PARCEL and not p.gone and p.holder == 0 and p.d > 3.0 and p.d < fd[i] + 1.0 and (best == null or p.d > best.d):
			best = p
	if best == null:
		faim[i] = 0.0
		return false
	faim[i] = best.x + 100.0
	if absf(best.x - fx[i]) < 0.8 and absf(best.d - fd[i]) < 0.9:
		best.holder = fuid[i]
		fstate[i] = 1
		say([Ev.STOLEN, best.x, best.d, best.id])
	return false


# --- throws, blasts, help ------------------------------------------------------------------------------------------------------------

func throw(x0: float, d0: float, x: float, d: float, secs: float, r: float, take: int, rocket := false, bounces := -1) -> void:
	if bounces < 0:
		bounces = int(yours("rubber"))
	lobs.append({x0 = x0, d0 = d0, x = x, d = d, t = 0.0, time = secs, r = r * (blast_size if rocket else 1.0), take = take,
		rocket = rocket, bounce = bounces, track = you.has("magnet")})
	say([Ev.THROW, x0, d0])


func _lobs(dt: float) -> void:
	for i in range(lobs.size() - 1, -1, -1):
		var l: Dictionary = lobs[i]
		l.t += dt
		if l.track and l.t < l.time * 0.7:
			l.x = move_toward(l.x, squad_x, 3.2 * dt)
		if l.t < l.time:
			continue
		lobs.remove_at(i)
		say([Ev.LAND, l.x, l.d, l.r, l.rocket])
		_blast_people(l.x, l.d, l.r, l.take, "throw")
		if l.bounce > 0 and not borrowed:
			throw(l.x, l.d, clampf(l.x + signf(squad_x - l.x + 0.01) * 1.9, -4.0, 4.0), 0.0, 0.7, l.r * 0.85, maxi(l.take - 1, 1), l.rocket, l.bounce - 1)


func _blast_people(x: float, d: float, r: float, take: int, how: String) -> void:
	var k := sn - 1
	while k >= 0 and take > 0:
		if k < sn:
			var dx := sx[k] - x
			var dd := sd[k] - d
			if dx * dx + dd * dd < r * r:
				_take(k, how)
				take -= 1
		k -= 1


func _booms(dt: float) -> void:
	for i in range(booms.size() - 1, -1, -1):
		var b: Dictionary = booms[i]
		b.t -= dt
		if b.t > 0.0:
			continue
		booms.remove_at(i)
		var r: float = b.r * blast_size
		say([Ev.BOOM, b.x, b.d, r, b.source])
		for j in fn:
			if fdead[j] == 0:
				var dx: float = fx[j] - b.x
				var dd: float = fd[j] - b.d
				var rr: float = r + fr[j] * 0.5
				if dx * dx + dd * dd < rr * rr:
					hurt(j, b.dmg, false, true)
					if fdead[j] == 0:
						fd[j] += 0.25
		if b.people > 0 and absf(b.d) < r + squad_r and absf(b.x - squad_x) < r + squad_r:
			_blast_people(b.x, b.d, r, b.people, "boom")
		for p in props:
			if p.gone or p.holder > 0:
				continue
			if absf(p.x - b.x) < r + p.hw * 0.5 and absf(p.d - b.d) < r + p.hd:
				if p.kind == Kind.BARREL:
					booms.append({t = 0.1, x = p.x, d = p.d, r = 2.7, dmg = base_hp * 6.0, people = 3 + wave / 4, source = "barrel"})
					p.gone = true
					say([Ev.CRUSH, p.x, p.d, p.uid])
				elif (p.kind == Kind.PARCEL or p.kind == Kind.BOSS or p.kind == Kind.COURIER) and b.source == "ours":
					_hit_prop(p, b.dmg * 0.6)


## Mail-order help on your side, and the goose, who is on nobody's.
func _helpers(dt: float, scroll: float) -> void:
	if you.has("marksman") and sn > 0:
		snipe_t -= dt
		if snipe_t <= 0.0:
			var best := false
			for j in fn:
				if fdead[j] == 0 and absf(fx[j] - squad_x) < 0.5 and fd[j] < 44.0:
					best = true
					break
			if best:
				snipe_t = mine("marksman")
				say([Ev.SNIPE, squad_x])
				for j in fn:
					if fdead[j] == 0 and absf(fx[j] - squad_x) < 0.3 + fr[j] and fd[j] < 46.0:
						hurt(j, base_hp * 3.0 + power * 3.0, false, true)
				for p in props:
					if not p.gone and p.kind in [Kind.BOSS, Kind.PARCEL, Kind.COURIER] and p.holder == 0 and absf(p.x - squad_x) < p.hw and p.state != 9:
						_hit_prop(p, base_hp * 3.0 + power * 3.0)
	if you.has("chopper") and sn > 0:
		copter_x += (squad_x + 0.9 - copter_x) * (1.0 - exp(-3.0 * dt))
		copter_t -= dt
		if copter_t <= 0.0:
			copter_t = 1.0 / mine("chopper")
			var best := -1
			var best_d := 24.0
			for j in fn:
				if fd[j] < best_d and fdead[j] == 0:
					best = j
					best_d = fd[j]
			if best >= 0:
				say([Ev.TRACER, copter_x, 0.8, fx[best], fd[best]])
				hurt(best, power)
	if not goose.is_empty():
		_goose(dt, scroll)


func _goose(dt: float, scroll: float) -> void:
	if goose.left <= 0:
		goose.d -= 9.0 * dt
		if goose.d < -8.0:
			goose = {}
		return
	if not goose.on:
		if goose.side == 1:
			goose.d -= scroll * 1.15
		if fn > 0 and (goose.side == 0 or goose.d < 36.0):
			goose.on = true
			say([Ev.HONK, goose.x, goose.d])
		return
	goose.t -= dt
	var best := -1
	var best_q := 1e9
	for j in fn:
		if fdead[j] == 0:
			var q: float = (fx[j] - goose.x) ** 2 + (fd[j] - goose.d) ** 2
			if q < best_q:
				best_q = q
				best = j
	var person := false
	var to := Vector2(goose.x, 8.0)
	if best >= 0 and best_q < 200.0:
		to = Vector2(fx[best], fd[best])
	var mine_q: float = (squad_x - goose.x) ** 2 + (float(goose.d) - squad_r) ** 2
	if sn > 0 and mine_q < best_q and mine_q < 30.0:
		to = Vector2(squad_x, squad_r * 0.8)
		person = true
	var from := Vector2(goose.x, goose.d)
	var next := from.move_toward(to, 8.5 * dt)
	goose.x = next.x
	goose.d = next.y
	if goose.t <= 0.0 and next.distance_to(to) < 0.8:
		goose.left -= 1
		if person:
			goose.t = 0.5
			goose.rude = int(goose.get("rude", 0)) + 1
			_hit_person(rng.randi() % sn, "goose")
			if goose.rude >= 4:
				goose.left = 0  # it has made its point
		elif best >= 0:
			goose.t = 0.16
			hurt(best, base_hp * 2.4, false, true)
		say([Ev.HONK, goose.x, goose.d])


# --- the Special --------------------------------------------------------------------------------------------------------------------

func can_chaos() -> bool:
	return meter >= 1.0 and chaos_t <= 0.0 and sn > 0 and not done


func start_chaos() -> bool:
	if not can_chaos():
		return false
	meter = 0.0
	chaos_t = chaos_len
	air_t = 0.0
	if captain == "mix":
		_mix_up(true)
	say([Ev.CHAOS, captain])
	return true


## A Mix-Up begins or ends. As long as it lasts, what they have is yours, and nobody on the road has anything from it, a boss neither: they
## are as tough and as big as they would be without, what they wear doesn't count (see `borrowed`), and whoever came along with a parcel
## is `away`. Then everything is as before. Only those whose parcel has dropped off their belt stay away, and whoever came in the meantime
## has nothing.
func _mix_up(on: bool) -> void:
	borrowed = on
	_change(on)
	for i in fn:
		if on and fflags[i] & MAIL:
			away.append({what = "foes", by = WavePlan.brought_by(ftype[i]), type = ftype[i], n = 1, x = fhome[i], d = FAR, left = fhp[i] / fmax[i],
				touch = ftouch[i], state = fstate[i] if ftype[i] == Content.Foe.PITCHER else 0})
			fdead[i] = 1
			say([Ev.LENT, fx[i], fd[i], "person"])
			continue
		var k := 1.0 / ftough[i] if on else ftough[i]
		fhp[i] *= k
		fmax[i] *= k
		if fflags[i] & BIG:
			fr[i] = float(Content.FOES[ftype[i]].r) * (1.0 if on else GIANT)
			ftouch[i] = 1 if on else 2
	if boss:
		boss.feed(not on)
	for p in props:
		if on and p.kind == Kind.COPTER and not p.gone:
			away.append({what = "copter", by = "chopper", left = p.hp / p.max_hp})
			p.gone = true
			say([Ev.LENT, p.x, p.d, "copter"])
	if on:
		return
	var back_again := away.filter(func(s: Dictionary) -> bool: return them.has(s.by))
	for i in back_again.size():
		var s: Dictionary = back_again[i]
		# The helicopter takes off from your side, the others come over the hill again.
		s.merge({t = time, x = copter_x, d = 1.0} if s.what == "copter" else {t = time + i * 0.4}, true)
	_more(back_again)
	away = []


func _chaos(dt: float) -> void:
	if chaos_t <= 0.0:
		return
	chaos_t -= dt
	if captain == "fuse":
		air_t -= dt
		if air_t <= 0.0:
			air_t = 0.17
			var x := rng.randf_range(-3.6, 3.6)
			var d := rng.randf_range(6.0, 30.0)
			if boss and not boss.parts.is_empty() and rng.randf() < 0.45:
				var part: Prop = boss.parts[rng.randi() % boss.parts.size()]
				x = part.x
				d = part.d
			elif fn > 0:
				var j := rng.randi() % fn
				if fd[j] < 40.0 and fd[j] > 3.5:
					x = fx[j]
					d = fd[j]
			booms.append({t = 0.35, x = x, d = d, r = 1.9, dmg = base_hp * 2.4 + pace * 0.12, people = 0, source = "ours"})
	if chaos_t <= 0.0:
		chaos_t = 0.0
		if borrowed:
			_mix_up(false)
		say([Ev.CHAOS_END])


# --- tidying up ---------------------------------------------------------------------------------------------------------------------

func _sweep() -> void:
	for i in range(fn - 1, -1, -1):
		if fdead[i] == 0:
			continue
		fn -= 1
		if i == fn:
			continue
		fx[i] = fx[fn]
		fd[i] = fd[fn]
		fhp[i] = fhp[fn]
		fmax[i] = fmax[fn]
		fr[i] = fr[fn]
		fwalk[i] = fwalk[fn]
		fhome[i] = fhome[fn]
		fslow[i] = fslow[fn]
		fburn[i] = fburn[fn]
		fflash[i] = fflash[fn]
		fboost[i] = fboost[fn]
		ft[i] = ft[fn]
		fphase[i] = fphase[fn]
		faim[i] = faim[fn]
		ftough[i] = ftough[fn]
		ftype[i] = ftype[fn]
		ftouch[i] = ftouch[fn]
		fhat[i] = fhat[fn]
		fflags[i] = fflags[fn]
		fstate[i] = fstate[fn]
		fuid[i] = fuid[fn]
		fdead[i] = fdead[fn]


func _finish(dt: float) -> void:
	if sn == 0 and back.is_empty():
		done = true
		won = false
		return
	if boss and boss.beaten:
		_next = _spawns.size()  # nobody else is coming
	var over := _next >= _spawns.size() and fn == 0 and (boss == null or boss.beaten)
	if over:
		for p in props:
			if p.kind in [Kind.PARCEL, Kind.COURIER] or (p.kind == Kind.GATE and p.d > -0.5):
				over = false
				break
	if not over:
		end_t = 0.0
		return
	away.clear()  # there is nobody left to go back to
	end_t += dt
	# A boss gets the time to come down, and the last coins the time to arrive.
	if end_t > (2.0 if boss else 1.1) and coins.is_empty():
		done = true
		won = true
