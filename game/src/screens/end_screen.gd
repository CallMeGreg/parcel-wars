class_name EndScreen
extends Control
## The end of a run, page by page: how far it went, the loyalty card, the new stamps, what is new. Then again.

var main: Main
var only_picks := false
var _news := {}
var _queue: Array[Callable] = []  ## news that has not been shown yet; each makes its box
var _page := 0
var _root := Kit.column(12)
var _won := false
var _stamp_t := -1.0


func _init(main_: Main, only_picks_ := false) -> void:
	main = main_
	only_picks = only_picks_
	set_anchors_preset(Control.PRESET_FULL_RECT)


func _ready() -> void:
	var i := App.insets
	var gap := maxi(16, roundi((size.x - 440.0) * 0.5))
	var m := Kit.pad(Fit.of(_root), gap, roundi(maxf(i.y, 10.0)) + 12, gap, roundi(maxf(i.w, 12.0)) + 8)
	m.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(m)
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
	for c in _root.get_children():
		c.queue_free()


func _draw() -> void:
	draw_texture_rect(Kit.KRAFT, Rect2(Vector2.ZERO, size), true)
	Kit.tape(self, Rect2(size.x * 0.5 - 30, -30, 60, size.y + 60), Color(1, 1, 1, 0.35))


# --- how far -----------------------------------------------------------------------------------------------------------------------------

func _result() -> void:
	var run := App.run
	_clear()
	_root.add_child(Kit.space(true))
	var verdict := Verdict.new("DELIVERED" if _won else "RETURNED\nTO SENDER", Paint.BLUE_DARK if _won else Paint.RED_DARK)
	_root.add_child(verdict)
	var card := DepotScreen.Card.new(Paint.PAPER)
	var c := Kit.column(6)
	c.add_child(Kit.label("All twenty waves" if _won else "Wave %d" % run.wave, Kit.HEAD, 34, Paint.INK, HORIZONTAL_ALIGNMENT_CENTER))
	c.add_child(Kit.label("Your best yet" if _news.best else ("Best: wave %d" % App.profile.best if App.profile.wins == 0 else "%d of %d runs delivered" % [App.profile.wins, App.profile.runs]),
			Kit.BOLD, 17, Paint.RED_DARK if _news.best else Color(Paint.INK, 0.65), HORIZONTAL_ALIGNMENT_CENTER))
	var g := GridContainer.new()
	g.columns = 2
	g.add_theme_constant_override("h_separation", 18)
	g.add_theme_constant_override("v_separation", 2)
	for pair: Array in [["Sent home", run.tally.kills], ["People lost", run.tally.lost], ["Parcels signed", run.tally.signed], ["Parcels they got", run.tally.delivered]]:
		var row := Kit.row(6)
		row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var l := Kit.label(pair[0], Kit.BOLD, 15, Color(Paint.INK, 0.7))
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(l)
		row.add_child(Kit.label(str(pair[1]), Kit.HEAD, 20))
		g.add_child(row)
	c.add_child(g)
	var belts := Kit.row(4, BoxContainer.ALIGNMENT_CENTER)
	for p: Dictionary in run.belt:
		belts.add_child(Tile.make(p.id, p.lv, "you", 38.0))
	c.add_child(belts)
	card.add_child(Kit.pad(c, 16, 12, 16, 14))
	_root.add_child(card)
	_root.add_child(Kit.space(true))
	var loyal := Loyalty.new(_news.had, _news.punched)
	_root.add_child(loyal)
	_root.add_child(Kit.space(true))
	var b := Btn.make("Go on", "blue", 26.0, _next)
	_root.add_child(b)
	await get_tree().create_timer(0.35).timeout
	if is_instance_valid(verdict):
		verdict.slam()
	await get_tree().create_timer(0.7).timeout
	if is_instance_valid(loyal):
		loyal.punch()


func _next() -> void:
	if App.profile.picks > 0:
		_picks()
	elif not only_picks and (not _news.captains.is_empty() or _news.tier > 0 or _news.places > 0 or _news.chaos > 0) and _page == 0:
		_page = 1
		_show_news()
	else:
		main.title()


