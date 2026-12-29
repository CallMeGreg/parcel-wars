extends Node
## Renders things to a picture without disturbing the desktop: the window stays small, the picture comes from a viewport of any size.
##
##   Godot --path game res://tests/look.tscn -- --what=people --out=/tmp/x.png --size=1400x900

var a := {what = "people", out = "/tmp/look.png", size = "1400x900"}


func _ready() -> void:
	for arg in OS.get_cmdline_user_args():
		var pair := arg.trim_prefix("--").split("=", true, 1)
		if pair.size() == 2:
			a[pair[0]] = pair[1]
	var size: PackedStringArray = String(a.size).split("x")
	var view := SubViewport.new()
	view.size = Vector2i(int(size[0]), int(size[1]))
	view.own_world_3d = true
	view.msaa_3d = Viewport.MSAA_4X
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(view)
	call("_" + a.what, view)
	for i in int(a.get("frames", "8")):
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	view.get_texture().get_image().save_png(a.out)
	get_tree().quit()


func _sheet(view: SubViewport, names: Array, per_row: int, gap: Vector2, turn := 0.0, pitch := -24.0) -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("cfd6df")
	var world := WorldEnvironment.new()
	world.environment = env
	view.add_child(world)
	RenderingServer.global_shader_parameter_set("bend", 0.0)
	RenderingServer.global_shader_parameter_set("haze_range", Vector2(900, 1000))
	var rows := ceili(float(names.size()) / per_row)
	var root := Node3D.new()
	view.add_child(root)
	for i in names.size():
		var m := MeshInstance3D.new()
		m.mesh = Models.get_mesh(names[i])
		var mat := ShaderMaterial.new()
		mat.shader = load("res://shaders/toon.gdshader")
		mat.set_shader_parameter("outline", 0.024)
		m.material_override = mat
		var col := i % per_row
		var row := i / per_row
		m.position = Vector3((col - (per_row - 1) * 0.5) * gap.x, -row * gap.y, 0)
		m.rotation_degrees.y = turn
		root.add_child(m)
		print("%-16s %5d triangles" % [names[i], m.mesh.surface_get_array_index_len(0) / 3])
	var cam := Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = maxf(rows * gap.y, per_row * gap.x * view.size.y / view.size.x) * 1.04
	cam.rotation_degrees.x = pitch
	cam.position = Vector3(0, -(rows - 1) * gap.y * 0.5 + 0.5, 0) + cam.basis.z * 30.0
	view.add_child(cam)
	cam.current = true


func _people(view: SubViewport) -> void:
	_sheet(view, People.HAS.filter(func(n: String) -> bool: return not n.begins_with("wear")), 6, Vector2(2.0, 2.1), float(a.get("turn", "20")))


func _wear(view: SubViewport) -> void:
	_sheet(view, People.HAS.filter(func(n: String) -> bool: return n.begins_with("wear")), 4, Vector2(1.3, 1.6), 20.0)
