shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
// Rauchband (UV.y von unten nach oben), mit kegel der Lichtkegel eines Scheinwerfers, mit schwaden eine ziehende Wolke im Raum.
uniform float uhr = 0.0;
uniform bool kegel = false;
uniform bool schwaden = false;
uniform vec4 ton : source_color = vec4(0.85, 0.82, 0.90, 0.35);

float zufall(vec2 p) {
	vec3 q = fract(vec3(p.xyx) * 0.1031);
	q += dot(q, q.yzx + 33.33);
	return fract((q.x + q.y) * q.z);
}

float rausch(vec2 p) {
	vec2 g = floor(p) + 100.0;
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(zufall(g), zufall(g + vec2(1, 0)), f.x), mix(zufall(g + vec2(0, 1)), zufall(g + vec2(1, 1)), f.x), f.y);
}

void vertex() {
	if (!kegel && !schwaden) {
		float h = 1.0 - UV.y;
		VERTEX.x = VERTEX.x * (0.25 + 1.9 * h) + 0.035 * h * sin(h * 9.0 - uhr * 1.6) + 0.02 * h * sin(h * 17.0 - uhr * 2.3);
		VERTEX.z += 0.03 * h * sin(h * 7.0 - uhr * 1.1);
	}
}

void fragment() {
	ALBEDO = ton.rgb;
	if (schwaden) {
		vec2 q = UV * vec2(3.2, 2.2) + vec2(uhr * 0.05, uhr * 0.03) + MODEL_MATRIX[3].xz * 3.0;
		q += 0.7 * vec2(rausch(q * 1.3 + uhr * 0.07), rausch(q * 1.3 + 9.0));
		float w = rausch(q) * 0.55 + rausch(q * 2.2 + 4.0) * 0.30 + rausch(q * 4.7 + 8.0) * 0.15;
		vec2 r = smoothstep(vec2(0.0), vec2(0.35), UV) * smoothstep(vec2(1.0), vec2(0.65), UV);
		ALPHA = ton.a * smoothstep(0.32, 0.78, w) * r.x * r.y;
	} else if (kegel) {
		float rand = pow(abs(dot(normalize(NORMAL), VIEW)), 2.2);
		ALPHA = ton.a * rand * smoothstep(1.0, 0.25, UV.y * 2.0) * smoothstep(0.0, 0.05, UV.y);
	} else {
		float h = 1.0 - UV.y;
		ALPHA = ton.a * smoothstep(0.0, 0.08, h) * pow(1.0 - h, 1.3) * smoothstep(0.0, 0.35, UV.x) * smoothstep(1.0, 0.65, UV.x);
	}
}
