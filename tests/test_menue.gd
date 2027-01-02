extends RefCounted
## Hauptmenü, Pausenmenü, Einstellungen, Eröffnung (L-ALLG-01, L-MENU-05, L-MENU-07)

var lauf: SceneTree


func _knoepfe(an: Node) -> Array[Button]:
	var liste: Array[Button] = []
	for b in an.find_children("*", "Button", true, false):
		if not b.is_queued_for_deletion():
			liste.append(b)
	return liste


func _druecke(an: Node, name_: String) -> void:
	for b in _knoepfe(an):
		if b.text.begins_with(Texte.text(name_)):
			b.pressed.emit()
			await lauf.process_frame
			await lauf.process_frame
			return
	lauf.pruefe(false, "Knopf fehlt: " + Texte.text(name_))


func _beschriftungen(an: Node) -> Array:
	return _knoepfe(an).map(func(b: Button) -> String: return b.text)


func _menue() -> Menue:
	var m: Menue = load("res://szenen/menue.tscn").instantiate()
	lauf.root.add_child(m)
	await lauf.process_frame
	return m


func _taste(code: int, an := true) -> void:
	var e := InputEventKey.new()
	e.physical_keycode = code as Key
	e.keycode = code as Key
	e.pressed = an
	Input.parse_input_event(e)
	Input.flush_buffered_events()
	await lauf.process_frame


func _weg(m: Node) -> void:
	m.queue_free()
	await lauf.process_frame
	await lauf.process_frame


## L-ALLG-01: Kein Punkt für Mehrspieler im Menü, keine Netzwerkklasse im Code
func test_ohne_netz() -> void:
	var verboten := RegEx.create_from_string("\\b(HTTPRequest|HTTPClient|StreamPeerTCP|StreamPeerTLS|PacketPeer\\w*|TCPServer|UDPServer|WebSocket\\w*|WebRTC\\w*|ENet\\w*|MultiplayerAPI|MultiplayerPeer|SceneMultiplayer|MultiplayerSpawner|MultiplayerSynchronizer|UPNP|IP\\.|@rpc)")
	var gefunden := []
	var ordner := ["res://skripte", "res://szenen"]
	var dateien := 0
	while not ordner.is_empty():
		var o: String = ordner.pop_back()
		for u in DirAccess.get_directories_at(o):
			ordner.append(o + "/" + u)
		for d in DirAccess.get_files_at(o):
			if d.ends_with(".gd") or d.ends_with(".tscn"):
				dateien += 1
				if verboten.search(FileAccess.get_file_as_string(o + "/" + d)):
					gefunden.append(d)
	lauf.pruefe(dateien > 50 and gefunden.is_empty(), "Netzwerk im Code: %s" % [gefunden])
	var m := await _menue()
	for t: String in _beschriftungen(m):
		lauf.pruefe(not t.to_lower().contains("spieler") and not t.to_lower().contains("online"), "Kein Mehrspieler: " + t)
	await _weg(m)


## „Weitersaufen" gibt es nur mit Spielstand, „Neu anfangen" fragt dann nach.
func test_hauptmenue() -> void:
	Spiel.schreibt = true
	Spiel.loesche_stand()
	# Wer die Abrechnung kennt, dürfte auch eine Zone aussuchen
	Spiel._gesehen.erase("abrechnung")
	var m := await _menue()
	lauf.pruefe(_beschriftungen(m) == [Texte.text("menue.neu"), Texte.text("menue.einstellungen"), Texte.text("menue.lizenzen"), Texte.text("menue.beenden")], "Ohne Spielstand vier Punkte: %s" % [_beschriftungen(m)])
	Spiel.setze_uebungsstand(2)
	Spiel.speichere()
	m.zeige_haupt()
	await lauf.process_frame
	await lauf.process_frame
	lauf.pruefe(_beschriftungen(m).size() == 5 and _beschriftungen(m)[0] == Texte.text("menue.weiter"), "Mit Spielstand geht es weiter")
	await _druecke(m, "menue.neu")
	lauf.pruefe(_beschriftungen(m) == [Texte.text("menue.ja"), Texte.text("menue.nein")], "Neu anfangen fragt nach")
	lauf.pruefe(lauf.root.gui_get_focus_owner().text == Texte.text("menue.nein"), "Vorgewählt ist Nein")
	await _druecke(m, "menue.nein")
	lauf.pruefe(_beschriftungen(m).size() == 5 and Spiel.lies_stand(), "Nein ändert nichts")
	await _taste(KEY_DOWN)
	await _taste(KEY_DOWN, false)
	lauf.pruefe(lauf.root.gui_get_focus_owner().text == Texte.text("menue.neu"), "Pfeiltasten gehen durch die Liste")
	Speicher.schreibe(Spiel.ordner + "spielstand.json", "{\"version\": -5}")
	Speicher.schreibe(Spiel.ordner + "spielstand.json", "{\"version\": -5}")
	m.zeige_haupt()
	await lauf.process_frame
	await lauf.process_frame
	var texte := m.find_children("*", "Label", true, false).map(func(l: Label) -> String: return l.text)
	lauf.pruefe(Texte.text("menue.alt") in texte and _beschriftungen(m).size() == 4, "Alter Spielstand wird erklärt")
	Spiel.loesche_stand()
	await _weg(m)


