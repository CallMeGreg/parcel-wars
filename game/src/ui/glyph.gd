class_name Glyph
## The few signs the interface needs, drawn with the same thick round line.


static func draw(on: CanvasItem, name: String, at: Vector2, s: float, color: Color) -> void:
	var w := maxf(s * 0.17, 2.4)
	match name:
		"pause":
			for k: float in [-0.24, 0.24]:
				Kit.plate(on, Rect2(at.x + k * s - s * 0.12, at.y - s * 0.40, s * 0.24, s * 0.80), color, s * 0.08)
		"play":
			on.draw_colored_polygon(_shift([Vector2(-0.30, -0.42), Vector2(0.45, 0.0), Vector2(-0.30, 0.42)], at, s), color)
		"back":
			_line(on, [Vector2(0.18, -0.38), Vector2(-0.22, 0.0), Vector2(0.18, 0.38)], at, s, color, w)
		"left":
			_line(on, [Vector2(0.10, -0.34), Vector2(-0.30, 0.0), Vector2(0.10, 0.34)], at, s, color, w)
			_line(on, [Vector2(-0.26, 0.0), Vector2(0.40, 0.0)], at, s, color, w)
		"right":
			_line(on, [Vector2(-0.10, -0.34), Vector2(0.30, 0.0), Vector2(-0.10, 0.34)], at, s, color, w)
			_line(on, [Vector2(0.26, 0.0), Vector2(-0.40, 0.0)], at, s, color, w)
		"close":
			_line(on, [Vector2(-0.30, -0.30), Vector2(0.30, 0.30)], at, s, color, w)
			_line(on, [Vector2(0.30, -0.30), Vector2(-0.30, 0.30)], at, s, color, w)
		"check":
			_line(on, [Vector2(-0.36, 0.02), Vector2(-0.10, 0.28), Vector2(0.38, -0.28)], at, s, color, w * 1.15)
		"plus":
			_line(on, [Vector2(-0.34, 0), Vector2(0.34, 0)], at, s, color, w)
			_line(on, [Vector2(0, -0.34), Vector2(0, 0.34)], at, s, color, w)
		"gear":
			for k in 8:
				var a := k * TAU / 8.0
				on.draw_line(at + Vector2(cos(a), sin(a)) * s * 0.24, at + Vector2(cos(a), sin(a)) * s * 0.44, color, w * 1.05, true)
			on.draw_arc(at, s * 0.25, 0, TAU, 20, color, w * 1.1, true)
		"book":
			_line(on, [Vector2(0, -0.26), Vector2(-0.18, -0.36), Vector2(-0.42, -0.32), Vector2(-0.42, 0.28), Vector2(-0.18, 0.24), Vector2(0, 0.34),
					Vector2(0.18, 0.24), Vector2(0.42, 0.28), Vector2(0.42, -0.32), Vector2(0.18, -0.36), Vector2(0, -0.26), Vector2(0, 0.34)], at, s, color, w * 0.8)
		"stamp":
			_line(on, [Vector2(-0.36, -0.40), Vector2(0.36, -0.40), Vector2(0.36, 0.40), Vector2(-0.36, 0.40), Vector2(-0.36, -0.40), Vector2(0.0, -0.40)], at, s, color, w * 0.8)
			on.draw_circle(at, s * 0.17, color, true, -1, true)
		"shuffle":
			_line(on, [Vector2(-0.42, -0.22), Vector2(-0.12, -0.22), Vector2(0.14, 0.22), Vector2(0.40, 0.22)], at, s, color, w * 0.85)
			_line(on, [Vector2(-0.42, 0.22), Vector2(-0.12, 0.22), Vector2(0.14, -0.22), Vector2(0.40, -0.22)], at, s, color, w * 0.85)
			for y: float in [-0.22, 0.22]:
				_line(on, [Vector2(0.28, y - 0.14), Vector2(0.44, y), Vector2(0.28, y + 0.14)], at, s, color, w * 0.85)
		"bin":
			_line(on, [Vector2(-0.38, -0.26), Vector2(0.38, -0.26)], at, s, color, w * 0.9)
			_line(on, [Vector2(-0.12, -0.40), Vector2(0.12, -0.40)], at, s, color, w * 0.9)
			_line(on, [Vector2(-0.28, -0.20), Vector2(-0.22, 0.40), Vector2(0.22, 0.40), Vector2(0.28, -0.20)], at, s, color, w * 0.9)
		"up":
			_line(on, [Vector2(-0.30, -0.02), Vector2(0.0, -0.36), Vector2(0.30, -0.02)], at, s, color, w)
			_line(on, [Vector2(0, -0.30), Vector2(0, 0.40)], at, s, color, w)
		"lock":
			Kit.plate(on, Rect2(at.x - s * 0.32, at.y - s * 0.06, s * 0.64, s * 0.46), color, s * 0.08)
			on.draw_arc(at + Vector2(0, -s * 0.08), s * 0.20, PI, TAU, 14, color, w * 0.9, true)
		"info":
			on.draw_circle(at + Vector2(0, -s * 0.30), w * 0.72, color, true, -1, true)
			_line(on, [Vector2(0, -0.06), Vector2(0, 0.38)], at, s, color, w * 1.1)
		"star":
			on.draw_colored_polygon(_shift(Array(Toy.star(5, 0.48, 0.21)).map(func(p: Vector2) -> Vector2: return Vector2(p.x, -p.y)), at, s), color)


static func _shift(points: Array, at: Vector2, s: float) -> PackedVector2Array:
	var out := PackedVector2Array()
	for p: Vector2 in points:
		out.append(at + p * s)
	return out


static func _line(on: CanvasItem, points: Array, at: Vector2, s: float, color: Color, w: float) -> void:
	var p := _shift(points, at, s)
	on.draw_polyline(p, color, w, true)
	for v in p:
		on.draw_circle(v, w * 0.5, color, true, -1, true)
