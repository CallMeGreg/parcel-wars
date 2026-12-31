extends TestSuite

const STEP := 1.0 / 60.0


## An empty road with a squad on it.
func road(more := {}) -> Battle:
	var setup := {wave = 6, people = 10, room = 35, plan = {name = "", spawns = [], parcels = []}, seed = 5}
	setup.merge(more, true)
	setup.plan.spawns.append({what = "gate", t = 9999.0, x = 0.0, d = 50.0, value = 1})  # keeps the wave from ending
	return Battle.new(setup)


func go(b: Battle, seconds: float) -> void:
	for i in int(seconds / STEP):
		b.step(STEP)


func test_what_you_sign_for_works_at_once() -> void:
	var b := road({belt = belt("coffee"), places = 4})
	b._sign_for("hats", 5)
	same(b.shat.slice(0, b.sn).count(1), 10, "everybody puts a hat on")
	var fast := b.run_speed
	b._sign_for("coffee", 2)
	check(b.run_speed > fast, "more coffee")
	same(short(b.belt), "coffee:3 hats:5", "the belt")


func test_a_full_belt_still_works() -> void:
	var b := road({belt = belt("coffee"), places = 1})
	b._sign_for("weights", 1)
	same([short(b.belt), short(b.spare)], ["coffee:1", "weights:1"], "no place for it")
	check(b.power > 1.0, "but it works from your hands")


func test_nobody_signed() -> void:
	var b := road({theirs = belt("ice:2 party"), their_places = 2})
	b.move = 0.0
	b.sn = 0  # nobody shoots
	b.back.append(99.0)
	b.add_parcel(3.0, 1.0, "hats", 5)
	go(b, 6.0)
	same(b.delivered, ["hats"], "a courier has brought it")
	same([short(b.theirs), short(b.fell)], ["party:1 hats:5", "ice:2"], "their oldest has fallen off")


func test_a_courier_is_never_tougher_than_the_parcel_was() -> void:
	var most := Tune.courier_hp(6)
	for left: float in [most * 0.2, most * 2.0]:
		var b := road()
		b.sn = 0  # nobody shoots
		b.back.append(99.0)
		b.add_parcel(3.0, 1.0, "hats").hp = left
		go(b, 1.5)
		var flying := b.props.filter(func(p: Battle.Prop) -> bool: return p.kind == Battle.Kind.COURIER)
		same(flying.map(func(p: Battle.Prop) -> float: return p.hp), [minf(left, most)], "%.0f left on the parcel" % left)


func test_whoever_is_far_away_puts_it_on() -> void:
	var b := road({their_places = 2})
	var far := b.add_foe(Content.Foe.BRUTE, -3.0, 40.0)
	var near := b.add_foe(Content.Foe.BRUTE, -3.0, 9.0)
	b._deliver("hats", 5)
	same([b.fhat[far], b.fhat[near]], [1, 0], "those close by have no time")
	b.spawn_group({type = Content.Foe.GRUNT, n = 4, x = 0.0, d = 50.0})
	same(b.fhat.slice(b.fn - 4, b.fn).count(1), 4, "and so does everybody who comes now")


func test_nobody_gets_what_a_dead_courier_carried() -> void:
	var b := road()
	var p := b.add_prop(Battle.Kind.COURIER, 0.0, 5.0, 0.7, 0.6, 1.0)
	p.id = "hats"
	b._hit_prop(p, 5.0)
	go(b, 1.0)
	same([b.denied, b.delivered, b.signed], [["hats"], [], []], "it is nobody's")


func test_help_by_mail_comes_in_the_same_wave() -> void:
	var b := road({theirs = belt("muscle"), their_places = 3})
	b._deliver("muscle", 2)
	var brutes := b._spawns.slice(b._next).filter(func(s: Dictionary) -> bool: return s.what == "foes" and s.type == Content.Foe.BRUTE)
	same(brutes.size(), int(Content.value("muscle", "them", 3) - Content.value("muscle", "them", 1)), "only the ones that are new")
	for i in range(1, b._spawns.size()):
		check(b._spawns[i].t >= b._spawns[i - 1].t, "spawns stay in order")


