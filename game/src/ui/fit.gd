class_name Fit
extends Container
## Holds one thing and makes sure there is room for it: when there isn't, the whole thing gets a little smaller. That way large text,
## a small phone and a full belt can come together without anything leaving the screen.

const LEAST := 0.55

var _k := 1.0
var _turns := 0  ## how often the size has changed lately; keeps two answers from alternating for ever


static func of(inside: Control) -> Fit:
	var f := Fit.new()
	f.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	f.size_flags_vertical = Control.SIZE_EXPAND_FILL
	f.mouse_filter = Control.MOUSE_FILTER_IGNORE
	f.add_child(inside)
	return f


func _get_minimum_size() -> Vector2:
	return Vector2.ZERO


func _process(_dt: float) -> void:
	_turns = maxi(_turns - 1, 0)


func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED:
		_turns = 0
	elif what == NOTIFICATION_SORT_CHILDREN and get_child_count() > 0 and size.x > 8.0 and size.y > 8.0:
		_lay()


func _lay() -> void:
	var c := get_child(0) as Control
	var need := c.get_combined_minimum_size()
	var fits := clampf(minf(size.x / maxf(need.x, 1.0), size.y / maxf(need.y, 1.0)), LEAST, 1.0)
	if fits < _k or (fits > _k * 1.04 and _turns < 8):
		_k = fits
		_turns += 2
		queue_sort()  # wider lines need less height, so look again
	c.scale = Vector2.ONE * _k
	c.position = Vector2.ZERO
	c.size = size / _k
