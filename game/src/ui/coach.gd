class_name Coach
extends Control
## Explains a thing once, the first time it matters. The world stops, a label points at the thing itself, a tap goes on.
## On a first run that is how everything is taught; later it only speaks up when something is really new.

const Ev := Battle.Ev
const K := Battle.Kind

const NOTES := {
	gate = "Walk through it: more people. Shooting it makes the number go up.",
	fire = "You fire by yourself. Stand in front of what you want to hit.",
	touch = "One touch costs one person. When nobody is left, it is over.",
	parcel = "Two parcels, and time for one. Shoot it down to zero to sign for it.",
	signed = "Yours. It works for everybody in your squad, from now on.",
	courier = "Nobody signed for this one, so it goes to them. You can still shoot it down.",
	theirs = "They have it now, and so does everyone who comes after them.",
	spare = "Your belt is full. It works for now, but the Depot has to find it a place.",
	throw = "Something lands where the ring is. Don't be there.",
	chaos = "Total Chaos is ready. Press it when things get tight.",
	minus = "This one takes people away. Leave it to them, and don't shoot it up.",
	wall = "A divider. Once it is beside you, you stay on your side.",
	barrel = "Barrels blow up. They don't care who is standing there.",
	roller = "Nothing stops a steamroller. Not you, and not them.",
	their_gate = "Gates work for anyone. That one was theirs.",
	full = "Your squad is full. Some of those who don't fit leave a coin.",
	three = "Three parcels now. One for you, two for them. Choose what they get, too.",
	coins = "A strongbox. Shoot it open.",
}

var screen: WaveScreen
var _open := {}  ## notes that have not been read yet
var _due := {}  ## a note that waits until a parcel has landed: {id, side, parcel, t}
var _text := ""
var _target := Vector2.ZERO
var _t := 0.0
var _walk_hint := false
var _walked := 0.0
var _last_x := 0.0
var _label: Label
var _box := Rect2()


func _init(screen_: WaveScreen) -> void:
	screen = screen_
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _ready() -> void:
	if screen.autoplay:
		return
	for id: String in NOTES:
		if not App.profile.seen.has(id):
			_open[id] = true
	for f: Dictionary in Content.FOES:
		if f.note != "" and not App.profile.seen.has("foe_" + f.id):
			_open["foe_" + f.id] = true
	_walk_hint = not App.profile.seen.has("walk")
	_last_x = screen.battle.squad_x


func blocking() -> bool:
	return _text != ""


## How fast the world may move.
func rate() -> float:
	return 0.0 if blocking() else 1.0


func _say(id: String, text: String, target: Vector2) -> void:
	if not _open.has(id) or blocking():
		return
	_open.erase(id)
	App.profile.seen[id] = true
	_text = text
	_target = target
	_t = 0.0
	screen.pad.clear()
	App.play("paper")
	mouse_filter = Control.MOUSE_FILTER_STOP
	if _label == null:
		_label = Kit.words("", Kit.BOLD, 19, Paint.INK, HORIZONTAL_ALIGNMENT_CENTER)
		add_child(_label)
	_label.text = text
	_label.add_theme_font_size_override("font_size", Kit.size(19))
	_label.visible = true
	_layout()


## Not in _draw(): a child that is moved there stays where it was until something else redraws it. The height starts from nothing each
## time, because a label that was once measured narrow keeps the height it needed then.
func _layout() -> void:
	_label.size = Vector2(minf(size.x - 72.0, 320.0), 0.0)
	_box = place(_label, _target, size)
	_label.position = _box.position + Vector2(18, 13)
	queue_redraw()


func _where(x: float, d: float, y := 1.0) -> Vector2:
	return screen.view.stage.on_screen(Vector3(x, y, -d))


func react(e: Array) -> void:
	if _open.is_empty():
		return
	match e[0]:
		Ev.LOST: _say("touch", NOTES.touch, _where(e[1], e[2]))
		Ev.OPENED: _due = {id = "signed" if e[5] else "spare", side = "you", parcel = e[3], t = 0.75}
		Ev.DELIVERED: _due = {id = "theirs", side = "them", parcel = e[3], t = 0.75}
		Ev.UNCLAIMED: _say("courier", NOTES.courier, _where(e[1], -0.5, 2.0))
		Ev.THROW: _say("throw", NOTES.throw, _where(screen.battle.squad_x, 0.0))
		Ev.CHAOS_READY: _say("chaos", NOTES.chaos, screen.hud.chaos_center() - Vector2(0, 30))
		Ev.GATE_THEM:
			if not _open.has("gate") and e[2] < 40.0:
				_say("their_gate", NOTES.their_gate, _where(e[1], e[2]))
		Ev.JOIN:
			if e[1] == 0:
				_say("full", NOTES.full, _where(e[2], 0.0))


