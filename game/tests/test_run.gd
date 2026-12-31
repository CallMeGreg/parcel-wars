extends TestSuite


func start(more := {}) -> Run:
	var setup := {seed = 11, captain = "pip", unlocked = Content.PARCELS.keys()}
	setup.merge(more, true)
	return Run.start(setup)


## A battle that has just been won, without playing it.
func won(r: Run) -> Battle:
	r.phase = "wave"
	var b := Battle.new(r.setup())
	b.won = true
	b.done = true
	return b


func test_a_seed_is_a_whole_run() -> void:
	var a := start()
	var b := start()
	for w in range(1, 21):
		same(a.manifest(w), b.manifest(w), "deliveries of wave %d" % w)
	same(a.recipes, b.recipes, "waves")
	same(a.to_dict(), b.to_dict(), "everything else")
	check(a.recipes != start({seed = 12}).recipes or a.catalogue != start({seed = 12}).catalogue, "another seed is another run")


func test_saving_changes_nothing() -> void:
	var a := start({stamps = {headcount = 2, bubble_wrap = 1}, chaos = 2})
	a.wave = 8
	a.coins = 99
	a._open_depot()
	a.buy(1)
	var b := Run.from_dict(JSON.parse_string(JSON.stringify(a.to_dict())))
	same(b.to_dict(), a.to_dict(), "after a trip through the save file")
	same(b.setup().seed, a.setup().seed, "and the next wave is the same one")
	a.shuffle_shelf()
	b.shuffle_shelf()
	same(b.shelf, a.shelf, "and so is the next shelf")


func test_deliveries() -> void:
	for s in 60:
		var r := start({seed = s})
		same(r.catalogue.size(), 13, "size of the catalogue")
		check(r.catalogue.has("empty"), "there is always an Empty Box")
		for w in range(1, 21):
			var m := r.manifest(w)
			var want: Array = [0] if w in [1, 20] else ([2] if w in [5, 10, 15] or w < 8 else ([2, 3] if w < 11 else [3, 4]))
			check(want.has(m.size()), "wave %d of seed %d brings %d" % [w, s, m.size()])
			for id: String in m:
				same(m.count(id), 1, "%s twice in wave %d" % [id, w])
	same(start({guided = true}).manifest(2), ["coffee", "hats"], "the first choice of a first run")


func test_every_captain_parcel_exists() -> void:
	for id: String in Content.CAPTAINS:
		same(start({captain = id}).belt.size(), 1, "%s brings something" % id)


func test_penny_starts_with_the_coins_she_says() -> void:
	var r := start({captain = "penny"})
	check(Content.CAPTAINS.penny.trait_text.contains("Starts with %d coins" % r.coins), "she has %d" % r.coins)


func test_a_full_belt_has_to_be_sorted_out() -> void:
	var r := start()
	r.wave = 6
	r.coins = 200
	r.belt = belt("coffee hats ice flyers")
	r.places = 4
	r.shelf = [{id = "gloves", lv = 1, price = 5, red = false, sold = false}, {id = "ice", lv = 2, price = 5, red = false, sold = false}]
	check(r.buy(1), "a copy")
	same(short(r.belt), "coffee:1 hats:1 ice:3 flyers:1", "goes on its stack")
	check(r.buy(0), "something new")
	check(not r.ready_to_go(), "is in your hands, and the Depot stays open")
	r.place(0, 1)
	same(short(r.belt), "coffee:1 gloves:1 ice:3 flyers:1", "swapped with one on the belt")
	same(short(r.hand), "hats:1", "which is in your hands now")
	r.sell(r.hand, 0)
	check(r.ready_to_go(), "sold, and then you can go")
	check(not r.buy(0), "what is sold is sold")


func test_the_shop_does_not_sell_a_sixth() -> void:
	var r := start()
	r.wave = 6
	r.coins = 200
	r.belt = belt("coffee:5 hats:4 sticker")
	r.shelf = [{id = "coffee", lv = 1, price = 5, red = false, sold = false}, {id = "hats", lv = 2, price = 5, red = false, sold = false},
			{id = "ice", lv = 1, price = 5, red = false, sold = false}]
	check(r.maxed("coffee") and not r.can_buy(0) and not r.buy(0), "five coffees are all a slot can hold")
	same([r.coins, r.shelf[0].sold, short(r.belt)], [200, false, "coffee:5 hats:4 sticker:1"], "nothing is paid and nothing changes hands")
	check(r.buy(1), "four hats are not five, whatever a sticker adds to them")
	check(r.maxed("hats"), "now they are")
	r.belt = belt("gloves flyers weights dolls")
	r.hand = belt("ice:5")
	check(not r.can_buy(2), "what waits in your hands counts too")


