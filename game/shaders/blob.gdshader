// Soft shadows on the ground. INSTANCE_CUSTOM.x: 0 round, 1 square.
shader_type spatial;
render_mode unshaded, skip_vertex_transform, cull_disabled, blend_mix, depth_draw_never, shadows_disabled, ambient_light_disabled, fog_disabled;

#include "res://shaders/world.gdshaderinc"

uniform vec4 shadow : source_color = vec4(0.05, 0.04, 0.16, 0.42);
varying vec2 v_at;
varying float v_square;
varying float v_z;

void vertex() {
	vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_at = UV * 2.0 - 1.0;
	v_square = INSTANCE_CUSTOM.x;
	v_z = w.z;
	VERTEX = (VIEW_MATRIX * vec4(bent(w), 1.0)).xyz;
}

void fragment() {
	float r = length(v_at);
	vec2 q = max(abs(v_at) - 0.72, 0.0) / 0.28;
	float a = mix(1.0 - smoothstep(0.55, 1.0, r), 1.0 - smoothstep(0.1, 1.0, length(q)), v_square);
	ALBEDO = shadow.rgb;
	ALPHA = a * shadow.a * (1.0 - smoothstep(haze_range.x, haze_range.y, -v_z));
}
