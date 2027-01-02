extends RefCounted
## Freies Spiel nach dem Ende: Türen, Speichern am Ort, Niederlage, Weitermachen

var lauf: SceneTree


func _stand(fest := "danach") -> void:
	Spiel._setze_stand(Spielstand.aus_daten(Speicher.lies_json("res://tests/stand_ende.json")))
	Spiel.stand.merker.fest = fest
	Spiel.koerper.neustart()


func test_alter_stand_ladbar() -> void:
	var s := Spielstand.aus_daten(Speicher.lies_json("res://tests/stand_ende.json"))
	lauf.pruefe(s != null and s.merker.fest == "" and s.merker.frei is Dictionary, "Ein Stand aus 0.2.10 lädt und bekommt die neuen Merker")


func test_tueren() -> void:
	for von: int in FreiesSpiel.TUEREN:
		for t: Dictionary in FreiesSpiel.TUEREN[von]:
			lauf.pruefe(FreiesSpiel.ANKUNFT[t.nach].has(t.tuer), "Tür von %d nach %d hat einen Ankunftspunkt „%s“" % [von, t.nach, t.tuer])
	for n: int in FreiesSpiel.TUEREN:
		for tuer: String in FreiesSpiel.ANKUNFT[n]:
			if tuer == "aufwachen":
				continue
			var z: Zone = await Zonenlauf.neu(lauf, n, func() -> void:
				_stand()
				Spiel.stand.zone = n
				Spiel.stand.merker.tuer = tuer)
			await Arena.warte(lauf, 0.6)
			var f := Spiel.fistus
			lauf.pruefe(z.freies_spiel != null, "Zone %d, %s: freies Spiel läuft" % [n, tuer])
			lauf.pruefe(Kaempfer.weit(f.global_position, FreiesSpiel.ankunft(z, tuer)[0]) < 0.5 and f.is_on_floor(), "Zone %d, %s: Er kommt an der Tür an und steht, bei %s" % [n, tuer, f.global_position])
			lauf.pruefe(z.marke() == Vector3.INF and not z.zettel().is_empty(), "Zone %d: keine Marke, aber ein Vorschlag" % n)
			await Zonenlauf.weg(z, lauf)


## Alle sechs Wege: [von, nach, Eingang dort]. Zur Bühne geht es aus dem Backstage durch den Streifenvorhang.
const WEGE := [[4, 1, "club"], [1, 4, "vorplatz"], [4, 3, "club"], [3, 4, "backstage"], [4, 3, "buehne"], [3, 4, "buehne"]]


## Zu Fuß durch jede Tür in beide Richtungen, mit echtem Laden. Danach steht er in der richtigen Zone am richtigen Eingang.
func test_durch_alle_tueren() -> void:
	var soll := {}
	for von: int in FreiesSpiel.TUEREN:
		for t: Dictionary in FreiesSpiel.TUEREN[von]:
			soll["%d-%d-%s" % [von, t.nach, t.tuer]] = true
	soll["3-4-buehne"] = true
	lauf.pruefe(soll.size() == WEGE.size() and WEGE.all(func(w: Array) -> bool: return soll.has("%d-%d-%s" % w)), "Keine Tür fehlt: %s" % [soll.keys()])
	var z: Zone = await _zone(4, "vorplatz")
	# Erst als laufende Szene tauscht das Spiel sie beim Wechsel aus
	lauf.current_scene = z
	for w: Array in WEGE:
		var hier: bool = Spiel.zone.nummer == w[0]
		lauf.pruefe(hier, "Vor der Tür ist er in Zone %d" % w[0])
		if not hier:
			break
		await _lauf_durch(w)
		var da: Zone = Spiel.zone
		var f := Spiel.fistus
		var drueben: bool = da != null and da.nummer == w[1] and f != null
		lauf.pruefe(drueben, "Von %d nach %d: Er ist drüben" % [w[0], w[1]])
		if not drueben:
			break
		var a := FreiesSpiel.ankunft(da, w[2])
		lauf.pruefe(Spiel.stand.zone == w[1] and Spiel.stand.merker.tuer == w[2] and da.freies_spiel != null, "Von %d nach %d: Stand in Zone %d, Tür „%s“" % [w[0], w[1], Spiel.stand.zone, Spiel.stand.merker.tuer])
		lauf.pruefe(Kaempfer.weit(f.global_position, a[0]) < 0.5, "Von %d nach %d, %s: Er steht am Eingang, %.2f m daneben" % [w[0], w[1], w[2], Kaempfer.weit(f.global_position, a[0])])
		lauf.pruefe(absf(angle_difference(f.rotation.y, deg_to_rad(a[1]))) < 0.1, "Von %d nach %d, %s: Er schaut in den Raum" % w)
		await Arena.warte(lauf, 1.0)
		lauf.pruefe(Spiel.zone == da and not Spiel.laedt and f.is_on_floor(), "Von %d nach %d, %s: Er steht und bleibt da" % w)
	lauf.current_scene = null
	await Zonenlauf.weg(Spiel.zone, lauf)


