class_name Flaps
extends Control
## The way from one screen to the next: the lid of a box closes over everything and opens again somewhere else.

var shut := 0.0:
	set(v):
		shut = v
		visible = v > 0.0
		queue_redraw()


func _init() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false


## The game begins as a closed box, which is also what the phone shows while it loads. Opens once there is something to see.
func begin() -> void:
	shut = 1.0
	for i in 3:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var t := create_tween()
	t.tween_interval(0.25)
	t.tween_callback(func() -> void: App.play("tape"))
	t.tween_property(self, "shut", 0.0, 0.5).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	await t.finished


## Closes, calls `middle` while nobody can see, opens.
func cover(middle: Callable) -> void:
	var t := create_tween()
	App.play("paper")
	t.tween_property(self, "shut", 1.0, 0.26).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	t.tween_callback(func() -> void: App.play("box_hit"))
	t.tween_interval(0.05)
	t.tween_callback(middle)
	t.tween_interval(0.10)
	t.tween_callback(func() -> void: App.play("tape"))
	t.tween_property(self, "shut", 0.0, 0.34).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	await t.finished


func _draw() -> void:
	var w := size.x
	var h := size.y
	var half := w * 0.5 * shut
	for side in 2:
		var x := half - w * 0.5 if side == 0 else w - half
		var r := Rect2(x, -4, w * 0.5, h + 8)
		draw_texture_rect(Kit.KRAFT, r, true)
		# Shading towards the fold, so it reads as a flap that turns.
		var edge := r.end.x if side == 0 else r.position.x
		var dir := -1.0 if side == 0 else 1.0
		for k in 8:
			var a := 0.17 * (1.0 - k / 8.0)
			draw_rect(Rect2(minf(edge, edge + dir * (k + 1) * 9.0), 0, 9.0, h).abs(), Color(0.32, 0.16, 0.05, a * 0.8))
		draw_rect(Rect2(edge - 2.0, 0, 4.0, h), Paint.INK)
		var c := Vector2(r.get_center().x, h * 0.5)
		draw_set_transform(c, -0.10 if side == 0 else 0.08)
		Kit.write(self, "TOTAL" if side == 0 else "CHAOS", Kit.STENCIL, 46.0 / Kit.text_scale, Vector2.ZERO, Color(Paint.INK, 0.82))
		draw_set_transform(Vector2.ZERO)
	if shut > 0.96:
		var y := h * 0.5
		Kit.tape(self, Rect2(w * 0.5 - 24, -20, 48, h + 40))
		draw_rect(Rect2(w * 0.5 - 1, y - h, 2, 2 * h), Color(0.4, 0.25, 0.1, 0.25))
