extends RefCounted
## Kombi, Sehen und Ablenken, Reaktionen je Gästeart, Schnorren, Anmachen, Lied, Abstreiten

var lauf: SceneTree


## Alle Angriffe sind schon gelernt, sonst hält jede neue Idee das Spiel an.
func _arena() -> Arena:
	var a := await Arena.neu(lauf)
	Spiel.stand.dauerhaft.angriffe = ["flasche", "kopfnuss", "packen", "raserei"]
	return a


func _tat(art: String) -> int:
	Ereignisse.schandtat.emit(art, Vector3.ZERO, null)
	return Spiel.wertung.letzte_punkte


## Alle Sätze, die danach gesagt werden: [Figur, Text]
func _hoere() -> Array:
	var saetze := []
	var ohr := func(wer: Node3D, text: String, _d: float) -> void: saetze.append([wer, text])
	Ereignisse.sprechblase.connect(ohr)
	saetze.append(ohr)
	return saetze


func _hoere_auf(saetze: Array) -> void:
	Ereignisse.sprechblase.disconnect(saetze[0])
	saetze.clear()


func _gast(a: Zone, art: String, ort: Vector3, dreh := PI) -> Gast:
	var g := Gast.neu(art)
	g.gesteuert = false
	g.steht_fest = true
	g.platz = {"ort": ort, "blick": ort + Vector3(-sin(dreh), 0, -cos(dreh)) * 3.0, "haltung": "stehen"}
	g.position = ort
	g.rotation.y = dreh
	a.add_child(g)
	return g


## L-PUNKT-03: andere Art innerhalb von 8 s hebt den Multiplikator bis 5, gleiche Taten 100, 100, 50, 25, 10 %
func test_kombi() -> void:
	var a := await _arena()
	var w := Spiel.wertung
	var grund := Wertung.punkte("beleidigen")
	var gleiche := []
	for i in 6:
		gleiche.append(_tat("beleidigen"))
	var soll := [1.0, 1.0, 0.5, 0.25, 0.1, 0.1].map(func(f: float) -> int: return int(snappedf(grund * f, 5.0)))
	lauf.pruefe(gleiche == soll and w.multiplikator == 1, "Gleiche Taten: %s statt %s" % [gleiche, soll])
	var faktoren := []
	for art: String in ["klauen", "schnorren", "lied", "pinkeln", "ko", "zerstoeren"]:
		var p := _tat(art)
		faktoren.append(w.multiplikator)
		lauf.pruefe(p == int(snappedf(Wertung.punkte(art) * w.multiplikator, 5.0)), "%s bringt %d bei ×%d" % [art, p, w.multiplikator])
	lauf.pruefe(faktoren == [2, 3, 4, 5, 5, 5], "Multiplikator: %s" % [faktoren])
	lauf.pruefe(_tat("auslacher") == Wertung.punkte("auslacher") and w.multiplikator == 5, "Zuschläge zählen einfach")
	w.schritt(7.9)
	lauf.pruefe(w.multiplikator == 5, "Nach 7,9 s gilt die Kombi noch")
	w.schritt(0.2)
	lauf.pruefe(w.multiplikator == 1, "Nach 8 s ist sie vorbei")
	_tat("reste")
	lauf.pruefe(w.multiplikator == 1, "Danach beginnt sie von vorn")
	await Arena.weg(a, lauf)


## L-PUNKT-03: höchstens vier Einblendungen, die Punkte darin sind die wirklichen
func test_einblendungen() -> void:
	var a := await _arena()
	for art: String in ["klauen", "reste", "lied", "pinkeln", "schnorren"]:
		_tat(art)
	await lauf.process_frame
	await lauf.process_frame
	var texte: Array = a.anzeige._taten.map(func(t: Dictionary) -> String: return t.text)
	lauf.pruefe(texte.size() == 4 and texte[3].ends_with("+%d" % Spiel.wertung.letzte_punkte), "Vier Zeilen, die letzte mit den Punkten: %s" % [texte])
	await Arena.weg(a, lauf)


