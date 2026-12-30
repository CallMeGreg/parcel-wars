class_name Run
extends RefCounted
## Everything about a run between its waves: both belts, coins, people, the Depot and what comes next. Saved as plain JSON.
##
## All chance comes from streams made of the seed, a name and the wave, so opening a save again changes nothing.

const START_PLACES := 4
const START_ROOM := 25
const START_PEOPLE := 3
const START_COINS := 5
const PENNY_COINS := 15  ## what Penny brings along on top
const BOSS_RECRUITS := 8  ## who joins after a boss has fallen; more if the squad is less than two thirds full
const RESALE := 20  ## percent of its price that a parcel sells for

var seed_ := 1
var wave := 1  ## the wave that comes next
var captain := "pip"
var stamps := {}
var chaos := 0
var people := START_PEOPLE
var coins := START_COINS
var belt: Array = []
var places := START_PLACES
var room := START_ROOM
var theirs: Array = []
var hand: Array = []  ## parcels without a place yet; the Depot stays open until they have one
var late: Array = []  ## red tags held up by Fine Print, on their way: {id, lv, waves}
var meter := 0.0
var last_stand_used := false
var catalogue: Array = []
var recipes: Array = []
var guided := false  ## a first run: fixed order, fixed first parcels
var phase := "depot"  ## depot, wave, over, won
var shelf: Array = []  ## {id, lv, price, red, sold}
var counter := {}  ## {what, price, sold} or empty
var shuffles := 0
var hired := 0
var strap_sold := false
var served := 0  ## services used at this Depot's counter
var receipt := {}
var booked := false  ## its waves are on the loyalty card already
var tally := {kills = 0, lost = 0, coins = 0, signed = 0, delivered = 0, denied = 0, chaos = 0, sold = 0, empties = 0}


static func start(setup: Dictionary) -> Run:
	var r := Run.new()
	r.seed_ = setup.seed
	r.captain = setup.get("captain", "pip")
	r.stamps = setup.get("stamps", {})
	r.chaos = setup.get("chaos", 0)
	r.guided = setup.get("guided", false)
	r.people = START_PEOPLE + int(r.stamp("headcount"))
	r.coins = purse_of(r.captain) + int(r.stamp("allowance"))
	r.places = START_PLACES + (1 if r.stamps.has("spare_strap") else 0)
	r._draw_catalogue(setup.get("unlocked", _tier_ids(0)))
	r._draw_recipes()
	Belts.put(r.belt, r.places, Content.CAPTAINS[r.captain].parcel, Content.CAPTAINS[r.captain].get("copies", 1))
	if r.chaos >= 4:
		r._to_them(r._pick(r.stream("gift", 1), r._stock(1), []))
	r._open_depot()
	return r


## The coins a captain sets out with, before any stamp.
static func purse_of(captain_: String) -> int:
	return START_COINS + (PENNY_COINS if captain_ == "penny" else 0)


static func _tier_ids(tier: int) -> Array:
	return Content.PARCELS.keys().filter(func(id: String) -> bool: return Content.PARCELS[id].tier <= tier)


func stream(tag: String, n := -1) -> RandomNumberGenerator:
	var g := RandomNumberGenerator.new()
	g.seed = hash("%d/%s/%d" % [seed_, tag, wave if n < 0 else n])
	return g


func stamp(id: String) -> float:
	var lv: int = stamps.get(id, 0)
	return float(Content.STAMPS[id].you[lv - 1]) if lv > 0 else 0.0


func junk() -> int:
	return maxi(1, int(stamp("junk_mail")))


func their_places() -> int:
	return Content.ZONES[Content.zone(wave)].places + (1 if chaos >= 1 else 0)


# --- what this run is made of -------------------------------------------------------------------------------------------------------