## Stellt ihn zwei Schritte vor die Tür und hält „vor" gedrückt, bis das Spiel lädt und wieder läuft
func _lauf_durch(w: Array) -> void:
	var z: Zone = Spiel.zone
	var f := Spiel.fistus
	var hin := Vector3(1, 0, 0)
	var start: Vector3
	var tuer: Array = FreiesSpiel.TUEREN[w[0]].filter(func(t: Dictionary) -> bool: return t.nach == w[1] and t.tuer == w[2])
	if tuer.is_empty():
		start = z.treppe.griffpunkt() - hin * 1.6
		start.y = 0.05
	else:
		hin = tuer[0].hin
		var flaeche: Rect2 = tuer[0].flaeche
		var mitte := Vector3(flaeche.get_center().x, 0, flaeche.get_center().y)
		start = mitte - hin * (absf(hin.dot(Vector3(flaeche.size.x, 0, flaeche.size.y))) / 2.0 + 1.2)
		start.y = (BuehnenPlan.BODEN if tuer[0].hoehe.x > 0.0 else 0.0) + 0.05
	f.global_position = start
	f.velocity = Vector3.ZERO
	f.schutz_zeit = 30.0
	await Arena.warte(lauf, 0.3)
	lauf.pruefe(Spiel.zone == z and not Spiel.laedt, "Vor der Tür von %d nach %d passiert noch nichts" % [w[0], w[1]])
	f.schaue_an(f.augen() + hin)
	if tuer.is_empty():
		await Arena.warte(lauf, 0.2)
		await Arena.tippe(lauf, "benutzen")
	else:
		Input.action_press("vor")
	for i in 60 * 8:
		if Spiel.laedt:
			break
		await lauf.physics_frame
	Input.action_release("vor")
	lauf.pruefe(Spiel.laedt, "Von %d nach %d, %s: Die Tür lässt ihn durch" % w)
	while Spiel.laedt or not Spiel.laeuft():
		if not Spiel.laedt and Spiel.zone == z:
			return
		await lauf.process_frame


func _zone(n: int, tuer: String, fest := "danach") -> Zone:
	return await Zonenlauf.neu(lauf, n, func() -> void:
		_stand(fest)
		Spiel.stand.zone = n
		Spiel.stand.merker.tuer = tuer)


## Nach Udos Ende hängt sein Schild nirgends mehr, an der Wand steht „Fistus  fest"
func _pruefe_buehne(z: Zone) -> void:
	lauf.pruefe(z.raum.ingo_schild.lage == Neonschild.Lage.KAPUTT, "Udos Schild liegt in Trümmern")
	lauf.pruefe(z.find_children("*", "", true, false).filter(func(n: Node) -> bool: return n is Schmierschrift).size() == 1, "An der Wand steht Fistus' Schrift, genau einmal")


func test_club_ist_voll() -> void:
	var z: Zone = await _zone(4, "vorplatz")
	Spiel.koerper.steht_still = false
	await Arena.warte(lauf, 8.0)
	lauf.pruefe(z.frei.fertig, "Nach acht Sekunden sind alle Gäste im Club")
	for wer: String in Feiernder.WER:
		lauf.pruefe(z.frei.feiernde.has(wer) and is_instance_valid(z.frei.feiernde[wer]), "%s feiert mit" % wer)
	var gaeste := lauf.get_nodes_in_group("figuren").filter(func(k: Node) -> bool: return k is Gast)
	lauf.pruefe(gaeste.size() >= 40, "Im Club sind mindestens 40 echte Gäste, es sind %d" % gaeste.size())
	lauf.pruefe(z.gegner_name().is_empty() and z.wachen.size() > 0, "Kein Boss läuft, Security ist da: %d" % z.wachen.size())
	var faellt := gaeste.filter(func(k: Kaempfer) -> bool: return k.global_position.y < -2.5 or not k.global_position.is_finite())
	lauf.pruefe(faellt.is_empty(), "Niemand fällt durch den Boden")
	_pruefe_buehne(z)
	await Zonenlauf.weg(z, lauf)


func test_niederlage_ist_nur_eine_pause() -> void:
	var z: Zone = await _zone(4, "party")
	Spiel.koerper.steht_still = false
	var punkte: int = Spiel.stand.punkte
	Spiel.koerper.nimm_schaden(5000.0)
	await Arena.warte(lauf, 0.3)
	lauf.pruefe(Spiel.szene == null and Spiel.fistus.boden_zeit > 0.0, "Er liegt nur, keine Niederlagenszene")
	await Arena.warte(lauf, 4.5)
	lauf.pruefe(Spiel.fistus.kann_steuern() and Spiel.koerper.leben >= 50.0, "Danach steht er wieder, Leben %.0f" % Spiel.koerper.leben)
	lauf.pruefe(Spiel.stand.punkte >= punkte and Spiel.zone == z, "Nichts ist verloren, dieselbe Zone")
	await Zonenlauf.weg(z, lauf)


