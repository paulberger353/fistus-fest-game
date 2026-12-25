shader_type spatial;
render_mode depth_draw_opaque, cull_back;
#include "res://shader/stoffe.gdshaderinc"
// Glas zum Anfassen: in der Mitte sieht man hinein, am Rand steht es dicht und farbig. So bleibt es vor jedem Hintergrund sichtbar.
uniform float mitte = 0.34;
uniform float rand = 0.92;
// Rauch oder Dampf im Gefäß, 0 bis 1
uniform float trueb = 0.0;
uniform vec3 rauchton : source_color = vec3(0.86, 0.86, 0.9);

void fragment() {
	float flach = 1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	float kante = smoothstep(0.25, 0.85, flach);
	vec3 r = (INV_VIEW_MATRIX * vec4(reflect(-VIEW, NORMAL), 0.0)).xyz;
	ALBEDO = mix(mix(COLOR.rgb, COLOR.rgb * 0.55, kante), rauchton, trueb * 0.8);
	ROUGHNESS = 0.08;
	SPECULAR = 0.8;
	EMISSION = spiegelung(r) * mix(0.10, 0.42, kante) + rauchton * trueb * 0.12;
	RIM = 0.5;
	ALPHA = max(mix(mitte, rand, kante), trueb * 0.9);
}
