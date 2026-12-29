class_name TestSuite
extends RefCounted

var problems: PackedStringArray = []


func check(ok: bool, message: String) -> void:
	if not ok:
		problems.append(message)


func same(got: Variant, want: Variant, message: String) -> void:
	if typeof(got) != typeof(want) or got != want:
		problems.append("%s: got %s, want %s" % [message, got, want])


## Names from the tables are StringNames; for comparing they become plain words.
func words(names: Array) -> Array:
	return names.map(func(n: Variant) -> String: return String(n))


## "coffee:2 hats" as a belt.
func belt(text: String) -> Array:
	var out := []
	for word in text.split(" ", false):
		var pair := word.split(":")
		out.append(Belts.parcel(pair[0], int(pair[1]) if pair.size() > 1 else 1))
	return out


## A belt as "coffee:2 hats:1".
func short(parcels: Array) -> String:
	return " ".join(parcels.map(func(p: Dictionary) -> String: return "%s:%d" % [p.id, p.lv]))
