shader_type spatial;
render_mode cull_disabled;
// Haut und Stoff der Filmfiguren, matt und derb: Vertexfarbe, sanft gebrochene Kanten, schmaler Saum.
// Poren, Fältchen, Schmutz und Knitter entstehen hier, alle Maße in Metern.
// UV.x mischt bei der Haut die Farbe der Augenringe hinzu, UV.y die der Nase. Auf dem Stoff heißt UV.y = 1: hier landen Flecken.
uniform float kantig = 0.55;
uniform float rau = 0.92;
uniform float kante = 0.10;
uniform float nass = 0.0;
uniform float gewebe = 0.0;
uniform bool haut = false;
uniform vec3 ring : source_color = vec3(0.553, 0.224, 0.278);
uniform vec3 nase : source_color = vec3(0.851, 0.396, 0.325);
uniform vec3 links : source_color = vec3(0.86, 0.52, 0.28);
uniform vec3 rechts : source_color = vec3(0.62, 0.66, 0.48);
uniform float schmutz = 0.0;
uniform float blut = 0.0;
uniform float bier = 0.0;
uniform float kotze = 0.0;
varying vec3 ort;

float wuerfel(vec3 p) {
	p = fract(p * 0.1031);
	p += dot(p, p.zyx + 31.32);
	return fract((p.x + p.y) * p.z);
}

float rausch(vec3 p) {
	vec3 g = floor(p);
	vec3 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	g += 200.0;
	return mix(mix(mix(wuerfel(g), wuerfel(g + vec3(1, 0, 0)), f.x), mix(wuerfel(g + vec3(0, 1, 0)), wuerfel(g + vec3(1, 1, 0)), f.x), f.y),
		mix(mix(wuerfel(g + vec3(0, 0, 1)), wuerfel(g + vec3(1, 0, 1)), f.x), mix(wuerfel(g + vec3(0, 1, 1)), wuerfel(g + vec3(1, 1, 1)), f.x), f.y), f.z);
}

// Drei Lagen, 0 bis 1
float wolke(vec3 p) {
	return rausch(p) * 0.55 + rausch(p * 2.13 + 7.0) * 0.29 + rausch(p * 4.41 + 19.0) * 0.16;
}

// Neigt die Fläche nach einem Höhenfeld in Metern
vec3 beule(vec3 n, vec3 v, float h) {
	vec3 a = dFdx(v);
	vec3 b = dFdy(v);
	vec3 r1 = cross(b, n);
	vec3 r2 = cross(n, a);
	float d = dot(a, r1);
	return normalize(abs(d) * n - sign(d) * (dFdx(h) * r1 + dFdy(h) * r2));
}

vec3 zufall(vec3 p) {
	p = vec3(dot(p, vec3(127.1, 311.7, 74.7)), dot(p, vec3(269.5, 183.3, 246.1)), dot(p, vec3(113.5, 271.9, 124.6)));
	return fract(sin(p) * 43758.5453);
}

// Abstand zur nächsten Zelle und ihr Zufallswert
vec2 zelle(vec3 p) {
	vec3 g = floor(p);
	vec2 bester = vec2(9.0, 0.0);
	for (int x = -1; x <= 1; x++) for (int y = -1; y <= 1; y++) for (int z = -1; z <= 1; z++) {
		vec3 n = g + vec3(float(x), float(y), float(z));
		vec3 z3 = zufall(n);
		float d = distance(n + z3, p);
		if (d < bester.x) { bester = vec2(d, fract(z3.x * 7.31 + z3.y * 3.17)); }
	}
	return bester;
}

void vertex() {
	ort = VERTEX;
}

