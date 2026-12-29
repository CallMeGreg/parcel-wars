class_name Main
extends Node
## Holds the stage and moves between the screens.

var stage: Stage
var view: BattleView
var layer := CanvasLayer.new()
var holder := Control.new()
var over_all := Control.new()
var flaps := Flaps.new()
var screen: Control
var sheet: Control
var _busy := false
var _frame := 1.0 / 60.0  ## how long frames take lately
var _patience := 6.0


func _ready() -> void:
	stage = Stage.new()
	add_child(stage)
	stage.set_zone("first")
	view = BattleView.new(stage)
	add_child(view)
	add_child(layer)
	for c: Control in [holder, over_all, flaps]:
		c.set_anchors_preset(Control.PRESET_FULL_RECT)
		layer.add_child(c)
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	over_all.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_apply()
	App.settings_changed.connect(_apply)
	_show(TitleScreen.new(self))
	add_child(Warm.new(stage))
	if get_viewport() == get_window():  # tools show single screens and don't want to wait
		_busy = true
		await flaps.begin()
		_busy = false


## On a phone that can't keep up, the road gets a softer picture rather than a stuttering one. Everything flat stays sharp.
func _process(dt: float) -> void:
	_frame = lerpf(_frame, minf(dt, 0.1), 0.03)
	_patience -= dt
	if _patience > 0.0 or _frame < 1.0 / 50.0 or Engine.is_editor_hint():
		return
	_patience = 3.0
	var v := get_viewport()
	if v.msaa_3d > Viewport.MSAA_2X:
		v.msaa_3d = Viewport.MSAA_2X
	elif v.scaling_3d_scale > 0.55:
		v.scaling_3d_scale -= 0.15


func _apply() -> void:
	stage.calm = App.settings.calm
	view.bits.calm = App.settings.calm


func _show(next: Control) -> void:
	close_sheet()
	if screen:
		screen.queue_free()
	screen = next
	holder.add_child(next)


## Changes the screen behind the closed lid.
func change(build: Callable) -> void:
	if _busy:
		return
	_busy = true
	await flaps.cover(func() -> void: _show(build.call()))
	_busy = false


func open_sheet(s: Control) -> void:
	close_sheet()
	sheet = s
	s.tree_exited.connect(func() -> void:
		if sheet == s:
			sheet = null)
	over_all.add_child(s)


func close_sheet() -> void:
	if sheet:
		sheet.queue_free()
		sheet = null


# --- the way through a run ------------------------------------------------------------------------------------------------------------

func title() -> void:
	change(func() -> Control:
		if App.run and App.run.phase in ["over", "won"]:
			App.run = null  # booked and done; the title must not offer to continue it
		return TitleScreen.new(self))


func start_run(run: Run) -> void:
	App.run = run
	App.save_run()
	if run.wave == 1:
		wave()
	else:
		depot()


func depot() -> void:
	change(func() -> Control: return DepotScreen.new(self))


func wave() -> void:
	var run := App.run
	var setup := run.leave() if run.phase == "depot" else run.setup()
	App.save_run()
	change(func() -> Control: return _wave_screen(Battle.new(setup)))


func _wave_screen(b: Battle) -> Control:
	var w := WaveScreen.new(view, App.run, b)
	w.finished.connect(_after_wave)
	w.wants_pause.connect(pause)
	return w


func pause() -> void:
	if screen is WaveScreen and sheet == null and not _busy:
		(screen as WaveScreen).held = true
		open_sheet(PauseSheet.new(self))


## Opens a sheet in place of the pause menu, and the menu again when that is closed. The menu can't do it itself: it is gone by then.
func open_from_pause(s: Sheet) -> void:
	s.closed.connect(func() -> void: open_sheet(PauseSheet.new(self)))
	open_sheet(s)


func resume() -> void:
	close_sheet()
	if screen is WaveScreen:
		(screen as WaveScreen).held = false


func _after_wave(b: Battle) -> void:
	var run := App.run
	run.finish(b)
	b.boss = null
	App.save_run()
	App.save_profile()
	if run.phase == "depot":
		depot()
	else:
		change(func() -> Control: return EndScreen.new(self))


func give_up() -> void:
	App.run.phase = "over"
	App.save_run()
	change(func() -> Control: return EndScreen.new(self))
