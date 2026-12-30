extends TestSuite


func over(wave: int, chaos := 0) -> Run:
	var r := Run.start({seed = 3, chaos = chaos})
	r.wave = mini(wave, 20)
	r.phase = "won" if wave > 20 else "over"
	return r


func test_the_loyalty_card() -> void:
	var p := Profile.new()
	same(p.close(over(4)).punched, 3, "three waves cleared, three holes")
	same([p.punches, p.picks], [3, 0], "not full yet")
	p.close(over(9))
	same([p.punches, p.picks], [1, 1], "eleven holes are a stamp and one hole")
	p.close(over(21))
	same([p.punches, p.picks], [1, 3], "a whole run is two more")


func test_every_captain_has_a_record() -> void:
	var p := Profile.new()
	var run := func(captain: String, wave: int) -> void:
		var r := over(wave)
		r.captain = captain
		p.close(r)
	run.call("pip", 9)
	run.call("pip", 4)
	run.call("moose", 20)
	same([p.records, p.beaten], [{pip = 9, moose = 20}, {}], "the furthest wave of each, and reaching wave 20 is not beating it")
	run.call("moose", 21)
	run.call("moose", 6)
	same([p.records, p.beaten], [{pip = 9, moose = 20}, {moose = 1}], "beaten once is beaten for good")


func test_records_from_before_there_were_any() -> void:
	var old := {best = 4, runs = 3, wins = 0}
	same(Profile.from_dict(old).records, {pip = 4}, "as long as there was only Pip, the best is his")
	same(Profile.from_dict({best = 17, runs = 30, wins = 0}).records, {}, "after that nobody knows whose it was")


func test_stamps_say_what_they_come_to() -> void:
	var p := Profile.new()
	same(p.stamp_text("headcount", 1), "Start with 3 more people (6 in all).", "people")
	same(p.stamp_text("bubble_wrap", 1), "The first of Your Upgrades (Coffee, to begin with) counts 1 more.", "the first upgrade")
	p.captain = "penny"
	same(p.stamp_text("allowance", 2), "Start with 14 extra coins (34 in all).", "coins, with Penny's own")
	for id: String in Content.STAMPS:
		if id in ["headcount", "allowance"]:
			var r := Run.start({seed = 5, captain = "penny", stamps = {id: 2}})
			check(p.stamp_text(id, 2).contains("(%d in all)" % (r.people if id == "headcount" else r.coins)), "%s says what the run starts with" % id)
	same(p.stamp_text("skeet", 2), "Couriers fall twice as fast and drop 2 extra coins (3 in all).", "what a courier drops")
	var b := Battle.new({wave = 6, plan = {name = "", spawns = [], parcels = []}, belt = belt("empty:3"), stamps = {skeet = 2, box_fort = 1}})
	b._hit_prop(b.add_prop(Battle.Kind.COURIER, 0.0, 5.0, 0.7, 0.6, 1.0), 5.0)
	same([b.coins.size(), b.guard], [3, 5], "and it does; and a stack of Empty Boxes counts once")


func test_a_stamp_to_keep() -> void:
	var p := Profile.new()
	p.picks = 1
	var two := words(p.offer())
	same(words(p.offer()), two, "the offer stays the same until it is taken")
	check(two.size() == 2 and two[0] != two[1], "two different ones")
	p.take(two[0])
	same([p.stamps, p.picks], [{two[0]: 1}, 0], "one kept, and nobody gets the other one")
	same(p.on_envelope(), {two[0]: 1}, "it goes on the envelope by itself")
	for id: String in Content.STAMPS:
		var r := Run.start({seed = 5, stamps = {id: 1}})
		same([r.theirs, r.their_levels(), r.their_places()], [[], {}, 2], "%s gives the enemy nothing" % id)


func test_the_album_can_be_filled() -> void:
	var p := Profile.new()
	var n := 0
	while not p.offer().is_empty() and n < 200:
		p.take(p.offer()[0])
		n += 1
	same(p.room_for_stamps(), 0, "every stamp at its top after %d picks" % n)
	p.close(over(20))
	same(p.picks, 0, "and then there is nothing left to pick")


func test_unlocks() -> void:
	var p := Profile.new()
	same([words(p.captains()), p.tier(), p.stamp_places()], [["pip"], 0, 3], "at the beginning")
	var news := p.close(over(7))
	same([words(news.captains), news.tier, news.places], [["moose"], 1, 1], "past the first boss")
	news = p.close(over(21))
	same([p.wins, p.chaos_open, news.chaos], [1, 1, 1], "a win opens chaos level 1")
	same(p.captains().size(), Content.CAPTAINS.size(), "and everybody is there")
	p.close(over(21))
	same(p.chaos_open, 1, "winning the same level again opens nothing")
	p.close(over(21, 1))
	same(p.chaos_open, 2, "winning level 1 opens level 2")


func test_saving_changes_nothing() -> void:
	var p := Profile.new()
	p.close(over(13))
	p.take("skeet")
	p.meet("goose", "them")
	same(Profile.from_dict(JSON.parse_string(JSON.stringify(p.to_dict()))).to_dict(), p.to_dict(), "after a trip through the save file")