# --- a stamp for you, one for them --------------------------------------------------------------------------------------------------------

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
	if two.size() > 1:
		_root.add_child(Kit.words("They get the other one, for your next run.", Kit.BOLD, 18, Paint.INK, HORIZONTAL_ALIGNMENT_CENTER))
	var row := Kit.row(12, BoxContainer.ALIGNMENT_CENTER)
	for i in two.size():
		var id: String = two[i]
		var other: String = two[1 - i] if two.size() > 1 else ""
		var card := DepotScreen.Card.new(Paint.PAPER)
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var c := Kit.column(7)
		var lv := int(p.stamps.get(id, 0)) + 1
		var hold := CenterContainer.new()
		hold.add_child(StampTile.make(id, lv, 96.0))
		c.add_child(hold)
		c.add_child(Kit.words(Content.STAMPS[id].name, Kit.HEAD, 23, Paint.INK, HORIZONTAL_ALIGNMENT_CENTER))
		var you := Kit.words(Content.stamp_text(id, lv), Kit.BOLD, 15, Paint.BLUE_DARK, HORIZONTAL_ALIGNMENT_CENTER)
		you.custom_minimum_size.y = 62
		c.add_child(you)
		if two.size() > 1:
			var them := Kit.words("Them: " + Content.STAMPS[id].them_text, Kit.BOLD, 14, Paint.RED_DARK, HORIZONTAL_ALIGNMENT_CENTER)
			them.custom_minimum_size.y = 56
			c.add_child(them)
		var b := Btn.make("Keep", "blue", 23.0, func() -> void:
			p.take(id, other)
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
	_root.add_child(Btn.make("Good", "blue", 26.0, main.title if _queue.is_empty() else _news_page))
	App.play("unlock")


func _new_captain(id: String) -> Control:
	var info: Dictionary = Content.CAPTAINS[id]
	var row := Kit.row(12)
	var pic := TextureRect.new()
	pic.texture = Kit.icon("captain_" + id)
	pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	pic.custom_minimum_size = Vector2(76, 76)
	row.add_child(pic)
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
		var lines := text.split("\n")
		var fs := 47.0 if lines.size() > 1 else 54.0
		var h := fs * 1.0 * lines.size() + 26.0
		var w := 0.0
		for l in lines:
			w = maxf(w, Kit.STENCIL.get_string_size(l, HORIZONTAL_ALIGNMENT_LEFT, -1, int(fs)).x)
		w += 34.0
		for g: Array in [[0.0, 6.0], [10.0, 2.5]]:
			var box := StyleBoxFlat.new()
			box.draw_center = false
			box.border_color = c
			box.set_border_width_all(int(g[1]))
			box.set_corner_radius_all(int(12 - g[0] * 0.5))
			draw_style_box(box, Rect2(-w * 0.5, -h * 0.5, w, h).grow(-g[0]))
		for i in lines.size():
			Kit.write(self, lines[i], Kit.STENCIL, fs / Kit.text_scale, Vector2(0, (i - (lines.size() - 1) * 0.5) * fs * 0.96), c)


## The card with the holes.
class Loyalty:
	extends Control
	var had := 0
	var more := 0
	var shown := 0
	var pop := 0.0

	func _init(had_: int, more_: int) -> void:
		had = had_
		more = more_
		shown = had
		custom_minimum_size = Vector2(300, 118)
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
		var r := Rect2((size.x - w) * 0.5, 0, w, 112)
		Kit.slab(self, r, Color("bfe0ff"), null, 12.0, 3.0, 5.0)
		Kit.write(self, "LOYALTY CARD", Kit.STENCIL, 19.0 / Kit.text_scale, Vector2(r.position.x + 16, 20), Paint.INK, HORIZONTAL_ALIGNMENT_LEFT)
		Kit.write(self, "5 waves = 1 stamp", Kit.SUB, 15.0 / Kit.text_scale, Vector2(r.end.x - 16, 20), Color(Paint.INK, 0.7), HORIZONTAL_ALIGNMENT_RIGHT)
		var full := shown / Profile.HOLES
		var here := shown % Profile.HOLES
		if here == 0 and shown > 0:
			here = Profile.HOLES
			full -= 1
		for i in Profile.HOLES:
			var at := Vector2(r.position.x + w * (0.12 + 0.19 * i), 66)
			var k := 1.0 + (0.35 * pop if i == here - 1 else 0.0)
			if i < here:
				draw_circle(at, 21 * k, Paint.INK, true, -1, true)
				draw_circle(at, 18 * k, Paint.KRAFT_DARK, true, -1, true)
				if i == Profile.HOLES - 1:
					Glyph.draw(self, "star", at, 26 * k, Paint.YELLOW)
			else:
				draw_arc(at, 19, 0, TAU, 36, Color(Paint.INK, 0.5), 2.0, true)
				Kit.write(self, str(i + 1) if i < Profile.HOLES - 1 else "", Kit.HEAD, 18.0 / Kit.text_scale, at, Color(Paint.INK, 0.45))
				if i == Profile.HOLES - 1:
					Glyph.draw(self, "stamp", at, 20, Color(Paint.INK, 0.5))
		if full > 0:
			Kit.write(self, "+%d full" % full, Kit.HEAD, 17.0 / Kit.text_scale, Vector2(r.get_center().x, 98), Paint.RED_DARK)
