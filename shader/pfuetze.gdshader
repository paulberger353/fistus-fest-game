shader_type spatial;
render_mode cull_disabled;
// Pfütze: dunkel und glatt. Spiegelt gerechnete Lichtstreifen statt der Szene, das kostet fast nichts:
// senkrechte Streifen in den Farben von Schild, Lichterketten und Himmel, die mit dem Blickwinkel wandern.
varying vec3 ort;
void vertex() {
	ort = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}
void fragment() {
	vec3 auge = CAMERA_POSITION_WORLD;
	vec3 r = reflect(normalize(ort - auge), vec3(0.0, 1.0, 0.0));
	r.xz += vec2(sin(ort.x * 9.0 + TIME * 0.8), sin(ort.z * 8.0 - TIME * 0.7)) * 0.012;
	// Wo trifft der gespiegelte Strahl die Wand des Clubs?
	float weit = (-15.8 - ort.z) / min(r.z, -0.001);
	vec3 w = ort + r * weit;
	vec3 c = vec3(0.012, 0.010, 0.035);
	if (r.z < 0.0) {
		float wand = step(w.y, 9.0);
		c = mix(c, vec3(0.022, 0.010, 0.048), wand);
		float schild = smoothstep(3.4, 2.6, abs(w.x - 6.0)) * smoothstep(0.7, 0.3, abs(w.y - 6.7));
		float tuer = smoothstep(2.6, 0.2, abs(w.x - 6.0)) * smoothstep(4.6, 2.0, w.y);
		c += vec3(1.0, 0.16, 0.55) * (schild * (0.6 + 0.4 * step(0.35, fract(w.x * 1.4))) + tuer * 0.30);
		c += vec3(1.0, 0.62, 0.22) * wand * 0.7 * step(0.8, fract(w.x * 0.29 + 0.3)) * smoothstep(0.7, 0.4, abs(w.y - 4.6));
	} else {
		// Häuserzeile mit hellen Fenstern
		float s = (20.0 - ort.z) / max(r.z, 0.001);
		vec3 h = ort + r * s;
		float haus = step(h.y, 12.0);
		c = mix(c, vec3(0.03, 0.035, 0.08), haus);
		c += vec3(1.0, 0.72, 0.36) * haus * 0.6 * step(0.72, fract(h.x * 0.23)) * step(0.55, fract(h.y * 0.31));
	}
	float schraeg = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.0);
	ALBEDO = vec3(0.012, 0.012, 0.018);
	EMISSION = c * (0.25 + 0.75 * schraeg);
	ROUGHNESS = 0.06;
	SPECULAR = 0.7;
}
