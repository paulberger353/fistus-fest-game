shader_type canvas_item;
// Macht aus einem sauberen Bild ein schlechtes Handyfoto: verwackelt, geblitzt, verrauscht

uniform vec2 ruck = vec2(0.010, 0.004);
uniform float blitz = 1.0;
uniform float saat = 0.0;

float wuerfel(vec2 p) {
	return fract(sin(dot(p, vec2(12.9898, 78.233)) + saat) * 43758.5453);
}

void fragment() {
	vec3 c = vec3(0.0);
	float summe = 0.0;
	for (int i = 0; i < 7; i++) {
		float s = float(i) / 6.0;
		// Am Anfang lag das Handy länger still, sonst wäre nichts mehr zu erkennen
		float w = 1.0 - s * 0.82;
		c += texture(TEXTURE, UV + ruck * s * vec2(1.0, 1.0 + s)).rgb * w;
		summe += w;
	}
	c /= summe;
	vec2 m = (UV - vec2(0.5, 0.46)) * vec2(1.33, 1.0);
	float mitte = exp(-dot(m, m) * 4.2);
	// Der Blitz macht die Mitte kalt und hell, der Rand säuft ab
	c = c * mix(0.55, 1.0 + 0.75 * blitz, mitte) + vec3(0.10, 0.11, 0.13) * mitte * blitz;
	c = mix(c, c * c * (3.0 - 2.0 * c), 0.45);
	vec2 korn = floor(UV * vec2(480.0, 360.0));
	float dunkel = 1.0 - clamp(dot(c, vec3(0.33)), 0.0, 1.0);
	c += (vec3(wuerfel(korn), wuerfel(korn + 7.0), wuerfel(korn + 19.0)) - 0.5) * (0.07 + 0.16 * dunkel);
	COLOR = vec4(clamp(c, 0.0, 1.0), 1.0);
}
