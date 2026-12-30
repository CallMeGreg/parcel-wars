extends Node
## Builds every screen at the size of every kind of device and complains about whatever sticks out of the safe area or is cut off. A
## screen that fits here fits there.
##
##   Godot --headless --path game res://tests/fit.tscn [-- --only=depot] [--device=se]

const DEVICES := {
	se = [Vector2(375, 667), Vector4(0, 20, 0, 0)],
	mini = [Vector2(375, 812), Vector4(0, 50, 0, 34)],
	phone = [Vector2(390, 844), Vector4(0, 47, 0, 34)],
	max = [Vector2(440, 956), Vector4(0, 62, 0, 34)],
	ipad = [Vector2(744, 1133), Vector4(0, 24, 0, 20)],
	ipad_wide = [Vector2(1133, 744), Vector4(0, 24, 0, 20)],
	ipad_pro = [Vector2(1366, 1024), Vector4(0, 24, 0, 20)],
	mac = [Vector2(1280, 800), Vector4.ZERO],
	mac_small = [Vector2(960, 600), Vector4.ZERO],
}
const STATES := ["title", "title_run", "envelope", "depot_2", "depot_boss", "depot_last", "depot_double", "depot_counter", "depot_hand", "depot_pick", "depot_mix", "depot_more", "receipt", "receipt_boss",
	"parcel", "parcel_mirror", "parcel_max", "yours", "yours_sticker", "settings", "settings_tilt", "pause", "catalogue", "album", "end", "end_won", "picks", "news", "news_2", "news_3", "wave", "tour", "tour_2",
	"tour_3", "tour_4", "tour_express"]

var bad := 0
var tight := {}  ## screen -> [how large its text ends up after shrinking to fit, on which device]


func _ready() -> void:
	var only := ""
	var device := ""
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--only="):
			only = arg.split("=")[1]
		elif arg.begins_with("--device="):
			device = arg.split("=")[1]
	for name_: String in DEVICES:
		if device != "" and device != name_:
			continue
		for state: String in STATES:
			if only == "" or state.begins_with(only):
				await _try(name_, state)
	print("how large text ends up on the tightest device:")
	for state: String in tight:
		print("  %-14s  %.2f %s" % [state, tight[state][0], tight[state][1]])
		if tight[state][0] < 0.85:
			bad += 1
			print("  ^ too small to read")
	print("fit: ", "ok" if bad == 0 else "%d problems" % bad)
	get_tree().quit(1 if bad else 0)


func _try(device: String, state: String) -> void:
	var points: Vector2 = DEVICES[device][0]
	var k := App.units(points)
	var view := SubViewport.new()
	view.size = Vector2i((points / k).round())
	add_child(view)
	App.insets = (DEVICES[device][1] as Vector4) / k
	App.settings.controls = "tilt" if state == "settings_tilt" else "hold"
	var main := _make(view, state)
	for i in (45 if state == "depot_pick" else 8):
		await get_tree().process_frame
	for f: Fit in main.find_children("*", "Fit", true, false):
		if not tight.has(state) or f._k < tight[state][0]:
			tight[state] = [f._k, device]
	var safe := Rect2(App.insets.x, App.insets.y, view.size.x - App.insets.x - App.insets.z, view.size.y - App.insets.y - App.insets.w).grow(1.0)
	var found := {}
	_look(main.over_all if main.sheet else main.screen, safe, found, "")
	for what: String in found:
		bad += 1
		print("%-9s %-14s %s" % [device, state, what])
	if state == "depot_mix":
		var shown := (main.screen as DepotScreen)._next.find_children("*", "Tile", true, false).map(func(t: Tile) -> String: return t.id)
		for id: String in App.run.manifest() + App.run.manifest(App.run.wave + 1):
			if not shown.has(id):
				bad += 1
				print("%-9s Mix does not see %s" % [device, id])
	if state == "tour_express":
		_both_rows(device, main.screen as DepotScreen)
	if state == "envelope":
		await _turn_through(device, main.screen as EnvelopeScreen)
	if state == "end_won":
		await _winner(device, view, main)
	view.queue_free()
	await get_tree().process_frame


## The first boss gives both sides a slot: the tip lights both rows, wherever they are on this device, and covers neither.
func _both_rows(device: String, depot: DepotScreen) -> void:
	var tour: Tour = depot.find_children("*", "Tour", true, false)[0]
	var lit := tour._lit()
	for row: BeltRow in [depot.their_belt, depot.your_belt]:
		if not lit.any(func(r: Rect2) -> bool: return r.encloses(row.get_global_rect())):
			bad += 1
			print("%-9s the tip about a new slot does not light the upgrades of %s" % [device, row.side])
	if lit.any(func(r: Rect2) -> bool: return r.intersects(tour._box)):
		bad += 1
		print("%-9s the tip about a new slot covers what it is about" % device)


