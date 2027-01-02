extends RefCounted
## Stimmen und Raumklang: passende Länge, eigene Aufnahmen, Dämpfung je Raum.

const RATE := 44100
## Grundton aus der Tabelle in Kapitel 20, „Stimmen"
var lauf: SceneTree


## L-DARST-03: Der Grundton des Gebrabbels liegt im Mittel höchstens 15 % neben der Tabelle
## Fehlt eine Gruppe, läuft der Ton falsch laut. Ohne Lautsprecher merkt das sonst keiner.
func test_gruppen_gibt_es() -> void:
	var muster := RegEx.create_from_string("Ton\\.spiele\\(\"[a-z_0-9]+\", [^,\\n]+, \"([a-z_]+)\"")
	var da := FileAccess.get_file_as_string("res://werte/ton.cfg")
	var gezaehlt := 0
	for ordner: String in DirAccess.get_directories_at("res://skripte"):
		for datei: String in DirAccess.get_files_at("res://skripte/" + ordner):
			if datei.ends_with(".gd"):
				for m in muster.search_all(FileAccess.get_file_as_string("res://skripte/%s/%s" % [ordner, datei])):
					gezaehlt += 1
					lauf.pruefe("\n%s_db=" % m.get_string(1) in da, "%s: Tongruppe „%s“ gibt es" % [datei, m.get_string(1)])
	lauf.pruefe(gezaehlt > 50, "%d Aufrufe mit Gruppe gefunden" % gezaehlt)


func test_grundton() -> void:
	var plan := FileAccess.get_file_as_string("res://docs/PFLICHTENHEFT.md")
	var zeilen := RegEx.create_from_string("(?m)^\\| ([a-z_]+) \\| (\\d+) Hz \\|").search_all(plan)
	lauf.pruefe(zeilen.size() == 17, "%d Stimmen in der Tabelle" % zeilen.size())
	for z in zeilen:
		var toene: Array[float] = []
		for nr in range(1, 9):
			var pfad := "res://ton/stimme/%s_brabbeln_%d.wav" % [z.get_string(1), nr]
			if FileAccess.file_exists(pfad) or ResourceLoader.exists(pfad):
				toene.append(_grundton(AudioStreamWAV.load_from_file(ProjectSettings.globalize_path(pfad), {"compress/mode": 0})))
		toene = toene.filter(func(t: float) -> bool: return t > 0.0)
		var mittel := 0.0
		for t in toene:
			mittel += t / toene.size()
		var soll := z.get_string(2).to_float()
		lauf.pruefe(absf(mittel / soll - 1.0) <= 0.15, "%s spricht bei %.0f Hz, Tabelle %.0f" % [z.get_string(1), mittel, soll])


## L-DARST-03: Eine gleichnamige Datei im Ordner „stimme" wird stattdessen gespielt
func test_eigene_aufnahme() -> void:
	var ordner := OS.get_user_data_dir() + "/stimme_probe/"
	DirAccess.make_dir_recursive_absolute(ordner)
	var kurz := AudioStreamWAV.new()
	kurz.format = AudioStreamWAV.FORMAT_16_BITS
	kurz.mix_rate = RATE
	var stille := PackedByteArray()
	stille.resize(RATE / 2)
	kurz.data = stille
	kurz.save_to_wav(ordner + "vivi_lachen_1.wav")
	kurz.save_to_wav(ordner + "gibt_es_nicht_1.wav")
	var alt: String = Ton._dateien["vivi_lachen_1"]
	lauf.pruefe(Ton.eigene_stimmen(ordner) == 1, "Nur gleichnamige Dateien zählen")
	lauf.pruefe(absf(Ton.strom("vivi_lachen_1").get_length() - 0.25) < 0.01, "Die eigene Aufnahme wird gespielt")
	Ton._dateien["vivi_lachen_1"] = alt
	Ton._stroeme.erase("vivi_lachen_1")
	for d in DirAccess.get_files_at(ordner):
		DirAccess.remove_absolute(ordner + d)
	DirAccess.remove_absolute(ordner)


