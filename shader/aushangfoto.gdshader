shader_type spatial;
// Foto auf einem Aushang: billiger Schwarzweißdruck mit Raster. Mit bleistift wird daraus ein Phantombild.

uniform sampler2D bild : source_color, filter_linear_mipmap;
uniform bool bleistift = false;
uniform vec3 papier : source_color = vec3(0.90, 0.87, 0.78);
uniform vec3 tinte : source_color = vec3(0.10, 0.10, 0.13);
// Hängt auch in dunklen Ecken, etwas Eigenlicht hält das Motiv erkennbar
uniform float eigen = 0.10;

float hell(vec2 p) {
	return dot(texture(bild, p).rgb, vec3(0.30, 0.59, 0.11));
}

// Schraffur: parallele Striche in der Richtung w, dichter bei Dunkelheit
float striche(vec2 p, float w, float eng) {
	float s = sin(w);
	float c = cos(w);
	float q = (p.x * c + p.y * s) * eng + sin((p.y * c - p.x * s) * 21.0) * 0.18;
	return abs(fract(q) - 0.5) * 2.0;
}

void fragment() {
	float h = hell(UV);
	// Nachts ist jedes Foto dunkel, der Kopierer hellt auf
	h = pow(clamp(h * 1.35, 0.0, 1.0), 0.62);
	vec2 p = UV * vec2(1.333, 1.0);
	float deckt;
	if (bleistift) {
		vec2 e = vec2(1.6 / 480.0, 1.6 / 360.0);
		float kx = hell(UV + vec2(e.x, 0.0)) - hell(UV - vec2(e.x, 0.0));
		float ky = hell(UV + vec2(0.0, e.y)) - hell(UV - vec2(0.0, e.y));
		float kante = smoothstep(0.03, 0.16, length(vec2(kx, ky)));
		float grau = smoothstep(h - 0.12, h + 0.25, striche(p, 0.9, 62.0)) * smoothstep(0.75, 0.2, h);
		float kreuz = smoothstep(h + 0.15, h + 0.5, striche(p, -0.7, 54.0)) * smoothstep(0.35, 0.1, h);
		deckt = clamp(kante * 0.9 + grau * 0.55 + kreuz * 0.5, 0.0, 0.92);
	} else {
		vec2 r = mat2(vec2(0.7071, 0.7071), vec2(-0.7071, 0.7071)) * p * 105.0;
		float punkt = length(fract(r) - 0.5) * 1.414;
		float weich = fwidth(r.x) * 0.8 + 0.08;
		float raster = 1.0 - smoothstep(sqrt(1.0 - h) - weich, sqrt(1.0 - h) + weich, punkt);
		// Aus der Entfernung verschwimmt das Raster zu Grau
		deckt = mix(raster, 1.0 - h, clamp(fwidth(r.x) * 1.5, 0.35, 1.0)) * 0.95;
	}
	ALBEDO = mix(papier, tinte, deckt);
	EMISSION = ALBEDO * eigen;
	ROUGHNESS = 0.9;
}
