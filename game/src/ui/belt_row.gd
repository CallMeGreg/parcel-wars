class_name BeltRow
extends Control
## A conveyor belt with its parcels. Theirs moves: new ones roll in on the right, and when it is full the oldest drops off the left.

signal picked(index: int, tile: Tile)

var side := "you"
var places := 4
var junk := 1
var tile_size := 54.0
var top := 4.0  ## room above the tiles; theirs needs more, for the tag on the next one to go
var roll := 0.0
var _tiles: Array[Tile] = []
var _t := 0.0


static func make(side_: String, tile_size_ := 54.0) -> BeltRow:
	var b := BeltRow.new()
	b.side = side_
	b.tile_size = tile_size_
	b.top = 8.0 if side_ == "them" else 4.0
	b.custom_minimum_size = Vector2(120, b.top + tile_size_ + 18.0)
	return b


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	clip_contents = false


func _ready() -> void:
	resized.connect(func() -> void: _arrange(false))


func _process(dt: float) -> void:
	_t += dt
	if absf(roll) > 0.01:
		queue_redraw()


func _slots() -> int:
	return maxi(places, _count())


func _count() -> int:
	var n := 0
	for t in _tiles:
		n += junk if t.id == "empty" and side == "them" else 1
	return n


func _step() -> float:
	return minf(tile_size + 8.0, (size.x - 40.0) / maxf(_slots(), 1.0))


func _where(slot: float) -> Vector2:
	var step := _step()
	var from := size.x * 0.5 - _slots() * step * 0.5
	var s := minf(tile_size, step - 3.0)
	return Vector2(from + slot * step + (step - s) * 0.5, top + tile_size - s)


func _tile(p: Dictionary) -> Tile:
	var t := Tile.make(p.id, p.lv, side, tile_size, func(tile: Tile) -> void: picked.emit(_tiles.find(tile), tile))
	t.custom_minimum_size = Vector2.ZERO  # a long belt has smaller tiles
	add_child(t)
	return t


func _arrange(animate := true) -> void:
	var slot := 0.0
	var s := minf(tile_size, _step() - 3.0)
	for t in _tiles:
		var wide := junk if t.id == "empty" and side == "them" else 1
		var to := _where(slot + (wide - 1) * 0.5)
		t.size = Vector2(s, s)
		if animate and t.is_inside_tree():
			var tw := t.create_tween()
			tw.tween_property(t, "position", to, 0.42).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
		else:
			t.position = to
		slot += wide
	queue_redraw()


## Shows a belt as it is, without movement.
func set_parcels(parcels: Array, places_: int, junk_ := 1) -> void:
	places = places_
	junk = junk_
	for t in _tiles:
		t.queue_free()
	_tiles.clear()
	for p: Dictionary in parcels:
		_tiles.append(_tile(p))
	_arrange(false)


## Moves from what is shown to a new state: copies hop, newcomers roll in, those that are gone drop off.
func become(parcels: Array, places_: int, junk_ := 1) -> void:
	places = places_
	junk = junk_
	var old := {}
	for t in _tiles:
		old[t.id] = t
	var next: Array[Tile] = []
	var changed := false
	for p: Dictionary in parcels:
		var t: Tile = old.get(p.id)
		if t:
			old.erase(p.id)
			if t.lv != p.lv:
				t.lv = p.lv
				t.hop()
				changed = true
		else:
			t = _tile(p)
			t.position = Vector2(size.x + 20.0, _where(0).y)
			t.size = Vector2.ONE * minf(tile_size, _step() - 3.0)
			changed = true
		next.append(t)
	for id: String in old:
		_drop(old[id])
		changed = true
	_tiles = next
	_arrange(true)
	if changed:
		App.play("belt")
		var tw := create_tween()
		tw.tween_property(self, "roll", -1.0, 0.42).from(0.0)
		tw.tween_property(self, "roll", 0.0, 0.0)


func _drop(t: Tile) -> void:
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	t.pivot_offset = t.size * 0.5
	t.z_index = 5
	var tw := t.create_tween().set_parallel()
	if side == "them":
		tw.tween_property(t, "position", Vector2(-10.0, t.position.y), 0.25)
		tw.chain().tween_property(t, "position", Vector2(-46.0, t.position.y + 150.0), 0.45).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		tw.parallel().tween_property(t, "rotation", -1.6, 0.45)
		tw.parallel().tween_property(t, "modulate:a", 0.0, 0.45)
	else:
		tw.tween_property(t, "scale", Vector2.ZERO, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	tw.chain().tween_callback(t.queue_free)


func mark(index: int) -> void:
	for i in _tiles.size():
		_tiles[i].chosen = i == index


func mark_all(on: bool) -> void:
	for t in _tiles:
		t.chosen = on


func _draw() -> void:
	var y := top + tile_size - 5.0
	var r := Rect2(4, y, size.x - 8, 17)
	Kit.plate(self, r, Paint.INK, 8.5)
	Kit.plate(self, r.grow(-2.5), Color("3b4266"), 6)
	# Ribs of the belt; they move when it does.
	var x := r.position.x + 14.0 + fposmod(roll * _step(), 14.0)
	while x < r.end.x - 12.0:
		draw_line(Vector2(x, r.position.y + 4), Vector2(x - 4, r.end.y - 4), Color(1, 1, 1, 0.13), 2.0)
		x += 14.0
	for end in 2:
		var c := Vector2(r.position.x + 8.5 if end == 0 else r.end.x - 8.5, r.get_center().y)
		draw_circle(c, 5.2, Paint.STEEL, true, -1, true)
		draw_circle(c, 2.0, Paint.INK, true, -1, true)
	var step := _step()
	var s := minf(tile_size, step - 3.0)
	for i in range(_count(), _slots()):
		var at := _where(i)
		var box := StyleBoxFlat.new()
		box.bg_color = Color(Paint.INK, 0.07)
		box.border_color = Color(Paint.INK, 0.28)
		box.set_border_width_all(2)
		box.set_corner_radius_all(int(s * 0.16))
		draw_style_box(box, Rect2(at + Vector2(2, 2), Vector2(s - 4, s - 8)))
	if side == "them" and _count() >= places and not _tiles.is_empty():
		# The next one to go.
		var at := _where(0) + Vector2(s * 0.5, -2)
		Kit.plate(self, Rect2(at.x - 25, at.y - 9, 50, 15), Paint.INK, 4)
		Kit.write(self, "NEXT OUT", Kit.HEAD, 11.0, at + Vector2(0, -1.5), Paint.YELLOW)