## L-GAST-01: im Sichtkegel bemerkt, dahinter, verdeckt und abgelenkt nicht. Rülpser ziehen Blicke an.
func test_sehen() -> void:
	var a := await _arena()
	var f := Spiel.fistus
	f.global_position = Vector3(0, 0.02, 0)
	var g := _gast(a, "meckerer", Vector3(0, 0, -5))
	await Arena.warte(lauf, 0.05)
	lauf.pruefe(a.zeuge() == g, "Von vorn sieht er es")
	g.lenke_ab(Vector3(8, 0, -5), 20.0, 1.0)
	lauf.pruefe(a.zeuge() == null, "Abgelenkt nicht")
	await Arena.warte(lauf, 0.6)
	lauf.pruefe(g.winkel_zu(Vector3(8, 0, -5)) < 10.0, "Er schaut dorthin: %.0f°" % g.winkel_zu(Vector3(8, 0, -5)))
	g.abgelenkt = 0.0
	g.rotation.y = 0.0
	lauf.pruefe(a.zeuge() == null, "Von hinten nicht")
	g.rotation.y = PI
	var wand := a.bau.sperre(Vector3(0, 0, -2.5), Vector3(3, 3, 0.2))
	await Arena.warte(lauf, 0.05)
	g.rotation.y = PI
	lauf.pruefe(a.zeuge() == null, "Hinter der Wand nicht")
	wand.queue_free()
	g.queue_free()
	var nah := _gast(a, "meckerer", Vector3(5, 0, 0), 0.0)
	var weit := _gast(a, "meckerer", Vector3(-7, 0, 0), 0.0)
	await Arena.warte(lauf, 0.05)
	Spiel.koerper.ruelpst.emit()
	await Arena.warte(lauf, 1.0)
	lauf.pruefe(nah.winkel_zu(f.global_position) < 10.0 and weit.winkel_zu(f.global_position) > 45.0, "Rülpser: %.0f° und %.0f°" % [nah.winkel_zu(f.global_position), weit.winkel_zu(f.global_position)])
	await Arena.warte(lauf, 1.3)
	lauf.pruefe(nah.starrt <= 0.0, "Nach 2 s ist es vorbei")
	await Arena.weg(a, lauf)


## L-GAST-01: Zerstörung lenkt in 10 m Umkreis 4 s lang ab, ein Feuer in 15 m
func test_ablenkung() -> void:
	var a := await _arena()
	var nah := _gast(a, "meckerer", Vector3(9, 0, 0))
	var weit := _gast(a, "meckerer", Vector3(12, 0, 0))
	await Arena.warte(lauf, 0.05)
	Ereignisse.zerstoert.emit("probe", Vector3.ZERO)
	await Arena.warte(lauf, 0.1)
	lauf.pruefe(nah.abgelenkt > 3.7 and weit.abgelenkt == 0.0, "Zerstörung: %.1f s und %.1f s" % [nah.abgelenkt, weit.abgelenkt])
	await Arena.warte(lauf, 4.0)
	lauf.pruefe(nah.abgelenkt == 0.0, "Nach 4 s vorbei")
	Ablenkung.melde(Vector3.ZERO, Werte.zahl("welt", "ablenken.feuer"), 0.5)
	lauf.pruefe(weit.abgelenkt > 0.0, "Feuer lenkt auch in 12 m ab")
	await Arena.weg(a, lauf)


## L-KLAU-07: jede Art reagiert auf Klauen, Beleidigen, Anpinkeln und Schläge auf ihre Weise
func test_reaktionen() -> void:
	var a := await _arena()
	Spiel.fistus.global_position = Vector3(0, 0.02, 0)
	for was: String in ["beklaut", "beleidigt", "angepinkelt", "geschlagen"]:
		for art: String in ["meckerer", "schlaeger", "aengstlich"]:
			var g := _gast(a, art, Vector3(0, 0, -3))
			g.sache = Sache.neu("dose")
			await Arena.warte(lauf, 0.05)
			match was:
				"beklaut": g.beklaut("")
				"beleidigt": g.beleidigt()
				"angepinkelt": g.angepinkelt()
				"geschlagen": g.nimm_treffer(Treffer.neu(Spiel.fistus, "leicht", 2.0).ziele(g))
			var stimmt := false
			match art:
				"schlaeger": stimmt = g.wuetend
				"meckerer": stimmt = g.wuetend if was == "geschlagen" else g.tut == Gast.Tut.MECKERT
				"aengstlich": stimmt = g.tut == Gast.Tut.FLIEHT and (was != "geschlagen" or g.sache == null)
			lauf.pruefe(stimmt, "%s %s: wütend %s, tut %d" % [art, was, g.wuetend, g.tut])
			if art == "meckerer" and was == "beklaut":
				await Arena.warte(lauf, 3.1)
				lauf.pruefe(g.tut == Gast.Tut.FOLGT, "Nach 3 s läuft er hinterher")
				await Arena.warte(lauf, 2.1)
				lauf.pruefe(g.tut == Gast.Tut.ALLTAG, "Nach weiteren 2 s ist Ruhe")
			g.queue_free()
			await lauf.process_frame
	lauf.pruefe(Werte.zahl("figuren", "meckerer_schlag.schaden") == 5.0 and Werte.zahl("figuren", "schlaeger_schlag.schaden") == 7.0, "Schaden 5 und 7")
	await Arena.weg(a, lauf)


