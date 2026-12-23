shader_type spatial;
// Augapfel mit Radius 1, Blick nach +Z: Lederhaut mit Adern, Iris mit Fasern, Pupille, darin das Spiegelbild des Messers.
uniform vec3 weiss : source_color = vec3(0.941, 0.788, 0.769);
uniform vec3 iris : source_color = vec3(0.45, 0.42, 0.16);
uniform vec3 innenring : source_color = vec3(0.765, 0.557, 0.247);
uniform float pupille = 0.3;
uniform float irisgroesse = 0.62;
uniform float adern = 5.0;
uniform float messerbild = 0.0;
uniform float seite = 1.0;
varying vec3 ort;

float z1(float n) { return fract(sin(n * 91.17) * 43758.5453); }
float wert(vec2 p) {
	vec2 g = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	float a = dot(g, vec2(1.0, 57.0));
	return mix(mix(z1(a), z1(a + 1.0), f.x), mix(z1(a + 57.0), z1(a + 58.0), f.x), f.y);
}
// Abstand zu einem Vieleck aus der Klinge, 0 bis 1 in der Pupille
float messerform(vec2 p) {
	float w = -0.62;
	p = vec2(p.x * cos(w) - p.y * sin(w), p.x * sin(w) + p.y * cos(w));
	float t = p.y;
	float klinge = step(-0.12, t) * step(t, 0.80) * step(p.x, 0.13 - 0.10 * pow(max(t, 0.0) / 0.8, 2.5)) * step(-0.17 + 0.19 * pow(max(t, 0.0) / 0.8, 2.0), p.x);
	float griff = step(-0.72, t) * step(t, -0.15) * step(abs(p.x), 0.085 + 0.012 * sin(t * 14.0));
	return klinge + 0.6 * griff;
}

void vertex() {
	ort = VERTEX;
}

void fragment() {
	vec3 p = normalize(ort);
	float r = length(p.xy) / max(irisgroesse, 0.01);
	float w = atan(p.y, p.x);
	vec3 c = weiss * (0.86 + 0.14 * smoothstep(0.2, 0.95, p.z));
	c = mix(c, weiss * vec3(1.0, 0.62, 0.56), 0.55 * smoothstep(0.55, 0.05, p.z));
	float rau = 0.55;
	// Adern laufen vom Rand auf die Iris zu, wackeln und verzweigen sich
	float feld = 0.0;
	for (int i = 0; i < 3; i++) {
		float f = float(i);
		float zahl = max(adern, 1.0) * (1.0 + f);
		float q = w + (0.10 / (1.0 + f)) * (wert(vec2(r * 7.0 + f * 9.0, floor(w)) * 1.7) - 0.5) * 6.0 * 0.6 + 0.05 * sin(r * 23.0 + f * 2.0 + w * 2.0);
		float a = q / TAU * zahl + 0.5 * f + 0.3 * seite;
		float d = abs(fract(a) - 0.5) / zahl * TAU * r;
		float ab = 1.10 + 0.55 * z1(floor(a) + f * 31.0);
		float dick = (0.016 - 0.004 * f) * smoothstep(ab, ab + 0.9, r) + 0.002;
		feld = max(feld, (1.0 - smoothstep(dick * 0.45, dick, d)) * smoothstep(ab - 0.05, ab + 0.10, r) * (0.9 - 0.2 * f));
	}
	c = mix(c, vec3(0.50, 0.03, 0.04), feld * step(0.5, adern));
	// Gelbliche Schlieren und ein trüber Rand
	c *= mix(vec3(1.0), vec3(0.86, 0.76, 0.56), 0.75 * smoothstep(0.40, 0.75, wert(p.xy * 3.1 + seite * 4.0)));
	// Iris: Fasern, dunkler Rand, heller Kranz um die Pupille
	float faser = wert(vec2(w * 26.0, r * 3.0)) * 0.6 + wert(vec2(w * 61.0 + 5.0, r * 6.0)) * 0.4;
	vec3 ir = iris * (0.40 + 1.25 * faser);
	ir = mix(ir, innenring * (0.6 + faser), smoothstep(pupille + 0.22, pupille + 0.03, r) * 0.8);
	ir *= 1.0 - 0.75 * smoothstep(0.80, 1.0, r);
	c = mix(ir, c, smoothstep(0.965, 1.04, r));
	float pup = pupille * (1.0 + 0.025 * sin(w * 9.0) + 0.02 * wert(vec2(w * 7.0, 2.0)));
	float innen = 1.0 - smoothstep(pup - 0.025, pup + 0.01, r);
	c = mix(c, vec3(0.008, 0.005, 0.010), innen);
	EMISSION = vec3(0.0);
	if (messerbild > 0.0 && r < pupille * 1.05) {
		vec2 q = p.xy / (irisgroesse * pupille);
		float m = messerform(q);
		vec3 glanz = m > 0.8 ? mix(vec3(0.62, 0.56, 0.48), vec3(0.86, 0.82, 0.74), smoothstep(-0.2, 0.8, q.y)) : vec3(0.46, 0.25, 0.09);
		EMISSION = glanz * step(0.3, m) * innen * messerbild * 1.1;
		EMISSION += vec3(0.42, 0.17, 0.08) * innen * messerbild * 0.35 * smoothstep(0.3, 1.0, length(q));
	}
	ALBEDO = c;
	ROUGHNESS = rau;
	SPECULAR = 0.18;
	// Feucht, aber nur mit einem kleinen Glanzlicht
	CLEARCOAT = 0.30;
	CLEARCOAT_ROUGHNESS = 0.06;
}
