extends RefCounted
## Club: Ralle, Security, große Prügelei, Brösel und die Backstage-Tür

var lauf: SceneTree


func _treffer(schaden: float, art := "leicht") -> Treffer:
	return Treffer.neu(Spiel.fistus, art, schaden)


## L-ZONE-08: Brösel nimmt Fistus nicht ernst, danach kämpft er
func test_zu_brav() -> void:
	var z := await Zonenlauf.neu(lauf, 2)
	var f := Spiel.fistus
	var saetze := []
	var hoere := func(t: String, _d: float) -> void: saetze.append(t)
	Ereignisse.krawatte.connect(hoere)
	for weg: String in ["schlagen", "beleidigen", "benutzen", "pinkeln", "shake"]:
		saetze.clear()
		z._klaps_pause = 0.0
		f.boden_zeit = 0.0
		f._schub = Vector3.ZERO
		f.global_position = Vector3(11, 0.02, -8.4)
		await lauf.physics_frame
		var vorher := f.global_position
		match weg:
			"schlagen": z.broesel.nimm_treffer(_treffer(20.0))
			"beleidigen": z.broesel.beleidigt()
			"benutzen": z.broesel.benutze(f)
			"pinkeln": z.broesel.angepinkelt()
			"shake":
				z.shake.benutze(f)
				await Arena.warte(lauf, 0.6)
		await Arena.warte(lauf, 1.5)
		lauf.pruefe(z.broesel.leben == z.broesel.leben_max and not z.broesel.kampf_laeuft and Spiel.koerper.leben == 100.0, "%s: kein Schaden, kein Kampf" % weg)
		lauf.pruefe(f.global_position.distance_to(vorher) > 9.0, "%s: Fistus fliegt %.1f m" % [weg, f.global_position.distance_to(vorher)])
		lauf.pruefe(saetze.any(func(t: String) -> bool: return t in Texte.alle("krawatte.brav")), "%s: die Krawatte hetzt: %s" % [weg, saetze])
		await Arena.warte(lauf, 3.0)
	lauf.pruefe(not z.shake.visible and Spiel.stand.merker.shake_weg, "Der Shake bleibt weg")
	z._klaps_pause = 0.0
	f.global_position = Vector3(5, 0.02, -8.4)
	z.broesel.beleidigt()
	await Arena.warte(lauf, 0.3)
	lauf.pruefe(f.boden_zeit == 0.0, "Von weiter weg lacht er nur")
	Spiel.stand.merker["pruegelei_gewonnen"] = true
	z.broesel.beleidigt()
	lauf.pruefe(z.broesel.kampf_laeuft and z.gegner_name() == "broesel", "Nach der Prügelei beginnt der Kampf")
	Ereignisse.krawatte.disconnect(hoere)
	await Zonenlauf.weg(z, lauf)


## L-ZONE-02: Die Tür bleibt zu, bis Brösel liegt. Dazu seine Phasen.
func test_broesel() -> void:
	var z := await Zonenlauf.neu(lauf, 2, func() -> void: Spiel.stand.merker["pruegelei_gewonnen"] = true)
	var f := Spiel.fistus
	var b: Broesel = z.broesel
	lauf.pruefe(z.backstage.verschlossen and z.backstage.hinweis(f) == "", "Die Tür ist zu")
	z.backstage.benutze(f)
	lauf.pruefe(not z.backstage.offen, "E hilft nicht")
	z.starte_boss("broesel", 1)
	f.global_position = Vector3(3, 0.02, 8)
	b.nimm_treffer(_treffer(9999.0))
	lauf.pruefe(b.leben == 800.0 and b.phase == 2 and not b.nimm_treffer(_treffer(50.0)), "An der Kerbe ist Schluss, 1 s unverwundbar")
	for i in 900:
		if b.schnell:
			break
		await lauf.physics_frame
	lauf.pruefe(b.schnell and not b.shake_da and absf(b.kampftempo() - 3.9) < 0.01 and not z.shake.visible, "Mit Shake läuft er %.1f m/s" % b.kampftempo())
	b._abbrechen()
	b.nimm_treffer(_treffer(9999.0))
	lauf.pruefe(b.phase == 3 and b.leben == 400.0 and z.backstage.verschlossen, "Phase 3, die Tür ist noch zu")
	await Arena.warte(lauf, 1.1)
	b.nimm_treffer(_treffer(9999.0))
	lauf.pruefe(b.liegt and not b.tot and not z.backstage.verschlossen, "K. o., jetzt geht sie auf")
	z.backstage.benutze(f)
	lauf.pruefe(z.backstage.offen, "E öffnet")
	await Zonenlauf.weg(z, lauf)


