class_name WaveScreen
extends Control
## Plays a wave: takes the input, moves the battle on, and tells the view, the ear and the hand what happened.

signal finished(battle: Battle)
signal wants_pause

const Ev := Battle.Ev
const F := Content.Foe
const SCALE := [1.0, 9.0 / 8.0, 5.0 / 4.0, 3.0 / 2.0, 5.0 / 3.0, 2.0]  ## steps that stay in key, for things that climb

var view: BattleView
var battle: Battle
var run: Run
var hud := Hud.new()
var pad := Pad.new()
var coach: Coach
var held := false  ## paused by a sheet
var pace := 1.0  ## below 1 in slow motion
var autoplay: Bot  ## for tests and films
var _slow_t := 0.0
var _slow := 1.0
var _over := false
var _over_t := 0.0
var _chain := 0
var _chain_t := 0.0
var _last := {}  ## sound -> time, to keep frequent ones apart
var _clock := 0.0
var _heat := 0.0
var _act := ""
var _share := 1.0


func _init(view_: BattleView, run_: Run, battle_: Battle) -> void:
	view = view_
	run = run_
	battle = battle_
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _ready() -> void:
	add_child(hud)
	hud.begin(battle, run)
	hud.pause_button.pressed.connect(func() -> void: wants_pause.emit())
	view.show_battle(battle)
	coach = Coach.new(self)
	add_child(coach)
	var zone: String = Content.ZONES[Content.zone(battle.wave)].id
	view.stage.set_zone(zone)
	if battle.boss:
		_music("boss_final" if battle.wave == 20 else "boss")
		App.play("boss_intro")
		hud.shout(battle.plan.name.to_upper(), "", Paint.RED, 2.2)
	else:
		_music("wave_" + zone)
		hud.shout("WAVE %d" % battle.wave, battle.plan.name, Color.WHITE, 1.7)


func _exit_tree() -> void:
	battle.boss = null  # the two refer to each other and would never be freed


func _music(name_: String) -> void:
	Sfx.music(name_)


func _notification(what: int) -> void:
	if what in [NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_WM_WINDOW_FOCUS_OUT] and is_inside_tree() and not _over and autoplay == null:
		pad.clear()
		wants_pause.emit()


func _input(e: InputEvent) -> void:
	if held or coach.blocking():
		if e is InputEventScreenTouch and not e.pressed:
			pad.release(e.index)
		return
	if e is InputEventScreenTouch:
		_finger(e.index, e.position, e.pressed)
	elif e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT and e.device != InputEvent.DEVICE_ID_EMULATION:
		_finger(-1, e.position, e.pressed)
	elif e.is_action_pressed("chaos"):
		_chaos()
	elif e.is_action_pressed("pause"):
		wants_pause.emit()


func _finger(index: int, at: Vector2, down: bool) -> void:
	if not down:
		pad.release(index)
		return
	at = get_global_transform_with_canvas().affine_inverse() * at
	if hud.pause_button.get_rect().grow(6.0).has_point(at):
		return
	if hud.on_chaos(at):
		_chaos()
		return
	pad.press(index, -1 if at.x < size.x * 0.5 else 1)


func _chaos() -> void:
	if battle.start_chaos():
		return
	if battle.chaos_t <= 0.0 and not battle.done:
		App.play("no")


func slow_motion(rate: float, seconds: float) -> void:
	_slow = rate
	_slow_t = seconds


func _physics_process(dt: float) -> void:
	if held:
		return
	_slow_t -= dt
	pace = lerpf(pace, _slow if _slow_t > 0.0 else 1.0, 1.0 - exp(-14.0 * dt))
	var rate := pace * coach.rate()
	if battle.done:
		return
	if autoplay:
		battle.move = autoplay.walk(battle, dt)
		if autoplay.wants_chaos(battle):
			battle.start_chaos()
	else:
		battle.move = pad.direction()
	if rate > 0.02:
		battle.step(dt * rate)


func _process(dt: float) -> void:
	if held:
		return
	_clock += dt
	_chain_t -= dt
	if _chain_t <= 0.0:
		_chain = 0
	hud.held = pad.held() if App.settings.controls != "tilt" else 0
	var rate := pace * coach.rate()
	view.stage.push_in = lerpf(view.stage.push_in, 1.0 if _slow_t > 0.0 or battle.chaos_t > 0.0 else 0.0, 1.0 - exp(-5.0 * dt))
	view.tick(dt * rate)
	for e: Array in battle.events:
		_react(e)
		coach.react(e)
	battle.events.clear()
	coach.tick(dt)
	_mix(dt)
	_boss_noise()
	if battle.done:
		_finish(dt)


