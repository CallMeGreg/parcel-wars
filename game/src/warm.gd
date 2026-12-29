class_name Warm
extends Node
## Makes everything ahead of time that would otherwise be made at the moment a fight first needs it: shaders, models, pictures and
## sounds. It works while the title shows, a few milliseconds per frame, and then removes itself.

const SLICE := 4000  ## microseconds per frame
const ON_MESHES := ["toon", "gate", "mark", "disc", "beam"]
const ON_CROWDS := ["crowd", "shot", "blob", "bits"]

var stage: Stage
var _since := 0


func _init(stage_: Stage) -> void:
	stage = stage_


func _ready() -> void:
	var swatches := _swatches()
	await get_tree().process_frame
	await get_tree().process_frame
	swatches.queue_free()
	_since = Time.get_ticks_usec()
	for name_: String in Models.names():
		Models.get_mesh(name_)
		if _full():
			await _next()
	for id: String in Content.PARCELS.keys() + Content.CAPTAINS.keys().map(func(c: String) -> String: return "captain_" + c):
		Kit.icon(id)
		if _full():
			await _next()
	for name_: String in Sfx.names():
		Sfx.ready_up(name_)
		if _full():
			await _next()
	queue_free()


func _full() -> bool:
	return Time.get_ticks_usec() - _since > SLICE


func _next() -> void:
	await get_tree().process_frame
	_since = Time.get_ticks_usec()


## A speck in front of the camera for each shader, so that the driver has to compile it now.
func _swatches() -> Node3D:
	var root := Node3D.new()
	stage.camera.add_child(root)
	root.position = Vector3(0, 0, -3.0)
	root.scale = Vector3.ONE * 0.002
	for shader: String in ON_MESHES + ON_CROWDS:
		var m := ShaderMaterial.new()
		m.shader = load("res://shaders/%s.gdshader" % shader)
		var node: GeometryInstance3D
		if ON_CROWDS.has(shader):
			var many := MultiMeshInstance3D.new()
			var mm := MultiMesh.new()
			mm.transform_format = MultiMesh.TRANSFORM_3D
			mm.use_colors = true
			mm.use_custom_data = true
			mm.mesh = QuadMesh.new()
			mm.instance_count = 1
			mm.set_instance_transform(0, Transform3D.IDENTITY)
			many.multimesh = mm
			node = many
		else:
			var one := MeshInstance3D.new()
			one.mesh = QuadMesh.new()
			node = one
		node.material_override = m
		node.extra_cull_margin = 100.0
		root.add_child(node)
	return root
