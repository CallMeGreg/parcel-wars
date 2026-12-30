class_name Belts
## The two belts. A belt is an array of parcels, oldest first; a parcel is {id, lv, age}: lv copies of it, stacked on one place, and
## how many waves they have been there.
## Yours is arranged by hand. Theirs is a queue: when it is full, the newest parcel pushes the oldest off the end.


static func parcel(id: String, lv := 1) -> Dictionary:
	return {id = id, lv = lv, age = 0}


static func find(belt: Array, id: String) -> int:
	for i in belt.size():
		if belt[i].id == id:
			return i
	return -1


## How many places a belt's parcels take up. `junk` is what an Empty Box counts for (see the Junk Mail stamp).
static func used(belt: Array, junk := 1) -> int:
	var places := 0
	for p: Dictionary in belt:
		places += junk if p.id == "empty" else 1
	return places


## Puts a parcel on your belt. A copy of one you have is stacked on it. False when there is no room.
static func put(belt: Array, places: int, id: String, lv := 1) -> bool:
	var at := find(belt, id)
	if at >= 0:
		belt[at].lv = mini(belt[at].lv + lv, Content.MOST)
		return true
	if belt.size() >= places:
		return false
	belt.append(parcel(id, mini(lv, Content.MOST)))
	return true


## Delivers a parcel to them and returns whatever fell off the far end. A stack that grows becomes the newest again.
static func push(belt: Array, places: int, id: String, lv := 1, junk := 1) -> Array:
	var at := find(belt, id)
	if at >= 0:
		var old: Dictionary = belt[at]
		belt.remove_at(at)
		old.lv = mini(old.lv + lv, Content.MOST)
		old.age = 0
		belt.append(old)
	else:
		belt.append(parcel(id, mini(lv, Content.MOST)))
	var dropped := []
	while belt.size() > 1 and used(belt, junk) > places:
		dropped.append(belt.pop_front())
	return dropped


## What a Mirror shows: the newest parcel on the other belt, or "" when there is none or it is one that can't be copied.
static func reflection(other: Array) -> String:
	return "" if other.is_empty() or other[-1].id in ["mirror", "sticker", "empty", "ticking", "chain"] else other[-1].id


## What comes on top of the copies on one place, {who: how many}: Bubble Wrap round the first one, and a sticker behind it.
static func extras(belt: Array, i: int, wrap := 0) -> Dictionary:
	var out := {}
	if i == 0 and wrap > 0 and belt[i].id not in ["empty", "sticker"]:
		out.bubble_wrap = wrap
	if i + 1 < belt.size() and belt[i + 1].id == "sticker":
		out.sticker = int(Content.value("sticker", "you", belt[i + 1].lv))
	return out


## The belt as its labels tell it, place by place: {id, lv, plus, from, of}. A place holds five copies of its own at most; `plus` comes
## on top of them, `from` says who adds what, and `of` is what a Mirror shows. Its copies count for that parcel.
static func counted(belt: Array, other: Array, wrap := 0) -> Array:
	var shows := reflection(other)
	var out := []
	for i in belt.size():
		out.append({id = belt[i].id, lv = int(belt[i].lv), from = extras(belt, i, wrap), of = shows if belt[i].id == "mirror" else ""})
	var glass := find(belt, "mirror")
	var twin := find(belt, shows)
	for p: Dictionary in out:
		p.plus = _sum(p.from)
	if glass >= 0 and twin >= 0:
		out[twin].from.mirror = out[glass].lv + out[glass].plus
		out[twin].plus += out[twin].from.mirror
	return out


## What the belt amounts to: {id: copies}, with stickers, mirrors and a bubble-wrapped first parcel worked out.
static func effective(belt: Array, other: Array, wrap := 0) -> Dictionary:
	var levels := {}
	for p: Dictionary in counted(belt, other, wrap):
		var id: String = p.of if p.id == "mirror" else p.id
		if id in ["", "sticker"] or (p.id == "mirror" and find(belt, id) >= 0):
			continue  # what a Mirror adds to a parcel you have is in that one's own count
		levels[id] = int(levels.get(id, 0)) + p.lv + p.plus
	return levels


static func _sum(from: Dictionary) -> int:
	return from.values().reduce(func(a: int, b: int) -> int: return a + b, 0)


## One wave has passed. Returns what happened to the belt: [{what = "burst", ids}] when a Ticking Parcel went off.
static func pass_wave(belt: Array) -> Array:
	var news := []
	for p: Dictionary in belt:
		p.age += 1
	var at := find(belt, "ticking")
	if at >= 0 and belt[at].age >= 3:
		var gone := []
		if at + 1 < belt.size():
			gone.append(belt[at + 1].id)
			belt.remove_at(at + 1)
		belt.remove_at(at)
		if at - 1 >= 0 and at - 1 < belt.size():
			gone.append(belt[at - 1].id)
			belt.remove_at(at - 1)
		news.append({what = "burst", ids = gone})
	return news
