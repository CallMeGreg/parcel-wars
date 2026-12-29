// Prints a picture in one ink on coloured paper, like a postage stamp.
shader_type canvas_item;

uniform vec4 dark : source_color = vec4(0.10, 0.14, 0.25, 1.0);
uniform vec4 light : source_color = vec4(1.0, 0.97, 0.91, 1.0);

void fragment() {
	vec4 t = texture(TEXTURE, UV);
	float l = dot(t.rgb, vec3(0.30, 0.55, 0.15));
	vec2 p = FRAGCOORD.xy * 0.34;
	float screen = 0.5 + 0.25 * (sin(p.x + p.y) + sin(p.x - p.y));
	float v = smoothstep(0.10, 0.92, l + (screen - 0.5) * 0.22);
	COLOR = vec4(mix(dark.rgb, light.rgb, v), t.a);
}
