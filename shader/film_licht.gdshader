shader_type spatial;
render_mode blend_add, unshaded, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;
// Lichtkreise, Staub und Funkelsterne der Filmszenen, immer zur Kamera gedreht.
// art: 0 Lichtkreis, 1 Staub, 2 Stern. INSTANCE_CUSTOM: Zufall, Tempo, Größe, frei. uhr läuft in Sekunden.
uniform int art = 0;
uniform float uhr = 0.0;
uniform float hell = 1.0;
varying vec4 eigen;

void vertex() {
	eigen = INSTANCE_CUSTOM;
	vec3 weg = vec3(0.0);
	if (art == 1) {
		float t = uhr * (0.2 + eigen.y) + eigen.x * 40.0;
		weg = vec3(sin(t * 0.7) * 0.10, mod(eigen.x * 7.0 + uhr * 0.02 * (0.5 + eigen.y), 1.0) * 0.25 + sin(t) * 0.04, cos(t * 0.5) * 0.08);
	} else if (art == 0) {
		weg = vec3(sin(uhr * eigen.y * 0.7 + eigen.x * 30.0) * 0.10, sin(uhr * eigen.y * 1.9 + eigen.x * 50.0) * 0.06, 0.0);
	}
	float g = length(MODEL_MATRIX[0].xyz);
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(vec4(INV_VIEW_MATRIX[0].xyz * g, 0.0), vec4(INV_VIEW_MATRIX[1].xyz * g, 0.0), vec4(INV_VIEW_MATRIX[2].xyz * g, 0.0), vec4(MODEL_MATRIX[3].xyz + weg, 1.0));
}

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float d = length(p);
	float a;
	if (art == 0) {
		// Achteckige Blende, am Rand heller
		float w = atan(p.y, p.x);
		float k = d * cos(mod(w, TAU / 8.0) - TAU / 16.0) / 0.95;
		a = (1.0 - smoothstep(0.93, 1.0, k)) * (0.55 + 0.20 * smoothstep(0.55, 0.95, k));
		a *= 0.85 + 0.15 * sin(uhr * (0.4 + eigen.y) + eigen.x * 60.0);
	} else if (art == 1) {
		a = pow(max(1.0 - d, 0.0), 2.0) * (0.5 + 0.5 * sin(uhr * (1.5 + eigen.y * 3.0) + eigen.x * 90.0));
	} else {
		float strahl = max(1.0 - abs(p.x) * 26.0 * (0.12 + abs(p.y)), 0.0) * (1.0 - abs(p.y)) + max(1.0 - abs(p.y) * 26.0 * (0.12 + abs(p.x)), 0.0) * (1.0 - abs(p.x));
		vec2 q = vec2(p.x + p.y, p.x - p.y) * 1.25;
		strahl += 0.35 * max(1.0 - abs(q.x) * 30.0 * (0.15 + abs(q.y)), 0.0) * max(1.0 - abs(q.y), 0.0) + 0.35 * max(1.0 - abs(q.y) * 30.0 * (0.15 + abs(q.x)), 0.0) * max(1.0 - abs(q.x), 0.0);
		a = strahl + 0.5 * pow(max(1.0 - d * 1.6, 0.0), 3.0);
		a *= COLOR.a;
	}
	ALBEDO = COLOR.rgb * (art == 2 ? vec3(1.0, 0.80, 0.55) : vec3(1.0)) * hell * a;
}
