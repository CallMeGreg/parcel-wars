class_name EndScreen
extends Control
## The end of a run, page by page: how far it went, the loyalty card, the new stamps, what is new. Then again.

var main: Main
var only_picks := false
var _news := {}
var _queue: Array[Callable] = []  ## news that has not been shown yet; each makes its box
var _page := 0
var _root := Kit.column(12)
var _frame: MarginContainer
var _parts := {}  ## what the result is made of, while it is the page: verdict, card, loyal, go
var _won := false
var _stamp_t := -1.0


func _init(main_: Main, only_picks_ := false) -> void:
	main = main_
	only_picks = only_picks_
	set_anchors_preset(Control.PRESET_FULL_RECT)


func _ready() -> void:
	var i := App.insets
	_frame = Kit.pad(Fit.of(_root), 16, roundi(maxf(i.y, 10.0)) + 12, 16, roundi(maxf(i.w, 12.0)) + 8)
	_frame.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_frame)
	resized.connect(_lay_out)
	if only_picks:
		_picks()
		return
	_won = App.run.phase == "won"
	_news = App.profile.close(App.run)
	App.run.booked = true
	App.save_profile()
	Store.erase("run")
	Sfx.music("victory" if _won else "title")
	_result()


func _clear() -> void:
	_parts = {}
	for c in _root.get_children():
		c.queue_free()
	_lay_out()


## Keeps the page in the middle, also when the screen is turned. A win has more to show than fits under each other on a wide screen, so
## there the card stands beside the rest.
func _lay_out() -> void:
	var wide := _won and not _parts.is_empty() and size.x > size.y
	var gap := maxi(16, roundi((size.x - (860.0 if wide else 440.0)) * 0.5))
	_frame.add_theme_constant_override("margin_left", gap)
	_frame.add_theme_constant_override("margin_right", gap)
	if _parts.is_empty():
		return
	for part: Control in _parts.values():
		if part.get_parent():
			part.get_parent().remove_child(part)
	for c in _root.get_children():
		c.queue_free()
	if not wide:
		for part: Control in [Kit.space(true), _parts.verdict, _parts.card, Kit.space(true), _parts.loyal, Kit.space(true), _parts.go]:
			_root.add_child(part)
		return
	var both := Kit.row(24)
	both.size_flags_vertical = Control.SIZE_EXPAND_FILL
	for side: Array in [[_parts.card], [_parts.verdict, _parts.loyal, _parts.go]]:
		var c := Kit.column(18, BoxContainer.ALIGNMENT_CENTER)
		c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		for part: Control in side:
			c.add_child(part)
		both.add_child(c)
	_root.add_child(both)


func _draw() -> void:
	draw_texture_rect(Kit.KRAFT, Rect2(Vector2.ZERO, size), true)
	Kit.tape(self, Rect2(size.x * 0.5 - 30, -30, 60, size.y + 60), Color(1, 1, 1, 0.35))


# --- how far -----------------------------------------------------------------------------------------------------------------------------

