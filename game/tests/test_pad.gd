extends TestSuite


func test_the_last_finger_decides() -> void:
	App.settings.controls = "hold"
	var pad := Pad.new()
	same(pad.direction(), 0.0, "nobody")
	pad.press(0, -1)
	same(pad.direction(), -1.0, "left")
	pad.press(1, 1)
	same(pad.direction(), 1.0, "a second finger on the right")
	pad.release(1)
	same(pad.direction(), -1.0, "back to the first")
	pad.press(0, 1)
	same(pad.direction(), 1.0, "a finger that comes down again counts once")
	pad.release(0)
	same(pad.direction(), 0.0, "nobody again")


func test_tilt() -> void:
	same(Pad.from_tilt(1.5, 0.0, 1.0), 0.0, "a hand is never quite still")
	same(Pad.from_tilt(40.0, 0.0, 1.0), 1.0, "as fast as it gets")
	same(Pad.from_tilt(-40.0, 0.0, 1.0), -1.0, "both ways")
	var half := Pad.from_tilt(8.6, 0.0, 1.0)
	check(half > 0.4 and half < 0.6, "in between: %.2f" % half)
	check(Pad.from_tilt(8.6, 0.0, 2.0) > half + 0.2, "more sensitive needs less")
	same(Pad.from_tilt(12.0, 12.0, 1.0), 0.0, "level is where the player says it is")
	same(Pad.from_tilt(12.0, -20.0, 1.0), 1.0, "and everything is measured from there")
