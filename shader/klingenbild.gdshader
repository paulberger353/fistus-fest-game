shader_type spatial;
#include "res://shader/stoffe.gdshaderinc"
// Klinge in der Messer-Szene: Stahl wie farbe.gdshader, dazu das Bild einer zweiten Kamera. Jede Facette spiegelt für sich,
// deshalb springt das Bild an den Kanten. Der Raum des Netzes: y zur Spitze, z quer.
uniform sampler2D bild : source_color, filter_linear, repeat_disable;
uniform float staerke = 0.0;
// Lage des Messers im Kamerabild in Bogenmaß, damit das Spiegelbild waagerecht steht
uniform float steigung = 1.57;
uniform vec2 mitte = vec2(0.196, 0.0005);
uniform float mass = 0.074;
varying vec3 ort;

void vertex() {
	ort = VERTEX;
}

void fragment() {
	int klasse = stoffklasse(UV);
	vec3 grund = COLOR.rgb * gebacken(UV);
	ROUGHNESS = RAUHEIT[klasse];
	SPECULAR = GLANZ[klasse];
	METALLIC = METALL[klasse];
	RIM = 0.35;
	RIM_TINT = 0.4;
	float flach = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 4.0);
	vec3 r = (INV_VIEW_MATRIX * vec4(reflect(-VIEW, NORMAL), 0.0)).xyz;
	vec3 glanz = mix(SPIEGELT[klasse], AM_RAND[klasse], flach) * (1.0 - smoothstep(0.3, 0.8, ROUGHNESS)) * spiegelung(r) * (grund * 1.6 + 0.12);
	// Quer liegt rechts im Bild, wenn die Klinge aufrecht steht
	vec2 p = vec2(-(ort.z - mitte.y), ort.y - mitte.x);
	float w = steigung - 1.5708;
	p = vec2(p.x * cos(w) - p.y * sin(w), p.x * sin(w) + p.y * cos(w));
	vec3 lokal = normalize(cross(dFdx(ort), dFdy(ort)));
	vec2 uv = vec2(0.5) + p * vec2(1.0, -1.5) / mass + lokal.zy * vec2(-0.16, 0.16);
	vec2 rand = smoothstep(vec2(0.0), vec2(0.24), uv) * smoothstep(vec2(1.0), vec2(0.76), uv);
	float an = staerke * rand.x * rand.y;
	ALBEDO = grund * (1.0 - 0.75 * an);
	EMISSION = glanz * (1.0 - an) + texture(bild, uv).rgb * vec3(0.92, 0.95, 1.0) * an * 0.85;
}
