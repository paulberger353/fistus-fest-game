// Gemeinsame Oberflächen für Figuren und Kulisse. Jede Fläche trägt in UV.y ihre Stoffklasse: 3 + Klasse.
// Glanz entsteht aus Rauheit, dazu eine gemalte Spiegelung in harten Bändern, damit der kantige Stil bleibt.
// Klassen: 0 Standard, 1 Metall, 2 Lack, 3 Leder, 4 Stoff, 5 Haut, 6 Holz, 7 Glas, 8 nass, 9 Gummi, 10 Haar, 11 Putz
const float RAUHEIT[12] = {0.72, 0.34, 0.26, 0.40, 0.95, 0.56, 0.60, 0.10, 0.13, 0.84, 0.46, 0.92};
const float GLANZ[12] = {0.35, 0.65, 0.60, 0.50, 0.12, 0.42, 0.32, 0.75, 0.70, 0.22, 0.45, 0.14};
const float METALL[12] = {0.0, 0.45, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0};
// Stärke der gemalten Spiegelung von vorn und am streifenden Rand
const float SPIEGELT[12] = {0.0, 0.42, 0.13, 0.05, 0.0, 0.015, 0.02, 0.20, 0.17, 0.0, 0.03, 0.0};
const float AM_RAND[12] = {0.04, 0.35, 0.42, 0.22, 0.0, 0.08, 0.12, 0.70, 0.60, 0.05, 0.12, 0.02};
// Wie stark der farbige Saum auf der Klasse liegt
const float SAUM[12] = {1.0, 1.1, 1.1, 1.0, 0.75, 1.0, 1.0, 1.3, 1.2, 0.8, 1.2, 0.8};

global uniform vec3 spiegel_oben : source_color;
global uniform vec3 spiegel_unten : source_color;
global uniform vec3 spiegel_licht : source_color;

int stoffklasse(vec2 uv) {
	return uv.y > 2.5 ? clamp(int(uv.y - 2.5), 0, 11) : 0;
}

// Eingebackene Helligkeit je Fläche. Schatten kippen leicht ins Lila.
vec3 gebacken(vec2 uv) {
	float w = uv.y > 2.5 ? uv.x : 1.0;
	return w * mix(vec3(1.0), vec3(1.0, 0.90, 1.08), clamp((1.0 - w) * 1.4, 0.0, 1.0));
}

// Der gemalte Raum um die Figur: dunkler Boden, Lichtband auf Kopfhöhe, Decke, dazu zwei schmale Lampenstreifen
vec3 spiegelung(vec3 r) {
	float w = atan(r.z, r.x) * 2.546;
	float zack = 0.05 * (abs(fract(w) - 0.5) * 4.0 - 1.0);
	float h = r.y + zack;
	vec3 c = mix(spiegel_unten, spiegel_oben, step(-0.06, h));
	c = mix(c, spiegel_oben * 0.55, step(0.52, h));
	float band = step(0.10, h) * step(h, 0.24) * step(0.30, fract(w * 0.5));
	float lampe = step(0.60, h) * step(h, 0.74) * step(0.55, fract(w * 0.75 + 0.2));
	return c + spiegel_licht * (band + lampe);
}

