shader_type canvas_item;
// Ganzes Bild in einem Schritt: Grau im Entzug, roter Rand in der Raserei, wandernder Farbton im Trip
// und ein Regler je Substanz (Pflichtenheft, Kapitel 9)
uniform sampler2D bild : hint_screen_texture, filter_linear;
uniform float grau = 0.0;
uniform float rot = 0.0;
uniform float farbton = 0.0;
uniform float verschwommen = 0.0;
uniform float schwarz = 0.0;
// Schnaps: zweites Bild daneben
uniform float doppelt = 0.0;
uniform vec2 versatz = vec2(0.0);
// Cannabis: Grünstich, blass, Dunst
uniform float dunst = 0.0;
// Kokain: harter Kontrast, nachgeschärft, dunkler Rand
uniform float scharf = 0.0;
// Pilze: wellt sich, der Farbton wandert mit
uniform float welle = 0.0;
// Pillen: satte Farben, Lichter ziehen Spuren
uniform float bunt = 0.0;
uniform vec2 zug = vec2(0.0);
uniform float uhr = 0.0;
vec3 dreh(vec3 c, float w) {
	vec3 k = vec3(0.57735);
	float co = cos(w);
	return c * co + cross(k, c) * sin(w) + k * dot(k, c) * (1.0 - co);
}
void fragment() {
	vec2 uv = SCREEN_UV;
	if (welle > 0.001) {
		float t = uhr * 6.28318 * 0.3;
		uv += vec2(sin(uv.y * 9.0 + t), cos(uv.x * 7.0 + t * 1.1)) * 0.012 * welle;
	}
	if (farbton > 0.001) {
		// Im Trip atmet das Bild und zieht am Rand auseinander
		vec2 m = uv - 0.5;
		uv = 0.5 + m * (1.0 - 0.018 * sin(uhr * 1.7) * (0.4 + dot(m, m) * 3.0)) + vec2(sin(uv.y * 8.0 + uhr * 1.6), cos(uv.x * 6.0 + uhr * 1.3)) * 0.004;
	}
	vec3 c = texture(bild, uv).rgb;
	if (farbton > 0.001) {
		vec2 weg = (uv - 0.5) * dot(uv - 0.5, uv - 0.5) * 0.05;
		c.r = texture(bild, uv + weg).r;
		c.b = texture(bild, uv - weg).b;
	}
	if (verschwommen > 0.001) {
		c = vec3(0.0);
		for (int i = 0; i < 9; i++) {
			c += texture(bild, uv + vec2(float(i % 3 - 1), float(i / 3 - 1)) * 0.012 * verschwommen).rgb / 9.0;
		}
	}
	if (doppelt > 0.001) {
		c = mix(c, texture(bild, uv + versatz).rgb, 0.35 * doppelt);
	}
	if (scharf > 0.001) {
		vec2 p = SCREEN_PIXEL_SIZE * 1.5;
		vec3 rund = (texture(bild, uv + vec2(p.x, 0.0)).rgb + texture(bild, uv - vec2(p.x, 0.0)).rgb + texture(bild, uv + vec2(0.0, p.y)).rgb + texture(bild, uv - vec2(0.0, p.y)).rgb) / 4.0;
		c += (c - rund) * 0.9 * scharf;
		c = max((c - 0.4) * (1.0 + 0.35 * scharf) + 0.4, 0.0);
	}
	if (bunt > 0.001) {
		vec3 spur = vec3(0.0);
		for (int i = 1; i <= 5; i++) {
			vec3 s = texture(bild, uv + zug * float(i)).rgb;
			spur = max(spur, s * smoothstep(0.55, 0.95, max(s.r, max(s.g, s.b))) * (1.0 - float(i) * 0.16));
		}
		c = max(c, spur * bunt);
		c = max(mix(vec3(dot(c, vec3(0.3, 0.59, 0.11))), c, 1.0 + 0.5 * bunt), 0.0);
	}
	if (welle > 0.001) {
		c = mix(c, max(dreh(c, uhr * 6.28318 / 12.0), 0.0), 0.35 * welle);
	}
	if (dunst > 0.001) {
		float hell = dot(c, vec3(0.3, 0.59, 0.11));
		c = mix(c, vec3(hell), 0.25 * dunst);
		c = mix(c, vec3(0.35, 0.95, 0.35) * (hell * 0.9 + 0.08), 0.20 * dunst);
		float schwaden = 0.5 + 0.5 * sin(uv.x * 5.0 + uhr * 0.35 + sin(uv.y * 6.0 - uhr * 0.22) * 1.6);
		c = mix(c, vec3(0.62, 0.70, 0.60), (0.05 + 0.13 * schwaden * smoothstep(0.15, 0.9, uv.y)) * dunst);
	}
	if (farbton > 0.001) {
		c = max(dreh(c, farbton), 0.0);
	}
	c = mix(c, vec3(dot(c, vec3(0.3, 0.59, 0.11))), grau);
	float weit = distance(SCREEN_UV, vec2(0.5));
	c *= 1.0 - 0.8 * scharf * smoothstep(0.32, 0.72, weit);
	c = mix(c, vec3(0.75, 0.02, 0.02), smoothstep(0.35, 0.75, weit) * rot);
	COLOR = vec4(c * (1.0 - schwarz), 1.0);
}
