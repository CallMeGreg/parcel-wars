// The glowing disc under the object on a parcel.
shader_type spatial;
render_mode unshaded, skip_vertex_transform, cull_disabled, blend_add, depth_draw_never, shadows_disabled, ambient_light_disabled, fog_disabled;

#include "res://shaders/world.gdshaderinc"

uniform vec4 paint : source_color = vec4(0.45, 0.85, 1.0, 0.9);
varying vec2 v_at;
varying float v_z;

void vertex() {
	vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_at = UV * 2.0 - 1.0;
	v_z = w.z;
	VERTEX = (VIEW_MATRIX * vec4(bent(w), 1.0)).xyz;
}

void fragment() {
	float r = length(v_at);
	float a = atan(v_at.y, v_at.x);
	float ring = smoothstep(0.80, 0.86, r) * (1.0 - smoothstep(0.92, 0.98, r));
	float dots = smoothstep(0.62, 0.66, r) * (1.0 - smoothstep(0.70, 0.74, r)) * step(0.5, fract(a * 1.909859 + TIME * 0.5));
	float inner = (1.0 - smoothstep(0.0, 0.95, r)) * 0.4;
	ALBEDO = paint.rgb;
	ALPHA = (ring * 0.9 + dots * 0.7 + inner) * paint.a * (1.0 - smoothstep(haze_range.x, haze_range.y, -v_z));
}
