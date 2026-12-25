extends RefCounted
## Vorplatz: Aufgabe und Marke in jeder Lage, Hinweise zur Prüfung, Gründe für alles, was nicht geht,
## und dass man in keiner Reihenfolge festhängt.

var lauf: SceneTree


func _neu(pflicht := true) -> Zone:
	return await Zonenlauf.neu(lauf, 1, func() -> void: Spiel.stand.dauerhaft.pflichtbier = pflicht)


func _meldungen(z: Zone) -> Array:
	return z.anzeige.hilfen.rueckmeldung._meldungen.map(func(m: Dictionary) -> String: return m.text)


## Stellt Fistus hin und lässt ihn etwas ansehen
func _stell(ort: Vector3, blick: Vector3) -> void:
	var f := Spiel.fistus
	f.gehalten = false
	f.global_position = ort
	f.velocity = Vector3.ZERO
	f.schaue_an(blick)
	await Arena.warte(lauf, 0.15)


func _haue_um(k: Kaempfer) -> void:
	k.nimm_treffer(Treffer.neu(Spiel.fistus, "leicht", 9999.0).ziele(k))


func _wecke(k: Kaempfer) -> void:
	k.liege_zeit = 0.0
	await Arena.warte(lauf, Werte.zahl("kampf", "ko.aufstehen") + 0.3)


## Die Krawatte erklärt die Prüfung, bevor die Uhr läuft, und nennt die Maus. Neben der Waage steht es die ganze Zeit.
func test_hinweis_pruefung() -> void:
	var saetze := []
	var hoere := func(t: String, _d: float) -> void: saetze.append(t)
	Ereignisse.krawatte.connect(hoere)
	var z := await _neu()
	await Arena.warte(lauf, 1.2)
	Spiel.stand.kleidung.append("hawaiihemd")
	z._stelle_dich_an()
	await Arena.warte(lauf, 0.3)
	var satz := Texte.text("hinweis.pruefung")
	lauf.pruefe(satz in saetze and "Maus" in satz, "Der Hinweis zur Prüfung kommt und nennt die Maus: %s" % [saetze])
	var p: Pruefung = z.pruefung
	lauf.pruefe(p._nummer < 0 and p.vorlauf > 2.2, "Die Uhr läuft erst danach")
	var andere := saetze.filter(func(t: String) -> bool: return t != satz)
	z.krawatte.sage("Test", 1, true)
	await Arena.warte(lauf, 0.3)
	lauf.pruefe(saetze.filter(func(t: String) -> bool: return t != satz) == andere, "Sonst schweigt sie vor den Türstehern")
	# Der Pfeil zeigt dahin, wohin die Maus muss: Diese Bewegung richtet ihn auf
	for seite: int in [1, -1]:
		p.waage.neigung = 12.0 * seite
		await Arena.warte(lauf, 0.05)
		lauf.pruefe(p._hilfe.richtung() == seite, "Pfeil nach %d" % seite)
		var e := InputEventMouseMotion.new()
		e.screen_relative = Vector2(80.0 * seite, 0)
		p.waage.neigung = 12.0 * seite
		Spiel.fistus._input(e)
		lauf.pruefe(absf(p.waage.neigung) < 9.0, "Maus nach %d richtet ihn auf: %.1f" % [seite, p.waage.neigung])
	p.waage.neigung = 0.0
	await Arena.warte(lauf, 0.05)
	lauf.pruefe(p._hilfe.richtung() == 0 and p._hilfe.is_visible_in_tree(), "Steht er gerade, leuchtet kein Pfeil")
	Ereignisse.krawatte.disconnect(hoere)
	await Zonenlauf.weg(z, lauf)


