class_name Hud
extends Control
## Everything over the road during a wave. Reads the battle, never touches it.

const BELT := 30.0
const FLIGHT := 0.62  ## seconds a parcel takes from the road to its belt

## A parcel on one of the belts, as it is shown: it slides to its place, and it pops when something happens to it.
class Slot:
	var id := ""
	var lv := 1
	var plus := 0
	var of := ""  ## what a Mirror shows
	var at := 0.0
	var pop := 0.0
	var wait := 0.0  ## until what flies here has landed

signal landed(side: String)

var battle: Battle
var run: Run
var pause_button: Btn
var _ribbons: Array = []  ## {top, name, id, side, t}
var _floats: Array = []  ## {text, at, v, t, color, size}
var _shout := {}  ## {text, sub, t, color}; the text may have more than one line
var _t := 0.0
var _coins_shown := 0.0
var _boss_shown := 1.0
var _ready_t := 0.0
var _hint := 0.0  ## how strongly the hold hints show
var _length := 40.0
var _hurt := 0.0
var held := 0
var _slots := {you = [], them = [], spare = []}
var _flights: Array = []  ## {id, side, from, t}
var _drops: Array = []  ## {id, at, v, t}: what fell off a belt
var _told := {}  ## what the labels on both belts say, worked out again whenever the battle has added them up
var _told_at := {}


func _init() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	pause_button = Btn.sign_("pause", Callable(), 44.0)
	add_child(pause_button)


func begin(b: Battle, r: Run) -> void:
	battle = b
	run = r
	_coins_shown = r.coins
	_length = 12.0
	for s: Dictionary in b.plan.spawns:
		_length = maxf(_length, float(s.t) + 10.0)
	_ribbons.clear()
	_floats.clear()
	_flights.clear()
	_drops.clear()
	for side: String in _slots:
		_slots[side] = []
	_follow(0.0)
	for side: String in _slots:
		for s: Slot in _slots[side]:
			s.pop = 0.0


func top() -> float:
	return maxf(App.insets.y, 8.0) + 4.0


func _process(dt: float) -> void:
	_t += dt
	pause_button.position = Vector2(size.x - 12 - 44, top())
	for r: Dictionary in _ribbons:
		r.t += dt
	_ribbons = _ribbons.filter(func(r: Dictionary) -> bool: return r.t < 1.9)
	for f: Dictionary in _floats:
		f.t += dt
		f.at += f.v * dt
		f.v *= exp(-3.0 * dt)
	_floats = _floats.filter(func(f: Dictionary) -> bool: return f.t < 0.95)
	if not _shout.is_empty():
		_shout.t += dt
		if _shout.t > _shout.life:
			_shout = {}
	if battle:
		var coins := run.coins + battle.purse
		_coins_shown = move_toward(_coins_shown, coins, maxf(absf(coins - _coins_shown) * 6.0, 8.0) * dt)
		_ready_t = _ready_t + dt if battle.can_chaos() else 0.0
		if battle.boss:
			_boss_shown = lerpf(_boss_shown, maxf(battle.boss.hp, 0.0) / battle.boss.max_hp, 1.0 - exp(-8.0 * dt))
		_follow(dt)
	for f: Dictionary in _flights:
		f.t += dt
		if f.t >= FLIGHT:
			landed.emit(f.side)
	_flights = _flights.filter(func(f: Dictionary) -> bool: return f.t < FLIGHT)
	for d: Dictionary in _drops:
		d.t += dt
		d.v.y += 900.0 * dt
		d.at += d.v * dt
	_drops = _drops.filter(func(d: Dictionary) -> bool: return d.t < 0.9)
	_hint = move_toward(_hint, 0.0, dt * 0.5)
	_hurt = move_toward(_hurt, 0.0, dt * 2.2)
	queue_redraw()


# --- what can be said ---------------------------------------------------------------------------------------------------------------

func ribbon(top_line: String, id: String, side: String, copies := 1) -> void:
	_ribbons.append({top = top_line, name = Content.PARCELS[id].name + (" " + Content.times(copies) if copies > 1 else ""), id = id, side = side, t = 0.0})


func say(text: String, at: Vector2, color := Color.WHITE, font_size := 26.0, up := -90.0) -> void:
	_floats.append({text = text, at = at, v = Vector2(randf_range(-12, 12), up), t = 0.0, color = color, size = font_size})


func shout(text: String, sub := "", color := Color.WHITE, life := 1.5) -> void:
	_shout = {text = text, sub = sub, t = 0.0, color = color, life = life}


func hurt() -> void:
	_hurt = minf(_hurt + 0.34, 1.0)


