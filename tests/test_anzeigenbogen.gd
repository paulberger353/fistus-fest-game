extends RefCounted
## Die 15 Zustände aus Kapitel 19 in drei Bildgrößen: Nichts überdeckt sich, nichts ragt heraus.

const BILDER := [Vector2i(1920, 1080), Vector2i(1920, 1440), Vector2i(2560, 1080)]

var lauf: SceneTree


func test_zustaende() -> void:
	lauf.pruefe(Anzeigenbogen.ZUSTAENDE.size() == 16, "Sechzehn Zustände")
	var vorher := lauf.root.size
	for name_: String in Anzeigenbogen.ZUSTAENDE:
		var z := await Anzeigenbogen.stelle(name_)
		for g: Vector2i in BILDER:
			lauf.root.size = g
			for i in 4:
				await lauf.process_frame
			_pruefe("%s %d × %d" % [name_, g.x, g.y], z)
		_zeigt(name_, z)
		await Anzeigenbogen.raeume_auf(z)
	lauf.root.size = vorher


func _pruefe(name_: String, z: Zone) -> void:
	var a: Anzeige = z.anzeige
	var bild := Rect2(Vector2.ZERO, a.blasen.size)
	if Spiel.szene:
		lauf.pruefe(not a._oben.visible, name_ + ": In der Szene stehen keine Anzeigen")
		for l: Label in Spiel.szene.find_children("*", "Label", true, false):
			if l.is_visible_in_tree():
				lauf.pruefe(bild.grow(1).encloses(l.get_global_rect()), "%s: „%s\" im Bild" % [name_, l.text])
		return
	var fest := {}
	for c: Array in [["Boss", a._boss_feld], ["Tafel", a._tafel], ["Losreißen", a._losreissen], ["Mittelfeld", a._mitte], ["Schaum", a._schaum._feld]]:
		if c[1].is_visible_in_tree():
			fest[c[0]] = c[1].get_global_rect()
	if a._punkte.visible:
		fest["Punkte"] = a._punkte.get_global_rect()
	if a._taten_text.visible and not a._taten_text.text.is_empty():
		fest["Schandtaten"] = a._taten_text.get_global_rect()
	var namen := fest.keys()
	for i in namen.size():
		lauf.pruefe(bild.grow(1).encloses(fest[namen[i]]), "%s: %s im Bild" % [name_, namen[i]])
		for j in i:
			lauf.pruefe(not fest[namen[i]].intersects(fest[namen[j]]), "%s: %s nicht auf %s" % [name_, namen[i], namen[j]])
		for r: Rect2 in a.hilfen.belegt():
			if a.hilfen._status.visible:
				lauf.pruefe(not fest[namen[i]].intersects(r), "%s: %s nicht auf %s" % [name_, namen[i], r])
	var blasen := a.blasen.belegt()
	for i in blasen.size():
		lauf.pruefe(bild.grow(1).encloses(blasen[i]), "%s: Blase %d im Bild" % [name_, i])
		for j in i:
			lauf.pruefe(not blasen[i].intersects(blasen[j]), "%s: Blase %d nicht auf %d" % [name_, i, j])
		for n: String in fest:
			lauf.pruefe(not blasen[i].intersects(fest[n]), "%s: Blase %d nicht auf %s" % [name_, i, n])


## Ist auch zu sehen, was der Zustand zeigen soll?
func _zeigt(name_: String, z: Zone) -> void:
	var a: Anzeige = z.anzeige
	var da := true
	match name_:
		"frisch": da = a.hilfen._tafel.visible and Spiel.fistus.haende.ziel != null
		"voll": da = a._taten_text.text.count("\n") == 3 and a._schaum.is_visible_in_tree()
		"verletzt": da = a.blasen.belegt().size() >= 2
		"boss": da = a._boss_feld.visible and not a._boss_leiste.kerben.is_empty()
		"wut", "trip": da = a._boss_feld.visible and Spiel.koerper.wut >= 100.0
		"krawatte": da = not a.blasen.belegt().is_empty()
		"tuer": da = not z.find_children("*", "Pruefung", true, false).is_empty()
		"rauswurf": da = a._losreissen.visible and absf(a._losreissen._wert - 0.5) < 0.02
		"tafel": da = a._tafel.visible
		"titel": da = a._mitte.visible and a._titel.texture != null
		"mischung": da = a._mitte.visible and not a._mitte_gross.text.is_empty()
		"idee": da = Spiel.szene is Idee
		"party": da = z.party != null and z.party.karaoke.silben.size() > 4
		"test":
			var mess: Messanzeige = z.find_children("*", "Messanzeige", true, false)[0]
			da = not a._fehler.text.is_empty() and not mess._schild.get_global_rect().intersects(a._fehler.get_global_rect())
	lauf.pruefe(da, name_ + " zeigt, was er zeigen soll")


## Der Zonentitel kommt beim Betreten in jeder Zone, nach einer Niederlage nicht
func test_zonentitel() -> void:
	for nummer in range(1, 5):
		var z := await Zonenlauf.neu(lauf, nummer)
		var a: Anzeige = z.anzeige
		a._mitte_liste.clear()
		a._mitte_rest = 0.0
		Ereignisse.zone_betreten.emit(nummer)
		await Arena.warte(lauf, 0.6)
		lauf.pruefe(a._mitte.visible and a._titel.texture and Anzeige.ZONENTITEL[nummer] in a._titel.texture.resource_path, "Zone %d: Titel steht da" % nummer)
		await Arena.warte(lauf, Werte.zahl("szenen", "dauer.titel"))
		lauf.pruefe(a._titel.texture == null or not a._mitte.visible, "Zone %d: Danach ist er weg" % nummer)
		Spiel.stand.merker.speicher = "irgendwo"
		a._mitte_liste.clear()
		Ereignisse.zone_betreten.emit(nummer)
		lauf.pruefe(a._mitte_liste.is_empty(), "Zone %d: Nach einer Niederlage kommt kein Titel" % nummer)
		await Zonenlauf.weg(z, lauf)
