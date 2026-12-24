shader_type canvas_item;
// Fistus' Kopf im runden Rahmen: dunkler Grund mit Lichtschein, Blut läuft bei wenig Leben von oben herunter.

uniform float blut : hint_range(0.0, 1.0) = 0.0;
uniform float schlag : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	vec4 kopf = texture(TEXTURE, UV);
	float r = length(p);
	vec3 grund = mix(vec3(0.42, 0.12, 0.30), vec3(0.07, 0.03, 0.10), smoothstep(0.0, 1.0, r + p.y * 0.25));
	// Strahlen hinter dem Kopf
	float w = atan(p.y, p.x) * 6.0 / PI;
	grund *= 0.9 + 0.22 * step(0.5, fract(w));
	vec3 farbe = mix(grund, kopf.rgb, kopf.a);
	float spalte = floor(UV.x * 13.0);
	float tief = fract(sin(spalte * 12.9898) * 43758.5453);
	float lauf = blut * (0.18 + tief * 0.62);
	float tropfen = step(UV.y, lauf) * step(0.45, tief + blut * 0.5) * kopf.a;
	farbe = mix(farbe, vec3(0.52, 0.03, 0.04) * (0.7 + 0.5 * fract(UV.x * 13.0)), tropfen * 0.88);
	farbe = mix(farbe, vec3(0.95, 0.12, 0.08), schlag * 0.45);
	COLOR = vec4(farbe, 1.0 - smoothstep(0.985, 1.0, r));
}
