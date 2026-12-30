class_name DepotScreen
extends Control
## Between two waves. Top to bottom: what they have, what comes next, what is for sale, what you have.

const SERVICE := {
	raise = ["Copy", "One more of an upgrade you have."],
	recall = ["Recall", "Takes away one of the Enemy Upgrades."],
	strap = ["+1 slot", "One more slot for Your Upgrades, for good."],
}

var main: Main
var run: Run
var their_belt := BeltRow.make("them", 50.0)
var your_belt := BeltRow.make("you", 54.0)
var _their_places := Kit.label("", Kit.SUB, 15, Color(1, 1, 1, 0.9))
var _people := PeopleCount.new()
var _coins := CoinCount.new()
var _next := Card.new()
var _shelf := Kit.row(8)
var _hire := Btn.make("", "paper", 18.0)
var _shuffle := Btn.make("", "paper", 18.0)
var _service := Btn.make("", "kraft", 18.0)
var _tools := Kit.row(8)
var _tray := Kit.column(4)
var _go := Btn.make("", "blue", 27.0)
var _reorder := Btn.make("Reorder", "paper", 16.0, _toggle_reorder)
var _reorder_bar := Kit.row(6)
var _reorder_label := Kit.label("", Kit.HEAD, 16)
var _left := Btn.sign_("left", _shift_upgrade.bind(-1), 40.0)
var _right := Btn.sign_("right", _shift_upgrade.bind(1), 40.0)
var _reordering := false
var _selected_upgrade := -1
var _placing := -1  ## which parcel in your hands is looking for a place
var _picking := ""  ## a service that wants one of the belts


## Coins, counting up and down.
class CoinCount:
	extends Control
	var value := 0
	var shown := 0.0

	func _init() -> void:
		custom_minimum_size = Vector2(86, 36)
		size_flags_vertical = SIZE_SHRINK_CENTER
		mouse_filter = MOUSE_FILTER_IGNORE

	func put(v: int, at_once := false) -> void:
		value = v
		if at_once:
			shown = v
		queue_redraw()

	func _process(dt: float) -> void:
		if absf(shown - value) > 0.01:
			shown = move_toward(shown, value, maxf(absf(shown - value) * 7.0, 10.0) * dt)
			queue_redraw()

	func _draw() -> void:
		Kit.plate(self, Rect2(0, 0, size.x, 36), Paint.INK, 18)
		Kit.coin(self, Vector2(19, 18), 13.0)
		Kit.write(self, str(roundi(shown)), Kit.HEAD, 25.0, Vector2(size.x * 0.5 + 14, 18), Color.WHITE)


class PeopleCount:
	extends Control
	var people := 0
	var room := 25

	func _init() -> void:
		custom_minimum_size = Vector2(92, 26)
		mouse_filter = MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var text := "%d/%d" % [people, room]
		var w := Kit.HEAD.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 21).x
		Kit.person(self, Vector2(size.x - w - 16, 13), 23.0, Paint.BLUE_LIGHT)
		Kit.write(self, text, Kit.HEAD, 21.0, Vector2(size.x, 13), Color.WHITE, HORIZONTAL_ALIGNMENT_RIGHT)


## A panel that draws itself: paper, or a coloured frame with a header strip.
class Card:
	extends PanelContainer
	var color := Paint.PAPER
	var strip := Color.TRANSPARENT
	var strip_h := 30.0

	func _init(color_ := Paint.PAPER, strip_ := Color.TRANSPARENT) -> void:
		color = color_
		strip = strip_
		add_theme_stylebox_override("panel", StyleBoxEmpty.new())
		mouse_filter = MOUSE_FILTER_IGNORE

	func _draw() -> void:
		Kit.slab(self, Rect2(Vector2.ZERO, size), color, Kit.PAPER if color == Paint.PAPER else Kit.KRAFT, 12.0, 3.0, 4.0)
		if strip.a > 0.0:
			var box := StyleBoxFlat.new()
			box.bg_color = strip
			box.corner_radius_top_left = 9
			box.corner_radius_top_right = 9
			draw_style_box(box, Rect2(3, 3, size.x - 6, strip_h - 3))
			draw_rect(Rect2(3, strip_h, size.x - 6, 2.5), Paint.INK)


func _init(main_: Main) -> void:
	main = main_
	run = App.run
	set_anchors_preset(Control.PRESET_FULL_RECT)


