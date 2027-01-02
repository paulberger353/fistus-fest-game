extends RefCounted
## Vorplatz: Tafeln, Tor, Klauen, Schlange, Türprüfung, Türsteher

var lauf: SceneTree


func _neu(pflicht := true) -> Zone:
	Spiel.zufall.seed = 3
	Spiel._setze_stand(Spielstand.new())
	Spiel.stand.dauerhaft.pflichtbier = pflicht
	Spiel.koerper.pegel = 40.0 if pflicht else 0.0
	Spiel.kampf = Kampfleitung.new()
	Spiel._prueft_angriffe = false
	var z: Zone = load("res://szenen/zone1_draussen.tscn").instantiate()
	lauf.root.add_child(z)
	await Arena.warte(lauf, 0.05)
	return z


func _weg(z: Zone) -> void:
	for aktion: String in Belegung.STANDARD:
		Input.action_release(aktion)
	z.queue_free()
	await lauf.process_frame
	await lauf.process_frame


## L-START-02, L-START-03: acht Tafeln nacheinander, das Tor hält bis zum Pflicht-Bier
func test_tafeln_und_tor() -> void:
	var tafeln := []
	var merke := func(t: String) -> void: tafeln.append(t)
	var saetze := []
	var hoere := func(t: String, _d: float) -> void: saetze.append(t)
	Ereignisse.tafel.connect(merke)
	Ereignisse.krawatte.connect(hoere)
	var z := await _neu(false)
	var f := Spiel.fistus
	await Arena.warte(lauf, 1.2)
	f.global_position = Vector3(-14, 0.02, -5)
	for i in 5:
		z.tor.nimm_treffer(Treffer.neu(f, "tritt", 10.0))
	lauf.pruefe(not z.tor.kaputt and Spiel.koerper.pegel == 0.0, "Ohne Bier hält das Tor, Pegel 0")
	var dauer := Werte.zahl("zonen", "hinterhof.tafel") + 0.1
	f.drehe(1.0, 0.0)
	await Arena.warte(lauf, dauer)
	await Arena.tippe(lauf, "vor")
	await Arena.warte(lauf, dauer)
	Input.action_press("vor")
	Input.action_press("rennen")
	f.global_position = Vector3(-15, 0.02, -6)
	f.rotation.y = 0.0
	await Arena.warte(lauf, 0.5)
	Input.action_release("vor")
	Input.action_release("rennen")
	await Arena.warte(lauf, dauer)
	for t: String in ["schlagen", "treten", "ausweichen"]:
		await Arena.tippe(lauf, t)
		await Arena.warte(lauf, dauer)
	lauf.pruefe(tafeln.size() == 7 and z.bier.aktiv, "Sieben Tafeln, dann steht das Bier da: %d" % tafeln.size())
	z.bier.benutze(f)
	await Arena.warte(lauf, dauer + 0.5)
	lauf.pruefe(Spiel.hand != null and Spiel.hand.pflicht, "Das Pflicht-Bier ist in der Hand")
	await Arena.tippe(lauf, "konsumieren")
	await Arena.warte(lauf, 6.0)
	lauf.pruefe(tafeln.size() == 9 and tafeln[8] == "", "Acht Tafeln, dann ist Ruhe: %d" % tafeln.size())
	for i in 8:
		lauf.pruefe(tafeln[i] == Texte.text("tafel.%d" % (i + 1)), "Tafel %d in der Reihe" % (i + 1))
	lauf.pruefe("{taste:treten}" in tafeln[4] and Einstellungen.taste_text("treten") in Texte.mit_tasten(tafeln[4]), "Tafel 5 nennt die eingestellte Taste")
	lauf.pruefe(absf(Spiel.koerper.pegel - 40.0) < 1.5, "Danach steht der Pegel bei 40: %.1f" % Spiel.koerper.pegel)
	lauf.pruefe(not saetze.is_empty(), "Die Krawatte spricht")
	for i in 3:
		z.tor.nimm_treffer(Treffer.neu(f, "tritt", 10.0))
	lauf.pruefe(z.tor.kaputt, "Jetzt bricht das Tor")
	await _weg(z)
	var tafeln_davor := tafeln.size()
	var saetze_davor := saetze.size()
	# Nach einer Niederlage ist das Bier getrunken: keine Tafeln, das Tor ist offen
	var bekannt: Array = Spiel.stand.dauerhaft.hinweise.duplicate()
	z = await _neu(true)
	Spiel.stand.dauerhaft.hinweise = bekannt
	await Arena.warte(lauf, 3.0)
	lauf.pruefe(tafeln.size() == tafeln_davor and saetze.size() == saetze_davor and z.tor == null, "Kein zweites Mal: %s" % [saetze.slice(saetze_davor)])
	Ereignisse.tafel.disconnect(merke)
	Ereignisse.krawatte.disconnect(hoere)
	await _weg(z)


