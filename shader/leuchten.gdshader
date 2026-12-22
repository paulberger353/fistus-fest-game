shader_type spatial;
render_mode unshaded;
uniform float staerke = 1.25;
void fragment() { ALBEDO = COLOR.rgb * staerke; }
