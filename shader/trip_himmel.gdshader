shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled, shadows_disabled;
// Himmel und Boden im Trip: Farbwirbel, dunkel genug, dass Figuren davor stehen bleiben
uniform float hell = 0.30;
uniform float boden = 0.0;
uniform float da = 1.0;
varying vec3 ort;
void vertex() {
	ort = VERTEX;
}
void fragment() {
	vec2 p = boden > 0.5 ? ort.xz * 0.16 : vec2(atan(ort.x, ort.z) * 1.9099, normalize(ort).y * 4.0);
	float r = boden > 0.5 ? length(p) : p.y;
	float w = boden > 0.5 ? atan(p.x, p.y) : p.x;
	float t = TIME * 0.5;
	float a = sin(w * 3.0 + r * 3.2 + 1.1 * sin(r * 2.1 - t) - t * 1.3);
	float b = sin(w * 2.0 - r * 2.3 + 1.4 * sin(w * 1.0 + t * 0.7) + t);
	vec3 c = mix(vec3(0.16, 0.03, 0.34), vec3(0.95, 0.12, 0.62), smoothstep(0.05, 0.25, a));
	c = mix(c, vec3(0.05, 0.62, 0.72), smoothstep(0.35, 0.55, b));
	c = mix(c, vec3(1.0, 0.66, 0.12), smoothstep(0.86, 0.94, a * 0.6 + b * 0.5));
	ALBEDO = c * hell * da;
}