func show_hints(on := true) -> void:
	_hint = 3.0 if on else 0.0


## In the middle below the squad where there is room for it; a wide screen has that room beside the road.
func chaos_center() -> Vector2:
	var low := size.y - maxf(App.insets.w, 14.0) - 50.0
	return Vector2(size.x * 0.5, low) if size.x < size.y else Vector2(size.x - maxf(App.insets.z, 14.0) - 58.0, low)


func on_chaos(at: Vector2) -> bool:
	return at.distance_to(chaos_center()) < 52.0


# --- drawing ------------------------------------------------------------------------------------------------------------------------

func _draw() -> void:
	if battle == null:
		return
	_draw_top()
	_draw_belts()
	if battle.boss and not battle.boss.beaten:
		_draw_boss()
	_draw_chaos()
	_draw_hints()
	_draw_ribbons()
	for f: Dictionary in _floats:
		var a := 1.0 - smoothstep(0.6, 0.95, f.t)
		var k := 1.0 + 0.5 * maxf(0.0, 1.0 - f.t * 7.0)
		draw_set_transform(f.at, 0.0, Vector2(k, k))
		Kit.write(self, f.text, Kit.BIG, f.size, Vector2.ZERO, Color(f.color, a), HORIZONTAL_ALIGNMENT_CENTER, 3.5, Color(Paint.INK, a))
		draw_set_transform(Vector2.ZERO)
	_draw_shout()
	if _hurt > 0.01:
		# A red edge, stronger towards the corners, when people fall.
		var c := Color(Paint.RED, _hurt * 0.5)
		var n := Color(Paint.RED, 0.0)
		var e := 46.0
		draw_polygon([Vector2(0, 0), Vector2(e, 0), Vector2(e, size.y), Vector2(0, size.y)], [c, n, n, c])
		draw_polygon([Vector2(size.x, 0), Vector2(size.x - e, 0), Vector2(size.x - e, size.y), Vector2(size.x, size.y)], [c, n, n, c])
		draw_polygon([Vector2(0, size.y), Vector2(size.x, size.y), Vector2(size.x, size.y - e), Vector2(0, size.y - e)], [c, c, n, n])


func _draw_top() -> void:
	var y := top()
	var tag := Rect2(12, y, 112, 40)
	Kit.slab(self, tag, Paint.KRAFT, Kit.KRAFT, 8.0, 3.0, 3.0)
	Kit.write(self, "WAVE %d" % battle.wave, Kit.STENCIL, 23.0, tag.get_center(), Paint.INK)
	# Coins, right of the middle.
	var plate := Rect2(size.x - 12 - 44 - 8 - 72, y + 4, 72, 32)
	Kit.plate(self, plate, Color(Paint.INK, 0.78), 16)
	Kit.coin(self, Vector2(plate.position.x + 17, plate.get_center().y), 12.0)
	Kit.write(self, str(roundi(_coins_shown)), Kit.HEAD, 22.0, Vector2(plate.position.x + 48, plate.get_center().y), Color.WHITE)
	# How much of the wave is still to come: a van on its way along a line.
	var from := tag.end.x + 14.0
	var to := plate.position.x - 14.0
	if to - from > 40.0 and not battle.boss:
		var mid := y + 21.0
		var u := clampf(battle.time / _length, 0.0, 1.0)
		Kit.plate(self, Rect2(from, mid - 4, to - from, 8), Color(Paint.INK, 0.72), 4)
		Kit.plate(self, Rect2(from + 2, mid - 2, maxf((to - from - 4) * u, 4), 4), Paint.YELLOW, 2)
		var at := Vector2(lerpf(from + 6, to - 6, u), mid - 5 - absf(sin(_t * 9.0)) * 1.4)
		_van(at)


func _van(at: Vector2) -> void:
	Kit.plate(self, Rect2(at.x - 13, at.y - 13, 26, 17), Paint.INK, 4)
	Kit.plate(self, Rect2(at.x - 11, at.y - 11, 14, 12), Paint.KRAFT, 2)
	Kit.plate(self, Rect2(at.x + 4, at.y - 8, 7, 9), Paint.BLUE, 2)
	for x: float in [-6.0, 7.0]:
		draw_circle(at + Vector2(x, 5), 4.4, Paint.INK, true, -1, true)
		draw_circle(at + Vector2(x, 5), 1.7, Paint.PAPER, true, -1, true)


## Something on its way from the road to a belt. The belt shows it once it has landed.
func fly(id: String, side: String, from: Vector2) -> void:
	_flights.append({id = id, side = side, from = from, t = 0.0})
	_follow(0.0)
	for name_: String in (["them"] if side == "them" else ["you", "spare"]):
		for s: Slot in _slots[name_]:
			if s.id == id:
				s.wait = FLIGHT


