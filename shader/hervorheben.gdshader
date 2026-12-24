shader_type spatial;
// Benutzbares schimmert dezent: warmer Saum, schwacher Grund und ein Lichtstreifen, der langsam nach oben wandert.
render_mode unshaded, blend_add, shadows_disabled, fog_disabled, depth_draw_never;
uniform vec3 farbe : source_color = vec3(1.0, 0.72, 0.24);
uniform float grund = 0.10;
uniform float saum = 0.55;
uniform float streifen = 0.35;
varying float hoch;
void vertex() {
	VERTEX += NORMAL * 0.0015;
	hoch = (MODEL_MATRIX * vec4(VERTEX, 1.0)).y;
}
void fragment() {
	float rand = pow(1.0 - clamp(abs(dot(NORMAL, VIEW)), 0.0, 1.0), 2.0);
	float welle = smoothstep(0.90, 1.0, sin(hoch * 3.2 - TIME * 2.4));
	ALBEDO = farbe * (grund * (0.85 + 0.15 * sin(TIME * 3.0)) + saum * rand + streifen * welle);
}
