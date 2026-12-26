shader_type spatial;
#include "res://shader/stoffe.gdshaderinc"
// Weiße Vertexfarbe = Hemd, wird je Figur eingefärbt. Hüpfen läuft auf der Grafikkarte.
// Wie schnell und wie hoch sie hüpfen. Beim Auslachen zittern sie nur, bei der Durchsage stehen sie still.
uniform float tempo = 7.0;
uniform float hoch = 0.09;
varying vec3 hemd;
void vertex() {
	hemd = INSTANCE_CUSTOM.rgb;
	float t = TIME * tempo + INSTANCE_CUSTOM.a * 6.28;
	VERTEX.y += abs(sin(t)) * hoch;
	VERTEX.x += sin(t * 0.5) * 0.55 * hoch * VERTEX.y;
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
