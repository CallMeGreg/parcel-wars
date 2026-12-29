// The glass of a gate: see-through, with a sheen that wanders and a level that rises as it is shot.
shader_type spatial;
render_mode unshaded, skip_vertex_transform, cull_disabled, blend_mix, depth_draw_never, shadows_disabled, ambient_light_disabled, fog_disabled;

#include "res://shaders/world.gdshaderinc"

uniform vec4 glass : source_color = vec4(0.18, 0.48, 1.0, 0.62);
uniform float level = 0.0;
uniform float flash = 0.0;
varying vec2 v_at;
varying float v_z;

void vertex() {
	vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_at = UV;
	v_z = w.z;
	VERTEX = (VIEW_MATRIX * vec4(bent(w), 1.0)).xyz;
}

void fragment() {
	float y = 1.0 - v_at.y;
	vec3 c = glass.rgb * (0.72 + 0.5 * y);
	float band = smoothstep(0.06, 0.0, abs(fract(v_at.x * 0.7 + y * 0.45 - TIME * 0.22) - 0.5) - 0.05);
	c += band * 0.12;
	float full = step(y, level);
	c = mix(c, c * 1.35 + 0.10, full);
	c = mix(c, vec3(1.0), smoothstep(0.025, 0.0, abs(y - level)) * step(0.001, level) * 0.8);
	c = mix(c, vec3(1.0), flash);
	ALBEDO = hazed(c, v_z);
	ALPHA = glass.a + 0.14 * full + flash * 0.3;
}
