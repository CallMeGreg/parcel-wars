class_name Hud
extends Control
## Everything over the road during a wave. Reads the battle, never touches it.

const BELT := 30.0

var battle: Battle
var run: Run
var pause_button: Btn
var _ribbons: Array = []  ## {top, name, id, side, t}
var _floats: Array = []  ## {text, at, v, t, color, size}
var _shout := {}  ## {text, sub, t, color}
var _t := 0.0
var _coins_shown := 0.0
var _boss_shown := 1.0
var _ready_t := 0.0
var _hint := 0.0  ## how strongly the hold hints show
var _length := 40.0
var _hurt := 0.0
var held := 0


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
	_hint = move_toward(_hint, 0.0, dt * 0.5)
	_hurt = move_toward(_hurt, 0.0, dt * 2.2)
	queue_redraw()


# --- what can be said ---------------------------------------------------------------------------------------------------------------

func ribbon(top_line: String, id: String, side: String) -> void:
	_ribbons.append({top = top_line, name = Content.PARCELS[id].name, id = id, side = side, t = 0.0})


func say(text: String, at: Vector2, color := Color.WHITE, font_size := 26.0, up := -90.0) -> void:
	_floats.append({text = text, at = at, v = Vector2(randf_range(-12, 12), up), t = 0.0, color = color, size = font_size})


func shout(text: String, sub := "", color := Color.WHITE, life := 1.5) -> void:
	_shout = {text = text, sub = sub, t = 0.0, color = color, life = life}


func hurt() -> void:
	_hurt = minf(_hurt + 0.34, 1.0)


func show_hints() -> void:
	_hint = 3.0


func chaos_center() -> Vector2:
	return Vector2(size.x * 0.5, size.y - maxf(App.insets.w, 14.0) - 50.0)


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
		Kit.write(self, f.text, Kit.BIG, f.size / Kit.text_scale, Vector2.ZERO, Color(f.color, a), HORIZONTAL_ALIGNMENT_CENTER, 3.5, Color(Paint.INK, a))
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
	Kit.write(self, "WAVE %d" % battle.wave, Kit.STENCIL, 23.0 / Kit.text_scale, tag.get_center(), Paint.INK)
	# Coins, right of the middle.
	var plate := Rect2(size.x - 12 - 44 - 8 - 72, y + 4, 72, 32)
	Kit.plate(self, plate, Color(Paint.INK, 0.78), 16)
	Kit.coin(self, Vector2(plate.position.x + 17, plate.get_center().y), 12.0)
	Kit.write(self, str(roundi(_coins_shown)), Kit.HEAD, 22.0 / Kit.text_scale, Vector2(plate.position.x + 48, plate.get_center().y), Color.WHITE)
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


func _draw_belts() -> void:
	var y := top() + 50.0
	_belt(run.theirs, 12.0, y, "them", maxi(run.their_places(), Belts.used(run.theirs, run.junk())))
	var n := maxi(run.places, run.belt.size())
	_belt(run.belt, size.x - 12.0 - _belt_width(n), y, "you", n)


func _belt_width(n: int) -> float:
	return n * _step(n) + 6.0


## Belts get tighter when they are long, so that both always fit side by side.
func _step(n: int) -> float:
	return minf(BELT + 2.0, (size.x * 0.5 - 24.0) / maxf(n, 1.0))


func _belt(parcels: Array, x: float, y: float, side: String, n: int) -> void:
	var step := _step(n)
	var s := step - 2.0
	var r := Rect2(x, y, n * step + 6.0, s + 8.0)
	Kit.plate(self, r, Color(Paint.INK, 0.72), 9)
	Kit.plate(self, Rect2(r.position.x + 6, r.end.y - 3, r.size.x - 12, 3), Kit.side_color(side), 1.5)
	for i in n:
		var c := Rect2(x + 4 + i * step, y + 3, s, s)
		if i >= parcels.size():
			Kit.plate(self, c.grow(-1), Color(1, 1, 1, 0.10), 6)
			continue
		var p: Dictionary = parcels[i]
		var gone: bool = side == "you" and battle.taken.has(p.id)
		Kit.plate(self, c, Paint.KRAFT_LIGHT if not gone else Color(Paint.RED, 0.8), 6)
		draw_texture_rect(Kit.icon(p.id), c.grow(-1), false, Color(1, 1, 1, 0.25 if gone else 1.0))
		for k in (int(p.lv) if p.lv > 1 else 0):
			draw_circle(Vector2(c.end.x - 4 - k * 6, c.position.y + 4), 3.2, Paint.INK, true, -1, true)
			draw_circle(Vector2(c.end.x - 4 - k * 6, c.position.y + 4), 2.2, Paint.YELLOW, true, -1, true)