## L-KLAU-02, L-KLAU-05: reißen in 0,4 s, geschlagen fliegt die Sache 0,9 s
func test_aus_der_hand() -> void:
	var a := await Arena.neu(lauf)
	Spiel.koerper.steht_still = true
	var g := Gast.neu("aengstlich")
	g.sache = Sache.neu("dose")
	g.position = Vector3(0, 0, -1.2)
	g.gesteuert = true
	a.add_child(g)
	Spiel.fistus.schaue_an(g.griffpunkt())
	await Arena.warte(lauf, 0.2)
	lauf.pruefe(Spiel.fistus.haende.ziel == g, "Der Gast ist im Blick")
	var taten := []
	var merke := func(art: String, _o: Vector3, _w: Node) -> void: taten.append(art)
	Ereignisse.schandtat.connect(merke)
	g.benutze(Spiel.fistus)
	await Arena.warte(lauf, 0.2)
	lauf.pruefe(Spiel.hand == null, "Nach 0,2 s noch nicht")
	await Arena.warte(lauf, 0.25)
	lauf.pruefe(Spiel.hand != null and Spiel.hand.art == "dose" and g.sache == null and "reissen" in taten, "Nach 0,4 s gehört die Dose Fistus")
	Spiel.hand = null
	g.sache = Sache.neu("dose")
	var t := Treffer.neu(Spiel.fistus, "leicht", 5.0)
	g.nimm_treffer(t.ziele(g))
	lauf.pruefe(g.sache == null, "Getroffen verliert er sie")
	var lose: Array = lauf.get_nodes_in_group("benutzbar").filter(func(n: Node) -> bool: return n is LoseSache)
	lauf.pruefe(lose.size() == 1 and absf(lose[0].flug - 0.9) < 0.05, "Sie fliegt 0,9 s")
	await Arena.warte(lauf, 0.5)
	lose[0].benutze(Spiel.fistus)
	await Arena.warte(lauf, 0.1)
	lauf.pruefe(Spiel.hand != null and Spiel.hand.art == "dose", "Im Flug gefangen")
	Ereignisse.schandtat.disconnect(merke)
	await Arena.weg(a, lauf)


## Meckerer meckern und folgen, Schläger greifen an, Ängstliche rennen weg
func test_gaestearten() -> void:
	var a := await Arena.neu(lauf)
	Spiel.koerper.steht_still = true
	a.ausgang = Vector3(20, 0, 20)
	var arten := {}
	Gast._karten.clear()
	for i in 20:
		var n := Gast.naechste_art()
		arten[n] = arten.get(n, 0) + 1
	lauf.pruefe(arten == {"meckerer": 10, "schlaeger": 5, "aengstlich": 5}, "Verteilung: %s" % [arten])
	var g := {}
	for n: String in ["meckerer", "schlaeger", "aengstlich"]:
		g[n] = Gast.neu(n)
		g[n].position = Vector3(g.size() * 2.0 - 4.0, 0, -4)
		a.add_child(g[n])
		g[n].beklaut("")
	lauf.pruefe(g.meckerer.tut == Gast.Tut.MECKERT and g.schlaeger.wuetend and g.aengstlich.tut == Gast.Tut.FLIEHT, "Jede Art reagiert anders")
	await Arena.warte(lauf, 3.2)
	lauf.pruefe(g.meckerer.tut == Gast.Tut.FOLGT, "Der Meckerer läuft hinterher")
	await Arena.warte(lauf, 2.1)
	lauf.pruefe(g.meckerer.tut == Gast.Tut.ALLTAG, "Dann hört er auf")
	await Arena.warte(lauf, 5.0)
	lauf.pruefe(not is_instance_valid(g.aengstlich), "Der Ängstliche ist weg")
	await Arena.weg(a, lauf)


