class_name Tile
extends Control
## One parcel, wherever it lies: on a belt, on the shelf, on the manifest. Shows its object and how many copies there are.

signal tapped(tile: Tile)

var id := ""
var lv := 1
var plus := 0  ## copies on top of its own, from a sticker, a Mirror or Bubble Wrap
var of := ""  ## what a Mirror shows
var side := ""  ## you, them, or nothing in particular
var red := false  ## they want this one
var dim := false:
	set(v):
		dim = v
		queue_redraw()
var chosen := false:
	set(v):
		chosen = v
		queue_redraw()
var silent := false
var show_name := false
var bump := 0.0
var _down := false
var _press_at := Vector2.ZERO


static func make(id_: String, lv_ := 1, side_ := "", s := 56.0, on_tap := Callable()) -> Tile:
	var t := Tile.new()
	t.id = id_
	t.lv = lv_
	t.side = side_
	t.custom_minimum_size = Vector2(s, s)
	if on_tap.is_valid():
		t.tapped.connect(on_tap)
	else:
		t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return t


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP


func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		if e.pressed:
			_down = true
			_press_at = e.global_position
			queue_redraw()
		elif _down:
			_down = false
			queue_redraw()
			if _press_at.distance_to(e.global_position) < 18.0:
				if not silent:
					App.play("tap")
				tapped.emit(self)


## Shows what a belt says about its place (see Belts.counted). True if that is something new.
func tell(p: Dictionary) -> bool:
	var had := [lv, plus, of]
	lv = p.lv
	plus = p.get("plus", 0)
	of = p.get("of", "")
	queue_redraw()
	return had != [lv, plus, of]


## A small hop, for something that has just arrived or changed.
func hop() -> void:
	var t := create_tween()
	bump = 1.0
	t.tween_method(func(v: float) -> void:
		bump = v
		queue_redraw(), 1.0, 0.0, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _draw() -> void:
	var s := minf(size.x, size.y)
	var at := Vector2((size.x - s) * 0.5, (size.y - s) * 0.5)
	var k := 1.0 + bump * 0.22 - (0.05 if _down else 0.0)
	draw_set_transform(at + Vector2(s, s) * 0.5 * (1.0 - k), 0.0, Vector2(k, k))
	var r := Rect2(1, 1, s - 2, s - 4)
	var tint := Color.WHITE if not dim else Color(0.8, 0.77, 0.72)
	if chosen:
		Kit.plate(self, r.grow(4.0), Paint.YELLOW, s * 0.18 + 3.0)
	Kit.slab(self, r, Paint.KRAFT * tint, Kit.KRAFT, s * 0.15, maxf(2.0, s * 0.045), s * 0.045)
	var inner := r.grow(-s * 0.045)
	draw_rect(Rect2(inner.get_center().x - s * 0.10, inner.position.y, s * 0.20, s * 0.13), Color(Paint.TAPE, 0.9))
	if side != "":
		Kit.plate(self, Rect2(inner.position.x + 1, inner.end.y - s * 0.09, inner.size.x - 2, s * 0.09), Kit.side_color(side), s * 0.04)
	if id != "":
		var i := r.grow(-s * 0.085)
		Kit.parcel(self, id, Rect2(i.position + Vector2(0, -s * 0.01), i.size), of, Color(1, 1, 1, 0.5 if dim else 1.0))
	if lv + plus > 1:
		Kit.copies(self, Vector2(r.end.x, r.position.y), s, lv, plus)
	if red:
		var c := Vector2(r.position.x + s * 0.10, r.position.y + s * 0.08)
		draw_set_transform(at + c, -0.22)
		Kit.plate(self, Rect2(-s * 0.06, -s * 0.13, s * 0.62, s * 0.27), Paint.INK, 4)
		Kit.plate(self, Rect2(-s * 0.06 + 2, -s * 0.13 + 2, s * 0.62 - 4, s * 0.27 - 4), Paint.RED, 3)
		Kit.write(self, "ENEMY?", Kit.HEAD, s * 0.17, Vector2(s * 0.25, 0.0), Color.WHITE)
	draw_set_transform(Vector2.ZERO)
