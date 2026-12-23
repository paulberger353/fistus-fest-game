shader_type canvas_item;
// Bild der nächtlichen Autofahrt. Jede Substanz hat einen eigenen Regler von 0 bis 1, sie überlagern sich.
// Nichts hier blitzt: Hell und Dunkel wechseln höchstens knapp zweimal je Sekunde und immer weich.
// Schnaps und Bier: Bild schwankt, steht doppelt und zieht nach
uniform float alkohol = 0.0;
// Joint: weiche Ränder, grünlicher Dunst
uniform float gras = 0.0;
// Pulver: scharf, grell, zittrig, enger Blick im Herzschlag
uniform float pulver = 0.0;
// Pillen: Bild atmet, Farben wandern, Lichter ziehen Schweife
uniform float pillen = 0.0;
// Pilze: alles wellt sich
uniform float pilze = 0.0;
uniform float lider = 0.0;
uniform float uhr = 0.0;

float wert(vec2 p) {
	return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453);
}

vec3 dreh(vec3 c, float w) {
	vec3 k = vec3(0.57735);
	float co = cos(w);
	return c * co + cross(k, c) * sin(w) + k * dot(k, c) * (1.0 - co);
}

void fragment() {
	vec2 m = UV - 0.5;
	float rand = dot(m, m);
	// Herzschlag 1,6 mal je Sekunde, zwei weiche Stöße
	float h = fract(uhr * 1.6);
	float herz = exp(-pow((h - 0.12) * 9.0, 2.0)) + 0.6 * exp(-pow((h - 0.36) * 9.0, 2.0));
	float eng = 1.0 - 0.05 * alkohol - pillen * (0.055 + 0.050 * sin(uhr * 2.1)) - 0.022 * pulver * herz;
	vec2 uv = 0.5 + m * eng;
	uv.x += alkohol * 0.014 * sin(uv.y * 4.0 + uhr * 1.6);
	uv.y += alkohol * 0.012 * sin(uv.x * 3.5 - uhr * 1.2);
	uv += pilze * 0.017 * vec2(sin(uv.y * 11.0 + uhr * 1.9), cos(uv.x * 9.0 + uhr * 1.6));
	uv += pilze * 0.007 * vec2(sin(uv.y * 27.0 - uhr * 2.3), cos(uv.x * 23.0 - uhr * 2.0));
	uv += pulver * 0.0016 * vec2(sin(uhr * 71.0), cos(uhr * 59.0));
	vec2 saum = m * rand * (0.05 + 0.10 * alkohol + 0.12 * pillen);
	vec3 c = vec3(texture(TEXTURE, uv + saum).r, texture(TEXTURE, uv).g, texture(TEXTURE, uv - saum).b);
	if (alkohol > 0.01) {
		vec2 weg = vec2(0.034 * sin(uhr * 0.9), 0.012 * cos(uhr * 1.1)) * alkohol;
		vec3 zweites = texture(TEXTURE, uv + weg).rgb;
		vec3 nach = vec3(0.0);
		for (int i = 1; i <= 4; i++) {
			nach += texture(TEXTURE, uv - weg * 0.35 * float(i)).rgb * 0.25;
		}
		c = mix(c, zweites, 0.36 * alkohol);
		c = mix(c, nach, 0.30 * alkohol);
	}
	if (gras > 0.01) {
		vec3 weich = vec3(0.0);
		for (int i = 0; i < 10; i++) {
			float w = float(i) * 2.4;
			weich += texture(TEXTURE, uv + vec2(cos(w), sin(w) * 1.8) * (0.004 + 0.0016 * float(i)) * gras).rgb * 0.1;
		}
		c = mix(c, weich, gras * smoothstep(0.01, 0.16, rand));
		float hell = dot(c, vec3(0.3, 0.59, 0.11));
		c = mix(c, vec3(0.52, 0.92, 0.36) * (hell * 0.85 + 0.06), 0.30 * gras);
		float schwaden = 0.5 + 0.5 * sin(uv.x * 5.0 + uhr * 0.5 + 1.6 * sin(uv.y * 6.0 - uhr * 0.3));
		c = mix(c, vec3(0.46, 0.58, 0.36), gras * (0.05 + 0.17 * schwaden * smoothstep(0.1, 0.95, UV.y)));
	}
	if (pulver > 0.01) {
		vec2 p = vec2(0.0016, 0.0032);
		vec3 rund = (texture(TEXTURE, uv + vec2(p.x, 0.0)).rgb + texture(TEXTURE, uv - vec2(p.x, 0.0)).rgb + texture(TEXTURE, uv + vec2(0.0, p.y)).rgb + texture(TEXTURE, uv - vec2(0.0, p.y)).rgb) * 0.25;
		c += (texture(TEXTURE, uv).rgb - rund) * 1.6 * pulver;
		c = max((c - 0.33) * (1.0 + 0.65 * pulver) + 0.33 + 0.05 * pulver, 0.0);
		c = mix(c, c * vec3(1.0, 1.05, 1.14), pulver);
		c *= 1.0 - pulver * smoothstep(0.07 - 0.02 * herz, 0.24 - 0.04 * herz, rand) * 0.80;
	}
	if (pillen > 0.01) {
		vec3 spur = vec3(0.0);
		vec2 zug = vec2(cos(uhr * 0.7), 0.6 * sin(uhr * 0.7)) * 0.013;
		for (int i = 1; i <= 6; i++) {
			vec3 s = texture(TEXTURE, uv + zug * float(i)).rgb;
			float l = smoothstep(0.45, 0.90, max(s.r, max(s.g, s.b)));
			spur = max(spur, dreh(s, float(i) * 0.75) * l * (1.0 - float(i) * 0.13));
		}
		c = max(c, spur * pillen);
		c = mix(c, max(dreh(c, 1.5 * sin(uhr * 0.8 + 5.0 * m.x)), 0.0), 0.55 * pillen);
		c = max(mix(vec3(dot(c, vec3(0.3, 0.59, 0.11))), c, 1.0 + 0.7 * pillen), 0.0);
	}
	if (pilze > 0.01) {
		float w = 1.3 * sin(uhr * 0.6 + rand * 9.0 + 2.0 * sin(m.y * 6.0 + uhr * 0.5));
		c = mix(c, max(dreh(c, w), 0.0), 0.50 * pilze);
	}
	// Schmutziges, warmes Licht, matte Schatten, Korn wie auf altem Film
	c = c * vec3(1.06, 0.98, 0.84) + vec3(0.022, 0.014, 0.004);
	float korn = wert(floor(UV * vec2(960.0, 410.0)) + floor(uhr * 18.0) * vec2(7.3, 3.1)) - 0.5;
	c += korn * (0.055 + 0.05 * sqrt(max(dot(c, vec3(0.33)), 0.0)));
	c *= 1.0 - smoothstep(0.10, 0.55, rand) * (0.50 + 0.25 * alkohol);
	float spalt = 0.75 * (1.0 - lider) - 0.02;
	float auf = 1.0 - smoothstep(spalt - 0.10, spalt, abs(m.y) + 0.35 * m.x * m.x);
	c *= mix(1.0, auf, step(0.001, lider));
	COLOR = vec4(c, 1.0);
}
