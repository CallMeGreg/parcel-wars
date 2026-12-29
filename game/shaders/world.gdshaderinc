// Shared by everything that stands in the world: the road curls away over the horizon, light comes in two tones, and far things
// fade into the colour of the sky. The values belong to the zone and are set in stage.gd.
//
// The Compatibility renderer passes colours through as they are, so everything here is plain sRGB.

global uniform float bend;
global uniform float sway;
global uniform vec3 sun;
global uniform vec4 lit;
global uniform vec4 shade;
global uniform vec4 haze;
global uniform vec2 haze_range;
global uniform vec4 ink;
global uniform float beat;

vec3 bent(vec3 w) {
	float d = max(-w.z - 2.0, 0.0);
	w.y -= d * d * bend;
	w.x += d * d * sway;
	return w;
}

vec3 toon(vec3 base, vec3 n, vec3 v, float gloss) {
	float l = dot(n, sun);
	float t = smoothstep(-0.08, 0.14, l);
	vec3 c = base * mix(shade.rgb, lit.rgb, t);
	// A soft top light keeps large flat sides from going dead.
	c *= 0.94 + 0.10 * n.y;
	float rim = pow(1.0 - clamp(dot(n, v), 0.0, 1.0), 3.0);
	c += lit.rgb * rim * 0.16 * (0.35 + t);
	vec3 h = normalize(sun + v);
	c += lit.rgb * smoothstep(0.93, 0.97, dot(n, h)) * gloss;
	return c;
}

vec3 hazed(vec3 c, float z) {
	float f = smoothstep(haze_range.x, haze_range.y, -z);
	return mix(c, haze.rgb, f * haze.a);
}
