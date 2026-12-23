shader_type sky;
// Umgebung, die sich im Stahl und in den Augen spiegelt: verrauchte Kneipe, eine Deckenlampe, ein trübes Fenster.
uniform vec3 oben : source_color = vec3(0.30, 0.20, 0.13);
uniform vec3 unten : source_color = vec3(0.06, 0.04, 0.03);
uniform vec3 lampe : source_color = vec3(1.0, 0.80, 0.54);

void sky() {
	vec3 d = EYEDIR;
	vec3 c = mix(unten, oben, smoothstep(-0.5, 0.7, d.y));
	float w = atan(d.x, d.z);
	c += lampe * 5.0 * smoothstep(0.17, 0.13, distance(d, normalize(vec3(-0.45, 0.62, 0.70))));
	// Breite matte Fläche hinter der Kamera, in Bahnen, damit beim Drehen Licht über den Stahl läuft
	c += mix(vec3(0.62, 0.42, 0.27), lampe, smoothstep(-0.2, 0.6, d.y)) * 0.62 * smoothstep(0.15, 0.95, d.z) * (0.55 + 0.45 * smoothstep(-0.3, 0.3, sin(w * 7.0 + d.y * 4.0)));
	c += vec3(0.55, 0.60, 0.46) * 0.8 * smoothstep(0.24, 0.18, abs(w - 2.2)) * smoothstep(0.55, 0.45, abs(d.y - 0.20));
	COLOR = c;
}