## L-KLAU-07: die Hälfte der Ängstlichen petzt, draußen kostet das eine Zusatzfrage. Ein Treffer hält ihn auf.
func test_petzen() -> void:
	var z := await Zonenlauf.neu(lauf, 1)
	z.lage = z.Lage.VORPLATZ
	var petzt := 0
	for i in 400:
		var g := _gast(z, "aengstlich", Vector3(0, 0, 0))
		g.beklaut("")
		petzt += 1 if g.tut == Gast.Tut.PETZT else 0
		g.beleidigt()
		if g.tut != Gast.Tut.FLIEHT:
			petzt += 1000
		g.free()
	lauf.pruefe(petzt > 170 and petzt < 230, "Von 400 Beklauten petzen %d, Beleidigte nie" % petzt)
	var g := _gast(z, "aengstlich", Vector3(4, 0, -6))
	g.petze()
	g.nimm_treffer(Treffer.neu(Spiel.fistus, "leicht", 2.0).ziele(g))
	lauf.pruefe(g.tut == Gast.Tut.FLIEHT and not z._gepetzt, "Ein Treffer hält ihn auf")
	g.queue_free()
	g = _gast(z, "aengstlich", Vector3(4, 0, -6))
	var saetze := _hoere()
	g.petze()
	await Arena.warte(lauf, 4.0)
	lauf.pruefe(z._gepetzt and saetze.any(func(s: Variant) -> bool: return s is Array and s[1] == Texte.text("tuersteher.petzen")), "Angekommen, sie sagen Aha.")
	_hoere_auf(saetze)
	Spiel.stand.merke(Spiel.stand.kleidung, "hawaiihemd")
	Spiel.kampf = Kampfleitung.new()
	z._stelle_dich_an()
	lauf.pruefe(z.pruefung != null and z.pruefung.fragen.size() == 4 and not z._gepetzt, "Vier Fragen statt drei")
	await Zonenlauf.weg(z, lauf)


## L-ASO-02: 20 % Erfolg ohne Anmachen und ohne die zwei Euro, nie Geld, nach jeder Absage ein Spruch
func test_schnorren() -> void:
	var a := await _arena()
	var f := Spiel.fistus
	var g := _gast(a, "meckerer", f.global_position + f.vorn() * 2.0)
	g.sache = Sache.neu("joint")
	await Arena.warte(lauf, 0.05)
	var gab := {}
	var saetze := _hoere()
	for i in 1000:
		var was := f.anquatschen.bettle(g, Texte.alle("fistus.schnorren")[0])
		gab[was] = gab.get(was, 0) + 1
	var klappt: int = 1000 - gab.get("", 0)
	lauf.pruefe(klappt >= 170 and klappt <= 230, "Es klappt %d-mal" % klappt)
	lauf.pruefe(gab.keys().all(func(k: String) -> bool: return k in ["", "zigarette", "schluck", "zug"]), "Es gibt nur: %s" % [gab])
	lauf.pruefe(absf(gab.zigarette / float(klappt) - 0.5) < 0.12 and gab.schluck > gab.zug, "Anteile: %s" % [gab])
	await Arena.warte(lauf, 2.0)
	var absagen := Texte.alle("fistus.schnorren_absage")
	var sprueche := saetze.filter(func(s: Variant) -> bool: return s is Array and s[0] == f and s[1] in absagen).size()
	lauf.pruefe(sprueche == gab[""], "%d Absagen, %d Beleidigungen" % [gab[""], sprueche])
	var nie := range(200).filter(func(_i: int) -> bool: return f.anquatschen.bettle(g, Texte.alle("fistus.schnorren")[Anquatschen.ZWEI_EURO]) != "").size()
	Spiel.koerper.nass = 10.0
	nie += range(200).filter(func(_i: int) -> bool: return f.anquatschen.bettle(g, Texte.alle("fistus.schnorren")[0]) != "").size()
	lauf.pruefe(nie == 0, "Mit den zwei Euro und mit nasser Hose nie")
	_hoere_auf(saetze)
	await Arena.weg(a, lauf)


