extends RefCounted
## Übersichtskarte auf dem Bierdeckel: Taste, Räume, Standort, Ziel, Entdeckungen, Kampf.

var lauf: Object


func _oeffne(f: Fistus) -> void:
	f.karte.schalte()
	await Arena.warte(lauf, 0.5)


func _zone(nummer := 3) -> Zone:
	var z := await Zonenlauf.neu(lauf, nummer)
	Spiel.stand.dauerhaft.karte = {}
	Spiel.stand.dauerhaft.entdeckt = []
	await Arena.warte(lauf, 0.4)
	return z


## Steht nah genug an r und schaut keinen an, damit kein Kampf dazwischenkommt
func _stell(f: Fistus, ort: Vector3) -> void:
	f.global_position = ort
	await Arena.warte(lauf, 0.35)


func test_taste_ist_umbelegbar() -> void:
	lauf.pruefe(Belegung.STANDARD.karte == KEY_M, "Die Karte liegt auf M")
	var b := Belegung.STANDARD.duplicate()
	lauf.pruefe(Belegung.setze(b, "karte", KEY_N).is_empty() and b.karte == KEY_N, "Sie lässt sich umbelegen")
	lauf.pruefe(InputMap.has_action("karte"), "Die Taste ist angemeldet")
	var alt := Belegung.STANDARD.duplicate()
	alt.erase("karte")
	lauf.pruefe(Belegung.repariere(alt).karte == KEY_M, "Alte Belegungen bekommen sie dazu")


func test_alter_stand_laedt() -> void:
	var daten := Spielstand.new().als_daten()
	daten.dauerhaft.erase("karte")
	daten.dauerhaft.erase("entdeckt")
	var s := Spielstand.aus_daten(JSON.parse_string(JSON.stringify(daten)))
	lauf.pruefe(s != null and s.dauerhaft.karte == {} and s.dauerhaft.entdeckt == [], "Ein Stand ohne Karte lädt mit leerer Karte")


func test_nur_besuchtes() -> void:
	var z := await _zone()
	var f := Spiel.fistus
	var riss := z.bau.riss
	lauf.pruefe(Karte.besucht(3) == [riss.raum_bei(z.start)], "Am Anfang kennt er nur den ersten Raum: %s" % [Karte.besucht(3)])
	await _oeffne(f)
	var b := f.karte._bild
	lauf.pruefe(b.sichtbare().size() < riss.raeume.size(), "Unbekanntes bleibt leer")
	lauf.pruefe(not b.offene_tueren().is_empty(), "Offene Türen bekommen ein Fragezeichen")
	for r in riss.raeume:
		var m: Vector2 = r.flaeche.get_center()
		await _stell(f, Vector3(m.x, r.hoehe + 0.05, m.y))
	for r in riss.raeume:
		lauf.pruefe(r.name in Karte.besucht(3), "%s steht nach dem Besuch auf der Karte" % r.name)
	lauf.pruefe(b.offene_tueren().is_empty(), "Danach ist kein Fragezeichen mehr übrig: %s" % [b.offene_tueren()])
	await Zonenlauf.weg(z, lauf)


## Die Zeichnung kommt aus den gebauten Wänden: Wo eine Tür ist, ist eine Lücke.
func test_stimmt_mit_dem_bau() -> void:
	var z := await _zone()
	var b := Kartenbild.new()
	b.stelle_ein(z.bau.riss)
	b.ich = z.start
	b.besucht = z.bau.riss.raeume.map(func(r: Dictionary) -> String: return r.name)
	for r in z.bau.riss.raeume:
		if r.decke <= 0.0:
			continue
		var stuecke := b._wandstuecke(r)
		lauf.pruefe(not stuecke.is_empty(), "%s hat Wände" % r.name)
		for s: Array in stuecke:
			var welt: Vector2 = ((s[0] + s[1]) / 2.0 - b._null) / b._mass
			var frage := PhysicsPointQueryParameters3D.new()
			frage.position = Vector3(welt.x, r.hoehe + 1.6, welt.y)
			frage.collision_mask = Kaempfer.EBENE_WELT
			lauf.pruefe(not z.get_world_3d().direct_space_state.intersect_point(frage, 1).is_empty(), "%s: Strich bei %s ist eine Wand" % [r.name, welt])
	for r in z.bau.riss.raeume:
		lauf.pruefe(Kartenbild.FELD.grow(1.0).encloses(b._flaeche(r.flaeche)), "%s passt auf den Deckel" % r.name)
		lauf.pruefe(not Texte.alle(r.name).is_empty(), "%s hat einen Namen" % r.name)
	b.free()
	await Zonenlauf.weg(z, lauf)


