extends RefCounted
## Spielstand, Einstellungen und Tastenbelegung, Kapitel 19.

var lauf: SceneTree


func test_stand_hin_und_zurueck() -> void:
	var s := Spielstand.new()
	s.zone = 3
	s.punkte = 1234
	s.zaehle("liter", 0.33)
	s.dauerhaft.angriffe.append("flasche")
	s.dauerhaft.niederlagen["ingo"] = 2
	s.merker.shake_weg = true
	s.tot.append("ralle")
	var text := JSON.stringify(s.als_daten())
	var z := Spielstand.aus_daten(JSON.parse_string(text))
	lauf.pruefe(z != null and JSON.stringify(z.als_daten()) == JSON.stringify(Spielstand.aus_daten(JSON.parse_string(JSON.stringify(z.als_daten()))).als_daten()), "Zweimal lesen ergibt dasselbe")
	lauf.pruefe(z.zone == 3 and z.punkte == 1234 and z.merker.shake_weg and "ralle" in z.tot and int(z.dauerhaft.niederlagen.ingo) == 2, "Alle Felder kommen an")
	for mist: Variant in [null, 5, {}, {"version": 1}, {"version": 99}, "x"]:
		lauf.pruefe(Spielstand.aus_daten(mist) == null, "Unbrauchbares wird abgelehnt: %s" % [mist])
	var falsch := s.als_daten()
	falsch.dauerhaft = "weg"
	lauf.pruefe(Spielstand.aus_daten(falsch) == null, "Falsche Art wird abgelehnt")


func test_sicherung() -> void:
	Speicher.loesche(Spiel.ordner + "spielstand.json")
	Spiel._setze_stand(Spielstand.new())
	Spiel.stand.punkte = 1
	Spiel.speichere()
	Spiel.stand.punkte = 2
	Spiel.speichere()
	lauf.pruefe(Spiel.lies_stand() and int(Spiel._gespeichert.punkte) == 2, "Neuester Stand")
	var f := FileAccess.open(Spiel.ordner + "spielstand.json", FileAccess.WRITE)
	f.store_string("{kaputt")
	f.close()
	lauf.pruefe(Spiel.lies_stand() and int(Spiel._gespeichert.punkte) == 1, "Kaputte Datei: Es gilt die vorige")
	Speicher.loesche(Spiel.ordner + "spielstand.json")
	lauf.pruefe(not Spiel.lies_stand(), "Ohne Datei gibt es keinen Stand")
	f = FileAccess.open(Spiel.ordner + "spielstand.json", FileAccess.WRITE)
	f.store_string("{\"version\": 0}")
	f.close()
	lauf.pruefe(Spiel.stand_veraltet(), "Alte Fassung wird erkannt")
	Speicher.loesche(Spiel.ordner + "spielstand.json")


## L-MENU-05: jeder Punkt wirkt sofort und gilt nach einem Neustart weiter
func test_einstellungen_bleiben() -> void:
	var e := Einstellungen
	Speicher.loesche(e.datei)
	e.lade()
	var neu := {"musik": 0.3, "geraeusche": 0.5, "maus": 2.0, "rennen_umschalten": true, "grafikstufe": "hoch", "aufloesung": "1280x720", "bildmodus": "fenster"}
	var gemeldet := [0]
	var zaehle := func() -> void: gemeldet[0] += 1
	e.geaendert.connect(zaehle)
	for n: String in neu:
		e.setze(n, neu[n])
	e.geaendert.disconnect(zaehle)
	lauf.pruefe(gemeldet[0] == neu.size(), "Jede Änderung wird sofort gemeldet")
	lauf.pruefe(e.aufloesung() == Vector2i(1280, 720), "Auflösung gilt")
	var bus := AudioServer.get_bus_index("Musik")
	var leise := AudioServer.get_bus_volume_db(bus)
	e.setze("musik", 0.9)
	lauf.pruefe(AudioServer.get_bus_volume_db(bus) > leise + 5.0, "Musikregler wirkt sofort")
	e.setze("musik", 0.3)
	e.setze_taste("treten", KEY_B)
	lauf.pruefe(InputMap.action_get_events("treten")[0].physical_keycode == KEY_B, "Taste gilt sofort")
	e.speichere()
	e.werte = e.STANDARD.duplicate()
	e.tasten = Belegung.STANDARD.duplicate()
	e.lade()
	for n: String in neu:
		lauf.pruefe(e.werte[n] == neu[n], "%s steht nach dem Neustart noch da" % n)
	lauf.pruefe(e.tasten.treten == KEY_B, "Taste steht nach dem Neustart noch da")
	Speicher.loesche(e.datei)
	e.lade()
	e.wende_an()