## The music follows the fight: `heat` rises with the number of them who are close. It never goes away altogether, or half of a wave would
## sound like a stroll.
func _mix(dt: float) -> void:
	var near := 0.0
	for i in battle.fn:
		if battle.fd[i] < 16.0:
			near += 1.0
	var want := lerpf(0.4, 1.0, clampf(near / (6.0 + battle.wave * 0.5), 0.0, 1.0))
	if battle.boss and not battle.boss.beaten:
		want = maxf(want, 0.6)
	_heat = lerpf(_heat, want, 1.0 - exp(-(3.0 if want > _heat else 0.8) * dt))
	Sfx.layers(_heat, 1.0 if battle.chaos_t > 0.0 else 0.0)
	# Things that hum for as long as they are there.
	for p in battle.props:
		match p.kind:
			Battle.Kind.COURIER: Sfx.hum("courier")
			Battle.Kind.COPTER: Sfx.hum("copter", 0.9)
			Battle.Kind.ROLLER:
				if p.d < 45.0:
					Sfx.hum("roller")
	if battle.you.has("chopper") and battle.sn > 0:
		Sfx.hum("copter", 1.1)
	for i in battle.fn:
		if battle.ftype[i] == F.THIEF:
			Sfx.hum("courier", 1.25)
		elif battle.ftype[i] == F.DRUMMER and battle.fd[i] < 34.0:
			_often("drum", Sfx.beat(), 0.9 + 0.2 * randf())
			break


func _finish(dt: float) -> void:
	if not _over:
		_over = true
		_over_t = 0.0
		if battle.won:
			App.play("win_wave")
			Sfx.hush(1.6)
			App.buzz("success")
			hud.shout("CLEAR!", "", Paint.YELLOW, 1.6)
			view.bits.burst(Bits.PAPER, Vector3(battle.squad_x, 1.0, 0.0), 40, 8.0, BattleView.PAPERS, 0.24, 1.6, 4.0)
		else:
			App.play("lose")
			Sfx.hush(6.0)
			App.buzz("warning")
			hud.shout("WASTED", "", Paint.RED, 2.4)
			slow_motion(0.25, 1.6)
	_over_t += dt
	if _over_t > (1.35 if battle.won else 2.3) and _over_t < 90.0:
		_over_t = 99.0
		finished.emit(battle)


# --- sound, touch and words for what happened -----------------------------------------------------------------------------------------

## Plays a frequent sound, but not more often than every `gap` seconds.
func _often(name_: String, gap: float, pitch := 1.0) -> void:
	if _clock - float(_last.get(name_, -9.0)) < gap:
		return
	_last[name_] = _clock
	App.play(name_, pitch)


func _at(x: float, d: float, y := 1.6) -> Vector2:
	var p := view.stage.on_screen(Vector3(x, y, -d))
	return Vector2(clampf(p.x, 50.0, size.x - 50.0), p.y)


