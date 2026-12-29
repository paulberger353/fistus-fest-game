extends RefCounted
## Wertedateien und Textdatei: Einleser, Prüfung, Vollständigkeit.

var lauf: SceneTree


func test_einleser() -> void:
	var m: Array[String] = []
	var w := Werte.lies("[a]\nx=0,5\ny=1.5 ; Kommentar\nmist\nz=ja\nwort=hallo", "t.cfg", m)
	lauf.pruefe(w["a.x"] == 0.5 and w["a.y"] == 1.5, "Komma und Punkt")
	lauf.pruefe(w["a.z"] == true and w["a.wort"] == "hallo", "Schalter und Text")
	lauf.pruefe(m.size() == 1 and "Zeile 4" in m[0], "Fehlerhafte Zeile wird gemeldet, der Rest gelesen")


func test_ueberlagern() -> void:
	var m: Array[String] = []
	var w := {"a.x": 10.0, "a.null": 0.0, "a.db": -6.0, "a.j": true}
	w["a.laut_db"] = -6.0
	Werte.ueberlagere(w, "[a]\nx=200\nnull=100\nlaut_db=-40\nj=nein", "t.cfg", m)
	lauf.pruefe(w["a.x"] == 200.0 and w["a.null"] == 100.0 and w["a.laut_db"] == -40.0 and w["a.j"] == false and m.is_empty(), "Erlaubte Werte gelten")
	Werte.ueberlagere(w, "[a]\nx=99999\nx=abc\nneu=1\nlaut_db=20\nj=5\nx=-1", "t.cfg", m)
	lauf.pruefe(m.size() == 6 and w["a.x"] == 200.0, "Unpassende Werte werden gemeldet und nicht übernommen: %s" % [m])


## Jeder Name, den der Code abruft, steht in den Dateien. Zusammengesetzte Namen prüfen die Regeltests.
func test_alle_namen_da() -> void:
	var suche := RegEx.create_from_string("Werte\\.(zahl|ja|wort|spanne)\\(\"(\\w+)\", ([^)]*)\\)")
	var name_ := RegEx.create_from_string("\"([a-z_0-9]+\\.[a-z_0-9]+)\"")
	var anzahl := 0
	for datei in skripte("res://skripte"):
		for t in suche.search_all(FileAccess.get_file_as_string(datei)):
			for n in name_.search_all(t.get_string(3)):
				var ganz := n.get_string(1)
				anzahl += 1
				var da: bool = Werte.gibt_es(t.get_string(2), ganz)
				if t.get_string(1) == "spanne":
					da = Werte.gibt_es(t.get_string(2), ganz + "_von") and Werte.gibt_es(t.get_string(2), ganz + "_bis")
				if not da and not ganz.ends_with("_"):
					lauf.pruefe(false, "%s: %s.cfg kennt ‚%s' nicht" % [datei.get_file(), t.get_string(2), ganz])
	lauf.pruefe(anzahl > 100, "Es wurden Namen gefunden: %d" % anzahl)
	lauf.pruefe(Werte.fehler.is_empty(), "Eingepackte Dateien sind fehlerfrei: %s" % [Werte.fehler])


func test_alle_texte_da() -> void:
	var suche := RegEx.create_from_string("Texte\\.(text|zufall|alle)\\(\"([a-z_0-9]+(\\.[a-z_0-9]+)?)\"\\)")
	var anzahl := 0
	for datei in skripte("res://skripte"):
		for t in suche.search_all(FileAccess.get_file_as_string(datei)):
			anzahl += 1
			if not Texte.gibt_es(t.get_string(2)):
				lauf.pruefe(false, "%s: Text ‚%s' fehlt" % [datei.get_file(), t.get_string(2)])
	lauf.pruefe(anzahl > 10, "Es wurden Texte gefunden: %d" % anzahl)


## L-ALLG-05: kein Controller, keine zweite Sprache, kein Schwierigkeitsgrad, kein Endlosmodus, kein Inventar
func test_nicht_in_version_1() -> void:
	for aktion in InputMap.get_actions():
		if aktion.begins_with("ui_"):
			continue
		for e in InputMap.action_get_events(aktion):
			lauf.pruefe(e is InputEventKey or e is InputEventMouseButton, "%s liegt auf Tastatur oder Maus" % aktion)
	lauf.pruefe(TranslationServer.get_loaded_locales().is_empty(), "Es gibt nur Deutsch")
	for schluessel: String in Einstellungen.STANDARD:
		for wort: String in ["schwierig", "sprache", "flacker", "wackel", "gamepad"]:
			lauf.pruefe(not wort in schluessel, "Einstellung %s gehört in Version 1" % schluessel)
	var menue := "\n".join(_menuetexte())
	for wort: String in ["Mehrspieler", "Endlos", "Schwierigkeit", "Bestenliste", "Inventar", "Erfolge", "Neues Spiel Plus"]:
		lauf.pruefe(not wort in menue, "Kein Menüpunkt %s" % wort)