func test_the_shelf_has_nothing_you_cannot_use() -> void:
	for s in 40:
		var r := start({seed = s, chaos = 3})
		r.wave = 12
		r.coins = 999
		r.belt = r.catalogue.slice(0, 5).map(func(id: String) -> Dictionary: return Belts.parcel(id, Content.MOST))
		r._open_depot()
		for k in 6:
			check(range(r.shelf.size()).all(r.can_buy), "seed %d has %s for somebody with %s" % [s, r.shelf.map(func(o: Dictionary) -> String: return o.id), short(r.belt)])
			r.shuffle_shelf()


func test_the_counter_copies_only_what_has_room() -> void:
	var r := start()
	r.coins = 200
	r.belt = belt("coffee:5 empty hats:4")
	r.counter = {what = "raise", price = 5, sold = false}
	same(range(4).map(r.can_copy), [false, false, true, false], "neither five of something nor nothing")
	check(r.counter_helps() and not r.use_counter(0) and r.coins == 200, "a sixth coffee is not for sale here either")
	r.belt = belt("coffee:5 empty")
	check(not r.counter_helps(), "then there is nothing to copy")
	r.counter = {what = "recall", price = 5, sold = false}
	check(not r.counter_helps(), "and nothing to take away from somebody who has nothing")


## Two stacks of the same parcel would be a way round the limit.
func test_a_parcel_has_one_stack() -> void:
	var r := start()
	r.wave = 6
	r.coins = 200
	r.belt = belt("coffee hats gloves flyers")
	r.hand = belt("ice:2")
	r.sell(r.belt, 0)
	r.shelf = [{id = "ice", lv = 1, price = 5, red = false, sold = false}]
	r.buy(0)
	same([short(r.belt), short(r.hand)], ["hats:1 gloves:1 flyers:1 ice:3", ""], "bought with some of it in your hands")
	var old := r.to_dict()
	old.merge({belt = belt("ice:4 hats ice:2"), hand = belt("hats:2")}, true)
	r = Run.from_dict(old)
	same([short(r.belt), short(r.hand)], ["ice:5 hats:3", ""], "older saves can have two")


func test_a_tent_makes_room() -> void:
	var r := start()
	r.wave = 6
	r.coins = 200
	r.room = 35
	r.people = 35
	check(not r.hire(), "the squad is full")
	r.belt = belt("coffee tent:2")
	same(r.limit(), 42, "a bigger squad")
	check(r.hire(), "there is room again")
	same(r.people, 39, "for four more")
	r.belt = belt("coffee mirror")
	r.theirs = belt("ice tent")
	same(r.limit(), 39, "a tent in the mirror is a tent")
	r.wave = 5
	r.people = 39
	r.belt = belt("coffee")
	r.theirs = []
	r.room = 25
	r.finish(won(r))
	same([r.room, r.people], [35, 39], "whoever is too many stays, but nobody else joins")


