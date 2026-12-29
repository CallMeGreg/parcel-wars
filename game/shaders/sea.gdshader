// What lies beside and below the road. `look`: 0 sea, 1 sand, 2 dark water with city lights, 3 nothing but paper.
shader_type spatial;
render_mode unshaded, skip_vertex_transform, cull_disabled, shadows_disabled, ambient_light_disabled, fog_disabled;

#include "res://shaders/world.gdshaderinc"

uniform int look = 0;
uniform float travel = 0.0;
uniform vec4 near : source_color = vec4(0.10, 0.62, 0.66, 1.0);
uniform vec4 deep : source_color = vec4(0.04, 0.42, 0.52, 1.0);
uniform vec4 foam : source_color = vec4(0.85, 1.0, 0.97, 1.0);
varying vec3 v_world;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float noise(vec2 p) {
	vec2 i = floor(p), f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1, 0)), f.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), f.x), f.y);
}

void vertex() {
	vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_world = w;
	VERTEX = (VIEW_MATRIX * vec4(bent(w), 1.0)).xyz;
}

void fragment() {
	vec2 p = vec2(v_world.x, -v_world.z + travel * (look == 0 || look == 2 ? 0.8 : 1.0));
	float n = noise(p * vec2(0.10, 0.16) + vec2(0.0, TIME * 0.12));
	vec3 c = mix(deep.rgb, near.rgb, smoothstep(0.25, 0.8, n));
	if (look == 0 || look == 2) {
		float m = noise(p * vec2(0.42, 0.9) + vec2(TIME * 0.35, TIME * 0.2)) * 0.6 + noise(p * vec2(0.9, 2.1) - vec2(TIME * 0.3, 0.0)) * 0.4;
		float crest = smoothstep(0.62, 0.66, m) * (1.0 - smoothstep(0.70, 0.76, m));
		c = mix(c, foam.rgb, crest * (look == 0 ? 0.55 : 0.30) * (1.0 - smoothstep(20.0, 60.0, -v_world.z)));
	} else if (look == 1) {
		float dune = sin(p.x * 0.35 + sin(p.y * 0.18) * 2.2 + p.y * 0.12);
		c = mix(c, foam.rgb, smoothstep(0.55, 0.95, dune) * 0.6);
	} else {
		c = mix(near.rgb, deep.rgb, 0.35 * n);
	}
	ALBEDO = hazed(c, v_world.z);
}
