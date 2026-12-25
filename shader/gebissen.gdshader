shader_type spatial;
render_mode cull_disabled;
#include "res://shader/stoffe.gdshaderinc"
// Essen: Jeder Biss nimmt eine Kugel mit Zahnrand weg. An der Bisskante sieht man das Innere.
uniform vec4 bisse[6];
uniform int zahl = 0;
uniform vec3 innen : source_color = vec3(0.95, 0.85, 0.6);
// Alles rechts dieser Ebene ist weg: Linien aus Pulver, x in Metern
uniform float weg_ab = 10.0;
varying vec3 ort;

void vertex() { ort = VERTEX; }

void fragment() {
	float tiefe = 1.0;
	for (int i = 0; i < zahl; i++) {
		vec3 d = ort - bisse[i].xyz;
		float w = atan(d.y + d.z * 0.7, d.x);
		float r = bisse[i].w * (1.0 + 0.10 * abs(sin(w * 7.0)));
		tiefe = min(tiefe, length(d) - r);
	}
	if (tiefe < 0.0 || ort.x > weg_ab) discard;
	int klasse = stoffklasse(UV);
	vec3 grund = COLOR.rgb * gebacken(UV);
	if (!FRONT_FACING) { grund = innen; NORMAL = -NORMAL; }
	else if (tiefe < 0.004) grund = mix(grund, innen, 0.65);
	ALBEDO = grund;
	ROUGHNESS = RAUHEIT[klasse];
	SPECULAR = GLANZ[klasse];
	EMISSION = grund * 0.06;
	RIM = 0.25;
}
