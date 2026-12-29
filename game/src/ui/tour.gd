class_name Tour
extends Control
## Shows somebody round a screen: one thing at a time is lit, a label says what it is for.

signal done

var _stops: Array = []  ## [control, text]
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
	_label.text = _stops[_at][1]
	App.play("paper")


func _process(dt: float) -> void:
	_t += dt
	var r := _lit()
	_label.size = Vector2(minf(size.x - 72.0, 320.0), 0.0)
	var w := _label.size.x + 36.0
	var h := _label.get_minimum_size().y + 54.0
	var below := r.get_center().y < size.y * 0.5
	_box = Rect2((size.x - w) * 0.5, r.end.y + 18.0 if below else r.position.y - h - 18.0, w, h)
	_label.position = _box.position + Vector2(18, 13)
	queue_redraw()


## The part of the screen that is lit.
func _lit() -> Rect2:
	if _at >= _stops.size() or not is_instance_valid(_stops[_at][0]):
		return Rect2(size * 0.5, Vector2.ZERO)
	var r := (_stops[_at][0] as Control).get_global_rect()
	return Rect2(r.position - global_position, r.size).grow(5.0)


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
	var r := _lit()
	var dark := Color(0.07, 0.06, 0.14, 0.66)
	draw_rect(Rect2(0, 0, size.x, r.position.y), dark)
	draw_rect(Rect2(0, r.end.y, size.x, size.y - r.end.y), dark)
	draw_rect(Rect2(0, r.position.y, r.position.x, r.size.y), dark)
	draw_rect(Rect2(r.end.x, r.position.y, size.x - r.end.x, r.size.y), dark)
	var box := StyleBoxFlat.new()
	box.draw_center = false
	box.border_color = Paint.YELLOW
	box.set_border_width_all(4)
	box.set_corner_radius_all(14)
	draw_style_box(box, r.grow(1.0 + sin(_t * 5.0) * 2.0))
	Kit.slab(self, _box, Paint.PAPER, Kit.PAPER, 12.0, 3.0, 4.0)
	Kit.write(self, "Tap to go on", Kit.SUB, 15, Vector2(_box.get_center().x, _box.end.y - 19), Color(Paint.INK, 0.45 + 0.2 * sin(_t * 4.0)))
