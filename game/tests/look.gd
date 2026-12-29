extends Node
## Renders things to a picture without disturbing the desktop: the window stays small, the picture comes from a viewport of any size.
##
##   Godot --path game res://tests/look.tscn -- --what=people --out=/tmp/x.png --size=1400x900

var a := {what = "people", out = "/tmp/look.png", size = "1400x900"}


func _ready() -> void:
	for arg in OS.get_cmdline_user_args():
		var pair := arg.trim_prefix("--").split("=", true, 1)
		if pair.size() == 2:
			a[pair[0]] = pair[1]
	var size: PackedStringArray = String(a.size).split("x")
	var view := SubViewport.new()
	view.size = Vector2i(int(size[0]), int(size[1]))
	view.own_world_3d = true
	view.msaa_3d = Viewport.MSAA_4X
	view.handle_input_locally = false
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(view)
	if a.what == "perf":
		await _perf(view)
		get_tree().quit()
		return
	if a.what == "reel":
		await _reel(view)
		get_tree().quit()
		return
	call("_" + a.what, view)
	for i in int(a.get("frames", "8")):
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	view.get_texture().get_image().save_png(a.out)
	get_tree().quit()


func _sheet(view: SubViewport, names: Array, per_row: int, gap: Vector2, turn := 0.0, pitch := -24.0) -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("cfd6df")
	var world := WorldEnvironment.new()
	world.environment = env
	view.add_child(world)
	RenderingServer.global_shader_parameter_set("bend", 0.0)
	RenderingServer.global_shader_parameter_set("haze_range", Vector2(900, 1000))
	var rows := ceili(float(names.size()) / per_row)
	var root := Node3D.new()
	view.add_child(root)
	for i in names.size():
		var m := MeshInstance3D.new()
		m.mesh = Models.get_mesh(names[i])
		var mat := ShaderMaterial.new()
		mat.shader = load("res://shaders/toon.gdshader")
		mat.set_shader_parameter("outline", 0.024)
		m.material_override = mat
		var col := i % per_row
		var row := i / per_row
		m.position = Vector3((col - (per_row - 1) * 0.5) * gap.x, -row * gap.y, 0)
		m.rotation_degrees.y = turn
		root.add_child(m)
		print("%-16s %5d triangles" % [names[i], m.mesh.surface_get_array_index_len(0) / 3])
	var cam := Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = maxf(rows * gap.y, per_row * gap.x * view.size.y / view.size.x) * 1.04
	cam.rotation_degrees.x = pitch
	cam.position = Vector3(0, -(rows - 1) * gap.y * 0.5 + 0.5, 0) + cam.basis.z * 30.0
	view.add_child(cam)
	cam.current = true


func _people(view: SubViewport) -> void:
	_sheet(view, People.HAS.filter(func(n: String) -> bool: return not n.begins_with("wear")), 6, Vector2(2.0, 2.1), float(a.get("turn", "20")))


func _wear(view: SubViewport) -> void:
	_sheet(view, People.HAS.filter(func(n: String) -> bool: return n.begins_with("wear")), 4, Vector2(1.3, 1.6), 20.0)


## Moments of a wave on one sheet, through the real wave screen: --wave=8 --from=14 --every=0.8 --count=24 --cols=8 --tall=420
## --you=... --them=... --recipe=... --captain=... --offer=hats,coffee --want=hats (what the bot opens) --chaos=6 --people=20
## --fine=1 draws at an iPhone's full size, for single pictures. --go=20 starts Total Chaos after so many seconds.
func _reel(view: SubViewport) -> void:
	a.screen = "wave"
	var points := Vector2(float(a.get("w", "390")), float(a.get("h", "844")))
	view.size = Vector2i(points * (3.0 if a.has("fine") else 1.5))
	_screen(view)
	await get_tree().process_frame
	await get_tree().process_frame
	var main := view.get_child(0) as Main
	var w := main.screen as WaveScreen
	var tall := int(a.get("tall", "420"))
	var wide := roundi(tall * points.x / points.y)
	var cols := int(a.get("cols", "8"))
	var count := int(a.get("count", "24"))
	var sheet := Image.create(cols * (wide + 4), ceili(float(count) / cols) * (tall + 4), false, Image.FORMAT_RGB8)
	var next := float(a.get("from", "0"))
	var every := float(a.get("every", "0.8"))
	var b := w.battle
	var after := 0
	var i := 0
	view.render_target_update_mode = SubViewport.UPDATE_DISABLED
	while i < count and is_instance_valid(main):
		await get_tree().process_frame
		if a.has("go") and b.time >= float(a.go):
			b.meter = 1.0
			b.start_chaos()
			a.erase("go")
		if b.done:
			after += 1
		if b.time >= next or after >= every * 60.0:
			next += every
			after = 0
			view.render_target_update_mode = SubViewport.UPDATE_ONCE
			await RenderingServer.frame_post_draw
			var shot := view.get_texture().get_image()
			shot.convert(Image.FORMAT_RGB8)
			shot.resize(wide, tall, Image.INTERPOLATE_LANCZOS)
			sheet.blit_rect(shot, Rect2i(0, 0, wide, tall), Vector2i((i % cols) * (wide + 4), (i / cols) * (tall + 4)))
			i += 1
	print("people ", b.people(), " signed ", b.signed, " delivered ", b.delivered, " done ", b.done, " won ", b.won, " time ", snappedf(b.time, 0.1))
	sheet.save_png(a.out)