## Thirteen parcels out of everything unlocked: always the Empty Box, and always some of each kind.
func _draw_catalogue(unlocked: Array) -> void:
	var g := stream("catalogue", 0)
	var by := {both = [], take = [], leave = [], depends = []}
	for id: String in unlocked:
		if id != "empty":
			by[Content.PARCELS[id].lean].append(id)
	for kind: String in by:
		_shuffle(by[kind], g)
	var first: Array = ["empty"]
	if guided:
		first.append_array(["coffee", "hats"])
	var out: Array = first.duplicate()
	for wish: Array in [["both", 4], ["take", 4], ["leave", 2], ["depends", 2]]:
		var had := out.filter(func(id: String) -> bool: return Content.PARCELS[id].lean == wish[0] and id != "empty").size()
		for id: String in by[wish[0]]:
			if had >= wish[1]:
				break
			if not out.has(id):
				out.append(id)
				had += 1
	var rest := unlocked.filter(func(id: String) -> bool: return not out.has(id))
	_shuffle(rest, g)
	while out.size() < 13 and not rest.is_empty():
		out.append(rest.pop_back())
	# The first ones are on the road from the start, the others join one zone at a time.
	var tail := out.slice(first.size())
	_shuffle(tail, g)
	catalogue = first + tail


## The parcels in circulation at a wave.
func _stock(at: int) -> Array:
	return catalogue.slice(0, mini(7 + Content.zone(at) * 2, catalogue.size()))


func _draw_recipes() -> void:
	recipes = [""]
	var g := stream("recipes", 0)
	var last := ""
	for w in range(1, Content.WAVES + 1):
		var pick := "boss"
		if not Content.BOSS_WAVES.has(w):
			var can: Array = Content.RECIPES.keys().filter(func(id: String) -> bool:
				var r: Dictionary = Content.RECIPES[id]
				return w >= r.from and w <= r.to and not recipes.slice(-4).has(id))
			if guided or w <= 2:
				var fixed := can.filter(func(id: String) -> bool: return Content.RECIPES[id].get("first", 0) == w)
				if not fixed.is_empty():
					can = fixed
			pick = can[g.randi() % can.size()]
		recipes.append(pick)
		last = pick


static func _shuffle(a: Array, g: RandomNumberGenerator) -> void:
	for i in range(a.size() - 1, 0, -1):
		var j := g.randi() % (i + 1)
		var t: Variant = a[i]
		a[i] = a[j]
		a[j] = t


func _pick(g: RandomNumberGenerator, from: Array, but: Array) -> String:
	var can := from.filter(func(id: String) -> bool: return not but.has(id))
	return can[g.randi() % can.size()] if not can.is_empty() else "empty"


## The parcels of a wave. The Depot shows them before you leave.
func manifest(at := -1) -> Array:
	var w := wave if at < 0 else at
	if w > Content.WAVES or w == 1:
		return []
	if guided and w == 2:
		return ["coffee", "hats"]
	var g := stream("manifest", w)
	var n := 2
	if w == 20:
		n = 0
	elif Content.BOSS_WAVES.has(w):
		n = 2
	elif Content.RECIPES[recipes[w]].has("twice"):
		n = 4  # two and two
	elif w >= 11 or (w >= 8 and g.randf() < 0.35):
		n = 3
	var before := manifest(w - 1) if w > 2 else []
	var out := []
	for i in n:
		# A quarter of the time a parcel may come twice in a row; otherwise it is something new.
		out.append(_pick(g, _stock(w), out + (before if g.randf() < 0.75 else [])))
	if n > 0 and w >= 4 and w % 3 == 1 and not out.has("empty") and g.randf() < 0.5:
		out[out.size() - 1] = "empty"
	return out


func wave_name(at := -1) -> String:
	var w := wave if at < 0 else at
	if Content.BOSS_WAVES.has(w):
		return Content.BOSSES[Content.BOSS_WAVES[w]].name
	return Content.RECIPES[recipes[w]].name


# --- the Depot ----------------------------------------------------------------------------------------------------------------------

func price(id: String, lv := 1, red := false) -> int:
	var p: float = float(Content.PARCELS[id].price) * (1.0 + 0.75 * (lv - 1)) * (1.0 + 0.055 * wave)
	p *= 1.0 - stamp("haggler") / 100.0
	if captain == "penny":
		p *= 0.85
	if red:
		p *= 1.0 - stamp("red_tape") / 100.0
	return maxi(1, roundi(p))


## What you get for a parcel: a share of what the Depot asks for it today, rounded down. For junk that can be nothing.
func worth(p: Dictionary) -> int:
	return price(p.id, p.lv) * maxi(RESALE, int(stamp("recycling"))) / 100