## Zonenauswahl: erst nach dem Durchspielen, mit Rückfrage, Esc geht zurück, danach steht der passende Stand
## Kapitel 19: Nach dem Warnhinweis steht das Titelbild mindestens 1,5 s über dem ganzen Bild, so lange löst nichts aus
func test_titelbild() -> void:
	var m := await _menue()
	m.zeige_titelbild()
	await lauf.process_frame
	await lauf.process_frame
	var b: TextureRect = m.get_child(m.get_child_count() - 1)
	lauf.pruefe(b.texture.resource_path.ends_with("titelbild.png") and b.get_global_rect().is_equal_approx(m.get_global_rect()), "Das Titelbild füllt das Bild")
	lauf.pruefe(lauf.root.gui_get_focus_owner() == null, "Kein Knopf ist gewählt, solange es steht")
	await Arena.warte(lauf, 1.5)
	lauf.pruefe(b.modulate.a == 1.0 and b.mouse_filter == Control.MOUSE_FILTER_STOP, "Nach 1,5 s steht es noch")
	await Arena.warte(lauf, 1.2)
	lauf.pruefe(not is_instance_valid(b), "Danach ist es weg")
	lauf.pruefe(lauf.root.gui_get_focus_owner() is Button, "Ein Knopf ist gewählt")
	await _weg(m)


func test_zonenauswahl() -> void:
	Spiel.schreibt = true
	Spiel.loesche_stand()
	Spiel._gesehen.erase("abrechnung")
	var m := await _menue()
	lauf.pruefe(not Texte.text("menue.zonen") in _beschriftungen(m), "Vor dem Ende gibt es keine Auswahl")
	Spiel.merke_gesehen("abrechnung")
	m.zeige_haupt()
	await lauf.process_frame
	await lauf.process_frame
	lauf.pruefe(Texte.text("menue.zonen") in _beschriftungen(m), "Nach dem Durchspielen schon")
	await _druecke(m, "menue.zonen")
	for i in 4:
		lauf.pruefe(Texte.text("zone.%d" % (i + 1)) in _beschriftungen(m), "Zone %d steht da" % (i + 1))
	await _taste(KEY_ESCAPE)
	await _taste(KEY_ESCAPE, false)
	lauf.pruefe(Texte.text("menue.beenden") in _beschriftungen(m), "Esc führt zurück ins Hauptmenü")
	Spiel.setze_uebungsstand(2)
	Spiel.speichere()
	await _druecke(m, "menue.zonen")
	await _druecke(m, "zone.3")
	lauf.pruefe(_beschriftungen(m) == [Texte.text("menue.ja"), Texte.text("menue.nein")], "Mit Spielstand fragt sie nach")
	await _druecke(m, "menue.nein")
	lauf.pruefe(Texte.text("zone.3") in _beschriftungen(m) and Spiel.lies_stand(), "Nein führt zurück zur Auswahl")
	Spiel.loesche_stand()
	Spiel._gesehen.erase("abrechnung")
	await _weg(m)


## Der Stand aus der Auswahl: alles gelernt, passend irre, und er lässt sich laden
func test_zone_starten() -> void:
	Spiel.schreibt = true
	for nummer: int in [1, 2, 3, 4]:
		Spiel.bereite_zone(nummer)
		lauf.pruefe(Spiel.stand.zone == nummer and Spiel.koerper.zone == nummer and Spiel.kann("packen") and Spiel.kann("flasche") and Spiel.kann("kopfnuss"), "Zone %d mit allen Griffen" % nummer)
		lauf.pruefe(Spiel.stand.dauerhaft.messer == (nummer > 2), "Zone %d: das Messer gibt es seit dem Club" % nummer)
		lauf.pruefe(maxi(Spiel.koerper.stufe(), 1) == nummer, "Zone %d beginnt in Stufe %d, ist: %d" % [nummer, nummer, Spiel.koerper.stufe()])
		lauf.pruefe(nummer == 1 or Spiel.stand.dauerhaft.pflichtbier and Spiel.koerper.pegel >= 40.0, "Zone %d: Bier ist drin" % nummer)
	Spiel.setze_uebungsstand(1)


