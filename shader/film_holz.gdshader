shader_type spatial;
render_mode cull_disabled;
// Abgegriffener Messergriff: lange Maserung, Risse, speckiger Dreck an den Enden und um die Nieten, blanke Stelle in der Mitte.
varying vec3 ort;

float wuerfel(vec3 p) {
	p = fract(p * 0.1031);
	p += dot(p, p.zyx + 31.32);
	return fract((p.x + p.y) * p.z);
}

float rausch(vec3 p) {
	vec3 g = floor(p);
	vec3 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	g += 200.0;
	return mix(mix(mix(wuerfel(g), wuerfel(g + vec3(1, 0, 0)), f.x), mix(wuerfel(g + vec3(0, 1, 0)), wuerfel(g + vec3(1, 1, 0)), f.x), f.y),
		mix(mix(wuerfel(g + vec3(0, 0, 1)), wuerfel(g + vec3(1, 0, 1)), f.x), mix(wuerfel(g + vec3(0, 1, 1)), wuerfel(g + vec3(1, 1, 1)), f.x), f.y), f.z);
}

// Drei Lagen, 0 bis 1
float wolke(vec3 p) {
	return rausch(p) * 0.55 + rausch(p * 2.13 + 7.0) * 0.29 + rausch(p * 4.41 + 19.0) * 0.16;
}

// Neigt die Fläche nach einem Höhenfeld in Metern
vec3 beule(vec3 n, vec3 v, float h) {
	vec3 a = dFdx(v);
	vec3 b = dFdy(v);
	vec3 r1 = cross(b, n);
	vec3 r2 = cross(n, a);
	float d = dot(a, r1);
	return normalize(abs(d) * n - sign(d) * (dFdx(h) * r1 + dFdy(h) * r2));
}

void vertex() {
	ort = VERTEX;
}

void fragment() {
	float nah = 1.0 - smoothstep(0.00025, 0.0009, length(fwidth(ort)));
	vec3 q = vec3(ort.x * 90.0, ort.y * 9.0, ort.z * 150.0);
	q.z += 2.4 * rausch(vec3(ort.x * 40.0, ort.y * 28.0, ort.z * 40.0));
	float jahr = 0.5 + 0.5 * sin(q.z * 5.0 + 3.0 * rausch(q * 0.6));
	float faser = rausch(vec3(ort.x * 900.0, ort.y * 45.0, ort.z * 1500.0));
	float riss = smoothstep(0.045, 0.0, abs(rausch(vec3(ort.x * 70.0, ort.y * 14.0, ort.z * 210.0) + 8.0) - 0.5)) * smoothstep(0.50, 0.64, rausch(vec3(ort.x * 30.0, ort.y * 38.0, ort.z * 60.0) + 3.0));
	vec3 c = COLOR.rgb * mix(0.62, 1.05, jahr) * mix(1.0, 0.70 + 0.45 * faser, nah);
	float dreck = max(smoothstep(0.036, 0.057, abs(ort.y)), smoothstep(0.0085, 0.0050, min(min(length(ort.yz - vec2(-0.040, 0.0)), length(ort.yz - vec2(-0.002, 0.0))), length(ort.yz - vec2(0.036, 0.0)))));
	dreck = clamp(dreck * 0.75 + smoothstep(0.50, 0.70, wolke(ort * 85.0)) * 0.75, 0.0, 1.0);
	c *= mix(vec3(1.0), vec3(0.30, 0.23, 0.16), dreck);
	c *= 1.0 - 0.85 * riss;
	NORMAL = beule(NORMAL, VERTEX, (0.00016 * faser + 0.00020 * jahr - 0.0006 * riss) * nah);
	ALBEDO = c;
	ROUGHNESS = mix(0.72, 0.93, dreck);
	SPECULAR = 0.16;
}