## How long a wave's frames take, split into the battle and the view with everything around it. Options as for the reel.
func _perf(view: SubViewport) -> void:
	a.screen = "wave"
	view.size = Vector2i(1170, 2532)
	_screen(view)
	await get_tree().process_frame
	await get_tree().process_frame
	var w := (view.get_child(0) as Main).screen as WaveScreen
	var b := w.battle
	w.autoplay = null
	w.held = true  # driven from here
	var bot := Bot.new("both", 0.85, 3)
	var logic := []
	var pictures := []
	var most := 0
	while not b.done and b.time < 60.0:
		b.move = bot.walk(b, 1.0 / 60.0)
		var t1 := Time.get_ticks_usec()
		b.step(1.0 / 60.0)
		var t2 := Time.get_ticks_usec()
		w.held = false
		w._process(1.0 / 60.0)
		w.held = true
		var t3 := Time.get_ticks_usec()
		logic.append(t2 - t1)
		pictures.append(t3 - t2)
		most = maxi(most, b.fn)
		if b.sn < 20:
			b._join(20)
		if int(b.time * 60.0) % 10 == 0:
			await get_tree().process_frame
	for pair: Array in [["battle", logic], ["view", pictures]]:
		var v: Array = pair[1]
		v.sort()
		print("%-7s half %5.2f ms   95%% %5.2f ms   99%% %5.2f ms   worst %5.2f ms" % [pair[0], v[v.size() / 2] / 1000.0, v[v.size() * 95 / 100] / 1000.0, v[v.size() * 99 / 100] / 1000.0, v[-1] / 1000.0])
	print("most foes at once ", most, ", ", b.time, " s")


func _parcels(text: String) -> Array:
	var out := []
	for pair in text.split(",", false):
		var bits := pair.split(":")
		out.append(Belts.parcel(bits[0], int(bits[1]) if bits.size() > 1 else 1))
	return out


## The app's icon, from the game's own models: --icon=prod or --icon=test. tools/art/icons.py turns the pictures into files.
func _icon(view: SubViewport) -> void:
	var test: bool = a.get("icon", "prod") == "test"
	RenderingServer.global_shader_parameter_set("bend", 0.0)
	RenderingServer.global_shader_parameter_set("haze_range", Vector2(900, 1000))
	var env := Environment.new()
	env.background_mode = Environment.BG_CANVAS
	var world := WorldEnvironment.new()
	world.environment = env
	view.add_child(world)
	var back := IconBack.new()
	back.test = test
	back.size = Vector2(view.size)
	var under := CanvasLayer.new()
	under.layer = -5
	under.add_child(back)
	view.add_child(under)
	var put := func(name_: String, at: Vector3, turn: Vector3, s: float, ink := 0.05) -> void:
		var m := Models.thing(name_, ink)
		m.position = at
		m.rotation_degrees = turn
		m.scale = Vector3.ONE * s
		view.add_child(m)
	# Pip's face only exists on his portrait: in the game he looks the other way.
	var portraits: GDScript = load("res://tests/icons.gd")
	for mesh: ArrayMesh in portraits.Faces.bust(portraits.Smooth.new(), portraits.Smooth.new(), "pip"):
		var m := MeshInstance3D.new()
		m.mesh = mesh
		m.material_override = Models.toon(0.05)
		m.position = Vector3(-0.90, -2.10, 0.0)
		m.rotation_degrees = Vector3(2, 20, 7)
		m.scale = Vector3.ONE * 2.85
		view.add_child(m)
	if test:
		put.call("goose", Vector3(1.10, -1.05, -0.30), Vector3(0, -30, -7), 2.15)
	else:
		put.call("grunt", Vector3(1.08, -1.62, -0.20), Vector3(4, -24, -10), 2.95)
	put.call("crate", Vector3(0.02, -2.62, 1.0), Vector3(5, -5, -5), 1.42)
	var over := CanvasLayer.new()
	var one := IconOne.new()
	one.size = Vector2(view.size)
	over.add_child(one)
	view.add_child(over)
	var cam := Camera3D.new()
	cam.fov = 30.0
	view.add_child(cam)
	cam.look_at_from_position(Vector3(0, 1.0, 8.4), Vector3(0, 0.02, 0))
	cam.current = true


