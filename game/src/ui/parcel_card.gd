class_name ParcelCard
extends Sheet
## Everything about one parcel: the rule, and what it means on either side.


func _init(id: String, lv: int, side := "", red := false) -> void:
	super(350.0, true, 9)
	var info: Dictionary = Content.PARCELS[id]
	var top := Kit.row(14)
	var tile := Tile.make(id, lv, side, 92.0)
	top.add_child(tile)
	var words := Kit.column(2, BoxContainer.ALIGNMENT_CENTER)
	words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	words.add_child(Kit.words(info.name, Kit.HEAD, 29))
	words.add_child(Kit.words(info.rule, Kit.BOLD, 17))
	top.add_child(words)
	body.add_child(top)
	body.add_child(_side("YOU", Content.effect(id, "you", lv), Paint.BLUE))
	body.add_child(_side("ENEMY", Content.effect(id, "them", lv), Paint.RED))
	if red:
		body.add_child(Kit.words("The enemy wants this one. If you don't buy it, it joins the Enemy Upgrades.", Kit.BOLD, 15, Paint.RED_DARK))
	elif lv < Content.MOST and id not in ["empty", "ticking", "magnet"]:
		body.add_child(Kit.words("Another one makes it ×%d. ×%d is the most." % [lv + 1, Content.MOST], Kit.TEXT, 14, Color(Paint.INK, 0.6)))

	# There is nothing to do here but read, so a tap anywhere puts it away; buttons keep their own taps.
	card.gui_input.connect(func(e: InputEvent) -> void:
		if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
			close())


func _side(who: String, text: String, color: Color) -> Control:
	var strip := PanelContainer.new()
	var box := StyleBoxFlat.new()
	box.bg_color = Color(color, 0.13)
	box.border_color = color
	box.border_width_left = 6
	box.set_corner_radius_all(6)
	box.content_margin_left = 14
	box.content_margin_right = 10
	box.content_margin_top = 7
	box.content_margin_bottom = 8
	strip.add_theme_stylebox_override("panel", box)
	strip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var c := Kit.column(0)
	c.add_child(Kit.label(who, Kit.HEAD, 15, color.darkened(0.15)))
	c.add_child(Kit.words(text, Kit.BOLD, 16))
	strip.add_child(c)
	return strip


func actions(buttons: Array) -> void:
	var row := Kit.row(8)
	for b: Btn in buttons:
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(b)
	body.add_child(row)


## A line of small print under the buttons.
func note(text: String) -> void:
	body.add_child(Kit.words(text, Kit.TEXT, 14, Color(Paint.INK, 0.62), HORIZONTAL_ALIGNMENT_CENTER))
