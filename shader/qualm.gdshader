shader_type spatial;
render_mode unshaded, depth_draw_never, cull_back;
// Rauchballen aus kantigen Kugeln, am Rand lösen sie sich auf
instance uniform vec4 ton : source_color = vec4(1.0);
void fragment() {
	float d = clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	ALBEDO = ton.rgb * mix(0.72, 1.05, smoothstep(-0.6, 0.9, (INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).y));
	ALPHA = ton.a * smoothstep(0.05, 0.75, d);
}