func _result() -> void:
	var run := App.run
	var verdict := Verdict.new("DELIVERED" if _won else "WASTED", Paint.BLUE_DARK if _won else Paint.RED_DARK)
	var card := DepotScreen.Card.new(Paint.PAPER)
	var head := Kit.column(2 if _won else 6)
	head.add_child(Kit.label(("Wave %d Cleared" if _won else "Wave %d") % run.wave, Kit.HEAD, 34, Paint.INK, HORIZONTAL_ALIGNMENT_CENTER))
	head.add_child(Kit.label("Your best yet" if _news.best else ("Best: wave %d" % App.profile.best if App.profile.wins == 0 else "%d of %d runs delivered" % [App.profile.wins, App.profile.runs]),
			Kit.BOLD, 17, Paint.RED_DARK if _news.best else Color(Paint.INK, 0.65), HORIZONTAL_ALIGNMENT_CENTER))
	var c := Kit.column(10 if _won else 6)
	c.add_child(head)
	if _won:
		c.add_child(_who(run))
	var g := GridContainer.new()
	g.columns = 2
	g.add_theme_constant_override("h_separation", 18)
	g.add_theme_constant_override("v_separation", 2)
	for pair: Array in [["Enemies killed", run.tally.kills], ["Friendlies lost", run.tally.lost], ["Parcels earned", run.tally.signed], ["Parcels lost", run.tally.delivered]]:
		var row := Kit.row(6)
		row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var l := Kit.label(pair[0], Kit.BOLD, 15, Color(Paint.INK, 0.7))
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(l)
		row.add_child(Kit.label(str(pair[1]), Kit.HEAD, 20))
		g.add_child(row)
	c.add_child(g)
	var belts := Kit.row(4, BoxContainer.ALIGNMENT_CENTER)
	for p: Dictionary in run.counted("you"):
		var t := Tile.make(p.id, p.lv, "you", 38.0)
		t.tell(p)
		belts.add_child(t)
	c.add_child(belts)
	card.add_child(Kit.pad(c, 16, 12, 16, 14))
	var loyal := Loyalty.new(_news.had, _news.punched)
	_parts = {verdict = verdict, card = card, loyal = loyal, go = Btn.make("Continue", "blue", 26.0, _next)}
	_lay_out()
	await get_tree().create_timer(0.35).timeout
	if is_instance_valid(verdict):
		verdict.slam()
	await get_tree().create_timer(0.7).timeout
	if is_instance_valid(loyal):
		loyal.punch()


## Whose run it was, and the stamps that were on its envelope.
func _who(run: Run) -> Control:
	var row := Kit.row(18, BoxContainer.ALIGNMENT_CENTER)
	var captain := Kit.column(-2, BoxContainer.ALIGNMENT_CENTER)
	captain.add_child(_portrait(run.captain, 112.0))
	captain.add_child(Kit.label(Content.CAPTAINS[run.captain].name, Kit.HEAD, 25, Paint.INK, HORIZONTAL_ALIGNMENT_CENTER))
	row.add_child(captain)
	var ids := run.stamps.keys()
	if ids.is_empty():
		return row
	# Up to three are large, in one line. More of them share two.
	var few := ids.size() <= 3
	var in_line := 3 if few else ceili(ids.size() * 0.5)
	var stamps := Kit.column(8, BoxContainer.ALIGNMENT_CENTER)
	for from in range(0, ids.size(), in_line):
		var line := Kit.row(8, BoxContainer.ALIGNMENT_CENTER)
		for id: String in ids.slice(from, from + in_line):
			line.add_child(StampTile.make(id, run.stamps[id], 58.0 if few else 48.0))
		stamps.add_child(line)
	row.add_child(stamps)
	return row


func _portrait(id: String, s: float) -> TextureRect:
	var pic := TextureRect.new()
	pic.texture = Kit.icon("captain_" + id)
	pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	pic.custom_minimum_size = Vector2(s, s)
	return pic


func _next() -> void:
	if App.profile.picks > 0:
		_picks()
	elif not only_picks and (not _news.captains.is_empty() or _news.tier > 0 or _news.places > 0 or _news.chaos > 0) and _page == 0:
		_page = 1
		_show_news()
	else:
		main.title()


# --- a stamp to keep ---------------------------------------------------------------------------------------------------------------------

func _picks() -> void:
	_clear()
	var p := App.profile
	var two := p.offer()
	if two.is_empty():
		p.picks = 0
		_next()
		return
	_root.add_child(Kit.space(true))
	_root.add_child(Kit.words("Keep one", Kit.STENCIL, 42, Paint.INK, HORIZONTAL_ALIGNMENT_CENTER))
	var row := Kit.row(12, BoxContainer.ALIGNMENT_CENTER)
	for id: String in two:
		var card := DepotScreen.Card.new(Paint.PAPER)
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var c := Kit.column(7)
		var lv := int(p.stamps.get(id, 0)) + 1
		var hold := CenterContainer.new()
		hold.add_child(StampTile.make(id, lv, 96.0))
		c.add_child(hold)
		c.add_child(Kit.words(Content.STAMPS[id].name, Kit.HEAD, 23, Paint.INK, HORIZONTAL_ALIGNMENT_CENTER))
		var you := Kit.words(p.stamp_text(id, lv), Kit.BOLD, 15, Paint.BLUE_DARK, HORIZONTAL_ALIGNMENT_CENTER)
		you.custom_minimum_size.y = 62
		c.add_child(you)
		var b := Btn.make("Keep", "blue", 23.0, func() -> void:
			p.take(id)
			App.save_profile()
			App.play("stamp")
			App.play("reward")
			App.buzz("heavy")
			_next())
		c.add_child(b)
		card.add_child(Kit.pad(c, 10, 14, 10, 12))
		row.add_child(card)
	_root.add_child(row)
	_root.add_child(Kit.space(true))
	App.play("paper")


