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
	lauf.pruefe(b.leben == 720.0 and b.leben_max == 1080.0 and b.phase == 2 and not b.nimm_treffer(_treffer(50.0)), "An der Kerbe ist Schluss, 1 s unverwundbar")
	for i in 900:
		if b.schnell:
			break
		await lauf.physics_frame
	lauf.pruefe(b.schnell and not b.shake_da and absf(b.kampftempo() - 3.9) < 0.01 and not z.shake.visible, "Mit Shake läuft er %.1f m/s" % b.kampftempo())
	b._abbrechen()
	b.nimm_treffer(_treffer(9999.0))
	lauf.pruefe(b.phase == 3 and b.leben == 360.0 and z.backstage.verschlossen, "Phase 3, die Tür ist noch zu")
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
	lauf.pruefe(not f.gehalten and f.boden_zeit > 0.0 and absf(Spiel.koerper.leben - (100.0 - 16.2 * Werte.zahl("fistus", "leben.erlitten"))) < 0.1, "Danach fliegt er mit 16,2 Schaden: %.0f" % Spiel.koerper.leben)
	Spiel.koerper.leben = 100.0
	f.boden_zeit = 0.0
	f.schutz_zeit = 0.0
	f._schub = Vector3.ZERO
	b.global_position = Vector3(2, 0, 7)
	f.global_position = Vector3(6, 0.02, 7)
	b.beginne_sturm("broesel_ramme")
	await Arena.warte(lauf, 0.6)
	lauf.pruefe(absf(Spiel.koerper.leben - (100.0 - 18.0 * Werte.zahl("fistus", "leben.erlitten"))) < 0.1 and f.boden_zeit > 0.0, "Rammen: 18 Schaden, er liegt: %.0f" % Spiel.koerper.leben)
	await Zonenlauf.weg(z, lauf)


## Beide Fassungen der großen Prügelei, Messer-Szene, Speichern (L-ALLG-04)
func test_pruegelei_duo() -> void:
	var z := await Zonenlauf.neu(lauf, 2)
	z.beginne_pruegelei()
	lauf.pruefe(z.gegner_name() == "pruegelei" and Spiel.stand.dauerhaft.pruegelei_ausgeloest, "Sie läuft")
	await Zonenlauf.einmarsch_vorbei(lauf)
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


## L-CLUB-14: 3, 3 und 4, Schlagstöcke nur in der letzten Welle, davor die Messer-Szene (L-MESSER-05)
func test_pruegelei_security() -> void:
	var z := await Zonenlauf.neu(lauf, 2, func() -> void: Spiel.stand.merker["tuersteher_besiegt"] = true)
	z.beginne_pruegelei()
	await Zonenlauf.einmarsch_vorbei(lauf)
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


