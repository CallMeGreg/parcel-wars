extends SceneTree
## Plays runs and prints one line of JSON for each. tools/balance/balance.py starts many of these side by side and adds them up.
##
##   -- --mind=both --hands=0.85 --runs=20 --seed=1 --stamps=0 --tier=6 --captain=pip --chaos=0 --guided=0


func _init() -> void:
	var a := {mind = "both", hands = "0.85", runs = "10", seed = "1", stamps = "0", tier = "6", captain = "pip", chaos = "0", guided = "0", late = "", care = "0.6", lapse = ""}
	for arg in OS.get_cmdline_user_args():
		var pair := arg.trim_prefix("--").split("=")
		if pair.size() == 2:
			a[pair[0]] = pair[1]
	var unlocked := Run._tier_ids(int(a.tier))
	for i in int(a.runs):
		var s := int(a.seed) + i
		var run := Run.start({seed = s, captain = a.captain, unlocked = unlocked, stamps = _envelope(int(a.stamps), s), chaos = int(a.chaos),
			guided = a.guided == "1"})
		var bot := Bot.new(a.mind, float(a.hands), s * 7 + 1)
		bot.care = float(a.care)
		var rows := []
		while run.phase == "depot":
			# `late` lets a test switch the way of thinking from a certain wave on, to see where choices begin to matter.
			if a.late != "" and run.wave >= int(String(a.late).split(":")[0]):
				bot.mind = String(a.late).split(":")[1]
			if a.lapse != "":
				# In these waves, and in the Depots before them, it decides at random: shows how much the decisions there are worth.
				var span := String(a.lapse).split("-")
				bot.mind = "random" if run.wave >= int(span[0]) and run.wave <= int(span[1]) else String(a.mind)
			var purse := run.coins
			bot.shop(run)
			var w := run.wave
			var before := run.people
			var spent := purse - run.coins
			purse = run.coins
			var b := bot.fight(run)
			var strength := b.power * b.fire_rate * (1.0 + b.luck * 2.0)
			rows.append([w, before, b.people(), b.kills, b.lost, snappedf(b.time, 0.1), run.coins, b.signed.size(), b.delivered.size(), b.denied.size(), snappedf(strength, 0.01), Bot._harm(run.theirs), run.recipes[w],
				run.coins - purse, spent, run.belt.reduce(_count, 0), run.theirs.reduce(_count, 0), run.theirs.size()])
		print("RUN ", JSON.stringify({seed = s, won = run.phase == "won", wave = run.wave if run.phase != "won" else 21, rows = rows,
			belt = run.belt.map(func(p: Dictionary) -> String: return "%s%d" % [p.id, p.lv]),
			theirs = run.theirs.map(func(p: Dictionary) -> String: return "%s%d" % [p.id, p.lv])}))
	quit()


func _count(sum: int, p: Dictionary) -> int:
	return sum + int(p.lv)


## A typical envelope: nothing, some, or a full album.
func _envelope(level: int, s: int) -> Dictionary:
	if level <= 0:
		return {}
	var plain := ["headcount", "sure_shot", "quick_hands", "opener", "allowance", "overtime", "haggler", "junk_mail", "light_feet", "bubble_wrap"]
	var g := RandomNumberGenerator.new()
	g.seed = s
	Run._shuffle(plain, g)
	var out := {}
	for i in [0, 3, 4, 6][mini(level, 3)]:
		out[plain[i]] = mini(level, 3)
	return out
