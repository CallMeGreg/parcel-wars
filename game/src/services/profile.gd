class_name Profile
extends RefCounted
## What stays between runs: the loyalty card, stamps, captains, the catalogue. Nothing here is bought; it is all played for.

const HOLES := 10  ## on the loyalty card
const FIRST_PLACES := 3

var best := 1  ## the furthest wave ever reached
var records := {}  ## captain -> the furthest wave they have reached
var beaten := {}  ## captain -> how often they have beaten wave 20
var wins := 0
var runs := 0
var punches := 0
var picks := 0  ## stamps still to choose
var stamps := {}  ## id -> level
var envelope: Array = []
var captain := "pip"
var chaos := 0
var chaos_open := 0
var seen := {}  ## notes and news that have been read
var known := {}  ## parcel -> [times yours, times theirs]
var tally := {kills = 0, lost = 0, waves = 0, denied = 0, sold = 0, empties = 0, chaos = 0, coins = 0}
var fastest := 0
var offers := 0  ## counts stamp offers, so each is drawn anew and stays the same until it is taken

const KEEP := ["best", "records", "beaten", "wins", "runs", "punches", "picks", "stamps", "envelope", "captain", "chaos", "chaos_open", "seen",
	"known", "tally", "fastest", "offers"]


func reached(need: Dictionary) -> bool:
	return best >= int(need.get("wave", 0)) and wins >= int(need.get("wins", 0))


func tier() -> int:
	var t := 0
	for u: Dictionary in Content.UNLOCKS:
		if reached(u.need):
			t = maxi(t, u.tier)
	return t


func parcels() -> Array:
	return Run._tier_ids(tier())


func captains() -> Array:
	return Content.CAPTAINS.keys().filter(func(id: String) -> bool: return reached(Content.CAPTAINS[id].need))


## Places for stamps: one more for each kind of boss beaten the first time.
func stamp_places() -> int:
	return FIRST_PLACES + (1 if best > 5 else 0) + (1 if best > 10 else 0) + (1 if wins > 0 else 0)


func on_envelope() -> Dictionary:
	var out := {}
	for id: String in envelope:
		if stamps.has(id) and out.size() < stamp_places():
			out[id] = int(stamps[id])
	return out


## Books a finished run. Returns what is new: {punched, picks, best, tier, captains, places, chaos}.
func close(run: Run) -> Dictionary:
	assert(not run.booked, "a run counts once")
	var before_tier := tier()
	var before_captains := captains()
	var before_places := stamp_places()
	var before_best := best
	var won := run.phase == "won"
	var cleared := Content.WAVES if won else run.wave - 1
	var furthest := run.wave if not won else Content.WAVES
	runs += 1
	best = maxi(best, furthest)
	records[run.captain] = maxi(records.get(run.captain, 0), furthest)
	if won:
		wins += 1
		beaten[run.captain] = int(beaten.get(run.captain, 0)) + 1
		if run.chaos >= chaos_open:
			chaos_open = mini(chaos_open + 1, Content.CHAOS.size())
	for key: String in tally:
		if run.tally.has(key):
			tally[key] += int(run.tally[key])
	tally.waves += cleared
	var had := punches
	punches += cleared
	var full := punches / HOLES
	punches %= HOLES
	if room_for_stamps() == 0:
		full = 0
	picks += full
	return {had = had, punched = cleared, picks = full, best = best > before_best, tier = tier() if tier() > before_tier else 0,
		captains = captains().filter(func(id: String) -> bool: return not before_captains.has(id)), places = stamp_places() - before_places,
		chaos = chaos_open if won else 0}


## What a stamp does, and in brackets what that comes to with the captain who goes next.
func stamp_text(id: String, level: int) -> String:
	var now := ""
	match id:
		"headcount": now = "(%d in all)" % (Run.START_PEOPLE + int(Content.stamp_value(id, level)))
		"allowance": now = "(%d in all)" % (Run.purse_of(captain) + int(Content.stamp_value(id, level)))
		"skeet": now = "(%d in all)" % (Battle.COURIER_COINS + int(Content.stamp_value(id, level)))
		"bubble_wrap": now = "(%s, to begin with)" % Content.PARCELS[Content.CAPTAINS[captain].parcel].name
	return Content.stamp_text(id, level, now)


## How many stamps or levels are still to be had.
func room_for_stamps() -> int:
	var n := 0
	for id: String in Content.STAMPS:
		n += _top(id) - int(stamps.get(id, 0))
	return n


func _top(id: String) -> int:
	# Some stamps say the same at every level; those come only once.
	var you: Array = Content.STAMPS[id].you
	return 1 if you[0] == you[-1] else you.size()


## The two stamps to choose from.
func offer() -> Array:
	var g := RandomNumberGenerator.new()
	g.seed = hash("offer/%d/%d" % [offers, runs])
	var can: Array = Content.STAMPS.keys().filter(func(id: String) -> bool: return int(stamps.get(id, 0)) < _top(id))
	Run._shuffle(can, g)
	return can.slice(0, 2)


func take(id: String) -> void:
	stamps[id] = int(stamps.get(id, 0)) + 1
	picks = maxi(picks - 1, 0)
	offers += 1
	if not envelope.has(id) and envelope.size() < stamp_places():
		envelope.append(id)


## True the first time only.
func first(note: String) -> bool:
	if seen.has(note):
		return false
	seen[note] = true
	return true


func meet(id: String, side: String) -> void:
	if not known.has(id):
		known[id] = [0, 0]
	known[id][0 if side == "you" else 1] += 1


func to_dict() -> Dictionary:
	var out := {}
	for key: String in KEEP:
		out[key] = get(key)
	return out


static func from_dict(d: Dictionary) -> Profile:
	var p := Profile.new()
	for key: String in KEEP:
		if d.has(key):
			var v: Variant = Run._whole(d[key])
			if key == "tally":
				p.tally.merge(v, true)
			else:
				p.set(key, v)
	# Older saves only know the best of all captains. As long as there was only one, it is his.
	if not d.has("records") and p.runs > 0 and p.captains().size() == 1:
		p.records[p.captains()[0]] = p.best
	return p