## L-MENU-02: Er liegt da, alle 16 bis 24 s regt er sich
func test_titelraum() -> void:
	var t := Titelraum.new()
	lauf.root.add_child(t)
	await lauf.process_frame
	var f: Figur = t._fistus
	lauf.pruefe(f.grundhaltung == "liegen_sofa" and f.global_basis.y.y < 0.1 and f.mimik.starrt, "Fistus liegt mit offenen Augen")
	var vorher := t.regungen
	for i in 60 * 60:
		t._bewege(1.0 / 60.0)
	lauf.pruefe(t.regungen - vorher >= 2 and t.regungen - vorher <= 4, "In 60 s regt er sich zwei- bis viermal: %d" % (t.regungen - vorher))
	var auge := t._kamera.position
	var weit := 0.0
	for i in 1200:
		t._bewege(1.0 / 60.0)
		weit = maxf(weit, auge.distance_to(t._kamera.position))
	lauf.pruefe(weit < 0.05, "Die Kamera wiegt sich nur leicht: %.3f" % weit)
	await _weg(t)


## L-MENU-05: Jeder Punkt wirkt sofort und gilt nach dem Schließen weiter.
func test_einstellungen() -> void:
	Einstellungen.werte = Einstellungen.STANDARD.duplicate()
	Einstellungen.standard_tasten()
	var s := Einstellungsseite.new()
	lauf.root.add_child(s)
	await lauf.process_frame
	s.find_child("musik", true, false).value = 0.4
	s.find_child("geraeusche", true, false).value = 0.0
	s.find_child("maus", true, false).value = 2.0
	lauf.pruefe(Einstellungen.werte.musik == 0.4 and AudioServer.is_bus_mute(AudioServer.get_bus_index("Geraeusche")), "Regler wirken sofort")
	await _druecke(s, "menue.rennen")
	await _druecke(s, "menue.grafik")
	await _druecke(s, "menue.aufloesung")
	await _druecke(s, "menue.bildmodus")
	var soll := {"rennen_umschalten": true, "grafikstufe": "hoch", "bildmodus": "maximiert", "aufloesung": "1600x900", "maus": 2.0}
	for n: String in soll:
		lauf.pruefe(Einstellungen.werte[n] == soll[n], "%s ist %s" % [n, Einstellungen.werte[n]])
	await _druecke(s, "menue.zurueck")
	Einstellungen.werte = Einstellungen.STANDARD.duplicate()
	Einstellungen.lade()
	for n: String in soll:
		lauf.pruefe(Einstellungen.werte[n] == soll[n], "Nach dem Neustart: %s" % n)
	Einstellungen.werte = Einstellungen.STANDARD.duplicate()
	Einstellungen.wende_an()
	Einstellungen.speichere()


## L-MENU-05: Maus, Rennen und Grafikstufe ändern wirklich etwas im Spiel
func test_einstellungen_wirken() -> void:
	var a := await Arena.neu(lauf)
	Spiel.koerper.steht_still = true
	var f := Spiel.fistus
	Einstellungen.werte = Einstellungen.STANDARD.duplicate()
	var weite := []
	for m: float in [1.0, 2.0]:
		Einstellungen.setze("maus", m)
		var vorher := f.rotation.y
		var e := InputEventMouseMotion.new()
		e.screen_relative = Vector2(100, 0)
		f._input(e)
		weite.append(absf(angle_difference(vorher, f.rotation.y)))
	lauf.pruefe(weite[0] > 0.0 and is_equal_approx(weite[1], weite[0] * 2.0), "Doppelte Maus dreht doppelt so weit: %s" % [weite])
	for umschalten: bool in [false, true]:
		Einstellungen.setze("rennen_umschalten", umschalten)
		Input.action_press("vor")
		await Arena.warte(lauf, 0.2)
		await Arena.tippe(lauf, "rennen")
		await Arena.warte(lauf, 0.3)
		lauf.pruefe(f._rennt == umschalten, "Nach kurzem Tippen rennt er %s" % ("weiter" if umschalten else "nicht"))
		Input.action_release("vor")
		await Arena.warte(lauf, 0.2)
	await Arena.weg(a, lauf)
	var z := await Zonenlauf.neu(lauf, 2)
	var bild := z.get_viewport()
	for stufe: String in ["niedrig", "mittel", "hoch"]:
		Einstellungen.setze("grafikstufe", stufe)
		var w: Dictionary = Grafikstufe.WERTE[stufe]
		lauf.pruefe(z.umwelt.volumetric_fog_enabled == w.nebel and z.umwelt.ssao_enabled == w.ssao and bild.msaa_3d == w.msaa and is_equal_approx(bild.scaling_3d_scale, w.aufloesung * Einstellungen.bildfaktor()), "Stufe %s wirkt sofort" % stufe)
	Einstellungen.werte = Einstellungen.STANDARD.duplicate()
	Einstellungen.wende_an()
	bild.scaling_3d_scale = 1.0
	await Zonenlauf.weg(z, lauf)