func _open_depot() -> void:
	phase = "depot"
	shuffles = 0
	hired = 0
	_stock_shelf()
	served = 0
	_open_counter()


## The counter offers one service at a time. From Overnight on it is always open, and serves again after serving, for more.
func _open_counter() -> void:
	counter = {}
	var g := stream("counter%d" % served)
	var chance: float = [0.30, 0.45, 1.0, 1.0][Content.zone(wave)] * (1.0 + stamp("inside_man") / 100.0)
	if served > 0:
		chance = 0.0 if wave < 11 else (1.0 if served < 3 else 0.0)
	if wave < 4 or g.randf() >= chance:
		return
	var kinds := ["raise", "recall"]
	if wave >= 8 and not strap_sold:
		kinds.append("strap")
	var what: String = kinds[g.randi() % kinds.size()]
	var cost: float = {raise = 12 + wave * 1.1, recall = 9 + wave * 1.1, strap = 34}[what] * (1.0 + 0.5 * served)
	counter = {what = what, price = maxi(1, roundi(cost * (1.0 - stamp("haggler") / 100.0))), sold = false}


func _stock_shelf() -> void:
	shelf = []
	if wave <= 1:
		return
	var g := stream("shelf%d" % shuffles)
	var zone := Content.zone(wave)
	var ids := []
	var full := catalogue.filter(maxed)
	for i in 3:
		var id := _pick(g, _stock(wave), ids + full + (["empty"] if g.randf() < 0.6 else []))
		ids.append(id)
		var lv: int = 1 + (1 if g.randf() < [0.0, 0.0, 0.25, 0.6][zone] else 0)
		shelf.append({id = id, lv = lv, price = 0, red = false, sold = false})
	var red: float = [0.0, 0.35, 0.5, 0.65][zone]
	if chaos >= 3 and wave >= 3:
		red = 1.0
	if g.randf() < red:
		# They ask for what hurts: never junk.
		var can := range(3).filter(func(i: int) -> bool: return Content.PARCELS[shelf[i].id].lean != "leave")
		if not can.is_empty():
			shelf[can[g.randi() % can.size()]].red = true
	for o: Dictionary in shelf:
		o.price = price(o.id, o.lv, o.red)


## You have as many copies of it as a slot can hold. The shop has nothing to add to that.
func maxed(id: String) -> bool:
	return [belt, hand].any(func(pile: Array) -> bool: return pile.any(func(p: Dictionary) -> bool: return p.id == id and p.lv >= Content.MOST))


## They have it on hold: buy it, or they will. That lapses when you can't buy it any more because you have the most there can be.
func on_hold(o: Dictionary) -> bool:
	return o.red and not o.sold and not maxed(o.id)


func can_buy(i: int) -> bool:
	return i < shelf.size() and not shelf[i].sold and coins >= shelf[i].price and not maxed(shelf[i].id)


func buy(i: int) -> bool:
	if not can_buy(i):
		return false
	var o: Dictionary = shelf[i]
	o.sold = true
	coins -= o.price
	_mine(o.id, o.lv)
	return true


## A parcel becomes yours: onto the belt if it fits, else into your hands.
func _mine(id: String, lv := 1) -> void:
	if not Belts.put(belt, places, id, lv):
		Belts.put(hand, 99, id, lv)
	_tidy()


## Swaps a parcel in your hands with one on the belt, or puts it on a free place.
func place(from: int, to: int) -> void:
	var p: Dictionary = hand[from]
	if to < belt.size():
		hand[from] = belt[to]
		belt[to] = p
	elif belt.size() < places:
		belt.append(p)
		hand.remove_at(from)
	_tidy()


## Copies of a parcel share a slot, so whatever else there is of one goes on its first stack on the belt.
func _tidy() -> void:
	for pile: Array in [belt, hand]:
		for i in range(pile.size() - 1, -1, -1):
			var at := Belts.find(belt, pile[i].id)
			if at >= 0 and not (at == i and is_same(pile, belt)):
				Belts.put(belt, places, pile[i].id, pile[i].lv)
				pile.remove_at(i)


## Pays, and the parcel is gone: they don't get it either.
func sell(pile: Array, i: int) -> void:
	coins += worth(pile[i])
	pile.remove_at(i)
	tally.sold += 1