func test_ziel_und_standort() -> void:
	var z := await _zone()
	var f := Spiel.fistus
	await _oeffne(f)
	var b := f.karte._bild
	lauf.pruefe(b.ich.distance_to(f.global_position) < 0.5, "Der Standort stimmt")
	lauf.pruefe(b.blick.dot(f.vorn()) > 0.99, "Die Blickrichtung stimmt")
	var ziel := z.wegziel()
	lauf.pruefe(ziel.is_finite() == b.ziel.is_finite() and (not ziel.is_finite() or Vector2(ziel.x - b.ziel.x, ziel.z - b.ziel.z).length() < 1.0), "Das Ziel ist das der Zone")
	await Zonenlauf.weg(z, lauf)


func test_gehen_und_kampf() -> void:
	var z := await _zone()
	var f := Spiel.fistus
	await _oeffne(f)
	lauf.pruefe(f.karte.offen and f.karte.visible, "Er hält sie hoch")
	var ort := f.global_position
	Input.action_press("vor")
	await Arena.warte(lauf, 0.6)
	Input.action_release("vor")
	lauf.pruefe(f.karte.offen and f.global_position.distance_to(ort) > 0.5, "Damit kann er gehen")
	f.beginne("leicht", 0.3, 0.1, func() -> void: pass)
	await Arena.warte(lauf, 0.5)
	lauf.pruefe(not f.karte.offen and not f.karte.visible, "Zum Zuschlagen steckt er sie weg")
	await _oeffne(f)
	var r: Gegner = lauf.root.get_tree().get_nodes_in_group("figuren").filter(func(n: Node) -> bool: return n is Roadie)[0]
	r.global_position = f.global_position + f.vorn() * 2.0
	r.werde_wuetend()
	await Arena.warte(lauf, 0.5)
	lauf.pruefe(Spiel.kampf.laeuft() and not f.karte.offen, "Im Kampf steckt er sie weg")
	await _oeffne(f)
	lauf.pruefe(not f.karte.offen, "Und zieht sie dort nicht wieder heraus")
	await Zonenlauf.weg(z, lauf)


func test_entdeckungen() -> void:
	var z := await _zone()
	var f := Spiel.fistus
	var liste := z.bau.riss.entdeckungen
	lauf.pruefe(liste.size() >= 3, "Mindestens drei Entdeckungen")
	var gemeldet := []
	var ohr := func(n: String, zahl: int, alle: int) -> void: gemeldet.append([n, zahl, alle])
	Ereignisse.entdeckt.connect(ohr)
	await _stell(f, liste[0].ort)
	await _stell(f, liste[0].ort)
	lauf.pruefe(gemeldet == [[liste[0].name, 1, liste.size()]], "Der erste Fund meldet sich einmal: %s" % [gemeldet])
	Ereignisse.entdeckt.disconnect(ohr)
	for e in liste:
		lauf.pruefe(not Texte.alle(e.name).is_empty(), "%s hat einen Text" % e.name)
	await Zonenlauf.weg(z, lauf)


func test_krawatte_sagt_es() -> void:
	var z := await _zone()
	Spiel.stand.dauerhaft.hinweise.erase("karte")
	Spiel.stand.dauerhaft.pflichtbier = true
	var gehoert := []
	var ohr := func(t: String, _d: float) -> void: gehoert.append(t)
	Ereignisse.krawatte.connect(ohr)
	for r in z.bau.riss.raeume.slice(0, 3):
		Spiel.stand.merke(Karte.besucht(3), r.name)
	await Arena.warte(lauf, 9.0)
	Ereignisse.krawatte.disconnect(ohr)
	lauf.pruefe(Texte.text("hinweis.karte") in gehoert, "Nach drei Räumen erklärt die Krawatte die Karte: %s" % [gehoert])
	await Zonenlauf.weg(z, lauf)


## Solange er die Karte ansieht, hält die Krawatte still, danach sagt sie es doch noch
func test_krawatte_wartet() -> void:
	var z := await Zonenlauf.neu(lauf, 3)
	var gesagt := []
	var merke := func(text: String, _dauer: float) -> void: gesagt.append(text)
	Ereignisse.krawatte.connect(merke)
	Spiel.fistus.karte.schalte()
	z.krawatte._wartend.clear()
	z.krawatte._redet = 0.0
	z.krawatte.sage("Probe", 0, true)
	await Arena.warte(lauf, 1.0)
	lauf.pruefe(Spiel.fistus.karte.offen and not "Probe" in gesagt, "Sie wartet: %s" % [gesagt])
	Spiel.fistus.karte.schalte()
	await Arena.warte(lauf, 0.6)
	lauf.pruefe("Probe" in gesagt, "Danach sagt sie es: %s" % [gesagt])
	Ereignisse.krawatte.disconnect(merke)
	await Zonenlauf.weg(z, lauf)
