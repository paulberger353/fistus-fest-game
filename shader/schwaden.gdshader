// Nach außen löst sich jeder Schwaden auf, und dicht vor den Augen auch
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, shadows_disabled, fog_disabled;
uniform vec4 ton : source_color = vec4(1.0);
void fragment() {
	float rand = clamp(dot(normalize(NORMAL), normalize(VIEW)), 0.0, 1.0);
	ALBEDO = ton.rgb * COLOR.rgb;
	ALPHA = ton.a * COLOR.a * rand * rand * smoothstep(0.4, 1.6, length(VERTEX));
}
