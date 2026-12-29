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