func test_party_geht_ins_freie_spiel_ueber() -> void:
	var z: Zone = await _zone(4, "", "party")
	await lauf.process_frame
	await Arena.warte(lauf, 0.5)
	lauf.pruefe(Spiel.szene is Pultsprung, "Vor der Party steht der Sprung vom Pult")
	if Spiel.szene:
		Spiel.szene.ende()
	await Arena.warte(lauf, 0.5)
	lauf.pruefe(z.party != null and Spiel.koerper.steht_still and Spiel.wertung.ruht and not Spiel.fistus.ich.active, "Die Party läuft, er ist unverwundbar und von außen zu sehen")
	var f := Spiel.fistus
	var hut := func() -> bool: return f.figur.skelett.get_children().any(func(k: Node) -> bool: return k.get_meta("teil", "") == "partyhut")
	lauf.pruefe(hut.call(), "Beim Tanzen trägt er den Partyhut")
	z.party.ueberspringe()
	await Arena.warte(lauf, Party.FAHRT + 0.5)
	lauf.pruefe(not hut.call(), "Im freien Spiel ist der Hut weg")
	_pruefe_buehne(z)
	lauf.pruefe(z.party == null and z.freies_spiel != null and Spiel.stand.merker.fest == "frei", "Danach beginnt das freie Spiel")
	lauf.pruefe(not Spiel.koerper.steht_still and not Spiel.wertung.ruht and f.schutz_zeit < 3.0 and f.ausweich_pause <= 0.0 and not f.gehalten and not f.umleitung.is_valid(), "Alles von der Party ist zurückgesetzt")
	lauf.pruefe(f.ich.active and f.kamera.current and z.krawatte.is_physics_processing() and not z.anzeige.hilfen.nur_noetig and z.anzeige._punkte.visible, "Ich-Sicht, Krawatte und Anzeige sind wieder da")
	await Arena.warte(lauf, 6.0)
	lauf.pruefe(z.frei.fertig and z.frei.feiernde.has("raucher"), "Aus der Kulisse sind echte Gäste geworden, Harry eingeschlossen")
	lauf.pruefe(not is_instance_valid(z.fest), "Die Kulissenfiguren sind weg")
	z.freies_spiel.kappe.da = false
	Spiel.stand.merker.frei.zeit = 89.5
	await Arena.warte(lauf, 1.5)
	lauf.pruefe(z.freies_spiel.kappe.da and z.freies_spiel.kappe.visible, "Nach 90 s steht Weitermachen da")
	await Zonenlauf.weg(z, lauf)


func test_abbruch_der_party() -> void:
	var z: Zone = await _zone(4, "", "party")
	await Arena.warte(lauf, 0.3)
	if Spiel.szene:
		Spiel.szene.ende()
	await Arena.warte(lauf, 0.5)
	lauf.pruefe(z.party != null, "Die Party läuft")
	await Zonenlauf.weg(z, lauf)
	lauf.pruefe(not Spiel.koerper.steht_still, "Wer mitten in der Party geht, ist danach nicht mehr unverwundbar")


func test_ganzes_ende() -> void:
	var z: Zone = await _zone(4, "party", "frei")
	Spiel.koerper.steht_still = false
	await Arena.warte(lauf, 0.5)
	Spiel.stand.punkte = 61240
	Ende.mach_weiter(z)
	await Arena.warte(lauf, 0.2)
	lauf.pruefe(Spiel.szene is Schlussgag and Spiel.stand.merker.fest == "abspann", "Weitermachen beginnt den Schlussgag und speichert vorher")
	Spiel.szene.ende()
	await Arena.warte(lauf, 0.3)
	Spiel.stand.punkte += 5000
	lauf.pruefe(Spiel.szene is Endabrechnung and Spiel.szene._punkte == 61240, "Danach die Abrechnung mit den eingefrorenen Punkten")
	var laenge := Endabrechnung.JE_FOTO * 8 + 0.0
	for d: float in Endabrechnung.DAUER.values():
		laenge += d
	lauf.pruefe(absf(laenge - 60.0) < 6.0 and Endabrechnung.DAUER[Endabrechnung.Teil.ABSPANN] <= 12.0, "Zusammen rund 60 s, es sind %.0f, der Namenteil höchstens 12 s" % laenge)
	await Zonenlauf.weg(z, lauf)


func test_aufwachen() -> void:
	var z: Zone = await _zone(4, "aufwachen")
	Spiel.stand.verletzt.append("raucher")
	await Arena.warte(lauf, 0.3)
	lauf.pruefe(Spiel.szene is Aufwachen, "Nach dem Abspann wacht er auf")
	await Arena.warte(lauf, 4.0)
	lauf.pruefe(z.frei.feiernde.has("raucher") and z.frei.feiernde.has("banane"), "Harry und der Bananenmann sitzen da")
	await Arena.warte(lauf, 11.5)
	var f := Spiel.fistus
	lauf.pruefe(Spiel.szene == null and f.kamera.current and f.figur.visible and f.kann_steuern(), "Danach geht es ohne Schnitt frei weiter")
	lauf.pruefe(Kaempfer.weit(f.global_position, Vector3(10.78, 0, 8.4)) < 1.0, "Er steht in der Chill-Ecke, bei %s" % f.global_position)
	await Zonenlauf.weg(z, lauf)
