extends Node
## Plays the sounds and the music. What exists, how loud and how often comes from assets/audio/manifest.json.

const FADE := 0.7

var _sounds := {}
var _music := {}
var _voices := {}  ## name -> [players]
var _now := ""
var _stems: Array[AudioStreamPlayer] = []
var _old: Array[AudioStreamPlayer] = []
var _heat := 0.0
var _chaos := 0.0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for name_: String in ["Music", "Sounds"]:
		AudioServer.add_bus()
		AudioServer.set_bus_name(AudioServer.bus_count - 1, name_)
	var path := "res://assets/audio/manifest.json"
	if FileAccess.file_exists(path):
		var m: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
		if m is Dictionary:
			_music = m.get("music", {})
			_sounds = m.get("sfx", {})
	App.settings_changed.connect(_levels)
	_levels()


func _levels() -> void:
	for pair: Array in [["Music", App.settings.music], ["Sounds", App.settings.sounds]]:
		var bus := AudioServer.get_bus_index(pair[0])
		AudioServer.set_bus_volume_db(bus, linear_to_db(maxf(pow(float(pair[1]), 1.6), 0.0001)))
		AudioServer.set_bus_mute(bus, float(pair[1]) < 0.01)


func play(name_: String, pitch := 1.0) -> void:
	if not _sounds.has(name_):
		return
	var s: Dictionary = _sounds[name_]
	if not _voices.has(name_):
		var streams := []
		for f: String in s.files:
			streams.append(load("res://assets/audio/" + f))
		s.streams = streams
		_voices[name_] = []
	var pool: Array = _voices[name_]
	var p: AudioStreamPlayer
	for v: AudioStreamPlayer in pool:
		if not v.playing:
			p = v
			break
	if p == null:
		if pool.size() >= int(s.get("max", 4)):
			p = pool.pop_front()  # the oldest one makes room
			pool.append(p)
		else:
			p = AudioStreamPlayer.new()
			p.bus = "Sounds"
			add_child(p)
			pool.append(p)
	p.stream = s.streams[randi() % s.streams.size()]
	p.volume_db = s.get("gain_db", 0.0)
	p.pitch_scale = maxf(0.05, pitch * randf_range(1.0 - s.get("pitch", 0.0), 1.0 + s.get("pitch", 0.0)))
	p.play()


## Changes the music. A wave has three layers that run together; everything else is one piece.
func music(name_: String) -> void:
	if name_ == _now:
		return
	_now = name_
	for p in _old:
		p.queue_free()
	_old = _stems
	_stems = []
	var parts := [name_]
	if _music.has(name_ + "_base"):
		parts = [name_ + "_base", name_ + "_heat", name_ + "_chaos"]
	for i in parts.size():
		if not _music.has(parts[i]):
			continue
		var p := AudioStreamPlayer.new()
		p.bus = "Music"
		var stream: AudioStream = load("res://assets/audio/" + _music[parts[i]].file)
		if stream is AudioStreamOggVorbis:
			stream.loop = _music[parts[i]].get("loop", true)
		p.stream = stream
		p.volume_db = -60.0 if i > 0 else float(_music[parts[i]].get("gain_db", 0.0))
		add_child(p)
		_stems.append(p)
	for p in _stems:
		p.play()
	_heat = 0.0
	_chaos = 0.0


func layers(heat: float, chaos: float) -> void:
	_heat = heat
	_chaos = chaos


func _process(dt: float) -> void:
	for p in _old:
		p.volume_db -= 60.0 / FADE * dt
	if not _old.is_empty() and _old[0].volume_db < -50.0:
		for p in _old:
			p.queue_free()
		_old.clear()
	if _stems.size() == 3:
		for i in [1, 2]:
			var want := linear_to_db(maxf([_heat, _chaos][i - 1], 0.001))
			var speed := 90.0 if want > _stems[i].volume_db else 40.0
			_stems[i].volume_db = move_toward(_stems[i].volume_db, maxf(want, -60.0), speed * dt)