func test_gates() -> void:
	var b := road()
	b._through_gate(b.add_gate(0.0, 0.0, 4))
	same(b.people(), 14, "+4")
	b._through_gate(b.add_gate(0.0, 0.0, -5))
	same(b.people(), 9, "-5")
	b._through_gate(b.add_gate(0.0, 0.0, -50))
	same(b.people(), 1, "a gate never takes the last one")
	b = road({people = 33})
	b._through_gate(b.add_gate(0.0, 0.0, 8))
	same([b.people(), b.coins.size()], [35, 3], "two fit, and the other six leave three coins")
	b._through_gate(b.add_gate(0.0, 0.0, 1))
	same([b.people(), b.coins.size()], [35, 4], "even the smallest gate pays when nobody fits")
	go(b, 1.0)
	same(b.purse, 4, "and the coins find their way to you")
	b = road({you = {flyers = 1}, people = 1})
	b._through_gate(b.add_gate(0.0, 0.0, 8))
	same(b.people(), 11, "Now Hiring brings a quarter more")


func test_gates_work_for_them_too() -> void:
	var b := road()
	b.sn = 0
	b.back.append(99.0)
	b.add_gate(3.0, 30.0, 5)
	b.add_foe(Content.Foe.GRUNT, 3.0, 30.4)
	go(b, 1.0)
	same(b.fn, 6, "one went in, six came out")


func test_a_divider_divides() -> void:
	var b := road({people = 3})
	b.squad_x = -2.0
	var w := b.add_prop(Battle.Kind.WALL, 1.5, 6.0, 0.12, 12.0, 1.0)
	w.value = 1
	b.move = 1.0
	go(b, 1.5)
	check(b.squad_x < 1.5 and b.squad_x > 0.9, "it stops at the wall: %.2f" % b.squad_x)


func test_hats_and_guards_take_a_hit() -> void:
	var b := road({people = 2, you = {hats = 5}})
	b._take(1, "touch")
	same([b.people(), b.shat[1]], [2, 0], "the hat went, the head did not")
	b._take(1, "touch")
	same(b.people(), 1, "the next one counts")
	b = road({people = 2, captain = "moose"})
	for i in 4:
		b._take(1, "touch")
	same(b.people(), 2, "Moose shrugs off four")
	b._take(1, "touch")
	same(b.people(), 1, "but not a fifth")


func test_a_sixth_hat_is_a_second_one() -> void:
	var b := road({people = 35, belt = belt("hats:5 sticker:4"), places = 3})
	var twice := b.shat.slice(0, b.sn).count(2)
	check(twice > 0 and b.shat.slice(0, b.sn).count(1) == b.sn - twice, "everybody has a hat, and %d have two" % twice)
	var i := b.shat.find(2)
	b._take(i, "touch")
	b._take(i, "touch")
	same([b.people(), b.shat[i]], [35, 0], "that is two hits nobody notices")


func test_a_tent_brings_people_every_wave() -> void:
	var b := road({people = 34, belt = belt("tent:2"), places = 3})
	same([b.people(), b.room], [41, 42], "seven move in, and there is room for them")
	b._sign_for("tent", 1)
	same([b.people(), b.room], [44, 45], "a third tent in the middle of the wave brings only what is new")
	b.taken["tent"] = true
	b._change()
	same([b.people(), b.room], [44, 35], "nobody has to leave when it is gone")
	b._through_gate(b.add_gate(0.0, 0.0, 4))
	same([b.people(), b.coins.size()], [44, 2], "but nobody else fits in")
	b.taken.clear()
	b._change()
	same([b.people(), b.room], [44, 45], "and they don't come twice")
	same(road({people = 35, belt = belt("tent"), places = 3}).people(), 39, "a full squad is full with more")


func test_a_tent_makes_their_crowds_bigger() -> void:
	var b := road({theirs = belt("tent:3"), their_places = 2})
	b.spawn_group({type = Content.Foe.GRUNT, n = 10, x = 0.0, d = 50.0})
	same(b.fn, 15, "five more in a crowd of ten")
	b.spawn_group({type = Content.Foe.BRUTE, n = 1, x = 0.0, d = 40.0})
	same(b.fn, 16, "a brute is no crowd")


