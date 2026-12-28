extends RefCounted
## Gäste im Club tun etwas: anstoßen, trinken, rauchen, reden, sich übergeben. Und nur, solange nichts Ernstes läuft.

var lauf: SceneTree


## Zählt mit, was die Gäste treiben: jede neue Handlung, jedes neue Gespräch, jedes Anstoßen
func _schau_zu(z: Zone, sekunden: float, gesehen: Dictionary, lage: Dictionary) -> void:
	for i in int(sekunden * 10.0):
		await Arena.warte(lauf, 0.1)
		for g in _leute():
			var war: String = lage.get(g, "")
			lage[g] = g.treiben.tut
			if g.treiben.tut != war and not g.treiben.tut.is_empty():
				gesehen[g.treiben.tut] = gesehen.get(g.treiben.tut, 0) + 1
		for r in z.gesellschaft.runden:
			for was: String in ["reden"] + (["anstossen"] if r.prost >= 0.0 else []):
				if not r.has(was):
					r[was] = true
					gesehen[was] = gesehen.get(was, 0) + 1


func _leute() -> Array:
	return lauf.get_nodes_in_group("figuren").filter(func(k: Kaempfer) -> bool: return k is Gast and k.treiben != null)


func test_leben() -> void:
	var z := await Zonenlauf.neu(lauf, 2)
	Spiel.fistus.schutz_zeit = 999.0
	var gesehen := {}
	var lage := {}
	for o: Vector3 in [Vector3(2.6, 0.02, 6.6), Vector3(22.0, 0.02, 3.4)]:
		Spiel.fistus.global_position = o
		await _schau_zu(z, 40.0, gesehen, lage)
	for was: String in ["anstossen", "trinken", "rauchen", "reden"]:
		lauf.pruefe(gesehen.get(was, 0) >= 2, "%s: %s" % [was, gesehen])
	lauf.pruefe(gesehen.get("kotzen", 0) in [1, 2], "Einer übergibt sich, aber nicht ständig: %s" % gesehen)
	lauf.pruefe(z.gesellschaft._bereite().all(func(g: Gast) -> bool: return g.abstand(Spiel.fistus) < 18.0), "Gespräche beginnen nur in der Nähe")
	# Wer wütend ist, liegt oder geht, macht nichts davon
	var g: Gast = _leute().filter(func(k: Gast) -> bool: return k.treiben.gespraechig())[0]
	g.werde_wuetend()
	lauf.pruefe(not g.treiben.gespraechig(), "Wer wütend ist, stößt nicht an")
	z.beginne_pruegelei()
	await Zonenlauf.einmarsch_vorbei(lauf)
	gesehen.clear()
	await _schau_zu(z, 5.0, gesehen, lage)
	lauf.pruefe(["anstossen", "reden", "trinken", "rauchen", "kotzen", "tanzen_1", "handy", "telefon", "einwerfen", "schniefen"].all(func(was: String) -> bool: return not gesehen.has(was)), "In der Prügelei ist Schluss mit gemütlich: %s" % gesehen)
	await Zonenlauf.weg(z, lauf)


## Drei Minuten an drei Orten: Im Club gibt es mehr als Bier, man sitzt, lehnt an der Wand, und niemand steht im anderen
func test_drei_minuten() -> void:
	var z := await Zonenlauf.neu(lauf, 2)
	Spiel.fistus.schutz_zeit = 9999.0
	var gesehen := {}
	var lage := {}
	var sitzt: Array = _leute().filter(func(g: Gast) -> bool: return g.treiben.sitzt)
	lauf.pruefe(sitzt.size() >= 12, "Gleich am Anfang sitzen %d" % sitzt.size())
	for o: Vector3 in [Vector3(2.6, 0.02, 6.6), Vector3(4.0, 0.02, 15.0), Vector3(22.0, 0.02, 3.4)]:
		Spiel.fistus.global_position = o
		await _schau_zu(z, 60.0, gesehen, lage)
		var da := _leute().filter(func(g: Gast) -> bool: return not g.liegt and g._lauftempo <= 0.0)
		for i in da.size():
			for k in range(i + 1, da.size()):
				if da[i].global_position.distance_to(da[k].global_position) < 0.45:
					lauf.pruefe(false, "%s und %s stehen ineinander bei %s" % [da[i].modell, da[k].modell, da[i].global_position])
	for was: String in ["einwerfen", "schniefen", "anlehnen", "handy", "tanzen_1"]:
		lauf.pruefe(gesehen.has(was), "%s kommt vor: %s" % [was, gesehen])
	lauf.pruefe(not gesehen.has("frieren"), "Drinnen friert niemand")
	await Zonenlauf.weg(z, lauf)