func _ready() -> void:
	Sfx.music("depot")
	_build()
	resized.connect(func() -> void:
		if (size.x > size.y) != _wide:
			_build()
			refresh(false))
	refresh(false)
	if run.receipt.has("signed") and not run.receipt.get("read", false):
		_arrive()


var _wide := false


func _build() -> void:
	for c in get_children():
		c.queue_free() if c is MarginContainer else null
	for keep: Control in [their_belt, your_belt, _their_places, _people, _coins, _next, _shelf, _hire, _shuffle, _service, _tools, _tray, _go, _reorder, _reorder_bar]:
		if keep.get_parent():
			keep.get_parent().remove_child(keep)
	_wide = size.x > size.y
	var i := App.insets
	var side := maxi(12, roundi(i.x) + 8)

	var head := Kit.row(8)
	head.add_child(Kit.label("DEPOT", Kit.STENCIL, 33.0))
	head.add_child(Kit.space())
	head.add_child(_coins)
	head.add_child(Btn.sign_("book", func() -> void: main.open_sheet(CatalogueSheet.new(run.catalogue)), 42.0))
	head.add_child(Btn.sign_("pause", func() -> void: main.open_sheet(PauseSheet.new(main)), 42.0))

	var theirs := Card.new(Paint.KRAFT, Paint.RED)
	var tc := Kit.column(4)
	var th := Kit.row()
	th.add_child(Kit.label("ENEMY UPGRADES", Kit.HEAD, 19, Color.WHITE))
	th.add_child(Kit.space())
	th.add_child(_their_places)
	tc.add_child(th)
	tc.add_child(their_belt)
	theirs.add_child(Kit.pad(tc, 10, 5, 10, 4))

	var yours := Card.new(Paint.KRAFT, Paint.BLUE)
	yours.strip_h = 40.0
	var yc := Kit.column(4)
	var yh := Kit.row()
	yh.add_child(Kit.label("YOUR UPGRADES", Kit.HEAD, 19, Color.WHITE))
	yh.add_child(Kit.space())
	_reorder.custom_minimum_size = Vector2(76, 30)
	yh.add_child(_reorder)
	yh.add_child(_people)
	yh.custom_minimum_size.y = 31.0
	yc.add_child(yh)
	yc.add_child(your_belt)
	yc.add_child(_reorder_bar)
	yours.add_child(Kit.pad(yc, 10, 5, 10, 4))

	for b: Btn in [_hire, _shuffle, _service]:
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_tools.add_child(b)
	_shelf.size_flags_vertical = Control.SIZE_SHRINK_CENTER

	var root: Control
	if _wide:
		var a := Kit.column(10)
		var b := Kit.column(10)
		for part: Control in [theirs, _next]:
			a.add_child(part)
		_next.size_flags_vertical = Control.SIZE_EXPAND_FILL
		for part: Control in [_shelf, _tools, _tray, Kit.space(), yours, _go]:
			b.add_child(part)
		var both := Kit.row(16)
		for c: Control in [a, b]:
			c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			both.add_child(c)
		both.size_flags_vertical = Control.SIZE_EXPAND_FILL
		root = Kit.column(8)
		root.add_child(head)
		root.add_child(both)
	else:
		_next.size_flags_vertical = Control.SIZE_FILL
		root = Kit.column(9)
		for part: Control in [head, theirs, _next, Kit.space(true, 0), _shelf, _tools, Kit.space(true, 0), _tray, yours, _go]:
			root.add_child(part)
	# On a tablet the depot stays a readable column in the middle.
	var most := 1040.0 if _wide else 560.0
	var gap := maxi(side, roundi((size.x - most) * 0.5))
	var m := Kit.pad(Fit.of(root), gap, roundi(maxf(i.y, 10.0)) + 4, gap, roundi(maxf(i.w, 12.0)) + 4)
	m.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(m)
	if not _go.pressed.is_connected(_leave):
		_go.pressed.connect(_leave)
		_go.sound = "go"
		_service.glow = Paint.GREEN_LIGHT
		_hire.pressed.connect(_do_hire)
		_shuffle.pressed.connect(_do_shuffle)
		_service.pressed.connect(_do_service)
		their_belt.picked.connect(_picked_theirs)
		your_belt.picked.connect(_picked_yours)
		your_belt.moved.connect(_move_upgrade)
		_reorder_label.size_flags_horizontal = SIZE_EXPAND_FILL
		_reorder_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		for control: Control in [_reorder_label, _left, _right]:
			_reorder_bar.add_child(control)


