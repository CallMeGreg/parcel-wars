class_name Content
## Every name, sentence and number of the game. The simulation and the screens read the same tables, so a parcel always does what
## its label says.
##
## A parcel has one `rule`, true for whoever holds it, and a number for each side that grows with every copy stacked on the same place
## of a belt. "{n}" in a text is that number ("{nth}" the same as 1st, 2nd ...), and "{one|many}" follows it. "{now}" is where the brackets
## go that say what it comes to at the moment (see Run.now). Where the code says `lv`, it means how many copies there are.

const WAVES := 20
const MOST := 5  ## copies on one place; mirrors, stickers and Bubble Wrap come on top
const BOSS_WAVES := {5: "forklift", 10: "convoy", 15: "carrier", 20: "sender"}

## places: how many parcels fit on their belt. stack: how many copies are in a parcel on the road.
const ZONES := [
	{id = "first", name = "First Class", places = 2, stack = 1, speed = 4.0, from = 1},
	{id = "express", name = "Express", places = 3, stack = 1, speed = 4.8, from = 6},
	{id = "night", name = "Overnight", places = 4, stack = 2, speed = 4.5, from = 11},
	{id = "dead", name = "Dead Letter", places = 5, stack = 3, speed = 4.8, from = 16},
]

## tier: 0 is there from the first run, higher ones are unlocked in batches (see UNLOCKS).
## lean: how the two sides usually value it. Only for sorting and hints, never for rules.
## Yours grow evenly. Theirs grow faster: one leftover is a nuisance, the same one three times is a catastrophe.
const PARCELS := {
	coffee = {name = "Coffee", rule = "Everyone is faster.", price = 9, tier = 0, lean = "both",
		you = [12, 22, 31, 39, 46], you_text = "You run and shoot {n}% faster.",
		them = [5, 14, 26, 37, 48], them_text = "Enemies march and throw {n}% faster."},
	hats = {name = "Hard Hats", rule = "The first hit doesn't count.", price = 10, tier = 0, lean = "both",
		you = [30, 50, 68, 84, 100], you_text = "{n}% of your people wear one{now}. Fresh every wave.",
		you_over = "Everyone wears one, and {n}% wear two{now}. Fresh every wave.",
		them = [20, 48, 74, 92, 100], them_text = "{n}% of enemies wear one."},
	weights = {name = "Dumbbells", rule = "Everyone is stronger.", price = 9, tier = 0, lean = "both",
		you = [16, 31, 45, 58, 70], you_text = "Your shots hit {n}% harder.",
		them = [9, 26, 48, 70, 92], them_text = "Enemies are {n}% tougher."},
	flyers = {name = "Now Hiring", rule = "More people show up.", price = 9, tier = 0, lean = "both",
		you = [25, 48, 70, 90, 110], you_text = "Gates bring you {n}% more people.",
		them = [10, 28, 50, 71, 92], them_text = "{n}% more enemies every wave."},
	dynamite = {name = "Dynamite", rule = "Goes off when its owner falls.", price = 8, tier = 0, lean = "depends",
		you = [25, 37, 48, 58, 68], you_text = "{n}% of your fallen take a crowd with them.",
		them = [20, 42, 65, 85, 100], them_text = "{n}% of enemies blow up and hurt whoever is near."},
	party = {name = "Party Hats", rule = "Drops coins when its owner falls.", price = 5, tier = 0, lean = "leave",
		you = [1, 2, 3, 4, 5], you_text = "Everyone you lose leaves {n} {coin|coins}.",
		them = [8, 13, 18, 23, 28], them_text = "{n}% of enemies drop a coin."},
	empty = {name = "Empty Box", rule = "Nothing inside. Takes up a slot.", price = 2, tier = 0, lean = "leave",
		you = [0, 0, 0, 0, 0], you_text = "It really is empty.",
		them = [0, 0, 0, 0, 0], them_text = "Enemies carry it around anyway."},
	sauce = {name = "Hot Sauce", rule = "Hits start fires. Fires spread.", price = 10, tier = 0, lean = "take",
		you = [15, 24, 33, 42, 50], you_text = "{n}% of your shots set enemies on fire.",
		them = [20, 46, 72, 92, 100], them_text = "{n}% of enemy hits set someone else on fire too."},
	fireworks = {name = "Fireworks", rule = "Every now and then, a rocket.", price = 10, tier = 0, lean = "take",
		you = [14, 10, 8, 6, 5], you_text = "Every {nth} shot is a rocket.",
		them = [1, 2, 4, 6, 8], them_text = "{n} more {pitcher|pitchers} a wave, with rockets."},
	bandage = {name = "Bandages", rule = "Some get back up.", price = 9, tier = 0, lean = "both",
		you = [15, 25, 34, 43, 52], you_text = "{n}% of your fallen get back up.",
		them = [16, 38, 60, 80, 98], them_text = "{n}% of fallen enemies get back up."},
	gloves = {name = "Boxing Gloves", rule = "Hits push back.", price = 8, tier = 0, lean = "take",
		you = [3.5, 5, 7, 8.5, 10], you_text = "Your shots push enemies back {n} times as far.",
		them = [40, 60, 80, 105, 125], them_text = "Enemy hits knock your whole squad sideways, {n}% of a lane."},
	ice = {name = "Ice Pops", rule = "Hits slow you down.", price = 9, tier = 0, lean = "take",
		you = [15, 23, 31, 38, 45], you_text = "Your shots slow enemies by {n}%.",
		them = [15, 32, 48, 60, 70], them_text = "Enemy hits slow you by {n}% for a while."},
	tent = {name = "Family Tent", rule = "Room for more.", price = 10, tier = 0, lean = "both",
		you = [4, 7, 10, 13, 16], you_text = "Your squad holds {n} more people{now}, and {n} join before every wave.",
		them = [1, 3, 5, 8, 11], them_text = "Every enemy crowd is {n} bigger."},

	dolls = {name = "Nesting Dolls", rule = "When one falls, a smaller one pops out.", price = 11, tier = 1, lean = "both",
		you = [28, 48, 66, 84, 100], you_text = "{n}% of your fallen leave a small one.",
		you_over = "Everyone who falls leaves a small one, and {n}% leave two.",
		them = [20, 48, 74, 92, 100], them_text = "{n}% of enemies leave a small one."},
	needles = {name = "Knitting Needles", rule = "Goes through one more.", price = 11, tier = 1, lean = "take",
		you = [1, 2, 3, 4, 5], you_text = "Your shots go through {n} more.",
		them = [15, 40, 65, 88, 100], them_text = "{n}% of enemy hits take one more."},
	marksman = {name = "Marksman", rule = "A sharpshooter, by mail.", price = 12, tier = 1, lean = "take",
		you = [2.2, 1.8, 1.4, 1.1, 0.9], you_text = "One shot through a whole lane, every {n} seconds.",
		them = [1, 2, 4, 6, 8], them_text = "{n} {enemy aims|enemies aim} along a line. Don't stand on it."},

	magnet = {name = "Magnet", rule = "Everything flies towards its owner.", price = 6, tier = 2, lean = "leave",
		you = [100, 100, 100, 100, 100], you_text = "Coins come to you. So do enemy throws.",
		them = [35, 50, 65, 80, 95], them_text = "{n}% of your shots curve into enemies."},
	muscle = {name = "Muscle", rule = "A very big guy, by mail.", price = 12, tier = 2, lean = "take",
		you = [8, 14, 20, 26, 32], you_text = "Walks in front and takes {n} hits a wave.",
		them = [1, 2, 4, 6, 8], them_text = "{n} more {brute|brutes} a wave."},
	clover = {name = "Clover", rule = "Gets lucky.", price = 10, tier = 2, lean = "both",
		you = [12, 21, 30, 38, 46], you_text = "{n}% of your shots hit three times as hard.",
		them = [8, 20, 32, 43, 52], them_text = "{n}% of your shots miss."},

	jumbo = {name = "Jumbo Size", rule = "Half as many. Twice as big.", price = 10, tier = 3, lean = "depends",
		you = [90, 112, 134, 155, 175], you_text = "Two friendlies become one giant. Fewer shots, but each hits much harder.",
		them = [40, 70, 102, 132, 162], them_text = "Half as many enemies. Each is {n}% tougher and takes out two friendlies."},
	offers = {name = "Better Offer", rule = "Some of the fallen change sides.", price = 11, tier = 3, lean = "both",
		you = [4, 7, 10, 13, 16], you_text = "{n}% of the enemies you drop join you.",
		them = [1, 2, 3, 5, 6], them_text = "For everyone you lose, {n} more {enemy turns|enemies turn} up."},
	rubber = {name = "Bouncy Balls", rule = "Everything bounces.", price = 10, tier = 3, lean = "take",
		you = [1, 2, 3, 4, 5], you_text = "Your shots bounce to {n} more.",
		them = [1, 2, 3, 4, 5], them_text = "Enemy throws bounce and land {n} more {time|times}."},

	chopper = {name = "Toy Helicopter", rule = "Shoots whatever is closest.", price = 13, tier = 4, lean = "take",
		you = [4, 7, 10, 13, 16], you_text = "Fires {n} shots a second at the nearest enemy.",
		them = [6.0, 4.4, 3.2, 2.4, 1.8], them_text = "Bombs the spot you stand on every {n} seconds."},
	bricks = {name = "Bricks", rule = "Slower, but harder.", price = 8, tier = 4, lean = "depends",
		you = [34, 53, 71, 88, 104], you_text = "Your shots hit {n}% harder. You are 14% slower.",
		them = [28, 58, 90, 120, 150], them_text = "Enemies are {n}% tougher, but 18% slower."},
	goose = {name = "Goose", rule = "Nobody controls the goose.", price = 7, tier = 4, lean = "leave",
		you = [20, 32, 44, 56, 68], you_text = "Starts on your side. Bites whoever is nearest, {n} times.",
		them = [20, 32, 44, 56, 68], them_text = "Starts on the enemy's side. Bites whoever is nearest, {n} times."},

	sticker = {name = "Priority Sticker", rule = "The parcel before it counts extra.", price = 9, tier = 5, lean = "depends",
		you = [1, 2, 2, 3, 3], you_text = "The parcel to its left counts {n} more.",
		them = [1, 2, 2, 3, 3], them_text = "What the enemy got just before it counts {n} more."},
	mirror = {name = "Mirror", rule = "Copies the other side's newest upgrade.", price = 9, tier = 5, lean = "depends",
		you = [1, 2, 3, 4, 5], you_text = "{n}× of the newest Enemy Upgrade.",
		them = [1, 2, 3, 4, 5], them_text = "{n}× of whatever is last in Your Upgrades."},

	megaphone = {name = "Megaphone", rule = "Stronger in numbers.", price = 10, tier = 6, lean = "depends",
		you = [0.8, 1.25, 1.7, 2.1, 2.5], you_text = "Your shots hit {n}% harder for each of your people{now}.",
		them = [12, 32, 54, 76, 96], them_text = "The thicker the crowd, the tougher: up to {n}%."},
	ticking = {name = "Ticking Parcel", rule = "After 3 waves it takes its neighbours with it.", price = 4, tier = 6, lean = "leave",
		you = [0, 0, 0, 0, 0], you_text = "You will want to be rid of it by then.",
		them = [0, 0, 0, 0, 0], them_text = "Costs the enemy two more upgrades, if they still have it by then."},
	chain = {name = "Chain Letter", rule = "Costs a tenth of the crowd every wave, then changes sides.", price = 3, tier = 6, lean = "leave",
		you = [10, 13, 16, 19, 22], you_text = "{n}% of your people{now}, before every wave you hold it.",
		them = [10, 13, 16, 19, 22], them_text = "{n}% fewer enemies in every wave they hold it."},
}