## Griff hält und wirft, Rammen wirft um, Umsichschlagen trifft ringsum
func test_broesel_angriffe() -> void:
	var z := await Zonenlauf.neu(lauf, 2)
	z.starte_boss("broesel", 1)
	var f := Spiel.fistus
	var b: Broesel = z.broesel
	b.pause = 99.0
	b._griff_in = 99.0
	b.global_position = Vector3(8, 0, 6)
	f.global_position = Vector3(8, 0.02, 7.5)
	b.schaue_zu(f.global_position)
	b.beginne("broesel_griff")
	await Arena.warte(lauf, 0.8)
	lauf.pruefe(f.gehalten, "Er hält Fistus fest")
	await Arena.warte(lauf, 0.7)
	lauf.pruefe(not f.gehalten and f.boden_zeit > 0.0 and absf(Spiel.koerper.leben - (100.0 - 18.0 * Werte.zahl("fistus", "leben.erlitten"))) < 0.1, "Danach fliegt er mit 18 Schaden: %.0f" % Spiel.koerper.leben)
	Spiel.koerper.leben = 100.0
	f.boden_zeit = 0.0
	f.schutz_zeit = 0.0
	f._schub = Vector3.ZERO
	b.global_position = Vector3(2, 0, 7)
	f.global_position = Vector3(6, 0.02, 7)
	b.beginne_sturm("broesel_ramme")
	await Arena.warte(lauf, 0.6)
	lauf.pruefe(absf(Spiel.koerper.leben - (100.0 - 20.0 * Werte.zahl("fistus", "leben.erlitten"))) < 0.1 and f.boden_zeit > 0.0, "Rammen: 20 Schaden, er liegt: %.0f" % Spiel.koerper.leben)
	await Zonenlauf.weg(z, lauf)


## Beide Fassungen der großen Prügelei, Messer-Szene, Speichern (L-ALLG-04)
func test_pruegelei_duo() -> void:
	var z := await Zonenlauf.neu(lauf, 2)
	z.beginne_pruegelei()
	lauf.pruefe(z.gegner_name() == "pruegelei" and Spiel.stand.dauerhaft.pruegelei_ausgeloest, "Sie läuft")
	await Arena.warte(lauf, 1.2)
	var h: Huckepack = z.pruegelei.huckepack
	lauf.pruefe(z.pruegelei.variante == "duo" and h != null and h.kampf_laeuft, "Das Duo kommt huckepack")
	h.nimm_treffer(_treffer(320.0))
	await Arena.warte(lauf, 0.1)
	lauf.pruefe(Spiel.szene is Messerszene, "Bei der Hälfte kommt die Messer-Szene")
	if Spiel.szene:
		Spiel.szene.ende()
	await Arena.warte(lauf, 0.1)
	lauf.pruefe(Spiel.stand.dauerhaft.messer and Spiel.fistus.schutz_zeit > 1.0, "Blondie ist da")
	Spiel.stand.punkte = 4321
	h.nimm_treffer(_treffer(9999.0))
	lauf.pruefe(h.liegt and Spiel.stand.merker.pruegelei_gewonnen and not z.pruegelei.laeuft, "Gewonnen")
	var gelesen: Variant = Speicher.lies_json(Spiel.ordner + "spielstand.json")
	lauf.pruefe(gelesen is Dictionary and int(gelesen.zone) == 2 and int(gelesen.punkte) >= 4321 and gelesen.merker.pruegelei_gewonnen and gelesen.has("statistik"), "Gleich gespeichert")
	await Zonenlauf.weg(z, lauf)


