class_name CatalogueSheet
extends Sheet
## All parcels met so far. Within a run, those of the run come first.

var _run_ids: Array


func _init(run_ids: Array = []) -> void:
	super(356.0, true, 8)
	_run_ids = run_ids


func _ready() -> void:
	super()
	var head := Kit.row()
	head.add_child(Kit.label("Catalogue", Kit.HEAD, 30))
	head.add_child(Kit.space())
	head.add_child(Btn.sign_("close", close, 40.0))
	body.add_child(head)
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	scroll.custom_minimum_size.y = minf(get_viewport_rect().size.y - 230.0, 620.0)
	var list := Kit.column(10)
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(list)
	body.add_child(scroll)
	var open := App.profile.parcels()
	if not _run_ids.is_empty():
		list.add_child(Kit.label("IN THIS RUN", Kit.HEAD, 17, Color(Paint.INK, 0.6)))
		list.add_child(_grid(_run_ids))
		var rest := open.filter(func(id: String) -> bool: return not _run_ids.has(id))
		if not rest.is_empty():
			list.add_child(Kit.label("THE OTHERS", Kit.HEAD, 17, Color(Paint.INK, 0.6)))
			list.add_child(_grid(rest))
	else:
		list.add_child(_grid(open))
	for u: Dictionary in Content.UNLOCKS:
		if App.profile.reached(u.need):
			continue
		var row := Kit.row(8)
		var n := Content.PARCELS.keys().filter(func(id: String) -> bool: return Content.PARCELS[id].tier == u.tier).size()
		row.add_child(_lock())
		row.add_child(Kit.label("%d more: %s" % [n, u.text], Kit.BOLD, 16, Color(Paint.INK, 0.62)))
		list.add_child(row)


func _lock() -> Control:
	var c := Control.new()
	c.custom_minimum_size = Vector2(26, 26)
	c.draw.connect(func() -> void: Glyph.draw(c, "lock", Vector2(13, 12), 24, Color(Paint.INK, 0.5)))
	return c


func _grid(ids: Array) -> Control:
	var g := GridContainer.new()
	g.columns = 4
	g.add_theme_constant_override("h_separation", 8)
	g.add_theme_constant_override("v_separation", 8)
	g.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for id: String in ids:
		var c := Kit.column(0)
		c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var t := Tile.make(id, 1, "", 60.0, func(_t: Tile) -> void: _open(id))
		t.mouse_filter = Control.MOUSE_FILTER_PASS
		c.add_child(t)
		var l := Kit.words(Content.PARCELS[id].name, Kit.SUB, 14, Paint.INK, HORIZONTAL_ALIGNMENT_CENTER)
		c.add_child(l)
		g.add_child(c)
	return g


func _open(id: String) -> void:
	var card := ParcelCard.new(id, 1)
	add_child(card)
