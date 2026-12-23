shader_type spatial;
// Stumpfe, abgenutzte Flächen für Marias Wagen und die Fahrt: Vertexfarbe ohne Glanz, dazu Flecken, Kratzer und Risse.
// dreck 0 macht die Fläche nur matt, so ist es bei Haut und Stoff.
uniform float dreck = 0.0;
// 1 macht aus der Fläche ein leuchtendes Fenster
uniform float leuchtet = 0.0;
// Pilze: Häuser schwanken, unten stehen sie fest
uniform float wabern = 0.0;
// Pilze: Laternen sacken zusammen und verlaufen
uniform float zerlaufen = 0.0;
uniform float uhr = 0.0;
varying vec3 ort;

float wert(vec3 p) {
	return fract(sin(dot(p, vec3(127.1, 311.7, 74.7))) * 43758.5453);
}

float rauschen(vec3 p) {
	vec3 k = floor(p);
	vec3 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(mix(wert(k), wert(k + vec3(1, 0, 0)), f.x), mix(wert(k + vec3(0, 1, 0)), wert(k + vec3(1, 1, 0)), f.x), f.y),
		mix(mix(wert(k + vec3(0, 0, 1)), wert(k + vec3(1, 0, 1)), f.x), mix(wert(k + vec3(0, 1, 1)), wert(k + vec3(1, 1, 1)), f.x), f.y), f.z);
}

void vertex() {
	ort = VERTEX;
	float h = VERTEX.y;
	if (wabern > 0.001) {
		float w = wabern * smoothstep(0.0, 6.0, h);
		VERTEX.x += w * (0.75 * sin(h * 0.55 + uhr * 1.3) + 0.35 * sin(h * 1.3 - uhr * 0.9 + VERTEX.x * 0.6));
		VERTEX.z += w * 0.65 * sin(h * 0.7 + uhr * 1.1 + VERTEX.x * 0.8);
		VERTEX.y += w * 0.45 * sin(VERTEX.x * 0.9 + uhr * 1.5);
	}
	if (zerlaufen > 0.001) {
		float oben = smoothstep(0.8, 4.6, h);
		VERTEX.y = h - zerlaufen * oben * (1.5 + 0.4 * sin(uhr * 1.4));
		VERTEX.x += zerlaufen * (0.40 * sin(h * 1.9 + uhr * 1.6) * smoothstep(0.0, 1.5, h) + 0.7 * oben * oben);
		VERTEX.xz *= 1.0 + zerlaufen * 1.2 * smoothstep(1.2, 0.0, h);
	}
}

void fragment() {
	vec3 c = COLOR.rgb;
	if (dreck > 0.001) {
		float fleck = rauschen(ort * 9.0) * 0.6 + rauschen(ort * 31.0) * 0.4;
		float staub = rauschen(ort * 170.0);
		// Risse: schmale Linien, wo zwei Rauschfelder sich kreuzen
		float riss = 1.0 - smoothstep(0.0, 0.030, abs(rauschen(ort * 21.0 + rauschen(ort * 60.0) * 0.7) - 0.5));
		riss *= smoothstep(0.50, 0.68, rauschen(ort * 5.0 + 11.0));
		// Kratzer: lang gezogen entlang der Fahrtrichtung
		float kratzer = smoothstep(0.80, 0.90, rauschen(vec3(ort.x * 90.0, ort.y * 190.0, ort.z * 5.0))) * smoothstep(0.52, 0.66, rauschen(ort * 3.0 + 4.0));
		c = mix(c, c * vec3(0.56, 0.44, 0.31), dreck * smoothstep(0.44, 0.74, fleck));
		c = mix(c, vec3(0.42, 0.34, 0.24), dreck * 0.22 * staub);
		c *= 1.0 - 0.62 * dreck * riss;
		c = mix(c, vec3(0.30, 0.25, 0.20), 0.55 * dreck * kratzer);
	}
	ALBEDO = c * (1.0 - leuchtet);
	ROUGHNESS = 0.96;
	SPECULAR = 0.12;
	float rand = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0);
	EMISSION = c * leuchtet * 1.25 + (1.0 - leuchtet) * 0.10 * rand * smoothstep(0.15, 0.7, abs(NORMAL.x)) * vec3(1.0, 0.66, 0.42);
}