## L-DARST-03: Das Gebrabbel ist etwa so lang wie der Satz und wiederholt sich nicht
func test_laenge_passt() -> void:
	for s: String in ["fistus", "spitzer", "winge", "mann_tief", "mann_hell", "frau"]:
		var kurz := 0.0
		var lang := 0.0
		for i in 10:
			kurz += Ton.strom(Ton.waehle_rede(s, 0.8)).get_length() / 10.0
			lang += Ton.strom(Ton.waehle_rede(s, 4.0)).get_length() / 10.0
		lauf.pruefe(kurz < 1.7 and lang > 2.2, "%s: kurzer Satz %.1f s, langer %.1f s" % [s, kurz, lang])
		var letzte := ""
		var doppelt := 0
		for i in 30:
			var n: String = Ton.waehle_rede(s, 2.0, letzte)
			doppelt += int(n == letzte)
			letzte = n
		lauf.pruefe(doppelt == 0, s + " sagt nie zweimal hintereinander dasselbe")


## L-MUSIK-01: Draußen nur Bass, Raucherhof und Klos gedämpft, in der Halle offen
func test_daempfung() -> void:
	var h := Hoerraum.neu(0.0).raum(Rect2(-1, 12, 10, 8), "klos").raum(Rect2(15, -5, 9, 10), "raucherhof")
	lauf.pruefe(h.grenze_bei(Vector3(0, 0, 0)) == 0.0, "Tanzfläche offen")
	lauf.pruefe(h.grenze_bei(Vector3(4, 0, 16)) == 800.0, "Klos 800 Hz")
	lauf.pruefe(h.grenze_bei(Vector3(19, 0, 0)) == 400.0, "Raucherhof 400 Hz")
	lauf.pruefe(Werte.zahl("ton", "raum.draussen") == 120.0, "Vorplatz 120 Hz")
	h.free()


## L-DARST-03: Winge und Spitzer haben eigene Stimmen, Udo spricht durchs Mikrofon, Greta durchs Megafon
func test_wer_wie_klingt() -> void:
	var i := Kaempfer.new()
	i.stimme = "ingo"
	lauf.pruefe(Ton.bus_fuer(i) == "Mikrofon", "Udo am Mikrofon")
	i.stimme = "runa"
	lauf.pruefe(Ton.bus_fuer(i) == "Megafon", "Greta am Megafon")
	i.liegt = true
	lauf.pruefe(Ton.bus_fuer(i) == "Stimmen", "Am Boden ohne Megafon")
	i.liegt = false
	var riese := Riesenkopf.new()
	lauf.pruefe(Ton.bus_fuer(riese) == "Hall", "Der Riesenkopf hallt")
	riese.free()
	var hall := AudioServer.get_bus_index("Hall")
	lauf.pruefe(hall >= 0 and AudioServer.get_bus_send(hall) == "Stimmen" and AudioServer.get_bus_effect(hall, 0) is AudioEffectReverb, "Der Hall gehört zu den Stimmen und folgt ihrem Regler")
	i.free()
	for s: String in ["winge", "spitzer"]:
		lauf.pruefe(Ton.gibt_es(s + "_brabbeln"), s + " hat eine eigene Stimme")


func _grundton(s: AudioStreamWAV) -> float:
	var x := PackedFloat32Array()
	for i in range(0, s.data.size() / 2, 4):
		x.append(s.data.decode_s16(i * 2) / 32768.0)
	var rate := s.mix_rate / 4.0
	var n := int(rate * 0.03)
	var gut: Array[float] = []
	var laut := 0.0
	for w in x:
		laut += w * w / x.size()
	for a in range(0, x.size() - 3 * n, n * 3):
		var energie := 0.0
		for i in n:
			energie += x[a + i] * x[a + i] / n
		if energie < laut * 0.3:
			continue
		var best := 0.0
		var bei := 0
		for v in range(int(rate / 400.0), int(rate / 50.0)):
			var r := 0.0
			for i in n:
				r += x[a + i] * x[a + i + v]
			if r > best * 1.03:
				best = r
				bei = v
		if bei and best > 0.5 * energie * n:
			gut.append(rate / bei)
	if gut.is_empty():
		return 0.0
	gut.sort()
	return gut[gut.size() / 2]