## Keeps the shown parcels up with the real belts.
func _follow(dt: float) -> void:
	if not is_same(_told_at, battle.you):
		_told_at = battle.you
		_told = {you = battle.counted("you"), them = battle.counted("them")}
	for side: String in _slots:
		var real: Array = {you = battle.belt, them = battle.theirs, spare = battle.spare}[side]
		var shown: Array = _slots[side]
		for i in range(shown.size() - 1, -1, -1):
			var s: Slot = shown[i]
			if Belts.find(real, s.id) < 0:
				_drops.append({id = s.id, at = _tile(side, s.at).get_center(), v = Vector2(randf_range(-50, 50), -170), t = 0.0})
				shown.remove_at(i)
		for i in real.size():
			var p: Dictionary = real[i]
			var s: Slot = null
			for q: Slot in shown:
				if q.id == p.id:
					s = q
			if s == null:
				s = Slot.new()
				s.id = p.id
				s.at = i
				s.lv = p.lv
				s.pop = 1.0
				shown.append(s)
			var told: Dictionary = _told["them" if side == "them" else "you"].get(p.id, {})  # empty for what a thief has taken
			var plus: int = told.get("plus", 0)
			var of: String = told.get("of", "")
			if s.wait > 0.0:
				s.wait -= dt
				if s.wait <= 0.0:
					s.pop = 1.0
			elif s.lv != p.lv or s.plus != plus or s.of != of:
				s.lv = p.lv
				s.plus = plus
				s.of = of
				s.pop = 1.0
			s.at = lerpf(s.at, i, 1.0 - exp(-11.0 * dt))
			s.pop = move_toward(s.pop, 0.0, dt * 2.6)


## Where a parcel is on the belt of that side, for whoever wants to point at it.
func place_of(side: String, id: String) -> Vector2:
	for name_: String in ([side, "spare"] if side == "you" else [side]):
		for s: Slot in _slots[name_]:
			if s.id == id:
				return _tile(name_, s.at).get_center()
	return _tile(side, 0.0).get_center()


func _places(side: String) -> int:
	match side:
		"them": return maxi(run.their_places(), battle.theirs.size())
		"spare": return battle.spare.size()
	return maxi(run.places, battle.belt.size())


## Long belts wrap into two rows, so that the tiles stay large enough to recognise.
func _per_row(n: int) -> int:
	return n if n <= 5 else (n + 1) / 2


func _rows(n: int) -> int:
	return 1 if n <= 5 else 2


func _step() -> float:
	return minf(BELT + 2.0, (size.x - 60.0) / float(_per_row(_places("them")) + _per_row(_places("you"))))


func _belt_box(side: String) -> Rect2:
	var y := top() + 50.0
	var n := _places(side)
	if side == "spare":
		y += _rows(_places("you")) * _step() + 12.0
	var w := _per_row(n) * _step() + 6.0
	return Rect2(12.0 if side == "them" else size.x - 12.0 - w, y, w, _rows(n) * _step() + 6.0)


## Where the belts end.
func belts_bottom() -> float:
	return maxf(_belt_box("them").end.y, _belt_box("spare" if not battle.spare.is_empty() else "you").end.y)


func _tile(side: String, at: float) -> Rect2:
	var r := _belt_box(side)
	var step := _step()
	var row := _per_row(_places(side))
	var line := clampi(int(at + 0.5) / maxi(row, 1), 0, 1)
	return Rect2(r.position.x + 4 + (at - line * row) * step, r.position.y + 3 + line * step, step - 2.0, step - 2.0)