func test_pruegelei_security() -> void:
	var z := await Zonenlauf.neu(lauf, 2, func() -> void: Spiel.stand.merker["tuersteher_besiegt"] = true)
	z.beginne_pruegelei()
	await Arena.warte(lauf, 1.2)
	var zahl := []
	for w in 3:
		if w == 2:
			await Arena.warte(lauf, 0.1)
			lauf.pruefe(Spiel.szene is Messerszene, "Vor der dritten Welle kommt die Messer-Szene")
			if Spiel.szene:
				Spiel.szene.ende()
			await Arena.warte(lauf, 0.1)
		var g: Array = z.pruegelei._gegner.duplicate()
		zahl.append(g.size())
		lauf.pruefe(g.all(func(s: Security) -> bool: return s.mit_stock == (w == 2)), "Schlagstöcke nur in Welle 3")
		for s: Security in g:
			s.nimm_treffer(_treffer(999.0))
		if w < 2:
			await Arena.warte(lauf, 2.1)
	lauf.pruefe(zahl == [3, 3, 4] and Spiel.stand.merker.pruegelei_gewonnen, "Wellen: %s" % [zahl])
	await Zonenlauf.weg(z, lauf)


## Auslöser: Stufe 3, fünf Arten, Tanzfläche. Nach einer Niederlage reicht die Tanzfläche.
func test_ausloeser() -> void:
	var z := await Zonenlauf.neu(lauf, 2)
	Spiel.fistus.global_position = z.TANZMITTE
	Spiel.stand.dauerhaft.wahnsinn = 60.0
	Spiel.stand.dauerhaft.club_arten = ["klauen", "reissen", "beleidigen", "ko"]
	await Arena.warte(lauf, 0.1)
	lauf.pruefe(not z.pruegelei.laeuft and Spiel.fistus.in_menge, "Vier Arten reichen nicht, in der Menge ist er langsamer")
	Spiel.stand.dauerhaft.club_arten.append("pinkeln")
	Spiel.fistus.global_position = Vector3(10, 0.02, 9)
	await Arena.warte(lauf, 0.1)
	lauf.pruefe(not z.pruegelei.laeuft, "Neben der Tanzfläche passiert nichts")
	Spiel.fistus.global_position = z.TANZMITTE
	await Arena.warte(lauf, 0.1)
	lauf.pruefe(z.pruegelei.laeuft, "Jetzt geht es los")
	await Zonenlauf.weg(z, lauf)
	z = await Zonenlauf.neu(lauf, 2, func() -> void: Spiel.stand.dauerhaft.pruegelei_ausgeloest = true)
	Spiel.fistus.global_position = z.TANZMITTE
	await Arena.warte(lauf, 0.1)
	lauf.pruefe(z.pruegelei.laeuft, "Nach einer Niederlage sofort")
	await Zonenlauf.weg(z, lauf)


