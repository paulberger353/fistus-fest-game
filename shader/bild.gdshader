shader_type canvas_item;
// Ganzes Bild: Grau im Entzug, roter Rand in der Raserei, wandernder Farbton im Trip
uniform sampler2D bild : hint_screen_texture, filter_linear;
uniform float grau = 0.0;
uniform float rot = 0.0;
uniform float farbton = 0.0;
uniform float verschwommen = 0.0;
uniform float schwarz = 0.0;
vec3 dreh(vec3 c, float w) {
	vec3 k = vec3(0.57735);
	float co = cos(w);
	return c * co + cross(k, c) * sin(w) + k * dot(k, c) * (1.0 - co);
}
void fragment() {
	vec3 c = texture(bild, SCREEN_UV).rgb;
	if (verschwommen > 0.001) {
		c = vec3(0.0);
		for (int i = 0; i < 9; i++) {
			c += texture(bild, SCREEN_UV + vec2(float(i % 3 - 1), float(i / 3 - 1)) * 0.012 * verschwommen).rgb / 9.0;
		}
	}
	if (farbton > 0.001) {
		c = max(dreh(c, farbton), 0.0);
	}
	c = mix(c, vec3(dot(c, vec3(0.3, 0.59, 0.11))), grau);
	float rand = smoothstep(0.35, 0.75, distance(SCREEN_UV, vec2(0.5)));
	c = mix(c, vec3(0.75, 0.02, 0.02), rand * rot);
	COLOR = vec4(c * (1.0 - schwarz), 1.0);
}
