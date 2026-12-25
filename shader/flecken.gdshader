shader_type spatial;
#include "res://shader/stoffe.gdshaderinc"
// Wie farbe.gdshader, dazu Blut, Bier und Kotze auf Hemd, Krawatte und Fäusten von Fistus und der Fleck auf seiner Hose.
// UV2.y trägt das Teil: 1 Hose, 2 Hemd, 3 Krawatte, 4 Hand. UV und UV2.x tragen den Ort am stehenden Modell in Metern.
// Nur bei der Hose trägt UV.x den Wert, ab dem die Fläche nass ist (2: nie), und UV.y = 1 den Rand des Flecks.
uniform float saum = 0.35;
uniform float kante = 0.45;
uniform vec3 links : source_color = vec3(1.0, 0.31, 0.75);
uniform vec3 rechts : source_color = vec3(1.0, 0.72, 0.42);
uniform float blut = 0.0;
uniform float bier = 0.0;
uniform float kotze = 0.0;
uniform float nass = 0.0;
uniform vec3 blut_hell : source_color = vec3(0.639, 0.098, 0.118);
uniform vec3 blut_dunkel : source_color = vec3(0.486, 0.008, 0.012);
uniform vec3 bierfarbe : source_color = vec3(0.55, 0.42, 0.16);
uniform vec3 kotzfarbe : source_color = vec3(0.55, 0.58, 0.20);
uniform vec3 nassfarbe : source_color = vec3(0.090, 0.086, 0.106);
uniform vec3 randfarbe : source_color = vec3(0.353, 0.322, 0.212);
instance uniform vec4 toenung : source_color = vec4(1.0);
// Eingebackene Helligkeit steht hier in COLOR.a, geteilt durch diesen Wert (flecken.gd)
const float HELL = 1.5;

vec3 zufall(vec3 p) {
	p = vec3(dot(p, vec3(127.1, 311.7, 74.7)), dot(p, vec3(269.5, 183.3, 246.1)), dot(p, vec3(113.5, 271.9, 124.6)));
	return fract(sin(p) * 43758.5453);
}

// Nächste Zelle: ihr Zufallswert. So entstehen feste, eckige Flecken.
float zelle(vec3 p) {
	vec3 g = floor(p);
	float bester = 9.0;
	float wert = 0.0;
	for (int x = -1; x <= 1; x++) for (int y = -1; y <= 1; y++) for (int z = -1; z <= 1; z++) {
		vec3 n = g + vec3(float(x), float(y), float(z));
		vec3 z3 = zufall(n);
		float d = distance(n + z3, p);
		if (d < bester) { bester = d; wert = fract(z3.x * 7.31 + z3.y * 3.17); }
	}
	return wert;
}

void fragment() {
	vec3 grund = COLOR.rgb;
	vec3 p = vec3(UV, UV2.x);
	int teil = int(UV2.y + 0.5);
	// Hose, Hemd und Krawatte sind Stoff, die Hände Haut. Sonst gilt die Klasse der Fläche, sie steht über 10 in UV2.y.
	int klasse = teil == 4 ? 5 : (teil >= 1 && teil <= 3 ? 4 : teil >= 10 ? clamp(teil - 10, 0, 11) : 0);
	if (teil == 3) klasse = 2;
	float rau = klasse == 2 ? 0.45 : RAUHEIT[klasse];
	float glanz = GLANZ[klasse];
	if (teil >= 2 && teil < 10) {
		// Unten am Hemd und auf der Brust landet mehr als am Rücken
		float vorn = teil == 2 ? smoothstep(-0.10, 0.06, p.z) * 0.8 + 0.2 : 1.0;
		float gross = teil == 4 ? 46.0 : 15.0;
		float a = zelle(p * gross + 3.0);
		float b = zelle(p * gross * 0.8 + 17.0);
		float c = zelle(p * gross * 0.6 + 41.0);
		if (b < bier * 0.50 * vorn && teil != 4) { grund = mix(grund, bierfarbe, 0.55); rau = 0.3; glanz = 0.5; }
		if (c < kotze * 0.55 * vorn) { grund = mix(grund, kotzfarbe, 0.85); rau = 0.22; glanz = 0.6; }
		if (a < blut * 0.55 * vorn) { grund = mix(blut_dunkel, blut_hell, step(blut * 0.25 * vorn, a)); rau = 0.2; glanz = 0.65; }
	} else if (teil == 1 && nass > 0.0 && UV.x <= nass + 0.001) {
		if (UV.y > 0.5) { grund = randfarbe; }
		else { grund = nassfarbe; rau = 0.13; glanz = 0.7; }
	}
	float w = COLOR.a * HELL;
	ALBEDO = grund * toenung.rgb * w * mix(vec3(1.0), vec3(1.0, 0.90, 1.08), clamp((1.0 - w) * 1.4, 0.0, 1.0));
	ROUGHNESS = rau;
	SPECULAR = glanz;
	METALLIC = METALL[klasse];
	RIM = saum;
	RIM_TINT = 0.4;
	float flach = 1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	EMISSION = kante * SAUM[klasse] * pow(flach, 2.5) * smoothstep(0.15, 0.7, abs(NORMAL.x)) * mix(links, rechts, step(0.0, NORMAL.x));
	float s = mix(SPIEGELT[klasse], AM_RAND[klasse], pow(flach, 4.0));
	if (s > 0.012) {
		vec3 r = (INV_VIEW_MATRIX * vec4(reflect(-VIEW, NORMAL), 0.0)).xyz;
		EMISSION += s * (1.0 - smoothstep(0.3, 0.8, rau)) * spiegelung(r) * (klasse == 1 ? ALBEDO * 1.6 + 0.12 : vec3(1.0));
	}
}