func shuffle_price() -> int:
	if shuffles < int(stamp("regular")):
		return 0
	return 2 + shuffles - int(stamp("regular"))


func shuffle_shelf() -> bool:
	if coins < shuffle_price() or wave <= 1:
		return false
	coins -= shuffle_price()
	var red := shelf.filter(on_hold)
	shuffles += 1
	_stock_shelf()
	# A red tag stays until it is bought. You can't shuffle your way out of it.
	if not red.is_empty():
		for o: Dictionary in shelf:
			if o.red:
				o.red = false
				o.price = price(o.id, o.lv)
		if shelf.any(func(o: Dictionary) -> bool: return o.id == red[0].id):
			for o: Dictionary in shelf:
				if o.id == red[0].id:
					o.red = true
					o.price = price(o.id, o.lv, true)
		else:
			shelf[0] = red[0]
	return true


func hire_count() -> int:
	return 3 + wave / 5


func hire_price() -> int:
	return maxi(1, roundi((4.5 + wave * 0.7 + hired * 4.0) * (1.0 - stamp("haggler") / 100.0)))


func hire() -> bool:
	if coins < hire_price() or people >= limit():
		return false
	coins -= hire_price()
	hired += 1
	people = mini(people + hire_count(), limit())
	return true


func can_copy(i: int) -> bool:
	return i < belt.size() and belt[i].lv < Content.MOST and belt[i].id != "empty"


## Is there anything on the belts that the service at the counter could be used on?
func counter_helps() -> bool:
	match counter.get("what", ""):
		"raise": return range(belt.size()).any(can_copy)
		"recall": return not theirs.is_empty()
	return not counter.is_empty()


## raise: target is an index on your belt. recall: on theirs. strap: ignored.
func use_counter(target := 0) -> bool:
	if counter.is_empty() or coins < counter.price:
		return false
	match counter.what:
		"raise":
			if not can_copy(target):
				return false
			belt[target].lv += 1
		"recall":
			if target >= theirs.size():
				return false
			theirs.remove_at(target)
		"strap":
			places += 1
			strap_sold = true
	coins -= counter.price
	served += 1
	_open_counter()
	return true


## Delivers a parcel to them. Returns what fell off their belt.
func _to_them(id: String, lv := 1) -> Array:
	tally.delivered += 1
	if id == "empty":
		tally.empties += 1
	return Belts.push(theirs, their_places(), id, lv, junk())


# --- waves --------------------------------------------------------------------------------------------------------------------------

func ready_to_go() -> bool:
	return hand.is_empty()


## They pick up what they had on hold and you did not buy. Fine Print keeps them waiting for it.
func hand_over() -> void:
	for o: Dictionary in shelf:
		if on_hold(o):
			if stamps.has("fine_print"):
				late.append({id = o.id, lv = o.lv, waves = int(stamp("fine_print"))})
			else:
				_to_them(o.id, o.lv)
			o.sold = true


## Closes the Depot. Returns the setup for the wave.
func leave() -> Dictionary:
	receipt = {}
	hand_over()
	phase = "wave"
	return setup()


func levels() -> Dictionary:
	return Belts.effective(belt, theirs, int(stamp("bubble_wrap")))


func their_levels() -> Dictionary:
	return Belts.effective(theirs, belt)


## The belt of either side as its labels tell it (see Belts.counted).
func counted(side: String) -> Array:
	return Belts.counted(belt, theirs, int(stamp("bubble_wrap"))) if side == "you" else Belts.counted(theirs, belt)


## How many people the squad can have: its own room, and a Family Tent.
func limit() -> int:
	return _limit(levels())


func _limit(has: Dictionary) -> int:
	return room + int(Content.value("tent", "you", int(has.get("tent", 0))))


# --- what it comes to ---------------------------------------------------------------------------------------------------------------

## What a parcel does for a side, and in brackets what that comes to as things are right now. `at` is its place on that side's belt; -1
## for one that isn't there yet: then it is what it would come to with it.
func effect(id: String, side: String, copies: int, at := -1) -> String:
	return Content.effect(id, side, copies, now(id, side, copies, at))