class IconOne:
	extends Control

	func _draw() -> void:
		draw_set_transform(size * Vector2(0.50, 0.80), 0.085)
		Kit.write(self, "1", Kit.BIG, size.x * 0.34 / Kit.text_scale, Vector2(0, size.x * 0.012), Paint.INK, HORIZONTAL_ALIGNMENT_CENTER, size.x * 0.030)
		Kit.write(self, "1", Kit.BIG, size.x * 0.34 / Kit.text_scale, Vector2.ZERO, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, size.x * 0.024)


class IconBack:
	extends Control
	var test := false

	func _draw() -> void:
		var s := size.x
		if test:
			draw_rect(Rect2(Vector2.ZERO, size), Paint.YELLOW)
			for i in 9:
				var x := (i - 3) * s * 0.26
				draw_colored_polygon(PackedVector2Array([Vector2(x, 0), Vector2(x + s * 0.13, 0), Vector2(x + s * 0.13 - s * 0.6, s), Vector2(x - s * 0.6, s)]), Paint.INK)
			return
		draw_rect(Rect2(Vector2.ZERO, size), Paint.BLUE)
		var edge := PackedVector2Array()
		var n := 9
		for i in n + 1:
			edge.append(Vector2(s * (0.53 + (0.045 if i % 2 == 0 else -0.045) - 0.07 * (float(i) / n - 0.5)), s * i / n))
		var red := edge.duplicate()
		red.append_array([Vector2(s, s), Vector2(s, 0)])
		# Rays behind both of them.
		for side in 2:
			if side == 1:
				draw_colored_polygon(red, Paint.RED)
			var from := Vector2(s * (0.27 if side == 0 else 0.76), s * 0.42)
			for i in 12:
				var a := i * TAU / 12.0 + 0.1
				var ray := PackedVector2Array([from, from + Vector2(cos(a - 0.13), sin(a - 0.13)) * s * 1.5, from + Vector2(cos(a + 0.13), sin(a + 0.13)) * s * 1.5])
				var half := red if side == 1 else _left(edge, s)
				for piece in Geometry2D.intersect_polygons(ray, half):
					draw_colored_polygon(piece, Color(1, 1, 1, 0.13))
		draw_polyline(edge, Paint.INK, s * 0.022, true)

	func _left(edge: PackedVector2Array, s: float) -> PackedVector2Array:
		var out := edge.duplicate()
		out.append_array([Vector2(0, s), Vector2(0, 0)])
		return out


## A wave played by the bot, stopped at --at seconds. --wave=3 --at=9 --people=12 --zone=first --you=hats:2,coffee:1 --them=party:1
func _battle(view: SubViewport) -> void:
	var wave := int(a.get("wave", "3"))
	var stage := Stage.new()
	view.add_child(stage)
	stage.set_zone(a.get("zone", Content.ZONES[Content.zone(wave)].id))
	var scene := BattleView.new(stage)
	view.add_child(scene)
	var run := Run.start({seed = int(a.get("seed", "3")), captain = a.get("captain", "pip"), unlocked = Content.PARCELS.keys()})
	run.wave = wave
	run.room = 25 + 10 * Content.zone(wave)
	run.people = int(a.get("people", "12"))
	run.belt = _parcels(a.get("you", ""))
	run.theirs = _parcels(a.get("them", ""))
	if a.has("recipe"):
		run.recipes[wave] = a.recipe
	var b := Battle.new(run.setup())
	scene.show_battle(b)
	var bot := Bot.new("both", 0.8, 5)
	var until := float(a.get("at", "9"))
	while b.time < until and not b.done:
		b.move = bot.walk(b, 1.0 / 60.0)
		if a.has("chaos") and b.time > until - float(a.chaos):
			b.meter = 1.0
			b.start_chaos()
		b.step(1.0 / 60.0)
		scene.tick(1.0 / 60.0)
		b.events.clear()
	print("people ", b.people(), " foes ", b.fn, " shots ", b.bn, " props ", b.props.size(), " time ", snappedf(b.time, 0.1), " done ", b.done)