func test_jumbo_halves_and_doubles() -> void:
	var b := road({people = 9})
	b._sign_for("jumbo", 1)
	same([b.people(), b.sn], [9, 5], "nine people in five bodies")
	b.taken["jumbo"] = true
	b._change()
	same([b.people(), b.sn], [9, 9], "and back when it is gone")


func test_a_thief_brings_it_back_when_shot() -> void:
	var r := Run.start({seed = 2, unlocked = Content.PARCELS.keys()})
	r.wave = 15
	r.people = 30
	r.belt = belt("weights:3")
	var b := Battle.new(r.setup())
	var strong := b.power
	b.boss._thief()
	check(b.power < strong, "without it you are weaker")
	b.hurt(b.ftype.find(Content.Foe.THIEF), 1e9, false, true)
	check(is_equal_approx(b.power, strong), "and as strong as before when it falls")
	same(b.taken, {}, "nothing is missing")
	b.boss = null


func test_a_thief_that_gets_away_brings_them_one_copy() -> void:
	for chaos: int in [0, 7]:
		var r := Run.start({seed = 2, unlocked = Content.PARCELS.keys()})
		r.wave = 15
		r.people = 30
		r.chaos = chaos
		r.belt = belt("weights:3")
		var b := Battle.new(r.setup())
		b.boss._thief()
		b.fd[b.ftype.find(Content.Foe.THIEF)] = Battle.FAR - 6.0
		go(b, 0.5)
		same(short(b.theirs), "weights:%d" % (2 if chaos == 7 else 1), "what they have of your three at chaos level %d" % chaos)
		b.boss = null


func test_the_sender_gives_back_and_loses_it() -> void:
	var r := Run.start({seed = 2, unlocked = Content.PARCELS.keys()})
	r.wave = 20
	r.people = 30
	r.places = 7
	r.theirs = belt("empty gloves:3")
	var b := Battle.new(r.setup())
	b.boss._move("returns")
	same(short(b.theirs), "empty:1", "it is off their belt while it lies on the road")
	var p: Battle.Prop = b.props.filter(func(q: Battle.Prop) -> bool: return q.kind == Battle.Kind.PARCEL)[0]
	var hp := b.boss.hp
	b._open(p)
	check(b.boss.hp < hp, "signing for it hurts")
	check(Belts.find(b.belt, "gloves") >= 0 and b.belt[Belts.find(b.belt, "gloves")].lv == 3, "and all three are yours")
	b.boss = null


func test_a_boss_takes_the_gates_with_it() -> void:
	for w: int in Content.BOSS_WAVES:
		var r := Run.start({seed = 2, unlocked = Content.PARCELS.keys()})
		r.wave = w
		r.people = 20
		var b := Battle.new(r.setup())
		go(b, 4.0)
		var had := b.people()
		b.add_gate(0.0, 8.0, 5)
		b.add_gate(3.0, 40.0, -5)
		b.boss.d = 17.0
		b.boss.fall()
		go(b, STEP)
		same(b.props.filter(func(p: Battle.Prop) -> bool: return p.kind == Battle.Kind.GATE), [], "gates after boss %d" % w)
		go(b, 13.5)
		check(b.won and b.people() <= had, "nobody else has joined after boss %d" % w)
		b.boss = null


func test_a_boss_never_drops_its_coins_behind_you() -> void:
	var r := Run.start({seed = 2})
	r.wave = 5
	var b := Battle.new(r.setup())
	b.boss.d = -1.0  # where a charge ends
	b.boss.fall()
	check(b.coins.all(func(c: Array) -> bool: return c[1] > 3.0), "they can all be reached")
	b.boss = null