## Where a number stops when it is lifted past the last copy: nobody can blow up twice, and whoever is slowed still has to get somewhere.
const LIMITS := {
	you = {hats = 200, dynamite = 100, sauce = 100, bandage = 100, dolls = 200, clover = 100, ice = 90, fireworks = 2, marksman = 0.3},
	them = {hats = 100, dynamite = 100, party = 100, sauce = 100, bandage = 100, dolls = 100, needles = 100, magnet = 100, clover = 90, ice = 90, chopper = 0.6},
}

## What arrives in the catalogue, and when. `need` is a wave reached, or wins.
const UNLOCKS := [
	{tier = 1, need = {wave = 6}, text = "Reach wave 6"},
	{tier = 2, need = {wave = 9}, text = "Reach wave 9"},
	{tier = 3, need = {wave = 11}, text = "Beat the Convoy"},
	{tier = 4, need = {wave = 14}, text = "Reach wave 14"},
	{tier = 5, need = {wave = 16}, text = "Beat the Carrier"},
	{tier = 6, need = {wins = 1}, text = "Beat wave 20"},
]

enum Foe { GRUNT, RUNNER, PITCHER, BRUTE, DOORMAN, PIRATE, DRUMMER, MINI, MARKSMAN, THIEF }

## hp is a multiple of the wave's base health; walk is on top of the road's speed; touch is how many people one of them takes.
const FOES := [
	{id = "grunt", name = "Grunt", hp = 1.0, walk = 1.3, r = 0.34, touch = 1, note = ""},
	{id = "runner", name = "Runner", hp = 0.6, walk = 4.4, r = 0.29, touch = 1, note = "Quick, and there is never just one."},
	{id = "pitcher", name = "Pitcher", hp = 1.6, walk = 2.2, r = 0.36, touch = 1, note = "Dodge his throws."},
	{id = "brute", name = "Brute", hp = 10.0, walk = 0.45, r = 0.72, touch = 6, note = "Takes out six of your friendlies."},
	{id = "doorman", name = "Doorman", hp = 6.0, walk = 0.9, r = 0.8, touch = 1, note = "Protects everything behind it."},
	{id = "pirate", name = "Porch Pirate", hp = 2.6, walk = 5.5, r = 0.34, touch = 1, note = "Runs off with parcels. Drop him to recover them."},
	{id = "drummer", name = "Drummer", hp = 4.0, walk = 1.2, r = 0.42, touch = 1, note = "Everyone near him marches faster. Shoot him first."},
	{id = "mini", name = "Small one", hp = 0.36, walk = 2.4, r = 0.22, touch = 1, note = ""},
	{id = "marksman", name = "Marksman", hp = 2.0, walk = 2.0, r = 0.36, touch = 1, note = "Aims along a line, then fires. Don't stand on it."},
	{id = "thief", name = "Thief", hp = 6.0, walk = 5.0, r = 0.6, touch = 0, note = "It has your parcel. Shoot it down to get it back."},
]

