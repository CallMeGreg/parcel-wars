// Streaks of light: shots, tracers, muzzle flashes. Solid enough to be seen on pale paper as well as at night.
shader_type spatial;
render_mode unshaded, skip_vertex_transform, cull_disabled, blend_mix, depth_draw_never, shadows_disabled, ambient_light_disabled, fog_disabled;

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
	// A drop: round in front, pointed behind.
	float y = v_at.y;
	float half_w = y < -0.55 ? sqrt(max(0.0, 1.0 - pow((y + 0.55) / 0.45, 2.0))) : 1.0 - (y + 0.55) / 1.55;
	float side = abs(v_at.x) / max(half_w, 0.001);
	float a = 1.0 - smoothstep(0.80, 1.0, side);
	ALBEDO = mix(v_paint.rgb, vec3(1.0, 1.0, 0.93), 1.0 - smoothstep(0.30, 0.62, side));
	ALPHA = a * v_paint.a;
}