## L-ASO-02: mit der Taste, beim selben Gast höchstens dreimal. Roadies in der Pause geben öfter etwas.
func test_schnorren_taste() -> void:
	var a := await _arena()
	var f := Spiel.fistus
	f.global_position = Vector3(0, 0.02, 0)
	var g := _gast(a, "meckerer", f.vorn() * 2.0)
	var taten := []
	var merke := func(art: String, _o: Vector3, _w: Node) -> void: taten.append(art)
	Ereignisse.schandtat.connect(merke)
	for i in 4:
		await Arena.tippe(lauf, "schnorren")
		await Arena.warte(lauf, 4.5 if i < 3 else 1.5)
	lauf.pruefe(taten == ["schnorren", "schnorren", "schnorren"], "Dreimal, dann ist Schluss: %s" % [taten])
	lauf.pruefe(g.winkel_zu(f.global_position) > 90.0, "Er dreht sich weg: %.0f°" % g.winkel_zu(f.global_position))
	Ereignisse.schandtat.disconnect(merke)
	var r := Roadie.neu(Vector3(3, 0, 0))
	r.wachsam = false
	a.add_child(r)
	r.raucht = 5.0
	var ja := range(500).filter(func(_i: int) -> bool: return f.anquatschen.bettle(r, "") == "zigarette").size()
	lauf.pruefe(ja > 165 and ja < 235, "Roadie in der Pause: %d von 500" % ja)
	await Arena.weg(a, lauf)


## L-ASO-02: lehnt ein Schläger ab, greift jeder vierte an
func test_schlaeger_lehnt_ab() -> void:
	var a := await _arena()
	var greift := 0
	for i in 400:
		var g := _gast(a, "schlaeger", Vector3(0, 0, -20))
		Spiel.fistus.anquatschen._lehne_ab(g)
		greift += 1 if g.wuetend else 0
		g.free()
	lauf.pruefe(greift > 70 and greift < 130, "%d von 400 greifen an" % greift)
	await Arena.weg(a, lauf)


## L-HUMOR-02: jedes vierte Schnorren ist eine Anmache, sie klappt nie, und auf jede folgt eine Abfuhr
func test_anmachen() -> void:
	var a := await _arena()
	var f := Spiel.fistus
	f.global_position = Vector3(0, 0.02, 0)
	var g := _gast(a, "meckerer", f.vorn() * 2.0)
	var saetze := _hoere()
	var taten := []
	var merke := func(art: String, _o: Vector3, _w: Node) -> void: taten.append(art)
	Ereignisse.schandtat.connect(merke)
	var erfolge := []
	f.anquatschen.geschnorrt.connect(func(_v: Kaempfer, was: String) -> void: erfolge.append(was))
	f.anquatschen._schnorrt = 3
	await Arena.tippe(lauf, "schnorren")
	await Arena.warte(lauf, 1.8)
	lauf.pruefe(taten == ["anmachen"] and saetze.any(func(s: Variant) -> bool: return s is Array and s[0] == f and s[1] in Texte.alle("fistus.anmachen")), "Das vierte Mal ist eine Anmache: %s" % [taten])
	for i in 100:
		f.anquatschen.mache_an(g)
	var abfuhren := saetze.filter(func(s: Variant) -> bool: return s is Array and s[0] == g and s[1] in Texte.alle("gast.anmachen")).size()
	lauf.pruefe(abfuhren == 101 and erfolge.is_empty(), "101 Anmachen, %d Abfuhren, kein Erfolg" % abfuhren)
	Ereignisse.schandtat.disconnect(merke)
	_hoere_auf(saetze)
	await Arena.weg(a, lauf)


## L-HUMOR-02: Der Pappaufsteller schweigt, der nächste Gast klärt Fistus auf.
func test_pappaufsteller() -> void:
	var a := await _arena()
	var f := Spiel.fistus
	f.global_position = Vector3(0, 0.02, 0)
	var p := Zerstoerbar.neu("aufsteller", Vector3(0.6, 1.8, 0.1))
	p.position = f.vorn() * 1.8
	a.add_child(p)
	var saetze := _hoere()
	await Arena.tippe(lauf, "schnorren")
	await Arena.warte(lauf, 2.0)
	lauf.pruefe(saetze.size() == 2, "Nur Fistus redet: %d" % (saetze.size() - 1))
	p.queue_free()
	var g := _gast(a, "meckerer", f.vorn() * 1.8)
	await Arena.tippe(lauf, "schnorren")
	await Arena.warte(lauf, 2.0)
	lauf.pruefe([g, Texte.alle("gast.anmachen")[Anquatschen.PAPPE]] in saetze, "Der Nächste sagt es ihm")
	_hoere_auf(saetze)
	await Arena.weg(a, lauf)