## Jede Lage hat ihren eigenen Satz, und die goldene Marke ist immer da
func test_ziele() -> void:
	var z := await _neu(false)
	var gesehen := {}
	var merke := func(name_: String, nah: Vector3, weite: float) -> void:
		var o: Vector3 = z.wegziel()
		gesehen[z.aufgabe()] = name_
		lauf.pruefe(o.is_finite() and Vector2(o.x - nah.x, o.z - nah.z).length() < weite, "%s: Marke bei %s" % [name_, o])
	merke.call("Bier", z.bier.global_position, 0.1)
	z.bier.aktiv = false
	Spiel.hand = Sache.neu("flasche_gruen")
	Spiel.hand.pflicht = true
	merke.call("Trinken", z.tor.global_position, 0.1)
	Spiel.hand = null
	Spiel.stand.dauerhaft.pflichtbier = true
	merke.call("Tor", z.tor.global_position, 0.1)
	z.tor.zerstoere(true)
	await Arena.warte(lauf, 1.5)
	merke.call("Hawaii-Gast", z.hawaii.global_position, 0.2)
	var s: Schlange = z.schlange
	s.provoziere(s.gaeste()[0])
	lauf.pruefe("2" in z.aufgabe(), "Es fehlen zwei Gemeinheiten: " + z.aufgabe())
	merke.call("Aufhetzen", s.global_position, 0.2)
	s.provokationen = 0
	# Ein Wütender ändert nichts an der Marke
	var g: Gast = z.plaetze[0].wer
	g.werde_wuetend()
	await Arena.warte(lauf, 0.3)
	merke.call("Wütender", z.hawaii.global_position, 0.2)
	z.hawaii.liegt = true
	merke.call("Hemd", z.hawaii.global_position, 1.0)
	z.hawaii.liegt = false
	Spiel.stand.kleidung.append("hawaiihemd")
	merke.call("Verfolgt", z.anstellen.global_position, 0.1)
	g.beruhige_dich()
	merke.call("Anstellen", z.anstellen.global_position, 0.1)
	z._stelle_dich_an()
	lauf.pruefe(z.lage == z.Lage.PRUEFUNG, "Prüfung läuft")
	merke.call("Prüfung", z.kante.global_position, 0.6)
	z._ende_der_pruefung()
	z.lage = z.Lage.VORPLATZ
	Spiel.stand.kleidung.clear()
	s.lage = Schlange.Lage.GLEICH
	merke.call("Gleich", z.TUER, 0.2)
	s.lage = Schlange.Lage.RUHIG
	z._schlaegerei()
	merke.call("Lauf", z.TUER, 0.1)
	z.beginne_kampf()
	merke.call("Kampf", z.kante.global_position, 0.6)
	_haue_um(z.kante)
	z.hawaii.nimm_treffer(Treffer.neu(Spiel.fistus, "leicht", 9999.0).ziele(z.hawaii))
	merke.call("Offen", z.TUER, 0.1)
	lauf.pruefe(gesehen.size() == 13, "Dreizehn verschiedene Sätze: %d" % gesehen.size())
	await Zonenlauf.weg(z, lauf)


