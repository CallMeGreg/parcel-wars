extends Node
## Touch feedback. iOS uses a small native plugin (game/ios/plugins/chaos_haptics), because the engine can only play one continuous
## buzz and most of these should be a single dry tick. Everything else falls back to the engine's vibration.

const KINDS := {soft = 0, light = 1, medium = 2, heavy = 3, rigid = 4, select = 5, success = 6, warning = 7}
## Duration in ms and strength, used without the plugin.
const PLAIN := {soft = [10, 0.25], light = [12, 0.4], medium = [16, 0.6], heavy = [26, 0.95], rigid = [10, 0.8], select = [8, 0.2], success = [36, 0.7], warning = [32, 0.6]}

var _native: Object
var _last := -9.0


func _ready() -> void:
	if Engine.has_singleton("ChaosHaptics"):
		_native = Engine.get_singleton("ChaosHaptics")


func tap(kind: String) -> void:
	if not App.settings.haptics or not (_native or OS.has_feature("mobile")):
		return
	var now := Time.get_ticks_msec() / 1000.0
	# A crowd can cause thirty of these a second; more than about fifteen is only a hum.
	if now - _last < 0.065 and kind in ["select", "light", "medium"]:
		return
	_last = now
	if kind == "swell":
		if _native:
			_native.call("swell", 0.9, 0.9)
		else:
			Input.vibrate_handheld(350, 0.7)
	elif _native:
		_native.call("tap", KINDS[kind])
	else:
		Input.vibrate_handheld(PLAIN[kind][0], PLAIN[kind][1])
