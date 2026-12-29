class_name Stage
extends Node3D
## The place: camera, light, road, and everything beside it. Knows nothing about the fight.

## Per zone: how the world is lit and painted. See world.gdshaderinc for what the values do.
const LOOKS := {
	first = {bend = 0.0040, sun = Vector3(-0.42, 0.80, 0.42), lit = Color(1.06, 1.03, 0.97), shade = Color(0.58, 0.64, 0.86),
		haze = Color("a9e2e4"), haze_range = Vector2(26, 66), sky_top = Color("2f9fe0"), sky_low = Color("a9e2e4"), sun_paint = Color("fff3c4"), sun_at = Vector2(0.70, 0.80),
		road = [0, Color("c9c2cf"), Color("aaa0b6"), Color("fff6e2"), Color("f4c24a")], sea = [0, Color("26b3b5"), Color("0f8596"), Color("d9fff5")], stars = 0.0,
		shadow = Color(0.12, 0.10, 0.30, 0.40)},
	express = {bend = 0.0036, sun = Vector3(0.55, 0.62, 0.40), lit = Color(1.10, 0.98, 0.84), shade = Color(0.62, 0.50, 0.78),
		haze = Color("ffb98a"), haze_range = Vector2(24, 64), sky_top = Color("7a4fa8"), sky_low = Color("ffb27a"), sun_paint = Color("ffe08a"), sun_at = Vector2(0.34, 0.66),
		road = [1, Color("8a7391"), Color("6f5a7c"), Color("ffe9c4"), Color("eeb070")], sea = [1, Color("eda25f"), Color("d07f50"), Color("ffc986")], stars = 0.0,
		shadow = Color(0.22, 0.08, 0.28, 0.42)},
	night = {bend = 0.0042, sun = Vector3(-0.30, 0.78, 0.55), lit = Color(0.92, 0.94, 1.10), shade = Color(0.42, 0.40, 0.78),
		haze = Color("2b1f5e"), haze_range = Vector2(24, 62), sky_top = Color("0d0b2b"), sky_low = Color("3a2470"), sun_paint = Color("f3ecff"), sun_at = Vector2(0.24, 0.82),
		road = [2, Color("3c3a63"), Color("2b2950"), Color("e8f6ff"), Color("ff4fa3")], sea = [2, Color("1d1a4a"), Color("120f33"), Color("5fd7ff")], stars = 0.9,
		shadow = Color(0.02, 0.01, 0.10, 0.55)},
	dead = {bend = 0.0044, sun = Vector3(-0.35, 0.85, 0.35), lit = Color(1.03, 1.02, 1.0), shade = Color(0.74, 0.75, 0.84),
		haze = Color("f3eee3"), haze_range = Vector2(22, 58), sky_top = Color("e4ded2"), sky_low = Color("f6f1e6"), sun_paint = Color(1, 1, 1, 0.0), sun_at = Vector2(0.5, 0.8),
		road = [3, Color("fbf6ea"), Color("a9b8d8"), Color("1b2340"), Color("e8554c")], sea = [3, Color("ece6d8"), Color("dcd5c6"), Color("ffffff")], stars = 0.0,
		shadow = Color(0.16, 0.18, 0.34, 0.26)},
}

var camera := Camera3D.new()
var travel := 0.0
var zone := ""
var look := {}
var shake := 0.0
var lean := 0.0  ## follows the squad a little
var push_in := 0.0  ## 0 to 1, a slight zoom for big moments
var calm := false
var _road := ShaderMaterial.new()
var _sea := ShaderMaterial.new()
var _sky := ShaderMaterial.new()
var _sky_card := MeshInstance3D.new()
var _scenery: Scenery
var _tall := true
var _base := Vector3(0, 12, 12)


func _init() -> void:
	camera.far = 260.0
	camera.near = 0.5
	add_child(camera)
	_road.shader = preload("res://shaders/road.gdshader")
	_sea.shader = preload("res://shaders/sea.gdshader")
	_sky.shader = preload("res://shaders/sky.gdshader")
	_add_plane(Vector2(9.7, 96), Vector2i(2, 64), Vector3(0, 0, -36), _road)
	_add_plane(Vector2(220, 130), Vector2i(24, 40), Vector3(0, -7.0, -50), _sea)
	var card := QuadMesh.new()
	card.size = Vector2(1, 1)
	_sky_card.mesh = card
	_sky_card.material_override = _sky
	_sky.render_priority = -100
	camera.add_child(_sky_card)


