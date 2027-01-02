class_name Umwege
## Stellen, an denen etwas Sichtbares steht, das niemanden aufhält: Fundessen, Waffen, Pfosten, Zierrat an der Wand.
## Sie kommen ins Wegenetz, damit alle außen herum gehen und keiner darin stehen bleibt.

## So viel Luft bleibt um das Ding, damit niemand mit der Mitte darin steht. Mehr macht in engen Räumen die Wege zu.
const LUFT := 0.15
## Je Zone, Fläche am Boden (x, z) und Höhe: Zierrat ohne eigenen Körper, dazu Marias Auto, Großgeräte und Boxentürme, die nicht unter dem Netz hängen.
## Zone 4 hat Club und Bühne
const FLAECHEN := {
	1: [[Rect2(-33.48, 14.85, 0.63, 0.80), 0.0], [Rect2(-33.32, 27.02, 0.64, 0.50), 0.0], [Rect2(-19.52, -10.14, 0.91, 1.46), 0.0], [Rect2(-19.48, 14.85, 0.46, 0.63), 0.0],
		[Rect2(-19.48, 19.61, 0.50, 0.37), 0.0], [Rect2(-13.32, -13.32, 0.97, 1.34), 0.0], [Rect2(-11.52, -14.48, 0.41, 0.50), 0.0], [Rect2(-10.89, 14.68, 0.78, 0.84), 0.0],
		[Rect2(-0.82, 3.36, 3.64, 4.79), 0.0], [Rect2(8.02, 3.85, 1.96, 0.63), 0.0], [Rect2(12.02, -15.52, 0.50, 0.41), 0.0], [Rect2(12.85, -13.65, 0.80, 0.97), 0.0],
		[Rect2(15.18, -5.02, 0.47, 1.17), 0.0], [Rect2(18.11, -15.15, 1.15, 0.80), 0.0], [Rect2(18.52, 14.68, 0.63, 0.64), 0.0], [Rect2(18.98, 3.35, 0.50, 0.54), 0.0],
		[Rect2(30.02, 2.61, 1.13, 1.21), 0.0], [Rect2(32.35, 27.18, 0.54, 0.47), 0.0], [Rect2(32.85, 26.61, 0.80, 0.71), 0.0], [Rect2(-20.52, 20.98, 0.28, 0.28), 0.0],
		[Rect2(-17.14, -8.26, 0.28, 0.28), 0.0]],
	2: [[Rect2(-16.14, 3.18, 0.62, 0.80), 0.0], [Rect2(-14.65, 5.52, 1.30, 1.80), 0.0], [Rect2(-14.15, -7.65, 0.54, 0.80), 0.0], [Rect2(-14.26, 0.61, 0.65, 0.78), 0.0],
		[Rect2(-2.32, 13.68, 0.97, 0.97), 0.0], [Rect2(-0.39, -11.15, 0.78, 0.41), 0.0], [Rect2(1.35, 15.74, 0.63, 0.58), 0.0], [Rect2(6.85, -11.15, 0.30, 0.30), 0.0],
		[Rect2(9.52, -11.48, 0.46, 1.46), 0.0], [Rect2(12.11, -11.65, 0.54, 1.63), 0.0], [Rect2(12.61, 0.85, 0.87, 0.80), 0.0], [Rect2(13.11, 9.85, 1.54, 1.80), 0.0],
		[Rect2(16.24, 17.86, 1.15, 1.03), 0.0], [Rect2(17.68, 10.52, 1.80, 1.13), 0.0], [Rect2(24.02, 11.18, 1.30, 0.47), 0.0], [Rect2(27.35, -6.48, 1.30, 1.12), 0.0],
		[Rect2(27.68, 6.11, 0.97, 1.53), 0.0], [Rect2(12.61, 12.74, 1.53, 1.52), 0.0], [Rect2(14.74, 19.24, 0.28, 0.40), 0.0]],
	3: [[Rect2(3.52, -2.32, 0.87, 0.47), 0.0], [Rect2(17.02, 4.02, 1.37, 0.63), 0.0], [Rect2(39.61, 0.74, 0.37, 0.41), 0.0], [Rect2(29.52, 4.68, 0.46, 1.14), 0.0],
		[Rect2(30.61, 4.61, 0.54, 0.78), 0.0], [Rect2(6.86, -11.64, 1.40, 0.40), 0.0], [Rect2(9.86, -9.76, 0.78, 0.90), 0.0], [Rect2(10.24, 6.98, 0.40, 0.91), 0.0],
		[Rect2(11.36, 5.48, 0.90, 0.78), 0.0], [Rect2(12.11, 12.74, 0.78, 0.78), 0.0], [Rect2(16.11, -4.52, 0.28, 0.28), 0.0], [Rect2(19.11, -11.64, 0.53, 0.53), 0.0],
		[Rect2(19.98, 5.48, 0.66, 0.41), 0.0], [Rect2(21.36, 7.11, 6.03, 0.53), 0.0], [Rect2(27.74, 7.11, 0.90, 0.53), 0.0], [Rect2(33.24, -5.26, 0.52, 0.52), 0.0],
		[Rect2(36.48, -9.02, 0.54, 0.66), 0.0], [Rect2(36.61, -10.64, 2.78, 0.40), 0.0], [Rect2(36.61, -7.64, 0.53, 0.53), 0.0], [Rect2(37.24, -5.26, 0.52, 0.52), 0.0],
		[Rect2(38.86, -9.14, 0.78, 0.78), 0.0], [Rect2(38.86, -7.64, 1.28, 0.40), 0.0], [Rect2(39.74, 4.61, 0.40, 0.53), 0.0]],
	4: [[Rect2(-7.15, -15.52, 1.13, 1.50), 1.0], [Rect2(-7.02, -23.26, 0.91, 1.41), 1.0], [Rect2(6.02, -15.48, 1.30, 1.46), 1.0], [Rect2(-16.14, 3.18, 0.62, 0.80), 0.0],
		[Rect2(-14.65, 5.52, 1.30, 1.80), 0.0], [Rect2(-14.15, -7.65, 0.54, 0.80), 0.0], [Rect2(-14.26, 0.61, 0.65, 0.78), 0.0], [Rect2(13.11, 9.85, 1.54, 1.80), 0.0],
		[Rect2(16.24, 17.86, 1.15, 1.03), 0.0], [Rect2(17.68, 10.52, 1.80, 1.13), 0.0], [Rect2(24.02, 11.18, 1.30, 0.47), 0.0], [Rect2(27.35, -6.48, 1.30, 1.13), 0.0],
		[Rect2(27.68, 6.11, 0.97, 1.53), 0.0], [Rect2(12.61, 12.74, 1.53, 1.52), 0.0], [Rect2(14.74, 19.24, 0.28, 0.40), 0.0]],
}


