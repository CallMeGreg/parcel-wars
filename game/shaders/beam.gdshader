// The Carrier's light on a lane: a sheet of it standing on the road.
shader_type spatial;
render_mode unshaded, skip_vertex_transform, cull_disabled, blend_mix, depth_draw_never, shadows_disabled, ambient_light_disabled, fog_disabled;

#include "res://shaders/world.gdshaderinc"

uniform vec4 paint : source_color = vec4(1.0, 0.30, 0.20, 0.8);
varying vec2 v_at;
varying float v_z;

void vertex() {
	vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_at = UV;
	v_z = w.z;
	VERTEX = (VIEW_MATRIX * vec4(bent(w), 1.0)).xyz;
}

void fragment() {
	float side = 1.0 - abs(v_at.x * 2.0 - 1.0);
	float core = smoothstep(0.35, 1.0, side);
	float flow = 0.75 + 0.25 * sin(v_z * 2.2 - TIME * 40.0);
	ALBEDO = mix(paint.rgb, vec3(1.0, 0.95, 0.85), core * 0.9);
	ALPHA = smoothstep(0.0, 0.25, side) * flow * paint.a;
}