## L-CLUB-06, Auslöser: Stufe 3, fünf Arten, Tanzfläche. Nach einer Niederlage reicht die Tanzfläche.
func test_ausloeser() -> void:
	var z := await Zonenlauf.neu(lauf, 2)
	Spiel.fistus.global_position = z.TANZMITTE
	Spiel.stand.dauerhaft.wahnsinn = 60.0
	Spiel.stand.dauerhaft.club_arten = ["klauen", "reissen", "beleidigen", "ko"]
	await Arena.warte(lauf, 0.1)
	lauf.pruefe(not z.pruegelei.laeuft and Spiel.fistus.in_menge, "Vier Arten reichen nicht, in der Menge ist er langsamer")
	Spiel.stand.dauerhaft.club_arten.append("pinkeln")
	Spiel.stand.dauerhaft.wahnsinn = 54.0
	await Arena.warte(lauf, 0.1)
	lauf.pruefe(not z.pruegelei.laeuft, "Unter Stufe 3 auch nicht")
	Spiel.fistus.global_position = Vector3(10, 0.02, 9)
	Spiel.stand.dauerhaft.wahnsinn = 60.0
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
	await Zonenlauf.einmarsch_vorbei(lauf)
	var h: Huckepack = z.pruegelei.huckepack
	var f := Spiel.fistus
	h._becher_in = 99.0
	h.pause = 99.0
	h.global_position = Vector3(8, 0, 10.6)
	f.global_position = Vector3(12.0, 0.02, 10.6)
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
	lauf.pruefe(z.zaehle_gaeste() == z.sollzahl and z.sollzahl == 25, "25 Gäste: %d" % z.zaehle_gaeste())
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
	var ideen: Array = z.vorschlaege()
	lauf.pruefe(ideen.size() >= 4 and ideen.all(func(v: Dictionary) -> bool: return not v.art in d.club_arten and Schandtaten.ist_art(v.art)), "Vorgeschlagen wird nur, was hier noch fehlt")
	lauf.pruefe(z.aufgabe() == Texte.text("aufgabe.krawall") % [2, 5, 50] + "\n" + Texte.text("aufgabe.krawall_idee") % Texte.text("aufgabe.tat_" + ideen[0].art), z.aufgabe())
	# Höchstens zwei kurze Zeilen unter der Überschrift, mit jedem Vorschlag
	for v: Dictionary in ideen:
		var zeilen := (Texte.text("aufgabe.krawall") % [2, 5, 50] + "\n" + Texte.text("aufgabe.krawall_idee") % Texte.text("aufgabe.tat_" + v.art)).get_slice("! ", 1).split("\n")
		lauf.pruefe(zeilen.size() == 2 and Array(zeilen).all(func(s: String) -> bool: return Texte.mit_tasten(s).length() <= 40), "Kurz genug: %s" % [zeilen])
	d.club_arten = ["klauen", "ko", ideen[0].art, ideen[1].art]
	lauf.pruefe(not Texte.text("aufgabe.tat_" + ideen[0].art) in z.aufgabe() and not Texte.text("aufgabe.tat_" + ideen[1].art) in z.aufgabe(), "Erledigtes verschwindet: " + z.aufgabe())
	d.club_arten = ["klauen", "ko", "reissen", "pinkeln", "beleidigen"]
	lauf.pruefe(z.aufgabe() == Texte.text("aufgabe.wahnsinn") % 50, "Es fehlt nur Wahnsinn: " + z.aufgabe())
	d.club_arten = ["klauen", "ko"]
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


## Das Ziel bleibt in jedem Schritt markiert, auch wenn ein Wütender danebensteht, und passt zur Aufgabe.
func test_marke_bleibt() -> void:
	var z := await Zonenlauf.neu(lauf, 2)
	var d := Spiel.stand.dauerhaft
	var f := Spiel.fistus
	var wuetend := Security.neu(false)
	wuetend.position = f.global_position + Vector3(1.4, 0, 0)
	z.add_child(wuetend)
	wuetend.werde_wuetend()
	var tuer: Vector3 = z.backstage.global_position + Vector3.UP * 1.6
	lauf.pruefe(z.wegziel().is_equal_approx(z.vorschlaege()[0].ort), "Krawall: der erste Vorschlag")
	d.club_arten = ["klauen", "ko", "reissen", "pinkeln", "beleidigen"]
	lauf.pruefe(z.wegziel().is_finite(), "Nur noch Wahnsinn")
	d.wahnsinn = 55.0
	lauf.pruefe(z.TANZMITTE.distance_to(z.wegziel()) < 2.0, "Prügelei fällig: die Tanzfläche")
	z.beginne_pruegelei()
	lauf.pruefe(z.wegziel().is_finite(), "In der Stille vor der Prügelei")
	await Zonenlauf.einmarsch_vorbei(lauf)
	lauf.pruefe(z.wegziel().distance_to(z.pruegelei.huckepack.kopf()) < 0.6, "Prügelei: das Duo")
	z.pruegelei._gewinne()
	lauf.pruefe(z.wegziel().distance_to(z.broesel.kopf()) < 0.6, "Danach Albrecht")
	z.starte_boss("broesel", 3)
	await Arena.warte(lauf, 1.1)
	z.broesel.nimm_treffer(_treffer(9999.0))
	if not is_instance_valid(wuetend) or wuetend.liegt:
		wuetend = Security.neu(false)
		wuetend.position = f.global_position + Vector3(1.4, 0, 0)
		z.add_child(wuetend)
	wuetend.werde_wuetend()
	lauf.pruefe(z.wegziel().is_equal_approx(tuer) and is_instance_valid(wuetend) and wuetend.wuetend, "Am Ende die Tür, obwohl noch jemand wütend ist")
	await Zonenlauf.weg(z, lauf)


