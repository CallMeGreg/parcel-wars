// Numbers painted on gates and crates. One quad per character, all in one draw. INSTANCE_CUSTOM.x is the character's cell in the atlas;
// red of the atlas is the filling, green filling plus outline.
shader_type spatial;
render_mode unshaded, skip_vertex_transform, cull_disabled, blend_mix, depth_draw_never, shadows_disabled, ambient_light_disabled, fog_disabled;

#include "res://shaders/world.gdshaderinc"

uniform sampler2D atlas : filter_linear_mipmap, hint_default_transparent;
uniform vec2 cells = vec2(8.0, 4.0);
varying vec4 v_paint;
varying vec2 v_cell;
varying float v_z;

void vertex() {
	vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float i = floor(INSTANCE_CUSTOM.x + 0.5);
	v_cell = vec2(mod(i, cells.x), floor(i / cells.x));
	v_paint = COLOR;
	v_z = w.z;
	VERTEX = (VIEW_MATRIX * vec4(bent(w), 1.0)).xyz;
}

void fragment() {
	vec4 t = texture(atlas, (v_cell + UV) / cells);
	float edge = smoothstep(0.30, 0.55, t.g);
	float fill = smoothstep(0.42, 0.58, t.r);
	ALBEDO = hazed(mix(ink.rgb, v_paint.rgb, fill), v_z);
	ALPHA = edge * v_paint.a;
}