## E an etwas, das nicht geht, nennt den Grund
func test_gruende() -> void:
	var z := await _neu(false)
	await Arena.warte(lauf, 1.8)
	await _stell(Vector3(-13.2, 0.02, -5), Vector3(-12, 1.4, -5))
	await Arena.tippe(lauf, "benutzen")
	await Arena.warte(lauf, 0.6)
	lauf.pruefe(Texte.text("wort.tor_zu") in _meldungen(z), "Das Tor nennt das Bier: %s" % [_meldungen(z)])
	await _stell(Vector3(-15, 0.02, -14.2), Vector3(-15, 1.1, -15.7))
	await Arena.tippe(lauf, "benutzen")
	lauf.pruefe(Texte.text("gesperrt.notausgang") in _meldungen(z), "Notausgang: %s" % [_meldungen(z)])
	Spiel.stand.dauerhaft.pflichtbier = true
	z.lage = z.Lage.VORPLATZ
	z._schubs_pause = 99.0
	await _stell(Vector3(6, 0.02, -14.3), Vector3(6, 1.2, -16))
	await Arena.tippe(lauf, "benutzen")
	lauf.pruefe(Texte.text("gesperrt.clubtuer") in _meldungen(z), "Clubtür: %s" % [_meldungen(z)])
	Spiel.stand.kleidung.append("hawaiihemd")
	var g: Gast = z.plaetze[0].wer
	g.werde_wuetend()
	g.global_position = Vector3(-8.6, 0, -1.0)
	await _stell(Vector3(-8.6, 0.02, -5.2), Vector3(-8.6, 1.1, -6.6))
	g.wuetend = true
	z._setze_gruende()
	lauf.pruefe(not z.anstellen.aktiv or not z._verfolgt(), "Verfolgt stellt er sich nicht an")
	if z._verfolgt():
		await Arena.tippe(lauf, "benutzen")
		lauf.pruefe(Texte.text("gesperrt.anstellen_verfolgt") in _meldungen(z), "Anstellen: %s" % [_meldungen(z)])
	for l: Array in [[z.Lage.KAMPF, "gesperrt.anstellen_tuersteher"], [z.Lage.OFFEN, "gesperrt.anstellen_offen"]]:
		g.beruhige_dich()
		z.lage = l[0]
		z._setze_gruende()
		lauf.pruefe(z.anstellen.grund == Texte.text(l[1]), "Grund in Lage %d" % l[0])
	await Zonenlauf.weg(z, lauf)


## L-DRAUSSEN-01: Wacht der Gast auf, liegt sein Hemd neben ihm, er steht im Unterhemd wieder hinten. Nimmt Fistus es, geht er.
func test_hemd_bleibt_liegen() -> void:
	var z := await _neu()
	await Arena.warte(lauf, 1.2)
	var h: Hawaiigast = z.hawaii
	_haue_um(h)
	await Arena.warte(lauf, 1.5)
	lauf.pruefe(h.liegt and z.wegziel().distance_to(h.global_position) < 2.5 and z.aufgabe() == Texte.text("aufgabe.hemd"), "Die Marke zeigt auf den Liegenden: %s bei %s, %s" % [z.wegziel(), h.global_position, z.aufgabe()])
	var ort := h.global_position
	await _wecke(h)
	var hemd: Hawaiihemd = h.liegendes
	lauf.pruefe(not h.hat_hemd and is_instance_valid(hemd) and Vector2(hemd.global_position.x - ort.x, hemd.global_position.z - ort.z).length() < 1.0, "Das Hemd bleibt liegen")
	await Arena.warte(lauf, 3.0)
	lauf.pruefe(h.tut == Gast.Tut.ALLTAG and h.platz == z.schlange.plaetze[-1], "Er steht im Unterhemd wieder hinten")
	lauf.pruefe(z.wegziel().distance_to(hemd.global_position) < 1.2 and z.aufgabe() == Texte.text("aufgabe.hemd"), "Die Marke zeigt auf das Hemd")
	# Noch einmal umgehauen geht er nach Hause, das Hemd bleibt trotzdem
	await _stell(hemd.global_position + Vector3(0, 0.02, 1.0), hemd.global_position + Vector3.UP * 0.08)
	lauf.pruefe(Spiel.fistus.haende.ziel == hemd, "Er sieht das Hemd: %s" % Spiel.fistus.haende.ziel)
	await Arena.tippe(lauf, "benutzen")
	await Arena.warte(lauf, 1.0)
	lauf.pruefe(z.hat_hemd() and not is_instance_valid(hemd) and h.tut == Gast.Tut.GEHT, "Jetzt trägt Fistus es, und der Gast geht")
	lauf.pruefe(z.wegziel().distance_to(z.anstellen.global_position) < 2.0, "Weiter geht es am Ende der Schlange")
	await Zonenlauf.weg(z, lauf)


