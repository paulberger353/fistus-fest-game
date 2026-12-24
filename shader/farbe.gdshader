shader_type spatial;
// Vertexfarbe plus zweifarbiger Saum: links im Bild pink, rechts warm.
// Waagerechte Flächen bleiben frei, sonst leuchten Tische und Böden.
uniform float saum = 0.35;
uniform float kante = 0.45;
uniform vec3 links : source_color = vec3(1.0, 0.31, 0.75);
uniform vec3 rechts : source_color = vec3(1.0, 0.72, 0.42);
// Umfärben von Platzhalterfiguren
instance uniform vec4 toenung : source_color = vec4(1.0);
// Hemdfarbe der Gäste: Flächen mit Alpha 0 zeigen sie, die Vertexfarbe mal 4 macht sie heller oder dunkler
instance uniform vec4 hemd : source_color = vec4(0.35, 0.34, 0.44, 1.0);
// Eingebackene Helligkeit je Fläche (quellen/fein.py): UV = (Wert, 3). Schatten kippen leicht ins Lila.
vec3 gebacken(vec2 uv) {
	float w = uv.y > 2.5 ? uv.x : 1.0;
	return w * mix(vec3(1.0), vec3(1.0, 0.90, 1.08), clamp((1.0 - w) * 1.4, 0.0, 1.0));
}

void fragment() {
	vec3 grund = COLOR.a < 0.5 ? min(hemd.rgb * COLOR.rgb * 4.0, vec3(1.0)) : COLOR.rgb;
	ALBEDO = grund * toenung.rgb * gebacken(UV);
	ROUGHNESS = 0.72;
	SPECULAR = 0.35;
	RIM = saum;
	RIM_TINT = 0.4;
	float rand = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.5);
	EMISSION = kante * rand * smoothstep(0.15, 0.7, abs(NORMAL.x)) * mix(links, rechts, step(0.0, NORMAL.x));
}