func test_the_coins_of_a_boss_fly_to_you() -> void:
	for w: int in Content.BOSS_WAVES:
		var r := Run.start({seed = 2, unlocked = Content.PARCELS.keys()})
		r.wave = w
		r.people = 20
		var b := Battle.new(r.setup())
		go(b, 4.0)
		b.squad_x = 3.8
		b.boss.x = -3.0
		b.boss.d = 17.0
		b.boss.fall()
		var all := b.purse + b.coins.size()
		b.add_parcel(-3.0, 40.0, "empty")  # it keeps the wave going, but not the coins
		go(b, 2.5)
		same([b.done, b.coins.size(), b.purse], [false, 0, all], "what boss %d leaves on the other side of the road is yours" % w)
		b.boss = null


func test_coins_that_are_left_fly_to_you() -> void:
	for late: bool in [false, true]:
		var b := Battle.new({wave = 6, people = 10, plan = {name = "", spawns = [], parcels = []}, seed = 5})
		b.add_foe(Content.Foe.BRUTE, 0.0, 50.0)
		for at: Vector2 in [Vector2(3.5, 1.8), Vector2(-3.5, 20.0), Vector2(3.5, 50.0)]:
			b.drop_coin(at.x, at.y, 1)
		go(b, 1.0)
		same([b.purse, b.coins.size()], [0, 3], "as long as they fight, you have to walk into them")
		b.fx[0] = -3.5
		b.fd[0] = -3.0
		b._fell(0, "shot")  # the last of them drops a fourth one behind you
		go(b, 0.8)
		if late:
			b.add_foe(Content.Foe.GRUNT, 0.0, 50.0)  # their Better Offer can still send somebody
		go(b, 1.5)
		same([b.purse, b.coins.size(), b.won], [4, 0, not late], "then all of them come, from far away and from behind you")


func test_mix_borrows_and_returns() -> void:
	var b := road({captain = "mix", belt = belt("coffee"), theirs = belt("weights:2 coffee"), their_places = 3})
	b.meter = 1.0
	b.start_chaos()
	same([b.you, b.them], [{coffee = 2, weights = 2}, {}], "everything is yours")
	go(b, 10.2)
	same([b.you, b.them], [{coffee = 1}, {weights = 2, coffee = 1}], "for ten seconds")


## Twelve of all sorts on their way, with that parcel on their belt and whoever comes along with it. Nobody of yours can fall.
func horde(id: String, copies := 5) -> Battle:
	var b := road({captain = "mix", theirs = belt("%s:%d" % [id, copies]), their_places = 9})
	b.add_foe(Content.Foe.THIEF, 0.0, 44.0)  # has nothing from their belt, and the last of the twelve takes its place in the arrays
	for i in 12:
		b.add_foe([Content.Foe.GRUNT, Content.Foe.RUNNER, Content.Foe.BRUTE][i % 3], i * 0.6 - 3.3, 44.0)
	b.fdead[0] = 1
	go(b, STEP)
	for s: Dictionary in WavePlan.extras(id, 0, copies, 0.0, b.rng):
		s.t = 0.0
		b._more([s])
	b.meter = 1.0
	b.immune = 99.0
	go(b, STEP)
	return b


## What an upgrade can make of those twelve: their health, what a shot does to it, how big they are, how many they take, and what they
## leave behind when they fall.
func look(b: Battle) -> Array:
	b.rng.seed = 1
	var out := []
	for i in 12:
		var had := b.fhp[i]
		b.hurt(i, 1.0)
		out.append([snappedf(had, 0.01), snappedf(had - b.fhp[i], 0.01), snappedf(b.fr[i], 0.01), b.ftouch[i]])
	var n := b.fn
	for i in 12:
		b._fell(i, "shot")
	return out + [b.booms.size(), b.coins.size(), b.fn - n]


## Everybody and everything on the road that came along with a parcel.
func along(b: Battle) -> Array:
	return range(b.fn).filter(func(i: int) -> bool: return b.fdead[i] == 0 and b.fflags[i] & Battle.MAIL) \
			+ b.props.filter(func(p: Battle.Prop) -> bool: return p.kind == Battle.Kind.COPTER and not p.gone)


