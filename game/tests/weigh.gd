extends SceneTree
## Weighs parcels: plays the same waves with and without one, on your belt or on theirs, and prints how many people are left.
##
##   -- --wave=13 --side=them --ids=hats,coffee --copies=2 --runs=24     (copies=0: as many as a parcel holds at that point)


func _init() -> void:
	var a := {wave = "13", side = "them", ids = "", copies = "0", runs = "24", hands = "0.8", people = "", extra = ""}
	for arg in OS.get_cmdline_user_args():
		var pair := arg.trim_prefix("--").split("=")
		if pair.size() == 2:
			a[pair[0]] = pair[1]
	var wave := int(a.wave)
	var zone := Content.zone(wave)
	# A squad that is keeping up, with an ordinary belt.
	var plain: Dictionary = [{weights = 1}, {weights = 2, fireworks = 1, coffee = 1}, {weights = 3, fireworks = 2, needles = 2, coffee = 2},
		{weights = 4, fireworks = 3, needles = 3, coffee = 3, hats = 2, sauce = 1}][zone]
	var copies := int(a.copies) if int(a.copies) > 0 else int([1, 2, 2, 3][zone])
	if a.has("you"):
		plain = {}
		for e in String(a.you).split("+", false):
			plain[e.split(":")[0]] = int(e.split(":")[1])
	var people := int(a.people) if a.people != "" else roundi((25 + zone * 10) * 0.8)
	for id: String in String(a.ids).split(",", false):
		var left := 0.0
		var won := 0
		var secs := 0.0
		for i in int(a.runs):
			var you := plain.duplicate()
			var them := {}
			for e in String(a.extra).split("+", false):
				them[e.split(":")[0]] = int(e.split(":")[1])
			if id != "none":
				if a.side == "you":
					you[id] = int(you.get(id, 0)) + copies
				else:
					them[id] = int(them.get(id, 0)) + copies
			var can: Array = Content.RECIPES.keys().filter(func(r: String) -> bool: return wave >= Content.RECIPES[r].from and wave <= Content.RECIPES[r].to)
			if can.is_empty():
				can = [""]
			var plan := WavePlan.make({wave = wave, recipe = can[i % can.size()], parcels = [], them = them, seed = 100 + i})
			var b := Battle.new({wave = wave, people = people, room = 110, you = you, them = them, captain = "pip", plan = plan, seed = 500 + i})
			b.quiet = true
			var bot := Bot.new("both", float(a.hands), i)
			var steps := 0
			while not b.done and steps < 9000:
				b.move = bot.walk(b, 1.0 / 30.0)
				if bot.wants_chaos(b):
					b.start_chaos()
				b.step(1.0 / 30.0)
				steps += 1
			b.boss = null
			left += b.people() if b.won else 0.0
			won += 1 if b.won else 0
			secs += b.time
		print("WEIGHT ", JSON.stringify({id = id, copies = copies, side = a.side, wave = wave, left = left / int(a.runs), won = float(won) / int(a.runs), secs = secs / int(a.runs)}))
	quit()
