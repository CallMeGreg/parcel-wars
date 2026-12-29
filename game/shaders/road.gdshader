// The road. `look`: 0 concrete bridge, 1 desert asphalt, 2 wet city street, 3 paper.
shader_type spatial;
render_mode unshaded, skip_vertex_transform, cull_disabled, shadows_disabled, ambient_light_disabled, fog_disabled;

#include "res://shaders/world.gdshaderinc"

uniform int look = 0;
uniform float travel = 0.0;
uniform vec4 base : source_color = vec4(0.78, 0.75, 0.80, 1.0);
uniform vec4 dark : source_color = vec4(0.70, 0.66, 0.74, 1.0);
uniform vec4 line : source_color = vec4(1.0, 0.97, 0.90, 1.0);
uniform vec4 edge : source_color = vec4(0.95, 0.80, 0.35, 1.0);
varying vec3 v_world;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float noise(vec2 p) {
	vec2 i = floor(p), f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1, 0)), f.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), f.x), f.y);
}

float stripe(float x, float at, float w) {
	float px = fwidth(x);
	return 1.0 - smoothstep(w - px, w + px, abs(x - at));
}

void vertex() {
	vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_world = w;
	VERTEX = (VIEW_MATRIX * vec4(bent(w), 1.0)).xyz;
}

void fragment() {
	float x = v_world.x;
	float s = -v_world.z + travel;
	float far = smoothstep(18.0, 46.0, -v_world.z);
	vec3 c = base.rgb;
	float dash = step(fract(s / 4.0), 0.55);
	if (look == 0) {
		// Slabs with joints, a little stained.
		float slab = floor(s / 6.0);
		c = mix(c, dark.rgb, 0.35 * hash(vec2(slab, floor((x + 6.0) / 3.0))));
		c = mix(c, dark.rgb, 0.55 * noise(vec2(x * 1.3, s * 0.55)) * (1.0 - far));
		c = mix(c, dark.rgb * 0.82, stripe(mod(s, 6.0), 3.0, 0.045) * (1.0 - far));
		c = mix(c, line.rgb, (stripe(x, -1.5, 0.075) + stripe(x, 1.5, 0.075)) * dash * 0.95);
		c = mix(c, edge.rgb, stripe(abs(x), 4.32, 0.07));
	} else if (look == 1) {
		c = mix(c, dark.rgb, 0.7 * noise(vec2(x * 2.0, s * 0.35)) * (1.0 - far * 0.6));
		float sand = smoothstep(3.3, 5.0, abs(x) + 1.3 * noise(vec2(x, s * 0.45)) - 0.5);
		c = mix(c, edge.rgb, sand * 0.85);
		c = mix(c, line.rgb, (stripe(x, -1.5, 0.08) + stripe(x, 1.5, 0.08)) * dash * (0.55 + 0.45 * noise(vec2(x * 9.0, s * 3.0))));
	} else if (look == 2) {
		float wet = smoothstep(0.35, 0.75, noise(vec2(x * 0.7, s * 0.28)));
		c = mix(c, dark.rgb, 0.5 * noise(vec2(x * 3.0, s * 1.5)) * (1.0 - far));
		// Puddles hold the neon.
		vec3 neon = mix(vec3(0.95, 0.22, 0.62), vec3(0.15, 0.78, 0.95), step(0.0, sin(s * 0.21) + 0.3 * sin(s * 0.67)));
		float shine = wet * (0.16 + 0.12 * sin(s * 2.2 + x * 3.0 + TIME * 1.4));
		c += neon * shine * smoothstep(0.4, 4.4, abs(x) + 1.0);
		c = mix(c, line.rgb, (stripe(x, -1.5, 0.07) + stripe(x, 1.5, 0.07)) * dash * 0.9);
		c = mix(c, edge.rgb, stripe(abs(x), 4.32, 0.06));
	} else {
		// Ruled paper, with the red margin line of a school book and post marks.
		float rule = stripe(mod(s, 1.5), 0.75, 0.018) * (1.0 - far);
		c = mix(c, dark.rgb, rule * 0.9);
		c = mix(c, dark.rgb, 0.22 * noise(vec2(x * 0.8, s * 0.8)));
		c = mix(c, line.rgb, (stripe(x, -1.5, 0.05) + stripe(x, 1.5, 0.05)) * dash);
		c = mix(c, edge.rgb, stripe(abs(x), 4.3, 0.05));
	}
	float rim = smoothstep(4.5, 4.8, abs(x));
	c = mix(c, dark.rgb * 0.8, rim * (look == 3 ? 0.2 : 0.6));
	ALBEDO = hazed(c, v_world.z);
}
