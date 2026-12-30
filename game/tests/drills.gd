extends Node
## Plays a wave with fingers and with tilt, the way a phone reports them: through the same events and sensors, not through shortcuts.
## Then finds a place in the Depot for a parcel that has none, tries to get more than five of one, looks at what the Depot explains, and
## beats the Convoy.
##
##   Godot --headless --path game --fixed-fps 60 res://tests/drills.tscn

var main: Main
var failed := 0
var passed := 0


func _ready() -> void:
	App.no_saves = true
	App.settings.controls = "hold"
	App.settings.level = 0.0
	App.settings.tilt = 1.0
	App.insets = Vector4(0, 47, 0, 34)
	App.profile = Profile.new()
	App.profile.runs = 3
	for id: String in Coach.NOTES:
		App.profile.seen[id] = true
	App.profile.seen["walk"] = true
	App.run = null
	get_window().size = Vector2i(390, 844)
	main = Main.new()
	add_child(main)
	await _wait(1.2)
	main.start_run(Run.start({seed = 4}))
	await _wait(1.2)
	await _fingers()
	await _buttons()
	await _pausing()
	await _notes()
	await _tilt()
	await _sheets()
	await _slots()
	await _five()
	await _three()
	await _convoy()
	print("drills: %d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed else 0)


func _fingers() -> void:
	var b := _screen().battle
	_touch(0, Vector2(60, 600), true)
	await _wait(0.3)
	_expect(b.squad_x < -1.0, "holding the left half walks left (%.2f)" % b.squad_x)
	_touch(1, Vector2(330, 600), true)
	await _wait(0.4)
	_expect(b.squad_v > 1.0, "a second finger on the right takes over (%.2f)" % b.squad_v)
	_touch(1, Vector2(330, 600), false)
	await _wait(0.2)
	_expect(b.squad_v < -1.0, "lifting it goes back to the first (%.2f)" % b.squad_v)
	_touch(0, Vector2(60, 600), false)
	await _wait(0.3)
	_expect(is_zero_approx(b.squad_v), "no finger, no walking (%.2f)" % b.squad_v)
	var x := b.squad_x
	await _wait(0.3)
	_expect(is_equal_approx(b.squad_x, x), "and it stays there")
	# A thumb that slides over the middle keeps its side, as long as it stays down.
	_touch(0, Vector2(150, 700), true)
	_drag(0, Vector2(250, 700))
	await _wait(0.2)
	_expect(b.squad_v < -1.0 or b.squad_x <= b.x_min + 0.01, "sliding keeps the side (%.2f)" % b.squad_v)
	_touch(0, Vector2(250, 700), false)
	await _wait(0.2)


func _buttons() -> void:
	var w := _screen()
	w.battle.meter = 1.0
	_touch(0, w.hud.chaos_center(), true)
	await _wait(0.1)
	_touch(0, w.hud.chaos_center(), false)
	_expect(w.battle.chaos_t > 0.0, "the button starts the Special")
	_expect(w.pad.held() == 0, "and is not a step to either side")


func _pausing() -> void:
	var w := _screen()
	_touch(0, Vector2(330, 600), true)
	await _wait(0.1)
	_touch(1, w.hud.pause_button.get_global_rect().get_center(), true)
	_touch(1, w.hud.pause_button.get_global_rect().get_center(), false)
	await _wait(0.4)
	_expect(main.sheet is PauseSheet, "the pause button works by touch while a thumb is down")
	var t := w.battle.time
	await _wait(0.4)
	_expect(is_equal_approx(w.battle.time, t), "nothing moves while it is paused")
	_touch(0, Vector2(330, 600), false)
	for name_: String in ["Settings", "Catalogue"]:
		if main.sheet is PauseSheet:
			await _tap(_button(name_))
		_expect(main.sheet != null and not main.sheet is PauseSheet, "%s opens from the pause menu" % name_)
		for b: Btn in main.sheet.find_children("*", "Btn", true, false) if main.sheet else []:
			if b.glyph == "close":
				await _tap(b)
				break
		_expect(main.sheet is PauseSheet and is_equal_approx(w.battle.time, t), "and its cross leads back there, still paused")
	var go: Btn
	for n in main.sheet.find_children("*", "Btn", true, false) if main.sheet else []:
		if (n as Btn).kind == "blue":
			go = n
	_expect(go != null, "there is a way on")
	if go:
		_touch(0, go.get_global_rect().get_center(), true)
		_touch(0, go.get_global_rect().get_center(), false)
	await _wait(0.5)
	_expect(main.sheet == null and w.battle.time > t, "a tap goes on")
	await _wait(0.3)
	_expect(is_zero_approx(w.battle.squad_v), "the thumb from before the pause is forgotten")
	_touch(0, Vector2(60, 600), true)
	await _wait(0.1)
	w.notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
	await _wait(0.3)
	_expect(main.sheet is PauseSheet, "a phone call pauses the game")
	main.resume()
	await _wait(0.3)
	_expect(is_zero_approx(w.battle.squad_v), "and nobody walks on by himself afterwards")
	_touch(0, Vector2(60, 600), false)


func _notes() -> void:
	var w := _screen()
	_touch(0, Vector2(60, 600), true)
	await _wait(0.1)
	w.coach._open["gate"] = true
	w.coach._say("gate", Coach.NOTES.gate, Vector2(200, 300))
	await _wait(0.6)
	_expect(w.coach.blocking(), "a note stops the world")
	_touch(1, Vector2(330, 600), true)
	_touch(1, Vector2(330, 600), false)
	await _wait(0.1)
	_expect(not w.coach.blocking(), "the other thumb puts it away")
	_touch(0, Vector2(60, 600), false)
	await _wait(0.1)


func _sheets() -> void:
	main.pause()
	main.open_sheet(SettingsSheet.new(main))
	await _wait(0.3)
	var knob: Knob = main.sheet.find_children("*", "Knob", true, false)[0]
	var r := knob.get_global_rect()
	App.settings.music = 0.1
	_touch(0, r.position + Vector2(r.size.x * 0.2, r.size.y * 0.5), true)
	for i in 8:
		_drag(0, r.position + Vector2(r.size.x * (0.2 + 0.1 * i), r.size.y * 0.5), Vector2(r.size.x * 0.1, 0))
	_touch(0, r.position + Vector2(r.size.x * 0.9, r.size.y * 0.5), false)
	await _wait(0.1)
	_expect(knob.value > 0.75, "a slider follows the finger (%.2f)" % knob.value)
	App.profile.best = 20
	App.profile.wins = 1
	main.open_sheet(CatalogueSheet.new())
	await _wait(0.3)
	var list: ScrollContainer = main.sheet.find_children("*", "ScrollContainer", true, false)[0]
	var c := list.get_global_rect().get_center()
	_touch(0, c + Vector2(0, 100), true)
	for i in 12:
		_drag(0, c + Vector2(0, 100 - i * 18), Vector2(0, -18))
		await _wait(0.02)
	_touch(0, c + Vector2(0, -98), false)
	await _wait(0.2)
	_expect(list.scroll_vertical > 60, "a list scrolls with the finger (%d)" % list.scroll_vertical)
	_expect(main.sheet.find_children("*", "ParcelCard", true, false).is_empty(), "and does not take that for a tap")
	main.close_sheet()
	# A button lets go without firing when another finger comes down, and when the phone takes the touch away.
	var fired := [0]
	var b := Btn.make("Test", "blue", 20.0, func() -> void: fired[0] += 1)
	b.position = Vector2(100, 300)
	main.over_all.add_child(b)
	await _wait(0.1)
	var at := b.get_global_rect().get_center()
	_touch(0, at, true)
	_touch(1, Vector2(30, 800), true)
	_touch(1, Vector2(30, 800), false)
	_touch(0, at, false)
	_expect(fired[0] == 0, "another finger takes the press away")
	_touch(0, at, true)
	_touch(0, at, false, true)
	_expect(fired[0] == 0, "so does the system")
	_touch(3, at, true)
	_touch(3, at, false)
	_expect(fired[0] == 1, "any finger can press it")
	b.queue_free()


## A parcel in your hands goes into an empty slot by itself. Only when there is none it has to be swapped.
func _slots() -> void:
	var run := App.run
	run.wave = 3
	run.places = 2
	run.belt = [Belts.parcel("coffee"), Belts.parcel("hats")]
	run.hand = [Belts.parcel("ice")]
	run._open_depot()
	main._show(DepotScreen.new(main))
	await _wait(0.3)
	var depot := main.screen as DepotScreen
	var first := depot.your_belt._tiles[0]
	var from := first.get_global_rect().get_center()
	var to := depot.your_belt._tiles[1].get_global_rect().get_center()
	_touch(0, from, true)
	_drag(0, to, to - from)
	_touch(0, to, false)
	_expect(_ids(run.belt) == ["coffee", "hats"] and main.sheet == null, "dragging an equipped upgrade leaves the belt alone")
	await _tap(first)
	var arrows := main.sheet.find_children("*", "Btn", true, false).filter(func(b: Btn) -> bool: return b.glyph in ["left", "right"]) if main.sheet else []
	_expect(main.sheet is ParcelCard and _button("Sell") != null and arrows.is_empty(), "equipped upgrade details offer Sell but no move controls")
	main.close_sheet()
	await _wait(0.3)
	var held := func() -> Control: return depot._tray.find_children("*", "Tile", true, false)[-1]
	await _tap(held.call())
	await _tap(_button("Swap it in"))
	_expect(_ids(run.belt) == ["coffee", "hats"] and depot._placing == 0, "a full belt asks which one has to go")
	await _tap(depot.your_belt._tiles[1])
	_expect(_ids(run.belt) == ["coffee", "ice"] and _ids(run.hand) == ["hats"], "and swaps the two")
	await _tap(depot.your_belt._tiles[0])
	await _tap(_button("Sell"))
	await _tap(held.call())
	_expect(_button("Swap it in") == null, "with an empty slot nothing has to be swapped")
	await _tap(_button("Add to Your Upgrades"))
	_expect(_ids(run.belt) == ["ice", "hats"] and run.hand.is_empty(), "it goes there right away")
	_expect(not depot._go.disabled, "and the next wave can come")


## Five of a parcel are all there can be: neither the shelf nor the counter takes money for a sixth.
func _five() -> void:
	var run := App.run
	run.wave = 6
	run.coins = 99
	run.belt = [Belts.parcel("coffee", 5), Belts.parcel("hats", 2)]
	run.hand = []
	run._open_depot()
	run.shelf = ["coffee", "hats"].map(func(id: String) -> Dictionary: return {id = id, lv = 1, price = 5, red = false, sold = false})
	run.counter = {what = "raise", price = 7, sold = false}
	main._show(DepotScreen.new(main))
	await _wait(0.3)
	var depot := main.screen as DepotScreen
	var buttons := depot._shelf.find_children("*", "Btn", true, false)
	_expect(buttons[0].disabled and buttons[0].text == "Max (5×)" and not buttons[1].disabled, "five of a parcel are marked as the most there can be")
	await _tap(buttons[0])
	await _tap(depot._shelf.find_children("*", "Tile", true, false)[0])
	await _tap(_button("Max (5×)"))
	_expect(run.coins == 99 and not run.shelf[0].sold and run.belt[0].lv == 5, "and can't be bought, neither on the shelf nor from the card")
	main.close_sheet()
	await _wait(0.2)
	await _tap(depot._service)
	await _tap(_button("Do it"))
	_expect(depot.your_belt._tiles.map(func(t: Tile) -> bool: return t.chosen) == [false, true], "Copy lights what can be copied")
	await _tap(depot.your_belt._tiles[0])
	_expect(run.coins == 99 and depot._picking == "raise", "a sixth copy is not to be had, and it keeps asking")
	await _tap(depot.your_belt._tiles[1])
	_expect(run.coins == 92 and run.belt[1].lv == 3, "the other one can be copied")


## The tip about three parcels waits until there are three. Wave 11 can also be two deliveries of two.
func _three() -> void:
	var run := App.run
	run.wave = 11
	for id: String in ["depot", "hand", "queue", "red", "service"]:
		App.profile.seen[id] = true
	for recipe: String in ["double_booked", "night_shift"]:
		run.recipes[11] = recipe
		main._show(DepotScreen.new(main))
		await _wait(0.2)
		(main.screen as DepotScreen)._explain()
		await _wait(0.2)
		var tours := main.screen.find_children("*", "Tour", true, false)
		var three := run.manifest().size() == 3
		_expect(tours.size() == (1 if three else 0), "%d parcels, %s" % [run.manifest().size(), "and a tip about three" if three else "and no tip about three"])


## The last truck blows up like the others, although the boss has fallen with it.
func _convoy() -> void:
	var run := Run.start({seed = 4})
	run.wave = 10
	run.people = 20
	main._show(main._wave_screen(Battle.new(run.setup())))
	await _wait(0.3)
	var boss := _screen().battle.boss
	for p: Battle.Prop in boss.parts.duplicate():
		boss.hit(p, p.hp + 1.0)
		await _wait(0.2)
	_expect(boss.beaten, "the Convoy is beaten")
	await _wait(3.2)
	var hulk := main.view.props.hulk
	var left := hulk.get_children().filter(func(n: Node3D) -> bool: return n.visible) if hulk else []
	_expect(left.is_empty(), "and none of its trucks stays on the road (%d)" % left.size())


func _ids(parcels: Array) -> Array:
	return parcels.map(func(p: Dictionary) -> String: return p.id)


func _button(text: String) -> Btn:
	for b: Btn in main.over_all.find_children("*", "Btn", true, false):
		if b.text == text and not b.is_queued_for_deletion():
			return b
	return null


func _tap(c: Control) -> void:
	var at := c.get_global_rect().get_center()
	_touch(0, at, true)
	_touch(0, at, false)
	await _wait(0.3)


func _tilt() -> void:
	var b := _screen().battle
	App.settings.controls = "tilt"
	b.squad_x = 0.0
	_lean(0.0)
	await _wait(0.3)
	_expect(is_zero_approx(b.squad_v), "held level it stands still")
	_lean(14.0)
	await _wait(0.3)
	_expect(b.squad_v > 2.0, "leaning to the right walks right (%.2f)" % b.squad_v)
	_lean(-14.0)
	await _wait(0.4)
	_expect(b.squad_v < -2.0 or b.squad_x <= b.x_min + 0.01, "leaning to the left walks left (%.2f)" % b.squad_v)
	_lean(14.0, 70.0)
	await _wait(0.5)
	_expect(b.squad_v > 2.0 or b.squad_x >= b.x_max - 0.01, "also when the phone lies almost flat (%.2f)" % b.squad_v)
	App.settings.level = 14.0
	await _wait(0.5)
	_expect(is_zero_approx(b.squad_v), "level is where the player says it is (%.2f)" % b.squad_v)
	App.settings.level = 0.0
	App.settings.controls = "hold"
	Input.set_gravity(Vector3.ZERO)


## Gravity as a phone feels it that leans `side` degrees and is tipped back by `back`.
func _lean(side: float, back := 35.0) -> void:
	var g := Vector3(0, -9.81, 0).rotated(Vector3.RIGHT, deg_to_rad(-back))
	var s := sin(deg_to_rad(side))
	Input.set_gravity(Vector3(9.81 * s, g.y * cos(deg_to_rad(side)), g.z * cos(deg_to_rad(side))))


func _screen() -> WaveScreen:
	return main.screen as WaveScreen


func _touch(index: int, at: Vector2, down: bool, canceled := false) -> void:
	var e := InputEventScreenTouch.new()
	e.index = index
	e.pressed = down
	e.canceled = canceled
	e.position = get_viewport().get_screen_transform() * at
	Input.parse_input_event(e)
	Input.flush_buffered_events()


func _drag(index: int, at: Vector2, by := Vector2.ZERO) -> void:
	var e := InputEventScreenDrag.new()
	e.index = index
	e.relative = by
	e.position = get_viewport().get_screen_transform() * at
	Input.parse_input_event(e)
	Input.flush_buffered_events()


func _wait(seconds: float) -> void:
	for i in int(seconds * 60.0):
		await get_tree().physics_frame


func _expect(ok: bool, what: String) -> void:
	if ok:
		passed += 1
	else:
		failed += 1
	print("  %s  %s" % ["ok  " if ok else "FAIL", what])
