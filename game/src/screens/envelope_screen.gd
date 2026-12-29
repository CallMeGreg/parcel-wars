class_name EnvelopeScreen
extends Control
## A run is a letter to wave 20: who sends it, which stamps are on it, and what the other side has got hold of.

var main: Main


func _init(main_: Main) -> void:
	main = main_
	set_anchors_preset(Control.PRESET_FULL_RECT)


func _ready() -> void:
	rebuild()
	resized.connect(rebuild)


func rebuild() -> void:
	for c in get_children():
		c.queue_free()
	var p := App.profile
	var info: Dictionary = Content.CAPTAINS[p.captain]
	var open := p.captains().has(p.captain)

	var head := Kit.row(8)
	head.add_child(Btn.sign_("back", main.title, 42.0))
	head.add_child(Kit.label("NEW RUN", Kit.STENCIL, 31.0 / Kit.text_scale))
	head.add_child(Kit.space())

	var envelope := Letter.new()
	envelope.main = main
	envelope.owner_ = self

	var who := DepotScreen.Card.new(Paint.PAPER)
	var c := Kit.column(5)
	if open:
		var trait_ := Kit.row(9)
		trait_.add_child(Tile.make(info.parcel, info.get("copies", 1), "you", 46.0, func(t: Tile) -> void: main.open_sheet(ParcelCard.new(info.parcel, t.lv))))
		var words := Kit.column(0, BoxContainer.ALIGNMENT_CENTER)
		words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		words.add_child(Kit.words("Brings %s. %s" % [Content.PARCELS[info.parcel].name, info.trait_text], Kit.BOLD, 16))
		trait_.add_child(words)
		c.add_child(trait_)
		c.add_child(Kit.words("%s: %s" % [info.move, info.move_text], Kit.BOLD, 16, Paint.RED_DARK))
	else:
		c.add_child(Kit.words("To unlock: %s." % info.need_text, Kit.BOLD, 17))
	who.add_child(Kit.pad(c, 14, 9, 14, 12))

	# A wide screen has the envelope on the left and everything else beside it.
	var wide := size.x > size.y
	var side := Kit.column(12)
	side.add_child(who)
	if p.against != "":
		var card := DepotScreen.Card.new(Paint.PAPER, Paint.RED)
		card.strip_h = 30.0
		var cc := Kit.column(6)
		cc.add_child(Kit.label("THEY GOT THE OTHER ONE", Kit.HEAD, 17, Color.WHITE))
		var row := Kit.row(12)
		row.add_child(StampTile.make(p.against, 1, 46.0))
		var w := Kit.words("%s: %s" % [Content.STAMPS[p.against].name, Content.STAMPS[p.against].them_text], Kit.BOLD, 16)
		w.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(w)
		cc.add_child(row)
		card.add_child(Kit.pad(cc, 12, 5, 12, 10))
		side.add_child(card)
	if p.chaos_open > 0:
		side.add_child(_chaos(p))
	side.add_child(Kit.space())
	var go := Btn.make("Send it", "blue", 29.0, _send)
	go.sound = "stamp"
	go.disabled = not open
	side.add_child(go)

	var root := Kit.column(12)
	root.add_child(head)
	side.size_flags_vertical = Control.SIZE_EXPAND_FILL
	if wide:
		var both := Kit.row(18)
		both.size_flags_vertical = Control.SIZE_EXPAND_FILL
		for c_: Control in [envelope, side]:
			c_.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			both.add_child(c_)
		envelope.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
		root.add_child(both)
	else:
		root.add_child(envelope)
		root.add_child(side)

	var i := App.insets
	var most := 940.0 if wide else 480.0
	var gap := maxi(14, roundi((size.x - most) * 0.5))
	var m := Kit.pad(Fit.of(root), gap, roundi(maxf(i.y, 10.0)) + 4, gap, roundi(maxf(i.w, 12.0)) + 6)
	m.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(m)


func _chaos(p: Profile) -> Control:
	var row := Kit.row(8)
	var less := Btn.sign_("back", func() -> void:
		p.chaos = maxi(p.chaos - 1, 0)
		App.save_profile()
		rebuild(), 40.0)
	less.disabled = p.chaos <= 0
	var more := Btn.sign_("plus", func() -> void:
		p.chaos = mini(p.chaos + 1, p.chaos_open)
		App.save_profile()
		rebuild(), 40.0)
	more.disabled = p.chaos >= p.chaos_open
	var c := Kit.column(0, BoxContainer.ALIGNMENT_CENTER)
	c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	c.add_child(Kit.label("Chaos level %d" % p.chaos, Kit.HEAD, 21, Paint.RED_DARK if p.chaos else Paint.INK, HORIZONTAL_ALIGNMENT_CENTER))
	c.add_child(Kit.words(Content.CHAOS[p.chaos - 1] if p.chaos > 0 else "The usual amount.", Kit.BOLD, 14, Paint.INK, HORIZONTAL_ALIGNMENT_CENTER))
	row.add_child(less)
	row.add_child(c)
	row.add_child(more)
	return row