void fragment() {
	vec3 flach = normalize(cross(dFdx(VERTEX), dFdy(VERTEX)));
	flach = dot(flach, VIEW) < 0.0 ? -flach : flach;
	vec3 weich = NORMAL;
	NORMAL = normalize(mix(weich, flach, kantig));
	vec3 grund = COLOR.rgb;
	float r = rau;
	float glanz = 0.10;
	// Was kleiner als ein Bildpunkt ist, würde flimmern und fällt weg
	float punkt = length(fwidth(ort));
	if (haut) {
		grund = mix(grund, ring * (0.55 + 0.45 * grund.r / 0.7), UV.x * 0.85);
		grund = mix(grund, nase, UV.y * 0.7);
		float nah = 1.0 - smoothstep(0.0006, 0.0018, punkt);
		vec2 pore = zelle(ort * 420.0);
		float loch = smoothstep(0.42, 0.10, pore.x) * step(0.35, pore.y);
		// Feine Runzeln: schmale Grate aus gestrecktem Rauschen
		float runzel = abs(rausch(ort * vec3(110.0, 260.0, 150.0)) - 0.5) + 0.6 * abs(rausch(ort.zxy * vec3(210.0, 330.0, 250.0) + 40.0) - 0.5);
		float gross = wolke(ort * 38.0);
		NORMAL = beule(NORMAL, VERTEX, (0.0011 * min(runzel, 0.35) - 0.00035 * loch) * nah + 0.0016 * gross);
		grund *= mix(1.0, 0.72 + 0.28 * smoothstep(0.0, 0.16, runzel), nah) * (1.0 - 0.38 * loch * nah);
		// Fahler Grundton, rote Flecken, geplatzte Äderchen, Altersflecken, Dreck
		grund = mix(grund, vec3(dot(grund, vec3(0.35, 0.5, 0.15))) * vec3(1.16, 1.0, 0.74), 0.30);
		float rot = smoothstep(0.50, 0.68, wolke(ort * 27.0 + 3.0));
		grund = mix(grund, grund * vec3(1.02, 0.52, 0.42), rot * 0.62);
		float ader = smoothstep(0.035, 0.0, abs(wolke(ort * 95.0 + 11.0) - 0.5)) * smoothstep(0.50, 0.62, rausch(ort * 33.0 + 21.0));
		grund = mix(grund, vec3(0.34, 0.045, 0.045), ader * 0.45 * nah * smoothstep(0.04, 0.18, grund.r));
		vec2 mal = zelle(ort * 62.0 + 5.0);
		grund *= mix(vec3(1.0), vec3(0.50, 0.37, 0.27), step(0.80, mal.y) * smoothstep(0.24, 0.15, mal.x) * 0.75);
		float dreck = smoothstep(0.52, 0.72, wolke(ort * vec3(48.0, 21.0, 48.0) + 31.0));
		grund *= mix(vec3(1.0), vec3(0.44, 0.36, 0.27), dreck * 0.60);
		// Nur einzelne feuchte Stellen
		float feucht = nass * smoothstep(0.62, 0.80, zelle(ort * 90.0).y) * (1.0 - dreck);
		r = mix(rau, 0.55, feucht);
		glanz = mix(0.14, 0.28, feucht);
	} else if (gewebe > 0.0) {
		float nah = 1.0 - smoothstep(0.0005, 0.0014, punkt);
		float faden = sin(ort.x * 1900.0 + ort.z * 900.0) * sin(ort.y * 1900.0);
		grund *= 1.0 + gewebe * faden * nah;
		// Knitter: scharfe Grate in zwei Größen
		vec3 k = ort + 0.012 * vec3(rausch(ort * 30.0), rausch(ort * 30.0 + 9.0), 0.0);
		float falte = abs(wolke(k * vec3(34.0, 25.0, 34.0)) - 0.5) + 0.45 * abs(wolke(k.yzx * 71.0 + 13.0) - 0.5);
		NORMAL = beule(NORMAL, VERTEX, 0.0055 * min(falte, 0.16) + 0.00012 * faden * nah);
		grund *= 0.90 + 0.10 * smoothstep(0.0, 0.08, falte);
		// Verwaschen: ungleich ausgeblichen, unten und in den Falten speckig
		float alt = wolke(ort * 14.0 + 5.0);
		grund *= mix(vec3(0.80, 0.75, 0.65), vec3(1.08, 1.06, 1.02), smoothstep(0.30, 0.66, alt));
		grund *= 1.0 - 0.20 * smoothstep(0.55, 0.72, wolke(ort * vec3(30.0, 13.0, 30.0) + 2.0));
	} else {
		// Haar und Leder: stumpf, fettig verklebte dunkle Stellen
		grund *= 0.62 + 0.62 * wolke(ort * 120.0);
	}
	if (!haut && UV.y > 0.5) {
		vec3 q = ort + 0.010 * (vec3(wolke(ort * 60.0), wolke(ort * 60.0 + 5.0), wolke(ort * 60.0 + 10.0)) - 0.5) + 0.004 * sin(ort.yzx * 90.0);
		vec2 a = zelle(q * 26.0 + 9.0);
		float rand = a.x / max(0.55 * fract(a.y * 17.0), 0.12);
		if (a.y < schmutz && rand < 1.0) {
			vec3 f = a.y < schmutz * 0.5 ? vec3(0.27, 0.16, 0.06) : vec3(0.36, 0.13, 0.05);
			grund *= mix(vec3(1.0), f * 2.2, (0.45 + 0.45 * smoothstep(0.6, 0.92, rand)) * smoothstep(1.0, 0.94, rand) * (0.6 + 0.6 * rausch(q * 190.0)));
		}
		float vorn = smoothstep(-0.10, 0.06, ort.z) * 0.8 + 0.2;
		if (zelle(q * 12.0 + 17.0).y < bier * 0.5 * vorn) { grund = mix(grund, vec3(0.263, 0.147, 0.022), 0.5); r = 0.7; }
		if (zelle(q * 9.0 + 41.0).y < kotze * 0.55 * vorn) { grund = mix(grund, vec3(0.263, 0.296, 0.033), 0.8); r = 0.6; }
		if (zelle(q * 15.0 + 3.0).y < blut * 0.55 * vorn) { grund = vec3(0.30, 0.012, 0.016); r = 0.55; }
	}
	ALBEDO = grund;
	ROUGHNESS = r;
	SPECULAR = glanz;
	float rand2 = pow(1.0 - clamp(dot(weich, VIEW), 0.0, 1.0), 5.0);
	EMISSION = kante * rand2 * smoothstep(0.15, 0.7, abs(NORMAL.x)) * mix(links, rechts, step(0.0, NORMAL.x)) * AO;
	if (haut) {
		BACKLIGHT = vec3(0.07, 0.015, 0.010);
	}
}