## L-MENU-05: Fenster und Vollbild. Das Umschalten braucht einen Bildschirm, siehe docs/ENTWICKLUNG.md.
func test_fenster() -> void:
	lauf.pruefe(Einstellungen.lies_aufloesung("1280x720") == Vector2i(1280, 720), "Auflösung wird gelesen")
	if DisplayServer.get_name() == "headless":
		return
	var fenster := lauf.root
	Einstellungen.werte = Einstellungen.STANDARD.duplicate()
	Einstellungen.werte.bildmodus = "fenster"
	for a: String in ["1280x720", "1600x900"]:
		Einstellungen.werte.aufloesung = a
		Einstellungen._wende_bild_an()
		await Arena.warte(lauf, 0.3)
		lauf.pruefe(fenster.mode == Window.MODE_WINDOWED and fenster.size == Einstellungen.lies_aufloesung(a), "Fenster %s: %s" % [a, fenster.size])
	Einstellungen.werte.bildmodus = "maximiert"
	Einstellungen._wende_bild_an()
	await Arena.warte(lauf, 0.3)
	lauf.pruefe(fenster.mode == Window.MODE_MAXIMIZED, "Großes Fenster: %s" % fenster.mode)
	Einstellungen.werte.bildmodus = "vollbild"
	Einstellungen._wende_bild_an()
	await Arena.warte(lauf, 0.3)
	lauf.pruefe(fenster.mode == Window.MODE_FULLSCREEN and is_equal_approx(Einstellungen.bildfaktor(), 900.0 / Einstellungen.monitor().y), "Vollbild, das 3D-Bild wird kleiner gerechnet")
	Einstellungen.werte = Einstellungen.STANDARD.duplicate()


## L-MENU-07: Fünfmal Umschalt in 4 s bringt einmal den Hinweis zur Einrastfunktion
func test_einrastfunktion() -> void:
	var saetze := []
	var hoere := func(t: String, _d: float) -> void: saetze.append(t)
	Ereignisse.krawatte.connect(hoere)
	for andere_taste: bool in [false, true]:
		var a := await Arena.neu(lauf)
		Spiel.koerper.steht_still = true
		Einstellungen.standard_tasten()
		if andere_taste:
			Einstellungen.setze_taste("rennen", KEY_B)
		saetze.clear()
		for i in 4:
			await Arena.tippe(lauf, "rennen")
			await Arena.warte(lauf, 0.1)
		await Arena.warte(lauf, 0.5)
		var zahl := func() -> int: return saetze.count(Texte.text("hinweis.einrastfunktion"))
		lauf.pruefe(zahl.call() == 0, "Viermal ist noch still")
		for i in 12:
			await Arena.tippe(lauf, "rennen")
			await Arena.warte(lauf, 0.1)
		await Arena.warte(lauf, 6.0)
		lauf.pruefe(zahl.call() == (0 if andere_taste else 1), "Andere Taste %s: %d Hinweise" % [andere_taste, zahl.call()])
		await Arena.weg(a, lauf)
	Einstellungen.standard_tasten()
	Ereignisse.krawatte.disconnect(hoere)


