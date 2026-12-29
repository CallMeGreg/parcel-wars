// Everyone in a crowd, one draw per kind. UV2.x says which part of the body a vertex belongs to: 0 body, 1 and 2 feet, 3 and 4 hands,
// 5 head and hats. INSTANCE_CUSTOM: x phase, y white flash, z condition (1 fire, 2 frost, 3 gold), w how much it hops or sways.
shader_type spatial;
render_mode unshaded, skip_vertex_transform, cull_back, shadows_disabled, ambient_light_disabled, fog_disabled;

#include "res://shaders/world.gdshaderinc"

uniform float outline = 0.034;
uniform float pace = 9.0;
uniform float stride = 0.16;

varying vec3 v_normal;
varying vec3 v_world;
varying float v_ink;
varying float v_gloss;
varying vec2 v_state;

void vertex() {
	vec4 mine = INSTANCE_CUSTOM;
	float part = UV2.x;
	float swing = TIME * pace + mine.x * TAU;
	float s = sin(swing);
	vec3 p = VERTEX;
	float moving = mine.w;
	if (part > 0.5 && part < 1.5) {
		p.z += s * stride * moving;
		p.y += max(cos(swing), 0.0) * 0.12 * moving;
	} else if (part > 1.5 && part < 2.5) {
		p.z -= s * stride * moving;
		p.y += max(-cos(swing), 0.0) * 0.12 * moving;
	} else {
		float up = abs(s);
		p.y += up * 0.07 * moving;
		p.x += sin(swing) * 0.03 * moving * (0.4 + p.y);
		if (part > 2.5 && part < 3.5) {
			p.z -= s * stride * 0.6 * moving;
		} else if (part > 3.5 && part < 4.5) {
			p.z += s * stride * 0.6 * moving;
		}
	}
	vec3 n = normalize(mat3(MODEL_MATRIX) * NORMAL);
	vec3 w = (MODEL_MATRIX * vec4(p, 1.0)).xyz;
	float far = clamp(-w.z / 46.0, 0.0, 1.0);
	w += n * UV.x * outline * mix(1.0, 1.5, far);
	v_ink = UV.x;
	v_gloss = UV.y;
	v_state = mine.yz;
	v_world = w;
	v_normal = n;
	VERTEX = (VIEW_MATRIX * vec4(bent(w), 1.0)).xyz;
}

void fragment() {
	vec3 v = normalize(CAMERA_POSITION_WORLD - v_world);
	vec3 paint = COLOR.rgb;
	float state = v_state.y;
	vec3 c;
	if (v_ink > 0.5) {
		c = ink.rgb;
	} else {
		if (state > 2.5) {
			paint = mix(vec3(1.0, 0.62, 0.08), paint, 0.12);
		} else if (state > 1.5) {
			paint = mix(vec3(0.36, 0.72, 1.0), paint, 0.42);
		}
		c = toon(paint, normalize(v_normal), v, v_gloss + (state > 2.5 ? 0.6 : 0.0));
		if (state > 0.5 && state < 1.5) {
			c = mix(c, vec3(1.0, 0.30, 0.02), 0.45 + 0.25 * sin(TIME * 21.0 + v_world.x * 9.0));
		}
	}
	c = mix(c, vec3(1.0), v_state.x * (v_ink > 0.5 ? 0.3 : 0.9));
	ALBEDO = hazed(c, v_world.z);
}
