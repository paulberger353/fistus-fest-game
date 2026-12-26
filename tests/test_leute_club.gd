extends RefCounted
## Zeugen, Ärger der Security, Rauswurf ins Klo, Nachschub an Gästen

var lauf: SceneTree


func _club(nummer := 2) -> Zone:
	var z := await Zonenlauf.neu(lauf, nummer)
	Spiel.stand.dauerhaft.angriffe = ["flasche", "kopfnuss", "packen", "raserei"]
	Spiel.koerper.leben = 100.0
	return z


func _messer(k: Kaempfer) -> void:
	# Ohne Rasensprenger und Luftballon, die verschieben die Tat bis zum Ende der Einlage
	k.set_meta("einlage", true)
	var t := Treffer.neu(Spiel.fistus, "messer", 999.0).ziele(k)
	t.toetet = true
	k.nimm_treffer(t)


func _unterwegs(z: Zone, auftrag: String) -> Array:
	return z.wachen.filter(func(s: Variant) -> bool: return is_instance_valid(s) and not s.liegt and s.auftrag == auftrag)


## Alle Gäste weg, damit niemand dazwischenfunkt
func _leere(z: Zone) -> void:
	z.sollzahl = 0
	for k: Kaempfer in lauf.get_nodes_in_group("figuren"):
		if k is Gast and k.kennung.is_empty():
			k.queue_free()
	await Arena.warte(lauf, 0.05)


func _stelle(z: Zone, ort: Vector3, zu: Vector3, wuetend := false) -> Gast:
	var g := Gast.neu("meckerer")
	z.stelle_gast({"ort": ort, "blick": zu}, g)
	g.steht_fest = true
	if wuetend:
		g.werde_wuetend()
	return g


## L-GAST-08: Zeugen im Umkreis von 12 m fliehen, Gegner und Figuren mit Namen nicht, im Club kommen vier
func test_zeugen() -> void:
	var z := await _club()
	await _leere(z)
	var f := Spiel.fistus
	f.global_position = Vector3(3, 0.02, 4)
	var opfer := _stelle(z, Vector3(3, 0, 3), Vector3(3, 0, 0))
	var nah := _stelle(z, Vector3(3, 0, 8), Vector3(3, 0, 3))
	var weit := _stelle(z, Vector3(-11, 0, 3), Vector3(3, 0, 3))
	var weg := _stelle(z, Vector3(5, 0, 8), Vector3(5, 0, 14))
	var gegner := _stelle(z, Vector3(1, 0, 8), Vector3(3, 0, 3), true)
	await Arena.warte(lauf, 0.05)
	_messer(opfer)
	lauf.pruefe(opfer.tot and nah.tut == Gast.Tut.FLIEHT, "Wer es sieht, rennt weg")
	lauf.pruefe(weit.tut == Gast.Tut.ALLTAG and weg.tut == Gast.Tut.ALLTAG and gegner.wuetend and gegner.tut != Gast.Tut.FLIEHT, "Wer weit weg steht, wegschaut oder kämpft, bleibt")
	lauf.pruefe(is_instance_valid(z.runa) and z.runa.tut == Gast.Tut.ALLTAG, "Greta bleibt")
	lauf.pruefe(_unterwegs(z, "knueppel").size() == 4 and _unterwegs(z, "knueppel").all(func(s: Security) -> bool: return s.mit_stock and s.wuetend), "Vier mit Schlagstöcken: %d" % _unterwegs(z, "knueppel").size())
	await Zonenlauf.weg(z, lauf)