## L-MENU-07: tauschen, ablehnen, abbrechen, zurücksetzen über die Seite
func test_tasten() -> void:
	Einstellungen.standard_tasten()
	var s := Einstellungsseite.new()
	lauf.root.add_child(s)
	await _druecke(s, "menue.tasten")
	lauf.pruefe(s._tasten.size() == Belegung.STANDARD.size(), "Jede Aktion steht da")
	s._tasten.packen.pressed.emit()
	lauf.pruefe(s.sucht == "packen" and s._tasten.packen.get_child(0).lesbar().contains(Texte.text("menue.taste_druecken")), "Wartet auf eine Taste")
	await _taste(KEY_F)
	await _taste(KEY_F, false)
	lauf.pruefe(Einstellungen.tasten.packen == KEY_F and Einstellungen.tasten.treten == KEY_R, "Tauscht mit Treten")
	lauf.pruefe(s._meldung.text.contains(Texte.text("aktion.treten")), "Und sagt es: " + s._meldung.text)
	s._tasten.packen.pressed.emit()
	await _taste(KEY_F11)
	await _taste(KEY_F11, false)
	lauf.pruefe(Einstellungen.tasten.packen == KEY_F and s._meldung.text == Texte.text("menue.gehoert_nicht") and Einstellungen.werte.bildmodus == "vollbild", "F11 wird abgelehnt")
	s._tasten.packen.pressed.emit()
	await _taste(KEY_ESCAPE)
	await _taste(KEY_ESCAPE, false)
	lauf.pruefe(s.sucht == "" and is_instance_valid(s) and Einstellungen.tasten.packen == KEY_F, "Esc bricht ab")
	s._tasten.packen.pressed.emit()
	s._process(8.1)
	lauf.pruefe(s.sucht == "", "8 s warten bricht ab")
	await _druecke(s, "menue.standard")
	await _druecke(s, "menue.ja")
	lauf.pruefe(Einstellungen.tasten == Belegung.STANDARD, "Standard wiederhergestellt")
	s.schliesse()
	await lauf.process_frame


## Esc hält an, noch einmal Esc spielt weiter. In einer Szene fehlen Neustart und Aufgeben.
func test_pause() -> void:
	var z := await Zonenlauf.neu(lauf, 1)
	await _taste(KEY_ESCAPE)
	await _taste(KEY_ESCAPE, false)
	lauf.pruefe(Spiel.pause != null and lauf.paused, "Esc hält an")
	lauf.pruefe(_beschriftungen(Spiel.pause).size() == 4, "Weiter, Einstellungen, Zone neu, Aufgeben")
	await _taste(KEY_ESCAPE)
	await _taste(KEY_ESCAPE, false)
	lauf.pruefe(Spiel.pause == null and not lauf.paused, "Noch einmal Esc spielt weiter")
	var n := Niederlage.new()
	n.starte(z)
	await lauf.process_frame
	Spiel.pausiere()
	var zeit := n.zeit
	for i in 5:
		await lauf.process_frame
	lauf.pruefe(n.zeit == zeit and _beschriftungen(Spiel.pause).size() == 2, "Auch eine Szene steht still, dann geht nur Weiter")
	Spiel.pause.schliesse()
	for i in 3:
		await lauf.process_frame
	lauf.pruefe(n.zeit > zeit and lauf.paused, "Danach läuft die Szene weiter")
	n.ende()
	lauf.pruefe(not lauf.paused, "Und dann das Spiel")
	await Zonenlauf.weg(z, lauf)


## L-START-01: Lied, Durchsage, Gelächter, Hinauswurf und Container in 26 s
func test_eroeffnung() -> void:
	var e := Eroeffnung.new()
	e.starte(lauf.root)
	var gesehen := []
	var bilder := 0
	var zeit := 0.0
	var schnitte := []
	while is_instance_valid(e) and bilder < 2000:
		zeit = e.zeit
		if not e.film.einstellung in schnitte:
			schnitte.append(e.film.einstellung)
		if not e._text.text in gesehen:
			gesehen.append(e._text.text)
		await lauf.process_frame
		bilder += 1
	lauf.pruefe(gesehen == ["", Texte.text("szene.wunsch"), Texte.text("ingo.eroeffnung")], "Texte in dieser Reihenfolge: %s" % [gesehen])
	lauf.pruefe(absf(zeit - 26.0) < 0.2 and not lauf.paused, "Dauert 26 s: %.1f" % zeit)
	lauf.pruefe(schnitte == [0, 1, 2, 3, 4, 5, 6], "Pult, Udo, Gelächter, Gesicht, Hinaustragen, Container, Spalt: %s" % [schnitte])
	lauf.pruefe(Ton.musikstueck == "", "Danach übernimmt die Zone die Musik")
	lauf.pruefe(Spiel.gesehen("eroeffnung"), "Ab jetzt überspringbar")
	await lauf.process_frame