## Leere Bierkästen füllen sich nur ungesehen, im Entzug aber sofort
func test_bier_im_entzug() -> void:
	var z := await _neu()
	await Arena.warte(lauf, 1.2)
	var v: Vorrat = z.kofferraum
	await _stell(v.global_position + Vector3(0, -0.78, -1.9), v.global_position)
	for s: Vorrat.Stueck in v.stuecke():
		v.entnimm(s)
	await Arena.warte(lauf, 1.0)
	lauf.pruefe(not v.hat_bier(), "Vor seinen Augen kommt nichts nach")
	Spiel.koerper.steht_still = false
	Spiel.koerper.pegel = 0.0
	await Arena.warte(lauf, 0.3)
	lauf.pruefe(Spiel.koerper.entzug > 0 and v._im_bild(), "Er ist im Entzug und sieht den Kasten")
	lauf.pruefe(v.hat_bier(), "Im Entzug steht gleich wieder eins da")
	await Zonenlauf.weg(z, lauf)


## Klappt die Tür zu, während er in der Nische steckt, steht er wieder davor. Wer durch den Boden fällt, landet am Container.
func test_nische() -> void:
	var z := await _neu()
	await Arena.warte(lauf, 1.2)
	Spiel.fistus.global_position = Vector3(6, 0.02, -16.35)
	await Arena.warte(lauf, 0.1)
	lauf.pruefe(Spiel.fistus.global_position.z > -15.0, "Er steht wieder vor der Tür: %s" % Spiel.fistus.global_position)
	Spiel.fistus.global_position = Vector3(0, -5, 0)
	await Arena.warte(lauf, 0.1)
	lauf.pruefe(Spiel.fistus.global_position.distance_to(z.start) < 0.5, "Zurück am Container")
	await Zonenlauf.weg(z, lauf)


## Ist wenigstens einer der drei Wege offen? Wartet, bis sich die Schlange wieder gefüllt hat.
func _geht_weiter(z: Zone, wann: String) -> void:
	var zeit := 0.0
	while zeit < 90.0 and not z.schlange.genug_da():
		await Arena.warte(lauf, 1.0)
		zeit += 1.0
	var hemd: bool = z.hat_hemd() or is_instance_valid(z.hawaii)
	lauf.pruefe(hemd, wann + ": Das Hemd ist noch zu haben")
	lauf.pruefe(z.schlange.genug_da(), wann + ": Die Schlange füllt sich wieder (%d s)" % zeit)
	lauf.pruefe(z.kante.leben > 0.0 and not z.kante.liegt, wann + ": Der Kampf geht noch")
	lauf.pruefe(z.wegziel().is_finite() and not z.aufgabe().is_empty(), wann + ": Marke und Aufgabe sind da")


## In keiner Reihenfolge fest: alle umhauen, auch den Gast im Hawaiihemd, ohne sein Hemd zu nehmen, dann trödeln
func test_alle_umhauen() -> void:
	var z := await _neu()
	await Arena.warte(lauf, 1.2)
	for runde in 2:
		for k: Kaempfer in lauf.get_nodes_in_group("figuren"):
			if k is Gast and not k.liegt:
				_haue_um(k)
		await Arena.warte(lauf, 1.0)
		Spiel.koerper.leben = 100.0
		await _geht_weiter(z, "Alle umgehauen, Runde %d" % (runde + 1))
	# Danach noch das Hemd holen, sich anstellen und bestehen
	Spiel.stand.dauerhaft.hinweise = ["pruefung"]
	for k: Kaempfer in lauf.get_nodes_in_group("figuren"):
		if k is Gast and k.wuetend:
			k.beruhige_dich()
	if z.hawaii.liegt:
		await _wecke(z.hawaii)
	var hemd: Hawaiihemd = z.hawaii.liegendes
	lauf.pruefe(is_instance_valid(hemd), "Das Hemd liegt noch da")
	await _stell(hemd.global_position + Vector3(0, 0.02, 1.0), hemd.global_position)
	hemd.benutze(Spiel.fistus)
	await Arena.warte(lauf, 1.0)
	for k: Kaempfer in lauf.get_nodes_in_group("figuren"):
		if k is Gast and k.wuetend:
			k.beruhige_dich()
	z._stelle_dich_an()
	lauf.pruefe(z.pruefung != null, "Und er kann sich anstellen")
	await Zonenlauf.weg(z, lauf)