func _draw() -> void:
	draw_texture_rect(Kit.KRAFT, Rect2(Vector2.ZERO, size), true)
	# Two strips of tape and a print, like the lid of a parcel.
	Kit.tape(self, Rect2(size.x * 0.5 - 30, -30, 60, size.y + 60), Color(1, 1, 1, 0.35))
	draw_set_transform(Vector2(size.x * 0.5, size.y * 0.5), -0.35)
	Kit.write(self, "PARCEL WARS", Kit.STENCIL, 82.0, Vector2.ZERO, Color(Paint.KRAFT_DARK, 0.20))
	draw_set_transform(Vector2.ZERO)


# --- showing it ----------------------------------------------------------------------------------------------------------------------

func refresh(animate := true) -> void:
	_coins.put(run.coins, not animate)
	_people.people = run.people
	_people.room = run.room
	_people.queue_redraw()
	if animate:
		their_belt.become(run.theirs, run.their_places(), run.junk())
		your_belt.become(run.belt, run.places)
	else:
		their_belt.set_parcels(run.theirs, run.their_places(), run.junk())
		your_belt.set_parcels(run.belt, run.places)
	_their_places.text = "%d of %d slots" % [Belts.used(run.theirs, run.junk()), run.their_places()]
	_show_next()
	_show_shelf()
	_show_tray()
	_hire.text = "+%d people" % run.hire_count() if run.people < run.room else "Squad is full"
	_hire.price = run.hire_price() if run.people < run.room else -1
	_hire.disabled = run.people >= run.room or run.coins < run.hire_price()
	_shuffle.text = "Shuffle" if run.shuffle_price() > 0 else "Free shuffle"
	_shuffle.price = run.shuffle_price() if run.shuffle_price() > 0 else -1
	_shuffle.disabled = run.coins < run.shuffle_price() or run.wave <= 1
	_service.visible = not run.counter.is_empty()
	if _service.visible:
		_service.text = SERVICE[run.counter.what][0]
		_service.price = run.counter.price
		_service.disabled = run.coins < run.counter.price
	_go.text = "To wave %d" % run.wave
	_go.disabled = not run.ready_to_go()
	_go.pulse = run.ready_to_go() and run.coins < 4


func _show_next() -> void:
	for c in _next.get_children():
		c.queue_free()
	_next.strip = Paint.INK
	_next.strip_h = 34.0
	var c := Kit.column(4)
	var head := Kit.row(8)
	head.add_child(Kit.label("NEXT: WAVE %d" % run.wave, Kit.HEAD, 21, Color.WHITE))
	head.add_child(Kit.space())
	head.add_child(Kit.label(run.wave_name(), Kit.HEAD, 21, Paint.YELLOW))
	c.add_child(head)
	c.add_child(Kit.space(false, 2))
	var ids := run.manifest()
	if ids.is_empty():
		c.add_child(Kit.words("No deliveries this time.", Kit.BOLD, 17, Paint.INK, HORIZONTAL_ALIGNMENT_CENTER))
	else:
		var stack: int = Content.ZONES[Content.zone(run.wave)].stack
		if _wide:
			# Room enough to say right away what each of them would do.
			for i in ids.size():
				if i > 0:
					c.add_child(Kit.label("then" if ids.size() == 4 and i == 2 else "or", Kit.SUB, 17, Color(Paint.INK, 0.5), HORIZONTAL_ALIGNMENT_CENTER))
				c.add_child(_spelled_out(ids[i], stack))
		else:
			var row := Kit.row(4, BoxContainer.ALIGNMENT_CENTER)
			for i in ids.size():
				if i > 0:
					row.add_child(Kit.label("then" if ids.size() == 4 and i == 2 else "or", Kit.SUB, 19 if ids.size() < 4 else 16, Color(Paint.INK, 0.55)))
				row.add_child(_offer(ids[i], stack, 56.0 if ids.size() < 4 else 50.0))
			c.add_child(row)
	if run.captain == "mix" and run.wave < Content.WAVES:
		var after := run.manifest(run.wave + 1)
		if not after.is_empty():
			var row := Kit.row(6, BoxContainer.ALIGNMENT_CENTER)
			row.add_child(Kit.label("Wave %d:" % (run.wave + 1), Kit.SUB, 15, Color(Paint.INK, 0.55)))
			for id: String in after:
				row.add_child(Tile.make(id, Content.ZONES[Content.zone(run.wave + 1)].stack, "", 32.0, _info.bind(id)))
			c.add_child(row)
	_next.add_child(Kit.pad(c, 10, 6, 10, 9))


