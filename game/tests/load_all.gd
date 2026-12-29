extends Node
## Loads every script and shader, so that a mistake in one that no test happens to touch is still found. A scene, because scripts run
## with -s do not know the autoloads.


func _ready() -> void:
	var bad := 0
	var n := 0
	for path in _files("res://"):
		n += 1
		var r: Resource = load(path)
		if r == null or (r is GDScript and not (r as GDScript).can_instantiate() and not path.contains("tests/")):
			print("BROKEN ", path)
			bad += 1
	print("%d files, %d broken" % [n, bad])
	get_tree().quit(1 if bad else 0)


func _files(dir: String) -> Array:
	var out := []
	for d in DirAccess.get_directories_at(dir):
		if not d.begins_with(".") and d != "ios":
			out.append_array(_files(dir.path_join(d)))
	for f in DirAccess.get_files_at(dir):
		if f.get_extension() in ["gd", "gdshader", "tscn"]:
			out.append(dir.path_join(f))
	return out
