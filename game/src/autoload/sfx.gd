extends Node
## Plays the sounds and the music. What exists, how loud and how often comes from assets/audio/manifest.json (see tools/audio).
##
## A wave's music has three stems in one synchronised stream: the base always plays, `heat` comes in as the horde gets closer, `chaos`
## while Total Chaos lasts. They are fades in amplitude, because the stems are made to add up to a finished mix.

const FADE := 0.8

var _sounds := {}
var _music := {}
var _voices := {}  ## name -> [players]
var _loops := {}  ## name -> [player, seconds it is still wanted]
var _now := ""
var _player: AudioStreamPlayer
var _leaving: Array = []  ## players that are fading out
var _stems: AudioStreamSynchronized
var _gain := 0.0
var _level := 1.0
var _heat := 0.0
var _chaos := 0.0
var _want_heat := 0.0
var _want_chaos := 0.0
var _hush := 0.0
var _turns := 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for name_: String in ["Music", "Sounds"]:
		AudioServer.add_bus()
		AudioServer.set_bus_name(AudioServer.bus_count - 1, name_)
	var limiter := AudioEffectHardLimiter.new()
	limiter.ceiling_db = -0.8
	AudioServer.add_bus_effect(0, limiter)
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


func _streams(name_: String) -> Array:
	var s: Dictionary = _sounds[name_]
	if not s.has("streams"):
		s.streams = s.files.map(func(f: String) -> AudioStream: return load("res://assets/audio/" + f))
	return s.streams


func names() -> Array:
	return _sounds.keys()


func tracks() -> Array:
	return _music.keys()


## Reads a sound's files, so that the first explosion does not wait for the disk.
func ready_up(name_: String) -> void:
	_streams(name_)


func play(name_: String, pitch := 1.0) -> void:
	if not _sounds.has(name_):
		return
	var s: Dictionary = _sounds[name_]
	var streams := _streams(name_)
	if not _voices.has(name_):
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
		else:
			p = AudioStreamPlayer.new()
			p.bus = "Sounds"
			add_child(p)
		pool.append(p)
	p.stream = streams[randi() % streams.size()]
	p.volume_db = s.get("gain_db", 0.0)
	p.pitch_scale = maxf(0.05, pitch * randf_range(1.0 - s.get("pitch", 0.0), 1.0 + s.get("pitch", 0.0)))
	p.play()


## Keeps a loop going for as long as somebody asks for it every frame.
func hum(name_: String, pitch := 1.0) -> void:
	if not _sounds.has(name_):
		return
	if not _loops.has(name_):
		var p := AudioStreamPlayer.new()
		p.bus = "Sounds"
		var stream: AudioStream = _streams(name_)[0].duplicate()
		if stream is AudioStreamWAV:
			stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
			stream.loop_begin = 0
			stream.loop_end = int(stream.get_length() * stream.mix_rate)
		elif stream is AudioStreamOggVorbis:
			stream.loop = true
		p.stream = stream
		p.volume_db = -60.0
		add_child(p)
		p.play()
		_loops[name_] = [p, 0.0, 0.0]
	_loops[name_][1] = 0.12
	_loops[name_][0].pitch_scale = pitch


## Changes the music.
func music(name_: String) -> void:
	if name_ == _now:
		return
	_now = name_
	if _player:
		_leaving.append([_player, db_to_linear(_player.volume_db)])
	_player = null
	_stems = null
	_heat = 0.0
	_chaos = 0.0
	_hush = 0.0
	var parts := [name_]
	if _music.has(name_ + "_base"):
		parts = [name_ + "_base", name_ + "_heat", name_ + "_chaos"]
	if not _music.has(parts[0]):
		return
	var info: Dictionary = _music[parts[0]]
	_player = AudioStreamPlayer.new()
	_player.bus = "Music"
	_gain = info.get("gain_db", 0.0)
	var from := 0.0
	if parts.size() == 3:
		_stems = AudioStreamSynchronized.new()
		_stems.stream_count = 3
		for i in 3:
			_stems.set_sync_stream(i, _song(parts[i]))
			_stems.set_sync_stream_volume(i, 0.0 if i == 0 else -60.0)
		_player.stream = _stems
		# Every other wave begins with the middle part.
		var starts: Array = info.get("starts", [0.0])
		from = starts[_turns % starts.size()]
		_turns += 1
	else:
		_player.stream = _song(name_)
	_player.volume_db = _gain
	add_child(_player)
	_player.play(from)


func _song(name_: String) -> AudioStream:
	var stream: AudioStream = load("res://assets/audio/" + _music[name_].file)
	if stream is AudioStreamOggVorbis:
		stream.loop = _music[name_].get("loop", true)
	return stream


## Seconds from one beat of this music to the next.
func beat() -> float:
	return 60.0 / float(_music.get(_now, _music.get(_now + "_base", {})).get("bpm", 120.0))


func layers(heat: float, chaos: float) -> void:
	_want_heat = heat
	_want_chaos = chaos


## Pulls the music back for a moment, for a fanfare or a fall.
func hush(seconds: float) -> void:
	_hush = seconds


func _process(dt: float) -> void:
	for i in range(_leaving.size() - 1, -1, -1):
		var l: Array = _leaving[i]
		l[1] -= dt / FADE
		if l[1] <= 0.0:
			l[0].queue_free()
			_leaving.remove_at(i)
		else:
			l[0].volume_db = linear_to_db(l[1])
	_hush -= dt
	_level = move_toward(_level, 0.12 if _hush > 0.0 else 1.0, dt * (5.0 if _hush > 0.0 else 0.9))
	if _player:
		_player.volume_db = _gain + linear_to_db(_level)
	if _stems:
		_heat = move_toward(_heat, _want_heat, dt / (1.0 if _want_heat > _heat else 2.0))
		_chaos = move_toward(_chaos, _want_chaos, dt / (0.08 if _want_chaos > _chaos else 0.5))
		_stems.set_sync_stream_volume(1, linear_to_db(maxf(_heat, 0.001)))
		_stems.set_sync_stream_volume(2, linear_to_db(maxf(_chaos, 0.001)))
	for name_: String in _loops.keys():
		var l: Array = _loops[name_]
		l[1] -= dt
		l[2] = move_toward(l[2], 1.0 if l[1] > 0.0 else 0.0, dt * 6.0)
		l[0].volume_db = float(_sounds[name_].get("gain_db", 0.0)) + linear_to_db(maxf(l[2], 0.001))
		if l[2] <= 0.0 and l[1] < -0.5:
			l[0].queue_free()
			_loops.erase(name_)
