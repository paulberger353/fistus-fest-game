extends RefCounted
## Lallen je Pegelstufe, Kapitel 17.

var lauf: SceneTree


## Alle Zeilen, die Fistus sagt
func _zeilen() -> Array:
	var da := []
	for a: String in Texte._abschnitte:
		for z: String in Texte.alle(a):
			for t in Texte.dialog(z):
				if t.wer == "Fistus" or (t.wer.is_empty() and (a.begins_with("fistus.") or a.begins_with("beleidigung."))):
					da.append(t.text)
	return da


## Prüft jede Zeile in jeder Stufe und gibt die Zahl der veränderten Wörter zurück
func _pruefe(z: String, pegel: float) -> int:
	var d := Lallen.zerlege(z, pegel)
	var s := Lallen.stufe(pegel)
	var worte: Array = d.teile.filter(func(t: Dictionary) -> bool: return not t.wort.is_empty())
	var viele := 0
	var gedehnt := 0
	var geklebt := 0
	var ohne := ""
	var wort_fehler := ""
	for i in d.teile.size():
		var t: Dictionary = d.teile[i]
		ohne += t.vor + t.neu + t.nach + ("" if t.klebt or i == d.teile.size() - 1 else " ")
		if t.neu != t.wort:
			viele += 1
			if t.wort.to_lower() in ["ich", "nich", "sich"]:
				wort_fehler = t.neu
			if t.neu[0] != t.wort[0] and not t.wort.to_lower() in ["ein", "eine", "einen"]:
				wort_fehler = t.neu
		gedehnt += int(t.gedehnt)
		geklebt += int(t.klebt)
	lauf.pruefe(wort_fehler.is_empty(), "%.0f %%, „%s“: „%s“ darf nicht verändert sein" % [pegel, z, wort_fehler])
	var hoechstens := 0 if s == 0 else maxi(1, roundi(worte.size() * [0, 0.12, 0.28, 0.45, 0.65][s]))
	lauf.pruefe(viele <= hoechstens and viele >= mini(s, 1), "%.0f %%, „%s“: %d Wörter verändert, höchstens %d: %s" % [pegel, z, viele, hoechstens, d.text])
	lauf.pruefe(gedehnt <= [0, 1, 1, 2, 2][s] and geklebt <= [0, 0, 1, 1, 2][s], "%.0f %%, „%s“: %d gedehnt, %d geklebt" % [pegel, z, gedehnt, geklebt])
	# Ohne den Einwurf ist die Zeile genau aus diesen Wörtern gebaut
	var fertig: String = d.text
	if fertig != ohne:
		for e: String in [" *hicks*", " *rülps*", " *würg*"]:
			var i := fertig.find(e)
			while i >= 0 and fertig != ohne:
				if fertig.erase(i, e.length()) == ohne:
					fertig = ohne
				i = fertig.find(e, i + 1)
	lauf.pruefe(fertig == ohne and (s > 0 or ohne == z), "%.0f %%: Nur ein Einwurf kommt dazu: %s" % [pegel, d.text])
	return viele


## L-DARST-02: jede Zeile in jeder Pegelstufe, dazu nie weniger als in der Stufe davor
func test_jede_zeile() -> void:
	var zeilen := _zeilen()
	lauf.pruefe(zeilen.size() > 80, "Zeilen gefunden: %d" % zeilen.size())
	var einwuerfe := [0, 0, 0, 0, 0]
	for z: String in zeilen:
		var davor := 0
		for i in 5:
			var pegel: float = [10.0, 30.0, 50.0, 70.0, 90.0][i]
			var viele: int = _pruefe(z, pegel)
			lauf.pruefe(viele >= davor, "„%s“ wird mit dem Pegel nie klarer" % z)
			davor = viele
			var neu := Lallen.lalle(z, pegel)
			lauf.pruefe(neu == Lallen.lalle(z, pegel), "Dieselbe Zeile sieht immer gleich aus")
			einwuerfe[i] += int(neu.count("*") > z.count("*"))
	for i in 5:
		var anteil: float = einwuerfe[i] / float(zeilen.size())
		lauf.pruefe(absf(anteil - [0.0, 0.10, 0.25, 0.45, 0.65][i]) < 0.15, "Einwürfe in Stufe %d: %.2f" % [i, anteil])


## L-DARST-02: Beispiele aus Kapitel 17
func test_beispiele() -> void:
	lauf.pruefe(Lallen.lalle("FRESSE!", 50.0).begins_with("FREESSE!") and Lallen.lalle("FRESSE!", 70.0).begins_with("FREEESSE!"), "Kampfspruch wird nur gedehnt: " + Lallen.lalle("FRESSE!", 70.0))
	for z: String in ["Komm her, du Sackgesicht, ich mach dir 'n neues!", "Boah, is das widerlich. Haste noch eins?"]:
		for p: float in [10.0, 30.0, 50.0, 70.0, 90.0]:
			print("       ", Lallen.lalle(z, p))
		lauf.pruefe(Lallen.lalle(z, 10.0) == z and Lallen.lalle(z, 90.0) != z, "Unter 20 % klar, bei 90 % nicht")


## L-DARST-02: Im Spiel lallt nur Fistus
func test_im_spiel() -> void:
	var a := await Arena.neu(lauf)
	Spiel.koerper.pegel = 90.0
	var z := "Komm her, du Sackgesicht, ich mach dir 'n neues!"
	Spiel.fistus.sagt(z)
	var k := a.puppe(Vector3(0, 0, -3))
	k.sagt(z)
	var b: Sprechblasen = a.anzeige.find_children("*", "Sprechblasen", true, false)[0]
	lauf.pruefe(b._eigene.find_children("*", "Label", true, false)[0].text == Lallen.lalle(z, 90.0), "Fistus lallt")
	lauf.pruefe(b._fremde[0].feld.find_children("*", "Label", true, false)[0].text == z, "Andere sprechen klar")
	await Arena.weg(a, lauf)
