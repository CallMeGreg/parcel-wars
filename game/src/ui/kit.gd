class_name Kit
## The stationery the interface is made of: fonts, sizes, colours and a few drawing helpers.

const STENCIL := preload("res://assets/fonts/SairaStencilOne-Regular.ttf")
const BIG := preload("res://assets/fonts/BowlbyOne-Regular.ttf")
const HEAD := preload("res://assets/fonts/BarlowCondensed-ExtraBold.ttf")
const SUB := preload("res://assets/fonts/BarlowCondensed-SemiBold.ttf")
const TEXT := preload("res://assets/fonts/Barlow-Medium.ttf")
const BOLD := preload("res://assets/fonts/Barlow-SemiBold.ttf")
const MONO := preload("res://assets/fonts/SpaceMono-Bold.ttf")

const KRAFT := preload("res://assets/art/kraft.png")
const PAPER := preload("res://assets/art/paper.png")
const TAPE := preload("res://assets/art/tape.png")
const WEAR := preload("res://assets/art/wear.png")

const LINE := 3.0  ## the ink outline of everything


static func label(text: String, font: Font, n: float, color := Paint.INK, align := HORIZONTAL_ALIGNMENT_LEFT) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_override("font", font)
	l.add_theme_font_size_override("font_size", roundi(n))
	l.add_theme_color_override("font_color", color)
	l.horizontal_alignment = align
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


## A label that breaks lines.
static func words(text: String, font: Font, n: float, color := Paint.INK, align := HORIZONTAL_ALIGNMENT_LEFT) -> Label:
	var l := label(text, font, n, color, align)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_constant_override("line_spacing", -1)
	return l


static func column(gap := 8, align := BoxContainer.ALIGNMENT_BEGIN) -> VBoxContainer:
	var b := VBoxContainer.new()
	b.add_theme_constant_override("separation", gap)
	b.alignment = align
	b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return b


static func row(gap := 8, align := BoxContainer.ALIGNMENT_BEGIN) -> HBoxContainer:
	var b := HBoxContainer.new()
	b.add_theme_constant_override("separation", gap)
	b.alignment = align
	b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return b


static func pad(inside: Control, left := 12, top := 12, right := -1, bottom := -1) -> MarginContainer:
	var m := MarginContainer.new()
	m.add_theme_constant_override("margin_left", left)
	m.add_theme_constant_override("margin_top", top)
	m.add_theme_constant_override("margin_right", right if right >= 0 else left)
	m.add_theme_constant_override("margin_bottom", bottom if bottom >= 0 else top)
	m.mouse_filter = Control.MOUSE_FILTER_IGNORE
	m.add_child(inside)
	return m


static func space(grow := true, least := 0.0) -> Control:
	var c := Control.new()
	c.custom_minimum_size = Vector2(least, least)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if grow:
		c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		c.size_flags_vertical = Control.SIZE_EXPAND_FILL
	return c


## A rounded shape with an ink outline, a hard shadow, and paper or cardboard inside.
static func slab(on: CanvasItem, r: Rect2, color: Color, texture: Texture2D = null, radius := 10.0, line := LINE, drop := 4.0, ink := Paint.INK) -> void:
	var box := StyleBoxFlat.new()
	box.set_corner_radius_all(int(radius))
	box.corner_detail = 6
	box.anti_aliasing_size = 0.8
	if drop > 0.0:
		box.bg_color = Color(ink, 0.9)
		on.draw_style_box(box, Rect2(r.position + Vector2(0, drop), r.size))
	box.bg_color = ink
	on.draw_style_box(box, r)
	box.set_corner_radius_all(maxi(int(radius - line), 0))
	box.bg_color = color
	var inner := r.grow(-line)
	on.draw_style_box(box, inner)
	if texture:
		# The texture's corners stay clear of the rounding.
		var t := inner.grow(-maxf((radius - line) * 0.3, 0.0))
		on.draw_texture_rect(texture, t, true, Color(color.r, color.g, color.b, 1.0) if texture == PAPER else Color.WHITE)


static func plate(on: CanvasItem, r: Rect2, color: Color, radius := 8.0) -> void:
	var box := StyleBoxFlat.new()
	box.set_corner_radius_all(int(radius))
	box.corner_detail = 6
	box.anti_aliasing_size = 0.8
	box.bg_color = color
	on.draw_style_box(box, r)


## Tape stretched over a rectangle; its torn ends keep their shape.
static func tape(on: CanvasItem, r: Rect2, tint := Color.WHITE) -> void:
	var s := StyleBoxTexture.new()
	s.texture = TAPE
	s.texture_margin_left = 24
	s.texture_margin_right = 24
	s.modulate_color = tint
	on.draw_style_box(s, r)


static func barcode(on: CanvasItem, r: Rect2, seed_: int, color := Paint.INK) -> void:
	var g := RandomNumberGenerator.new()
	g.seed = seed_
	var x := r.position.x
	while x < r.end.x - 2.0:
		var w := float(1 + g.randi() % 3)
		on.draw_rect(Rect2(x, r.position.y, minf(w, r.end.x - x), r.size.y), color)
		x += w + 1.0 + g.randi() % 3