## Liegende geben einmal etwas her
func test_durchsuchen() -> void:
	var a := await Arena.neu(lauf)
	Spiel.koerper.steht_still = true
	var funde := {}
	for i in 1000:
		var g := Gast.neu("meckerer")
		var s := g._fund()
		var name_ := "nichts" if s == null else (s.substanz() if s.voll() else "leer")
		if name_ == "joint":
			name_ = "droge"
		funde[name_] = funde.get(name_, 0) + 1
		g.free()
	lauf.pruefe(absi(funde.bier - 450) < 50 and absi(funde.leer - 200) < 45 and absi(funde.droge - 150) < 40 and absi(funde.nichts - 200) < 45, "Beute: %s" % [funde])
	await Arena.weg(a, lauf)


## L-ZONE-10 im Kleinen: drei Provokationen, dann Schlägerei und offene Tür, danach wieder zu
func test_aufhetzen() -> void:
	var z := await _neu()
	Spiel.koerper.steht_still = true
	await Arena.warte(lauf, 1.2)
	var s: Schlange = z.schlange
	lauf.pruefe(s.gaeste().size() == 12, "Zwölf in der Schlange: %d" % s.gaeste().size())
	lauf.pruefe(z.zaehle_gaeste() == 22 and z.sollzahl == int(Werte.zahl("zonen", "zone1.gaeste")) - 12, "Dazu die anderen: %d von %d" % [z.zaehle_gaeste(), z.sollzahl])
	s.provoziere(s.gaeste()[0])
	s.provoziere(s.gaeste()[1])
	lauf.pruefe(s.provokationen == 1, "Zu schnell hintereinander zählt nur einmal")
	for i in 2:
		s._seit = 100.0 if i == 1 else Werte.zahl("zonen", "aufhetzen.abstand")
		s.provoziere(s.gaeste()[2 + i])
	lauf.pruefe(s.lage == Schlange.Lage.GLEICH and not z.tuer.offen, "Nach der dritten geht es gleich los")
	await Arena.warte(lauf, Werte.zahl("zonen", "aufhetzen.beginn") + 0.1)
	lauf.pruefe(s.lage == Schlange.Lage.PRUEGELT and z.tuer.offen, "Die Tür ist frei")
	await Arena.warte(lauf, Werte.zahl("zonen", "aufhetzen.frei") + 0.1)
	lauf.pruefe(not z.tuer.offen and z.erwischt_zahl == 0, "Danach ist sie zu")
	lauf.pruefe(z.kante.kampf_laeuft == false, "Kein Kampf")
	await _weg(z)


## Prüfung: bestanden, erwischt, beim zweiten Mal Kampf
func test_pruefung() -> void:
	var z := await _neu()
	Spiel.koerper.steht_still = true
	Spiel.stand.dauerhaft.hinweise = ["pruefung", "hemd"]
	await Arena.warte(lauf, 1.2)
	z._stelle_dich_an()
	lauf.pruefe(z.pruefung == null, "Ohne Hawaiihemd keine Prüfung")
	await Arena.warte(lauf, 0.5)
	Spiel.stand.kleidung.append("hawaiihemd")
	z._stelle_dich_an()
	lauf.pruefe(z.pruefung != null and Spiel.fistus.in_pruefung, "Mit Hemd beginnt sie")
	for runde in 2:
		z.pruefung.zaehle_fehler()
		lauf.pruefe(z.lage == z.Lage.PRUEFUNG, "Ein Fehler ist noch frei")
		z.pruefung.zaehle_fehler()
		await Arena.warte(lauf, 1.0)
		if runde == 0:
			var zeit := 0
			while Spiel.szene and zeit < 600:
				await lauf.process_frame
				zeit += 1
			lauf.pruefe(Spiel.fistus.global_position.distance_to(z.start) < 0.5 and z.lage == z.Lage.VORPLATZ, "Beim ersten Mal steht er am Container")
			z._stelle_dich_an()
	lauf.pruefe(z.lage == z.Lage.KAMPF and z.kante.kampf_laeuft and z.strich.kampf_laeuft, "Beim zweiten Mal Kampf")
	await _weg(z)
	z = await _neu()
	Spiel.koerper.steht_still = true
	Spiel.stand.dauerhaft.hinweise = ["pruefung"]
	Spiel.stand.kleidung.append("hawaiihemd")
	await Arena.warte(lauf, 1.2)
	z._stelle_dich_an()
	for i in 1500:
		if z.pruefung == null:
			break
		z.pruefung.waage.neigung = 0.0
		if z.pruefung.wartet_auf_antwort():
			z.pruefung.antworte(z.pruefung.richtig)
		await lauf.physics_frame
	lauf.pruefe(z.tuer.offen and z.lage == z.Lage.OFFEN, "Drei richtige Antworten öffnen die Tür")
	await _weg(z)


