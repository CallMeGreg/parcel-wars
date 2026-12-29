class_name PauseSheet
extends Sheet
## The run waits. Leaving for the title keeps it.

var main: Main


func _init(main_: Main) -> void:
	super(300.0, true, 11)
	main = main_
	body.add_child(Kit.label("On hold", Kit.STENCIL, 32, Paint.INK, HORIZONTAL_ALIGNMENT_CENTER))
	body.add_child(Btn.make("Carry on", "blue", 24.0, close))
	body.add_child(Btn.make("Settings", "paper", 21.0, func() -> void:
		var s := SettingsSheet.new(main)
		s.closed.connect(func() -> void: main.open_sheet(PauseSheet.new(main)))
		main.open_sheet(s)))
	body.add_child(Btn.make("Catalogue", "paper", 21.0, func() -> void:
		var s := CatalogueSheet.new(App.run.catalogue)
		s.closed.connect(func() -> void: main.open_sheet(PauseSheet.new(main)))
		main.open_sheet(s)))
	body.add_child(Btn.make("Save and leave", "paper", 21.0, func() -> void:
		# A wave starts again from its beginning; the Depot is as it was.
		App.save_run()
		main.close_sheet()
		main.title()))
	body.add_child(Btn.make("Give up", "red", 21.0, _sure))


func _sure() -> void:
	for c in body.get_children():
		c.queue_free()
	body.add_child(Kit.words("Give up this run?", Kit.HEAD, 27, Paint.INK, HORIZONTAL_ALIGNMENT_CENTER))
	body.add_child(Kit.words("Your loyalty card still gets its holes.", Kit.BOLD, 16, Paint.INK, HORIZONTAL_ALIGNMENT_CENTER))
	var row := Kit.row(8)
	for b: Btn in [Btn.make("No", "paper", 22.0, close), Btn.make("Give up", "red", 22.0, func() -> void:
			main.close_sheet()
			main.give_up())]:
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(b)
	body.add_child(row)


func close() -> void:
	App.play("back")
	main.resume()
