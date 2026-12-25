shader_type spatial;
render_mode cull_disabled;
// Flüssigkeit im Gefäß: Das Netz füllt es ganz, alles über dem Spiegel fällt weg. Der Spiegel bleibt waagerecht, auch wenn man kippt.
// Innen sieht man von oben auf die Rückseiten, sie zeigen die Oberfläche.
uniform vec3 ton : source_color = vec3(0.85, 0.55, 0.1);
uniform vec3 oben : source_color = vec3(1.0, 0.9, 0.7);
// Ebene in der Welt: Richtung nach oben und Abstand
uniform vec4 spiegel = vec4(0.0, 1.0, 0.0, 0.0);
// Dicke des Schaums in Metern
uniform float schaum = 0.0;
uniform float sprudel = 0.0;
uniform float leuchtet = 0.12;
varying vec3 ort;

float zufall(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }

void vertex() { ort = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }

void fragment() {
	float h = spiegel.w - dot(spiegel.xyz, ort);
	if (h < 0.0) discard;
	vec3 c = ton * mix(1.15, 0.7, clamp(h / 0.16, 0.0, 1.0));
	vec2 z = vec2(ort.x + ort.z, ort.y - TIME * 0.045) * 260.0;
	float blase = step(0.955, zufall(floor(z))) * sprudel;
	c = mix(c, oben, blase * 0.8);
	float zacke = 0.8 + 0.4 * zufall(floor(vec2(ort.x + ort.z, ort.z - ort.x) * 240.0));
	if (h < schaum * zacke) c = oben * (0.88 + 0.16 * zufall(floor(ort.xz * 320.0)));
	if (!FRONT_FACING) {
		c = schaum > 0.0005 ? oben * (0.90 + 0.14 * zufall(floor(ort.xz * 220.0))) : mix(ton, oben, 0.35);
		NORMAL = (VIEW_MATRIX * vec4(spiegel.xyz, 0.0)).xyz;
	}
	ALBEDO = c;
	EMISSION = c * leuchtet;
	ROUGHNESS = 0.18;
	SPECULAR = 0.6;
}
