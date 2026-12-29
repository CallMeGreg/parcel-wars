class_name Belts
## The two belts. A belt is an array of parcels, oldest first; a parcel is {id, lv, age}, where age counts the waves it has been there.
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


## Puts a parcel on your belt. A copy of one you have raises its level instead. False when there is no room.
static func put(belt: Array, places: int, id: String, lv := 1) -> bool:
	var at := find(belt, id)
	if at >= 0:
		belt[at].lv = mini(belt[at].lv + lv, Content.LEVELS)
		return true
	if belt.size() >= places:
		return false
	belt.append(parcel(id, mini(lv, Content.LEVELS)))
	return true


## Delivers a parcel to them and returns whatever fell off the far end. A copy raises the level and becomes the newest again.
static func push(belt: Array, places: int, id: String, lv := 1, junk := 1) -> Array:
	var at := find(belt, id)
	if at >= 0:
		var old: Dictionary = belt[at]
		belt.remove_at(at)
		old.lv = mini(old.lv + lv, Content.LEVELS)
		old.age = 0
		belt.append(old)
	else:
		belt.append(parcel(id, mini(lv, Content.LEVELS)))
	var dropped := []
	while belt.size() > 1 and used(belt, junk) > places:
		dropped.append(belt.pop_front())
	return dropped


## What the belt amounts to: {id: level}, with stickers, mirrors and a bubble-wrapped first parcel worked out. `lift` is what the
## later zones add to every parcel, on both belts.
static func effective(belt: Array, other: Array, wrap := 0, lift := 0) -> Dictionary:
	var levels := {}
	for i in belt.size():
		var p: Dictionary = belt[i]
		var lv: int = p.lv + (lift if p.id not in ["empty", "ticking", "chain", "sticker"] else 0)
		if i == 0 and p.id != "empty":
			lv += wrap
		if i + 1 < belt.size() and belt[i + 1].id == "sticker":
			lv += int(belt[i + 1].lv)
		if p.id == "mirror":
			if other.is_empty() or other[-1].id in ["mirror", "sticker", "empty", "ticking", "chain"]:
				continue
			levels[other[-1].id] = int(levels.get(other[-1].id, 0)) + lv
		elif p.id != "sticker":
			levels[p.id] = int(levels.get(p.id, 0)) + lv
	return levels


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