# --- what is new ---------------------------------------------------------------------------------------------------------------------------

## A first win can bring a lot at once, so it comes in pages: never more than can be read at a glance.
func _show_news() -> void:
	_queue.clear()
	for id: String in _news.captains:
		_queue.append(_new_captain.bind(id))
	if _news.tier > 0:
		_queue.append(_new_parcels)
	if _news.places > 0:
		_queue.append(func() -> Control: return Kit.words("Room for one more stamp on your envelope", Kit.HEAD, 21, Paint.INK, HORIZONTAL_ALIGNMENT_CENTER))
	if _news.chaos > 0:
		_queue.append(func() -> Control: return Kit.words("Chaos level %d: %s" % [_news.chaos, Content.CHAOS[_news.chaos - 1]], Kit.HEAD, 21, Paint.RED_DARK,
				HORIZONTAL_ALIGNMENT_CENTER))
	_news_page()


func _news_page() -> void:
	_clear()
	_root.add_child(Kit.space(true))
	_root.add_child(Kit.words("NEW", Kit.STENCIL, 46, Paint.INK, HORIZONTAL_ALIGNMENT_CENTER))
	for i in mini(3 if size.x > size.y else 4, _queue.size()):
		_root.add_child(_boxed((_queue.pop_front() as Callable).call()))
	_root.add_child(Kit.space(true))
	_root.add_child(Btn.make("Continue", "blue", 26.0, main.title if _queue.is_empty() else _news_page))
	App.play("unlock")


func _new_captain(id: String) -> Control:
	var info: Dictionary = Content.CAPTAINS[id]
	var row := Kit.row(12)
	row.add_child(_portrait(id, 76.0))
	var c := Kit.column(0, BoxContainer.ALIGNMENT_CENTER)
	c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	c.add_child(Kit.words("%s joins you" % info.name, Kit.HEAD, 24))
	c.add_child(Kit.words(info.trait_text, Kit.BOLD, 15))
	row.add_child(c)
	return row


func _new_parcels() -> Control:
	var ids := Content.PARCELS.keys().filter(func(id: String) -> bool: return Content.PARCELS[id].tier == _news.tier)
	var c := Kit.column(6)
	c.add_child(Kit.words("In the catalogue", Kit.HEAD, 24, Paint.INK, HORIZONTAL_ALIGNMENT_CENTER))
	var row := Kit.row(8, BoxContainer.ALIGNMENT_CENTER)
	for id: String in ids:
		var cc := Kit.column(0)
		cc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		cc.add_child(Tile.make(id, 1, "", 64.0, func(_t: Tile) -> void: main.open_sheet(ParcelCard.new(id, 1))))
		cc.add_child(Kit.words(Content.PARCELS[id].name, Kit.SUB, 15, Paint.INK, HORIZONTAL_ALIGNMENT_CENTER))
		row.add_child(cc)
	c.add_child(row)
	return c


func _boxed(inside: Control) -> Control:
	var card := DepotScreen.Card.new(Paint.PAPER)
	card.add_child(Kit.pad(inside, 14, 11, 14, 13))
	return card


