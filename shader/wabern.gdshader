shader_type spatial;
// Wand, die sich wölbt. Das Netz ist ein Einheitswürfel, masse sind seine wahren Maße.
// Die Ränder bleiben stehen, damit keine Lücken aufreißen.
uniform vec4 farbe : source_color = vec4(1.0);
uniform vec3 masse = vec3(1.0);
uniform float weite = 0.0;
void vertex() {
	bool laengs = masse.x > masse.z;
	float an = laengs ? VERTEX.x : VERTEX.z;
	float rand = cos(an * 3.14159) * cos(VERTEX.y * 3.14159);
	float lang = max(masse.x, masse.z);
	float welle = 0.55 + 0.45 * cos(an * lang * 6.28318 / max(lang / 2.0, 3.0));
	VERTEX += (laengs ? vec3(0.0, 0.0, 1.0 / masse.z) : vec3(1.0 / masse.x, 0.0, 0.0)) * weite * rand * welle;
}
void fragment() {
	NORMAL = normalize(cross(dFdy(VERTEX), dFdx(VERTEX)));
	ALBEDO = farbe.rgb;
	ROUGHNESS = 0.8;
}
