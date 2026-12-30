class_name Btn
extends Control
## A thick sticker that can be pressed. Kinds: blue (do it), paper (anything else), red (careful), gold (costs coins).

signal pressed

const FACE := {
	blue = [Color("2f7cff"), Color("1c4fc4"), Color.WHITE], paper = [Color("fff7e8"), Color("d9c8a6"), Color("1b2340")],
	red = [Color("f8463b"), Color("b8241f"), Color.WHITE], gold = [Color("ffc928"), Color("d18a12"), Color("1b2340")],
	kraft = [Color("e9c893"), Color("ad7a43"), Color("1b2340")],
}

var text := "":
	set(v):
		text = v
		_fit()
var kind := "paper":
	set(v):
		kind = v
		queue_redraw()
var price := -1:  ## shown with a coin; -1 for none
	set(v):
		price = v
		_fit()
var glyph := "":  ## a drawn sign instead of or before the text: pause, back, gear, left, right, close, book, stamp, play
	set(v):
		glyph = v
		_fit()
var font_size := 20.0
var sound := "tap"
var disabled := false:
	set(v):
		disabled = v
		queue_redraw()
var badge := 0:
	set(v):
		badge = v
		queue_redraw()
var pulse := false:
	set(v):
		pulse = v
		set_process(v or glow.a > 0.0)
		queue_redraw()
var glow := Color.TRANSPARENT:  ## a soft light round it while it can be pressed, for what isn't always there
	set(v):
		glow = v
		set_process(pulse or v.a > 0.0)
		queue_redraw()
var _down := false
var _finger := -1
var _t := 0.0


static func make(text_: String, kind_ := "paper", font_size_ := 20.0, action := Callable()) -> Btn:
	var b := Btn.new()
	b.font_size = font_size_
	b.kind = kind_
	b.text = text_
	if action.is_valid():
		b.pressed.connect(action)
	return b


static func sign_(glyph_: String, action := Callable(), side := 44.0, kind_ := "paper") -> Btn:
	var b := Btn.new()
	b.glyph = glyph_
	b.kind = kind_
	b.custom_minimum_size = Vector2(side, side)
	if action.is_valid():
		b.pressed.connect(action)
	return b


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	focus_mode = Control.FOCUS_ALL
	set_process(false)


func _ready() -> void:
	focus_entered.connect(queue_redraw)
	focus_exited.connect(queue_redraw)
	_fit()


func _process(dt: float) -> void:
	_t += dt
	queue_redraw()


func _fit() -> void:
	var s := roundi(font_size)
	var w := 0.0
	if text != "":
		w += Kit.HEAD.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, s).x
	if glyph != "":
		w += s * 1.05 + (6.0 if text != "" else 0.0)
	if price >= 0:
		w += Kit.HEAD.get_string_size(str(price), HORIZONTAL_ALIGNMENT_LEFT, -1, s).x + s * 0.95 + (10.0 if text != "" else 0.0)
	if text != "" or price >= 0:
		custom_minimum_size = Vector2(maxf(custom_minimum_size.x, w + s * 1.25), maxf(custom_minimum_size.y, s * 1.9))
	queue_redraw()


func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		accept_event()
		if e.pressed:
			_press(true)
		elif _down:
			var inside := Rect2(Vector2.ZERO, size).grow(14.0).has_point(e.position)
			_press(false)
			if inside:
				_fire()
	elif e is InputEventMouseMotion and _down:
		if not Rect2(Vector2.ZERO, size).grow(22.0).has_point(e.position):
			_press(false)
	elif e.is_action_pressed("ui_accept"):
		accept_event()
		_fire()


func _press(on: bool) -> void:
	_down = on
	queue_redraw()


func _fire() -> void:
	if disabled:
		App.play("no")
		return
	App.play(sound)
	App.buzz("light")
	pressed.emit()


func _draw() -> void:
	var face: Array = FACE[kind]
	var main: Color = face[0]
	var edge: Color = face[1]
	var ink: Color = face[2]
	if disabled:
		main = main.lerp(Color("c9bda6"), 0.75)
		edge = edge.lerp(Color("a89c86"), 0.75)
		ink = Color(Paint.INK, 0.45)
	var lip := 5.0
	var push := lip - 1.0 if _down and not disabled else 0.0
	var r := Rect2(0, push, size.x, size.y - lip)
	if pulse and not disabled:
		var k := 0.5 + 0.5 * sin(_t * 5.0)
		Kit.plate(self, Rect2(Vector2.ZERO, size).grow(3.0 + 3.0 * k), Color(1.0, 0.85, 0.3, 0.55 * k + 0.15), 15.0)
	if glow.a > 0.0 and not disabled:
		var k := 0.5 + 0.5 * sin(_t * 3.0)
		var light := StyleBoxFlat.new()
		light.bg_color = glow
		light.set_corner_radius_all(12)
		light.shadow_color = Color(glow, 0.5 + 0.4 * k)
		light.shadow_size = 10
		draw_style_box(light, Rect2(Vector2.ZERO, size).grow(1.0 + k))
	var radius := minf(11.0, r.size.y * 0.5)
	# Body with a lower lip, all inside one outline.
	Kit.plate(self, Rect2(0, push, size.x, size.y - push), Paint.INK, radius + 1.0)
	Kit.plate(self, Rect2(3, push + 3, size.x - 6, size.y - push - 6), edge, radius - 2.0)
	Kit.plate(self, Rect2(3, push + 3, size.x - 6, r.size.y - 6), main, radius - 2.0)
	Kit.plate(self, Rect2(7, push + 5, size.x - 14, 3), Color(1, 1, 1, 0.28), 1.5)
	if has_focus() and App.keys_used:
		var box := StyleBoxFlat.new()
		box.draw_center = false
		box.set_border_width_all(3)
		box.border_color = Paint.YELLOW
		box.set_corner_radius_all(int(radius) + 4)
		draw_style_box(box, Rect2(Vector2.ZERO, size).grow(4.0))
	var s := roundf(font_size)
	var mid := r.get_center()
	if text == "" and price < 0:
		Glyph.draw(self, glyph, mid, minf(r.size.x, r.size.y) * 0.52, ink)
	else:
		var w_text := Kit.HEAD.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, int(s)).x if text != "" else 0.0
		var w_price := Kit.HEAD.get_string_size(str(price), HORIZONTAL_ALIGNMENT_LEFT, -1, int(s)).x + s * 0.95 if price >= 0 else 0.0
		var w_glyph := s * 1.05 + 6.0 if glyph != "" else 0.0
		var gap := 10.0 if text != "" and price >= 0 else 0.0
		var x := mid.x - (w_text + w_price + w_glyph + gap) * 0.5
		if glyph != "":
			Glyph.draw(self, glyph, Vector2(x + s * 0.5, mid.y), s * 0.95, ink)
			x += w_glyph
		if text != "":
			Kit.write(self, text, Kit.HEAD, font_size, Vector2(x, mid.y), ink, HORIZONTAL_ALIGNMENT_LEFT)
			x += w_text + gap
		if price >= 0:
			Kit.coin(self, Vector2(x + s * 0.40, mid.y), s * 0.42)
			Kit.write(self, str(price), Kit.HEAD, font_size, Vector2(x + s * 0.95, mid.y), ink, HORIZONTAL_ALIGNMENT_LEFT)
	if badge > 0:
		var c := Vector2(size.x - 7, push + 6)
		draw_circle(c, 12, Paint.INK, true, -1, true)
		draw_circle(c, 9.5, Paint.RED, true, -1, true)
		Kit.write(self, str(badge), Kit.HEAD, 14, c, Color.WHITE)