## A rubber stamp the size of a verdict.
class Verdict:
	extends Control
	var text := ""
	var color := Paint.RED
	var k := 0.0

	func _init(text_: String, color_: Color) -> void:
		text = text_
		color = color_
		custom_minimum_size = Vector2(300, 150)
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		var m := ShaderMaterial.new()
		m.shader = preload("res://shaders/rubber.gdshader")
		m.set_shader_parameter("wear", Kit.WEAR)
		material = m

	func slam() -> void:
		var t := create_tween()
		t.tween_method(func(v: float) -> void:
			k = v
			queue_redraw(), 0.0, 1.0, 0.16).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_IN)
		t.tween_callback(func() -> void:
			App.play("stamp")
			App.buzz("heavy"))

	func _draw() -> void:
		if k <= 0.0:
			return
		var s := lerpf(2.6, 1.0, k)
		draw_set_transform(size * 0.5, -0.10, Vector2(s, s))
		var c := Color(color, k)
		var fs := minf(74.0, 54.0 * 290.0 / Kit.STENCIL.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 54).x)
		var h := fs + 26.0
		var w := Kit.STENCIL.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, roundi(fs)).x + 34.0
		for g: Array in [[0.0, 6.0], [10.0, 2.5]]:
			var box := StyleBoxFlat.new()
			box.draw_center = false
			box.border_color = c
			box.set_border_width_all(int(g[1]))
			box.set_corner_radius_all(int(12 - g[0] * 0.5))
			draw_style_box(box, Rect2(-w * 0.5, -h * 0.5, w, h).grow(-g[0]))
		Kit.write(self, text, Kit.STENCIL, fs, Vector2.ZERO, c)


## The card with the holes.
class Loyalty:
	extends Control
	const ROW := 5
	var had := 0
	var more := 0
	var shown := 0
	var pop := 0.0

	func _init(had_: int, more_: int) -> void:
		had = had_
		more = more_
		shown = had
		custom_minimum_size = Vector2(300, 132)
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func punch() -> void:
		for i in more:
			await get_tree().create_timer(maxf(0.30 - i * 0.012, 0.12)).timeout
			if not is_inside_tree():
				return
			if shown > 0 and shown % Profile.HOLES == 0 and i > 0:
				await get_tree().create_timer(0.25).timeout
			shown += 1
			pop = 1.0
			App.play("punch")
			App.buzz("light")
			if shown % Profile.HOLES == 0:
				App.play("card_full")
				App.buzz("success")

	func _process(dt: float) -> void:
		pop = maxf(0.0, pop - dt * 5.0)
		queue_redraw()

	func _draw() -> void:
		var w := minf(size.x, 340.0)
		var r := Rect2((size.x - w) * 0.5, 0, w, 126)
		Kit.slab(self, r, Color("bfe0ff"), null, 12.0, 3.0, 5.0)
		Kit.write(self, "LOYALTY CARD", Kit.STENCIL, 19.0, Vector2(r.position.x + 16, 20), Paint.INK, HORIZONTAL_ALIGNMENT_LEFT)
		var full := shown / Profile.HOLES
		var here := shown % Profile.HOLES
		if here == 0 and shown > 0:
			here = Profile.HOLES
			full -= 1
		for i in Profile.HOLES:
			var at := Vector2(r.position.x + w * (0.12 + 0.19 * (i % ROW)), 56 + 40 * (i / ROW))
			var k := 1.0 + (0.35 * pop if i == here - 1 else 0.0)
			if i < here:
				draw_circle(at, 17 * k, Paint.INK, true, -1, true)
				draw_circle(at, 14.5 * k, Paint.KRAFT_DARK, true, -1, true)
				if i == Profile.HOLES - 1:
					Glyph.draw(self, "star", at, 22 * k, Paint.YELLOW)
			else:
				draw_arc(at, 15.5, 0, TAU, 36, Color(Paint.INK, 0.5), 2.0, true)
				if i == Profile.HOLES - 1:
					Glyph.draw(self, "stamp", at, 17, Color(Paint.INK, 0.5))
				else:
					Kit.write(self, str(i + 1), Kit.HEAD, 16.0, at, Color(Paint.INK, 0.45))
		if full > 0:
			Kit.write(self, "+%d full" % full, Kit.HEAD, 17.0, Vector2(r.end.x - 16, 20), Paint.RED_DARK, HORIZONTAL_ALIGNMENT_RIGHT)
		else:
			Kit.write(self, "%d waves = 1 stamp" % Profile.HOLES, Kit.SUB, 15.0, Vector2(r.end.x - 16, 20), Color(Paint.INK, 0.7), HORIZONTAL_ALIGNMENT_RIGHT)