## The brackets: whatever a parcel points at, by name and with its number. "" for a parcel that says everything itself.
func now(id: String, side: String, copies: int, at := -1) -> String:
	var own: Array = belt if side == "you" else theirs
	var other: Array = theirs if side == "you" else belt
	var there := at >= 0
	if not there:
		own = own.duplicate(true)
		if side == "them":
			Belts.push(own, their_places(), id, copies, junk())
		elif not Belts.put(own, places, id, copies):
			if id == "sticker":
				return ""  # it depends on what has to go for it
			own.append(Belts.parcel(id, copies))
		at = Belts.find(own, id)
	var wrap := int(stamp("bubble_wrap")) if side == "you" else 0
	var told := Belts.counted(own, other, wrap)
	match id:
		"mirror":
			var shows: String = told[at].of
			if other.is_empty():
				return "(There is none yet.)"
			if shows == "":
				return "(Now %s, so nothing.)" % Content.PARCELS[other[-1].id].name
			var twin := Belts.find(own, shows)
			return _now_is(shows, side, told[twin].lv, told[twin].plus) if twin >= 0 else _now_is(shows, side, told[at].lv + told[at].plus)
		"sticker":
			if at == 0:
				return "(Now nothing is there.)"
			var before: Dictionary = told[at - 1]
			if before.id in ["empty", "ticking"]:
				return "(Now %s, so nothing.)" % Content.PARCELS[before.id].name
			return _now_is(before.id, side, before.lv, before.plus)
		"ticking":
			if not there:
				return ""
			var beside := [at - 1, at + 1].filter(func(i: int) -> bool: return i >= 0 and i < own.size())
			var left := maxi(3 - int(own[at].age), 1)
			return "(It goes off after %s%s.)" % ["the next wave" if left == 1 else "%d more waves" % left,
				", with " + " and ".join(beside.map(func(i: int) -> String: return Content.PARCELS[own[i].id].name)) if not beside.is_empty() else ""]
		"empty":
			if side == "you" and stamps.has("box_fort"):
				return "(Box Fort: it stops %d hits a wave.)" % int(stamp("box_fort"))
			if side == "them" and junk() > 1:
				return "(Junk Mail: it takes up %d slots.)" % junk()
	if side == "them":
		return ""
	var n := Content.value(id, side, copies)
	match id:
		"hats": return "(%d of %d)" % [roundi(people * (n if n <= 100.0 else n - 100.0) / 100.0), people]
		"chain": return "(%d of %d)" % [mini(ceili(people * n / 100.0), people - 1), people]
		"megaphone": return "(%d%% for all %d)" % [roundi(people * n), people]
		"tent": return "(%d in all)" % _limit(Belts.effective(own, other, wrap))
	return ""


## "(Now (2 + 1)× Coffee: You run and shoot 31% faster.)"
func _now_is(id: String, side: String, lv: int, plus := 0) -> String:
	var does := Content.effect(id, side, lv + plus)
	if id == "mirror":
		var shows := Belts.reflection(theirs if side == "you" else belt)
		does = "%s %s." % [Content.times(lv + plus), Content.PARCELS[shows].name] if shows != "" else "It shows nothing."
	return "(Now %s %s: %s)" % [Content.times(lv, plus), Content.PARCELS[id].name, does]


## Everything a Battle needs. Building it again gives the same wave, so a wave can be restarted.
func setup() -> Dictionary:
	var you := levels()
	var them := their_levels()
	var n := people
	if you.has("chain"):
		n = maxi(1, n - ceili(n * Content.value("chain", "you", you.chain) / 100.0))
	var plan := WavePlan.make({wave = wave, recipe = recipes[wave], parcels = manifest(), them = them, seed = stream("plan").seed, gentle = guided})
	var stamps_now := stamps.duplicate()
	if last_stand_used:
		stamps_now.erase("last_stand")
	return {wave = wave, people = n, room = room, belt = belt, theirs = theirs, places = places, their_places = their_places(), junk = junk(),
		wrap = int(stamp("bubble_wrap")), their_extra = 1 if chaos >= 7 and wave >= 11 else 0, captain = captain, stamps = stamps_now,
		chaos = chaos, meter = meter, plan = plan, seed = stream("battle").seed}