func test_a_mix_up_takes_every_upgrade_off_them() -> void:
	var nothing := look(horde("empty"))
	for id: String in Content.PARCELS:
		var b := horde(id)
		b.start_chaos()
		same([along(b), look(b)], [[], nothing], "a horde is like any other as long as you have its %s" % id)
		b = horde(id)
		b.start_chaos()
		b.chaos_t = STEP
		go(b, STEP)
		same(look(b), look(horde(id)), "and like before when it has %s back" % id)


func test_their_helicopter_flies_for_you_during_a_mix_up() -> void:
	var b := horde("chopper")
	go(b, 3.0)
	var p: Battle.Prop = along(b)[0]
	p.hp = p.max_hp * 0.5
	b.events.clear()
	b.start_chaos()
	go(b, 9.9)
	var heard := b.events.map(func(e: Array) -> int: return e[0])
	same([along(b), heard.count(Battle.Ev.THROW)], [[], 0], "it bombs nobody")
	check(heard.has(Battle.Ev.TRACER), "and shoots at them")
	go(b, 0.2)
	same(along(b).size(), 1, "then it goes back")
	check(absf(along(b)[0].hp / p.max_hp - 0.5) < 0.05, "as damaged as it was")


func test_whoever_came_along_with_a_parcel_goes_back_with_it() -> void:
	for id: String in WavePlan.EXTRA:
		var b := horde(id, 2)
		var one: int = along(b)[0]
		b.fhp[one] *= 0.5
		b.ftouch[one] = mini(b.ftouch[one], 2)
		b.fstate[one] = 3 if id == "fireworks" else 0  # throws he has made
		var worn := [0.5, b.ftouch[one], b.fstate[one]]
		b.start_chaos()
		b.sn = 0  # nobody shoots
		b.back.append(99.0)
		b._deliver(id, 2)
		go(b, 4.0)
		same(along(b), [], "nobody is there because of %s, and nobody comes with two more of it" % id)
		b.chaos_t = STEP
		go(b, 5.0)
		var left := along(b).map(func(i: int) -> Array: return [snappedf(b.fhp[i] / b.fmax[i], 0.01), b.ftouch[i], b.fstate[i]])
		same([left.size(), left.count(worn)], [int(Content.value(id, "them", 4)), 1], "afterwards all of them are, and one is as worn as it was")
	var b := horde("muscle", 2)
	b.start_chaos()
	b.their_places = 1
	b._deliver("party", 1)
	b.chaos_t = STEP
	go(b, 1.0)
	same(along(b), [], "nobody goes back to a parcel they have lost in the meantime")
	b = horde("goose")
	var bites: int = b.goose.left
	b.start_chaos()
	same([b.goose.side, b.goose.left], [0, bites], "the goose comes over")
	b.chaos_t = STEP
	go(b, STEP)
	same(b.goose.left, bites, "and gets no more bites for it")


func test_a_wave_does_not_wait_for_those_who_are_with_you() -> void:
	var b := Battle.new({wave = 6, people = 10, captain = "mix", meter = 1.0, theirs = belt("muscle:2"), plan = {name = "", parcels = [], spawns = [
			{what = "foes", by = "muscle", type = Content.Foe.BRUTE, n = 1, x = 0.0, d = 50.0, t = 0.0}]}, seed = 5})
	go(b, STEP)
	b.start_chaos()
	b.chaos_t = 1.0
	go(b, 1.5)
	same([b.won, b.fn], [true, 0], "the road is clear")


func test_a_mix_up_starves_a_boss() -> void:
	for w: int in Content.BOSS_WAVES:
		var r := Run.start({seed = 2, captain = "mix", unlocked = Content.PARCELS.keys()})
		r.wave = w
		r.people = 20
		var plain := Battle.new(r.setup())
		r.theirs = belt("weights:3 hats:3")
		var b := Battle.new(r.setup())
		var full := b.boss.max_hp
		b.boss.hp *= 0.5
		b.boss.parts[0].hp *= 0.5
		b.meter = 1.0
		b.start_chaos()
		var had := b.boss.parts[0].hp
		b.boss.hit(b.boss.parts[0], 1.0)
		var tell := func(of: Battle) -> Array: return of.boss.parts.map(func(p: Battle.Prop) -> float: return snappedf(p.max_hp, 0.1))
		same([tell.call(b), snappedf(had - b.boss.parts[0].hp, 0.01)], [tell.call(plain), 1.0], "boss %d is as tough as one with nothing, and has no hats" % w)
		var share := b.boss.hp / b.boss.max_hp
		b.chaos_t = STEP
		go(b, STEP)
		check(is_equal_approx(b.boss.max_hp, full) and is_equal_approx(b.boss.hp / full, share), "and as tough as before when it is over")
		b.boss = null
		plain.boss = null