func _spelled_out(id: String, lv: int) -> Control:
	var row := Kit.row(12)
	row.add_child(Tile.make(id, lv, "", 62.0, _info.bind(id)))
	var c := Kit.column(-1, BoxContainer.ALIGNMENT_CENTER)
	c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	c.add_child(Kit.label(Content.PARCELS[id].name, Kit.HEAD, 19))
	c.add_child(Kit.words("You: " + Content.effect(id, "you", lv), Kit.BOLD, 14, Paint.BLUE_DARK))
	c.add_child(Kit.words("Enemy: " + Content.effect(id, "them", lv), Kit.BOLD, 14, Paint.RED_DARK))
	row.add_child(c)
	return row


func _offer(id: String, lv: int, s: float) -> Control:
	var c := Kit.column(1)
	c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var t := Tile.make(id, lv, "", s, _info.bind(id))
	c.add_child(t)
	c.add_child(Kit.label(Content.PARCELS[id].name, Kit.SUB, 16, Paint.INK, HORIZONTAL_ALIGNMENT_CENTER))
	return c


func _show_shelf() -> void:
	for c in _shelf.get_children():
		c.queue_free()
	for i in run.shelf.size():
		var o: Dictionary = run.shelf[i]
		var card := Card.new(Paint.PAPER)
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.modulate.a = 0.35 if o.sold else 1.0
		var c := Kit.column(2)
		var t := Tile.make(o.id, o.lv, "", 66.0, _shelf_info.bind(i))
		t.red = o.red and not o.sold
		c.add_child(t)
		c.add_child(Kit.label(Content.PARCELS[o.id].name, Kit.SUB, 16, Paint.INK, HORIZONTAL_ALIGNMENT_CENTER))
		var b := Btn.make("", "gold" if not o.sold else "paper", 20.0, _buy.bind(i))
		if o.sold:
			b.text = "Sold"
			b.disabled = true
		else:
			b.price = o.price
			b.disabled = run.coins < o.price
		c.add_child(b)
		card.add_child(Kit.pad(c, 7, 9, 7, 9))
		_shelf.add_child(card)


## Whatever has to be decided first, above your belt: a parcel without a place, or which one a service is for. The other offers step
## aside until then.
func _show_tray() -> void:
	for c in _tray.get_children():
		c.queue_free()
	_tray.visible = not run.hand.is_empty() or _picking != ""
	_tools.visible = not _tray.visible
	if not _tray.visible:
		_placing = -1
		_sync_reorder()
		return
	_sync_reorder()
	var card := Card.new(Paint.PAPER)
	var row := Kit.row(8)
	var text := "Swap it with?" if _placing >= 0 else ("Free slot for" if _has_slot() else "No room for")
	if _picking != "":
		text = "Copy which one?" if _picking == "raise" else "Take away which one?"
	row.add_child(Kit.words(text, Kit.HEAD, 18))
	row.get_child(0).size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if _picking == "":
		for i in run.hand.size():
			var t := Tile.make(run.hand[i].id, run.hand[i].lv, "you", 46.0, _hand_info.bind(i))
			t.chosen = i == _placing
			row.add_child(t)
	if _placing >= 0 or _picking != "":
		row.add_child(Btn.sign_("close", func() -> void:
			_placing = -1
			_picking = ""
			your_belt.mark_all(false)
			their_belt.mark_all(false)
			refresh(), 42.0))
	card.add_child(Kit.pad(row, 10, 6, 10, 8))
	_tray.add_child(card)


# --- doing things ----------------------------------------------------------------------------------------------------------------------

func _changed() -> void:
	App.save_run()
	refresh()


func _buy(i: int) -> void:
	if run.buy(i):
		App.play("buy")
		App.buzz("medium")
		_changed()
	else:
		App.play("no")


func _do_hire() -> void:
	if run.hire():
		App.play("join")
		App.play("cash")
		_changed()


