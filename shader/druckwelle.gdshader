shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled, blend_mix;
// Ein Ring, der nach außen läuft und dabei dünner wird. lauf geht von 0 bis 1.

uniform vec4 farbe : source_color = vec4(1.0, 0.85, 0.6, 1.0);
uniform float lauf = 0.0;

void fragment() {
	float r = length(UV * 2.0 - 1.0);
	float w = atan(UV.y - 0.5, UV.x - 0.5);
	float vorn = 1.0 - pow(1.0 - lauf, 2.2);
	float zack = sin(w * 17.0) * 0.012 + sin(w * 41.0 + 2.0) * 0.008;
	float dick = mix(0.22, 0.05, lauf);
	float ring = smoothstep(vorn - dick, vorn - dick * 0.15, r + zack) * (1.0 - smoothstep(vorn - 0.01, vorn, r + zack));
	float kern = smoothstep(vorn - dick * 0.45, vorn - dick * 0.12, r + zack) * ring;
	ALBEDO = mix(farbe.rgb, vec3(1.0, 0.98, 0.9), kern);
	ALPHA = clamp(ring * (1.0 - lauf * lauf) * farbe.a, 0.0, 1.0);
}