## Huckepack: Ausweichen kurz vor dem Aufprall schickt sie gegen die Wand
func test_huckepack_trick() -> void:
	var z := await Zonenlauf.neu(lauf, 2)
	z.beginne_pruegelei()
	await Arena.warte(lauf, 1.2)
	var h: Huckepack = z.pruegelei.huckepack
	var f := Spiel.fistus
	h._becher_in = 99.0
	h.pause = 99.0
	h.global_position = Vector3(8, 0, 9)
	f.global_position = Vector3(12.0, 0.02, 9)
	h.beginne_sturm("huckepack_sturm")
	while h.abstand(f) > 2.3:
		await lauf.physics_frame
	await Arena.tippe(lauf, "ausweichen")
	lauf.pruefe(h.blind_lauf > 0.0, "Jannik sieht nichts mehr")
	await Arena.warte(lauf, 1.0)
	lauf.pruefe(h.leben == h.leben_max - 60.0 and h.ist_offen(), "Aufprall: 60 Leben weg, offen: %.0f" % h.leben)
	lauf.pruefe(Spiel.koerper.leben == 100.0, "Fistus bleibt heil")
	await Zonenlauf.weg(z, lauf)


## Ralle merkt nur etwas, wenn er hinsieht
func test_ralle() -> void:
	var z := await Zonenlauf.neu(lauf, 2)
	var r: Ralle = z.ralle
	r.umgedreht = true
	r._wechsel = 99.0
	z._an_der_theke()
	lauf.pruefe(not r.wuetend, "Umgedreht merkt er nichts")
	r.umgedreht = false
	z._an_der_theke()
	var gehetzt: Array = lauf.get_nodes_in_group("figuren").filter(func(k: Kaempfer) -> bool: return k is Gast and k != r and k.wuetend)
	lauf.pruefe(r.wuetend and gehetzt.size() == 3, "Sonst hetzt er drei Gäste: %d" % gehetzt.size())
	await Zonenlauf.weg(z, lauf)


## Wer Security schlägt, hat vier gegen sich
func test_security() -> void:
	var z := await Zonenlauf.neu(lauf, 2)
	lauf.pruefe(z.wachen.size() == 2, "Zwei stehen da")
	z.wachen[0].nimm_treffer(_treffer(5.0))
	await Arena.warte(lauf, 0.1)
	var sauer: Array = z.wachen.filter(func(s: Security) -> bool: return s.wuetend)
	lauf.pruefe(sauer.size() == 2 and not sauer.any(func(s: Security) -> bool: return s.mit_stock), "Ein Schlag bringt 60 Ärger, beide wollen ihn hinauswerfen: %d" % sauer.size())
	await Zonenlauf.weg(z, lauf)


## Figuren mit Namen: Beute und Leben
func test_namen() -> void:
	var z := await Zonenlauf.neu(lauf, 2)
	lauf.pruefe(z.zaehle_gaeste() == z.sollzahl, "15 Gäste: %d" % z.zaehle_gaeste())
	z.runa.nimm_treffer(_treffer(999.0))
	z.konstantin.nimm_treffer(_treffer(5.0))
	await Arena.warte(lauf, 0.1)
	var arten: Array = lauf.get_nodes_in_group("benutzbar").filter(func(n: Node) -> bool: return n is LoseSache).map(func(n: LoseSache) -> String: return n.sache.art)
	lauf.pruefe("einmachglas" in arten and "gin" in arten and "tuetchen" in arten, "Greta lässt das Einmachglas da, Leopold Gin und Tütchen: %s" % [arten])
	z.vivi.nimm_treffer(Treffer.neu(Spiel.fistus, "messer", 999.0))
	lauf.pruefe(z.vivi.liegt and not z.vivi.tot, "Vivi geht nur K. o.")
	await Zonenlauf.weg(z, lauf)


