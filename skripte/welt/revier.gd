class_name Revier
## Was jede Zone gleich viel bekommt: ein Großgerät, zwei Trupps Kleinvieh und einen Karton mit Kater.

## Zone: Großgerät mit Ort und Drehung, Kater mit Ort und Drehung, Kleinvieh als [Art, Ort, Anzahl]
const PLAN := {
	1: {"geraet": ["hydrant", Vector3(-10.5, 0, 15.1), 180.0], "kater": [Vector3(-25.9, 0, 21.3), 180.0],
		"vieh": [["taube", Vector3(23.6, 0, 8.2), 6], ["taube", Vector3(-6, 0, 18.5), 5]]},
	2: {"geraet": ["popcorn", Vector3(-1.7, 0, 14.2), 180.0], "kater": [Vector3(-13.8, 3.7, 11.2), 30.0],
		"vieh": [["ratte", Vector3(-18, 0, -6), 4], ["ratte", Vector3(12, 0, 18), 4]]},
	3: {"geraet": ["windmaschine", Vector3(17.7, 0, 4.42), 0.0], "kater": [Vector3(14.0, 0, -11.2), 180.0],
		"vieh": [["ratte", Vector3(26.6, 0, -11), 4], ["ratte", Vector3(5, 0, -11), 4]]},
	4: {"geraet": ["schaumkanone", Vector3(-6.6, 1.0, -22.6), 180.0], "kater": [Vector3(5.4, -1.6, -16.6), 0.0],
		"vieh": [["ratte", Vector3(0, -1.6, -18), 5], ["taube", Vector3(5, 4.8, -13), 4]]},
}


static func stelle_auf(zone: Zone) -> void:
	if not PLAN.has(zone.nummer):
		return
	var p: Dictionary = PLAN[zone.nummer]
	zone.add_child(Grossgeraet.neu(p.geraet[0], p.geraet[1], p.geraet[2]))
	zone.bau.entdeckung("entdeckung." + p.geraet[0], p.geraet[1])
	zone.add_child(Kater.in_zone(zone.nummer, p.kater[0], p.kater[1]))
	zone.bau.entdeckung("entdeckung.kater_%d" % zone.nummer, p.kater[0])
	for v: Array in p.vieh:
		zone.add_child(Kleinvieh.neu(v[0], v[1], v[2]))
	Abgangsorte.stelle_auf(zone)