## Echte Mausbewegung in der Bildmitte, dort sitzt im Spiel die gefangene Maus. Kein Bedienelement darf sie schlucken.
func test_maus_kommt_an() -> void:
	var z := await Zonenlauf.neu(lauf, 1)
	var anzeige := Anzeige.new()
	z.add_child(anzeige)
	await lauf.process_frame
	for ort: Vector2 in [lauf.root.get_visible_rect().size / 2.0, Vector2(300, 700)]:
		var vorher := Spiel.fistus.rotation.y
		var e := InputEventMouseMotion.new()
		e.position = ort
		e.global_position = ort
		e.relative = Vector2(80, 0)
		e.screen_relative = e.relative
		lauf.root.push_input(e, true)
		lauf.pruefe(absf(angle_difference(vorher, Spiel.fistus.rotation.y)) > 0.1, "Bei %s dreht sich der Blick" % ort)
		var faengt := anzeige.find_children("*", "Control", true, false).filter(func(c: Control) -> bool: return c.mouse_filter == Control.MOUSE_FILTER_STOP)
		lauf.pruefe(faengt.is_empty(), "Keine Anzeige fängt die Maus: %s" % [faengt])
	await Zonenlauf.weg(z, lauf)


## Dauerhaft stehen nur Grundtasten im Bild, der Rest erst, wenn er etwas bewirkt.
func test_tasten_im_passenden_moment() -> void:
	Einstellungen.werte = Einstellungen.STANDARD.duplicate()
	var z := await Zonenlauf.neu(lauf, 1)
	var h := Hilfen.new()
	z.add_child(h)
	Spiel.hand = null
	Spiel.koerper.drang = 0.0
	Spiel.fistus.gehalten = false
	h.zeige(Spiel.fistus)
	lauf.pruefe(h._uebersicht._zeilen.size() == Hilfen.DAUERHAFT.filter(func(p: String) -> bool: return not p in Hilfen.GELERNT and p != "zustechen").size() + 1 and h._hand._zeilen.is_empty(), "Ohne Anlass nur die Grundtasten")
	Spiel.hand = Sache.neu("flasche_gruen")
	h.zeige(Spiel.fistus)
	var worte := h._hand._zeilen.map(func(e: Array) -> String: return e[1])
	lauf.pruefe(worte == [Texte.text("steuerung.trinken"), Texte.text("steuerung.werfen")], "Mit Bier: trinken und werfen, %s" % [worte])
	Spiel.koerper.drang = 60.0
	h.zeige(Spiel.fistus)
	var pinkeln: Array = h._uebersicht._zeilen.filter(func(e: Array) -> bool: return e[1] == Texte.text("steuerung.pinkeln"))
	lauf.pruefe(pinkeln.size() == 1 and pinkeln[0][2] == Flaechen.GELB and h._hand._zeilen.size() == 2, "Mit voller Blase leuchtet Pinkeln unten auf und steht nicht noch einmal da")
	var f := Spiel.fistus
	var g := Gast.neu("meckerer")
	g.gesteuert = true
	z.add_child(g)
	g.global_position = f.global_position + f.vorn() * 1.3
	h.zeige(f)
	var alle := (h._ziel._zeilen + h._hand._zeilen + h._uebersicht._zeilen).map(func(e: Array) -> String: return e[1])
	lauf.pruefe(alle.count(Texte.text("steuerung.treten")) == 1 and alle.count(Texte.text("steuerung.schlagen")) == 1, "Vor einem Gast stehen Schlagen und Treten je einmal da")
	var ohne := h._uebersicht._zeilen.size()
	Einstellungen.werte.steuerung_zeigen = true
	h.zeige(f)
	lauf.pruefe(h._uebersicht._zeilen.size() > ohne + 5, "F1 zeigt alle Tasten")
	Einstellungen.werte = Einstellungen.STANDARD.duplicate()
	Spiel.hand = null
	await Zonenlauf.weg(z, lauf)