func _draw_boss() -> void:
	var y := top() + 96.0
	var r := Rect2(24, y + 18, size.x - 48, 20)
	Kit.write(self, battle.plan.name.to_upper(), Kit.STENCIL, 19.0 / Kit.text_scale, Vector2(size.x * 0.5, y + 7), Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, 3.0)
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
	draw_arc(Vector2.ZERO, 30, 0, TAU, 40, Color(1, 1, 1, 0.22), 2.0, true)
	var ink := Color.WHITE if full or u > 0.35 else Color(1, 1, 1, 0.55)
	Kit.write(self, "TOTAL", Kit.STENCIL, 13.0 / Kit.text_scale, Vector2(0, -9), ink)
	Kit.write(self, "CHAOS", Kit.STENCIL, 19.0 / Kit.text_scale, Vector2(0, 7), ink)
	draw_set_transform(Vector2.ZERO)


func _draw_hints() -> void:
	var show_ := clampf(_hint, 0.0, 1.0)
	for side: int in [-1, 1]:
		var a := maxf(show_ * (0.55 + 0.45 * sin(_t * 5.0 + side)), 0.30 if held == side else 0.0)
		if a <= 0.01:
			continue
		var c := Vector2(size.x * (0.5 + side * 0.33), size.y - maxf(App.insets.w, 14.0) - 70.0)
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
		Kit.write(self, r.top, Kit.SUB, 15.0 / Kit.text_scale, Vector2(c.position.x + 56, y + 16), Color(1, 1, 1, 0.85), HORIZONTAL_ALIGNMENT_LEFT)
		Kit.write(self, r.name, Kit.HEAD, 23.0 / Kit.text_scale, Vector2(c.position.x + 56, y + 35), Color.WHITE, HORIZONTAL_ALIGNMENT_LEFT)
		y += 62.0


func _draw_shout() -> void:
	if _shout.is_empty():
		return
	var u: float = _shout.t
	var out: float = _shout.life - 0.25
	var k := lerpf(2.4, 1.0, 1.0 - pow(1.0 - clampf(u / 0.16, 0.0, 1.0), 3.0)) * (1.0 + 0.25 * smoothstep(out, _shout.life, u))
	var a := smoothstep(0.0, 0.08, u) * (1.0 - smoothstep(out, _shout.life, u))
	var c := Vector2(size.x * 0.5, size.y * 0.40)
	var s := 58.0
	var w := Kit.BIG.get_string_size(_shout.text, HORIZONTAL_ALIGNMENT_LEFT, -1, int(s)).x
	s *= minf(1.0, (size.x - 36.0) / w)
	draw_set_transform(c, -0.06, Vector2(k, k))
	Kit.write(self, _shout.text, Kit.BIG, s / Kit.text_scale, Vector2(0, 5), Color(Paint.INK, a * 0.6), HORIZONTAL_ALIGNMENT_CENTER, 8.0, Color(Paint.INK, a * 0.6))
	Kit.write(self, _shout.text, Kit.BIG, s / Kit.text_scale, Vector2.ZERO, Color(_shout.color, a), HORIZONTAL_ALIGNMENT_CENTER, 7.0, Color(Paint.INK, a))
	if _shout.sub != "":
		Kit.write(self, _shout.sub, Kit.HEAD, 23.0 / Kit.text_scale, Vector2(0, s * 0.82), Color(1, 1, 1, a), HORIZONTAL_ALIGNMENT_CENTER, 4.0, Color(Paint.INK, a))
	draw_set_transform(Vector2.ZERO)
