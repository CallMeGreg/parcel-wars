class_name BeltRow
extends Control
## The slots of one side with the parcels in them. Theirs move up: new ones come in on the right, and when all are taken the oldest drops
## out on the left.

signal picked(index: int, tile: Tile)

var side := "you"
var places := 4
var junk := 1
var tile_size := 54.0
var top := 6.0  ## room above the tiles; theirs needs more, for the tag on the next one to go
var _tiles: Array[Tile] = []


static func make(side_: String, tile_size_ := 54.0) -> BeltRow:
	var b := BeltRow.new()
	b.side = side_
	b.tile_size = tile_size_
	b.top = 17.0 if side_ == "them" else 6.0
	b.custom_minimum_size = Vector2(120, b.top + tile_size_ + 8.0)
	return b


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	clip_contents = false


func _ready() -> void:
	resized.connect(func() -> void: _arrange(false))


func _slots() -> int:
	return maxi(places, _count())


## How many slots a parcel takes.
func _wide(t: Tile) -> int:
	return junk if t.id == "empty" and side == "them" else 1


func _count() -> int:
	var n := 0
	for t in _tiles:
		n += _wide(t)
	return n


func _step() -> float:
	return minf(tile_size + 8.0, (size.x - 40.0) / maxf(_slots(), 1.0))


func _where(slot: float) -> Vector2:
	var step := _step()
	var from := size.x * 0.5 - _slots() * step * 0.5
	var s := minf(tile_size, step - 3.0)
	return Vector2(from + slot * step + (step - s) * 0.5, top + (tile_size - s) * 0.5)


func _tile(p: Dictionary) -> Tile:
	var t := Tile.make(p.id, p.lv, side, tile_size, func(tile: Tile) -> void: picked.emit(_tiles.find(tile), tile))
	t.tell(p)
	t.custom_minimum_size = Vector2.ZERO  # many slots have smaller tiles
	add_child(t)
	return t


func _arrange(animate := true) -> void:
	var slot := 0.0
	var s := minf(tile_size, _step() - 3.0)
	for t in _tiles:
		var wide := _wide(t)
		var to := _where(slot + (wide - 1) * 0.5)
		t.size = Vector2(s, s)
		if animate and t.is_inside_tree():
			var tw := t.create_tween()
			tw.tween_property(t, "position", to, 0.42).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
		else:
			t.position = to
		slot += wide
	queue_redraw()


## Shows the parcels as they are, without movement. They come as Belts.counted() tells them.
func set_parcels(parcels: Array, places_: int, junk_ := 1) -> void:
	places = places_
	junk = junk_
	for t in _tiles:
		t.queue_free()
	_tiles.clear()
	for p: Dictionary in parcels:
		_tiles.append(_tile(p))
	_arrange(false)


## Moves from what is shown to a new state: copies hop, newcomers slide in, those that are gone drop out.
func become(parcels: Array, places_: int, junk_ := 1) -> void:
	places = places_
	junk = junk_
	var old := {}
	for t in _tiles:
		old[t.id] = t
	var next: Array[Tile] = []
	for p: Dictionary in parcels:
		var t: Tile = old.get(p.id)
		if t:
			old.erase(p.id)
			if t.tell(p):
				t.hop()
		else:
			t = _tile(p)
			t.position = Vector2(size.x + 20.0, _where(0).y)
			t.size = Vector2.ONE * minf(tile_size, _step() - 3.0)
		next.append(t)
	for id: String in old:
		_drop(old[id])
	_tiles = next
	_arrange(true)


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
	mark_some(func(_i: int) -> bool: return on)


func mark_some(which: Callable) -> void:
	for i in _tiles.size():
		_tiles[i].chosen = which.call(i)


func _draw() -> void:
	var step := _step()
	var s := minf(tile_size, step - 3.0)
	for i in _slots():  # under the parcels as well: an Empty Box can cover more than one
		var at := _where(i)
		var box := StyleBoxFlat.new()
		box.bg_color = Color(Paint.INK, 0.07)
		box.border_color = Color(Paint.INK, 0.28)
		box.set_border_width_all(2)
		box.set_corner_radius_all(int(s * 0.16))
		draw_style_box(box, Rect2(at + Vector2(2, 2), Vector2(s - 4, s - 4)))
	if side == "them" and _count() >= places and not _tiles.is_empty():
		# The next one to go. The tag is above the one that counts its copies.
		var at := _where((_wide(_tiles[0]) - 1) * 0.5) + Vector2(s * 0.5, -7)
		Kit.plate(self, Rect2(at.x - 25, at.y - 9, 50, 15), Paint.INK, 4)
		Kit.write(self, "NEXT OUT", Kit.HEAD, 11.0, at + Vector2(0, -1.5), Paint.YELLOW)
