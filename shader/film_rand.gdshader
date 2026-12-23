shader_type canvas_item;
// Abgedunkelter Bildrand der Filmszenen. Ein wenig immer, mit rand bis 1 bleibt nur noch die Mitte hell.
uniform float rand = 0.0;
void fragment() {
	vec2 p = (UV - 0.5) * vec2(1.0, 0.86);
	float d = length(p) * 2.0;
	COLOR = vec4(0.030, 0.018, 0.010, smoothstep(1.25 - 0.45 * rand, 1.75 - 0.75 * rand, d + 0.35) * (0.70 + 0.27 * rand));
}