func _do_shuffle() -> void:
	if run.shuffle_shelf():
		App.play("shuffle")
		_changed()


func _do_service() -> void:
	var c := ParcelNote.new(SERVICE[run.counter.what][0], SERVICE[run.counter.what][1])
	var b := Btn.make("Do it", "gold", 21.0, func() -> void:
		main.close_sheet()
		if run.counter.what == "strap":
			if run.use_counter():
				App.play("reward")
				_changed()
		else:
			_picking = run.counter.what
			_show_tray()
			(your_belt if _picking == "raise" else their_belt).mark_all(true))
	b.price = run.counter.price
	c.actions([Btn.make("Not now", "paper", 21.0, main.close_sheet), b])
	main.open_sheet(c)


## A plain sheet with a title and a sentence.
class ParcelNote:
	extends Sheet

	func _init(title: String, text: String) -> void:
		super(330.0)
		body.add_child(Kit.words(title, Kit.HEAD, 28))
		body.add_child(Kit.words(text, Kit.BOLD, 17))

	func actions(buttons: Array) -> void:
		var row := Kit.row(8)
		for b: Btn in buttons:
			b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			row.add_child(b)
		body.add_child(row)


func _info(t: Tile, id: String) -> void:
	main.open_sheet(ParcelCard.new(id, t.lv))


func _shelf_info(_t: Tile, i: int) -> void:
	var o: Dictionary = run.shelf[i]
	var at := Belts.find(run.belt, o.id)
	var card := ParcelCard.new(o.id, o.lv, "", o.red and not o.sold)
	if not o.sold:
		var b := Btn.make("Buy", "gold", 22.0, func() -> void:
			main.close_sheet()
			_buy(i))
		b.price = o.price
		b.disabled = run.coins < o.price
		card.actions([b])
		if at >= 0 and run.belt[at].lv < Content.MOST:
			card.note("You have this. It would become ×%d." % mini(run.belt[at].lv + o.lv, Content.MOST))
		elif Belts.find(run.theirs, o.id) >= 0:
			card.note("The enemy has one too.")
	main.open_sheet(card)


func _picked_theirs(i: int, t: Tile) -> void:
	if _picking == "recall":
		_picking = ""
		if run.use_counter(i):
			App.play("denied")
		_changed()
		return
	var card := ParcelCard.new(t.id, t.lv, "them")
	var full := Belts.used(run.theirs, run.junk()) >= run.their_places()
	if full:
		card.note("The next parcel the enemy gets pushes this one out." if i == 0 else ("%d more parcels until this one is pushed out." % (i + 1)))
	main.open_sheet(card)


func _picked_yours(i: int, t: Tile) -> void:
	if _reordering:
		_selected_upgrade = i
		_sync_reorder()
		return
	if _picking == "raise":
		_picking = ""
		if run.use_counter(i):
			App.play("reward")
		else:
			App.play("no")
		_changed()
		return
	if _placing >= 0:
		_place(_placing, i)
		return
	var card := ParcelCard.new(t.id, t.lv, "you")
	card.actions([_sale(run.belt, i)])
	if run.belt.size() > 1:
		card.note("The order matters to a few parcels and stamps.")
	main.open_sheet(card)


## The way to be rid of a parcel.
func _sale(pile: Array, i: int) -> Btn:
	var b := Btn.make("Sell", "red", 20.0, func() -> void:
		main.close_sheet()
		run.sell(pile, i)
		App.play("sell")
		App.buzz("medium")
		_placing = -1
		_changed())
	b.price = run.worth(pile[i])
	return b


func _toggle_reorder() -> void:
	_reordering = not _reordering
	_selected_upgrade = 0 if _reordering and App.keys_used else -1
	_sync_reorder()
	if _reordering and App.keys_used:
		your_belt.grab_focus()


func _sync_reorder() -> void:
	_reorder.visible = run.belt.size() > 1 and _placing < 0 and _picking == ""
	if not _reorder.visible:
		_reordering = false
		_selected_upgrade = -1
	_reorder.text = "Done" if _reordering else "Reorder"
	_reorder.kind = "gold" if _reordering else "paper"
	_reorder_bar.visible = _reordering
	your_belt.set_reordering(_reordering)
	if _reordering:
		var i := _selected_upgrade
		your_belt.mark(i)
		_left.disabled = i <= 0
		_right.disabled = i < 0 or i >= run.belt.size() - 1
		_reorder_label.text = "Drag or tap an upgrade" if i < 0 else "%s · %d of %d" % [Content.PARCELS[run.belt[i].id].name, i + 1, run.belt.size()]


