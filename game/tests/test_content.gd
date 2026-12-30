extends TestSuite


func test_everything_has_its_picture_and_its_model() -> void:
	for id: String in Content.PARCELS:
		check(ResourceLoader.exists("res://assets/parcels/%s.png" % id), "no picture of %s" % id)
		check(Models.names().has("item_" + id), "no model of %s" % id)
	for id: String in Content.CAPTAINS:
		check(ResourceLoader.exists("res://assets/parcels/captain_%s.png" % id), "no picture of %s" % id)
		check(Models.names().has("captain_" + id), "no model of %s" % id)


func test_texts_say_their_number() -> void:
	for id: String in Content.PARCELS:
		var p: Dictionary = Content.PARCELS[id]
		for side: String in ["you", "them"]:
			var changes: bool = p[side][0] != p[side][-1]
			if id == "jumbo" and side == "you":
				changes = false  # says "much harder" on purpose
			same(String(p[side + "_text"]).contains("{n}") or String(p[side + "_text"]).contains("{nth}"), changes, "%s for %s names its number" % [id, side])
	for id: String in Content.STAMPS:
		var s: Dictionary = Content.STAMPS[id]
		check(s.you[0] == s.you[-1] or String(s.text).contains("{n}"), "the %s stamp names its number" % id)


func test_texts_count_to_one() -> void:
	var texts := []
	for id: String in Content.PARCELS:
		for n in range(1, Content.MOST + 6):
			texts.append_array([Content.effect(id, "you", n), Content.effect(id, "them", n)])
	for id: String in Content.STAMPS:
		for n in range(1, 4):
			texts.append(Content.stamp_text(id, n))
	var wrong := RegEx.create_from_string("[{}|]|(?<![.\\d])1 (more )?(pitchers|brutes|enemies|coins|waves|seconds|times|shuffles|slots)\\b")
	for t: String in texts:
		check(wrong.search(t) == null, t)
	same(Content.effect("muscle", "them", 1), "1 more brute a wave.", "one")
	same(Content.effect("muscle", "them", 3), "4 more brutes a wave.", "many")
	same(Content.stamp_text("regular", 1), "The first shuffle in every Depot is free.", "one, unnamed")
	same([1, 2, 3, 4, 11, 12, 13, 21, 22].map(Content.ordinal), ["1st", "2nd", "3rd", "4th", "11th", "12th", "13th", "21st", "22nd"], "in order")


func test_nobody_is_more_than_everybody() -> void:
	for id: String in Content.PARCELS:
		for side: String in ["you", "them"]:
			var p: Dictionary = Content.PARCELS[id]
			if RegEx.create_from_string("[{]n[}]% of (your|enem|fallen)").search(p[side + "_text"]):
				check(Content.value(id, side, 40) <= (200.0 if p.has(side + "_over") else 100.0), "%s for %s" % [id, side])
	same(Content.effect("hats", "you", 6, "(4 of 38)"), "Everyone wears one, and 10% wear two (4 of 38). Fresh every wave.", "a sixth hat")
	same(Content.effect("hats", "you", 5, "(38 of 38)"), "100% of your people wear one (38 of 38). Fresh every wave.", "five are enough for everybody")


## A sound that is asked for by a name nobody knows would simply be missing.
func test_every_sound_exists() -> void:
	var call_ := RegEx.create_from_string("(?:App\\.play|_often|Sfx\\.hum|Sfx\\.play)\\(\"([a-z_]+)\"(?: if [^)]*? else \"([a-z_]+)\")?")
	var known := Sfx.names() + Sfx.tracks()
	for path in _scripts("res://src"):
		for m in call_.search_all(FileAccess.get_file_as_string(path)):
			for k in [1, 2]:
				if m.get_string(k) != "":
					check(known.has(m.get_string(k)), "%s plays '%s'" % [path.get_file(), m.get_string(k)])


func test_every_wave_has_something_to_be() -> void:
	for w in range(1, 21):
		if not Content.BOSS_WAVES.has(w):
			var n := Content.RECIPES.keys().filter(func(id: String) -> bool: return w >= Content.RECIPES[id].from and w <= Content.RECIPES[id].to).size()
			check(n >= (1 if w <= 2 else (2 if w <= 4 else 5)), "only %d kinds of wave %d" % [n, w])


func _scripts(folder: String) -> Array:
	var out := []
	for f in DirAccess.get_files_at(folder):
		if f.ends_with(".gd"):
			out.append(folder + "/" + f)
	for d in DirAccess.get_directories_at(folder):
		out.append_array(_scripts(folder + "/" + d))
	return out
