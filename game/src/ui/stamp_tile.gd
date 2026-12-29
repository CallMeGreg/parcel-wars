class_name StampTile
extends Control
## A postage stamp: perforated edge, one colour of paper, one printed picture.

signal tapped(tile: StampTile)

const ART := {
	headcount = ["captain_pip", "2f7cff"], allowance = ["party", "35b56a"], sure_shot = ["marksman", "f8463b"], light_feet = ["captain_dash", "22b3b0"],
	quick_hands = ["gloves", "8a5cf0"], welcome = ["flyers", "ff8a1f"], opener = ["empty", "2f7cff"], skeet = ["chopper", "f8463b"],
	regular = ["coffee", "ad7a43"], haggler = ["offers", "35b56a"], overtime = ["fireworks", "ff6fa8"], tips = ["jumbo", "ffb41f"],
	last_stand = ["captain_moose", "f8463b"], deep_breath = ["ice", "22b3b0"], big_game = ["goose", "8a5cf0"], long_reach = ["megaphone", "ff8a1f"],
	junk_mail = ["empty", "ad7a43"], fine_print = ["chain", "2f7cff"], spare_strap = ["bandage", "35b56a"], inside_man = ["captain_mix", "1b2340"],
	bubble_wrap = ["dolls", "ff6fa8"], box_fort = ["bricks", "f8463b"], recycling = ["mirror", "35b56a"], red_tape = ["sticker", "b8241f"],
}

var id := ""
var lv := 0
var chosen := false:
	set(v):
		chosen = v
		queue_redraw()
var _pic: TextureRect  ## only a stamp that is there has a picture
var _down := false
var _press_at := Vector2.ZERO


static func make(id_: String, lv_: int, w: float, on_tap := Callable()) -> StampTile:
	var s := StampTile.new()
	s.id = id_
	s.lv = lv_
	s.custom_minimum_size = Vector2(w, w * 1.2)
	if on_tap.is_valid():
		s.tapped.connect(on_tap)
	else:
		s.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return s


func _ready() -> void:
	if id == "" or lv <= 0:
		return
	_pic = TextureRect.new()
	_pic.texture = Kit.icon(ART[id][0])
	_pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var m := ShaderMaterial.new()
	m.shader = preload("res://shaders/stamp.gdshader")
	m.set_shader_parameter("dark", Color(ART[id][1]).darkened(0.55))
	_pic.material = m
	add_child(_pic)
	resized.connect(_fit)
	_fit()


func _fit() -> void:
	var w := size.x
	_pic.position = Vector2(w * 0.17, w * 0.16)
	_pic.size = Vector2(w * 0.66, w * 0.66)


func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		if e.pressed:
			_down = true
			_press_at = e.global_position
		elif _down:
			_down = false
			if _press_at.distance_to(e.global_position) < 18.0:
				App.play("tap")
				tapped.emit(self)


func _draw() -> void:
	var w := size.x
	var h := w * 1.2
	var r := Rect2(0, 0, w, h)
	if id == "" or lv <= 0:
		# A place with nothing on it.
		var box := StyleBoxFlat.new()
		box.bg_color = Color(Paint.INK, 0.05)
		box.border_color = Color(Paint.INK, 0.30)
		box.set_border_width_all(2)
		box.set_corner_radius_all(4)
		draw_style_box(box, r.grow(-2))
		if id != "":
			Kit.write(self, "?", Kit.HEAD, w * 0.42 / Kit.text_scale, r.get_center(), Color(Paint.INK, 0.35))
		else:
			Glyph.draw(self, "plus", r.get_center(), w * 0.34, Color(Paint.INK, 0.35))
		return
	if chosen:
		Kit.plate(self, r.grow(5), Paint.YELLOW, 8)
	draw_rect(Rect2(2, 3, w, h), Color(Paint.INK, 0.35))
	draw_rect(r, Color("fffaf0"))
	# Perforation: bites along every edge, in the colour of what is behind it.
	var bite := w * 0.034
	var hole := Color("e6d3ab") if not chosen else Paint.YELLOW
	var nx := 11
	var ny := 13
	for k in nx + 1:
		for y: float in [0.0, h]:
			draw_circle(Vector2(w * k / nx, y), bite, hole, true, -1, true)
	for k in ny + 1:
		for x: float in [0.0, w]:
			draw_circle(Vector2(x, h * k / ny), bite, hole, true, -1, true)
	var c := Color(ART[id][1])
	var inner := Rect2(w * 0.09, w * 0.09, w * 0.82, h - w * 0.18)
	draw_rect(inner, c.lerp(Color("fffaf0"), 0.45))
	draw_rect(Rect2(inner.position.x, inner.end.y - w * 0.22, inner.size.x, w * 0.22), c)
	for n in lv:
		var p := Vector2(inner.get_center().x + (n - (lv - 1) * 0.5) * w * 0.17, inner.end.y - w * 0.11)
		draw_colored_polygon(Glyph._shift(Array(Toy.star(5, 0.48, 0.21)).map(func(v: Vector2) -> Vector2: return Vector2(v.x, -v.y)), p, w * 0.17), Color.WHITE)


## The round date stamp that makes it valid.
static func postmark(on: CanvasItem, at: Vector2, r: float, text: String, turn := -0.3) -> void:
	on.draw_set_transform(at, turn)
	var c := Color(Paint.INK, 0.62)
	on.draw_arc(Vector2.ZERO, r, 0, TAU, 48, c, 2.5, true)
	on.draw_arc(Vector2.ZERO, r * 0.66, 0, TAU, 40, c, 1.6, true)
	Kit.write(on, text, Kit.MONO, r * 0.36 / Kit.text_scale, Vector2.ZERO, c)
	for k in 4:
		var y := (k - 1.5) * r * 0.36
		var pts := PackedVector2Array()
		for i in 14:
			pts.append(Vector2(r * 1.1 + i * r * 0.17, y + sin(i * 1.1) * r * 0.07))
		on.draw_polyline(pts, c, 2.0, true)
	on.draw_set_transform(Vector2.ZERO)
