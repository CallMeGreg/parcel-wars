extends Node
## Runs every method named test_* in every tests/test_*.gd: Godot --headless --path game res://tests/run_tests.tscn [-- filter]
## GDScript errors do not stop a function's caller, so any engine error logged during a test also fails it.


class ErrorWatch:
	extends Logger
	var seen: PackedStringArray = []

	func _log_error(_function: String, file: String, line: int, code: String, rationale: String, _editor: bool, _type: int,
			_backtraces: Array[ScriptBacktrace]) -> void:
		seen.append("engine error at %s:%d: %s" % [file, line, rationale if rationale != "" else code])


func _ready() -> void:
	var watch := ErrorWatch.new()
	OS.add_logger(watch)
	App.no_saves = true
	var args := OS.get_cmdline_user_args()
	var filter := args[0] if args.size() > 0 else ""
	var failed := 0
	var passed := 0
	for file in DirAccess.get_files_at("res://tests"):
		if not (file.begins_with("test_") and file.ends_with(".gd")):
			continue
		var suite: Object = load("res://tests/" + file).new()
		if suite is not TestSuite:
			continue
		for method in suite.get_method_list():
			var name_: String = method.name
			if not name_.begins_with("test_") or (filter != "" and not (file + ":" + name_).contains(filter)):
				continue
			suite.problems.clear()
			watch.seen.clear()
			var start := Time.get_ticks_msec()
			suite.call(name_)
			var ms := Time.get_ticks_msec() - start
			suite.problems.append_array(watch.seen)
			if suite.problems.is_empty():
				passed += 1
				print("  ok    %s:%s (%d ms)" % [file, name_, ms])
			else:
				failed += 1
				print("  FAIL  %s:%s" % [file, name_])
				for p: String in suite.problems.slice(0, 12):
					print("        ", p)
	print("%d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed > 0 or passed == 0 else 0)