func _menuetexte() -> Array[String]:
	var liste: Array[String] = []
	for a: String in Texte._abschnitte:
		if a.begins_with("menue"):
			liste.append_array(Texte._abschnitte[a])
	return liste


## Alles in Anführungszeichen aus Anhang A und Kapitel 22 steht wörtlich in der Textdatei (L-HUMOR-04).
func test_texte_vollstaendig() -> void:
	var lasten := FileAccess.get_file_as_string("res://docs/LASTENHEFT.md")
	var pflichten := FileAccess.get_file_as_string("res://docs/PFLICHTENHEFT.md")
	var quelle := lasten.substr(lasten.find("## Anhang A"))
	var ab := pflichten.find("\n## 22.")
	quelle += pflichten.substr(ab, pflichten.find("\n## 23.") - ab)
	# Vergleich mit den Standardtasten, nur Buchstaben zählen
	var alles := ""
	for a: String in Texte._abschnitte:
		alles += "\n" + "\n".join(Texte._abschnitte[a])
	for aktion: String in Belegung.STANDARD:
		alles = alles.replace("{taste:%s}" % aktion, Einstellungen.taste_text(aktion))
	alles = _kern(alles)
	var suche := RegEx.create_from_string("„([^“”\"]+)[“”\"]")
	var fehlt := []
	var gefunden := 0
	for t in suche.search_all(quelle):
		var text := t.get_string(1)
		for aktion: String in Belegung.STANDARD:
			text = text.replace("{taste:%s}" % aktion, Einstellungen.taste_text(aktion))
		if _kern(text) in alles:
			gefunden += 1
		else:
			fehlt.append(t.get_string(1))
	# Kein Spieltext: Verweis auf den Shop und die Bauanleitung der Urkunde
	fehlt = fehlt.filter(func(f: String) -> bool: return not f in ["Die Hand", "Shopseite", "mit Schwerpunkt Rumstehen"])
	lauf.pruefe(gefunden > 300, "Texte gefunden: %d" % gefunden)
	lauf.pruefe(fehlt.is_empty(), "Fehlende Texte: %s" % [fehlt])


static func _kern(t: String) -> String:
	return t.replace("*", "").replace("\\", "").replace("\n", " ").replace("’", "'")


func test_dialog_und_tasten() -> void:
	var d := Texte.dialog("Jannik: Nein. / Doch. / Treten: hilft")
	lauf.pruefe(d.size() == 3 and d[0].wer == "Jannik" and d[0].text == "Nein." and d[1].wer == "" and d[2].wer == "", "Dialog mit und ohne Sprecher")
	lauf.pruefe(Texte.mit_tasten("{taste:treten}!") == "F!", "Taste wird eingesetzt")
	var zuletzt := ""
	var doppelt := 0
	for i in 60:
		var t := Texte.zufall("niederlage")
		doppelt += int(t == zuletzt)
		zuletzt = t
	lauf.pruefe(doppelt == 0, "Keine Variante zweimal hintereinander")


## A.16: Punkte und Texte der Schandtaten
func test_schandtaten() -> void:
	for art: String in Schandtaten.LISTE:
		lauf.pruefe(Werte.gibt_es("punkte", "punkte." + art) and Texte.gibt_es("schandtat." + art), "Schandtat %s hat Punkte und Text" % art)
		var s: String = Schandtaten.schwerpunkt(art)
		lauf.pruefe(s.is_empty() or Texte.gibt_es("schwerpunkt." + s), "Schwerpunkt %s hat einen Text" % s)


static func skripte(ordner: String) -> Array[String]:
	var liste: Array[String] = []
	for u in DirAccess.get_directories_at(ordner):
		liste.append_array(skripte(ordner + "/" + u))
	for f in DirAccess.get_files_at(ordner):
		if f.ends_with(".gd"):
			liste.append(ordner + "/" + f)
	return liste
