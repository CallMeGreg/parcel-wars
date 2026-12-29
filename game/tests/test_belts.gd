extends TestSuite


func test_your_belt_stacks_and_fills() -> void:
	var b := belt("coffee hats")
	check(Belts.put(b, 2, "coffee", 2), "a copy fits on a full belt")
	same(short(b), "coffee:3 hats:1", "copies share a place")
	check(not Belts.put(b, 2, "ice"), "something new does not fit on a full belt")
	Belts.put(b, 2, "coffee", 9)
	same(b[0].lv, Content.MOST, "a stack has a limit")


func test_theirs_is_a_queue() -> void:
	var b := belt("coffee hats")
	same(short(Belts.push(b, 2, "ice")), "coffee:1", "the oldest falls off")
	same(short(b), "hats:1 ice:1", "what is left")
	same(short(Belts.push(b, 2, "hats")), "", "a copy pushes nothing off")
	same(short(b), "ice:1 hats:2", "a stack that grows is the newest again")


func test_junk_takes_more_room_with_the_stamp() -> void:
	var b := belt("coffee hats")
	same(short(Belts.push(b, 3, "empty", 1, 2)), "coffee:1", "an Empty Box counts for two")
	same(Belts.used(b, 2), 3, "places taken")
	b = belt("coffee")
	Belts.push(b, 1, "empty", 1, 3)
	same(short(b), "empty:1", "a box too large for the belt still goes on it")


func test_effects_between_neighbours() -> void:
	same(Belts.effective(belt("coffee sticker hats"), []), {coffee = 2, hats = 1}, "a sticker lifts the parcel before it")
	same(Belts.effective(belt("sticker coffee"), []), {coffee = 1}, "a sticker with nothing before it does nothing")
	same(Belts.effective(belt("mirror:2"), belt("ice hats:3")), {hats = 2}, "a mirror copies their newest, as often as there are mirrors")
	same(Belts.effective(belt("mirror hats:3"), belt("ice hats")), {hats = 4}, "a mirror adds to what is there")
	same(Belts.effective(belt("mirror"), belt("ice mirror")), {}, "two mirrors show nothing")
	same(Belts.effective(belt("mirror"), []), {}, "a mirror without a belt to look at")
	same(Belts.effective(belt("coffee hats"), [], 2), {coffee = 3, hats = 1}, "Bubble Wrap lifts the first parcel")


func test_ticking_parcel_takes_its_neighbours() -> void:
	var b := belt("coffee ticking hats ice")
	same(Belts.pass_wave(b), [], "wave 1")
	same(Belts.pass_wave(b), [], "wave 2")
	same(Belts.pass_wave(b), [{what = "burst", ids = ["hats", "coffee"]}], "it goes off after the third")
	same(short(b), "ice:1", "the rest stays")
	b = belt("ticking")
	b[0].age = 2
	Belts.pass_wave(b)
	same(b, [], "alone on the belt")


func test_numbers_past_the_last_copy_keep_their_meaning() -> void:
	for id: String in Content.PARCELS:
		for side: String in ["you", "them"]:
			var steps: Array = Content.PARCELS[id][side]
			same(steps.size(), Content.MOST, "%s has a number for every copy" % id)
			var falling: bool = steps[-1] < steps[0]
			for n in range(2, 9):
				var a := Content.value(id, side, n - 1)
				var b := Content.value(id, side, n)
				check(b <= a if falling else b >= a, "%s for %s turns round at %d" % [id, side, n])
			if falling:
				check(Content.value(id, side, 9) >= minf(float(steps[-1]), 1.0), "%s for %s stays above nothing" % [id, side])