## What points at something else says what that is, and what it comes to.
func test_brackets_say_what_it_comes_to() -> void:
	var r := start({stamps = {bubble_wrap = 1, junk_mail = 1}})
	r.wave = 13
	r.people = 27
	r.room = 45
	r.places = 8
	r.belt = belt("weights:5 mirror coffee:3 sticker ticking tent")
	r.belt[4].age = 1
	r.theirs = belt("empty coffee")
	var say := func(side: String, i: int) -> String:
		var p: Dictionary = r.counted(side)[i]
		return r.effect(p.id, side, p.lv + p.plus, i).replace("\u00a0", " ")
	same(say.call("you", 0), "Your shots hit 78% harder.", "six dumbbells, thanks to Bubble Wrap")
	same(say.call("you", 1), "1× of the newest Enemy Upgrade. (Now (3 + 2)× Coffee: You run and shoot 46% faster.)", "a mirror")
	same(say.call("you", 3), "The parcel to its left counts 1 more. (Now (3 + 2)× Coffee: You run and shoot 46% faster.)", "a sticker")
	same(say.call("you", 4), "You will want to be rid of it by then. (It goes off after 2 more waves, with Priority Sticker and Family Tent.)", "a bomb")
	same(say.call("you", 5), "Your squad holds 4 more people (49 in all), and 4 join before every wave.", "a tent")
	same(say.call("them", 0), "Enemies carry it around anyway. (Junk Mail: it takes up 2 slots.)", "a stamp that has to do with it")
	same(r.effect("mirror", "them", 2), "2× of whatever is last in Your Upgrades. (Now 2× Family Tent: Every enemy crowd is 3 bigger.)", "a mirror they don't have yet")
	same([r.effect("chain", "you", 1), r.effect("chain", "them", 1)], ["Lose 10% of your friendlies every wave you hold it.", "10% fewer enemies."], "a letter does without")
	same(r.effect("megaphone", "you", 1), "Your shots hit 0.8% harder for each of your people (22% for all 27).", "all of them together")
	r.theirs = belt("coffee empty")
	same(r.effect("mirror", "you", 1), "1× of the newest Enemy Upgrade. (Now Empty Box, so nothing.)", "a mirror that shows nothing")
	r.theirs = []
	same(r.effect("mirror", "you", 1), "1× of the newest Enemy Upgrade. (There is none yet.)", "or nobody")
	r.belt = belt("sticker coffee")
	r.theirs = belt("sticker")
	same(say.call("you", 0), "The parcel to its left counts 1 more. (nothing currently)", "a sticker with nothing to its left")
	same(say.call("them", 0), "What the enemy got just before it counts 1 more. (nothing currently)", "or with nothing before it")


## For a parcel that is still on the shelf or on its way, they say what it will come to. Five is the most, stickers don't simply add up, and
## the enemy's newest goes to the end and may push something out.
func test_brackets_know_what_will_be() -> void:
	var r := start()
	r.wave = 13
	r.theirs = belt("hats sticker weights:2")
	same(r.now("sticker", "them", 1).replace("\u00a0", " "), "(Now (2 + 2)× Dumbbells: Enemies are 70% tougher.)", "a second sticker moves on with the first")
	r.places = 6
	var g := RandomNumberGenerator.new()
	g.seed = 5
	var ids := ["mirror", "sticker", "tent", "coffee", "hats", "weights", "jumbo", "empty", "ticking", "chain"]
	for i in 400:
		r.stamps = {bubble_wrap = 3} if i % 4 == 0 else {}
		r.belt = []
		r.hand = []
		r.theirs = []
		for k in 5:
			Belts.put(r.belt, 6, ids[g.randi() % ids.size()], g.randi_range(1, 5))
			Belts.push(r.theirs, r.their_places(), ids[g.randi() % ids.size()], g.randi_range(1, 5))
		var id: String = ids[i % 3]
		var side: String = ["you", "them"][i % 2]
		var lv := g.randi_range(1, 3)
		var had := "%s gets %d %s with %s against %s" % [side, lv, id, short(r.belt), short(r.theirs)]
		var says := r.now(id, side, lv)
		if side == "you":
			r._mine(id, lv)
		else:
			r._to_them(id, lv)
		var at := Belts.find(r.belt if side == "you" else r.theirs, id)
		var p: Dictionary = r.counted(side)[at]
		same(says, r.now(id, side, p.lv + p.plus, at), had)


func test_selling_pays_a_fifth_and_arms_nobody() -> void:
	var r := start()
	r.wave = 12
	r.belt = belt("coffee gloves:3 empty")
	same(r.belt.map(func(p: Dictionary) -> int: return r.price(p.id, p.lv)), [15, 33, 3], "what they cost today")
	same(r.belt.map(r.worth), [3, 6, 0], "a fifth of it, rounded down")
	var had := r.coins
	r.sell(r.belt, 1)
	same([r.coins - had, short(r.belt), r.theirs, r.tally.delivered], [6, "coffee:1 empty:1", [], 0], "paid, gone, and the enemy has nothing")
	r.stamps = {recycling = 3}
	same(r.belt.map(r.worth), [6, 1], "the Recycling stamp pays more")


func test_nobody_gets_rich_by_buying_and_selling() -> void:
	var r := start({captain = "penny", stamps = {haggler = 3, red_tape = 3, recycling = 3}})
	for w in range(2, 21):
		r.wave = w
		for id: String in Content.PARCELS:
			for lv in range(1, Content.MOST + 1):
				check(r.worth(Belts.parcel(id, lv)) <= r.price(id, lv, true), "%s ×%d in wave %d" % [id, lv, w])


