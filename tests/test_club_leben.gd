extends RefCounted
## Gäste im Club tun etwas: anstoßen, trinken, rauchen, reden, sich übergeben. Und nur, solange nichts Ernstes läuft.

var lauf: SceneTree


func test_leben() -> void:
	var z := await Zonenlauf.neu(lauf, 2)
	Spiel.fistus.schutz_zeit = 999.0
	var l: ClubLeben = z.gastleben
	for o: Vector3 in [Vector3(2.6, 0.02, 6.6), Vector3(22.0, 0.02, 3.4)]:
		Spiel.fistus.global_position = o
		await Arena.warte(lauf, 40.0)
	for was: String in ["anstossen", "trinken", "rauchen", "reden"]:
		lauf.pruefe(l.gesehen.get(was, 0) >= 2, "%s: %s" % [was, l.gesehen])
	lauf.pruefe(l.gesehen.get("kotzen", 0) >= 1, "Im Hof übergibt sich einer")
	lauf.pruefe(l.gesehen.get("kotzen", 0) <= 2, "Aber nicht ständig: %s" % l.gesehen)
	lauf.pruefe(l.freie().size() >= 4, "Um ihn herum stehen %d Leute" % l.freie().size())
	# Wer wütend ist, liegt oder geht, macht nichts davon
	var g: Gast = l.freie()[0]
	g.werde_wuetend()
	lauf.pruefe(not g in l.freie(), "Wer wütend ist, stößt nicht an")
	z.beginne_pruegelei()
	await Zonenlauf.einmarsch_vorbei(lauf)
	var vorher := l.gesehen.duplicate()
	await Arena.warte(lauf, 5.0)
	lauf.pruefe(l.gesehen == vorher, "In der Prügelei ist Schluss mit gemütlich")
	await Zonenlauf.weg(z, lauf)


## Der Raucherhof ist belebt: mindestens 18 Leute, fast alle in Grüppchen, und die Dinge auf Augenhöhe versperren keinem den Weg.
func test_hof_belebt() -> void:
	var z := await Zonenlauf.neu(lauf, 2)
	var hof := []
	for k: Kaempfer in lauf.get_nodes_in_group("figuren"):
		if k is Gast and ClubAnbauten.HOF.has_point(Vector2(k.global_position.x, k.global_position.z)):
			hof.append(k)
	lauf.pruefe(hof.size() >= 18, "Leute im Raucherhof: %d" % hof.size())
	var zu_zweit := hof.filter(func(a: Gast) -> bool: return hof.any(func(b: Gast) -> bool: return b != a and a.abstand(b) < 2.4)).size()
	lauf.pruefe(zu_zweit >= hof.size() * 0.7, "In Grüppchen stehen oder sitzen %d von %d" % [zu_zweit, hof.size()])
	# Vier Ecken, in jeder ist jemand
	for ecke: Rect2 in [Rect2(15, -7, 8, 9.5), Rect2(22, -7, 7, 9.5), Rect2(15, 2.5, 8, 9.5), Rect2(22, 2.5, 7, 9.5)]:
		var da := hof.filter(func(a: Gast) -> bool: return ecke.has_point(Vector2(a.global_position.x, a.global_position.z))).size()
		lauf.pruefe(da >= 2, "Ecke %s: %d Leute" % [ecke, da])
	await Zonenlauf.weg(z, lauf)