func _shift_upgrade(by: int) -> void:
	_move_upgrade(_selected_upgrade, _selected_upgrade + by)


func _move_upgrade(from: int, to: int) -> void:
	if not _reordering or from == to or from < 0 or to < 0 or from >= run.belt.size() or to >= run.belt.size():
		return
	run.move_parcel(from, to)
	your_belt.move_tile(from, to)
	_selected_upgrade = to
	App.play("slot")
	App.save_run()
	_sync_reorder()


func _has_slot() -> bool:
	return run.belt.size() < run.places


## From your hands onto your belt: into an empty slot, or in exchange for what lies there.
func _place(from: int, to: int) -> void:
	run.place(from, to)
	App.play("slot")
	_placing = -1
	_changed()


func _hand_info(_t: Tile, i: int) -> void:
	var p: Dictionary = run.hand[i]
	var card := ParcelCard.new(p.id, p.lv, "you")
	card.actions([Btn.make("Add to Your Upgrades" if _has_slot() else "Swap it in", "blue", 21.0, func() -> void:
		main.close_sheet()
		if _has_slot():
			_place(i, run.belt.size())
			return
		_placing = i
		_show_tray()
		your_belt.mark_all(true))])
	card.actions([_sale(run.hand, i)])
	main.open_sheet(card)


func _leave() -> void:
	if not run.ready_to_go():
		App.play("no")
		return
	var red := run.shelf.filter(func(o: Dictionary) -> bool: return o.red and not o.sold)
	if red.is_empty():
		main.wave()
		return
	# They pick up what they had on hold; let it be seen before the lid closes.
	run.hand_over()
	App.play("delivered")
	refresh()
	_go.disabled = true
	await get_tree().create_timer(0.8).timeout
	main.wave()


# --- coming back from a wave ------------------------------------------------------------------------------------------------------------

func _arrive() -> void:
	var before: Dictionary = run.receipt.get("before", {})
	if not before.is_empty():
		their_belt.set_parcels(before.theirs, run.their_places(), run.junk())
		your_belt.set_parcels(before.belt, run.places)
	var r := ReceiptSheet.new(run)
	r.closed.connect(func() -> void:
		run.receipt.read = true
		App.save_run()
		refresh()
		main.sheet = null
		_explain())
	main.open_sheet(r)


# --- the first time ----------------------------------------------------------------------------------------------------------------------

## Says once what is new here. The very first visit is a round tour; later it is one thing at a time.
func _explain() -> void:
	var p := App.profile
	var stops := []
	if p.first("depot"):
		stops = [
			[their_belt, "Every parcel you leave on the road ends up here and works for the enemy."],
			[_next, "Plan ahead and decide which upgrade you want to prioritize in the next wave."],
			[_shelf, "You can also buy upgrades with coins. Tap a parcel to read what it does for you and against you."],
			[your_belt, "You start with four upgrade slots. Identical upgrades will stack up in the same slot."],
		]
	elif not run.hand.is_empty() and p.first("hand"):
		stops = [[_tray, "Your Upgrades are full. Swap this one in, or sell it."]]
	elif Belts.used(run.theirs, run.junk()) >= run.their_places() and not run.receipt.get("fell", []).is_empty() and p.first("queue"):
		stops = [[their_belt, "The enemy has no free slot. The next parcel they get pushes out their oldest one. Even an Empty Box."]]
	elif run.shelf.any(func(o: Dictionary) -> bool: return o.red and not o.sold) and p.first("red"):
		stops = [[_shelf, "A red tag: the enemy wants this one. If you don't buy it, they will."]]
	elif _service.visible and p.first("service"):
		stops = [[_service, "Some Depots will offer an extra buff or enemy debuff for sale."]]
	elif run.wave == 6 and p.first("express"):
		stops = [[their_belt, your_belt, "+1 upgrade slot\nand enemy upgrade slot."]]
	elif run.manifest().size() == 3 and p.first("triple"):
		stops = [[_next, "Deliveries can have up to three parcels now. The enemy gets everything you don't."]]
	if stops.is_empty():
		return
	App.save_profile()
	var tour := Tour.new(stops)
	add_child(tour)
