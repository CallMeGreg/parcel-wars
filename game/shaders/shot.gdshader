// Streaks of light: shots, tracers, sparks.
shader_type spatial;
render_mode unshaded, skip_vertex_transform, cull_disabled, blend_add, depth_draw_never, shadows_disabled, ambient_light_disabled, fog_disabled;

#include "res://shaders/world.gdshaderinc"

varying vec4 v_paint;
varying vec2 v_at;

void vertex() {
	vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_paint = COLOR;
	v_at = UV * 2.0 - 1.0;
	VERTEX = (VIEW_MATRIX * vec4(bent(w), 1.0)).xyz;
}

void fragment() {
	float side = 1.0 - abs(v_at.x);
	float along = 1.0 - pow(abs(v_at.y), 3.0);
	float core = smoothstep(0.35, 0.95, side);
	float a = smoothstep(0.0, 0.7, side) * along;
	ALBEDO = mix(v_paint.rgb, vec3(1.0), core * 0.8);
	ALPHA = a * v_paint.a;
}