func turn(step: int) -> void:
	var ids: Array = Content.CAPTAINS.keys()
	App.profile.captain = ids[posmod(ids.find(App.profile.captain) + step, ids.size())]
	App.play("paper")
	rebuild()


func _send() -> void:
	var p := App.profile
	App.save_profile()
	main.start_run(Run.start({seed = randi() % 2000000000, captain = p.captain, unlocked = p.parcels(), stamps = p.on_envelope(), against = p.against,
		chaos = mini(p.chaos, p.chaos_open)}))


func _draw() -> void:
	draw_texture_rect(Kit.KRAFT, Rect2(Vector2.ZERO, size), true)
	draw_set_transform(Vector2(size.x * 0.5, size.y * 0.72), -0.35)
	Kit.write(self, "FRAGILE", Kit.STENCIL, 104.0 / Kit.text_scale, Vector2.ZERO, Color(Paint.KRAFT_DARK, 0.20))
	draw_set_transform(Vector2.ZERO)


## The envelope itself: sender on the left, stamps top right, address in the middle.
class Letter:
	extends Control

	var main: Main
	var owner_: EnvelopeScreen

	func _init() -> void:
		custom_minimum_size = Vector2(320, 268)
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _ready() -> void:
		var p := App.profile
		var row := GridContainer.new()
		var n := p.stamp_places()
		var w := 50.0 if n <= 3 else 41.0
		row.columns = 3
		for side: String in ["h_separation", "v_separation"]:
			row.add_theme_constant_override(side, 7)
		var on := p.on_envelope().keys()
		for i in n:
			var s := StampTile.make(on[i] if i < on.size() else "", p.stamps.get(on[i], 0) if i < on.size() else 0, w, func(_t: StampTile) -> void: main.open_sheet(AlbumSheet.new(main)))
			row.add_child(s)
		add_child(row)
		row.reset_size()
		resized.connect(func() -> void: row.position = Vector2(size.x - row.size.x - 14, 14))
		row.position = Vector2(size.x - row.size.x - 14, 14)
		var left := Btn.sign_("back", owner_.turn.bind(-1), 38.0, "kraft")
		var right := Btn.sign_("play", owner_.turn.bind(1), 38.0, "kraft")
		left.position = Vector2(9, 88)
		right.position = Vector2(138, 88)
		add_child(left)
		add_child(right)

	func _draw() -> void:
		var p := App.profile
		var info: Dictionary = Content.CAPTAINS[p.captain]
		var open := p.captains().has(p.captain)
		var r := Rect2(0, 0, size.x, size.y - 8)
		Kit.slab(self, r, Paint.PAPER, Kit.PAPER, 8.0, 3.5, 6.0)
		# The airmail edge in both colours.
		var x := 10.0
		var k := 0
		while x < size.x - 24.0:
			var c := Paint.BLUE if k % 2 == 0 else Paint.RED
			draw_colored_polygon(PackedVector2Array([Vector2(x + 6, r.end.y - 11), Vector2(x + 20, r.end.y - 11), Vector2(x + 14, r.end.y - 4), Vector2(x, r.end.y - 4)]), c)
			x += 25.0
			k += 1
		Kit.write(self, "FROM", Kit.MONO, 12.0 / Kit.text_scale, Vector2(20, 26), Color(Paint.INK, 0.6), HORIZONTAL_ALIGNMENT_LEFT)
		var face := Rect2(36, 40, 112, 112)
		draw_texture_rect(Kit.icon("captain_" + p.captain), face, false, Color.WHITE if open else Color(0.1, 0.12, 0.25, 0.75))
		Kit.write(self, info.name if open else "???", Kit.HEAD, 31.0 / Kit.text_scale, Vector2(92, 176), Paint.INK)
		Kit.write(self, info.title if open else "", Kit.SUB, 16.0 / Kit.text_scale, Vector2(92, 202), Color(Paint.INK, 0.6))
		var ax := 186.0
		Kit.write(self, "TO", Kit.MONO, 12.0 / Kit.text_scale, Vector2(ax, 134), Color(Paint.INK, 0.6), HORIZONTAL_ALIGNMENT_LEFT)
		Kit.write(self, "Wave 20", Kit.HEAD, 31.0 / Kit.text_scale, Vector2(ax, 158), Paint.INK, HORIZONTAL_ALIGNMENT_LEFT)
		Kit.write(self, "The far end of the road", Kit.SUB, 16.0 / Kit.text_scale, Vector2(ax, 183), Color(Paint.INK, 0.75), HORIZONTAL_ALIGNMENT_LEFT)
		for y: float in [195.0]:
			draw_line(Vector2(ax, y), Vector2(size.x - 24, y), Color(Paint.INK, 0.18), 1.5)
		Kit.barcode(self, Rect2(ax, 206, size.x - ax - 24, 22), hash(p.captain), Color(Paint.INK, 0.8))