func test_red_tags() -> void:
	var r := start()
	r.wave = 12
	r.coins = 100
	r.shelf = [{id = "dolls", lv = 2, price = 9, red = true, sold = false}, {id = "ice", lv = 1, price = 9, red = false, sold = false},
			{id = "hats", lv = 1, price = 9, red = false, sold = false}]
	r.shuffle_shelf()
	same(r.shelf.filter(func(o: Dictionary) -> bool: return o.red).map(func(o: Dictionary) -> String: return o.id), ["dolls"], "shuffling does not get rid of one")
	r.leave()
	same(short(r.theirs), "dolls:2", "not bought, it is theirs")
	r = start()
	r.wave = 12
	r.coins = 100
	r.shelf = [{id = "dolls", lv = 2, price = 9, red = true, sold = false}]
	r.buy(0)
	r.leave()
	same(r.theirs, [], "bought, it is not")


func test_a_red_tag_lapses_when_you_have_five() -> void:
	var r := start()
	r.wave = 12
	r.coins = 100
	r.belt = belt("dolls:4")
	r.shelf = [{id = "dolls", lv = 1, price = 9, red = true, sold = false}]
	check(r.on_hold(r.shelf[0]), "one more could be bought")
	r.counter = {what = "raise", price = 5, sold = false}
	r.use_counter(0)
	check(not r.on_hold(r.shelf[0]), "five from the counter, and it can't")
	r.leave()
	same(r.theirs, [], "so they don't get it over your head either")


func test_fine_print_holds_up_a_red_tag() -> void:
	var r := start({stamps = {fine_print = 2}})
	r.wave = 3
	r.shelf = [{id = "hats", lv = 2, price = 9, red = true, sold = false}]
	r.leave()
	same(r.theirs, [], "nothing yet")
	r.finish(won(r))
	same(Belts.find(r.theirs, "hats"), -1, "still nothing")
	r.finish(won(r))
	check(Belts.find(r.theirs, "hats") >= 0, "two waves later they have it")


func test_a_boss_makes_you_bigger() -> void:
	var r := start()
	r.wave = 5
	r.people = 6
	r.finish(won(r))
	same([r.places, r.room], [5, 35], "places and room")
	same(r.people, ceili(35 * 0.67), "and recruits fill two thirds of it")
	r.wave = 5
	r.people = 34
	r.finish(won(r))
	same(r.people, 42, "at least eight join")


func test_what_happened_on_the_road_comes_home() -> void:
	var r := start()
	r.wave = 7
	r.belt = belt("coffee hats weights flyers")
	r.places = 4
	r.theirs = belt("ice")
	var b := won(r)
	b._sign_for("coffee", 1)
	b._sign_for("gloves", 1)
	b._deliver("dolls", 1)
	b.taken["weights"] = true
	b._deliver("weights", 1)
	b.purse = 7
	var had := r.coins
	r.finish(b)
	same(short(r.belt), "coffee:2 hats:1 flyers:1 gloves:1", "the stolen one is gone, and what had no place gets it")
	same(short(r.theirs), "ice:1 dolls:1 weights:1", "their belt")
	same(r.coins - had, 7 + Tune.wage(7), "coins")
	same([r.tally.signed, r.tally.delivered], [2, 2], "the tally")
	check(r.receipt.news.any(func(n: Dictionary) -> bool: return n.what == "stolen"), "the receipt says so")


func test_the_chain_letter_goes_to_and_fro() -> void:
	var r := start()
	r.wave = 3
	r.belt = belt("coffee chain")
	r.finish(won(r))
	same([Belts.find(r.belt, "chain"), Belts.find(r.theirs, "chain") >= 0], [-1, true], "theirs after a wave")
	r.finish(won(r))
	same([Belts.find(r.theirs, "chain"), Belts.find(r.belt, "chain") >= 0], [-1, true], "and back")


func test_a_lost_wave_ends_the_run() -> void:
	var r := start()
	r.wave = 9
	r.phase = "wave"
	var b := Battle.new(r.setup())
	b.done = true
	r.finish(b)
	same([r.phase, r.wave], ["over", 9], "it ends where it fell")


func test_the_last_wave_wins_it() -> void:
	var r := start()
	r.wave = 20
	r.finish(won(r))
	same(r.phase, "won", "after wave 20")