## Was zu ist, sagt bei E, warum: Backstage, Eingang und in der Prügelei die Durchgänge voller Gaffer
func test_gruende() -> void:
	var z := await Zonenlauf.neu(lauf, 2)
	var f := Spiel.fistus
	var faelle := [[Vector3(11, 0.02, -10.6), z.backstage.global_position + Vector3.UP * 1.4, "gesperrt.backstage"], [z.ausgang + Vector3(0, 0.02, -1.0), z.ausgang + Vector3(0, 1.2, 0.6), "gesperrt.eingang"],
		[Vector3(13, 0.02, 18.6), Vector3(13, 1.2, 19.8), "gesperrt.tor"]]
	for fall: Array in faelle:
		lauf.pruefe(await _grund(z, fall[0], fall[1]) == Texte.text(fall[2]), fall[2])
	z.beginne_pruegelei()
	await Zonenlauf.einmarsch_vorbei(lauf)
	var gaffer: Array = z._schaulustige.filter(func(n: Node) -> bool: return n is Benutzbar)
	lauf.pruefe(gaffer.size() == 5, "Klos, Hof und Treppe voller Gaffer, Kühlraum und Leergut abgeschlossen: %d" % gaffer.size())
	for g: Benutzbar in gaffer:
		var her := (Vector3(0, 0, 0) - g.global_position)
		her.y = 0.0
		var zu: bool = g.global_position.x < -14.0
		if zu:
			her = Vector3.RIGHT
		lauf.pruefe(await _grund(z, g.global_position * Vector3(1, 0, 1) + her.normalized() * 1.4 + Vector3.UP * 0.02, g.global_position) == Texte.text("gesperrt.eingeschlossen" if zu else "gesperrt.schaulustige"), "Gesperrt bei %s" % g.global_position)
	z._pruegelei_gewonnen()
	await Arena.warte(lauf, 0.1)
	lauf.pruefe(z.raum.anbauten.tore.is_empty() and z._schaulustige.is_empty(), "Nach dem Sieg ist alles wieder offen")
	await Zonenlauf.weg(z, lauf)


## Der Satz, der erscheint, wenn Fistus dort E drückt
func _grund(z: Zone, steht: Vector3, schaut: Vector3) -> String:
	var f := Spiel.fistus
	var r: Rueckmeldung = z.anzeige.hilfen.rueckmeldung
	r._meldungen.clear()
	f.boden_zeit = 0.0
	f._schub = Vector3.ZERO
	f.global_position = steht
	await _schaue(schaut)
	await Arena.tippe(lauf, "benutzen")
	await Arena.warte(lauf, 0.1)
	return r._meldungen[-1].text if not r._meldungen.is_empty() else ""


## Fallen sie einzeln und mit langen Pausen, kommt trotzdem jede Welle und der Sieg. Wer lag, zählt für immer.
func test_pruegelei_einzeln() -> void:
	var z := await Zonenlauf.neu(lauf, 2, func() -> void:
		Spiel.stand.merker["tuersteher_besiegt"] = true
		Spiel.stand.dauerhaft.messer = true)
	var f := Spiel.fistus
	z.beginne_pruegelei()
	await Zonenlauf.einmarsch_vorbei(lauf)
	var p: Pruegelei = z.pruegelei
	for w in 3:
		var leute := p._gegner.duplicate()
		lauf.pruefe(p.welle == w + 1 and leute.size() == [3, 3, 4][w], "Welle %d mit %d" % [p.welle, leute.size()])
		for i in leute.size():
			var noch: int = leute.size() - i
			lauf.pruefe(p.verbleibend() == noch and z.aufgabe() == (Texte.text("aufgabe.pruegelei_welle") % [w + 1, noch] if noch > 1 else Texte.text("aufgabe.pruegelei_einer") % (w + 1)), z.aufgabe())
			leute[i].nimm_treffer(_treffer(9999.0))
			if i == 0 and w < 2:
				# Der Erste steht wieder auf und geht, während die anderen noch kämpfen
				leute[i].liege_zeit = 1.0
				await _ruhig(4.0)
				lauf.pruefe(not is_instance_valid(leute[i]) or not leute[i].liegt and not leute[i].wuetend, "Er steht wieder und hat genug")
				if is_instance_valid(leute[i]):
					leute[i].nimm_treffer(_treffer(1.0))
					lauf.pruefe(not leute[i].wuetend and p.verbleibend() == noch - 1, "Auch ein Schlag macht ihn nicht wieder zum Gegner")
			elif i == 1 and w == 0:
				await _ruhig(55.0)
			else:
				await _ruhig(1.0)
			if w == 2 and noch == 1:
				break
		if w < 2:
			lauf.pruefe(p.laeuft and (p.welle == w + 2 or z.aufgabe() == Texte.text("aufgabe.pruegelei_pause") % (w + 2)), "Pause vor Welle %d: %s" % [w + 2, z.aufgabe()])
			await _ruhig(Werte.zahl("zonen", "pruegelei.welle_pause") + 0.5)
	lauf.pruefe(Spiel.stand.merker.pruegelei_gewonnen and not p.laeuft, "Gewonnen")
	await Zonenlauf.weg(z, lauf)