## L-MENU-07: jede Zeile der Tabelle „Risiko"
func test_risiken() -> void:
	var b := Belegung.STANDARD.duplicate()
	lauf.pruefe(Belegung.setze(b, "benutzen", KEY_F) == "treten" and b.benutzen == KEY_F and b.treten == KEY_E, "Vergebene Taste wird getauscht")
	lauf.pruefe(b.values().all(func(c: int) -> bool: return c != 0) and b.size() == Belegung.STANDARD.size(), "Keine Aktion ohne Taste")
	for c: int in [KEY_F11, KEY_META, KEY_PRINT, KEY_TAB, KEY_ESCAPE]:
		lauf.pruefe(Belegung.setze(b, "treten", c) == "verboten", "%s wird abgelehnt" % OS.get_keycode_string(c))
	for a: String in ["vor", "rennen", "ausweichen", "schlagen", "benutzen", "pinkeln"]:
		lauf.pruefe(Belegung.setze(b, a, -MOUSE_BUTTON_WHEEL_UP) == "verboten", "Mausrad geht nicht für %s" % a)
	lauf.pruefe(Belegung.setze(b, "treten", -MOUSE_BUTTON_WHEEL_UP) == "", "Mausrad geht für Treten")
	lauf.pruefe(Belegung.setze(b, "vor", -MOUSE_BUTTON_WHEEL_UP) == "verboten", "Tauschen legt kein Mausrad auf Gehen")
	Einstellungen.tasten = b
	Einstellungen.standard_tasten()
	lauf.pruefe(Einstellungen.tasten == Belegung.STANDARD, "Standardbelegung lässt sich wiederherstellen")
	lauf.pruefe(Belegung.STANDARD.lied == KEY_Y, "Gespeichert wird die Lage: das deutsche Z")
	Einstellungen.setze_taste("treten", KEY_J)
	lauf.pruefe("J" in Texte.mit_tasten(Texte.text("tafel.5")), "Tafeln lesen die aktuelle Belegung")
	Einstellungen.standard_tasten()
	var alt := Belegung.STANDARD.duplicate()
	alt.erase("hals")
	alt.treten = KEY_K
	var neu := Belegung.repariere(alt)
	lauf.pruefe(neu.hals == KEY_N and neu.treten == KEY_K, "Neue Aktion bekommt die erste freie Taste")
	# Belegungen von früher kennen die Kopfnuss nicht: Sie bekommt B, und wer B schon vergeben hat, behält es
	alt = Belegung.STANDARD.duplicate()
	alt.erase("kopfnuss")
	lauf.pruefe(Belegung.repariere(alt) == Belegung.STANDARD, "Alte Belegung bekommt die Kopfnuss auf B dazu")
	alt.treten = KEY_B
	neu = Belegung.repariere(alt)
	lauf.pruefe(neu.treten == KEY_B and neu.kopfnuss == KEY_N, "Wer B schon benutzt, behält es: Kopfnuss auf %s" % OS.get_keycode_string(neu.kopfnuss))
	b = Belegung.STANDARD.duplicate()
	lauf.pruefe(Belegung.setze(b, "treten", KEY_B) == "kopfnuss" and b.kopfnuss == KEY_F, "B tauscht mit der Kopfnuss")
	var doppelt := Belegung.STANDARD.duplicate()
	doppelt.treten = KEY_E
	neu = Belegung.repariere(doppelt)
	var einzeln := {}
	for a: String in neu:
		einzeln[neu[a]] = true
	lauf.pruefe(einzeln.size() == neu.size(), "Doppelte Tasten werden aufgelöst")


func test_risiko_dateien() -> void:
	var e := Einstellungen
	for mist: String in ["\u0001\u0002 kaputt [", "[einstellungen]\nmusik=\"laut\"\nmaus=99.0\ngrafikstufe=\"ultra\"\n"]:
		var f := FileAccess.open(e.datei, FileAccess.WRITE)
		f.store_string(mist)
		f.close()
		e.lade()
		lauf.pruefe(e.werte == e.STANDARD, "Unsinn in der Datei ergibt den Standard")
		lauf.pruefe(FileAccess.file_exists(e.datei.get_basename() + ".alt"), "Die alte Datei bleibt als .alt")
	Speicher.loesche(e.datei)
	DirAccess.remove_absolute(e.datei.get_basename() + ".alt")
	e.lade()
	lauf.pruefe(e.begrenze(Vector2i(3840, 2160), Vector2i(1920, 1080)) == Vector2i(1920, 1080), "Kleinerer Monitor begrenzt die Auflösung")
	lauf.pruefe(e.auswahl(Vector2i(1920, 1080)) == ([Vector2i(1920, 1080), Vector2i(1600, 900), Vector2i(1280, 720)] as Array[Vector2i]), "Auswahl zeigt nur, was passt")
	lauf.pruefe(is_equal_approx(e.skalierung(720, 1440, 0.8), 0.4), "Im Vollbild wird nur das 3D-Bild kleiner")
	lauf.pruefe(AudioServer.get_bus_effect_count(0) > 0, "Auf der Summe liegt ein Begrenzer")


## L-DARST-04: jede Aktion hat eine Taste
func test_jede_aktion_hat_taste() -> void:
	for a: String in Belegung.STANDARD:
		lauf.pruefe(InputMap.has_action(a) and InputMap.action_get_events(a).size() == 1 and not Einstellungen.taste_text(a).is_empty(), "%s liegt auf %s" % [a, Einstellungen.taste_text(a)])
		lauf.pruefe(Texte.gibt_es("aktion." + a), "%s hat einen Namen im Menü" % a)