float streu(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

// Eckige Flecken: Zufallswert der nächsten Zelle, y ist der Abstand zur Zellgrenze
vec2 scherben(vec2 p) {
	vec2 g = floor(p);
	float a = 9.0;
	float b = 9.0;
	float wert = 0.0;
	for (int x = -1; x <= 1; x++) for (int y = -1; y <= 1; y++) {
		vec2 n = g + vec2(float(x), float(y));
		vec2 o = vec2(streu(n), streu(n + 19.7));
		float d = distance(n + o, p);
		if (d < a) { b = a; a = d; wert = fract(o.x * 7.31 + o.y * 3.17); }
		else if (d < b) { b = d; }
	}
	return vec2(wert, b - a);
}

// Kurze gerade Kratzer in zufälliger Richtung
float kratzer(vec2 p, float dichte) {
	vec2 z = floor(p);
	float wahl = streu(z + 3.1);
	if (wahl > dichte) return 0.0;
	float dreh = streu(z + 8.4) * 3.14159;
	vec2 q = fract(p) - 0.5;
	q = vec2(q.x * cos(dreh) + q.y * sin(dreh), q.y * cos(dreh) - q.x * sin(dreh));
	return step(abs(q.y), 0.018) * step(abs(q.x), 0.18 + 0.2 * streu(z + 5.5));
}

// Höchstens eine Lache je Zelle, sie bleibt mit Abstand darin. Sonst schnitte die Zellgrenze sie gerade ab
float lache(vec2 p) {
	vec2 z = floor(p);
	if (streu(z + 5.7) > 0.17) return 0.0;
	vec2 q = fract(p) - 0.5 - 0.08 * (vec2(streu(z + 1.3), streu(z + 9.1)) * 2.0 - 1.0);
	float w = streu(z + 2.9) * 6.283;
	float krumm = 1.0 + 0.16 * sin(q.x * 13.0 + w) + 0.12 * sin(q.y * 17.0 - w * 2.0);
	return 1.0 - smoothstep(0.10, 0.29, length(q) * krumm);
}

// Schmutz, Flecken und Kratzer. ort und normale in der Welt, staerke 0 bis 1.
// Rechnet nur in der Nähe, in der Ferne sieht man es ohnehin nicht.
void abnutzen(inout vec3 farbe, inout float rau, inout float glanz, int klasse, vec3 ort, vec3 normale, float staerke, float fern) {
	float nah = 1.0 - smoothstep(9.0, 15.0, fern);
	if (staerke * nah < 0.01 || klasse == 5 || klasse == 10) return;
	vec3 a = abs(normale);
	vec2 p = a.y > 0.6 ? ort.xz : (a.x > a.z ? ort.zy : ort.xy);
	float k = staerke * nah;
	vec2 gross = scherben(p * 1.7 + 4.0);
	vec2 klein = scherben(p * 7.5);
	// Dunkle Flecken sitzen dort, wo auch der grobe Fleck liegt, so ballt sich der Dreck
	float dreck = step(gross.x, 0.30) * step(klein.x, 0.55) + step(klein.x, 0.07);
	dreck = min(dreck, 1.0);
	bool blank = klasse == 1 || klasse == 2 || klasse == 7;
	farbe *= 1.0 - k * dreck * (blank ? 0.16 : 0.13);
	rau = mix(rau, 0.85, k * dreck * (blank ? 0.55 : 0.2));
	// Unten an Wänden steht der Dreck höher
	if (a.y < 0.5) {
		float saum_hoch = 0.10 + 0.16 * scherben(vec2(p.x * 3.0, 1.0)).x;
		float hoehe = fract(ort.y / 1000.0) * 1000.0;
		farbe *= 1.0 - k * 0.22 * step(hoehe, saum_hoch) * step(0.0, ort.y);
	}
	// Abgestoßene helle Stellen
	float hell = step(0.955, klein.x) * step(0.12, klein.y);
	farbe = mix(farbe, farbe * 1.35 + 0.015, k * hell);
	if (klasse == 1 || klasse == 2 || klasse == 6 || klasse == 3) {
		float s = kratzer(p * 3.1, 0.35) + kratzer(p * 6.3 + 7.0, 0.25);
		farbe = mix(farbe, klasse == 6 ? farbe * 0.6 : farbe * 1.5 + 0.03, k * min(s, 1.0) * 0.7);
		rau = mix(rau, 0.7, min(s, 1.0) * k * 0.6);
	}
	// Klebrige, noch nasse Stellen auf dem Boden: krumme Lachen, die zum Rand hin trocknen
	if (a.y > 0.6 && klasse != 4) {
		float nass = lache(p * 0.95);
		rau = mix(rau, 0.42, k * nass);
		glanz = mix(glanz, 0.55, k * nass * nass);
		farbe *= 1.0 - 0.14 * k * nass;
	}
}
