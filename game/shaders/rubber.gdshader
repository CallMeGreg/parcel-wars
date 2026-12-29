// A rubber stamp never prints evenly.
shader_type canvas_item;

uniform sampler2D wear : repeat_enable, filter_linear_mipmap;

void fragment() {
	COLOR.a *= mix(0.35, 0.92, texture(wear, FRAGCOORD.xy * SCREEN_PIXEL_SIZE * vec2(1.6, 3.2)).r);
}