func tick(dt: float) -> void:
	_t += dt
	var b := screen.battle
	if _walk_hint:
		_walked += absf(b.squad_x - _last_x)
		_last_x = b.squad_x
		if _walked > 2.6:
			_walk_hint = false
			App.profile.seen["walk"] = true
		screen.hud.show_hints(not blocking())
	if blocking():
		_layout()
	queue_redraw()
	if blocking():
		return
	if not _due.is_empty():
		_due.t -= dt
		if _due.t <= 0.0:
			_say(_due.id, NOTES[_due.id], screen.hud.place_of(_due.side, _due.parcel) + Vector2(0, 8))
			_due = {}
	if _open.is_empty() or b.done:
		return
	if b.wave == 1 and b.time < 1.6:
		return  # first the walking
	for p in b.props:
		if p.gone or p.holder > 0:
			continue
		var at := func() -> Vector2: return _where(p.x, p.d)
		match p.kind:
			K.GATE:
				if p.d < 17.0 and p.value > 0:
					_say("gate", NOTES.gate, at.call())
				elif p.d < 26.0 and p.value < 0:
					_say("minus", NOTES.minus, at.call())
			K.PARCEL:
				if p.d < 30.0:
					if b.props.filter(func(q: Battle.Prop) -> bool: return q.kind == K.PARCEL and absf(q.d - p.d) < 1.0).size() == 3:
						_say("three", NOTES.three, at.call())
					_say("parcel", NOTES.parcel, at.call())
			K.WALL:
				if p.d - p.hd < 13.0:
					_say("wall", NOTES.wall, _where(p.x, maxf(p.d - p.hd, 2.0)))
			K.BARREL:
				if p.d < 24.0:
					_say("barrel", NOTES.barrel, at.call())
			K.ROLLER:
				if p.d < 48.0:
					_say("roller", NOTES.roller, at.call())
			K.COINS:
				if p.d < 24.0:
					_say("coins", NOTES.coins, at.call())
	for i in b.fn:
		if b.fd[i] > 30.0:
			continue
		if b.fd[i] < 24.0:
			_say("fire", NOTES.fire, _where(b.fx[i], b.fd[i]))
		var foe: Dictionary = Content.FOES[b.ftype[i]]
		if foe.note != "" and _open.has("foe_" + foe.id):
			_say("foe_" + foe.id, "%s. %s" % [foe.name, foe.note], _where(b.fx[i], b.fd[i]))


func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.pressed and _t > 0.45:
		accept_event()
		_done()


func _unhandled_input(e: InputEvent) -> void:
	if blocking() and _t > 0.45 and (e.is_action_pressed("ui_accept") or e.is_action_pressed("chaos")):
		get_viewport().set_input_as_handled()
		_done()


func _done() -> void:
	_text = ""
	_label.visible = false
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	App.play("tap")
	queue_redraw()


func _draw() -> void:
	if _walk_hint and not blocking():
		var y := size.y - maxf(App.insets.w, 14.0) - 128.0
		var text := "Lean to walk" if App.settings.controls == "tilt" else "Hold a side to walk"
		if not DisplayServer.is_touchscreen_available():
			text = "Hold a side, or the arrow keys"
		if size.x > size.y:
			y += 58.0
		var w := Kit.HEAD.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, Kit.size(24)).x + 34.0
		Kit.slab(self, Rect2(size.x * 0.5 - w * 0.5, y - 21, w, 42), Paint.PAPER, null, 9.0)
		Kit.write(self, text, Kit.HEAD, 24, Vector2(size.x * 0.5, y), Paint.INK)
	if not blocking():
		return
	bubble(self, _box, _target, size, _t)


## Where the label goes: near what it points at, but clear of it and inside the screen.
static func place(label: Label, target: Vector2, room: Vector2) -> Rect2:
	var w := label.size.x + 36.0
	var h := label.get_minimum_size().y + 54.0
	var y := target.y - h - 46.0 if target.y > room.y * 0.5 else target.y + 46.0
	y = clampf(y, maxf(App.insets.y, 8.0) + 60.0, room.y - h - maxf(App.insets.w, 10.0) - 20.0)
	return Rect2(clampf(target.x - w * 0.5, 14.0, room.x - w - 14.0), y, w, h)


## A paper label that points at something.
static func bubble(on: Control, r: Rect2, target: Vector2, room: Vector2, t: float, hint := "Tap to go on") -> void:
	var above := target.y > room.y * 0.5
	var pop := 1.0 - pow(1.0 - clampf(t / 0.16, 0.0, 1.0), 3.0)
	on.draw_rect(Rect2(Vector2.ZERO, room), Color(0.07, 0.06, 0.14, 0.34 * pop))
	on.draw_arc(target, 30.0 + 5.0 * sin(t * 6.0), 0, TAU, 40, Paint.INK, 7.0, true)
	on.draw_arc(target, 30.0 + 5.0 * sin(t * 6.0), 0, TAU, 40, Paint.YELLOW, 4.0, true)
	var tip := clampf(target.x, r.position.x + 28.0, r.end.x - 28.0)
	var edge := r.end.y if above else r.position.y
	var dir := 1.0 if above else -1.0
	on.draw_colored_polygon(PackedVector2Array([Vector2(tip - 15, edge - dir * 4), Vector2(tip + 15, edge - dir * 4), Vector2(tip, edge + dir * 20)]), Paint.INK)
	Kit.slab(on, r, Paint.PAPER, Kit.PAPER, 12.0, 3.0, 4.0)
	on.draw_colored_polygon(PackedVector2Array([Vector2(tip - 10, edge - dir * 6), Vector2(tip + 10, edge - dir * 6), Vector2(tip, edge + dir * 13)]), Paint.PAPER)
	Kit.write(on, hint, Kit.SUB, 15, Vector2(r.get_center().x, r.end.y - 19), Color(Paint.INK, 0.45 + 0.2 * sin(t * 4.0)))
