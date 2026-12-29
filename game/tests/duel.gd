extends SceneTree
## One wave, the same squad, many times: how many are left, and what took the others.
##
##   -- --wave=15 --people=42 --runs=40 --you=weights:3,fireworks:2,needles:1,hats:2 --them=coffee:1,hats:1 --chaos=0


func _init() -> void:
	var a := {wave = "15", people = "42", runs = "40", you = "weights:3,fireworks:2,needles:1,hats:2", them = "coffee:1,hats:1", chaos = "0", hands = "0.85", captain = "pip", recipe = ""}
	for arg in OS.get_cmdline_user_args():
		var pair := arg.trim_prefix("--").split("=")
		if pair.size() == 2:
			a[pair[0]] = pair[1]
	var how := {}
	var won := 0
	var left := 0.0
	var secs := 0.0
	for i in int(a.runs):
		var run := Run.start({seed = 900 + i, captain = a.captain, unlocked = Content.PARCELS.keys()})
		run.wave = int(a.wave)
		run.people = int(a.people)
		run.room = 25 + 10 * Content.zone(run.wave)
		run.places = 4 + Content.zone(run.wave)
		run.chaos = int(a.chaos)
		if a.recipe != "":
			run.recipes[run.wave] = a.recipe
		run.belt = _parcels(a.you)
		run.theirs = _parcels(a.them)
		var b := Battle.new(run.setup())
		var bot := Bot.new("both", float(a.hands), i)
		bot.run = run
		while not b.done and b.time < 300.0:
			b.move = bot.walk(b, 1.0 / 30.0)
			if bot.wants_chaos(b):
				b.start_chaos()
			b.step(1.0 / 30.0)
			for e: Array in b.events:
				if e[0] == Battle.Ev.LOST:
					how[e[3]] = int(how.get(e[3], 0)) + 1
			b.events.clear()
		b.boss = null
		won += 1 if b.won else 0
		left += b.people()
		secs += b.time
	for k: String in how:
		how[k] = snappedf(how[k] / float(a.runs), 0.1)
	print("DUEL wave %s people %s: won %d%%, left %.1f, %.0f s, fallen %s" % [a.wave, a.people, 100 * won / int(a.runs), left / int(a.runs), secs / int(a.runs), how])
	quit()


func _parcels(text: String) -> Array:
	var out := []
	for pair in text.split(",", false):
		out.append(Belts.parcel(pair.split(":")[0], int(pair.split(":")[1])))
	return out
