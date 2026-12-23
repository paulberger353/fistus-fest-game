shader_type spatial;
render_mode cull_disabled;
// Altes Metall: matt und fleckig, mit Kratzern, Rost in den Ecken und Fingerspuren. Auf der Klinge liegt dazu das trübe Bild
// einer zweiten Kamera als Spiegelung. UV.x läuft vom Kropf zur Spitze, UV.y vom Rücken zur Schneide.
uniform sampler2D spiegel : source_color, filter_linear_mipmap, repeat_disable;
uniform float staerke = 0.0;
// Mitte des Bilds auf der Klinge (UV), seine Breite und Höhe in Metern und wie steil die Klinge im Bild steht
uniform vec2 mitte = vec2(0.655, 0.47);
uniform vec2 weite = vec2(0.072, 0.050);
uniform float steigung = 0.6;
uniform float rau = 0.24;
uniform float schliff = 0.0;
// Anteil der Rostflecken, und wie viele Meter eine Einheit des Netzes misst
uniform float rost = 0.42;
uniform float mass = 1.0;
// Farbe, in die das Metall anläuft: grau auf Stahl, grünbraun auf Messing
uniform vec3 angelaufen : source_color = vec3(0.40, 0.37, 0.34);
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

// Lange feine Kratzer: Linien in einer gedrehten Ebene, jede nur ein Stück weit
float kratzer(vec2 p, float w, float dicht) {
	p = vec2(p.x * cos(w) - p.y * sin(w), p.x * sin(w) + p.y * cos(w));
	float reihe = floor(p.y * dicht);
	float a = wuerfel(vec3(reihe, 3.0, w * 10.0));
	float laengs = fract(p.x * (9.0 + 14.0 * a) + a * 17.0);
	// Jede Reihe höchstens ein Kratzer, irgendwo in ihr und leicht gebogen
	float ort_quer = 0.2 + 0.6 * fract(a * 37.0) + 0.12 * sin(p.x * 60.0 + a * 9.0);
	float strich = 1.0 - smoothstep(0.02, 0.09, abs(fract(p.y * dicht) - ort_quer));
	return strich * step(0.62, a) * (0.3 + 0.7 * fract(a * 53.0)) * smoothstep(0.0, 0.1, laengs) * smoothstep(0.25 + 0.5 * a, 0.15 + 0.4 * a, laengs);
}

void vertex() {
	ort = VERTEX * mass;
}

void fragment() {
	float punkt = length(fwidth(ort));
	float nah = 1.0 - smoothstep(0.00025, 0.0009, punkt);
	float spur = mix(0.5, rausch(vec3(ort.y * 60.0, ort.z * 1700.0, 1.0)) * 0.6 + rausch(vec3(ort.y * 25.0, ort.z * 620.0, 5.0)) * 0.4, nah);
	float fleck = wolke(ort * 75.0 + 3.0);
	float fein = wolke(ort * 420.0);
	vec3 c = COLOR.rgb * vec3(0.92, 1.0, 1.10) * (0.72 + 0.42 * spur);
	c = mix(c, angelaufen * (0.45 + 0.5 * fein), smoothstep(0.50, 0.72, fleck) * 0.50);
	// Wasserflecken mit dunklem Rand
	float wasser = abs(wolke(ort * 48.0 + 23.0) - 0.56);
	c *= 1.0 - 0.20 * smoothstep(0.016, 0.0, wasser);
	float kr = max(kratzer(ort.yz, 0.16, 420.0), max(kratzer(ort.yz, -0.24, 310.0), 0.7 * kratzer(ort.yz, 0.95, 130.0))) * nah;
	c = mix(c, vec3(0.75, 0.70, 0.62), kr * 0.30);
	float r = rau + 0.34 * smoothstep(0.42, 0.72, fleck) + 0.12 * spur;
	// Rost sitzt am Kropf, am Rücken und an der Schneide, dazu verstreute Narben
	float ecke = max(smoothstep(0.16, 0.0, UV.x), max(smoothstep(0.16, 0.0, UV.y), smoothstep(0.86, 1.0, UV.y)));
	float rostig = wolke(ort * 130.0 + 41.0) * 0.72 + fein * 0.28 + 0.13 * ecke;
	float ro = smoothstep(0.80 - 0.26 * rost, 0.86 - 0.22 * rost, rostig);
	vec3 rf = mix(vec3(0.105, 0.030, 0.010), vec3(0.25, 0.085, 0.020), smoothstep(0.3, 0.7, wolke(ort * 700.0)));
	c = mix(c, rf, ro * 0.85);
	NORMAL = beule(NORMAL, VERTEX, (0.00007 * fein + 0.00030 * ro * fein - 0.00005 * kr) * nah);
	ALBEDO = c;
	METALLIC = mix(0.96, 0.0, ro);
	ROUGHNESS = clamp(mix(r + schliff * 0.06, 0.95, ro), 0.0, 1.0);
	SPECULAR = 0.3;
	EMISSION = vec3(0.0);
	if (staerke > 0.0) {
		float laengs = (UV.x - mitte.x) * 0.175;
		float quer = (UV.y - mitte.y) * 0.045;
		vec2 q = vec2(laengs * cos(steigung) + quer * sin(steigung), laengs * sin(steigung) - quer * cos(steigung));
		// Leicht gewölbt, wie in echtem Stahl
		q.x += 0.0012 * sin(UV.x * 40.0);
		q = q / weite + 0.5;
		if (q.x > 0.0 && q.x < 1.0 && q.y > 0.0 && q.y < 1.0) {
			vec3 b = texture(spiegel, vec2(1.0 - q.x, 1.0 - q.y)).rgb;
			vec2 m = smoothstep(vec2(0.0), vec2(0.18), q) * smoothstep(vec2(1.0), vec2(0.82), q);
			// Nur wo der Stahl blank ist, durch Flecken und Kratzer gestört
			float rand = m.x * m.y * (1.0 - ro) * (1.0 - 0.55 * smoothstep(0.46, 0.68, fleck)) * (1.0 - 0.5 * kr);
			ALBEDO *= 1.0 - 0.75 * staerke * rand;
			EMISSION = b * vec3(0.72, 0.66, 0.56) * staerke * rand;
		}
	}
}
