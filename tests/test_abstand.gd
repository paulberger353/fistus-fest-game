extends RefCounted
## Aufrechte Figuren stehen nicht ineinander, auch nicht im Kampf. Getragen, gepackt und huckepack zählt nicht.

## Näher als so viele Meter von Mitte zu Mitte heißt ineinander
const NAH := 0.45
## So lange darf ein Paar das am Stück, etwa nach einem Rückstoß
const KURZ := 0.7

var lauf: SceneTree


## Längste Zeit am Stück, die ein Paar zu nah steht, dazu die Zahl der Angriffe
func _beobachte(sekunden: float) -> Dictionary:
	var seit := {}
	var laengste := 0.0
	var angriffe := 0
	var holt_aus := {}
	for i in int(sekunden * 60.0):
		await lauf.physics_frame
		Spiel.koerper.leben = 100.0
		var da: Array = lauf.get_nodes_in_group("figuren").filter(func(k: Kaempfer) -> bool: return k.braucht_platz())
		var jetzt := {}
		for x in da.size():
			var p: Kaempfer = da[x]
			if p is Gegner:
				if not p.angriff.is_empty() and not holt_aus.get(p, false):
					angriffe += 1
				holt_aus[p] = not p.angriff.is_empty()
			for y in range(x + 1, da.size()):
				if p.abstand(da[y]) < NAH and absf(p.global_position.y - da[y].global_position.y) < 1.0:
					var paar := Vector2i(p.get_instance_id() % 1000000007, da[y].get_instance_id() % 1000000007)
					jetzt[paar] = seit.get(paar, 0.0) + 1.0 / 60.0
					laengste = maxf(laengste, jetzt[paar])
		seit = jetzt
	return {"laengste": laengste, "angriffe": angriffe}


func _pruefe(was: String, e: Dictionary, angriffe: int) -> void:
	lauf.pruefe(e.laengste <= KURZ, "%s: längstens %.2f s ineinander" % [was, e.laengste])
	lauf.pruefe(e.angriffe >= angriffe, "%s: sie greifen weiter an, %d-mal" % [was, e.angriffe])


func test_pruegelei_mit_abstand() -> void:
	var z := await Zonenlauf.neu(lauf, 2, func() -> void:
		Spiel.stand.merker["tuersteher_besiegt"] = true
		Spiel.stand.dauerhaft["messer"] = true)
	Spiel.fistus.global_position = Vector3(0, 0.02, -2)
	z.beginne_pruegelei()
	_pruefe("Große Prügelei", await _beobachte(20.0), 8)
	await Zonenlauf.weg(z, lauf)


func test_security_mit_abstand() -> void:
	var z := await Zonenlauf.neu(lauf, 2)
	Spiel.fistus.global_position = Vector3(2, 0.02, 6.5)
	z.aerger.mindestens(100.0)
	_pruefe("Security", await _beobachte(15.0), 8)
	await Zonenlauf.weg(z, lauf)


func test_garderobe_mit_abstand() -> void:
	var z := await Zonenlauf.neu(lauf, 3)
	Spiel.fistus.global_position = Vector3(14, 0.02, 4)
	z.garderobe.oeffne()
	z._hetze(z.garderobe_leute)
	z._verstaerkung = 1.0
	z.schritt_nr = z.Schritt.GARDEROBE
	_pruefe("Garderobe", await _beobachte(15.0), 8)
	await Zonenlauf.weg(z, lauf)


## Gerufene Roadies kommen herein, auch wenn sie Fistus schon durch die Hintertür sehen
func test_hintertuer() -> void:
	var z := await Zonenlauf.neu(lauf, 3)
	Spiel.fistus.global_position = Vector3(29, 0.02, 0)
	z.lager.oeffne()
	z.holger.global_position = Vector3(32, 0, -2.6)
	z.holger.lage = Holger.Lage.LAGER
	z.schritt_nr = z.Schritt.LAGER
	z._ruft = 0.0
	await Arena.warte(lauf, 0.1)
	var neue: Array = z.lager_leute.filter(func(r: Roadie) -> bool: return r.global_position.z < -4.0)
	lauf.pruefe(neue.size() == 2, "Zwei kommen durch die Hintertür: %d" % neue.size())
	z._ruft = 99.0
	var e := await _beobachte(3.0)
	lauf.pruefe(neue.all(func(r: Roadie) -> bool: return r.global_position.z > -4.0 and r.tritt_ein == Vector3.INF), "Nach 3 s stehen beide im Lager")
	lauf.pruefe(e.laengste <= KURZ, "Lager: längstens %.2f s ineinander" % e.laengste)
	_pruefe("Lager", await _beobachte(12.0), 5)
	await Zonenlauf.weg(z, lauf)


## Zwei genau aufeinander rücken auseinander, wer läuft, kommt an einem Stehenden vorbei
func test_ausweichen() -> void:
	var a := await Arena.neu(lauf)
	var eins := a.puppe(Vector3(3, 0, 0))
	var zwei := a.puppe(Vector3(3, 0, 0))
	await Arena.warte(lauf, 1.0)
	lauf.pruefe(eins.abstand(zwei) > NAH, "Aufeinander gestellt rücken sie auf %.2f m ab" % eins.abstand(zwei))
	zwei.gepackt = true
	zwei.global_position = eins.global_position
	var vorher := eins.global_position
	await Arena.warte(lauf, 0.5)
	lauf.pruefe(eins.global_position.distance_to(vorher) < 0.05, "Wer getragen wird, schiebt niemanden weg")
	await Arena.weg(a, lauf)


## Die Preise über der Theke hängen vor Lampen und Gläsern, ein Laser blendet dicht vor der Kamera aus
func test_freie_sicht_im_club() -> void:
	var z := await Zonenlauf.neu(lauf, 2)
	var preise: Label3D = z.find_child("Preise", true, false)
	lauf.pruefe(preise.position.x > -11.0 + 0.32, "Die Preistafel hängt vor den Lampen")
	var licht: Lichtspiel = z.find_child("Lichtspiel", true, false)
	var stoff: StandardMaterial3D = (licht.get_child(1) as MultiMeshInstance3D).material_override
	lauf.pruefe(stoff.distance_fade_mode == BaseMaterial3D.DISTANCE_FADE_PIXEL_ALPHA and stoff.distance_fade_min_distance >= 0.5, "Laser unter %.1f m Abstand sind unsichtbar" % stoff.distance_fade_min_distance)
	await Zonenlauf.weg(z, lauf)
