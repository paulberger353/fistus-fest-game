shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;
// Sichtbarer Lichtstrahl: oben hell, nach unten und zu den Rändern hin weg. UV.y läuft vom Scheinwerfer zum Boden.
instance uniform vec4 farbe : source_color = vec4(1.0);
uniform float kraft = 0.30;
void fragment() {
	float rand = pow(abs(dot(normalize(NORMAL), VIEW)), 1.8);
	float lang = pow(1.0 - UV.y, 1.5);
	float staub = 0.82 + 0.18 * sin(UV.y * 34.0 - TIME * 0.7 + UV.x * 19.0);
	ALBEDO = farbe.rgb * farbe.a * kraft * rand * lang * staub;
}
