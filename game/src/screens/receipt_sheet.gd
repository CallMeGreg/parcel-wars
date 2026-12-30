class_name ReceiptSheet
extends Control
## The delivery receipt after a wave: who signed for what. It prints line by line; a tap finishes it, another puts it away, and it says so.

signal closed

var run: Run
var _lines: Array[Control] = []
var _paper := PanelContainer.new()
var _printed := 0
var _t := 0.0
var _done := false


func _init(run_: Run) -> void:
	run = run_
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP


func _ready() -> void:
	var dim := ColorRect.new()
	dim.color = Color(0.07, 0.06, 0.14, 0.62)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(dim)
	var r := run.receipt
	var c := Kit.column(7)
	_paper.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	_paper.mouse_filter = Control.MOUSE_FILTER_IGNORE
	# A wide screen is not high: there the goods and the money stand side by side.
	var room := get_viewport_rect().size
	var wide := room.x > room.y
	_paper.custom_minimum_size.x = 620 if wide else 316
	_paper.add_child(Kit.pad(c, 20, 22, 20, 58))
	_paper.draw.connect(_draw_paper)
	var center := CenterContainer.new()
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	center.add_child(_paper)
	var frame := Kit.pad(Fit.of(center), 12, roundi(maxf(App.insets.y, 10.0)) + 4, 12, roundi(maxf(App.insets.w, 10.0)) + 4)
	frame.set_anchors_preset(Control.PRESET_FULL_RECT)
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(frame)

	_add(c, Kit.label("PARCEL WARS", Kit.STENCIL, 26, Paint.INK, HORIZONTAL_ALIGNMENT_CENTER))
	_add(c, Kit.label("WAVE %d  %s" % [r.wave, String(r.get("name", "")).to_upper()], Kit.MONO, 13, Color(Paint.INK, 0.75), HORIZONTAL_ALIGNMENT_CENTER))
	_add(c, _rule())
	var goods := c
	var money := c
	if wide:
		var both := Kit.row(26)
		goods = Kit.column(7)
		money = Kit.column(7)
		for side: Control in [goods, money]:
			side.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			both.add_child(side)
		c.add_child(both)
	_goods(goods, "YOU SIGNED FOR", r.signed, "you")
	_goods(goods, "FORWARDED TO THE ENEMY", r.delivered, "them")
	_goods(goods, "DENIED", r.denied, "")
	var fell: Array = r.fell.map(func(p: Dictionary) -> String: return p.id)
	_goods(goods, "THE ENEMY LOST", fell, "")
	for n: Dictionary in r.news:
		match n.what:
			"stolen":
				_add(goods, _line("Stolen: %s" % Content.PARCELS[n.id].name, "", Paint.RED_DARK))
			"burst":
				_add(goods, _line("%s went off" % ("Your Ticking Parcel" if n.side == "you" else "Enemy Ticking Parcel"), "-%d" % n.ids.size(), Paint.RED_DARK if n.side == "you" else Paint.BLUE_DARK))
			"chain":
				_add(goods, _line("The enemy has the Chain Letter" if n.side == "them" else "The Chain Letter is yours now", "", Paint.INK))
	if r.signed.is_empty() and r.delivered.is_empty() and r.denied.is_empty():
		_add(goods, _line("No deliveries", "", Color(Paint.INK, 0.6)))
	if not wide:
		_add(money, _rule())
	_add(money, _line("Wage", "+%d" % r.wage))
	if r.purse > 0:
		_add(money, _line("From the road", "+%d" % r.purse))
	if r.tips > 0:
		_add(money, _line("Tips", "+%d" % r.tips))
	_add(money, _line("Friendlies", "%d/%d" % [run.people, run.limit()]))
	if r.get("place", false):
		_add(money, _rule())
		_add(money, _line("New upgrade slot", "+1", Paint.BLUE_DARK))
		_add(money, _line("Room for more people", "+10", Paint.BLUE_DARK))
		_add(money, _line("New recruits", "+%d" % r.get("fresh", 0), Paint.BLUE_DARK))
	for l in _lines:
		l.modulate.a = 0.0
	_paper.position.y = -60
	App.play("paper")


func _add(c: Control, line: Control) -> void:
	c.add_child(line)
	_lines.append(line)


func _rule() -> Control:
	var l := Control.new()
	l.custom_minimum_size.y = 8
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.draw.connect(func() -> void: l.draw_dashed_line(Vector2(0, 4), Vector2(l.size.x, 4), Color(Paint.INK, 0.5), 2.0, 5.0))
	return l


func _line(left: String, right: String, color := Paint.INK) -> Control:
	var row := Kit.row()
	var a := Kit.label(left, Kit.MONO, 14, color)
	a.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(a)
	if right != "":
		row.add_child(Kit.label(right, Kit.MONO, 15, color))
	return row


func _goods(c: Control, title: String, ids: Array, side: String) -> void:
	if ids.is_empty():
		return
	var color := Kit.side_color(side).darkened(0.2) if side != "" else Color(Paint.INK, 0.65)
	var row := Kit.row(6)
	var words := Kit.column(0, BoxContainer.ALIGNMENT_CENTER)
	words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	words.add_child(Kit.label(title, Kit.MONO, 12, color))
	words.add_child(Kit.words(", ".join(ids.map(func(id: String) -> String: return Content.PARCELS[id].name)), Kit.HEAD, 19))
	row.add_child(words)
	for id: String in ids.slice(0, 3):
		row.add_child(Tile.make(id, Content.ZONES[Content.zone(run.receipt.wave)].stack, side, 42.0))
	_add(c, row)


func _draw_paper() -> void:
	var s := _paper.size
	var teeth := PackedVector2Array([Vector2(0, 0), Vector2(s.x, 0)])
	var n := 18
	for k in n * 2 + 1:
		teeth.append(Vector2(s.x - s.x * k / (n * 2.0), s.y - (9.0 if k % 2 == 1 else 0.0)))
	var under := PackedVector2Array()
	for p in teeth:
		under.append(p + Vector2(0, 7))
	_paper.draw_colored_polygon(under, Color(Paint.INK, 0.45))
	_paper.draw_colored_polygon(teeth, Paint.PAPER)
	_paper.draw_texture_rect(Kit.PAPER, Rect2(0, 0, s.x, s.y - 9), true)
	Kit.barcode(_paper, Rect2(s.x * 0.5 - 70, s.y - 54, 140, 14), hash(run.seed_ + run.wave), Color(Paint.INK, 0.8))
	if _done:
		Kit.tap_hint(_paper, Vector2(s.x * 0.5, s.y - 25), _t)


func _process(dt: float) -> void:
	_t += dt
	while not _done and _printed < _lines.size() and _t > 0.10 + _printed * 0.11:
		var l := _lines[_printed]
		_printed += 1
		var tw := l.create_tween()
		tw.tween_property(l, "modulate:a", 1.0, 0.08)
		App.play("stamp" if l is HBoxContainer and l.get_child_count() > 2 else "count", 1.0 + _printed * 0.02)
		if _printed >= _lines.size():
			_done = true
	if _done:
		_paper.queue_redraw()


func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
		accept_event()
		_tap()


func _unhandled_input(e: InputEvent) -> void:
	if e.is_action_pressed("ui_accept") or e.is_action_pressed("pause"):
		get_viewport().set_input_as_handled()
		_tap()


func _tap() -> void:
	if not _done:
		_done = true
		_printed = _lines.size()
		for l in _lines:
			l.modulate.a = 1.0
		return
	App.play("paper")
	closed.emit()
	queue_free()