func _draw_belts() -> void:
	for side: String in ["them", "you", "spare"]:
		var n := _places(side)
		if n == 0:
			continue
		var r := _belt_box(side)
		Kit.plate(self, r, Color(Paint.INK, 0.72), 9)
		if side != "spare":
			# During a Mix-Up everything on their belt is yours, and it looks it.
			var owner_ := "you" if battle.borrowed else side
			if battle.borrowed and side == "them":
				Kit.plate(self, r.grow(3.0 + sin(_t * 9.0)), Paint.BLUE, 11)
				Kit.plate(self, r, Color(Paint.INK, 0.72), 9)
			Kit.plate(self, Rect2(r.position.x + 6, r.end.y - 3, r.size.x - 12, 3), Kit.side_color(owner_), 1.5)
		for i in n:
			Kit.plate(self, _tile(side, i).grow(-1), Color(1, 1, 1, 0.10), 6)
		for s: Slot in _slots[side]:
			if s.wait > 0.0 and s.pop <= 0.0 and s.lv == 1 and _flights.any(func(f: Dictionary) -> bool: return f.id == s.id):
				continue
			_draw_tile(s, _tile(side, s.at), side == "you" and battle.taken.has(s.id))
	for d: Dictionary in _drops:
		var a := 1.0 - smoothstep(0.5, 0.9, d.t)
		draw_set_transform(d.at, d.t * 4.0)
		draw_texture_rect(Kit.icon(d.id), Rect2(-13, -13, 26, 26), false, Color(1, 1, 1, a))
		draw_set_transform(Vector2.ZERO)
	for f: Dictionary in _flights:
		var u: float = clampf(f.t / FLIGHT, 0.0, 1.0)
		var to := place_of(f.side, f.id)
		var e := u * u * (3.0 - 2.0 * u)
		var at: Vector2 = (f.from as Vector2).lerp(to, e) + Vector2(0, -60.0 * sin(u * PI))
		var s := lerpf(74.0, 28.0, e) * (1.0 + 0.3 * sin(minf(u * 5.0, 1.0) * PI))
		var c := Rect2(at - Vector2.ONE * s * 0.5, Vector2.ONE * s)
		Kit.plate(self, c.grow(3), Paint.INK, 9)
		Kit.plate(self, c, Kit.side_color(f.side), 7)
		Kit.plate(self, c.grow(-3), Paint.KRAFT_LIGHT, 6)
		draw_texture_rect(Kit.icon(f.id), c.grow(-4), false)


func _draw_tile(s: Slot, c: Rect2, gone: bool) -> void:
	if s.pop > 0.0:
		c = c.grow(9.0 * s.pop * s.pop)
	Kit.plate(self, c, (Paint.KRAFT_LIGHT if not gone else Color(Paint.RED, 0.8)).lerp(Color.WHITE, s.pop), 6)
	Kit.parcel(self, s.id, c.grow(-1), s.of, Color(1, 1, 1, 0.25 if gone else 1.0))
	if s.lv + s.plus > 1:
		Kit.copies(self, Vector2(c.end.x, c.position.y), c.size.x, s.lv, s.plus)


func _draw_boss() -> void:
	var y := belts_bottom() + 8.0
	var r := Rect2(24, y + 19, size.x - 48, 20)
	Kit.write(self, battle.plan.name.to_upper(), Kit.STENCIL, 21.0, Vector2(size.x * 0.5, y + 5), Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, 7.0)
	Kit.plate(self, r, Paint.INK, 10)
	var inner := r.grow(-3)
	Kit.plate(self, inner, Color("5a2430"), 7)
	Kit.plate(self, Rect2(inner.position, Vector2(maxf(inner.size.x * _boss_shown, 8), inner.size.y)), Paint.RED, 7)
	Kit.plate(self, Rect2(inner.position + Vector2(4, 2), Vector2(maxf(inner.size.x * _boss_shown - 8, 0), 3)), Color(1, 1, 1, 0.3), 1.5)


func _draw_chaos() -> void:
	var c := chaos_center()
	var on := battle.chaos_t > 0.0
	var full := battle.can_chaos()
	var k := 1.0 + (0.05 * sin(_t * 8.0) if full else 0.0)
	var u := battle.meter if not on else battle.chaos_t / battle.chaos_len
	draw_set_transform(c, 0.0, Vector2(k, k))
	if full:
		for i in 12:
			var a := i * TAU / 12.0 + _t * 0.7
			var d := Vector2(cos(a), sin(a))
			var n := d.orthogonal() * 7.0
			draw_colored_polygon(PackedVector2Array([d * 40.0 - n, d * (56.0 + 5.0 * sin(_t * 9.0 + i)), d * 40.0 + n]), Color(Paint.YELLOW, 0.95))
	draw_circle(Vector2(0, 3), 41, Color(Paint.INK, 0.9), true, -1, true)
	draw_circle(Vector2.ZERO, 41, Paint.INK, true, -1, true)
	draw_circle(Vector2.ZERO, 37, Color("5b4a3a") if not full else Paint.RED, true, -1, true)
	if not full and u > 0.0:
		# Fills like a jar, from below.
		var pts := PackedVector2Array()
		var h := lerpf(37.0, -37.0, clampf(u, 0.0, 1.0))
		var from := asin(clampf(h / 37.0, -1.0, 1.0))
		for i in 25:
			var a := lerpf(from, PI - from, i / 24.0)
			pts.append(Vector2(cos(a), sin(a)) * 37.0)
		if pts.size() > 2 and u > 0.02:
			draw_colored_polygon(pts, Paint.ORANGE if not on else Paint.YELLOW)
	for half: float in [0.0, PI]:  # a ring that makes room for the word
		draw_arc(Vector2.ZERO, 30, half + 0.42, half + PI - 0.42, 20, Color(1, 1, 1, 0.22), 2.0, true)
	var ink := Color.WHITE if full or u > 0.35 else Color(1, 1, 1, 0.55)
	Kit.write(self, "SPECIAL", Kit.STENCIL, 16.0, Vector2.ZERO, ink)
	if full and App.keys_used:
		Kit.write(self, "SPACE", Kit.HEAD, 15.0, Vector2(0, -52), Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, 4.0)
	draw_set_transform(Vector2.ZERO)