## L-ZONE-01: Albrecht liegt, aber fünf Wütende kesseln Fistus vor der Backstage-Tür ein.
## Nur Ausweichen hilft da nicht, mit Zurückschlagen kommt er immer durch.
func test_eingekesselt_vor_der_tuer() -> void:
	var z := await Zonenlauf.neu(lauf, 2, func() -> void: Spiel.stand.merker["pruegelei_gewonnen"] = true)
	var f := Spiel.fistus
	Spiel._prueft_angriffe = true
	z.starte_boss("broesel", 1)
	z.broesel.leben = 1.0
	z.broesel.phase = 3
	z.broesel.nimm_treffer(_treffer(50.0))
	lauf.pruefe(z.broesel.liegt and z.naechstes_ziel().ziel == z.backstage, "Albrecht liegt, die Tür ist dran")
	f.global_position = Vector3(14.1, 0.02, -10.3)
	Spiel.koerper.steht_still = false
	var leute := []
	for ort: Vector3 in [Vector3(13.7, 0, -9.7), Vector3(13.2, 0, -9.2), Vector3(13.8, 0, -8.8), Vector3(14.3, 0, -9.3), Vector3(13.1, 0, -9.9)]:
		var s := Security.neu(false)
		z.add_child(s)
		s.global_position = ort
		s.werde_wuetend()
		leute.append(s)
	var spieler := Testspieler.new()
	lauf.root.add_child(spieler)
	spieler._zone_nr = 2
	for i in 60 * 180:
		if z.backstage.offen:
			break
		# Satt und gesund, sonst liefe er zwischendurch Bier holen
		Spiel.koerper.leben = maxf(Spiel.koerper.leben, 80.0)
		Spiel.koerper.pegel = maxf(Spiel.koerper.pegel, 50.0)
		# Ein Rempler alle halbe Sekunde, damit er nie als festgefahren gilt
		if i % 30 == 0:
			spieler._fest = 0
		await lauf.physics_frame
	lauf.pruefe(z.backstage.offen, "Er kommt durch, steht bei %s nach %d s" % [f.global_position, spieler._seit])
	spieler._lasse_los()
	spieler.queue_free()
	await Zonenlauf.weg(z, lauf)


## Warten, ohne dass Fistus dabei draufgeht
func _ruhig(sekunden: float) -> void:
	var rest := sekunden
	while rest > 0.0:
		Spiel.koerper.leben = 100.0
		Spiel.fistus.schutz_zeit = 1.0
		await Arena.warte(lauf, minf(rest, 0.5))
		rest -= 0.5


## Trödelt er minutenlang gegen das Duo, lässt es sich danach immer noch besiegen.
func test_pruegelei_troedeln() -> void:
	var z := await Zonenlauf.neu(lauf, 2, func() -> void: Spiel.stand.dauerhaft.messer = true)
	z.beginne_pruegelei()
	await Zonenlauf.einmarsch_vorbei(lauf)
	var p: Pruegelei = z.pruegelei
	var h := p.huckepack
	lauf.pruefe(z.aufgabe() == Texte.text("aufgabe.pruegelei_duo") and p.naechster_gegner() == h, z.aufgabe())
	await _ruhig(60.0)
	h.nimm_treffer(_treffer(h.leben * 0.6))
	await _ruhig(60.0)
	lauf.pruefe(p.laeuft and is_instance_valid(h) and not h.liegt and h.kampf_laeuft and h.global_position.y > -1.0 and z.wegziel().is_finite(), "Nach zwei Minuten kämpft es noch")
	h.nimm_treffer(_treffer(9999.0))
	lauf.pruefe(Spiel.stand.merker.pruegelei_gewonnen and not p.laeuft, "Gewonnen")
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
