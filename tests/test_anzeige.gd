extends RefCounted
## Bedienhilfen am Ding: Taste mit Handlung und Name, Schimmer, Wegweiser, Rückmeldung.

var lauf: SceneTree


func test_tafel_am_ding() -> void:
	var z := await Zonenlauf.neu(lauf, 2)
	var f := Spiel.fistus
	var h: Hilfen = z.anzeige.hilfen
	f.global_position = Vector3(10.6, 0, 7.7)
	f.schaue_an(Vector3(11.6, 0.55, 7.95))
	await Arena.warte(lauf, 0.5)
	lauf.pruefe(f.haende.ziel != null and h._tafel.visible, "Am Chilltisch steht eine Taste")
	lauf.pruefe(h._tafel._wort == f.haende.wort and not h._tafel._name.is_empty(), "Mit Handlung und Name: %s, %s" % [h._tafel._wort, h._tafel._name])
	lauf.pruefe(h.get_global_rect().encloses(h._tafel.get_global_rect()), "Ganz im Bild")
	var leuchtet: Hervorhebung = z.get_node("Hervorhebung")
	lauf.pruefe(Hervorhebung.netze(f.haende.ziel).all(func(m: MeshInstance3D) -> bool: return leuchtet.an.has(m)), "Das angesehene Ding leuchtet")
	await Zonenlauf.weg(z, lauf)


## Jedes Ding, das man in die Hand nehmen kann, hat einen Namen
func test_namen() -> void:
	var ohne := []
	for art: String in Sache.ARTEN:
		if Dingname.von_sache(Sache.neu(art)).is_empty() or Dingname.von_substanz(Sache.ARTEN[art].substanz).is_empty():
			ohne.append(art)
	lauf.pruefe(ohne.is_empty(), "Ohne Namen: %s" % [ohne])


func test_marken() -> void:
	var z := await Zonenlauf.neu(lauf, 1)
	lauf.pruefe(z.wegziel().is_finite(), "Die Aufgabe hat eine Marke")
	await Zonenlauf.weg(z, lauf)
	z = await Zonenlauf.neu(lauf, 2)
	lauf.pruefe(not z.wegziel().is_finite(), "Beim Krawall gibt es keine Marke")
	await Zonenlauf.weg(z, lauf)