static func trage_ein(zone: Zone) -> void:
	for s: Array in Fundessen.STELLEN.get(zone.nummer, []):
		_neu(zone, s[0], Vector2.ONE * ((0.3 if s[1] == "huetchen" else 0.2) + LUFT))
	for w: Array in Waffenplatz.ORTE.get(zone.nummer, []):
		if w[0] in Waffenplatz.SPERRIG or w[0] in ["zwerg", "huetchen"]:
			_neu(zone, w[1], Vector2.ONE * (0.25 + LUFT))
	for z: Node in zone.find_children("*", "StaticBody3D", true, false):
		if z is Zerstoerbar and z.kennung.begins_with("absperrpfosten"):
			_neu(zone, z.global_position, Vector2.ONE * (0.17 + LUFT))
	for f: Array in FLAECHEN.get(zone.nummer, []):
		var r: Rect2 = f[0]
		_neu(zone, Vector3(r.get_center().x, f[1], r.get_center().y), r.size / 2.0)


static func _neu(zone: Zone, ort: Vector3, halb: Vector2) -> void:
	var h := NavigationObstacle3D.new()
	h.vertices = PackedVector3Array([Vector3(-halb.x, 0, -halb.y), Vector3(halb.x, 0, -halb.y), Vector3(halb.x, 0, halb.y), Vector3(-halb.x, 0, halb.y)])
	h.height = 1.2
	h.affect_navigation_mesh = true
	# Der Abstand ist schon eingerechnet, sonst gingen enge Gänge zu
	h.carve_navigation_mesh = true
	h.avoidance_enabled = false
	h.position = ort + Vector3.DOWN * 0.3
	zone.netz.add_child(h)
