shader_type spatial;
// Schein-Gegner durch Pilze schimmern in Regenbogenfarben
render_mode unshaded, blend_add, shadows_disabled;
void fragment() {
	float rand = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 1.4);
	vec3 bunt = 0.5 + 0.5 * cos(6.28318 * (TIME * 0.5 + SCREEN_UV.y * 2.5 + vec3(0.0, 0.33, 0.67)));
	ALBEDO = bunt * (0.18 + 0.75 * rand);
}
