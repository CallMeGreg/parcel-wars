class_name Tour
extends Control
## Shows somebody round a screen: one thing at a time is lit, or a few that belong together, and a label says what it is for.

signal done

var _stops: Array = []  ## [control, text], with more controls before the text if they belong together, from top to bottom
var _at := 0
var _t := 0.0
var _box := Rect2()
var _label := Kit.words("", Kit.BOLD, 19, Paint.INK, HORIZONTAL_ALIGNMENT_CENTER)


func _init(stops: Array) -> void:
	_stops = stops
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_label)


func _ready() -> void:
	_show()


func _show() -> void:
	_t = 0.0
	_label.text = _stops[_at][-1]
	App.play("paper")


func _process(dt: float) -> void:
	_t += dt
	var lit := _lit()
	_label.size = Vector2(minf(size.x - 72.0, 320.0), 0.0)
	var w := _label.size.x + 36.0
	var h := _label.get_minimum_size().y + 54.0
	var r := lit[0]
	var y := r.end.y + 18.0 if r.get_center().y < size.y * 0.5 else r.position.y - h - 18.0
	if lit.size() > 1:
		y = (r.end.y + lit[-1].position.y - h) * 0.5  # halfway between them
	_box = Rect2((size.x - w) * 0.5, y, w, h)
	_label.position = _box.position + Vector2(18, 13)
	queue_redraw()


## The parts of the screen that are lit, from top to bottom.
func _lit() -> Array[Rect2]:
	var out: Array[Rect2] = []
	for c: Variant in _stops[_at].slice(0, -1) if _at < _stops.size() else []:
		if is_instance_valid(c):
			var r := (c as Control).get_global_rect()
			out.append(Rect2(r.position - global_position, r.size).grow(5.0))
	if out.is_empty():
		out.append(Rect2(size * 0.5, Vector2.ZERO))
	return out


func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.pressed and _t > 0.4:
		accept_event()
		_next()


func _unhandled_input(e: InputEvent) -> void:
	if e.is_action_pressed("ui_accept") and _t > 0.4:
		get_viewport().set_input_as_handled()
		_next()


func _next() -> void:
	App.play("tap")
	_at += 1
	if _at >= _stops.size():
		done.emit()
		queue_free()
		return
	_show()


func _draw() -> void:
	if _at >= _stops.size():
		return
	var lit := _lit()
	var dark := Color(0.07, 0.06, 0.14, 0.66)
	var y := 0.0
	for r in lit:
		draw_rect(Rect2(0, y, size.x, r.position.y - y), dark)
		draw_rect(Rect2(0, r.position.y, r.position.x, r.size.y), dark)
		draw_rect(Rect2(r.end.x, r.position.y, size.x - r.end.x, r.size.y), dark)
		y = r.end.y
	draw_rect(Rect2(0, y, size.x, size.y - y), dark)
	var box := StyleBoxFlat.new()
	box.draw_center = false
	box.border_color = Paint.YELLOW
	box.set_border_width_all(4)
	box.set_corner_radius_all(14)
	for r in lit:
		draw_style_box(box, r.grow(1.0 + sin(_t * 5.0) * 2.0))
	Kit.slab(self, _box, Paint.PAPER, Kit.PAPER, 12.0, 3.0, 4.0)
	Kit.tap_hint(self, Vector2(_box.get_center().x, _box.end.y - 19), _t)
