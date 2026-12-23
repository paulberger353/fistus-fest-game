extends RefCounted
## Eingesprochene Sätze: Jede Figur hat ihre Stimme, jeder Satz seine Aufnahme.

var lauf: SceneTree


## L-DARST-03: Zu jedem Satz der Liste gibt es eine Aufnahme, ihre Länge passt zum Text
func test_vollstaendig() -> void:
	var alle := Sprecher.alle_saetze()
	var zahl := 0
	for s: String in alle:
		var fehlt: Array[String] = []
		for satz: String in alle[s]:
			var a := Sprecher.hole(s, satz)
			zahl += 1
			if a == null:
				# Nur Zeichen wie *schmatz* bleiben ein Geräusch
				if not (satz.begins_with("*") and satz.ends_with("*") and satz.count("*") == 2):
					fehlt.append(satz)
			elif a.get_length() < 0.2 or a.get_length() > satz.length() / 6.0 + 3.0:
				lauf.pruefe(false, "%s: „%s“ dauert %.1f s" % [s, satz, a.get_length()])
		lauf.pruefe(fehlt.is_empty(), "%s hat alle Aufnahmen %s" % [s, fehlt.slice(0, 3)])
	lauf.pruefe(zahl > 500, "%d Sätze geprüft" % zahl)


## L-DARST-03: Wer einen Namen hat, klingt wie kein anderer, Gäste richten sich nach Art und Modell
func test_eigene_stimme() -> void:
	var da := {}
	for p: Array in [["ralle", "spitzer", "spitzer"], ["runa", "runa", "greta"], ["vivi", "vivi", "vivi"], ["malte", "malte", "bernd"],
			["konstantin", "mann_hell", "leopold"], ["holger", "holger", "holger"], ["raucher", "raucher", "raucher"]]:
		var g := Gast.new()
		g.kennung = p[0]
		g.stimme = p[1]
		lauf.pruefe(Sprecher.fuer(g) == p[2], "%s spricht als %s" % [p[0], Sprecher.fuer(g)])
		da[Sprecher.fuer(g)] = true
		g.free()
	lauf.pruefe(da.size() == 7, "Sieben Figuren, sieben Stimmen")
	var stimmen := {}
	for m: String in Gast.MODELLE:
		var g := Gast.aus_menge(m, Color.WHITE)
		var s := Sprecher.fuer(g)
		stimmen["%s %.3f" % [s, Sprecher.hoehe(g)]] = true
		lauf.pruefe(s.begins_with("frau" if Gast.MODELLE[m][1] == "frau" else "mann"), "%s spricht als %s" % [m, s])
		g.free()
	lauf.pruefe(stimmen.size() >= 14, "%d Klangfarben unter 24 Gästen" % stimmen.size())


## L-DARST-03: Die Blase steht mindestens so lange, wie der Satz dauert
func test_blase_wartet() -> void:
	var f := Fistus.new()
	for satz: String in Texte.alle("fistus.philosoph"):
		lauf.pruefe(Ton.satzdauer(f, satz) > 0.8, "„%s“ dauert %.1f s" % [satz, Ton.satzdauer(f, satz)])
	f.free()


## L-MUSIK-01: Nichts klingt schrill
func test_hoehen_gedaempft() -> void:
	for b: String in ["Geraeusche", "Umgebung", "Stimmen"]:
		var nr := AudioServer.get_bus_index(b)
		var e := AudioServer.get_bus_effect(nr, 0) as AudioEffectHighShelfFilter
		lauf.pruefe(e != null and e.gain < 0.7, b + ": Höhen sind gedämpft")
	# Reine Töne: Zahl der Schwingungen je Sekunde bleibt unter 2,5 kHz
	for n: String in ["ohrensausen", "gluehbirne_sirrt", "megafon_pfeifen", "glatze_blendet", "glitzern"]:
		var s := AudioStreamWAV.load_from_file(ProjectSettings.globalize_path("res://ton/%s.wav" % n), {"compress/mode": 0})
		var wechsel := 0
		var letzte := 0
		var zahl := s.data.size() / 2
		for i in zahl:
			var x := s.data.decode_s16(i * 2)
			if signi(x) != 0 and signi(x) != letzte:
				wechsel += int(letzte != 0)
				letzte = signi(x)
		var hz := wechsel / 2.0 / (zahl / float(s.mix_rate))
		lauf.pruefe(hz < 2500.0, "%s schwingt mit %.0f Hz" % [n, hz])