## Die Aufgabe zeigt den Weg bis zur Tür, und eine Niederlage setzt die Schandtaten nicht zurück.
func test_aufgabe() -> void:
	var z := await Zonenlauf.neu(lauf, 2)
	var d := Spiel.stand.dauerhaft
	d.wahnsinn = 27.5
	d.club_arten = ["klauen", "ko"]
	lauf.pruefe(z.aufgabe() == Texte.text("aufgabe.krawall") % [2, 5, 50], z.aufgabe())
	var geladen := Spielstand.aus_daten(JSON.parse_string(JSON.stringify(Spiel.stand.als_daten())))
	lauf.pruefe(geladen != null and geladen.dauerhaft.club_arten == ["klauen", "ko"], "Die Schandtaten im Club bleiben dauerhaft")
	d.wahnsinn = 55.0
	d.club_arten = ["klauen", "ko", "reissen", "pinkeln", "beleidigen"]
	lauf.pruefe(z.aufgabe() == Texte.text("aufgabe.tanzflaeche"), z.aufgabe())
	z.beginne_pruegelei()
	lauf.pruefe(z.aufgabe() == Texte.text("aufgabe.pruegelei"), z.aufgabe())
	z.pruegelei._gewinne()
	lauf.pruefe(z.aufgabe() == Texte.text("aufgabe.albrecht"), z.aufgabe())
	z.starte_boss("broesel", 3)
	await Arena.warte(lauf, 1.1)
	z.broesel.nimm_treffer(_treffer(9999.0))
	lauf.pruefe(z.broesel.liegt and z.aufgabe() == Texte.text("aufgabe.backstage"), z.aufgabe())
	await Zonenlauf.weg(z, lauf)


func _hoechster(n: Node3D) -> float:
	var h := 0.0
	for m: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false):
		var k := m.global_transform * m.get_aabb()
		h = maxf(h, k.end.y - n.global_position.y)
	return h


## Die Kamera folgt erst im nächsten Bild
func _schaue(ort: Vector3) -> void:
	Spiel.fistus.schaue_an(ort)
	await Arena.warte(lauf, 0.05)
	Spiel.fistus.haende._suche_ziel()


## Hohe Sachen lassen sich von unten bis oben anvisieren, auch wenn Kleinkram danebenliegt.
func test_hohe_sachen() -> void:
	var z := await Zonenlauf.neu(lauf, 2)
	var f := Spiel.fistus
	for p: Array in [["bong", z.bong, 0, 12], ["zapfhahn", z.zapfhahn, 1, 6], ["shake", z.shake, 0, 12]]:
		var n: Benutzbar = p[1]
		var hoch := _hoechster(n)
		lauf.pruefe(absf(n.ragt - hoch) < 0.12, "%s ragt %.2f m auf, eingetragen %.2f" % [p[0], hoch, n.ragt])
		var daneben := []
		for w: int in range(p[2], p[3]):
			for h: float in [0.1, 0.5, 0.9]:
				f.boden_zeit = 0.0
				f.global_position = Vector3(n.global_position.x + sin(w * TAU / 12.0) * 1.4, 0.02, n.global_position.z + cos(w * TAU / 12.0) * 1.4)
				# Erst aus Möbeln herausrücken, dann zielen
				await Arena.warte(lauf, 0.05)
				await _schaue(n.global_position + Vector3.UP * hoch * h)
				if f.haende.ziel != n:
					daneben.append([w * 30, h])
		lauf.pruefe(daneben.is_empty(), "%s: aus jeder Richtung zu greifen, daneben: %s" % [p[0], daneben])
	f.global_position = Vector3(10.4, 0.02, 9.0)
	var tuetchen := false
	for n: Node3D in lauf.get_nodes_in_group("benutzbar"):
		if n != z.bong and not n is Kaempfer and n.global_position.distance_to(z.bong.global_position) < 1.2:
			await _schaue(n.griffpunkt())
			tuetchen = tuetchen or f.haende.ziel == n
	lauf.pruefe(tuetchen, "Der Kleinkram daneben geht weiter")
	await _schaue(z.bong.griffpunkt())
	var pegel := Spiel.koerper.pegel
	f.haende.ziel.benutze(f)
	await Arena.warte(lauf, 2.8)
	lauf.pruefe(Spiel.koerper.pegel > pegel and not z.bong.aktiv, "Die Bong wirkt: %.0f auf %.0f" % [pegel, Spiel.koerper.pegel])
	await Zonenlauf.weg(z, lauf)