## L-GAST-08: In der großen Prügelei und gegen Albrecht bleiben alle, und der Ärger steht still.
func test_zeugen_bleiben() -> void:
	for boss: String in ["huckepack", "broesel"]:
		var z := await _club()
		z.starte_boss(boss, 1)
		await Zonenlauf.einmarsch_vorbei(lauf)
		await _leere(z)
		await Arena.warte(lauf, 0.1)
		var ort := Spiel.fistus.global_position
		var opfer := _stelle(z, ort + Vector3(0, 0, 2), ort)
		var nah := _stelle(z, ort + Vector3(2, 0, 2), ort + Vector3(0, 0, 2))
		await Arena.warte(lauf, 0.05)
		z.aerger.stand = 40.0
		_messer(opfer)
		await Arena.warte(lauf, 0.1)
		lauf.pruefe(opfer.tot and nah.tut != Gast.Tut.FLIEHT, "%s: Niemand flieht" % boss)
		lauf.pruefe(z.aerger.stand == 0.0 and z.aerger.trupp.is_empty(), "%s: Ärger still, Stand %.0f" % [boss, z.aerger.stand])
		await Zonenlauf.weg(z, lauf)


## L-GEGN-01: 30, 60 und 100 rufen einen, zwei und vier. Harmlose Taten bringen 3, andere 15.
func test_aerger() -> void:
	var z := await _club()
	await _leere(z)
	var a: Aerger = z.aerger
	Spiel.fistus.global_position = Vector3(3, 0.02, 4)
	for art: String in Aerger.HARMLOS:
		a.tat(art)
	lauf.pruefe(a.stand == 15.0 and a.trupp.is_empty(), "Fünf harmlose: %.0f" % a.stand)
	a.tat("klauen")
	lauf.pruefe(a.stand == 30.0 and _unterwegs(z, "meckern").size() == 1, "Bei 30 kommt einer")
	a.tat("zerstoeren")
	lauf.pruefe(a.stand == 45.0 and a.trupp.size() == 1, "Bei 45 bleibt es bei einem")
	a.tat("anpinkeln")
	lauf.pruefe(a.stand == 60.0 and _unterwegs(z, "rauswurf").size() == 2, "Bei 60 kommen zwei")
	for i in 5:
		a.tat("ko")
	lauf.pruefe(a.stand == 100.0 and _unterwegs(z, "knueppel").size() == 4, "Bei 100 kommen vier, mehr als 100 gibt es nicht")
	await Zonenlauf.weg(z, lauf)
	z = await _club()
	a = z.aerger
	a.tat("feuer")
	lauf.pruefe(a.stand == 30.0, "Feuer 30")
	a.stand = 0.0
	a.loese_auf()
	z.gepetzt(null, null)
	lauf.pruefe(a.stand == 30.0, "Petzen 30")
	a.stand = 0.0
	a.loese_auf()
	z.wachen[0].nimm_treffer(Treffer.neu(Spiel.fistus, "leicht", 2.0).ziele(z.wachen[0]))
	lauf.pruefe(a.stand == 60.0 and _unterwegs(z, "rauswurf").size() == 2, "Schlag gegen Security: %.0f, zwei kommen" % a.stand)
	await Zonenlauf.weg(z, lauf)


## L-GEGN-01: Nach 10 s Ruhe sinkt er um 1 je Sekunde, liegt die Gruppe, sofort um 3. Danach ruft erst die nächste Tat.
func test_aerger_sinkt() -> void:
	var z := await _club()
	await _leere(z)
	var a: Aerger = z.aerger
	a.erhoehe(20.0)
	await Arena.warte(lauf, 9.5)
	lauf.pruefe(a.stand == 20.0, "In den ersten 10 s bleibt er: %.1f" % a.stand)
	await Arena.warte(lauf, 5.5)
	lauf.pruefe(absf(a.stand - 15.0) < 0.2, "5 s später: %.1f" % a.stand)
	Spiel.fistus.global_position = Vector3(3, 0.02, 4)
	a.mindestens(60.0)
	for s: Security in a.trupp.duplicate():
		s.nimm_treffer(Treffer.neu(null, "schwer", 999.0))
	await Arena.warte(lauf, 5.0)
	lauf.pruefe(absf(a.stand - 45.0) < 0.6 and a.trupp.is_empty(), "Alle K. o., nach 5 s: %.1f" % a.stand)
	a.tat("klauen")
	lauf.pruefe(a.trupp.is_empty() and a.stand < 45.6, "In der Atempause ruft keine Tat jemanden")
	await Arena.warte(lauf, 15.5)
	a.mindestens(20.0)
	a.tat("klauen")
	lauf.pruefe(a.stand == 35.0 and a.trupp.size() == 1, "Die nächste Tat ruft eine neue Gruppe: %d bei %.1f" % [a.trupp.size(), a.stand])
	await Zonenlauf.weg(z, lauf)


