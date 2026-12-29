class_name Knob
extends Control
## A slider from 0 to 1 with a thick handle.

signal changed(value: float)

var value := 0.5:
	set(v):
		value = clampf(v, 0.0, 1.0)
		queue_redraw()
var _down := false


static func make(v: float, on_change: Callable) -> Knob:
	var k := Knob.new()
	k.value = v
	k.changed.connect(on_change)
	return k


func _init() -> void:
	custom_minimum_size = Vector2(120, 40)
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	focus_mode = Control.FOCUS_ALL


func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		_down = e.pressed
		if e.pressed:
			_drag(e.position.x)
		else:
			App.play("tap")
		accept_event()
	elif e is InputEventMouseMotion and _down:
		_drag(e.position.x)
		accept_event()
	elif e.is_action_pressed("ui_left", true) or e.is_action_pressed("ui_right", true):
		value += 0.05 if e.is_action("ui_right") else -0.05
		changed.emit(value)
		accept_event()


func _drag(x: float) -> void:
	value = (x - 16.0) / (size.x - 32.0)
	changed.emit(value)


func _draw() -> void:
	var y := size.y * 0.5
	Kit.plate(self, Rect2(2, y - 7, size.x - 4, 14), Paint.INK, 7)
	Kit.plate(self, Rect2(5, y - 4, size.x - 10, 8), Color("cbbd9f"), 4)
	var x := 16.0 + value * (size.x - 32.0)
	Kit.plate(self, Rect2(5, y - 4, x - 5, 8), Paint.BLUE, 4)
	draw_circle(Vector2(x, y + 2), 15, Color(Paint.INK, 0.6), true, -1, true)
	draw_circle(Vector2(x, y), 15, Paint.INK, true, -1, true)
	draw_circle(Vector2(x, y), 11.5, Paint.YELLOW if not has_focus() or not App.keys_used else Color.WHITE, true, -1, true)