## A whole screen as on an iPhone 14: --screen=title|depot|receipt|parcel|envelope|end|picks|news|wave|settings|pause|catalogue|album
func _screen(view: SubViewport) -> void:
	var points := Vector2(float(a.get("w", "390")), float(a.get("h", "844")))
	var k := App.units(points)
	var logical := points / k
	view.size_2d_override = Vector2i(logical.round())
	view.size_2d_override_stretch = true
	App.insets = Vector4(0, 47, 0, 34) / k if points.y > points.x and points.y > 700 else Vector4(0, 20, 0, 10) / k
	Kit.text_scale = App.TEXT_SIZES[int(a.get("text", "0"))]
	var wave := int(a.get("wave", "7"))
	var p := App.profile
	p.best = int(a.get("best", "12"))
	p.runs = 6
	p.stamps = {headcount = 2, sure_shot = 1, junk_mail = 1, haggler = 1, overtime = 1, light_feet = 3}
	p.envelope = ["headcount", "sure_shot", "junk_mail"]
	p.against = "quick_hands"
	p.captain = a.get("captain", "pip")
	p.picks = 1
	p.wins = int(a.get("wins", "0"))
	p.chaos_open = p.wins
	var run := Run.start({seed = int(a.get("seed", "4")), captain = p.captain, unlocked = Run._tier_ids(3), stamps = p.on_envelope()})
	run.wave = wave
	run.room = 25 + 10 * Content.zone(wave)
	run.places = 4 + Content.zone(wave)
	run.people = run.room - 7
	run.coins = 23
	for pair: Array in [["hats", 2], ["fireworks", 1], ["party", 1], ["dolls", 1]]:
		if run.belt.size() < run.places:
			Belts.put(run.belt, run.places, pair[0], pair[1])
	for id: String in ["weights", "party", "coffee", "empty"]:
		Belts.push(run.theirs, run.their_places(), id, 1, run.junk())
	run._open_depot()
	if a.has("counter"):
		run.counter = {what = a.counter, price = 12, sold = false}
	if a.has("hand"):
		run.hand = [Belts.parcel(a.hand, 1)]
	var what: String = a.get("screen", "depot")
	App.run = run
	if what in ["receipt"]:
		run.receipt = {wave = wave - 1, name = run.wave_name(wave - 1), signed = ["fireworks"], delivered = ["coffee"], denied = [], fell = [Belts.parcel("hats", 1)], kills = 88, lost = 9,
			purse = 7, wage = 6, tips = 0, news = [], before = {belt = run.belt.duplicate(true), theirs = run.theirs.slice(0, 2)}}
	if what in ["end", "news"]:
		run.phase = "won" if a.has("won") else "over"
		p.best = 3
		run.tally.merge({kills = 612, lost = 74, signed = 9, delivered = 6}, true)
	if what == "title":
		App.run = run if a.has("run") else null
	var main := Main.new()
	view.add_child(main)
	await get_tree().process_frame
	match what:
		"title": pass
		"lid": main.flaps.shut = float(a.get("shut", "1"))
		"depot", "receipt": main._show(DepotScreen.new(main))
		"tour":
			p.seen = {}
			main._show(DepotScreen.new(main))
			(main.screen as DepotScreen)._explain()
		"parcel":
			main._show(DepotScreen.new(main))
			(main.screen as DepotScreen)._shelf_info(null, 1)
		"yours":
			main._show(DepotScreen.new(main))
			(main.screen as DepotScreen)._picked_yours(1, (main.screen as DepotScreen).your_belt._tiles[1])
		"envelope": main._show(EnvelopeScreen.new(main))
		"end": main._show(EndScreen.new(main))
		"picks": main._show(EndScreen.new(main, true))
		"news":
			main._show(EndScreen.new(main))
			App.profile.picks = 0
			(main.screen as EndScreen)._next()
		"wave":
			if a.has("you"):
				run.belt = _parcels(a.you)
			if a.has("them"):
				run.theirs = _parcels(a.them)
			if a.has("people"):
				run.people = int(a.people)
			if a.has("recipe"):
				run.recipes[wave] = a.recipe
			run.chaos = int(a.get("chaos", "0"))
			var setup := run.leave()
			if a.has("offer"):
				var offer: PackedStringArray = String(a.offer).split(",")
				setup.plan = WavePlan.make({wave = wave, recipe = run.recipes[wave], parcels = Array(offer), them = run.their_levels(), seed = 5})
			var w := main._wave_screen(Battle.new(setup)) as WaveScreen
			if a.has("coach"):
				p.seen = {}
			else:
				w.autoplay = Bot.new("both", 0.85, 3)
				w.autoplay.run = run
				if a.has("want"):
					w.autoplay._wave = wave
					w.autoplay._want = {}
					for id: String in Content.PARCELS:
						w.autoplay._want[id] = 40.0 if String(a.want).split(",").has(id) else -20.0
			main._show(w)
		_:
			main._show(DepotScreen.new(main))
			match what:
				"settings": main.open_sheet(SettingsSheet.new(main))
				"pause": main.open_sheet(PauseSheet.new(main))
				"catalogue": main.open_sheet(CatalogueSheet.new(run.catalogue))
				"album": main.open_sheet(AlbumSheet.new(main))
