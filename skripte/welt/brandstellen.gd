class_name Brandstellen
## Was in welcher Zone brennen kann (Pflichtenheft, Kapitel 11, Feuer).
## Umkippbares wird an seiner Kennung erkannt, alles andere steht hier mit Ort (Mitte der Unterseite) und Größe.

## Zone -> Anfänge der Kennungen
const DINGE := {
	1: ["muelleimer", "tonne_", "hof_tonne"],
	2: ["muelleimer", "jackenstaender", "buffet", "aufsteller"],
	3: ["flurkisten", "lagerkisten", "shirtkisten"],
	4: ["muelleimer", "jackenstaender", "buffet", "aufsteller"],
}
const ORTE := {
	1: [["absperrband_1", Vector3(-1.4, 0.86, -14.0), Vector3(8.5, 0.14, 0.1)], ["absperrband_2", Vector3(-1.4, 0.86, -11.6), Vector3(8.5, 0.14, 0.1)],
		["absperrband_3", Vector3(-1.4, 0.86, -9.4), Vector3(8.5, 0.14, 0.1)], ["unterschriftenliste", Vector3(-5.8, 0.72, 0.8), Vector3(1.4, 0.08, 0.7)],
		["bushaltestelle", Vector3(-4, 0, 14.15), Vector3(4.3, 2.55, 1.8)], ["beet", Vector3(27, 0.3, -13.4), Vector3(3.0, 1.5, 1.6)]],
	2: [["eingangsvorhang", Vector3(-12, 0.1, 12), Vector3(1.8, 2.3, 0.12)], ["sofa", Vector3(13.6, 0, 8.4), Vector3(1.0, 1.0, 2.3)],
		["theke", Vector3(-11, 0, -3), Vector3(0.95, 1.18, 10.2)]],
	3: [["vip_sofa", Vector3(2.9, 0.6, -6.5), Vector3(1.0, 1.0, 2.6)], ["portraet", Vector3(16, 0.4, 14.8), Vector3(2.1, 3.1, 0.2)]],
	4: [["buehnenvorhang", Vector3(0, 1.0, -19.78), Vector3(15.4, 6.2, 0.16)], ["djpult", Vector3(0, 1.0, -17.2), Vector3(4.0, 1.75, 1.3)]],
}


## In Tests ist die Zone leer, dort legt jeder Test sein Brennbares selbst an.
static func verteile(zone: Zone) -> void:
	for z: Zerstoerbar in zone.get_tree().get_nodes_in_group("zerstoerbar"):
		if DINGE.get(zone.nummer, []).any(func(a: String) -> bool: return z.kennung.begins_with(a)):
			zone.add_child(Brennbar.am_ding(z))
	# Auf der Bühne steht derselbe Club daneben
	for o: Array in ORTE.get(zone.nummer, []) + (ORTE[2] if zone.nummer == 4 else []):
		zone.add_child(Brennbar.am_ort(o[0], o[1], o[2]))
