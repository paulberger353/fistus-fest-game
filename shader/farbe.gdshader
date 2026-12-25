shader_type spatial;
#include "res://shader/stoffe.gdshaderinc"
// Vertexfarbe plus zweifarbiger Saum: links im Bild pink, rechts warm.
// Waagerechte Flächen bleiben frei, sonst leuchten Tische und Böden.
uniform float saum = 0.35;
uniform float kante = 0.45;
uniform vec3 links : source_color = vec3(1.0, 0.31, 0.75);
uniform vec3 rechts : source_color = vec3(1.0, 0.72, 0.42);
// Schmutz und Kratzer, nur für Räume und Einrichtung
uniform float abnutzung = 0.0;
// Einfarbige Klötze ohne Vertexfarbe
uniform vec3 grundton : source_color = vec3(1.0);
uniform int grundklasse = -1;
// Umfärben von Platzhalterfiguren
instance uniform vec4 toenung : source_color = vec4(1.0);
// Hemdfarbe der Gäste: Flächen mit Alpha 0 zeigen sie, die Vertexfarbe mal 4 macht sie heller oder dunkler
instance uniform vec4 hemd : source_color = vec4(0.35, 0.34, 0.44, 1.0);

void fragment() {
	int klasse = grundklasse >= 0 ? grundklasse : stoffklasse(UV);
	vec3 grund = COLOR.a < 0.5 ? min(hemd.rgb * COLOR.rgb * 4.0, vec3(1.0)) : COLOR.rgb;
	grund *= grundton * toenung.rgb * gebacken(grundklasse >= 0 ? vec2(0.0) : UV);
	float rau = RAUHEIT[klasse];
	float glanz = GLANZ[klasse];
	vec3 normale = (INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz;
	if (abnutzung > 0.0) {
		abnutzen(grund, rau, glanz, klasse, (INV_VIEW_MATRIX * vec4(VERTEX, 1.0)).xyz, normale, abnutzung, -VERTEX.z);
	}
	ALBEDO = grund;
	ROUGHNESS = rau;
	SPECULAR = glanz;
	METALLIC = METALL[klasse];
	RIM = saum * SAUM[klasse];
	RIM_TINT = 0.4;
	float flach = 1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	float rand = pow(flach, 2.5);
	EMISSION = kante * SAUM[klasse] * rand * smoothstep(0.15, 0.7, abs(NORMAL.x)) * mix(links, rechts, step(0.0, NORMAL.x));
	float s = mix(SPIEGELT[klasse], AM_RAND[klasse], pow(flach, 4.0));
	if (s > 0.012) {
		vec3 r = (INV_VIEW_MATRIX * vec4(reflect(-VIEW, NORMAL), 0.0)).xyz;
		EMISSION += s * (1.0 - smoothstep(0.3, 0.8, rau)) * spiegelung(r) * (klasse == 1 ? grund * 1.6 + 0.12 : vec3(1.0));
	}
}
