shader_type spatial;
#include "res://shader/stoffe.gdshaderinc"
// Weiße Vertexfarbe = Hemd, wird je Figur eingefärbt. Hüpfen läuft auf der Grafikkarte.
varying vec3 hemd;
void vertex() {
	hemd = INSTANCE_CUSTOM.rgb;
	float t = TIME * 7.0 + INSTANCE_CUSTOM.a * 6.28;
	VERTEX.y += abs(sin(t)) * 0.09;
	VERTEX.x += sin(t * 0.5) * 0.05 * VERTEX.y;
}
void fragment() {
	bool weiss = min(COLOR.r, min(COLOR.g, COLOR.b)) > 0.97;
	float w = UV.y > 2.5 ? UV.x : 1.0;
	ALBEDO = (weiss ? hemd : COLOR.rgb) * w;
	// Etwas Eigenlicht, sonst säuft die Menge zwischen den Farbstrahlern ab
	EMISSION = ALBEDO * 0.16;
	int klasse = stoffklasse(UV);
	ROUGHNESS = klasse == 0 ? 0.8 : RAUHEIT[klasse];
	SPECULAR = GLANZ[klasse];
	RIM = 0.5;
	RIM_TINT = 0.3;
}
