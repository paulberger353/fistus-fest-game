shader_type spatial;
render_mode unshaded, shadows_disabled;
// Zeigt das Bild der gespiegelten Kamera seitenverkehrt, mit Schlieren und dunklem Rand.

uniform sampler2D bild : filter_linear, repeat_disable;
uniform float an = 0.0;
uniform vec3 blind : source_color = vec3(0.30, 0.32, 0.40);

void fragment() {
	vec2 uv = UV;
	// Vor dem ersten Bild steht Müll im Speicher, der auch mal null noch grell leuchtet. Deshalb gar nicht erst lesen.
	vec3 c = blind;
	if (an > 0.5) {
		c = texture(bild, vec2(1.0 - uv.x, uv.y)).rgb;
	}
	vec2 r = min(uv, 1.0 - uv);
	float rand = smoothstep(0.0, 0.05, min(r.x, r.y * 0.6));
	float wisch = smoothstep(0.93, 1.0, sin((uv.x * 3.1 + uv.y * 1.7) * 6.0 + sin(uv.y * 9.0)));
	ALBEDO = c * mix(0.55, 1.0, rand) * vec3(0.95, 0.98, 1.0) + vec3(0.035) * wisch;
}