## L-GEGN-01: Das K. o. des Letzten ruft nicht gleich die nächste Gruppe, auch nicht vor Zeugen.
func test_aerger_atempause() -> void:
	var z := await _club()
	await _leere(z)
	var a: Aerger = z.aerger
	var f := Spiel.fistus
	f.global_position = Vector3(3, 0.02, 4)
	_stelle(z, Vector3(3, 0, 7), Vector3(3, 0, 0)).gesteuert = true
	a.mindestens(100.0)
	var leute := a.trupp.duplicate()
	for i in leute.size():
		var s: Security = leute[i]
		s.global_position = Vector3(2.2 + i * 0.5, 0, 2.6)
		f.schaue_an(s.mitte())
		await lauf.physics_frame
		s.nimm_treffer(Treffer.neu(f, "schwer", 999.0).ziele(s))
	await Arena.warte(lauf, 1.0)
	lauf.pruefe(leute.all(func(s: Security) -> bool: return s.liegt) and a.trupp.is_empty(), "Vier liegen, unterwegs sind %d" % a.trupp.size())
	await Arena.warte(lauf, 17.0)
	a.tat("klauen")
	lauf.pruefe(a.trupp.is_empty(), "Kurz vor Ende der Atempause kommt noch niemand")
	await Arena.warte(lauf, 3.0)
	a.mindestens(60.0)
	lauf.pruefe(a.trupp.size() == 2, "Danach wieder")
	await Zonenlauf.weg(z, lauf)


## L-GEGN-01: Der eine kommt, meckert, bleibt 8 s und geht wieder. Wer weit genug rennt, hängt sie ab.
func test_meckerer_und_abhaengen() -> void:
	var z := await _club()
	await _leere(z)
	var a: Aerger = z.aerger
	Spiel.fistus.global_position = Vector3(-6, 0.02, 6)
	var saetze := []
	var ohr := func(wer: Node3D, text: String, _d: float) -> void:
		if wer is Security:
			saetze.append(text)
	Ereignisse.sprechblase.connect(ohr)
	a.erhoehe(30.0)
	var s: Security = a.trupp[0]
	await Arena.warte(lauf, 5.0)
	lauf.pruefe(saetze.any(func(t: String) -> bool: return t in Texte.alle("security.meckern")) and s.abstand(Spiel.fistus) < 2.2, "Er steht neben ihm und meckert, %.1f m" % s.abstand(Spiel.fistus))
	lauf.pruefe(s.auftrag == "meckern" and not s.wuetend, "Er kämpft nicht")
	await Arena.warte(lauf, 6.5)
	lauf.pruefe(s.auftrag.is_empty() and a.trupp.is_empty(), "Nach 8 s geht er")
	a.mindestens(60.0)
	Spiel.fistus.global_position = Vector3(22, 0.02, 0)
	for w: Security in a.trupp:
		w._weit_weg = 5.9
		w.global_position = Vector3(-13, 0, 9)
	await Arena.warte(lauf, 0.5)
	lauf.pruefe(a.trupp.is_empty() and Texte.text("security.abgehaengt") in saetze and a.stand < 60.0, "Abgehängt, Stand %.1f" % a.stand)
	Ereignisse.sprechblase.disconnect(ohr)
	await Zonenlauf.weg(z, lauf)


func _griff(z: Zone) -> Rauswurf:
	await _leere(z)
	Spiel.fistus.global_position = Vector3(0, 0.02, 6)
	z.aerger.mindestens(60.0)
	var n := 0
	while z.rauswurf == null and n < 1200:
		Spiel.fistus.schutz_zeit = 0.0
		await lauf.physics_frame
		n += 1
	return z.rauswurf


