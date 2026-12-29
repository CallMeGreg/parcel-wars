class_name TitleScreen
extends Control
## The road, with somebody already on it, and the name of the company.

var main: Main
var _battle: Battle
var _bot: Bot
var _t := 0.0
var _seed := 0


func _init(main_: Main) -> void:
	main = main_
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _ready() -> void:
	var s := get_node_or_null("/root/Sfx")
	if s:
		s.music("title")
	_seed = randi() % 1000
	_walk_on()
	_build()
	resized.connect(_build)


## Behind the title a bot plays, somewhere the player has already been.
func _walk_on() -> void:
	_seed += 1
	var wave: int = [3, 4, 7, 8, 12, 13, 17, 18][_seed % 8]
	while wave > maxi(App.profile.best, 4):
		wave -= 1
	if Content.BOSS_WAVES.has(wave):
		wave -= 1
	var run := Run.start({seed = _seed, captain = App.profile.captain, unlocked = Run._tier_ids(0)})
	run.wave = wave
	run.room = 25 + Content.zone(wave) * 10
	run.people = run.room - 6
	for id: String in ["weights", "fireworks", "hats", "bandage"].slice(0, 2 + Content.zone(wave)):
		Belts.put(run.belt, 6, id, 1 + Content.zone(wave))
	Belts.push(run.theirs, 3, "hats" if _seed % 2 else "party", 2)
	_battle = Battle.new(run.setup())
	_bot = Bot.new("both", 0.9, _seed)
	main.stage.set_zone(Content.ZONES[Content.zone(wave)].id)
	main.view.show_battle(_battle)


func _physics_process(dt: float) -> void:
	if _battle.done:
		return
	_battle.move = _bot.walk(_battle, dt)
	if _bot.wants_chaos(_battle):
		_battle.start_chaos()
	_battle.step(dt)


func _process(dt: float) -> void:
	_t += dt
	main.view.tick(dt)
	_battle.events.clear()
	if _battle.done and not main._busy:
		_walk_on()
	queue_redraw()


func _build() -> void:
	for c in get_children():
		c.queue_free()
	var p := App.profile
	var c := Kit.column(10, BoxContainer.ALIGNMENT_END)
	var fresh := p.runs == 0 and App.run == null
	if App.run:
		var b := Btn.make("Continue: wave %d" % App.run.wave, "blue", 27.0, func() -> void:
			if App.run.phase == "wave":
				main.wave()
			else:
				main.depot())
		b.glyph = "play"
		c.add_child(b)
	var start := Btn.make("Play" if fresh else "New run", "blue" if App.run == null else "paper", 29.0 if App.run == null else 21.0, _new_run)
	if App.run == null:
		start.glyph = "play"
	c.add_child(start)
	if not fresh:
		var row := Kit.row(10)
		var album := Btn.make("Stamps", "paper", 19.0, func() -> void: main.open_sheet(AlbumSheet.new(main)))
		album.glyph = "stamp"
		album.badge = p.picks
		var book := Btn.make("Catalogue", "paper", 19.0, func() -> void: main.open_sheet(CatalogueSheet.new()))
		book.glyph = "book"
		for b: Btn in [album, book]:
			b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			row.add_child(b)
		c.add_child(row)
	var w := minf(size.x - 40.0, 340.0)
	c.custom_minimum_size.x = w
	add_child(c)
	c.reset_size()
	var bottom := size.y - maxf(App.insets.w, 14.0) - 18.0
	if size.x > size.y:
		c.position = Vector2(size.x - w - 40.0, bottom - c.get_combined_minimum_size().y)
	else:
		c.position = Vector2((size.x - w) * 0.5, bottom - c.get_combined_minimum_size().y)
	var gear := Btn.sign_("gear", func() -> void: main.open_sheet(SettingsSheet.new(main)), 46.0)
	gear.position = Vector2(size.x - 14 - 46, maxf(App.insets.y, 10.0) + 4)
	add_child(gear)


func _new_run() -> void:
	if App.run:
		var s := Sheet.new(320.0)
		s.body.add_child(Kit.words("Start over?", Kit.HEAD, 28, Paint.INK, HORIZONTAL_ALIGNMENT_CENTER))
		s.body.add_child(Kit.words("Your run at wave %d ends here. Its holes go on your loyalty card." % App.run.wave, Kit.BOLD, 16, Paint.INK, HORIZONTAL_ALIGNMENT_CENTER))
		var row := Kit.row(8)
		for b: Btn in [Btn.make("Keep it", "paper", 21.0, main.close_sheet), Btn.make("End it", "red", 21.0, func() -> void:
				main.close_sheet()
				main.give_up())]:
			b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			row.add_child(b)
		s.body.add_child(row)
		main.open_sheet(s)
		return
	if App.profile.runs == 0:
		main.start_run(Run.start({seed = randi() % 2000000000, captain = "pip", unlocked = App.profile.parcels(), guided = true}))
		return
	main.change(func() -> Control: return EnvelopeScreen.new(main))


func _draw() -> void:
	# The name, as on the side of a parcel.
	var wide := size.x > size.y
	var w := minf(size.x - 44.0, 350.0)
	var at := Vector2(size.x * 0.5, maxf(App.insets.y, 10.0) + 150.0)
	if wide:
		at = Vector2(maxf(size.x * 0.27, 230.0), size.y * 0.30)
	var tilt := -0.045 + sin(_t * 0.8) * 0.006
	draw_set_transform(at, tilt)
	var r := Rect2(-w * 0.5, -82, w, 164)
	Kit.slab(self, r, Paint.KRAFT, Kit.KRAFT, 12.0, 4.0, 8.0)
	var s := 74.0 * w / 350.0
	Kit.write(self, "TOTAL", Kit.STENCIL, s / Kit.text_scale, Vector2(0, -s * 0.44), Paint.INK)
	Kit.write(self, "CHAOS", Kit.STENCIL, s * 1.18 / Kit.text_scale, Vector2(0, s * 0.46), Paint.RED_DARK)
	Kit.tape(self, Rect2(-w * 0.5 - 14, -96, 84, 27))
	draw_set_transform(at + Vector2(w * 0.5 - 18, 70).rotated(tilt), tilt - 0.7)
	Kit.tape(self, Rect2(-42, -14, 84, 27))
	draw_set_transform(Vector2.ZERO)
