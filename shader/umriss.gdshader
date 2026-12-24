shader_type spatial;
// Umriss um das, was man gerade ansieht. Bleibt aus jeder Entfernung gleich dick.
render_mode unshaded, cull_front, shadows_disabled, fog_disabled;
uniform vec3 farbe : source_color = vec3(1.0, 0.76, 0.3);
uniform float dick = 0.0045;
instance uniform vec3 mitte = vec3(0.0);
void vertex() {
	vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	vec3 m = (MODEL_MATRIX * vec4(mitte, 1.0)).xyz;
	vec3 weg = w - m;
	vec3 r = length(weg) > 0.0001 ? normalize(weg) : vec3(0.0, 1.0, 0.0);
	vec3 n = normalize(MODEL_NORMAL_MATRIX * NORMAL);
	w += normalize(r * 0.65 + n * 0.55) * dick * max(distance(w, CAMERA_POSITION_WORLD), 0.35);
	POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(w, 1.0);
}
void fragment() {
	ALBEDO = farbe * (0.95 + 0.2 * sin(TIME * 4.0));
}