## L-GEGN-05: Ohne Gegenwehr endet er im Klo: Leben −10, Pegel −10, Sache weg, Ärger 0, kein Neustart
func test_rauswurf() -> void:
	var z := await _club()
	var r := await _griff(z)
	lauf.pruefe(r != null and Spiel.fistus.gehalten, "Zwei packen ihn")
	if r == null:
		await Zonenlauf.weg(z, lauf)
		return
	Spiel.koerper.leben = 60.0
	Spiel.koerper.pegel = 50.0
	Spiel.hand = Sache.neu("dose")
	var dreh := Spiel.fistus.rotation.y
	Spiel.fistus.drehe(0.5, 0.0)
	lauf.pruefe(not is_equal_approx(dreh, Spiel.fistus.rotation.y), "Umsehen geht")
	await lauf.process_frame
	var balken: Array = z.anzeige._oben.get_children().filter(func(n: Node) -> bool: return n is Losreissen and n.visible)
	lauf.pruefe(balken.size() == 1, "Der Balken ist zu sehen")
	var dauer := 0.0
	while is_instance_valid(r) and r._im_klo < 0.0 and dauer < 30.0:
		await lauf.physics_frame
		dauer += 1.0 / 60.0
	lauf.pruefe(dauer > 11.0 and dauer < 17.0 and Spiel.fistus.global_position.distance_to(z.klo_ziel()) < 0.6, "Nach %.1f s vor dem Klo" % dauer)
	await Arena.warte(lauf, 3.2)
	lauf.pruefe(Spiel.fistus.figur.position.y == 0.0 and absf(Spiel.fistus.global_position.y) < 0.1, "Er steht wieder am Boden")
	lauf.pruefe(z.rauswurf == null and not Spiel.fistus.gehalten and Spiel.zone == z, "Danach geht es weiter, ohne Neustart")
	lauf.pruefe(Spiel.koerper.leben == 50.0 and absf(Spiel.koerper.pegel - 40.0) < 0.5 and Spiel.hand == null and z.aerger.stand == 0.0, "Leben %.0f, Pegel %.0f, Ärger %.0f" % [Spiel.koerper.leben, Spiel.koerper.pegel, z.aerger.stand])
	await Zonenlauf.weg(z, lauf)


## L-GEGN-05: Das Leben fällt dabei nie unter 5.
func test_rauswurf_laesst_leben() -> void:
	for p: Array in [[9.0, 5.0], [3.0, 3.0]]:
		var z := await _club()
		var r := await _griff(z)
		r._ins_klo()
		Spiel.koerper.leben = p[0]
		await Arena.warte(lauf, 3.2)
		lauf.pruefe(Spiel.koerper.leben == p[1], "Aus %.0f werden %.0f" % [p[0], Spiel.koerper.leben])
		await Zonenlauf.weg(z, lauf)


## L-GEGN-05: Mit fünf Drücken je Sekunde ist er nach etwa 4 s frei, beide taumeln 1 s.
func test_losreissen() -> void:
	var z := await _club()
	var r := await _griff(z)
	var beide := r.traeger.duplicate()
	var n := 0
	while z.rauswurf != null and n < 600:
		if n % 12 == 0:
			Input.action_press("ausweichen")
		elif n % 12 == 6:
			Input.action_release("ausweichen")
		await lauf.physics_frame
		n += 1
	Input.action_release("ausweichen")
	lauf.pruefe(n > 180 and n < 270, "Frei nach %.1f s" % (n / 60.0))
	lauf.pruefe(not Spiel.fistus.gehalten and beide.all(func(s: Security) -> bool: return s.taumel_zeit > 0.9), "Beide taumeln")
	await Zonenlauf.weg(z, lauf)