## The box about a captain has one size, whoever it is about and whether they are unlocked or not.
func _turn_through(device: String, screen: EnvelopeScreen) -> void:
	var sizes := {}
	for wins: int in [1, 0]:
		App.profile.wins = wins
		App.profile.best = 20 * wins
		for i in Content.CAPTAINS.size():
			screen.turn(1)
			for k in 4:
				await get_tree().process_frame
			sizes[screen.find_children("*", "PanelContainer", true, false)[0].size.round()] = App.profile.captain
	if sizes.size() > 1:
		bad += 1
		print("%-9s the box about a captain changes its size: %s" % [device, sizes])


## The card after a win is about the run that was won, not about whoever goes next. And a tablet can be turned while it is there.
func _winner(device: String, view: SubViewport, main: Main) -> void:
	var says := main.screen.find_children("*", "Label", true, false).map(func(l: Label) -> String: return l.text)
	for text: String in ["Wave 20 Cleared", Content.CAPTAINS[App.run.captain].name]:
		if not says.has(text):
			bad += 1
			print("%-9s the winning screen does not say %s" % [device, text])
	var stamps := {}
	for s: StampTile in main.screen.find_children("*", "StampTile", true, false):
		stamps[s.id] = s.lv
	if stamps != App.run.stamps:
		bad += 1
		print("%-9s the winning screen shows the stamps %s, not %s" % [device, stamps, App.run.stamps])
	var points := Vector2(DEVICES[device][0].y, DEVICES[device][0].x)
	view.size = Vector2i((points / App.units(points)).round())
	for i in 8:
		await get_tree().process_frame
	var found := {}
	_look(main.screen, Rect2(Vector2.ZERO, view.size).grow(1.0), found, "")
	for what: String in found:
		bad += 1
		print("%-9s end_won turned   %s" % [device, what])


func _look(n: Node, safe: Rect2, found: Dictionary, path: String) -> void:
	if n is Control:
		var c := n as Control
		if not c.is_visible_in_tree():
			return
		var leaf := c is Label or c is RichTextLabel or c is Btn or c is Tile or c is StampTile or c is BeltRow or c is Knob or c is ScrollContainer
		if leaf:
			var r := c.get_global_rect()
			var name_ := _name(c)
			if not safe.encloses(r):
				var over := maxf(maxf(safe.position.x - r.position.x, r.end.x - safe.end.x), maxf(safe.position.y - r.position.y, r.end.y - safe.end.y))
				found["%s sticks out by %d" % [name_, over]] = true
			if c is Label:
				var l := c as Label
				if l.get_minimum_size().y > l.size.y + 1.5 or (l.autowrap_mode == TextServer.AUTOWRAP_OFF and l.get_minimum_size().x > l.size.x + 1.5):
					found["%s is cut off" % name_] = true
			elif c is RichTextLabel and (c as RichTextLabel).get_content_height() > c.size.y + 1.5:
				found["%s is cut off" % name_] = true
		if c is ScrollContainer:
			return
	for child in n.get_children():
		_look(child, safe, found, path)


func _name(c: Control) -> String:
	var script := c.get_script() as Script
	var kind: String = script.get_global_name() if script and script.get_global_name() != &"" else c.get_class()
	var words := ""
	if c is Label:
		words = (c as Label).text
	elif c is RichTextLabel:
		words = (c as RichTextLabel).get_parsed_text()
	elif c is Btn:
		words = (c as Btn).text
	elif c is Tile:
		words = (c as Tile).id
	return "%s '%s'" % [kind, words.left(26)]


