class_name Abgangsorte
## Wo man in welcher Zone jemanden unterbringen kann. Theke, Klos und Boxen gelten in Club und Halle gemeinsam, samt Schaden.

## Art, Ort am Boden, Drehung in Grad (0: Fistus steht südlich davon), Kennung eines Zerstörbaren oder leer
const DRAUSSEN := [
	["dixi", Vector3(-17.5, 0, 4.8), 90.0, "dixi_1"],
	["dixi", Vector3(-17.5, 0, 7.0), 90.0, "dixi_2"],
	["container", Vector3(-17, 0, -11.4), 0.0, ""],
	["container", Vector3(-21.2, 0, 4.0), -90.0, ""],
	["container", Vector3(-21.2, 0, 14.4), -90.0, ""],
	["imbiss", Vector3(16.16, 0, -7.2), -90.0, ""],
	["einkaufswagen", Vector3(-1.0, 0, 10.4), 0.0, "einkaufswagen"],
]
const CLUB := [
	["theke", Vector3(-11, 0, -3), 90.0, ""],
	["box", Vector3(-6.4, 0, -8.4), 0.0, "box_-6_-8"],
	["box", Vector3(6.4, 0, -8.4), 0.0, "box_6_-8"],
	["box", Vector3(-6.4, 0, 2.2), 180.0, "box_-6_2"],
	["box", Vector3(6.4, 0, 2.2), 180.0, "box_6_2"],
	["buffet", Vector3(-9, 0, 7.0), 0.0, "buffet"],
]
const KLOS := [
	["klo", Vector3(3.4, 0, 19.3), 180.0, ""],
	["klo", Vector3(5.2, 0, 19.3), 180.0, ""],
	["klo", Vector3(7.0, 0, 19.3), 180.0, ""],
]
const HINTEN := [
	["fritteuse", Vector3(3.6, 0, 8.99), 180.0, ""],
	["thron", Vector3(27.35, 0.3, 2.5), -90.0, ""],
	["kleiderstange", Vector3(20.45, 0, 10.3), -90.0, "kleiderstange"],
]
const BUEHNE := [
	["eiswanne", Vector3(0.6, BuehnenPlan.BODEN, -24.6), 0.0, ""],
	["trommel", Vector3(-5.2, BuehnenPlan.BODEN, -30), 0.0, ""],
]
const PLAN := {1: [DRAUSSEN], 2: [CLUB, KLOS], 3: [HINTEN], 4: [CLUB, BUEHNE]}
## So viele Arten gibt es im ganzen Spiel
const ARTEN := 14


static func stelle_auf(zone: Zone) -> void:
	var dinge := {}
	for n: Node in zone.find_children("*", "StaticBody3D", true, false):
		if n is Zerstoerbar:
			dinge[n.kennung] = n
	for liste: Array in PLAN.get(zone.nummer, []):
		_stelle(zone, liste, dinge)
	for g: Node in zone.get_children():
		if g is Grossgeraet and g.art == "popcorn":
			Abgangsort.neu(zone, "popcorn", g.position, 0.0, g, 1, "club")


## Im Endkampf sind die Klos zu, erst zur Schlussparty und im freien Spiel gehen sie auf
static func oeffne_klos(zone: Zone) -> void:
	_stelle(zone, KLOS, {})


static func _stelle(zone: Zone, liste: Array, dinge: Dictionary) -> void:
	var nummern := {}
	for p: Array in liste:
		nummern[p[0]] = nummern.get(p[0], 0) + 1
		var ding: Node3D = dinge.get(p[3])
		if not p[3].is_empty() and ding == null:
			continue
		if p[0] == "klo":
			ding = Kloschuessel.bei(p[1], zone.get_tree())
		Abgangsort.neu(zone, p[0], p[1], p[2], ding, nummern[p[0]], {DRAUSSEN: "zone1", CLUB: "club", KLOS: "club", HINTEN: "zone3", BUEHNE: "buehne"}[liste])
