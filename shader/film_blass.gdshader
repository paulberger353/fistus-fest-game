shader_type canvas_item;
// Das stehende Spiel hinter der Szene verliert die Hälfte seiner Farbe.
uniform sampler2D bild : hint_screen_texture, filter_nearest;
uniform float anteil = 0.0;
void fragment() {
	vec3 c = texture(bild, SCREEN_UV).rgb;
	COLOR = vec4(mix(c, vec3(dot(c, vec3(0.299, 0.587, 0.114))), 0.5 * anteil) * (1.0 - 0.25 * anteil), 1.0);
}