func _make(view: SubViewport, state: String) -> Main:
	var p := Profile.new()
	App.profile = p
	p.best = 17
	p.runs = 6
	p.wins = 2
	p.chaos_open = 2
	p.records = {moose = 20, pip = 17}
	p.beaten = {moose = 2}
	p.stamps = {headcount = 2, sure_shot = 1, junk_mail = 1, haggler = 1, overtime = 1, light_feet = 3}
	p.envelope = ["headcount", "sure_shot", "junk_mail"]
	p.captain = "mix" if state == "depot_mix" else "moose"
	p.picks = 1
	var wave: int = {depot_2 = 2, depot_boss = 15, depot_last = 20, depot_double = 17, receipt_boss = 16, tour_express = 6, end_won = 20}.get(state, 18)
	var run := Run.start({seed = 4, captain = p.captain, unlocked = Content.PARCELS.keys(), stamps = p.on_envelope()})
	run.wave = wave
	run.places = 8
	run.room = 55
	run.people = 48
	run.coins = 123
	if state == "depot_double":
		run.recipes[17] = "double_booked"
	run.belt = []
	run.theirs = []
	for id: String in ["needles", "sticker", "hats", "fireworks", "megaphone", "gloves", "dolls", "chopper"]:
		Belts.put(run.belt, 8, id, 4)
	for id: String in ["marksman", "ticking", "needles", "muscle", "megaphone"]:
		Belts.push(run.theirs, 5, id, 3)
	run._open_depot()
	run.counter = {what = "strap", price = 38, sold = false} if state != "depot_2" else {}
	if state in ["depot_more", "parcel_mirror", "yours_sticker"]:
		# The longest texts there are: something points at Jumbo Size on either side.
		run.stamps.bubble_wrap = 3
		run.belt = []
		for id: String in ["hats", "mirror", "ticking", "gloves", "dolls", "chopper", "jumbo", "sticker"]:
			Belts.put(run.belt, 8, id, 5)
		run.theirs = []
		for id: String in ["mirror", "sticker", "jumbo"]:
			Belts.push(run.theirs, 5, id, 5)
		run.shelf[1] = {id = "mirror", lv = 2, price = 19, red = true, sold = false}
		run.belt[1].lv = 2
	if state == "parcel_mirror":
		run.belt.pop_back()
	if state == "parcel_max":
		run.belt[2].lv = Content.MOST
		run.shelf[1] = {id = run.belt[2].id, lv = 2, price = 19, red = false, sold = false}
	if state == "depot_hand":
		run.hand = [Belts.parcel("marksman", 2), Belts.parcel("sticker", 2)]
	App.run = run if state != "title" else null
	if state.begins_with("receipt"):
		run.receipt = {wave = wave - 1, name = run.wave_name(wave - 1), signed = ["needles", "sticker"], delivered = ["marksman", "megaphone"], denied = ["chopper"],
			fell = [Belts.parcel("ticking", 1), Belts.parcel("needles", 1)], kills = 388, lost = 49, purse = 27, wage = 12, tips = 4,
			news = [{what = "stolen", id = "needles"}, {what = "burst", side = "you", ids = ["hats", "sticker"]}, {what = "chain", side = "them"}],
			before = {belt = run.belt.duplicate(true), theirs = run.theirs.slice(0, 2)}, place = state == "receipt_boss", fresh = 12}
	if state == "end_won":
		# As much as there can be, and by somebody else than who is on the envelope now.
		run.captain = "penny"
		run.stamps = {headcount = 3, sure_shot = 3, spare_strap = 1, haggler = 2, overtime = 3, light_feet = 1}
		Belts.put(run.belt, 9, "coffee", 5)
	if state.begins_with("end") or state.begins_with("news"):
		run.phase = "won" if state != "end" else "over"
		p.best = 3
		p.wins = 0
		run.tally.merge({kills = 6125, lost = 742, signed = 29, delivered = 36}, true)
	var main := Main.new()
	view.add_child(main)
	match state:
		"title", "title_run": pass
		"envelope": main._show(EnvelopeScreen.new(main))
		"end", "end_won": main._show(EndScreen.new(main))
		"picks": main._show(EndScreen.new(main, true))
		"news", "news_2", "news_3":
			main._show(EndScreen.new(main))
			p.picks = 0
			(main.screen as EndScreen)._next()
			for i in int(state.trim_prefix("news").trim_prefix("_")) - 1:
				(main.screen as EndScreen)._news_page()
		"wave": main._show(main._wave_screen(Battle.new(run.leave())))
		_:
			main._show(DepotScreen.new(main))
			var depot := main.screen as DepotScreen
			match state:
				"tour", "tour_2", "tour_3", "tour_4":
					depot._explain()
					for i in int(state.trim_prefix("tour").trim_prefix("_")) - 1:
						(depot.find_children("*", "Tour", true, false)[0] as Tour)._next()
				"tour_express":
					for id: String in ["depot", "hand", "queue", "red", "service"]:
						p.seen[id] = true
					depot._explain()
				"parcel", "parcel_mirror", "parcel_max": depot._shelf_info(null, 1)
				"yours": depot._picked_yours(1, depot.your_belt._tiles[1])
				"yours_sticker": depot._picked_yours(7, depot.your_belt._tiles[7])
				"depot_pick":
					depot._picking = "raise"
					depot.refresh()
				"settings", "settings_tilt": main.open_sheet(SettingsSheet.new(main))
				"pause": main.open_sheet(PauseSheet.new(main))
				"catalogue": main.open_sheet(CatalogueSheet.new(run.catalogue))
				"album": main.open_sheet(AlbumSheet.new(main))
	return main