## L-STORY-04: 95 % lachen und tragen das Zeichen, höchstens ein Kenner je Zone, Umhauen bringt 200 extra
func test_lied() -> void:
	var a := await _arena()
	var f := Spiel.fistus
	var lachen := 0
	for i in 1000:
		var g := _gast(a, "meckerer", Vector3(0, 0, -20))
		f.anquatschen.kenner_da = false
		if f.anquatschen.spiele_vor(g):
			lachen += 1
			if not Lachzeichen.traegt(g):
				lachen += 10000
		elif Lachzeichen.traegt(g) or g.huepft < 5.9:
			lachen += 10000
		g.free()
	lauf.pruefe(lachen >= 930 and lachen <= 970, "Von 1000 lachen %d, alle mit Zeichen" % lachen)
	f.anquatschen.kenner_da = false
	var kenner := 0
	for i in 300:
		var g := _gast(a, "meckerer", Vector3(0, 0, -20))
		kenner += 0 if f.anquatschen.spiele_vor(g) else 1
		g.free()
	lauf.pruefe(kenner == 1, "Kenner in einer Zone: %d" % kenner)
	var g := _gast(a, "meckerer", Vector3(0, 0, -2))
	await Arena.warte(lauf, 0.05)
	f.anquatschen.spiele_vor(g)
	await Arena.warte(lauf, 0.6)
	var zeichen: Lachzeichen = g.get_node(Lachzeichen.NAME)
	lauf.pruefe(absf(zeichen.scale.y - 1.0) < 0.01 and zeichen.global_position.y > 1.8, "Es schwebt über dem Kopf: %.2f m" % zeichen.global_position.y)
	var taten := {}
	var merke := func(art: String, _o: Vector3, _w: Node) -> void: taten[art] = Spiel.wertung.letzte_punkte
	Ereignisse.schandtat.connect(merke)
	g.nimm_treffer(Treffer.neu(f, "schwer", 999.0).ziele(g))
	Ereignisse.schandtat.disconnect(merke)
	lauf.pruefe(taten.get("auslacher", 0) == 200 and taten.has("ko") and not Lachzeichen.traegt(g), "Umgehauen: %s" % [taten])
	lauf.pruefe(Spiel.stand.statistik.get("geraecht", 0) == 1.0, "Gerächt zählt einmal")
	await Arena.weg(a, lauf)


## L-STORY-04: Der Kenner hüpft 6 s mit, ein Schlag beendet es.
func test_kenner() -> void:
	var a := await _arena()
	var g := _gast(a, "meckerer", Vector3(0, 0, -2))
	await Arena.warte(lauf, 0.05)
	g.huepfe(Werte.zahl("welt", "lied.huepfen"))
	var huefte := g.figur.skelett.find_bone("Hips")
	var tief := INF
	var hoch := 0.0
	for i in 300:
		await lauf.physics_frame
		var jetzt := g.figur.skelett.get_bone_global_pose(huefte).origin.y
		tief = minf(tief, jetzt)
		hoch = maxf(hoch, jetzt)
	hoch -= tief
	lauf.pruefe(hoch > 0.15 and g.huepft > 0.5, "Er hüpft: %.2f m" % hoch)
	await Arena.warte(lauf, 1.5)
	lauf.pruefe(g.huepft <= 0.0 and not g.figur.unten.current_animation.begins_with("huepfen"), "Nach 6 s steht er wieder")
	await Arena.weg(a, lauf)