func _add_plane(size: Vector2, cuts: Vector2i, at: Vector3, mat: Material) -> void:
	var p := PlaneMesh.new()
	p.size = size
	p.subdivide_width = cuts.x
	p.subdivide_depth = cuts.y
	var m := MeshInstance3D.new()
	m.mesh = p
	m.position = at
	m.material_override = mat
	m.extra_cull_margin = 100.0
	add_child(m)


func _ready() -> void:
	camera.current = true
	get_viewport().size_changed.connect(fit)
	fit()


func set_zone(id: String) -> void:
	if zone == id:
		return
	zone = id
	look = LOOKS[id]
	var rs := RenderingServer
	rs.global_shader_parameter_set("bend", look.bend)
	rs.global_shader_parameter_set("sun", (look.sun as Vector3).normalized())
	rs.global_shader_parameter_set("lit", look.lit)
	rs.global_shader_parameter_set("shade", look.shade)
	rs.global_shader_parameter_set("haze", look.haze)
	rs.global_shader_parameter_set("haze_range", look.haze_range)
	_road.set_shader_parameter("look", look.road[0])
	for i in 4:
		_road.set_shader_parameter(["base", "dark", "line", "edge"][i], look.road[i + 1])
	_sea.set_shader_parameter("look", look.sea[0])
	for i in 3:
		_sea.set_shader_parameter(["near", "deep", "foam"][i], look.sea[i + 1])
	_sky.set_shader_parameter("top", look.sky_top)
	_sky.set_shader_parameter("low", look.sky_low)
	_sky.set_shader_parameter("sun_paint", look.sun_paint)
	_sky.set_shader_parameter("sun_at", look.sun_at)
	_sky.set_shader_parameter("stars", look.stars)
	if _scenery:
		_scenery.queue_free()
	_scenery = Scenery.new(id)
	add_child(_scenery)


## Frames the road for any window: tall ones see it from higher up, wide ones like in the ad.
func fit() -> void:
	var size := get_viewport().get_visible_rect().size
	if size.y <= 0.0:
		return
	var aspect := size.x / size.y
	_tall = aspect < 0.9
	if _tall:
		camera.fov = 54.0
		var pitch := -41.0
		# As far back as it takes for the road to fill the width where the squad stands.
		var back := 5.05 / (tan(deg_to_rad(camera.fov * 0.5)) * aspect)
		camera.rotation_degrees = Vector3(pitch, 0, 0)
		_base = Vector3(0, 0, 0) + camera.basis.z * back
		# The squad stands in the lower fifth.
		_base += camera.basis.y * back * tan(deg_to_rad(camera.fov * 0.5)) * 0.50
	else:
		camera.fov = 46.0
		camera.rotation_degrees = Vector3(-31.0, 0, 0)
		var back := 17.5
		_base = camera.basis.z * back + camera.basis.y * 4.4
	var far := 230.0
	var h := 2.0 * far * tan(deg_to_rad(camera.fov * 0.5)) * 1.1
	_sky_card.position = Vector3(0, 0, -far)
	_sky_card.scale = Vector3(h * aspect, h, 1)
	_sky.set_shader_parameter("aspect", aspect)
	camera.position = _base


func tick(dt: float, scroll: float, squad_x: float) -> void:
	travel += scroll
	_road.set_shader_parameter("travel", travel)
	_sea.set_shader_parameter("travel", travel)
	if _scenery:
		_scenery.tick(dt, scroll)
	lean = lerpf(lean, squad_x * (0.16 if _tall else 0.30), 1.0 - exp(-5.0 * dt))
	shake = maxf(0.0, shake - dt * 2.6)
	var s := 0.0 if calm else shake * shake * 0.55
	var jolt := Vector3(randf_range(-s, s), randf_range(-s, s), 0)
	camera.position = _base + Vector3(lean, 0, 0) - camera.basis.z * push_in * 1.6 + camera.basis * jolt
	camera.rotation.z = -lean * 0.006


func bump(amount: float) -> void:
	shake = minf(maxf(shake, amount), 1.0)


## Where a point of the world is on the screen, with the bend of the road.
func on_screen(at: Vector3) -> Vector2:
	var d := maxf(-at.z - 2.0, 0.0)
	return camera.unproject_position(at - Vector3(0, d * d * float(look.get("bend", 0.004)), 0))
