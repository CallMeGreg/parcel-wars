// Paint on the road that warns: a ring where something will land, stripes where something will drive, a line where somebody aims.
// Also the shock rings of explosions. kind: 0 ring, 1 stripes, 2 line, 3 shock ring.
shader_type spatial;
render_mode unshaded, skip_vertex_transform, cull_disabled, blend_mix, depth_draw_never, depth_test_disabled, shadows_disabled, ambient_light_disabled, fog_disabled;

#include "res://shaders/world.gdshaderinc"

uniform int kind = 0;
uniform vec4 paint : source_color = vec4(1.0, 0.22, 0.16, 1.0);
uniform float t = 0.0;
varying vec2 v_at;
varying vec3 v_world;

void vertex() {
	vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_at = UV * 2.0 - 1.0;
	v_world = w;
	VERTEX = (VIEW_MATRIX * vec4(bent(w), 1.0)).xyz;
}

void fragment() {
	float a = 0.0;
	vec3 c = paint.rgb;
	float r = length(v_at);
	if (kind == 0) {
		float inner = 1.0 - smoothstep(t * 0.94 - 0.02, t * 0.94 + 0.02, r);
		float edge = smoothstep(0.80, 0.84, r) * (1.0 - smoothstep(0.95, 0.99, r));
		a = max(inner * 0.42, edge * 0.95) * (1.0 - smoothstep(0.97, 1.0, r));
	} else if (kind == 1) {
		// Red and yellow between two solid lines, so that it shows on dark asphalt and on white paper alike. The beat comes from t, not
		// from the clock: it gets faster towards the end, and it never flickers.
		float s = step(0.5, fract((v_world.x * 0.5 + v_world.z * 0.5) * 0.8 + TIME * 1.4));
		float side = 1.0 - smoothstep(0.97, 1.0, abs(v_at.x));
		float edge = smoothstep(0.90, 0.92, abs(v_at.x));
		a = side * mix(mix(0.46, 0.66, s), 0.96, edge) * (0.86 + 0.14 * sin(t * t * 24.0)) * smoothstep(0.0, 0.12, t);
		c = mix(mix(paint.rgb, vec3(1.0, 0.78, 0.10), s), paint.rgb, edge);
	} else if (kind == 2) {
		float side = 1.0 - abs(v_at.x);
		a = smoothstep(0.0, 0.5, side) * mix(0.45, 1.0, t);
		c = mix(paint.rgb, vec3(1.0), smoothstep(0.75, 1.0, side) * t);
	} else {
		float w = 0.22 * (1.0 - t);
		a = smoothstep(1.0 - w - 0.06, 1.0 - w, r) * (1.0 - smoothstep(0.96, 1.0, r)) * (1.0 - t);
	}
	ALBEDO = hazed(c, v_world.z);
	ALPHA = clamp(a, 0.0, 1.0) * paint.a;
}
