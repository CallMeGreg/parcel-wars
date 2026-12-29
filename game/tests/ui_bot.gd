extends Node
## Plays the whole game through its interface with real input events: title, tutorial, waves, Depot, sheets, the end, stamps, and again.
## Fails when a script breaks, when nothing can be tapped any more, or when a screen is a dead end.
##
##   Godot --headless --path game --fixed-fps 60 res://tests/ui_bot.tscn -- --runs=3 [--easy] [--size=390x844] [--film] [--seed=1]

var runs := 3
var easy := false
var film := false
var limit := 0.0
var main: Main
var bot: Bot
var rng := RandomNumberGenerator.new()
var taps := 0
var seen := {}
var _wait := 0.0
var _stuck := 0.0
var _where := ""
var _t := 0.0
var _finished := 0
var _speed := 1


func _ready() -> void:
	var size := Vector2i(390, 844)
	var s := 1
	for arg in OS.get_cmdline_user_args():
		if arg == "--easy":
			easy = true
		elif arg == "--film":
			film = true
		elif arg.begins_with("--runs="):
			runs = int(arg.split("=")[1])
		elif arg.begins_with("--seconds="):
			limit = float(arg.split("=")[1])
		elif arg.begins_with("--seed="):
			s = int(arg.split("=")[1])
		elif arg.begins_with("--size="):
			var p := arg.split("=")[1].split("x")
			size = Vector2i(int(p[0]), int(p[1]))
	rng.seed = s
	seed(s)
	if not film:
		get_window().size = size
	App.insets = Vector4(0, 47, 0, 34) if size.y > size.x and size.y > 700 else Vector4(0, 20, 0, 0)
	App.profile = Profile.new()
	App.run = null
	bot = Bot.new("both", 0.9, s)
	main = Main.new()
	add_child(main)


func _physics_process(dt: float) -> void:
	_t += dt
	if limit > 0.0 and _t > limit:
		_done("ok")
		return
	_wait -= dt
	var screen := main.screen
	var name_: String = (screen.get_script() as Script).get_global_name() if screen else &""
	if main.sheet and is_instance_valid(main.sheet):
		name_ += "+" + (main.sheet.get_script() as Script).get_global_name()
	if name_ != _where:
		_where = name_
		if name_ == "DepotScreen" and OS.get_cmdline_user_args().has("--count"):
			print("wave %d: %d objects, %d nodes, %.1f MB" % [App.run.wave, Performance.get_monitor(Performance.OBJECT_COUNT), Performance.get_monitor(Performance.OBJECT_NODE_COUNT),
				Performance.get_monitor(Performance.MEMORY_STATIC) / 1e6])
		_stuck = 0.0
		seen[name_] = int(seen.get(name_, 0)) + 1
	_stuck += dt
	if _stuck > (600.0 if screen is WaveScreen else 60.0):
		print("ui bot: stuck on ", _where, " after ", taps, " taps; wave ", App.run.wave if App.run else 0)
		_done("STUCK")
		return
	if main._busy:
		return
	if screen is WaveScreen and main.sheet == null:
		_play(screen as WaveScreen, dt)
		return
	Input.action_release("walk_left")
	Input.action_release("walk_right")
	if _wait > 0.0:
		return
	_wait = rng.randf_range(0.25, 0.7) if film else 0.12
	_tap_something()


func _play(w: WaveScreen, dt: float) -> void:
	if w.coach.blocking():
		if w.coach._t > (1.6 if film else 0.5):
			_tap(w.size * 0.5)
		return
	var b := w.battle
	if easy:
		b.guard = 99  # nobody falls, so the run gets to the end
	var d := bot.walk(b, dt)
	for pair: Array in [["walk_left", d < -0.3], ["walk_right", d > 0.3]]:
		if pair[1]:
			Input.action_press(pair[0], absf(d))
		else:
			Input.action_release(pair[0])
	if bot.wants_chaos(b):
		w._finger(5, w.hud.chaos_center(), true)
		w._finger(5, w.hud.chaos_center(), false)
	if rng.randf() < (0.0001 if easy else 0.0005) and not film:
		_tap(w.hud.pause_button.get_global_rect().get_center())


## Everything that can be tapped right now: the topmost sheet, else the screen.
func _targets() -> Array:
	var root: Node = main.over_all if main.sheet else main.screen
	var out := []
	var tours := main.screen.find_children("*", "Tour", true, false)
	if not tours.is_empty():
		return [tours[-1]]
	var queue := [root]
	# A sheet opened from a sheet lies inside it and covers it.
	var sheets := root.find_children("*", "Sheet", true, false)
	if not sheets.is_empty():
		queue = [sheets[-1]]
	while not queue.is_empty():
		var n: Node = queue.pop_front()
		if n is Control and not (n as Control).is_visible_in_tree():
			continue
		if (n is Btn and not (n as Btn).disabled) or (n is Tile and (n as Tile).mouse_filter != Control.MOUSE_FILTER_IGNORE) \
				or (n is StampTile and (n as StampTile).mouse_filter != Control.MOUSE_FILTER_IGNORE) or n is ReceiptSheet or n is Knob:
			out.append(n)
		queue.append_array(n.get_children())
	return out


func _tap_something() -> void:
	var t := _targets()
	if t.is_empty() or (main.sheet and rng.randf() < 0.12):
		_tap(Vector2(12, main.holder.size.y * 0.5))  # beside the sheet
		return
	# Buttons that lead on are more interesting than those that lead away.
	var pick: Control = t[rng.randi() % t.size()]
	for c: Control in t:
		if c is Btn and (c as Btn).kind == "blue" and rng.randf() < 0.45:
			pick = c
	if pick is Btn and (pick as Btn).text in ["Give up", "End it"] and (easy or rng.randf() < 0.9):
		return  # an easy run is there to see everything up to the last wave
	_tap(pick.get_global_rect().get_center())


func _tap(at: Vector2) -> void:
	taps += 1
	for down: bool in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = down
		e.position = get_viewport().get_screen_transform() * at
		e.global_position = e.position
		Input.parse_input_event(e)
	Input.flush_buffered_events()


func _process(_dt: float) -> void:
	if App.profile.runs > _finished:
		_finished = App.profile.runs
		print("run %d: wave %d, best %d, stamps %d, picks %d" % [_finished, App.run.wave if App.run else 0, App.profile.best, App.profile.stamps.size(), App.profile.picks])
	if _finished >= runs and main.screen is TitleScreen:
		_done("ok" if not easy or App.profile.wins > 0 else "ONLY GOT TO WAVE %d" % App.profile.best)


func _done(verdict: String) -> void:
	# Nodes that were made and never put anywhere are never freed either.
	var lost := int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT))
	if lost > 0 and verdict == "ok":
		verdict = "%d NODES LEFT OVER" % lost
	print("seen: ", seen)
	print("ui bot: %s, %d taps, %d s of play" % [verdict, taps, int(_t)])
	get_tree().quit(0 if verdict == "ok" else 1)