## L-GEGN-05: Liegt einer der beiden, ist Fistus frei. Der andere allein schlägt nur zu.
func test_einer_allein() -> void:
	var z := await _club()
	var r := await _griff(z)
	await Arena.warte(lauf, 2.0)
	var uebrig: Security = r.traeger[1]
	r.traeger[0].nimm_treffer(Treffer.neu(null, "schwer", 999.0))
	await Arena.warte(lauf, 0.2)
	lauf.pruefe(z.rauswurf == null and not Spiel.fistus.gehalten, "Er ist frei")
	lauf.pruefe(uebrig.wuetend and uebrig.waehle_angriff(1.0) == "security_schlag", "Allein: %s" % uebrig.waehle_angriff(1.0))
	await Zonenlauf.weg(z, lauf)


## L-GEGN-05: Steigt der Ärger beim Tragen auf 100, kommen zwei mit Schlagstock dazu.
func test_verstaerkung() -> void:
	var z := await _club()
	var r := await _griff(z)
	await Arena.warte(lauf, 1.0)
	z.aerger.mindestens(100.0)
	lauf.pruefe(z.rauswurf == r and _unterwegs(z, "rauswurf").size() == 2 and _unterwegs(z, "knueppel").size() == 2, "Zwei tragen weiter, zwei kommen dazu")
	await Zonenlauf.weg(z, lauf)


## L-KLAU-07, L-GEGN-01: Wer im Club petzt, rennt zur nächsten Security, dann steigt der Ärger um 30.
func test_petzen_im_club() -> void:
	var z := await _club()
	await _leere(z)
	Spiel.fistus.global_position = Vector3(10, 0.02, 2)
	var g := Gast.neu("aengstlich")
	z.stelle_gast({"ort": Vector3(-5, 0, 4), "blick": Vector3(0, 0, 4)}, g)
	g.petze()
	await Arena.warte(lauf, 3.0)
	lauf.pruefe(z.aerger.stand == 30.0 and g.tut == Gast.Tut.ALLTAG, "Ärger %.0f" % z.aerger.stand)
	await Zonenlauf.weg(z, lauf)


## L-GAST-07: Nach zehn umgehauenen Gästen sind in 100 s wieder alle da, Figuren mit Namen nicht.
func test_nachschub() -> void:
	var z := await _club()
	Spiel.fistus.global_position = Vector3(20, 0.02, 3.5)
	var weg := lauf.get_nodes_in_group("figuren").filter(func(k: Kaempfer) -> bool: return k is Gast and k.kennung.is_empty() and not k.has_meta("menge")).slice(0, 10)
	for g: Gast in weg:
		g.nimm_treffer(Treffer.neu(null, "schwer", 999.0))
	z.vivi.nimm_treffer(Treffer.neu(null, "schwer", 999.0))
	lauf.pruefe(z.zaehle_gaeste() == z.sollzahl - 10, "Zehn fehlen: %d" % z.zaehle_gaeste())
	await Arena.warte(lauf, 100.0)
	lauf.pruefe(z.zaehle_gaeste() >= z.sollzahl, "Nach 100 s: %d von %d" % [z.zaehle_gaeste(), z.sollzahl])
	var vivis := lauf.get_nodes_in_group("figuren").filter(func(k: Kaempfer) -> bool: return k is Gast and k.kennung == "vivi" and not k.liegt and k.tut != Gast.Tut.GEHT)
	lauf.pruefe(vivis.is_empty(), "Vivi kommt nicht wieder")
	await Zonenlauf.weg(z, lauf)