## Waves are recipes. `from` is the first wave a recipe can appear on; the first run plays the `first` waves in order. `crowd` evens
## them out: runners are deadlier than their number, barrels help more than they hurt (see tools/balance).
const RECIPES := {
	first_steps = {name = "First Steps", from = 1, to = 1, first = 1},
	special = {name = "Special Delivery", from = 2, to = 2, first = 2},
	returns = {name = "Returns", from = 3, to = 4, crowd = 1.10, first = 3, runners = 0.3},
	fragile = {name = "Fragile", from = 3, to = 19, crowd = 1.14, first = 4, barrels = 1.0, pitchers = 1},
	roadworks = {name = "Roadworks", from = 6, to = 19, crowd = 1.12, first = 6, walls = 1.0, pitchers = 1},
	pirates = {name = "Porch Pirates", from = 6, to = 19, crowd = 1.14, first = 7, pirates = 1.0, runners = 0.2},
	heavy = {name = "Heavy Goods", from = 6, to = 19, crowd = 1.14, first = 8, brutes = 1.0, doormen = 1.0},
	rush = {name = "Rush Hour", from = 6, to = 19, crowd = 0.80, first = 9, runners = 0.75, minus = 1.0},
	night_shift = {name = "Night Shift", from = 11, to = 14, crowd = 1.16, first = 11, drummers = 1.0, pitchers = 2},
	double_booked = {name = "Double Booked", from = 11, to = 19, crowd = 1.06, doormen = 1.5, walls = 0.6, pitchers = 1, twice = true},
	black_friday = {name = "Black Friday", from = 11, to = 19, crowd = 1.18, coins = 2.0, runners = 0.3},
	oversize = {name = "Oversize Load", from = 11, to = 19, crowd = 1.14, rollers = 1.0, brutes = 0.8, pitchers = 1},
	peak = {name = "Peak Season", from = 16, to = 19, crowd = 0.92, walls = 0.5, pirates = 0.6, brutes = 0.6, runners = 0.3, pitchers = 2, drummers = 0.6},
	last_mile = {name = "Last Mile", from = 16, to = 19, rollers = 0.7, barrels = 0.7, doormen = 1.0, drummers = 1.0, pitchers = 2},
}

