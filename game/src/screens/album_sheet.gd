class_name AlbumSheet
extends Sheet
## The stamp collection, and what goes on the next envelope.

var main: Main


func _init(main_: Main) -> void:
	super(356.0, true, 8)
	main = main_


func _ready() -> void:
	super()
	_build()


func _build() -> void:
	for c in body.get_children():
		c.queue_free()
	var p := App.profile
	var head := Kit.row()
	head.add_child(Kit.label("Stamps", Kit.HEAD, 30))
	head.add_child(Kit.space())
	head.add_child(Btn.sign_("close", close, 40.0))
	body.add_child(head)
	if p.picks > 0:
		body.add_child(Btn.make("Pick your new stamp" if p.picks == 1 else "Pick %d new stamps" % p.picks, "blue", 21.0, func() -> void:
			main.close_sheet()
			main.change(func() -> Control: return EndScreen.new(main, true))))
	body.add_child(Kit.words("On your envelope: %d of %d" % [p.envelope.size(), p.stamp_places()], Kit.BOLD, 16))
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	scroll.custom_minimum_size.y = minf(get_viewport_rect().size.y - 270.0, 590.0)
	var g := GridContainer.new()
	g.columns = 4
	g.add_theme_constant_override("h_separation", 12)
	g.add_theme_constant_override("v_separation", 10)
	var ids: Array = Content.STAMPS.keys()
	ids.sort_custom(func(a: String, b: String) -> bool: return int(p.stamps.get(a, 0)) > int(p.stamps.get(b, 0)))
	for id: String in ids:
		var c := Kit.column(2)
		var t := StampTile.make(id, p.stamps.get(id, 0), 67.0, _open)
		t.mouse_filter = Control.MOUSE_FILTER_PASS
		t.chosen = p.envelope.has(id)
		c.add_child(t)
		var l := Kit.words(Content.STAMPS[id].name if p.stamps.has(id) else "", Kit.SUB, 13, Paint.INK, HORIZONTAL_ALIGNMENT_CENTER)
		l.custom_minimum_size.x = 67
		c.add_child(l)
		g.add_child(c)
	scroll.add_child(Kit.pad(g, 6, 8, 6, 8))
	body.add_child(scroll)


func _open(t: StampTile) -> void:
	var p := App.profile
	if t.lv <= 0:
		var s := Sheet.new(300.0)
		s.body.add_child(Kit.words("Not in your album yet", Kit.HEAD, 24, Paint.INK, HORIZONTAL_ALIGNMENT_CENTER))
		s.body.add_child(Kit.words("%d holes in your loyalty card are worth a stamp." % Profile.HOLES, Kit.BOLD, 16, Paint.INK, HORIZONTAL_ALIGNMENT_CENTER))
		add_child(s)
		return
	var on := p.envelope.has(t.id)
	var s := Sheet.new(320.0)
	var row := Kit.row(14)
	row.add_child(StampTile.make(t.id, t.lv, 84.0))
	var c := Kit.column(2, BoxContainer.ALIGNMENT_CENTER)
	c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	c.add_child(Kit.words(Content.STAMPS[t.id].name, Kit.HEAD, 26))
	c.add_child(Kit.words(Content.stamp_text(t.id, t.lv), Kit.BOLD, 17))
	row.add_child(c)
	s.body.add_child(row)
	var full := p.envelope.size() >= p.stamp_places()
	var b := Btn.make("Take it off" if on else ("Envelope is full" if full else "Put it on"), "paper" if on else "blue", 22.0, func() -> void:
		if on:
			p.envelope.erase(t.id)
		else:
			p.envelope.append(t.id)
		App.save_profile()
		App.play("stamp")
		s.queue_free()
		_build())
	b.disabled = not on and full
	s.body.add_child(b)
	add_child(s)


func close() -> void:
	super()
	if main.screen is EnvelopeScreen:
		(main.screen as EnvelopeScreen).rebuild()
