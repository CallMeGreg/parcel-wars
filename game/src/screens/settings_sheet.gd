class_name SettingsSheet
extends Sheet
## Settings. The first choice is the one that matters: how to walk.

var main: Main
var _tilt_box: VBoxContainer


func _init(main_: Main) -> void:
	super(346.0, true, 12)
	main = main_


func _ready() -> void:
	super()
	_build()


func _build() -> void:
	for c in body.get_children():
		c.queue_free()
	var s: Dictionary = App.settings
	var head := Kit.row()
	head.add_child(Kit.label("Settings", Kit.HEAD, 30))
	head.add_child(Kit.space())
	head.add_child(Btn.sign_("close", close, 40.0))
	body.add_child(head)

	body.add_child(_choice("Walk", [["Hold a side", "hold"], ["Tilt", "tilt"]], s.controls, func(v: String) -> void:
		App.set_setting("controls", v)
		_build()))
	if s.controls == "tilt":
		var box := Kit.column(6)
		box.add_child(TiltMeter.new())
		var row := Kit.row(8)
		row.add_child(_name("Sensitivity"))
		row.add_child(Knob.make((float(s.tilt) - 0.5) / 1.5, func(v: float) -> void: App.set_setting("tilt", 0.5 + v * 1.5)))
		box.add_child(row)
		var level := Btn.make("This is level", "paper", 18.0, func() -> void:
			App.set_setting("level", Pad.lean())
			App.play("stamp"))
		level.disabled = not Pad.has_tilt()
		box.add_child(level)
		if not Pad.has_tilt():
			box.add_child(Kit.words("This device has no tilt sensor. Holding a side still works.", Kit.TEXT, 14, Color(Paint.INK, 0.65)))
		body.add_child(box)
	for pair: Array in [["Music", "music"], ["Sounds", "sounds"]]:
		var row := Kit.row(8)
		row.add_child(_name(pair[0]))
		row.add_child(Knob.make(s[pair[1]], func(v: float) -> void: App.set_setting(pair[1], v)))
		body.add_child(row)
	body.add_child(_choice("Vibration", [["On", true], ["Off", false]], s.haptics, func(v: bool) -> void:
		App.set_setting("haptics", v)
		App.buzz("medium")
		_build()))
	body.add_child(_choice("Effects", [["Full", false], ["Calm", true]], s.calm, func(v: bool) -> void:
		App.set_setting("calm", v)
		_build()))
	body.add_child(_choice("Text", [["A", 0], ["A", 1], ["A", 2]], s.text, func(v: int) -> void:
		App.set_setting("text", v)
		_build()))


func _name(text: String) -> Label:
	var l := Kit.label(text, Kit.BOLD, 17)
	l.custom_minimum_size.x = 96
	return l


func _choice(title: String, options: Array, now: Variant, pick: Callable) -> Control:
	var row := Kit.row(6)
	row.add_child(_name(title))
	for i in options.size():
		var o: Array = options[i]
		var b := Btn.make(o[0], "blue" if o[1] == now else "paper", 18.0 if title != "Text" else [15.0, 20.0, 26.0][i] / Kit.text_scale, func() -> void: pick.call(o[1]))
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.custom_minimum_size.y = 40
		row.add_child(b)
	return row


## Shows how far the device leans and what that means.
class TiltMeter:
	extends Control

	func _init() -> void:
		custom_minimum_size = Vector2(0, 40)
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _process(_dt: float) -> void:
		queue_redraw()

	func _draw() -> void:
		var y := size.y * 0.5
		var v := Pad.from_tilt(Pad.lean(), App.settings.level, App.settings.tilt)
		Kit.plate(self, Rect2(0, y - 9, size.x, 18), Paint.INK, 9)
		Kit.plate(self, Rect2(3, y - 6, size.x - 6, 12), Color("cbbd9f"), 6)
		draw_rect(Rect2(size.x * 0.5 - 1.5, y - 12, 3, 24), Paint.INK)
		var x := size.x * 0.5 + v * (size.x * 0.5 - 20)
		Kit.person(self, Vector2(x, y - 2), 32.0, Paint.BLUE)