const BOSSES := {
	forklift = {name = "The Forklift"},
	convoy = {name = "The Convoy"},
	carrier = {name = "The Carrier"},
	sender = {name = "Return to Sender"},
}

## need: how the captain is unlocked. chaos: seconds the button's effect lasts.
const CAPTAINS := {
	pip = {name = "Pip", title = "The new hire", parcel = "coffee", trait_text = "Shots raise gates nearly twice as fast.",
		move = "Rapid Fire", move_text = "Everyone fires three times as fast.", chaos = 6.0, need = {}, need_text = ""},
	moose = {name = "Moose", title = "Freight", parcel = "weights", trait_text = "Ignores the first 4 hits of every wave.",
		move = "Stampede", move_text = "Everyone charges up the road and flattens what is in the way.", chaos = 2.6,
		need = {wave = 6}, need_text = "Beat the Forklift"},
	dash = {name = "Dash", title = "Same-day", parcel = "needles", copies = 2, trait_text = "Runs 30% faster.",
		move = "Rush Order", move_text = "Everyone else slows to a crawl.", chaos = 10.0,
		need = {wave = 9}, need_text = "Reach wave 9"},
	fuse = {name = "Fuse", title = "Handle with care", parcel = "dynamite", copies = 2, trait_text = "Every explosion is 33% bigger.",
		move = "Air Mail", move_text = "Ticking parcels rain on the whole road.", chaos = 4.0,
		need = {wave = 11}, need_text = "Beat the Convoy"},
	penny = {name = "Penny", title = "Accounts", parcel = "party", trait_text = "Starts with 20 coins. Parcels in the Depot are 15% cheaper.",
		move = "Payday", move_text = "Everyone you hit turns to gold.", chaos = 5.0,
		need = {wave = 16}, need_text = "Beat the Carrier"},
	mix = {name = "Mix", title = "Double agent", parcel = "mirror", copies = 3, trait_text = "Sees two waves ahead. The Special fills 60% faster.",
		move = "Mix-Up", move_text = "All Enemy Upgrades are temporarily yours.", chaos = 10.0,
		need = {wins = 1}, need_text = "Beat wave 20"},
}