## Kapitel 12, dichte Menge: höchstens acht näher als 3 m werden echte Gäste, ab 5 m gehen Unberührte zurück.
func test_mengentausch() -> void:
	var z := await _club()
	Spiel.stand.dauerhaft.pruegelei_ausgeloest = false
	var t: Mengentausch = z.tausch
	var f := Spiel.fistus
	f.global_position = Vector3(0, 0.02, -3)
	await Arena.warte(lauf, 1.5)
	lauf.pruefe(t.da.size() == 8 and t.da.values().all(func(g: Gast) -> bool: return g.abstand(f) < 3.2), "Acht getauscht: %d" % t.da.size())
	lauf.pruefe(t.da.values().all(func(g: Gast) -> bool: return g.abstand(f) > 0.55), "Alle halten 0,6 m Abstand")
	lauf.pruefe(t.da.keys().all(func(i: int) -> bool: return t.da[i].ton_farbe == Gast.HEMDEN[z.menge.hemd(i)]), "Gleiche Hemdfarbe")
	lauf.pruefe(z.zaehle_gaeste() == z.sollzahl, "Sie zählen nicht zur Sollzahl: %d" % z.zaehle_gaeste())
	var arten := {"meckerer": 0, "schlaeger": 0, "aengstlich": 0}
	for i in z.menge.anzahl():
		arten[Gast.aus_menge_art(z.menge.modell(i))] += 100.0 / z.menge.anzahl()
	lauf.pruefe(absf(arten.meckerer - 50.0) < 4.0 and absf(arten.schlaeger - 25.0) < 4.0 and absf(arten.aengstlich - 25.0) < 4.0, "Mischung der Arten: %s" % arten)
	var geschlagen: Gast = t.da.values()[0]
	var platz: int = t.da.keys()[0]
	var ausgelacht: Gast = t.da.values()[1]
	geschlagen.nimm_treffer(Treffer.neu(null, "schwer", 999.0))
	Lachzeichen.gib(ausgelacht)
	await Arena.warte(lauf, 0.2)
	var uebrige := t.da.values().filter(func(g: Gast) -> bool: return g != geschlagen and g != ausgelacht)
	f.global_position = Vector3(12, 0.02, 6)
	f.rotation.y = PI
	await Arena.warte(lauf, 0.5)
	lauf.pruefe(t.da.is_empty() and uebrige.all(func(g: Variant) -> bool: return not is_instance_valid(g)), "Unberührte sind wieder in der Menge")
	lauf.pruefe(is_instance_valid(geschlagen) and is_instance_valid(ausgelacht) and not ausgelacht.has_meta("menge") and Lachzeichen.traegt(ausgelacht), "Wer liegt oder ausgelacht hat, bleibt ein Gast")
	geschlagen.queue_free()
	await Arena.warte(lauf, 0.3)
	lauf.pruefe(not t._luecken.has(platz) and not z.menge._weg.has(platz), "Die Lücke schließt sich, wo er nicht hinsieht")
	await Zonenlauf.weg(z, lauf)


## Kapitel 12, dichte Menge: Der Tausch kostet je Figur nicht mehr als ein halbes Bild.
func test_tausch_dauer() -> void:
	var z := await _club()
	await _leere(z)
	var dauern := []
	for i in 24:
		var vorher := Time.get_ticks_usec()
		z.tausch._hole(i, Spiel.fistus)
		dauern.append((Time.get_ticks_usec() - vorher) / 1000.0)
	dauern.sort()
	lauf.pruefe(dauern[12] < 8.0, "Ein Tausch dauert %.1f ms" % dauern[12])
	await Zonenlauf.weg(z, lauf)


## Kapitel 21: Sprechblasen sind im Bild zu sehen, über dem Kopf, am Rand und bei Fistus selbst.
func test_blasen_im_bild() -> void:
	var z := await _club()
	await _leere(z)
	var f := Spiel.fistus
	f.global_position = Vector3(3, 0.02, 6)
	f.rotation.y = 0.0
	var vorn := _stelle(z, Vector3(3, 0, 3), Vector3(3, 0, 6))
	var hinten := _stelle(z, Vector3(3, 0, 9), Vector3(3, 0, 6))
	await Arena.warte(lauf, 0.1)
	z.anzeige.blasen.leere()
	vorn.sagt("Vorn")
	hinten.sagt("Hinten")
	f.sagt("Selbst")
	await lauf.process_frame
	await lauf.process_frame
	var b := z.anzeige.blasen
	var bild := Rect2(Vector2.ZERO, lauf.root.get_visible_rect().size)
	lauf.pruefe(b.size == bild.size, "Die Fläche füllt das Bild: %s" % b.size)
	lauf.pruefe(b._fremde.size() == 2 and b._fremde.all(func(e: Dictionary) -> bool: return bild.encloses(e.feld.get_global_rect())), "Beide im Bild")
	lauf.pruefe(b._eigene.visible and bild.encloses(b._eigene.get_global_rect()), "Seine eigene auch")
	await Zonenlauf.weg(z, lauf)


