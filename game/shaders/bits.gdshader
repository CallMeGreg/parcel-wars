// Debris, sparks, confetti, puffs. Each bit is told once where it starts and how it flies; the rest happens here.
// Transform: origin = start, first column = velocity, second = (gravity, spin, size), third = (birth, life, kind).
// kind: 0 chunk, 1 puff, 2 spark, 3 paper.
shader_type spatial;
render_mode unshaded, skip_vertex_transform, cull_disabled, depth_draw_opaque, shadows_disabled, ambient_light_disabled, fog_disabled;

#include "res://shaders/world.gdshaderinc"

uniform float now = 0.0;
uniform float scrolled = 0.0;
varying vec4 v_paint;
varying vec3 v_normal;
varying float v_kind;
varying vec2 v_at;
varying float v_z;

mat3 turn(vec3 a, float r) {
	float c = cos(r), s = sin(r), k = 1.0 - c;
	return mat3(vec3(a.x * a.x * k + c, a.x * a.y * k + a.z * s, a.x * a.z * k - a.y * s),
			vec3(a.x * a.y * k - a.z * s, a.y * a.y * k + c, a.y * a.z * k + a.x * s),
			vec3(a.x * a.z * k + a.y * s, a.y * a.z * k - a.x * s, a.z * a.z * k + c));
}

void vertex() {
	mat4 m = MODEL_MATRIX;
	vec3 start = m[3].xyz;
	vec3 v = m[0].xyz;
	float gravity = m[1].x;
	float spin = m[1].y;
	float size = m[1].z;
	float age = now - m[2].x;
	float life = m[2].y;
	float kind = m[2].z;
	float k = clamp(age / life, 0.0, 1.0);
	v_kind = kind;
	v_paint = COLOR;
	v_at = UV * 2.0 - 1.0;
	float drag = kind > 2.5 ? 2.6 : (kind > 0.5 && kind < 1.5 ? 3.2 : 0.6);
	float glide = (1.0 - exp(-drag * age)) / drag;
	vec3 w = start + v * glide;
	w.y -= 0.5 * gravity * age * age;
	w.z += scrolled - INSTANCE_CUSTOM.x;
	if (kind < 0.5 && w.y < 0.06) {
		w.y = 0.06;
	}
	float s = size * (kind > 0.5 && kind < 1.5 ? (0.5 + 0.9 * sqrt(k)) * (1.0 - k * k) : (1.0 - k * k * k));
	if (age < 0.0 || age >= life) {
		s = 0.0;
	}
	vec3 p = VERTEX;
	if (kind > 0.5 && kind < 2.5) {
		// Faces the camera.
		vec3 right = INV_VIEW_MATRIX[0].xyz;
		vec3 up = INV_VIEW_MATRIX[1].xyz;
		w = bent(w) + (right * v_at.x + up * v_at.y) * s;
		v_normal = vec3(0.0, 1.0, 0.0);
	} else {
		mat3 r = turn(normalize(vec3(0.4 + sin(spin * 3.0), 0.8, cos(spin * 5.0))), age * spin);
		if (kind > 2.5) {
			p.y *= 0.12;
		}
		p = r * p * s;
		v_normal = r * NORMAL;
		w = bent(w) + p;
	}
	v_z = w.z;
	VERTEX = (VIEW_MATRIX * vec4(w, 1.0)).xyz;
}

void fragment() {
	vec3 c = v_paint.rgb;
	if (v_kind > 0.5 && v_kind < 2.5) {
		if (length(v_at) > 1.0) {
			discard;
		}
		c = mix(c, c * 0.82, step(0.15, -v_at.y - v_at.x * 0.3));
	} else {
		c *= mix(shade.rgb, lit.rgb, smoothstep(-0.1, 0.2, dot(normalize(v_normal), sun)));
	}
	ALBEDO = hazed(c, v_z);
}
