extends RefCounted
## Fistus greift nicht durch Wände, Decken und Laufstege, kommt aber an alles heran, was man benutzen kann.

var lauf: SceneTree


## Die Kamera zieht erst nach, deshalb zählt die Augenhöhe
func _augen(ort: Vector3) -> Vector3:
	Spiel.fistus.global_position = ort
	return ort + Vector3.UP * 1.62


## Ein Standplatz auf dem Wegenetz, von dem aus er freie Hand hat, sonst INF
func _platz_fuer(z: Zone, n: Node3D) -> Vector3:
	var netz := z.get_world_3d().navigation_map
	var punkt: Vector3 = n.griffpunkt()
	for r: float in [0.8, 1.3, 1.8]:
		for i in 12:
			var soll := Vector3(punkt.x, 0, punkt.z) + Vector3(cos(TAU * i / 12.0), 0, sin(TAU * i / 12.0)) * r
			for boden: float in [n.global_position.y - 1.0, n.global_position.y, 0.0]:
				var ort := NavigationServer3D.map_get_closest_point(netz, Vector3(soll.x, boden, soll.z))
				if Vector2(ort.x - punkt.x, ort.z - punkt.z).length() > Werte.zahl("welt", "benutzen.reichweite"):
					continue
				var auge := _augen(ort)
				if absf(punkt.y - auge.y) < 2.2 and not Spiel.fistus.haende.verdeckt(n, punkt, auge):
					return ort
	return Vector3.INF


func test_alles_greifbar() -> void:
	for nummer in [1, 2, 3, 4]:
		var z := await Zonenlauf.neu(lauf, nummer)
		await Arena.warte(lauf, 0.3)
		var fern := []
		var zahl := 0
		for n: Node in lauf.get_nodes_in_group("benutzbar"):
			if n is Kaempfer or not n.is_inside_tree():
				continue
			zahl += 1
			if _platz_fuer(z, n) == Vector3.INF:
				fern.append("%s „%s“ bei %s" % [n.name, n.get("wort"), n.griffpunkt().snapped(Vector3.ONE * 0.1)])
		lauf.pruefe(zahl > 5 and fern.is_empty(), "Zone %d: %d Dinge, unerreichbar: %s" % [nummer, zahl, fern])
		await Zonenlauf.weg(z, lauf)


## Unter dem Laufsteg reicht er nicht ans Fernglas, neben der Wand nicht ans Nest auf dem Kabelboden
func test_nicht_durch_decken() -> void:
	var z := await Zonenlauf.neu(lauf, 3)
	await Arena.warte(lauf, 0.2)
	var h := Spiel.fistus.haende
	for fall: Array in [["Fernglas", Vector3(40.9, 0.02, -7.0)], ["Nest", Vector3(30.3, 0.02, -7.5)]]:
		var ding: Node3D = z.find_child(fall[0], true, false) if fall[0] == "Fernglas" else null
		if ding == null:
			for v: Vorrat in z.find_children("*", "Vorrat", true, false):
				if v.wo == "nest":
					ding = v.stuecke()[0]
		var auge := _augen(fall[1])
		lauf.pruefe(h.verdeckt(ding, ding.griffpunkt(), auge), "%s: von unten nicht zu greifen" % fall[0])
	await Zonenlauf.weg(z, lauf)
