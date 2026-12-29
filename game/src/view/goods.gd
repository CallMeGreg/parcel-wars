class_name Goods
## Things: what is in the parcels, and what stands on the road.


static func build(t: Toy, name: String) -> void:
	match name:
		"crate": _crate(t)
		"barrel": _barrel(t)
		_: t.box(Vector3.ZERO, Vector3.ONE * 0.5, Paint.KRAFT, 0.05)


## A parcel on the road. The front stays free for its number.
static func _crate(t: Toy) -> void:
	t.box(Vector3(0, 0.66, 0), Vector3(2.0, 1.3, 1.15), Paint.KRAFT, 0.05)
	t.ink = false
	t.box(Vector3(0, 1.315, 0), Vector3(0.34, 0.012, 1.10), Paint.TAPE, 0.004)
	t.box(Vector3(0, 1.10, 0.578), Vector3(0.34, 0.36, 0.012), Paint.TAPE, 0.004)
	for x: float in [-0.93, 0.93]:
		t.box(Vector3(x, 0.66, 0.578), Vector3(0.07, 1.16, 0.012), Paint.KRAFT_DARK, 0.004)
	t.ink = true


static func _barrel(t: Toy) -> void:
	t.lathe(PackedVector2Array([Vector2(0, 0), Vector2(0.36, 0), Vector2(0.40, 0.06), Vector2(0.44, 0.34), Vector2(0.44, 0.66), Vector2(0.40, 0.94), Vector2(0.36, 1.0), Vector2(0, 1.0)]),
			[Paint.INK, Paint.RED, Paint.RED, Paint.YELLOW, Paint.RED, Paint.RED, Paint.RED_DARK], 14)
	t.tube(Vector3(0.12, 1.0, 0.05), Vector3(0.20, 1.18, 0.08), 0.02, 0.02, Paint.KRAFT_LIGHT, 5, 0.0)
	t.ball(Vector3(0.21, 1.21, 0.08), Vector3.ONE * 0.06, Paint.YELLOW, 7, 5)
