shader_type canvas_item;
// Entwickelt das Filmbild: verblichene, warme Farben, stumpfe Lichter, etwas Korn und Staub auf dem Material.
uniform float uhr = 0.0;
uniform float korn = 0.055;
uniform float blass = 0.22;
uniform vec3 ton : source_color = vec3(1.0, 0.94, 0.84);

float zufall(vec2 p) {
	vec3 q = fract(vec3(p.xyx) * 0.1031);
	q += dot(q, q.yzx + 33.33);
	return fract((q.x + q.y) * q.z);
}

void fragment() {
	vec3 c = COLOR.rgb;
	float hell = dot(c, vec3(0.299, 0.587, 0.114));
	c = mix(c, vec3(hell), blass) * ton;
	// Helle Stellen laufen weich zu, Schatten bleiben braun statt schwarz
	c = c - 0.10 * c * c;
	c *= mix(0.78, 1.10, smoothstep(0.05, 0.55, hell));
	c += vec3(0.012, 0.007, 0.003) * (1.0 - hell);
	// Das Korn springt 24-mal je Sekunde
	float bild = floor(uhr * 24.0);
	vec2 p = floor(UV * vec2(1280.0, 720.0));
	float k = zufall(p + bild * vec2(17.3, 9.1)) + zufall(p + bild * vec2(5.7, 31.9) + 400.0) - 1.0;
	c += k * korn * (0.35 + 0.65 * smoothstep(0.0, 0.35, hell)) * (1.0 - 0.6 * hell);
	COLOR.rgb = max(c, vec3(0.0));
}