## However angry it is: a second to step aside for each of the four, and no light on the road as long as one is on its way.
func test_the_carrier_fires_one_missile_at_a_time() -> void:
	for angry: bool in [false, true]:
		var r := Run.start({seed = 2, unlocked = Content.PARCELS.keys()})
		r.wave = 15
		r.people = 30
		r.theirs = belt("coffee:5") if angry else []
		var b := Battle.new(r.setup())
		b._next = b._spawns.size()
		b.immune = 999.0
		if angry:
			b.boss.hp *= 0.3
			b.boss.patience = -60.0
		var shots := []
		var both := 0
		while b.time < 60.0:
			b.bn = 0  # nobody hits back
			b.step(STEP)
			for e: Array in b.events:
				if e[0] == Battle.Ev.THROW:
					shots.append(b.time)
			b.events.clear()
			if not b.lobs.is_empty() and not b.boss.warnings.is_empty():
				both += 1
		var gaps := range(1, shots.size()).map(func(i: int) -> float: return shots[i] - shots[i - 1])
		same(range(8).map(func(i: int) -> bool: return gaps[i] < 1.5), [true, true, true, false, true, true, true, false], "four and four")
		check(gaps.min() > 0.99, "one after the other, %.2f s apart" % gaps.min())
		same(both, 0, "never together with the light")
		b.boss = null


func test_the_same_wave_plays_the_same() -> void:
	var ends := []
	for i in 2:
		var r := Run.start({seed = 77, unlocked = Content.PARCELS.keys()})
		r.wave = 8
		r.people = 24
		var b := Battle.new(r.setup())
		while not b.done and b.time < 80.0:
			b.move = sin(b.time * 0.9)
			b.step(STEP)
		ends.append([b.people(), b.kills, b.lost, b.purse, b.signed, b.delivered, snappedf(b.time, 0.01)])
	same(ends[1], ends[0], "twice the same steps")


## Every recipe and boss, against squads that carry every parcel at once and hordes that do, with good and with idle hands: whatever
## happens, a wave has to come to an end, and nothing may break.
func test_every_wave_ends() -> void:
	var all := Content.PARCELS.keys()
	for w in range(1, 21):
		var ids: Array = ["boss"] if Content.BOSS_WAVES.has(w) else Content.RECIPES.keys().filter(func(id: String) -> bool:
			return w >= Content.RECIPES[id].from and w <= Content.RECIPES[id].to)
		for id: String in ids:
			var r := Run.start({seed = w * 31 + ids.find(id), captain = Content.CAPTAINS.keys()[(w + ids.find(id)) % 6], unlocked = all,
				chaos = 8 if w % 2 else 0})
			r.wave = w
			r.recipes[w] = id
			r.people = 30
			r.room = 55
			r.places = 8
			r.their_places()
			r.belt = belt(" ".join(all.slice((w * 5) % 20, (w * 5) % 20 + 8)))
			r.theirs = belt(" ".join(all.slice((w * 7) % 22, (w * 7) % 22 + 5)))
			var b := Battle.new(r.setup())
			var bot := Bot.new("random", 0.7, w)
			bot.run = r
			while not b.done and b.time < 400.0:
				b.move = bot.walk(b, 1.0 / 30.0) if w % 3 else 0.0
				if b.can_chaos():
					b.start_chaos()
				b.step(1.0 / 30.0)
				b.events.clear()
			check(b.done, "wave %d (%s) is still going after %d s: %d foes, %d things on the road" % [w, id, int(b.time), b.fn, b.props.size()])
			r.finish(b)
			b.boss = null
