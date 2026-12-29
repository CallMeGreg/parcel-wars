extends Node
## What every screen may ask for: settings, the profile, the run in progress, and how large the interface is drawn.

signal settings_changed

const DEFAULTS := {controls = "hold", tilt = 1.0, level = 0.0, music = 0.8, sounds = 0.9, haptics = true, text = 0, calm = false}
const TEXT_SIZES := [1.0, 1.12, 1.25]
const NOWHERE := Vector2(-9999, -9999)

var settings := DEFAULTS.duplicate()
var profile := Profile.new()
var run: Run
var keys_used := false  ## a keyboard or gamepad is in use, so show what has the focus
var no_saves := false
var insets := Vector4.ZERO  ## notch and home bar in interface units: left, top, right, bottom
var _finger := -1  ## the finger that stands for the mouse


func _enter_tree() -> void:
	no_saves = OS.get_cmdline_user_args().has("--no-save") or (Engine.get_main_loop() as SceneTree).current_scene != null \
			and String((Engine.get_main_loop() as SceneTree).current_scene.scene_file_path).begins_with("res://tests/")
	if no_saves:
		return
	load_all()


func load_all() -> void:
	var s: Variant = Store.read("settings")
	if s is Dictionary:
		for key: String in DEFAULTS:
			if s.has(key) and typeof(s[key]) in [typeof(DEFAULTS[key]), TYPE_FLOAT, TYPE_INT]:
				settings[key] = int(s[key]) if DEFAULTS[key] is int else s[key]
	var p: Variant = Store.read("profile")
	if p is Dictionary:
		profile = Profile.from_dict(p)
	var r: Variant = Store.read("run")
	if r is Dictionary and r.get("phase", "") in ["depot", "wave"]:
		run = Run.from_dict(r)
	Kit.text_scale = TEXT_SIZES[clampi(settings.text, 0, 2)]


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	get_window().size_changed.connect(fit)
	fit()


func _input(e: InputEvent) -> void:
	if e is InputEventKey or e is InputEventJoypadButton:
		keys_used = true
	elif e is InputEventMouseButton or e is InputEventScreenTouch:
		keys_used = false
	if e is InputEventScreenTouch:
		_touch(e)
	elif e is InputEventScreenDrag and e.index == _finger:
		var m := InputEventMouseMotion.new()
		m.relative = get_viewport().get_screen_transform().basis_xform(e.relative)
		m.button_mask = MOUSE_BUTTON_MASK_LEFT
		_point(m, e.position)


## Any finger can press a button. Godot's own emulation follows only the first one that is down, and during a wave that is the thumb
## that walks: the other one could neither pause nor put a note away. Here the newest finger is the one that counts.
func _touch(e: InputEventScreenTouch) -> void:
	if e.pressed:
		if _finger >= 0 and _finger != e.index:
			_click(false, NOWHERE)  # whatever the finger before was pressing lets go without firing
		_finger = e.index
		_click(true, e.position)
	elif e.index == _finger:
		_finger = -1
		_click(false, NOWHERE if e.canceled else e.position)


func _click(down: bool, at: Vector2) -> void:
	var m := InputEventMouseButton.new()
	m.button_index = MOUSE_BUTTON_LEFT
	m.button_mask = MOUSE_BUTTON_MASK_LEFT if down else 0
	m.pressed = down
	_point(m, at)


## Queued, so that it comes after the touch itself: lists scroll by the touch, and must have seen it first.
func _point(m: InputEventMouse, at: Vector2) -> void:
	m.device = InputEvent.DEVICE_ID_EMULATION
	m.position = get_viewport().get_screen_transform() * at
	m.global_position = m.position
	Input.parse_input_event(m)


## On a desktop the window may move to a screen with other pixels.
func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_DPI_CHANGE:
		fit.call_deferred()


## How large the interface is drawn: a phone is 390 units wide and at least 760 high, whatever its pixels; tablets and desktops get
## larger buttons, but not in proportion to their size.
static func units(points: Vector2) -> float:
	if points.x < points.y:
		return clampf(minf(points.x / 390.0, points.y / 760.0), 0.6, 1.55)
	return clampf(minf(points.y / 640.0, points.x / 960.0), 0.6, 1.6)


func fit() -> void:
	var w := get_window()
	var px := Vector2(w.size)
	if px.x < 8.0 or px.y < 8.0:
		return
	var density := DisplayServer.screen_get_scale(w.current_screen) if OS.has_feature("mobile") or OS.has_feature("macos") else 1.0
	var k := units(px / density) * density
	w.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	w.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND
	w.content_scale_size = Vector2i((px / k).round())
	if OS.has_feature("mobile"):
		var safe := DisplayServer.get_display_safe_area()
		insets = Vector4(safe.position.x, safe.position.y, px.x - safe.end.x, px.y - safe.end.y) / k


func set_setting(key: String, value: Variant) -> void:
	settings[key] = value
	if key == "text":
		Kit.text_scale = TEXT_SIZES[value]
	Store.write("settings", settings)
	settings_changed.emit()


func save_profile() -> void:
	Store.write("profile", profile.to_dict())


func save_run() -> void:
	if run and run.phase in ["depot", "wave"]:
		Store.write("run", run.to_dict())
	else:
		Store.erase("run")


func play(sound: String, pitch := 1.0) -> void:
	Sfx.play(sound, pitch)


func buzz(kind: String) -> void:
	Haptics.tap(kind)