## L-DARST-03: Jedes Geräusch, das im Code beim Namen steht, gibt es auch
func test_namen_stimmen() -> void:
	var suche := RegEx.create_from_string("Ton\\.(?:spiele|schleife)\\(\"([a-z_0-9]+)\"")
	var zahl := 0
	for pfad in _skripte("res://skripte/"):
		for t in suche.search_all(FileAccess.get_file_as_string(pfad)):
			zahl += 1
			if not Ton.gibt_es(t.get_string(1)):
				lauf.pruefe(false, "%s in %s fehlt" % [t.get_string(1), pfad])
	lauf.pruefe(zahl > 60, "%d Aufrufe geprüft" % zahl)


## L-MUSIK-01: Jeder Boden klingt anders
func test_boden() -> void:
	var z := Zone.new()
	z.boden_klang(Rect2(-6, -8, 12, 10), "schritt_leuchtboden")
	lauf.pruefe(z.schritt_bei(Vector3(0, 0, -3)) == "schritt_leuchtboden", "Tanzfläche")
	lauf.pruefe(z.schritt_bei(Vector3(10, 0, -3)) == "schritt_beton", "daneben Beton")
	z.free()


func _skripte(ordner: String) -> Array:
	var alle := []
	for d in DirAccess.get_directories_at(ordner):
		alle.append_array(_skripte(ordner + d + "/"))
	for d in DirAccess.get_files_at(ordner):
		if d.ends_with(".gd"):
			alle.append(ordner + d)
	return alle


## L-STORY-05: Kein Text verrät das Vorbild, und niemand grölt sinnlose Silben vor. Fistus beschreibt sein Lied in Worten.
func test_liedwunsch() -> void:
	var text := FileAccess.get_file_as_string("res://texte/deutsch.txt").to_lower()
	# Der Abspann darf den Komponisten nennen, dort ist das Rätsel gelöst
	var im_abspann := false
	for w: String in ["can-can", "galop", "offenbach"]:
		var stellen := 0
		for zeile in text.split("\n"):
			if zeile.begins_with("["):
				im_abspann = zeile.begins_with("[abspann.")
			if w in zeile and not zeile.begins_with(";") and not im_abspann:
				stellen += 1
		lauf.pruefe(stellen == 0, "„%s“ steht in keinem Text" % w)
	var doe := RegEx.create_from_string("(*UCP)(?i)\\bd(ö|oe)+h?([- ]?dö)*\\b")
	lauf.pruefe(doe.search("das heißt döö döö hier") != null and doe.search("dösen, blöd") == null, "Die Suche erkennt es")
	lauf.pruefe(doe.search(text) == null, "Nirgends steht DÖÖÖ")
	for d in DirAccess.get_files_at("res://ton/stimme"):
		lauf.pruefe(not d.begins_with("fistus_groelen"), "Kein Vorgrölen mehr: %s" % d)
	for satz: String in Texte.alle("szene.wunsch") + Texte.alle("fistus.lied") + Texte.alle("szene.maria_feier"):
		lauf.pruefe(Sprecher.hole("fistus", satz) != null, "Eingesprochen: „%s“" % satz)


## L-MUSIK-01: Tempo der drei Fassungen und Abstand der Durchsagen
func test_techno() -> void:
	lauf.pruefe(Ton.TAKTE.techno == 132.0 and Ton.TAKTE.techno_kampf == 144.0 and Ton.TAKTE.techno_schlaegerei == 150.0, "132, 144 und 150 Schläge")
	lauf.pruefe(Werte.zahl("zonen", "zone2.durchsage_von") == 60.0 and Werte.zahl("zonen", "zone2.durchsage_bis") == 90.0, "Durchsagen alle 60 bis 90 s")
	lauf.pruefe(Werte.zahl("ton", "hoerweite.kombi") == 5.0, "Der Kombi ist ab 5 m stumm")


