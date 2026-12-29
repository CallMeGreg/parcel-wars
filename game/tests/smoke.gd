extends SceneTree
## Plays one run per mind and prints what happened. For looking at, not a test.


func _init() -> void:
	var t0 := Time.get_ticks_msec()
	var unlocked: Array = Content.PARCELS.keys()
	for mind: String in ["random", "self", "both"]:
		var run := Run.start({seed = 7, captain = "pip", unlocked = unlocked})
		var bot := Bot.new(mind, 0.85, 3)
		while run.phase == "depot":
			bot.shop(run)
			var before := run.people
			var w := run.wave
			var t := Time.get_ticks_usec()
			var b := bot.fight(run)
			var steps := b.time * 30.0
			print("%-6s w%2d %-16s people %3d>%3d kills %3d lost %3d %4.1fs coins %2d  us/step %4d  signed %s theirs %s" % [mind, w, run.wave_name(w), before,
				b.people(), b.kills, b.lost, b.time, run.coins, int((Time.get_ticks_usec() - t) / steps), b.signed, run.theirs.map(func(p: Dictionary) -> String: return "%s%d" % [p.id, p.lv])])
		print("  -> ", run.phase, " at ", run.wave)
	print("total ", Time.get_ticks_msec() - t0, " ms")
	quit()
