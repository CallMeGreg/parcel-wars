class_name Store
## Reads and writes the save files. A file is written next to the old one and then takes its place, so a crash in the middle never
## leaves half a save; the one before is kept as a spare.


static func read(name: String) -> Variant:
	for path: String in ["user://%s.json" % name, "user://%s.spare.json" % name]:
		if FileAccess.file_exists(path):
			var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
			if data is Dictionary:
				return data
	return null


static func write(name: String, data: Dictionary) -> void:
	if App.no_saves:
		return
	var path := "user://%s.json" % name
	var fresh := "user://%s.new.json" % name
	var f := FileAccess.open(fresh, FileAccess.WRITE)
	if f == null:
		push_warning("Cannot save %s: %s" % [name, error_string(FileAccess.get_open_error())])
		return
	f.store_string(JSON.stringify(data))
	f.close()
	var dir := DirAccess.open("user://")
	if dir.file_exists(path):
		dir.rename(path, "user://%s.spare.json" % name)
	dir.rename(fresh, path)


static func erase(name: String) -> void:
	if App.no_saves:
		return
	for path: String in ["user://%s.json" % name, "user://%s.spare.json" % name]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(path)