## L-MUSIK-02 und L-STORY-02: Jazz und gedämpfter Techno im Backstage, Can-Can mit 120 Schlägen und 60 s
func test_stuecke_je_zone() -> void:
	lauf.pruefe(Werte.zahl("ton", "raum.backstage") == 800.0 and "durch_die_wand(\"techno\")" in FileAccess.get_file_as_string("res://skripte/zonen/zone3.gd"), "Techno durch die Wand")
	lauf.pruefe("Ton.musik(\"ingo\")" in FileAccess.get_file_as_string("res://skripte/zonen/zone4.gd"), "„Udo über Udo“ in Zone 4")
	lauf.pruefe(Ton.TAKTE.cancan == 120.0 and absf((load("res://musik/cancan.ogg") as AudioStream).get_length() - 60.0) < 0.1, "Can-Can: 120 Schläge, 60 s")


## L-DARST-03: Am Boden stöhnen höchstens drei zugleich, Tote nie
func test_stoehnen() -> void:
	var a := await Arena.neu(lauf)
	Kaempfer._stoehnende = []
	var alle := range(6).map(func(i: int) -> Kaempfer: return a.puppe(Vector3(i * 2.0 - 5.0, 0, -6)))
	await lauf.physics_frame
	for k: Kaempfer in alle:
		k.liegt = true
		k.liege_zeit = 99.0
		k._stoehnt_in = 0.01
	alle[0].tot = true
	await Arena.warte(lauf, 0.1)
	lauf.pruefe(Kaempfer._stoehnende.size() == 3, "Drei von fünf: %d" % Kaempfer._stoehnende.size())
	lauf.pruefe(alle[0]._stoehnt_in == 0.01 and alle[1]._stoehnt_in > 5.0, "Der Tote ist still, die anderen warten 6 bis 10 s")
	await Arena.weg(a, lauf)


## L-DARST-03: Die Laute der Kapitel-20-Tabelle „Was, Wann" kommen im Spiel vor
func test_laute_eingebaut() -> void:
	var quelle := ""
	for ordner: String in ["figuren", "fistus", "zonen", "ablauf", "bosse", "wahn", "punkte", "kern"]:
		for d in DirAccess.get_files_at("res://skripte/" + ordner):
			if d.ends_with(".gd"):
				quelle += FileAccess.get_file_as_string("res://skripte/%s/%s" % [ordner, d])
	for laut: String in ["brabbeln", "ruelpsen", "ausholen", "schmerz", "krampf", "schrei", "stoehnen", "heulen", "schluchzen", "lachen", "meckern", "ekel", "jubeln", "schnarchen", "schlag", "grunzen",
			"hicksen", "husten", "kichern", "luftholen", "ruelpsbombe", "bruellen", "jammern", "seufzen", "wuergen", "kotzen", "schnaufen", "megafon", "groelen", "raunen", "buhen", "pruegelei", "gemurmel", "fauchen", "zischeln", "zischen"]:
		lauf.pruefe(quelle.contains(laut + "\"") or quelle.contains("menge_" + laut) or quelle.contains(laut + "_"), "Laut „%s“ wird benutzt" % laut)


## Nie dieselbe Fassung zweimal direkt hintereinander
func test_keine_wiederholung() -> void:
	for name: String in ["fistus_ruelpsen", "fistus_schlag", "fistus_husten", "kotze_platscht"]:
		var vorher := ""
		var doppelt := 0
		var benutzt := {}
		for i in 200:
			var fassung: String = Ton.waehle_fassung(name)
			doppelt += int(fassung == vorher)
			vorher = fassung
			benutzt[fassung] = true
		lauf.pruefe(doppelt == 0 and benutzt.size() == Ton._fassungen[name].size(), "%s: %d Wiederholungen, %d Fassungen" % [name, doppelt, benutzt.size()])
