class_name Pad
extends RefCounted
## Turns fingers, tilt, keys and sticks into one number: which way to walk, -1 to 1.

const DEAD := 2.2  ## degrees of tilt that mean nothing
const FULL := 15.0  ## degrees for full speed at normal sensitivity

var _fingers: Array = []  ## [index, side], the newest last: the last finger down decides


func press(index: int, side: int) -> void:
	release(index)
	_fingers.append([index, side])


func release(index: int) -> void:
	_fingers = _fingers.filter(func(f: Array) -> bool: return f[0] != index)


func clear() -> void:
	_fingers.clear()


## Side a finger is holding right now, for the hints on screen.
func held() -> int:
	return _fingers[-1][1] if not _fingers.is_empty() else 0


func direction() -> float:
	var keys := Input.get_axis("walk_left", "walk_right")
	if absf(keys) > 0.15:
		return clampf(keys, -1.0, 1.0)
	if App.settings.controls == "tilt":
		return from_tilt(lean(), App.settings.level, App.settings.tilt)
	return float(held())


## How far the device leans to the side, in degrees, however far back it is held.
static func lean() -> float:
	var g := Input.get_gravity()
	return rad_to_deg(asin(clampf(g.x / g.length(), -1.0, 1.0))) if g.length() > 0.5 else 0.0


static func from_tilt(angle: float, level: float, sensitivity: float) -> float:
	var a := angle - level
	var full := FULL / clampf(sensitivity, 0.4, 2.5)
	return signf(a) * clampf((absf(a) - DEAD) / maxf(full - DEAD, 1.0), 0.0, 1.0)


static func has_tilt() -> bool:
	return Input.get_gravity().length() > 0.5
