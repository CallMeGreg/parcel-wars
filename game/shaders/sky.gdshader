// The backdrop: a gradient with a sun, and stars at night. A large card far behind everything.
shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled, ambient_light_disabled, fog_disabled;

uniform vec4 top : source_color = vec4(0.22, 0.60, 0.92, 1.0);
uniform vec4 low : source_color = vec4(0.55, 0.85, 0.90, 1.0);
uniform vec4 sun_paint : source_color = vec4(1.0, 0.95, 0.75, 1.0);
uniform vec2 sun_at = vec2(0.68, 0.62);
uniform float sun_size = 0.045;
uniform float stars = 0.0;
uniform float aspect = 2.0;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

void fragment() {
	float y = 1.0 - UV.y;
	vec3 c = mix(low.rgb, top.rgb, smoothstep(0.42, 0.95, y));
	vec2 d = (vec2(UV.x, y) - sun_at) * vec2(aspect, 1.0);
	float r = length(d);
	c = mix(c, sun_paint.rgb, (1.0 - smoothstep(sun_size, sun_size + 0.004, r)) * sun_paint.a);
	c += sun_paint.rgb * sun_paint.a * 0.22 * exp(-r * 7.0);
	if (stars > 0.0) {
		vec2 g = vec2(UV.x * aspect, y) * 70.0;
		vec2 i = floor(g);
		float h = hash(i);
		vec2 o = vec2(hash(i + 7.0), hash(i + 13.0)) * 0.7 + 0.15;
		c += stars * step(0.92, h) * (1.0 - smoothstep(0.03, 0.10, length(fract(g) - o))) * (0.6 + 0.4 * sin(TIME * 2.0 + h * 90.0)) * smoothstep(0.45, 0.7, y);
	}
	ALBEDO = c;
}