## Rückmeldung 0.1.3: Plötzlich war der Mauszeiger da und Umsehen ging nicht mehr. Nur Pause und Menüs geben die Maus frei.
func test_maus_nur_im_menue_frei() -> void:
	var z := await Zonenlauf.neu(lauf, 1)
	lauf.pruefe(Spiel.maus_soll() == Input.MOUSE_MODE_CAPTURED, "Im Spiel gefangen")
	Spiel.pausiere()
	lauf.pruefe(Spiel.maus_soll() == Input.MOUSE_MODE_VISIBLE, "Im Pausenmenü frei")
	Spiel.pause.schliesse()
	lauf.pruefe(Spiel.maus_soll() == Input.MOUSE_MODE_CAPTURED, "Danach wieder gefangen")
	var n := Niederlage.new()
	n.starte(z)
	lauf.pruefe(Spiel.maus_soll() == Input.MOUSE_MODE_CAPTURED, "Auch in Szenen")
	n.ende()
	await Zonenlauf.weg(z, lauf)
	var film := Niederlage.new()
	Spiel.szene = film
	lauf.pruefe(Spiel.maus_soll() == Input.MOUSE_MODE_CAPTURED, "Auch im Film ohne Zone, wie der Eröffnung")
	Spiel.szene = null
	film.free()
	lauf.pruefe(Spiel.maus_soll() == Input.MOUSE_MODE_VISIBLE, "Im Hauptmenü frei")


## Verliert das Fenster den Fokus, steht ein sichtbares Pausenmenü da und Esc spielt weiter.
## Die Engine meldet das mitten im Rundgang durch alle Knoten, da nimmt der Baum kein Kind an.
func test_fokus_weg() -> void:
	var z := await Zonenlauf.neu(lauf, 1)
	Spiel.pausiert_im_test = true
	for i in 3:
		lauf.root.propagate_notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
		await lauf.process_frame
		await lauf.process_frame
		lauf.pruefe(Spiel.ist_pause() and lauf.paused and Spiel.maus_soll() == Input.MOUSE_MODE_VISIBLE, "Das Pausenmenü ist zu sehen, das Spiel steht")
		lauf.root.propagate_notification(Node.NOTIFICATION_APPLICATION_FOCUS_IN)
		await lauf.process_frame
		lauf.pruefe(Spiel.ist_pause() and Spiel.maus_soll() == Input.MOUSE_MODE_VISIBLE, "Zurück im Fenster wartet das Menü noch")
		await _taste(KEY_ESCAPE)
		await _taste(KEY_ESCAPE, false)
		lauf.pruefe(Spiel.pause == null and not lauf.paused and Spiel.maus_soll() == Input.MOUSE_MODE_CAPTURED, "Esc spielt weiter, die Maus gehört wieder der Kamera")
	Spiel.pausiert_im_test = false
	await Zonenlauf.weg(z, lauf)


## Auch ohne Pausenmenü, etwa beim Laden, gibt ein Fensterwechsel die Maus frei. In Filmen hält er den Film an.
func test_fokus_weg_ueberall() -> void:
	var z := await Zonenlauf.neu(lauf, 1)
	Spiel.pausiert_im_test = true
	Spiel.laedt = true
	lauf.root.propagate_notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	await lauf.process_frame
	await lauf.process_frame
	lauf.pruefe(not Spiel.ist_pause() and Spiel.maus_soll() == Input.MOUSE_MODE_VISIBLE, "Beim Laden ist die Maus trotzdem frei")
	lauf.root.propagate_notification(Node.NOTIFICATION_APPLICATION_FOCUS_IN)
	Spiel.laedt = false
	await lauf.process_frame
	lauf.pruefe(not Spiel.ist_pause() and Spiel.maus_soll() == Input.MOUSE_MODE_CAPTURED, "Wer rechtzeitig zurück ist, spielt gleich weiter")
	var film := Zwischenszene.new()
	film.starte(z)
	await lauf.process_frame
	lauf.root.propagate_notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	await lauf.process_frame
	await lauf.process_frame
	var stand: float = film.zeit
	for i in 5:
		await lauf.process_frame
	lauf.pruefe(Spiel.ist_pause() and is_equal_approx(film.zeit, stand), "Der Film wartet")
	lauf.root.propagate_notification(Node.NOTIFICATION_APPLICATION_FOCUS_IN)
	await _taste(KEY_ESCAPE)
	await _taste(KEY_ESCAPE, false)
	for i in 5:
		await lauf.process_frame
	lauf.pruefe(not Spiel.ist_pause() and film.zeit > stand and Spiel.maus_soll() == Input.MOUSE_MODE_CAPTURED, "Und läuft danach weiter")
	Spiel.pausiert_im_test = false
	film.ende()
	await Zonenlauf.weg(z, lauf)