## Stamps: what they say, and their number `you` per level.
const STAMPS := {
	headcount = {name = "Headcount", you = [3, 5, 8], text = "Start with {n} more people{now}."},
	allowance = {name = "Pocket Money", you = [8, 14, 22], text = "Start with {n} extra coins{now}."},
	sure_shot = {name = "Sure Shot", you = [8, 14, 20], text = "Your shots hit {n}% harder."},
	light_feet = {name = "Light Feet", you = [10, 17, 24], text = "Run {n}% faster."},
	quick_hands = {name = "Quick Hands", you = [7, 12, 17], text = "Shoot {n}% faster."},
	welcome = {name = "Warm Welcome", you = [50, 100, 150], text = "The first gate of every wave brings {n}% more."},
	opener = {name = "Letter Opener", you = [18, 30, 42], text = "Parcels are {n}% easier to open."},
	skeet = {name = "Clay Pigeon", you = [1, 2, 3], text = "Couriers fall twice as fast and drop {n} extra {coin|coins}{now}."},
	regular = {name = "Regular Customer", you = [1, 2, 3], text = "The first {|{n} }{shuffle|shuffles} in every Depot {is|are} free."},
	haggler = {name = "Haggler", you = [8, 14, 20], text = "The Depot is {n}% cheaper."},
	overtime = {name = "Overtime", you = [18, 32, 46], text = "Your Special fills {n}% faster."},
	tips = {name = "Tip Jar", you = [2, 4, 6], text = "After a wave, 1 coin for every 5 you hold, up to {n}."},
	last_stand = {name = "Last Stand", you = [4, 6, 8], text = "Once a run, your captain alone can't be hurt for {n} seconds."},
	deep_breath = {name = "Deep Breath", you = [1, 1.6, 2.2], text = "Once a wave, losing five people at once stops the enemy for {n} {second|seconds}."},
	big_game = {name = "Big Game", you = [14, 24, 34], text = "Hit bosses {n}% harder."},
	long_reach = {name = "Long Reach", you = [10, 18, 26], text = "Shots reach {n}% further."},
	junk_mail = {name = "Junk Mail", you = [2, 2, 3], text = "An Empty Box fills {n} Enemy Upgrade slots."},
	fine_print = {name = "Fine Print", you = [1, 2, 3], text = "A red-tagged parcel you don't buy reaches the enemy {n} {wave|waves} late."},
	spare_strap = {name = "Spare Strap", you = [1, 1, 1], text = "One more slot for Your Upgrades."},
	inside_man = {name = "Inside Man", you = [35, 55, 80], text = "The counter opens {n}% more often."},
	bubble_wrap = {name = "Bubble Wrap", you = [1, 1, 2], text = "The first of Your Upgrades{now} counts {n} more."},
	box_fort = {name = "Box Fort", you = [5, 8, 12], text = "An Empty Box in Your Upgrades stops {n} hits a wave (a stack counts once)."},
	recycling = {name = "Recycling", you = [30, 35, 40], text = "Parcels sell for {n}% of their price, not 20%."},
	red_tape = {name = "Red Tape", you = [30, 45, 60], text = "Red-tagged parcels are {n}% cheaper."},
}

