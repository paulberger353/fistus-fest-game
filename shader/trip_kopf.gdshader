shader_type spatial;
// Fistus' Gesicht auf jedem in der Menge. Hüpft im selben Takt wie shader/menge.gdshader
void vertex() {
	float t = TIME * 7.0 + INSTANCE_CUSTOM.a * 6.28;
	VERTEX.y += abs(sin(t)) * 0.09;
	VERTEX.x += sin(t * 0.5) * 0.05 * VERTEX.y;
}
void fragment() {
	float w = UV.y > 2.5 ? UV.x : 1.0;
	ALBEDO = COLOR.rgb * w;
	EMISSION = ALBEDO * 0.32;
	ROUGHNESS = 0.8;
	SPECULAR = 0.2;
}