static func write(on: CanvasItem, text: String, font: Font, n: float, at: Vector2, color: Color, align := HORIZONTAL_ALIGNMENT_CENTER, outline := 0.0, outline_color := Paint.INK) -> void:
	var s := roundi(n)
	var w := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, s).x
	var x := at.x - (w * 0.5 if align == HORIZONTAL_ALIGNMENT_CENTER else (w if align == HORIZONTAL_ALIGNMENT_RIGHT else 0.0))
	var y := at.y + (font.get_ascent(s) - font.get_descent(s)) * 0.5
	if outline > 0.0:
		on.draw_string_outline(font, Vector2(x, y), text, HORIZONTAL_ALIGNMENT_LEFT, -1, s, roundi(outline * 2.0), outline_color)
	on.draw_string(font, Vector2(x, y), text, HORIZONTAL_ALIGNMENT_LEFT, -1, s, color)


## What everything says that waits for a tap. `t` lets it breathe.
static func tap_hint(on: CanvasItem, at: Vector2, t: float) -> void:
	write(on, "Tap to continue", SUB, 15, at, Color(Paint.INK, 0.45 + 0.2 * sin(t * 4.0)))


static var _icons := {}


## The picture of a parcel or a captain. Kept, because a texture that only a _draw() has held is gone again before it is shown.
static func icon(id: String) -> Texture2D:
	if not _icons.has(id):
		_icons[id] = load("res://assets/parcels/%s.png" % id)
	return _icons[id]


## A parcel's picture. A Mirror has in its glass what it shows, `of`, the other way round.
static func parcel(on: CanvasItem, id: String, r: Rect2, of := "", tint := Color.WHITE) -> void:
	on.draw_texture_rect(icon(id), r, false, tint)
	if of != "":
		var s := r.size * 0.50
		# A width below zero turns the picture round.
		on.draw_texture_rect(icon(of), Rect2(r.position + r.size * Vector2(0.465, 0.473) - s * 0.5, Vector2(-s.x, s.y)), false, tint)


## The gold coin that stands for money everywhere.
static func coin(on: CanvasItem, at: Vector2, r: float) -> void:
	on.draw_circle(at, r, Paint.INK, true, -1, true)
	on.draw_circle(at, r - 2.0, Paint.GOLD, true, -1, true)
	on.draw_circle(at, (r - 2.0) * 0.72, Color("ffd76a"), true, -1, true)
	on.draw_arc(at, (r - 2.0) * 0.44, -0.9, 1.4 * PI, 12, Color("d98a10"), maxf(r * 0.18, 1.5), true)


## A little person, for head counts.
static func person(on: CanvasItem, at: Vector2, h: float, color := Paint.BLUE) -> void:
	on.draw_circle(at + Vector2(0, -h * 0.24), h * 0.27, Paint.INK, true, -1, true)
	plate(on, Rect2(at.x - h * 0.34, at.y - h * 0.02, h * 0.68, h * 0.54), Paint.INK, h * 0.26)
	on.draw_circle(at + Vector2(0, -h * 0.24), h * 0.27 - 2.0, Paint.SKIN, true, -1, true)
	plate(on, Rect2(at.x - h * 0.34 + 2, at.y + 1.0, h * 0.68 - 4, h * 0.54 - 4), color, h * 0.22)
	on.draw_arc(at + Vector2(0, -h * 0.26), h * 0.27 - 1.0, PI, TAU, 12, color, h * 0.20, true)


## Done, says somebody with a green felt pen: a tick in a ring. The ring does not quite meet, and the pen presses harder here and there.
static func ticked_off(on: CanvasItem, at: Vector2, r: float) -> void:
	var green := Color("12934a")
	for i in 120:
		var u := i / 119.0
		var a := -2.4 + u * TAU * 1.09
		var out := r * (1.05 - 0.11 * u + 0.025 * sin(a * 3.0))
		on.draw_circle(at + Vector2(cos(a) * 1.03, sin(a) * 0.97) * out, r * (0.088 + 0.014 * sin(u * 9.0 + 1.0)), green, true, -1, true)
	var from := Vector2(-0.47, 0.0)
	var corner := Vector2(-0.13, 0.42)
	var to := Vector2(0.78, -0.82)
	for i in 80:
		var u := i / 79.0
		var p := from.lerp(corner, u / 0.3) if u < 0.3 else corner.bezier_interpolate(Vector2(0.10, 0.02), Vector2(0.42, -0.46), to, (u - 0.3) / 0.7)
		on.draw_circle(at + p * r, r * (0.135 - 0.05 * u), green, true, -1, true)


static func side_color(side: String) -> Color:
	return Paint.BLUE if side == "you" else Paint.RED


## "3×" on a yellow tag, for a stack of parcels, or "(3 + 1)×" if something adds to it. `corner` is the top right of the tile it sits on,
## `s` the tile's size.
static func copies(c: CanvasItem, corner: Vector2, s: float, n: int, plus := 0) -> void:
	var h := maxf(s * 0.30, 11.0)
	var text := Content.times(n, plus)
	var w := HEAD.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, roundi(h * 0.86)).x + h * 0.55
	if w > s * 1.06:  # small tiles have no room for the spaces
		w -= HEAD.get_string_size("\u00a0\u00a0", HORIZONTAL_ALIGNMENT_LEFT, -1, roundi(h * 0.86)).x
		text = text.replace("\u00a0", "")
	w = maxf(w, h * 1.45)
	var r := Rect2(corner.x - w + s * 0.06, corner.y - s * 0.06, w, h)
	plate(c, r, Paint.INK, h * 0.36)
	plate(c, r.grow(-maxf(h * 0.09, 1.0)), Paint.YELLOW, h * 0.28)
	write(c, text, HEAD, h * 0.86, r.get_center(), Paint.INK)
