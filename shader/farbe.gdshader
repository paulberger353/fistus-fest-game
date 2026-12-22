shader_type spatial;
// Vertexfarbe plus weicher Farbsaum, damit sich Figuren vom Hintergrund lösen.
uniform float saum = 0.35;
void fragment() {
	ALBEDO = COLOR.rgb;
	ROUGHNESS = 0.72;
	SPECULAR = 0.35;
	RIM = saum;
	RIM_TINT = 0.4;
}
