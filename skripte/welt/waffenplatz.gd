class_name Waffenplatz
## Wo in jeder Zone Schlagwaffen lehnen, hängen und herumliegen. Nach einer Weile steht ungesehen wieder eine da.

## Zone: [Waffe, Ort der Unterkante, Drehung in Grad]
const ORTE := {
	1: [["huetchen", Vector3(10.9, 0, 19.8), Vector3.ZERO], ["huetchen", Vector3(13.2, 0, 3.4), Vector3(0, 25, 0)], ["zwerg", Vector3(25.6, 0.02, -11.9), Vector3(0, 200, 0)],
		["zwerg", Vector3(26.4, 0.02, -11.7), Vector3(0, 170, 0)], ["klappstuhl", Vector3(10.3, 0, 6.2), Vector3(-14, 90, 0)]],
	2: [["barhocker", Vector3(-9.0, 0, -5.6), Vector3.ZERO], ["barhocker", Vector3(-9.4, 0, 0.2), Vector3(0, 30, 0)], ["loescher", Vector3(-14.72, 0.75, 8.6), Vector3(0, 90, 0)],
		["fisch", Vector3(-21.0, 1.08, -10.2), Vector3(0, 0, 90)], ["klappstuhl", Vector3(21.2, 0, 6.4), Vector3(-14, 0, 0)]],
	3: [["pfanne", Vector3(4.6, 0.93, 5.1), Vector3(-90, 35, 0)], ["staender", Vector3(17.6, 0, -6.0), Vector3.ZERO], ["mopp", Vector3(22.4, 0, 2.2), Vector3(-9, 90, 0)],
		["loescher", Vector3(20.72, 0.75, 2.1), Vector3(0, -90, 0)], ["barhocker", Vector3(38.9, 0, 6.6), Vector3.ZERO]],
	4: [["gitarre", Vector3(9.04, 1.89, -13.2), Vector3(-10, 90, 180)], ["gitarre", Vector3(-4.0, 1.89, -31.77), Vector3(-10, 0, 180)], ["staender", Vector3(-8.7, 1.0, -16.6), Vector3.ZERO],
		["loescher", Vector3(7.0, 1.0, -17.9), Vector3(0, -90, 0)], ["klappstuhl", Vector3(-10.8, 1.0, -21.6), Vector3(-14, 180, 0)]],
}

## Daran läuft er vorbei, nicht hindurch. Gäste haben genug mit sich selbst zu tun.
const SPERRIG: Array[String] = ["klappstuhl", "barhocker", "loescher", "staender"]


static func stelle_auf(zone: Zone) -> void:
	for a: Array in ORTE.get(zone.nummer, []):
		var v := Vorrat.neu("waffe", a[1], false)
		v.platz([a[0]], Vector3.ZERO, 1.0, a[2])
		v.add_to_group("waffenplatz")
		v.sperrig = a[0] in SPERRIG
		zone.add_child(v)
	Spiel.fistus.collision_mask |= ClubAnbauten.EBENE_FISTUS_SPERRE