## Kapitel 23: Die Bewegungen der Leute sind geladen und so lang wie in der Tabelle, Schleifen laufen durch.
func test_bewegungen() -> void:
	var soll := {"schnorren": 1.5, "beleidigen": 1.2, "groelen": 2.5, "getragen_werden": -1.0, "niederlage_2": 5.0, "panik": -0.7, "petzen": 1.5, "angeekelt": 1.2,
		"auslachen": -2.0, "huepfen": -1.0, "entsorgen_2a": 5.0, "entsorgen_2b": 5.0, "griff_und_wurf": 1.8}
	for n: String in soll:
		lauf.pruefe(Bewegungen.gibt_es(n) and absf(Bewegungen.laenge(n) - absf(soll[n])) < 0.02, "%s: %.2f s" % [n, Bewegungen.laenge(n) if Bewegungen.gibt_es(n) else 0.0])
		lauf.pruefe((Bewegungen._roh[n].loop_mode == Animation.LOOP_LINEAR) == (soll[n] < 0.0), "%s als Schleife" % n)


## L-GEGN-05: Getragen strampelt er waagerecht, beim Losreißen doppelt so schnell, im Klo hängt er kopfüber.
func test_rauswurf_haltung() -> void:
	var z := await _club()
	var r := await _griff(z)
	while not r._zu_zweit:
		await lauf.physics_frame
	await Arena.warte(lauf, 0.3)
	var g := Spiel.fistus.figur
	lauf.pruefe(g.unten.current_animation.begins_with("getragen_werden") and g.unten.speed_scale == 1.0, "Getragen: %s" % g.unten.current_animation)
	await Arena.tippe(lauf, "ausweichen")
	await lauf.physics_frame
	lauf.pruefe(g.unten.speed_scale == 2.0, "Er zappelt schneller")
	r._ins_klo()
	await Arena.warte(lauf, 0.5)
	lauf.pruefe(g.unten.current_animation.begins_with("niederlage_2") and r.traeger[0].figur.unten.current_animation.begins_with("entsorgen_2a") and r.traeger[1].figur.unten.current_animation.begins_with("entsorgen_2b"), "Kopfüber, jeder hält ein Bein")
	await Arena.warte(lauf, 3.0)
	lauf.pruefe(r.is_queued_for_deletion() if is_instance_valid(r) else true, "Vorbei")
	await Zonenlauf.weg(z, lauf)


## Von selbst würde eine Figur erst ab 60 m einfacher. In der vollen Prügelei wären das über 350.000 Dreiecke im Bild.
func test_leute_werden_in_der_ferne_einfach() -> void:
	var alle: Array = range(1, 15).map(func(i: int) -> String: return "security_%d" % i) + ["albrecht", "albrecht_riss"] + range(1, 25).map(func(i: int) -> String: return "gast_%02d" % i)
	for n: String in alle:
		var s: Node = load("res://modelle/%s.glb" % n).instantiate()
		for m: MeshInstance3D in s.find_children("*", "MeshInstance3D", true, false):
			if m.skin == null:
				continue
			var stufen: Array = RenderingServer.mesh_get_surface(m.mesh.get_rid(), 0).get("lods", [])
			lauf.pruefe(not stufen.is_empty() and stufen[0].edge_length * Netzstufen.JE_KANTE < 8.5, "%s: einfacher ab %.0f m" % [n, stufen[0].edge_length * Netzstufen.JE_KANTE if stufen else INF])
		s.free()
