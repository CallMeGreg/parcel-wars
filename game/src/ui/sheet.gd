class_name Sheet
extends Control
## A label that lies over the screen: the rest goes dark, a tap beside it puts it away.

signal closed

var body: VBoxContainer
var card := PanelContainer.new()
var paper := true
var closable := true
var width := 344.0
var _center := CenterContainer.new()
var _dim := ColorRect.new()


func _init(width_ := 344.0, paper_ := true, gap := 10) -> void:
	width = width_
	paper = paper_
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_dim.color = Color(0.07, 0.06, 0.14, 0.62)
	_dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	_dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_dim)
	_center.set_anchors_preset(Control.PRESET_FULL_RECT)
	_center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_center)
	card.custom_minimum_size.x = width
	card.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	card.mouse_filter = Control.MOUSE_FILTER_STOP
	card.draw.connect(_draw_card)
	_center.add_child(card)
	body = Kit.column(gap)
	card.add_child(Kit.pad(body, 18, 18, 18, 20))


func _ready() -> void:
	App.play("paper")
	card.pivot_offset = Vector2(width * 0.5, 160)
	card.scale = Vector2(0.92, 0.92)
	modulate.a = 0.0
	var t := create_tween().set_parallel()
	t.tween_property(self, "modulate:a", 1.0, 0.10)
	t.tween_property(card, "scale", Vector2.ONE, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _draw_card() -> void:
	var r := Rect2(Vector2.ZERO, card.size)
	Kit.slab(card, r, Paint.PAPER if paper else Paint.KRAFT, Kit.PAPER if paper else Kit.KRAFT, 14.0, 3.5, 6.0)


func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT and closable:
		accept_event()
		close()


func _unhandled_input(e: InputEvent) -> void:
	if closable and e.is_action_pressed("pause"):
		get_viewport().set_input_as_handled()
		close()


func close() -> void:
	if is_queued_for_deletion():
		return
	App.play("back")
	closed.emit()
	queue_free()