## Die Waage kippt bei hohem Pegel schneller
func test_waage() -> void:
	lauf.pruefe(Gleichgewicht.staerke(0.0) < Gleichgewicht.staerke(50.0) and Gleichgewicht.staerke(50.0) < Gleichgewicht.staerke(100.0), "Mehr Pegel, mehr Schwung")
	Spiel.zufall.seed = 5
	var zeiten := []
	for pegel: float in [20.0, 90.0]:
		var ganz := 0.0
		for i in 40:
			var w := Gleichgewicht.new()
			while not w.schritt(1.0 / 60.0, pegel):
				ganz += 1.0 / 60.0
		zeiten.append(ganz / 40.0)
	lauf.pruefe(zeiten[0] > zeiten[1] * 1.15, "Ohne Hilfe fällt er: %.1f s und %.1f s" % zeiten)


## Kante trifft Strich, wenn Fistus im letzten Moment ausweicht. Beide teilen sich ein Leben.
func test_tuersteher() -> void:
	var z := await _neu()
	Spiel.koerper.steht_still = true
	await Arena.warte(lauf, 1.2)
	var f := Spiel.fistus
	f.global_position = Vector3(5, 0.02, -8)
	lauf.pruefe(z.gegner_name() == "", "Vorher kein Kampf")
	z.beginne_kampf()
	lauf.pruefe(z.gegner_name() == "tuersteher" and z.schlange.gesperrt, "Kampf läuft")
	var k: Kante = z.kante
	var s: Strich = z.strich
	k.pause = 99.0
	s.pause = 99.0
	k.global_position = Vector3(5, 0, -9.6)
	s.global_position = Vector3(6, 0, -8.6)
	await Arena.warte(lauf, 0.1)
	k.beginne("kante_schwinger")
	lauf.pruefe(s.klammert and f.bremse < 1.0, "Kai hängt am Bein")
	while not k.im_fenster():
		await lauf.physics_frame
	await Arena.tippe(lauf, "ausweichen")
	lauf.pruefe(not s.klammert and f.bremse == 1.0, "Im richtigen Moment kommt er los")
	await Arena.warte(lauf, 0.6)
	var soll := Werte.zahl("bosse", "tuersteher.leben") - Werte.zahl("bosse", "tuersteher.trick_schaden")
	lauf.pruefe(k.leben == soll and s.leben == soll, "Der Schwinger trifft Kai: %.0f und %.0f" % [k.leben, s.leben])
	lauf.pruefe(k.ist_offen() and s.ist_offen(), "Beide streiten sich")
	k.nimm_treffer(Treffer.neu(f, "leicht", 9999.0).ziele(k))
	lauf.pruefe(k.liegt and s.liegt and Spiel.stand.merker.tuersteher_besiegt and not z.tuer.verschlossen, "Beide liegen, die Tür ist frei")
	await _weg(z)


## Straße, Park und Lieferhof gehören zur Karte: Man kommt vom Vorplatz überall hin, aber nicht hinaus.
func test_viertel() -> void:
	var z := await _neu()
	var karte := z.netz.get_navigation_map()
	# Das Wegenetz entsteht im Hintergrund, auf schnellen Rechnern ist es nach dem ersten Schritt noch leer
	var bis := Time.get_ticks_msec() + 10000
	while NavigationServer3D.map_get_path(karte, Vector3(0, 0, 4), Vector3(0, 0, 6), true).is_empty() and Time.get_ticks_msec() < bis:
		await lauf.physics_frame
	for ort: Vector3 in [Vector3(-30, 0, 22), Vector3(30, 0, 22), Vector3(3, 0, 26.5), Vector3(27, 0, 8), Vector3(27, 0, -9), Vector3(-25, 0, 8), Vector3(-29, 0, 10)]:
		var weg := NavigationServer3D.map_get_path(karte, Vector3(0, 0, 4), ort, true)
		lauf.pruefe(not weg.is_empty() and Vector2(weg[-1].x - ort.x, weg[-1].z - ort.z).length() < 0.8, "Weg nach %s" % ort)
	for ort: Vector3 in [Vector3(-40, 0, 22), Vector3(40, 0, 22), Vector3(0, 0, 31), Vector3(37, 0, 0)]:
		var weg := NavigationServer3D.map_get_path(karte, Vector3(0, 0, 4), ort, true)
		lauf.pruefe(not weg.is_empty() and weg[-1].distance_to(ort) > 2.0, "Kein Weg hinaus nach %s" % ort)
	await Zonenlauf.weg(z, lauf)