## L-HUMOR-05: Nach 40 % der gesehenen Taten streitet Fistus sie passend ab, ungesehene nie
func test_abstreiten() -> void:
	var a := await _arena()
	var f := Spiel.fistus
	f.global_position = Vector3(0, 0.02, 0)
	var g := _gast(a, "meckerer", Vector3(0, 0, -4))
	await Arena.warte(lauf, 0.05)
	var falsch := 0
	var gesamt := 0
	for p: Array in [["pinkeln", "fistus.unschuldig_pinkeln"], ["tot_messer", "fistus.unschuldig_messer"], ["feuer", "fistus.unschuldig_feuer"], ["zerstoeren", "fistus.unschuldig"]]:
		for i in 250:
			g.abgelenkt = 0.0
			g.rotation.y = PI
			a.zeugen._streitet_ab = ""
			Ereignisse.schandtat.emit(p[0], f.global_position, null)
			if not a.zeugen._streitet_ab.is_empty():
				gesamt += 1
				falsch += 0 if a.zeugen._streitet_ab == p[1] else 1
	lauf.pruefe(gesamt >= 320 and gesamt <= 480 and falsch == 0, "Von 1000 Taten %d abgestritten, %d unpassend" % [gesamt, falsch])
	g.rotation.y = 0.0
	a.zeugen._streitet_ab = ""
	for i in 50:
		Ereignisse.schandtat.emit("zerstoeren", f.global_position, null)
	lauf.pruefe(a.zeugen._streitet_ab.is_empty(), "Ohne Zeugen schweigt er")
	var saetze := _hoere()
	a.zeugen._streitet_ab = "fistus.unschuldig_messer"
	a.zeugen._rest = 0.1
	await Arena.warte(lauf, 0.3)
	lauf.pruefe([f, Texte.text("fistus.unschuldig_messer")] in saetze, "Dann sagt er es")
	_hoere_auf(saetze)
	await Arena.weg(a, lauf)


## L-ASO-11: Die Beleidigung passt zu dem, was man sieht.
func test_passende_beleidigung() -> void:
	var a := await _arena()
	var f := Spiel.fistus
	f.global_position = Vector3(0, 0.02, 0)
	var g := _gast(a, "meckerer", Vector3(0, 0, -5))
	await Arena.warte(lauf, 0.05)
	g.modell = "gast_01"
	g.figur.grundhaltung = "stehen"
	var alle := func(wer: Node3D) -> Array:
		var s := {}
		for i in 400:
			s[f.anquatschen.beleidigung(wer)] = true
		return s.keys()
	var immer := Texte.alle("beleidigung.jeder") + Texte.alle("beleidigung.outfit")
	lauf.pruefe(alle.call(g).all(func(t: String) -> bool: return t in immer), "Unauffällige hören nur, was immer passt")
	g.modell = "gast_11"
	g.figur.grundhaltung = "tanzen_1"
	g.sache = Sache.neu("flasche_radler")
	g.global_position = Vector3(0, 0, -1.3)
	var s: Array = alle.call(g)
	var k := Texte.alle("beleidigung.koerper")
	var b := Texte.alle("beleidigung.bier")
	lauf.pruefe(k[2] in s and k[4] in s and not k[0] in s and not k[1] in s and not k[3] in s, "Dick und Glatze, draußen ohne Discokugel")
	lauf.pruefe(b[0] in s and not b[1] in s and not b[2] in s and not b[3] in s, "Radler")
	lauf.pruefe(Texte.alle("beleidigung.mund").any(func(t: String) -> bool: return t in s) and Texte.alle("beleidigung.tanz").any(func(t: String) -> bool: return t in s), "Mundgeruch und Tanzstil")
	lauf.pruefe(not Texte.alle("beleidigung.musik").any(func(t: String) -> bool: return t in s), "Musikgeschmack nur im Club")
	g.sache = Sache.neu("becher")
	g.sache.strohhalm = true
	lauf.pruefe(b[2] in alle.call(g), "Bier mit Strohhalm")
	await Arena.weg(a, lauf)


## L-ASO-01: Wer Fistus irgendwohin pinkeln sieht, ist entsetzt, wer wegschaut, nicht
func test_entsetzt() -> void:
	var a := await _arena()
	Spiel.fistus.global_position = Vector3(0, 0.02, 0)
	var sieht := _gast(a, "meckerer", Vector3(0, 0, -4))
	var weg := _gast(a, "meckerer", Vector3(3, 0, -4), 0.0)
	await Arena.warte(lauf, 0.05)
	Ereignisse.schandtat.emit("pinkeln", Vector3.ZERO, null)
	lauf.pruefe(sieht.starrt > 1.5 and sieht.tut == Gast.Tut.ALLTAG, "Er starrt entsetzt herüber")
	lauf.pruefe(weg.starrt <= 0.0, "Der andere merkt nichts")
	await Arena.weg(a, lauf)
