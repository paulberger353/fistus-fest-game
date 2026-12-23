shader_type spatial;
// Im Entzug leuchtet alles, was man trinken oder nehmen kann, auch durch Wände.
render_mode unshaded, depth_test_disabled, blend_add, shadows_disabled, fog_disabled;
uniform vec3 farbe : source_color = vec3(1.0, 0.72, 0.2);
uniform float staerke = 1.0;
void vertex() {
	// Etwas dicker als die Sache selbst, damit sie auch von Weitem auffällt
	VERTEX += NORMAL * 0.015;
}
void fragment() {
	ALBEDO = farbe * staerke * (0.75 + 0.25 * sin(TIME * 5.0));
}
