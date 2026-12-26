shader_type spatial;
render_mode fog_disabled, shadows_disabled;
// Udos Kopf am Himmel: leuchtet von innen, am Rand kräftiger
void fragment() {
	float w = UV.y > 2.5 ? UV.x : 1.0;
	ALBEDO = COLOR.rgb * w;
	float rand = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.5);
	EMISSION = ALBEDO * 0.55 + vec3(1.0, 0.45, 0.8) * rand * 0.7;
	ROUGHNESS = 0.7;
	SPECULAR = 0.25;
}