## Auch hinter der Bühne stehen Leute herum, trinken, reden, und einer muss mal
func test_backstage_leben() -> void:
	var z := await Zonenlauf.neu(lauf, 3)
	Spiel.fistus.schutz_zeit = 9999.0
	var leute := _leute()
	lauf.pruefe(leute.size() == 7, "%d Leute mit Bändchen" % leute.size())
	lauf.pruefe(leute.filter(func(g: Gast) -> bool: return g.treiben.sitzt).size() == 1, "Einer sitzt auf der Bank")
	var orte := leute.map(func(g: Gast) -> Vector3: return g.global_position)
	var gesehen := {}
	await _schau_zu(z, 80.0, gesehen, {})
	for was: String in ["anstossen", "trinken", "rauchen", "reden", "kotzen"]:
		lauf.pruefe(gesehen.has(was), "%s kommt vor: %s" % [was, gesehen])
	for i in leute.size():
		lauf.pruefe(is_instance_valid(leute[i]) and BackstagePlan.raum_bei(leute[i].global_position) == BackstagePlan.raum_bei(orte[i]), "Jeder bleibt in seinem Raum: %s" % BackstagePlan.raum_bei(orte[i]))
	await Zonenlauf.weg(z, lauf)


## Der Raucherhof ist belebt: mindestens 18 Leute, fast alle in Grüppchen, und die Dinge auf Augenhöhe versperren keinem den Weg.
func test_hof_belebt() -> void:
	var z := await Zonenlauf.neu(lauf, 2)
	var hof := []
	for k: Kaempfer in lauf.get_nodes_in_group("figuren"):
		if k is Gast and ClubAnbauten.HOF.has_point(Vector2(k.global_position.x, k.global_position.z)):
			hof.append(k)
	lauf.pruefe(hof.size() >= 18, "Leute im Raucherhof: %d" % hof.size())
	var zu_zweit := hof.filter(func(a: Gast) -> bool: return hof.any(func(b: Gast) -> bool: return b != a and a.abstand(b) < 2.4)).size()
	lauf.pruefe(zu_zweit >= hof.size() * 0.7, "In Grüppchen stehen oder sitzen %d von %d" % [zu_zweit, hof.size()])
	# Vier Ecken, in jeder ist jemand
	for ecke: Rect2 in [Rect2(15, -7, 8, 9.5), Rect2(22, -7, 7, 9.5), Rect2(15, 2.5, 8, 9.5), Rect2(22, 2.5, 7, 9.5)]:
		var da := hof.filter(func(a: Gast) -> bool: return ecke.has_point(Vector2(a.global_position.x, a.global_position.z))).size()
		lauf.pruefe(da >= 2, "Ecke %s: %d Leute" % [ecke, da])
	await Zonenlauf.weg(z, lauf)


## Wo es kracht, feuert der eine an, der andere filmt, und die Ängstlichen rücken ab. Danach leben alle weiter wie vorher.
func test_gaffer() -> void:
	var z := await Zonenlauf.neu(lauf, 2)
	Spiel.fistus.schutz_zeit = 999.0
	Spiel.fistus.global_position = Vector3(2.6, 0.02, 6.6)
	await Arena.warte(lauf, 0.5)
	var ort := Spiel.fistus.global_position
	Ereignisse.schandtat.emit("pinkeln", ort, null)
	var gesehen := {}
	var geredet := false
	for i in 40:
		await Arena.warte(lauf, 0.1)
		for g: Gast in _leute():
			if not g.treiben.tut.is_empty():
				gesehen[g.treiben.tut] = true
		geredet = geredet or z.gesellschaft.runden.size() > 0
	for was: String in ["anfeuern", "filmen", "abruecken"]:
		lauf.pruefe(gesehen.has(was), "%s kommt vor: %s" % [was, gesehen])
	lauf.pruefe(z.gesellschaft.kracht > 0.0, "Nach vier Sekunden schauen sie noch")
	await Arena.warte(lauf, 5.0)
	lauf.pruefe(z.gesellschaft.kracht <= 0.0 and _leute().all(func(g: Gast) -> bool: return not g.treiben.tut in Gastleben.ROLLEN.values()), "Danach geht jeder wieder seiner Sache nach")
	await Zonenlauf.weg(z, lauf)