func _draw_hints() -> void:
	var show_ := clampf(_hint, 0.0, 1.0)
	for side: int in [-1, 1]:
		var a := maxf(show_ * (0.55 + 0.45 * sin(_t * 5.0 + side)), 0.30 if held == side else 0.0)
		if a <= 0.01:
			continue
		var c := Vector2(size.x * (0.5 + side * (0.33 if size.x < size.y else 0.24)), size.y - maxf(App.insets.w, 14.0) - 70.0)
		draw_circle(c, 34, Color(Paint.INK, 0.45 * a), true, -1, true)
		draw_arc(c, 34, 0, TAU, 40, Color(1, 1, 1, 0.8 * a), 3.0, true)
		Glyph.draw(self, "left" if side < 0 else "right", c, 34, Color(1, 1, 1, a))


func _draw_ribbons() -> void:
	var y := size.y * 0.27
	for r: Dictionary in _ribbons:
		var blue: bool = r.side == "you"
		var u: float = r.t
		var slide := 1.0 - smoothstep(0.0, 0.18, u) + smoothstep(1.65, 1.9, u)
		var w := 236.0
		var x := (size.x - w - 10.0 + slide * (w + 30.0)) if blue else (10.0 - slide * (w + 30.0))
		var c := Rect2(x, y, w, 54)
		Kit.slab(self, c, Kit.side_color(r.side), null, 10.0, 3.0, 4.0)
		var tile := Rect2(c.position + Vector2(7, 7), Vector2(40, 40))
		Kit.plate(self, tile, Paint.KRAFT_LIGHT, 7)
		draw_texture_rect(Kit.icon(r.id), tile, false)
		Kit.write(self, r.top, Kit.SUB, 15.0, Vector2(c.position.x + 56, y + 16), Color(1, 1, 1, 0.85), HORIZONTAL_ALIGNMENT_LEFT)
		Kit.write(self, r.name, Kit.HEAD, 23.0, Vector2(c.position.x + 56, y + 35), Color.WHITE, HORIZONTAL_ALIGNMENT_LEFT)
		y += 62.0


func _draw_shout() -> void:
	if _shout.is_empty():
		return
	var u: float = _shout.t
	var out: float = _shout.life - 0.25
	var k := lerpf(2.4, 1.0, 1.0 - pow(1.0 - clampf(u / 0.16, 0.0, 1.0), 3.0)) * (1.0 + 0.25 * smoothstep(out, _shout.life, u))
	var a := smoothstep(0.0, 0.08, u) * (1.0 - smoothstep(out, _shout.life, u))
	var c := Vector2(size.x * 0.5, size.y * 0.40)
	var lines := String(_shout.text).split("\n")
	var s := 58.0
	for l in lines:
		s = minf(s, 58.0 * (size.x - 36.0) / Kit.BIG.get_string_size(l, HORIZONTAL_ALIGNMENT_LEFT, -1, 58).x)
	var step := s * 1.02
	var first := (lines.size() - 1) * -0.5 * step
	draw_set_transform(c, -0.06, Vector2(k, k))
	for i in lines.size():
		Kit.write(self, lines[i], Kit.BIG, s, Vector2(0, first + i * step + 5), Color(Paint.INK, a * 0.6), HORIZONTAL_ALIGNMENT_CENTER, 8.0, Color(Paint.INK, a * 0.6))
	for i in lines.size():
		Kit.write(self, lines[i], Kit.BIG, s, Vector2(0, first + i * step), Color(_shout.color, a), HORIZONTAL_ALIGNMENT_CENTER, 7.0, Color(Paint.INK, a))
	if _shout.sub != "":
		Kit.write(self, _shout.sub, Kit.HEAD, 23.0, Vector2(0, s * 0.82 - first), Color(1, 1, 1, a), HORIZONTAL_ALIGNMENT_CENTER, 4.0, Color(Paint.INK, a))
	draw_set_transform(Vector2.ZERO)