## Books the result of a wave.
func finish(b: Battle) -> void:
	tally.kills += b.kills
	tally.lost += b.lost
	tally.signed += b.signed.size()
	tally.denied += b.denied.size()
	tally.delivered += b.delivered.size()
	tally.empties += b.delivered.count("empty")
	if not b.won:
		phase = "over"
		receipt = {wave = wave, kills = b.kills, lost = b.lost}
		return
	last_stand_used = last_stand_used or b.last_stand_used
	people = maxi(1, b.people())
	meter = b.meter
	var wage := Tune.wage(wave)
	var tips := mini(coins / 5, int(stamp("tips"))) if stamps.has("tips") else 0
	coins += b.purse + wage + tips
	tally.coins += b.purse + wage + tips
	# The belts have changed during the wave: what was signed for went on at once.
	belt = b.belt.duplicate(true)
	theirs = b.theirs.duplicate(true)
	var news := []
	var fell := b.fell.duplicate(true)
	for id: String in b.taken:
		var at := Belts.find(belt, id)
		if at >= 0:
			belt.remove_at(at)
			news.append({what = "stolen", id = id})
	var before := {belt = belt.duplicate(true), theirs = theirs.duplicate(true)}
	for i in range(late.size() - 1, -1, -1):
		late[i].waves -= 1
		if late[i].waves <= 0:
			fell.append_array(_to_them(late[i].id, late[i].lv))
			late.remove_at(i)
	for n: Dictionary in Belts.pass_wave(belt):
		n.side = "you"
		news.append(n)
	for n: Dictionary in Belts.pass_wave(theirs):
		n.side = "them"
		news.append(n)
	_chain(news)
	receipt = {wave = wave, name = wave_name(), signed = b.signed.duplicate(), delivered = b.delivered.duplicate(), denied = b.denied.duplicate(),
		fell = fell, kills = b.kills, lost = b.lost, purse = b.purse, wage = wage, tips = tips, news = news, before = before}
	if wave >= Content.WAVES:
		phase = "won"
		return
	if Content.BOSS_WAVES.has(wave):
		places += 1
		room += 10
		var fresh := clampi(maxi(BOSS_RECRUITS, ceili(limit() * 0.67) - people), 0, maxi(limit() - people, 0))
		people += fresh
		receipt.place = true
		receipt.fresh = fresh
	wave += 1
	for p: Dictionary in b.spare:
		_mine(p.id, p.lv)
	_open_depot()


## The Chain Letter changes sides after every wave.
func _chain(news: Array) -> void:
	var here := Belts.find(belt, "chain")
	var there := Belts.find(theirs, "chain")
	if here >= 0 and belt[here].age >= 1:
		var p: Dictionary = belt[here]
		belt.remove_at(here)
		_to_them("chain", p.lv)
		news.append({what = "chain", side = "them"})
	elif there >= 0 and theirs[there].age >= 1:
		var p: Dictionary = theirs[there]
		theirs.remove_at(there)
		_mine("chain", p.lv)
		news.append({what = "chain", side = "you"})


# --- saving -------------------------------------------------------------------------------------------------------------------------

const KEEP := ["seed_", "wave", "captain", "stamps", "chaos", "people", "coins", "belt", "places", "room", "theirs", "hand", "late", "meter",
	"last_stand_used", "catalogue", "recipes", "guided", "phase", "shelf", "counter", "shuffles", "hired", "strap_sold", "served", "receipt", "tally"]


func to_dict() -> Dictionary:
	var out := {}
	for key: String in KEEP:
		out[key] = get(key)
	return out.duplicate(true)


static func from_dict(d: Dictionary) -> Run:
	var r := Run.new()
	for key: String in KEEP:
		if d.has(key):
			r.set(key, _whole(d[key]))
	r._tidy()  # older saves can have two stacks of a parcel
	return r


## JSON turns every number into a decimal; whole ones go back to being whole.
static func _whole(v: Variant) -> Variant:
	if v is float and v == floorf(v) and absf(v) < 9e15:
		return int(v)
	if v is Array:
		return v.map(_whole)
	if v is Dictionary:
		var out := {}
		for k: Variant in v:
			out[k] = _whole(v[k])
		return out
	return v