func _react(e: Array) -> void:
	match e[0]:
		Ev.HIT:
			_often("hit", 0.07, randf_range(0.92, 1.1))
			_often("shot", 0.085)
		Ev.CLINK:
			_often("clink", 0.05)
		Ev.MISS:
			_often("miss", 0.12)
			if randf() < 0.3:
				hud.say("miss", _at(e[1], e[2]), Color("b9f7c8"), 15.0, -50.0)
		Ev.KILL:
			_chain += 1
			_chain_t = 0.4
			if e[4] != "roller" or randf() < 0.4:
				_often("pop", 0.045, SCALE[clampi(_chain / 5, 0, 5)])
			if e[3] == F.BRUTE:
				App.play("boom_small", 0.8)
			elif e[4] == "fire":
				_often("burn", 0.12)
			if _chain == 25:
				hud.say("x25", _at(battle.squad_x, 6.0), Paint.YELLOW, 24.0)
		Ev.LOST:
			_often("lost", 0.08)
			App.buzz("medium")
			hud.hurt()
		Ev.HAT_LOST, Ev.BLOCKED:
			_often("hat_lost", 0.08)
			App.buzz("light")
		Ev.JOIN:
			_often("join", 0.05)
			if e[4] in ["gate", "tent"]:
				hud.say("+%d" % e[1], _at(e[2], 0.0, 2.8), Paint.BLUE_LIGHT, 32.0)
			else:
				hud.say("+1", _at(e[2], e[3]), Paint.BLUE_LIGHT, 18.0)
		Ev.FULL:
			hud.say("+%d %s" % [e[1], "coin" if e[1] == 1 else "coins"], _at(e[2], 0.0, 1.6), Paint.GOLD, 26.0)
		Ev.GATE_YOU:
			App.play("gate" if e[3] > 0 else "gate_them")
			App.buzz("medium")
			if e[3] < 0:
				hud.say(str(e[3]), _at(e[1], 0.0, 2.8), Paint.RED_LIGHT, 32.0)
		Ev.GATE_THEM:
			App.play("gate_them")
			hud.say(("+%d" % e[3]) if e[3] > 0 else str(e[3]), _at(e[1], e[2]), Paint.RED_LIGHT if e[3] > 0 else Paint.YELLOW, 26.0)
		Ev.GATE_UP:
			_often("gate_up", 0.05, SCALE[posmod(int(e[3]) - 1, 6)] * (1.0 if e[3] < 7 else 1.5) * 0.75)
			App.buzz("select")
		Ev.OPENED:
			App.play("open")
			App.buzz("heavy")
			hud.ribbon("Your upgrade" if e[5] else "Yours, but no free slot", e[3], "you", e[6])
			hud.fly(e[3], "you", _at(e[1], e[2]))
			App.profile.meet(e[3], "you")
		Ev.UNCLAIMED:
			App.play("unclaimed")
		Ev.DELIVERED:
			App.play("delivered")
			App.buzz("warning")
			hud.ribbon("Enemy upgrade", e[3], "them", e[5])
			hud.fly(e[3], "them", _at(e[1], e[2]))
			App.profile.meet(e[3], "them")
		Ev.DENIED:
			App.play("denied")
			App.buzz("success")
			hud.say("DENIED!", _at(e[1], e[2]), Paint.YELLOW, 26.0)
		Ev.STOLEN:
			if e[3] != "person":
				App.play("stolen")
		Ev.DROPPED:
			App.play("dropped")
		Ev.BOOM:
			if e[3] > 2.2:
				_often("boom_big", 0.10)
				App.buzz("heavy")
			else:
				_often("boom_small", 0.07)
		Ev.COIN:
			_often("coin", 0.06)
		Ev.COIN_GOT:
			_often("coin_got", 0.045, 1.0 + randf() * 0.12)
			App.buzz("select")
		Ev.THROW:
			_often("rocket" if not battle.lobs.is_empty() and battle.lobs[-1].rocket else "throw", 0.10)
		Ev.LAND:
			_often("land", 0.08)
		Ev.SNIPE:
			App.play("snipe")
		Ev.BEAM:
			App.play("beam")
			App.buzz("medium")
		Ev.TRACER:
			_often("shot", 0.10, 1.25)
		Ev.REVIVE:
			_often("revive", 0.12)
		Ev.DOLL:
			_often("doll", 0.08)
		Ev.DOOR:
			App.play("door")
		Ev.SHOVE:
			App.play("shove")
			App.buzz("medium")
		Ev.HONK:
			_often("honk", 0.7)
		Ev.LAST_STAND:
			App.play("last_stand")
			App.buzz("heavy")
			hud.shout("LAST STAND", "", Paint.YELLOW, 1.4)
		Ev.GOLD:
			_often("gold", 0.08)
		Ev.CRUSH:
			_often("box_hit", 0.05, 0.8)
		Ev.ROLLER_NEAR:
			App.play("warn")
			App.play("roller")
		Ev.CHAOS_READY:
			App.play("chaos_ready")
			App.buzz("success")
		Ev.CHAOS:
			if e[1] == "breath":
				App.play("chaos_slow")
				return
			App.play("chaos_start")
			App.play("chaos_slow" if e[1] == "dash" else "join")
			App.buzz("swell")
			slow_motion(0.12, 0.22)
			run.tally.chaos += 1
			hud.shout("%s!" % Content.CAPTAINS[battle.captain].move.to_upper(), "", Paint.YELLOW, 1.6)
		Ev.CHAOS_END:
			App.play("chaos_end")
		Ev.BOSS:
			_boss(e)


func _boss_noise() -> void:
	var b := battle.boss
	if b == null or b.beaten:
		return
	if b.act != _act:
		_act = b.act
		match b.act:
			"charge": App.play("forklift_charge")
			"roar": App.play("boss_roar")
			"enter": App.play("truck_horn" if b.id == "convoy" else "boss_roar")
			"stunned": App.play("star")
	if b.id == "sender" and b.act in ["enter", "walk"]:
		_often("boss_step", 0.62 if b.act == "walk" else 0.4)
	var share := b.hp / b.max_hp
	if share < _share - 0.045:
		_share = share
		_often("boss_hurt", 0.25)


func _boss(e: Array) -> void:
	match e[1]:
		"warn":
			_often("warn", 0.3)
			App.buzz("light")
		"fall":
			App.play("boss_fall")
			App.buzz("swell")
			slow_motion(0.22, 1.5)
			view.stage.bump(1.0)
			hud.shout("THREAT\nNEUTRALIZED", "", Paint.YELLOW, 2.2)
		"phase":
			App.play("boss_phase")
			App.buzz("heavy")
			view.stage.bump(0.8)
		"part", "small":
			App.play("boom_big")
			App.buzz("heavy")
			view.stage.bump(0.8)
		"thief":
			App.play("thief")
			App.buzz("warning")
			hud.ribbon("Stolen from Your Upgrades", e[4], "them")
		"beam":
			App.play("carrier_beam")
			App.buzz("heavy")
		"slam":
			App.play("slam")
			App.buzz("heavy")
			view.stage.bump(0.9)