## Chaos levels: each keeps the rules of the ones before it.
const CHAOS := [
	"The enemy has one more upgrade slot from the start.",
	"Parcels are 20% harder to open.",
	"Every Depot has a red tag.",
	"The enemy begins with an upgrade.",
	"Gates bring one person less.",
	"Bosses learn a new trick.",
	"From wave 11 on, the enemy gets one more of everything.",
	"Total chaos: 15% more of everything that isn't yours.",
]


static func zone(wave: int) -> int:
	return clampi((wave - 1) / 5, 0, ZONES.size() - 1)


## The number that many copies stand for. Mirrors, stickers and Bubble Wrap can lift a parcel past the last one. There it grows more
## slowly, but whole numbers are rounded in favour of whoever holds it, so that the sixth copy always does something.
static func value(id: String, side: String, copies: int) -> float:
	var steps: Array = PARCELS[id][side]
	if copies <= 0:
		return 0.0
	if copies <= steps.size():
		return float(steps[copies - 1])
	if id == "mirror":
		return float(copies)
	var last := float(steps[-1])
	var step := (last - float(steps[-2])) * 0.6
	var v := last + step * float(copies - steps.size())
	if steps.all(func(n: Variant) -> bool: return n is int):
		v = ceilf(v - 0.001) if step > 0.0 else floorf(v + 0.001)
	var stop: float = LIMITS[side].get(id, v)
	return minf(v, stop) if step >= 0.0 else maxf(v, stop)


static func number(value_: float) -> String:
	return str(int(value_)) if is_equal_approx(value_, roundf(value_)) else "%.1f" % value_


## How many copies there are, for a label: "3×", or "(3 + 1)×" when something adds to them. No line breaks in the middle of it.
static func times(copies: int, plus := 0) -> String:
	return "(%d\u00a0+\u00a0%d)×" % [copies, plus] if plus > 0 else "%d×" % copies


static func ordinal(n: int) -> String:
	return "%d%s" % [n, {1: "st", 2: "nd", 3: "rd"}.get(n % 10, "th") if n % 100 / 10 != 1 else "th"]


## Fills in "{n}" and "{nth}", and chooses from "{one|many}".
static func filled(text: String, n: float) -> String:
	text = text.replace("{n}", number(n)).replace("{nth}", ordinal(int(n)))
	var from := text.find("{")
	while from >= 0:
		var to := text.find("}", from)
		text = text.substr(0, from) + text.substr(from + 1, to - from - 1).get_slice("|", 0 if n == 1.0 else 1) + text.substr(to + 1)
		from = text.find("{")
	return text


## What many copies do. `now` is what that comes to at the moment, in brackets; without a place of its own in the text it goes to the end.
static func effect(id: String, side: String, copies: int, now := "") -> String:
	var info: Dictionary = PARCELS[id]
	var text: String = info[side + "_text"]
	var n := value(id, side, copies)
	if n > 100.0 and info.has(side + "_over"):
		text = info[side + "_over"]
		n -= 100.0
	return filled(_with(text, now), n)


static func _with(text: String, now: String) -> String:
	if now != "":
		now = " " + now
	return text.replace("{now}", now) if text.contains("{now}") else text + now


static func stamp_value(id: String, level: int) -> float:
	var steps: Array = STAMPS[id].you
	return float(steps[clampi(level, 1, steps.size()) - 1])


static func stamp_text(id: String, level: int, now := "") -> String:
	return filled(_with(STAMPS[id].text, now), stamp_value(id, level))
