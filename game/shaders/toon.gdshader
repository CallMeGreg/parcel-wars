// Single objects: crates, props, scenery, bosses. Built by toy.gd: vertex colour is the paint, UV.x marks the outline, UV.y the gloss.
shader_type spatial;
render_mode unshaded, skip_vertex_transform, cull_back, shadows_disabled, ambient_light_disabled, fog_disabled;

#include "res://shaders/world.gdshaderinc"

uniform vec4 tint : source_color = vec4(1.0);
uniform vec4 glow : source_color = vec4(0.0);
uniform float outline = 0.035;

varying vec3 v_normal;
varying vec3 v_world;
varying float v_ink;
varying float v_gloss;

void vertex() {
	vec3 n = normalize(mat3(MODEL_MATRIX) * NORMAL);
	vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_ink = UV.x;
	v_gloss = UV.y;
	w += n * UV.x * outline;
	v_world = w;
	v_normal = n;
	VERTEX = (VIEW_MATRIX * vec4(bent(w), 1.0)).xyz;
}

void fragment() {
	vec3 v = normalize(CAMERA_POSITION_WORLD - v_world);
	vec3 c = v_ink > 0.5 ? ink.rgb : toon(COLOR.rgb * tint.rgb, normalize(v_normal), v, v_gloss);
	c = mix(c, glow.rgb, glow.a * (v_ink > 0.5 ? 0.4 : 1.0));
	ALBEDO = hazed(c, v_world.z);
}