## Trödeln: 5 Minuten nichts tun, danach gehen noch alle drei Wege
func test_troedeln() -> void:
	var z := await _neu()
	await Arena.warte(lauf, 300.0)
	await _geht_weiter(z, "Nach fünf Minuten")
	await Zonenlauf.weg(z, lauf)


## Umgehauene Gäste während der Schlägerei, verpasste Tür, zweimal erwischt, Kampf, Sieg: Die Tür ist frei.
func test_alles_vermasseln() -> void:
	var z := await _neu()
	await Arena.warte(lauf, 1.2)
	# Treffer sind hier egal, es geht um die Reihenfolge
	Spiel.fistus.schutz_zeit = 9999.0
	var s: Schlange = z.schlange
	for runde in 2:
		s.provokationen = 2
		s._seit = 100.0
		s.provoziere(s.gaeste()[0])
		await Arena.warte(lauf, Werte.zahl("zonen", "aufhetzen.beginn") + 0.2)
		lauf.pruefe(z.lage == z.Lage.FREI and z.wegziel().distance_to(z.TUER) < 2.5, "Runde %d: Die Tür ist frei und markiert" % (runde + 1))
		for g: Gast in s.gaeste().slice(0, 3):
			_haue_um(g)
		if runde == 0:
			_haue_um(z.hawaii)
		# Er steht zu lange vor der Tür herum
		await Arena.warte(lauf, Werte.zahl("zonen", "aufhetzen.frei") - 0.6)
		Spiel.fistus.global_position = Vector3(6, 0.02, -14.0)
		await Arena.warte(lauf, 1.0)
		await Zonenlauf.szene_vorbei(lauf)
		if runde == 0:
			lauf.pruefe(z.erwischt_zahl == 1 and z.lage == z.Lage.VORPLATZ, "Einmal erwischt: Container")
			await Arena.warte(lauf, Werte.zahl("zonen", "aufhetzen.nachlauf") + 1.0)
			await _geht_weiter(z, "Nach dem Container")
	lauf.pruefe(z.lage == z.Lage.KAMPF and z.aufgabe() == Texte.text("aufgabe.tuersteher"), "Zweimal erwischt: Kampf")
	Spiel.koerper.leben = 100.0
	_haue_um(z.strich)
	lauf.pruefe(z.kante.liegt and z.strich.liegt and not z.tuer.verschlossen and z.lage == z.Lage.OFFEN, "Gewonnen, die Tür ist frei")
	await _stell(Vector3(6, 0.02, -14.2), Vector3(6, 1.2, -16))
	await Arena.tippe(lauf, "benutzen")
	await Arena.warte(lauf, 0.3)
	lauf.pruefe(z.tuer.offen, "E öffnet sie")
	await Zonenlauf.weg(z, lauf)


## Nach einer Niederlage beginnt der Vorplatz neu, und alle drei Wege gehen wieder
func test_nach_niederlage() -> void:
	var z := await _neu()
	z.beginne_kampf()
	_haue_um(z.hawaii)
	await Zonenlauf.weg(z, lauf)
	z = await _neu()
	await Arena.warte(lauf, 1.2)
	lauf.pruefe(z.lage == z.Lage.VORPLATZ and z.tor == null, "Kein Hinterhof mehr")
	await _geht_weiter(z, "Nach der Niederlage")
	await Zonenlauf.weg(z, lauf)