## Der Klick, der das Fenster nach vorn holt, zählt im Spiel nicht
func test_klick_ins_fenster() -> void:
	var horcher := Horcher.new()
	lauf.root.add_child(horcher)
	lauf.root.propagate_notification(Node.NOTIFICATION_APPLICATION_FOCUS_IN)
	for erwartet: int in [0, 1]:
		var k := InputEventMouseButton.new()
		k.button_index = MOUSE_BUTTON_LEFT
		k.pressed = true
		Input.parse_input_event(k)
		Input.flush_buffered_events()
		k = k.duplicate()
		k.pressed = false
		Input.parse_input_event(k)
		Input.flush_buffered_events()
		lauf.pruefe(horcher.klicks == erwartet, "%d Klicks kommen an, soll %d" % [horcher.klicks, erwartet])
		while Time.get_ticks_msec() < Spiel._klick_frei:
			await lauf.process_frame
	horcher.free()


class Horcher extends Node:
	var klicks := 0

	func _unhandled_input(e: InputEvent) -> void:
		if e is InputEventMouseButton and e.pressed:
			klicks += 1


## Hängt aus irgendeinem Grund ein Pausenmenü, das niemand sieht, wirft das Spiel es weg und Esc geht wieder.
func test_pause_heilt() -> void:
	var z := await Zonenlauf.neu(lauf, 1)
	Spiel.pause = Pausenmenue.new()
	lauf.pruefe(Spiel.maus_soll() == Input.MOUSE_MODE_CAPTURED, "Ein unsichtbares Pausenmenü gibt die Maus nicht frei")
	await lauf.process_frame
	await lauf.process_frame
	lauf.pruefe(Spiel.pause == null and not lauf.paused, "Es ist weg")
	await _taste(KEY_ESCAPE)
	await _taste(KEY_ESCAPE, false)
	lauf.pruefe(Spiel.ist_pause() and lauf.paused, "Esc hält wieder an")
	Spiel.pause.schliesse()
	await Zonenlauf.weg(z, lauf)


## Alte Einstellungen kannten nur Vollbild an oder aus
func test_alter_bildmodus() -> void:
	for alt: bool in [true, false]:
		var c := ConfigFile.new()
		c.set_value("einstellungen", "vollbild", alt)
		Speicher.schreibe(Einstellungen.datei, c.encode_to_text())
		Einstellungen.lade()
		lauf.pruefe(Einstellungen.werte.bildmodus == ("vollbild" if alt else "fenster"), "Vollbild %s wird zu %s" % [alt, Einstellungen.werte.bildmodus])
	Einstellungen.werte = Einstellungen.STANDARD.duplicate()
	for soll: String in ["maximiert", "fenster", "vollbild"]:
		await _taste(KEY_F11)
		await _taste(KEY_F11, false)
		lauf.pruefe(Einstellungen.werte.bildmodus == soll, "F11 schaltet weiter: %s" % soll)
	var f := ConfigFile.new()
	f.parse(Einstellungen.startfenster(Window.MODE_MAXIMIZED))
	lauf.pruefe(f.get_value("display", "window/size/mode") == Window.MODE_MAXIMIZED, "Beim nächsten Start geht das Fenster gleich so auf")
	Einstellungen.speichere()


## Ein zweiter Start klopft beim laufenden Spiel an und beendet sich. Nach einem Absturz startet er ganz normal.
func test_nur_einmal() -> void:
	const ORDNER := "user://test/laeuft"
	var skript: GDScript = load("res://skripte/kern/einzeln.gd")
	var erstes: Node = skript.new()
	var zweites: Node = skript.new()
	lauf.root.add_child(erstes)
	lauf.pruefe(erstes.belege(ORDNER), "Das erste darf laufen")
	lauf.pruefe(not zweites.belege(ORDNER), "Das zweite merkt, dass schon eins läuft")
	await lauf.process_frame
	await lauf.process_frame
	lauf.pruefe(erstes.geklopft == 1, "Das erste kommt nach vorn")
	erstes.queue_free()
	await lauf.process_frame
	await lauf.process_frame
	lauf.pruefe(not DirAccess.dir_exists_absolute(ORDNER), "Beim Beenden wird der Platz frei")
	DirAccess.make_dir_absolute(ORDNER)
	lauf.pruefe(zweites.belege(ORDNER, 0.4), "Nach einem Absturz antwortet niemand, dann startet es normal")
	zweites.gib_frei()
	zweites.free()
