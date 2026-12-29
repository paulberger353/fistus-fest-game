extends RefCounted
## Meilenstein 9: Till, das Pärchen, der Schminkspiegel, die Entdeckungen und dass man nirgends festhängt
## (L-BACK-01, L-BACK-02, L-GAST-05, L-GAST-06, L-GEGN-03, L-BLACK-03)

var lauf: SceneTree


func _treffer(angriff: String, schaden: float) -> Treffer:
	var t := Treffer.neu(Spiel.fistus, angriff, schaden)
	t.schwer = angriff != "leicht"
	return t


func _bis(frage: Callable, sekunden: float) -> bool:
	for i in int(sekunden * 60.0):
		if frage.call():
			return true
		await lauf.physics_frame
	return frage.call()


func _stelle(ort: Vector3, blick := Vector3.INF) -> void:
	var f := Spiel.fistus
	f.global_position = ort
	f.velocity = Vector3.ZERO
	if blick.is_finite():
		var weg := blick - (ort + Vector3.UP * 1.66)
		f.rotation.y = atan2(-weg.x, -weg.z)
		f.neigung = clampf(atan2(weg.y, Vector2(weg.x, weg.z).length()), -1.2, 1.2)
	await Arena.warte(lauf, 0.1)


## Ohne die Roadies, damit niemand dazwischenschlägt
func _ruhig() -> Zone:
	var z := await Zonenlauf.neu(lauf, 3)
	Spiel.fistus.schutz_zeit = 99999.0
	for k: Kaempfer in lauf.get_nodes_in_group("figuren"):
		if k is Roadie and not k.macht_pause:
			k.free()
	return z


func _sammle(liste: Array, wer: Node) -> Callable:
	var c := func(w: Node3D, text: String, _d: float) -> void:
		if w == wer:
			liste.append(text)
	Ereignisse.sprechblase.connect(c)
	return c


# --- Till -------------------------------------------------------------------

## L-GAST-05: Er redet beim Klauen, bei Treffern und K. o. weiter, wehrt sich nie und ist nur tot still
func test_till() -> void:
	var z := await _ruhig()
	var f := Spiel.fistus
	var t: Till = z.till
	lauf.pruefe(t.leben == 60.0 and t.kennung == "bjoern" and t.name_text == "Till", "Till hat 60 Leben")
	var saetze := []
	var c := _sammle(saetze, t)
	z.vip.oeffne()
	await _stelle(Vector3(6.2, 0.02, -5.4), t.kopf())
	lauf.pruefe(await _bis(func() -> bool: return saetze.size() >= 2, 14.0), "Er redet von selbst: %s" % [saetze])
	lauf.pruefe(saetze.all(func(s: String) -> bool: return s in Texte.alle("bjoern.redet")), "Es sind seine Sätze")
	lauf.pruefe(t.sitzt and t.global_position.distance_to(t.sitz) < 0.05, "Er sitzt auf dem Sofa")
	# Klauen vor seiner Nase
	saetze.clear()
	var tisch: Zerstoerbar = lauf.get_nodes_in_group("zerstoerbar").filter(func(n: Zerstoerbar) -> bool: return n.kennung == "bjoerntisch")[0]
	var vorher := tisch.vorrat.stuecke().size()
	lauf.pruefe(vorher == 15, "Sein Tisch hat 15 Teile")
	for v: Vorrat in z.find_children("*", "Vorrat", true, false):
		if v != tisch.vorrat:
			lauf.pruefe(v.plaetze.size() < 15, "%s ist kleiner" % v.wo)
	tisch.vorrat.entnimm(tisch.vorrat.stuecke()[0])
	f.haende.melde_diebstahl(tisch.global_position)
	lauf.pruefe(await _bis(func() -> bool: return not saetze.is_empty(), 8.0) and saetze[0] in Texte.alle("bjoern.redet"), "Er redet beim Klauen einfach weiter")
	lauf.pruefe(t.tut == Gast.Tut.ALLTAG and not t.wuetend, "Er merkt nichts")
	t.angepinkelt()
	t.beleidigt()
	t.werde_wuetend()
	t.flieh()
	lauf.pruefe(t.tut == Gast.Tut.ALLTAG and not t.wuetend and t.sitzt, "Anpinkeln und beleidigen auch nicht")
	# Treffer
	saetze.clear()
	t.nimm_treffer(_treffer("leicht", 8.0))
	lauf.pruefe(not saetze.is_empty() and saetze[0] in Texte.alle("bjoern.getroffen"), "Getroffen sagt er: %s" % [saetze])
	lauf.pruefe(not t.wuetend and t.sitzt, "Er bleibt sitzen und wehrt sich nicht")
	# K. o.
	saetze.clear()
	t.nimm_treffer(_treffer("tritt", 999.0))
	lauf.pruefe(t.liegt and not t.tot, "K. o.")
	lauf.pruefe(await _bis(func() -> bool: return saetze.size() >= 2, 14.0), "Er redet am Boden weiter: %s" % [saetze])
	lauf.pruefe(saetze[0] in Texte.alle("bjoern.boden"), "Zuerst über die Zielgruppen")
	t.liege_zeit = 0.0
	lauf.pruefe(await _bis(func() -> bool: return t.sitzt and not t.liegt, 25.0), "Danach setzt er sich wieder hin")
	lauf.pruefe(not t.wuetend, "Und ist nicht böse")
	# Tot
	t.leben = 1.0
	var messer := _treffer("messer", 999.0)
	messer.toetet = true
	# Ohne Rasensprenger und Luftballon, die schieben den Tod nur auf
	t.set_meta("einlage", true)
	t.nimm_treffer(messer)
	lauf.pruefe(t.tot, "Ein Messer tötet ihn")
	await Arena.warte(lauf, 2.0)
	saetze.clear()
	await Arena.warte(lauf, 12.0)
	lauf.pruefe(saetze.is_empty(), "Tot ist er still")
	Ereignisse.sprechblase.disconnect(c)
	lauf.pruefe("bjoern" in Spiel.stand.tot, "Der Mord steht im Spielstand")
	await Zonenlauf.weg(z, lauf)
	for tot: bool in [true, false]:
		z = await Zonenlauf.neu(lauf, 3, func() -> void: (Spiel.stand.tot if tot else Spiel.stand.verletzt).append("bjoern"))
		lauf.pruefe((z.till == null) == tot, "Nach dem Laden ist er %s" % ("weg" if tot else "nach einem K. o. wieder da"))
		await Arena.warte(lauf, 0.5)
		await Zonenlauf.weg(z, lauf)


# --- Pärchen ----------------------------------------------------------------

## L-GAST-06: Es steht in jedem Raum schon da, nimmt nie Schaden und wird nur ungesehen umgestellt
func test_paerchen() -> void:
	var z := await _ruhig()
	var f := Spiel.fistus
	var p: Paerchen = z.paar
	# Wie im Spiel: Türen sind zu, bis er sie im Vorbeigehen aufmacht
	for t: Tuer in z.tueren.values():
		t.verschlossen = false
	await Arena.warte(lauf, 0.5)
	var gesehen := [0]
	var vorher := [p.global_position]
	var wache := func() -> void:
		if p.global_position.distance_to(vorher[0]) > 0.01:
			if p.sieht_er(vorher[0]) or p.sieht_er(p.global_position):
				gesehen[0] += 1
			vorher[0] = p.global_position
	lauf.physics_frame.connect(wache)
	# Von Raum zu Raum, immer durch die Tür und mit Blick nach vorn
	for weg: Array in [["vip", Vector3(5, 0.02, 0.3), Vector3(6.5, 0.02, -0.4), Vector3(6.5, 0.02, -4.6)], ["kreuzung", Vector3(10.0, 0.02, 0), Vector3(12.4, 0.02, 0)],
			["spinde", Vector3(13.5, 0.02, 0), Vector3(8.6, 0.02, 0)], ["raucher", Vector3(13.5, 0.02, -2), Vector3(13.5, 0.02, -5.8)], ["instrumente", Vector3(18.5, 0.02, -2), Vector3(18.5, 0.02, -5.8)],
			["flur_ost", Vector3(16, 0.02, 0), Vector3(20.6, 0.02, 0), Vector3(22.0, 0.02, 0)], ["klo", Vector3(23.5, 0.02, -0.6), Vector3(23.5, 0.02, 2.2)],
			["gang", Vector3(1, 0.02, 1), Vector3(1, 0.02, -2.4)], ["vip", Vector3(9.6, 0.02, -11), Vector3(9.6, 0.02, -9.7)], ["gang", Vector3(9.6, 0.02, -8.6), Vector3(9.6, 0.02, -10.8)],
			["kueche", Vector3(12.2, 0.02, 3.2), Vector3(9.7, 0.02, 3.2)], ["garderobe", Vector3(16, 0.02, 3.8), Vector3(16, 0.02, 6.4)], ["kostuem", Vector3(16.0, 0.02, 8.5), Vector3(20.4, 0.02, 7.2), Vector3(22, 0.02, 7.0)], ["lager", Vector3(27.6, 0.02, 0), Vector3(30.4, 0.02, 0)]]:
		await _stelle(weg[1], weg[2] + Vector3.UP * 1.6)
		await Arena.warte(lauf, 0.4)
		for n in range(2, weg.size()):
			var a: Vector3 = weg[n - 1]
			var hin: Vector3 = weg[n] - a
			f.rotation.y = atan2(-hin.x, -hin.z)
			for i in 40:
				f.global_position = a.lerp(weg[n], i / 39.0)
				for t: Tuer in z.tueren.values():
					if not t.offen and Kaempfer.weit(t.global_position, f.global_position) < 1.3:
						t.oeffne()
				await lauf.physics_frame
		await Arena.warte(lauf, 0.3)
		lauf.pruefe(p.hier == weg[0], "%s: Sie stehen schon da (%s)" % [weg[0], p.hier])
	lauf.physics_frame.disconnect(wache)
	lauf.pruefe(gesehen[0] == 0, "Nie vor seinen Augen umgestellt")
	# Solange er hinschaut, bleiben sie
	await _stelle(Vector3(33.5, 0.02, -2.5), p.mitte())
	var nr := p.umgestellt
	await Arena.warte(lauf, 2.0)
	lauf.pruefe(p.umgestellt == nr and p.sieht_er(p.global_position), "Unter seinen Augen bleiben sie stehen")
	# Schläge kommen an: Sie kippen um und rappeln sich wieder auf, Schaden nehmen sie nie
	lauf.pruefe(p.nimm_treffer(_treffer("tritt", 999.0)) and is_instance_valid(p) and not p.is_in_group("figuren"), "Der Tritt sitzt, kein Schaden, nicht zu packen")
	lauf.pruefe(p.liegt(), "Beide kippen um")
	lauf.pruefe(not p.nimm_treffer(_treffer("tritt", 999.0)), "Im Liegen haben sie ihre Ruhe")
	await Arena.warte(lauf, 5.0)
	lauf.pruefe(not p.liegt() and is_instance_valid(p), "Danach stehen sie wieder und knutschen weiter")
	lauf.pruefe(p.nimm_treffer(_treffer("leicht", 5.0)) and not p.liegt(), "Ein leichter Schlag dreht sie nur")
	await Arena.warte(lauf, 1.0)
	# Eine Kabeltrommel auch: Dahinter ist er sicher
	var ort := p.global_position
	var von := ort + Vector3(3.0, 0.6, 0)
	f.global_position = ort + Vector3(-1.4, 0.02, 0)
	f.schutz_zeit = 0.0
	Spiel.koerper.leben = 100.0
	var werfer := Treffer.neu(null, "kabeltrommel", 20.0)
	var g := Geschoss.neu(werfer, Node3D.new(), von, Vector3(-9, 0, 0))
	g.rollt = true
	g.schwere = 0.0
	z.add_child(g)
	var ende := [Vector3.ZERO]
	g.gelandet.connect(func(o: Vector3) -> void: ende[0] = o)
	await Arena.warte(lauf, 1.2)
	lauf.pruefe(ende[0].x > ort.x and Spiel.koerper.leben == 100.0, "Die Trommel prallt ab, bei %.2f vor %.2f" % [ende[0].x, ort.x])
	lauf.pruefe(z.PAAR.size() == 12 and z.PAAR.values().all(func(e: Array) -> bool: return BackstagePlan.raum_bei(e[0]) != ""), "Zwölf Plätze in zwölf Räumen")
	await Zonenlauf.weg(z, lauf)


## Neben ihnen bleibt an jedem Platz mindestens 1 m frei, und kein Laufweg führt hindurch
func test_paerchen_platz() -> void:
	var z := await _ruhig()
	var karte := z.get_world_3d().navigation_map
	var raum := z.get_world_3d().direct_space_state
	for r: String in z.PAAR:
		var ort: Vector3 = z.PAAR[r][0]
		lauf.pruefe(NavigationServer3D.map_get_closest_point(karte, ort).distance_to(ort) > 0.5, "%s: Der Platz liegt neben den Wegen" % r)
		var frei := 0
		for i in 8:
			var frage := PhysicsRayQueryParameters3D.create(ort + Vector3.UP, ort + Vector3.UP + Vector3.RIGHT.rotated(Vector3.UP, i * PI / 4.0) * 1.42, Kaempfer.EBENE_WELT)
			frage.exclude = [z.paar.get_rid()]
			if raum.intersect_ray(frage).is_empty():
				frei += 1
		if r == "lager":
			for e: Vector3 in z.ECKEN:
				lauf.pruefe(e.distance_to(ort) >= 1.5, "Holgers Ecke %s ist frei vom Pärchen" % e)
		lauf.pruefe(frei >= 1, "%s: Daneben ist mindestens 1 m frei, %d von 8 Seiten" % [r, frei])
	await Zonenlauf.weg(z, lauf)


# --- Spiegel ----------------------------------------------------------------

## L-BACK-01: Der Schminkspiegel zeigt ihn ganz und antwortet je Stufe, mit 20 s Pause und nie im Kampf
func test_spiegel() -> void:
	var z := await _ruhig()
	var f := Spiel.fistus
	var s: Spiegel = z.get_node("Schminkspiegel")
	lauf.pruefe(not s.laeuft, "Aus der Ferne läuft er nicht")
	await _stelle(Vector3(15.8, 0.02, 10.5), s.global_position)
	lauf.pruefe(s.laeuft and s._bild.render_target_update_mode == SubViewport.UPDATE_ALWAYS, "Unter 6 m läuft er")
	lauf.pruefe(s._pause <= 0.0, "Noch sagt er nichts")
	var saetze := []
	var c := _sammle(saetze, s._stimme)
	for stufe in [1, 2, 3, 4]:
		saetze.clear()
		Spiel.stand.dauerhaft.wahnsinn = [0.0, 30.0, 60.0, 90.0][stufe - 1]
		s._pause = 0.0
		await _stelle(Vector3(13.1, 0.02, 10.5), s.global_position)
		var st: int = Spiel.koerper.stufe()
		lauf.pruefe(st == stufe and saetze.size() == 1 and saetze[0] in Texte.alle("spiegel.%d" % stufe), "Stufe %d: %s" % [stufe, saetze])
		lauf.pruefe(s.abbild.get_meta("stufe") == stufe, "Das Abbild hat den Kopf der Stufe %d" % stufe)
		lauf.pruefe(await _bis(s.zwinkert, 1.0) and s._lid.visible, "Es zwinkert")
		await Arena.warte(lauf, 0.4)
		lauf.pruefe(not s._lid.visible, "Und nur kurz")
	saetze.clear()
	await Arena.warte(lauf, 17.0)
	lauf.pruefe(saetze.is_empty(), "20 s Pause")
	await Arena.warte(lauf, 4.0)
	lauf.pruefe(saetze.size() == 1, "Danach der nächste Satz")
	# Er ist ganz zu sehen, der kopflose Körper nicht
	var kopf := s.abbild.skelett.find_bone("Head")
	lauf.pruefe(s.abbild.skelett.get_bone_pose_scale(kopf).x > 0.9 and f.figur.skelett.get_bone_pose_scale(kopf).x < 0.1, "Das Abbild hat einen Kopf")
	for m: GeometryInstance3D in f.figur.find_children("*", "GeometryInstance3D", true, false):
		if m.layers & s._kamera.cull_mask:
			lauf.pruefe(false, "Doppelt im Spiegel: " + str(m.name))
	for m: GeometryInstance3D in s.abbild.find_children("*", "GeometryInstance3D", true, false):
		if m.layers & f.kamera.cull_mask:
			lauf.pruefe(false, "Ohne Spiegel zu sehen: " + str(m.name))
	Spiel.stand.kleidung.append("taucherbrille")
	var teile := s.abbild.skelett.get_child_count()
	await Arena.warte(lauf, 0.1)
	lauf.pruefe(s.abbild.skelett.get_child_count() > teile, "Neue Kleidung ist auch im Spiegel")
	# Im Kampf schweigt er
	s._pause = 0.0
	saetze.clear()
	var r := Roadie.neu(Vector3(18, 0.02, 12), Roadie.freies_aussehen(lauf))
	z.add_child(r)
	r.werde_wuetend()
	s._pause = 0.0
	await Arena.warte(lauf, 0.3)
	lauf.pruefe(saetze.is_empty(), "Im Kampf schweigt er")
	r.free()
	await _stelle(Vector3(18.2, 0.02, 10.5), Vector3(20, 1.6, 10.5))
	lauf.pruefe(not s.laeuft and f.figur.find_children("*", "GeometryInstance3D", true, false).all(func(m: Node) -> bool: return not m.has_meta("ebene")), "Weggeschaut: Er ist aus, der Körper wie vorher")
	Ereignisse.sprechblase.disconnect(c)
	await Zonenlauf.weg(z, lauf)


# --- Entdeckungen und Fallen --------------------------------------------------

func test_kopf_faellt() -> void:
	var z := await Zonenlauf.neu(lauf, 3)
	Spiel.fistus.schutz_zeit = 0.0
	await _stelle(Vector3(16, 0.02, -3.6), Vector3(16, 0.6, -5))
	var kopf: Faellt = z.find_children("*", "Faellt", true, false).filter(func(k: Faellt) -> bool: return k.kennung == "backstage_kopf")[0]
	var winde: Faellt.Trittziel = z.get_node("Winde")
	var r: Roadie = z.flur_leute[0]
	r.global_position = Vector3(16.4, 0.02, 0.4)
	z.holger.global_position = Vector3(19.0, 0, 0.0)
	winde.nimm_treffer(_treffer("leicht", 5.0))
	lauf.pruefe(not kopf.kaputt, "Ein leichter Schlag reicht nicht")
	var leben := r.leben
	winde.nimm_treffer(_treffer("tritt", 5.0))
	await Arena.warte(lauf, 0.7)
	lauf.pruefe(kopf.kaputt and kopf.truemmer.visible and not kopf.heil.visible, "Ein Tritt, der Kopf liegt unten")
	lauf.pruefe(r.liegt or r.leben <= leben - 40.0, "Er trifft, wer darunter steht: %.0f von %.0f" % [r.leben, leben])
	lauf.pruefe(z.holger.leben == z.holger.leben_max, "Zwei Meter weiter passiert nichts")
	lauf.pruefe(not winde.nimm_treffer(_treffer("tritt", 5.0)), "Das geht nur einmal")
	lauf.pruefe("backstage_kopf" in Spiel.stand.zerstoert, "Er bleibt unten, auch im Spielstand")
	for n: String in ["backstage_strahler_1", "backstage_strahler_2", "backstage_discokugel"]:
		var k: Faellt = z.find_children("*", "Faellt", true, false).filter(func(e: Faellt) -> bool: return e.kennung == n)[0]
		k.nimm_treffer(_treffer("tritt", 5.0))
		await Arena.warte(lauf, 0.7)
		lauf.pruefe(k.kaputt and k.truemmer.global_position.y < 0.1, "%s liegt unten" % n)
	await Zonenlauf.weg(z, lauf)


## Alle sieben Entdeckungen tun etwas, dazu der Automat
func test_entdeckungen() -> void:
	var z := await _ruhig()
	var f := Spiel.fistus
	var taten := []
	var c := func(art: String, _o: Vector3, _w: Node) -> void: taten.append(art)
	Ereignisse.schandtat.connect(c)
	lauf.pruefe(z.bau.riss.entdeckungen.size() == 9, "Sieben Entdeckungen, Windmaschine und Kater auf der Karte")
	for e: Dictionary in z.bau.riss.entdeckungen:
		lauf.pruefe(Texte.gibt_es(e.name), e.name + " hat einen Text")
	# Automat
	var a: Faellt.Trittziel = z.get_node("Automat")
	var fach: Vorrat = z.find_children("*", "Vorrat", true, false).filter(func(v: Vorrat) -> bool: return v.wo == "automat")[0]
	a.nimm_treffer(_treffer("tritt", 5.0))
	lauf.pruefe(fach.stuecke().is_empty(), "Ein Tritt: noch nichts")
	a.nimm_treffer(_treffer("tritt", 5.0))
	lauf.pruefe(fach.stuecke().size() == 4 and fach.stuecke()[0].sache.art == "flasche_radler", "Zwei Tritte: vier Radler")
	# Torte essen
	Spiel.koerper.leben = 50.0
	var torte: Node = z.get_node("Torte")
	await _stelle(Vector3(7.55, 0.02, 3.2), torte.global_position + Vector3.UP * 0.3)
	torte.teil.benutze(f)
	await Arena.warte(lauf, 1.4)
	lauf.pruefe(absf(Spiel.koerper.leben - 65.0) < 0.6 and torte.kaputt, "Torte gibt 15 Leben: %.1f" % Spiel.koerper.leben)
	lauf.pruefe(not "torte" in taten and not torte.teil.aktiv, "Essen ist erlaubt, aber nur einmal")
	# Thron
	Spiel.koerper.drang = 80.0
	await _stelle(Vector3(26.0, 0.02, 3.6), Vector3(27.3, 0.6, 2.5))
	z.get_node("Thron").benutze(f)
	await Arena.warte(lauf, 2.0)
	lauf.pruefe(Spiel.koerper.drang < 1.0 and "thron" in taten, "Der Thron löst den Harndrang und zählt: %s" % [taten])
	# Kontrabass
	await _stelle(Vector3(18.2, 0.02, -8.4), Vector3(17, 1.0, -8.45))
	var zahl := z.find_children("*", "Vorrat", true, false).size()
	for i in 4:
		lauf.pruefe(z.find_children("*", "Vorrat", true, false).size() == zahl, "Zupfer %d: noch nichts" % (i + 1))
		z.get_node("Kontrabass").benutze(f)
		await Arena.warte(lauf, 0.7)
	var neu: Array = z.find_children("*", "Vorrat", true, false)
	lauf.pruefe(neu.size() == zahl + 1 and neu.any(func(v: Vorrat) -> bool: return v.stuecke().size() == 2 and v.stuecke()[0].sache.art == "schnaps"), "Beim vierten Mal zwei Schnaps")
	# Socke
	await _stelle(Vector3(14, 0.02, -8.2), Vector3(14, 2.5, -9))
	var raucher: Array = lauf.get_nodes_in_group("figuren").filter(func(k: Kaempfer) -> bool: return k is Roadie and BackstagePlan.raum_bei(k.global_position) == "raucher")
	lauf.pruefe(raucher.size() >= 1, "In der Raucherkammer raucht jemand")
	z.get_node("Socke").benutze(f)
	await Arena.warte(lauf, 1.6)
	lauf.pruefe(lauf.get_nodes_in_group("lose_sachen").filter(func(s: Node) -> bool: return s.sache.art == "joint").size() >= 2, "Aus der Socke fallen zwei Joints")
	lauf.pruefe(raucher.all(func(r: Roadie) -> bool: return r.geht and not r.wuetend), "Es piept, die Raucher gehen")
	lauf.pruefe(await _bis(func() -> bool: return raucher.all(func(r: Variant) -> bool: return not is_instance_valid(r) or BackstagePlan.raum_bei(r.global_position) != "raucher"), 25.0), "Sie sind draußen")
	# Till sein Kunde vier
	taten.clear()
	Spiel.koerper.drang = 60.0
	var socken: Node3D = z.get_node("kunde_vier")
	await _stelle(Vector3(3.6, 0.62, -3.7), socken.global_position)
	Input.action_press("pinkeln")
	await Arena.warte(lauf, 1.6)
	Input.action_release("pinkeln")
	await Arena.warte(lauf, 0.3)
	lauf.pruefe(taten.count("kunde_vier") == 1 and Wertung.punkte("kunde_vier") == 60, "400 linke Socken, 60 Punkte: %s" % [taten])
	lauf.pruefe(z.till.tut == Gast.Tut.ALLTAG, "Till merkt nichts")
	# Ausguck
	await _stelle(Vector3(40.4, 2.82, -7.0), Vector3(41.2, 3.7, -7.35))
	z.get_node("Fernglas").benutze(f)
	lauf.pruefe(Spiel.szene is Fernblick, "Durchs Fernglas sieht man Udo")
	await lauf.process_frame
	var masken: Array = Spiel.szene.find_children("*", "Control", true, false).filter(func(m: Control) -> bool: return m is Fernblick.Maske)
	lauf.pruefe(masken.size() == 1 and masken[0].size.y > 500.0, "Mit rundem Rand wie bei einem Fernglas")
	Spiel.szene.zeit = 99.0
	await Zonenlauf.szene_vorbei(lauf)
	await Arena.warte(lauf, 0.2)
	lauf.pruefe(Spiel.szene == null and f.global_position.y > 2.5, "Danach steht er wieder oben")
	# Nest auf dem Kabelboden
	var nest: Array = z.find_children("*", "Vorrat", true, false).filter(func(v: Vorrat) -> bool: return BackstagePlan.raum_bei(v.global_position) == "kabelboden")
	lauf.pruefe(nest.size() == 1 and nest[0].stuecke().size() == 3, "Im Nest liegen zwei Bier und ein Tütchen")
	Ereignisse.schandtat.disconnect(c)
	await Zonenlauf.weg(z, lauf)


func test_torte_ist_nicht_fuer_dich() -> void:
	for art: String in ["schlag", "strahl"]:
		var z := await _ruhig()
		var taten := []
		var c := func(a: String, _o: Vector3, _w: Node) -> void: taten.append(a)
		Ereignisse.schandtat.connect(c)
		var torte: Node = z.get_node("Torte")
		if art == "schlag":
			torte.nimm_treffer(_treffer("leicht", 5.0))
		else:
			torte.pinkel_an(0.6)
		lauf.pruefe(taten == ["torte"] and torte.kaputt, "%s: %s" % [art, taten])
		await lauf.process_frame
		lauf.pruefe(torte.modell().get_child_count() == 1, "Übrig bleibt Brei")
		Ereignisse.schandtat.disconnect(c)
		Spiel.stand.zerstoert.clear()
		await Zonenlauf.weg(z, lauf)


## Wo sein Kopf steckte, bleibt ein Loch. Ein Tritt macht es auch, dann zählt es als Schandtat.
func test_loch_im_portraet() -> void:
	for durch_tritt in [false, true]:
		var z := await _ruhig()
		var taten := []
		var c := func(a: String, _o: Vector3, _w: Node) -> void: taten.append(a)
		Ereignisse.schandtat.connect(c)
		var l: Zerstoerbar = z.get_node("Leinwand")
		lauf.pruefe(not l.kaputt and l.modell() == null, "Vorher ist es ganz")
		if durch_tritt:
			l.nimm_treffer(_treffer("tritt", 5.0))
		else:
			var s := Filmriss.new()
			s.ort = "portraet"
			s.starte(z)
			s.zeit = 5.01
			await Arena.warte(lauf, 0.1)
			s.zeit = 8.01
			await Arena.warte(lauf, 0.1)
			s.ende()
			taten.erase("blackout")
		lauf.pruefe(l.kaputt and l.modell() != null and "portraet_loch" in Spiel.stand.zerstoert, "Danach bleibt ein Loch")
		lauf.pruefe(taten == (["zerstoeren"] if durch_tritt else []), "Schandtaten: %s" % [taten])
		Ereignisse.schandtat.disconnect(c)
		await Zonenlauf.weg(z, lauf)
		z = await Zonenlauf.neu(lauf, 3, func() -> void: Spiel.stand.zerstoert.append("portraet_loch"))
		lauf.pruefe(z.get_node("Leinwand").kaputt and z.get_node("Leinwand").modell() != null, "Auch nach dem Laden")
		await Zonenlauf.weg(z, lauf)


# --- Nie festhängen ----------------------------------------------------------

## Kommt man von hier zu dem Ziel, das die Marke zeigt? Verschlossen sind nur die Lagertüren.
func _kommt_hin(z: Zone, was: String) -> void:
	var f := Spiel.fistus
	var ziel: Vector3 = z.wegziel()
	var karte := z.get_world_3d().navigation_map
	var unten := NavigationServer3D.map_get_closest_point(karte, Vector3(ziel.x, f.global_position.y if ziel.y > 2.9 else 0.0, ziel.z))
	var weg := NavigationServer3D.map_get_path(karte, f.global_position, unten, true)
	lauf.pruefe(ziel.is_finite() and weg.size() > 0 and Kaempfer.weit(weg[-1], unten) < 0.6, "%s: Der Weg zum Ziel ist frei, von %s bis %s, gesucht %s" % [was, f.global_position, weg[-1] if weg.size() > 0 else "nichts", unten])
	lauf.pruefe(not z.aufgabe().is_empty(), "%s: Die Aufgabe steht da" % was)


## Filmriss in jedem Raum und in jedem Schritt: Danach geht es weiter
func test_filmriss_ueberall() -> void:
	for schritt in 5:
		var z := await Zonenlauf.neu(lauf, 3)
		var f := Spiel.fistus
		var h: Holger = z.holger
		f.schutz_zeit = 99999.0
		if schritt == 1:
			await _stelle(Vector3(12.4, 0.02, 0))
			lauf.pruefe(await _bis(func() -> bool: return z.schritt_nr == z.Schritt.FLUR, 3.0), "Holger hat gefragt")
		if schritt >= 2:
			await _stelle(Vector3(13, 0.02, 0))
			h.nimm_treffer(_treffer("tritt", 5.0))
			await _bis(func() -> bool: return h.lage == Holger.Lage.GARDEROBE, 9.0)
		if schritt >= 3:
			z.garderobe.oeffne()
			await _stelle(Vector3(16, 0.02, 6.6))
		if schritt >= 4:
			h.nimm_treffer(_treffer("tritt", 45.0))
			await _bis(func() -> bool: return h.lage == Holger.Lage.LAGER, 12.0)
		var orte := ["flur", "vip", "kueche", "gang_west", "gang_nord", "kabelboden", "garderobe", "klo", "kreuzung", "raucher", "instrumente", "kostuem", "flur_ost"]
		if schritt == 4:
			orte.append("lager")
		for r: String in orte:
			var g: Rect2 = BackstagePlan.RAEUME[r].flaeche
			var o := Vector3(g.get_center().x, BackstagePlan.boden(r) + 0.05, g.get_center().y)
			if r == "kueche":
				o = Vector3(6, 0.05, 3.3)
			elif r == "kreuzung":
				o = Vector3(12.4, 0.05, 1.0)
			if schritt == 1:
				lauf.pruefe(z.schritt_nr == z.Schritt.FLUR, "Vor %s steht Holger noch am Pult" % r)
			f.global_position = o
			await lauf.physics_frame
			var s := Filmriss.new()
			s.starte(z)
			s.zeit = 5.01
			await lauf.process_frame
			await lauf.process_frame
			s.zeit = 8.01
			await lauf.process_frame
			await lauf.process_frame
			s.ende()
			await Arena.warte(lauf, 0.3)
			_kommt_hin(z, "Schritt %d, Filmriss in %s" % [schritt, r])
		await Zonenlauf.weg(z, lauf)


## Verlieren in jedem Schritt: Die Zone beginnt neu und lässt sich spielen
func test_verlieren() -> void:
	for schritt in 4:
		var z := await Zonenlauf.neu(lauf, 3)
		# Wie beim Betreten der Zone
		Spiel.speichere()
		var h: Holger = z.holger
		if schritt >= 1:
			await _stelle(Vector3(13, 0.02, 0))
			h.nimm_treffer(_treffer("tritt", 5.0))
			await _bis(func() -> bool: return h.lage == Holger.Lage.GARDEROBE, 9.0)
		if schritt >= 2:
			h.nimm_treffer(_treffer("tritt", 45.0))
			z.garderobe.oeffne()
			await _stelle(Vector3(16, 0.02, 6.6))
			await _bis(func() -> bool: return h.lage == Holger.Lage.LAGER, 12.0)
		if schritt >= 3:
			await _stelle(Vector3(31, 0.02, 0))
			lauf.pruefe(Spiel.stand.merker.get("speicher", "") == "lager", "Im Lager ist gespeichert")
		Spiel.koerper.nimm_schaden(9999.0, false)
		await Arena.warte(lauf, 0.2)
		lauf.pruefe(await _bis(func() -> bool: return Spiel.szene is Niederlage, 6.0), "Schritt %d: verloren" % schritt)
		if Spiel.szene is Niederlage:
			lauf.pruefe(Spiel.szene._kulisse.art == "kiste", "Zwei Roadies packen ihn ein")
		# Das Spiel lädt selbst neu, am Anfang oder am Zwischenspeicher
		lauf.pruefe(await _bis(func() -> bool: return Spiel.laedt, 14.0), "Danach wird geladen")
		z.queue_free()
		await _bis(func() -> bool: return not Spiel.laedt and Spiel.zone != null and Spiel.zone != z and Spiel.fistus != null, 60.0)
		z = Spiel.zone
		await Zonenlauf.szene_vorbei(lauf)
		await Arena.warte(lauf, 0.3)
		_kommt_hin(z, "Nach der Niederlage in Schritt %d" % schritt)
		lauf.pruefe(z.schritt_nr == [z.Schritt.ANKUNFT, z.Schritt.TUER, z.Schritt.TUER, z.Schritt.LAGER][schritt] and z.holger.leben > 0.0, "Schritt %d geht weiter bei %d" % [schritt, z.schritt_nr])
		lauf.pruefe(Spiel.koerper.leben == 100.0, "Mit vollem Leben")
		await Zonenlauf.weg(z, lauf)


## An beiden Zwischenspeichern ist links und rechts vom Bierkasten Platz, und Holger zählt als Gegner der Niederlage
func test_zwischenspeicher_platz() -> void:
	for kennung: String in ["garderobe", "lager"]:
		var z := await Zonenlauf.neu(lauf, 3, func() -> void:
			Spiel.stand.merker.speicher = kennung
			Spiel.stand.merker.speicher_wert = 100.0
			Spiel.stand.dauerhaft.niederlagen["holger"] = 3)
		Spiel.fistus.schutz_zeit = 999.0
		var kasten := Vector3(14.95, 0, 4.4) if kennung == "garderobe" else Vector3(26.5, 0, -1.1)
		var mitleid: Node3D = z.get_node_or_null("Mitleid")
		lauf.pruefe(mitleid != null, "%s: Nach drei Niederlagen steht der Kasten aus Mitleid da" % kennung)
		await lauf.physics_frame
		var form := BoxShape3D.new()
		form.size = Vector3(0.4, 0.5, 0.3)
		var frage := PhysicsShapeQueryParameters3D.new()
		frage.shape = form
		frage.collision_mask = Kaempfer.EBENE_WELT
		for s: float in [-1.0, 1.0]:
			frage.transform.origin = kasten + Vector3(s * 0.42, 0.3, 0)
			var im_weg := z.get_world_3d().direct_space_state.intersect_shape(frage).filter(func(t: Dictionary) -> bool: return t.collider.global_position.distance_to(mitleid.global_position) > 0.4)
			lauf.pruefe(im_weg.is_empty(), "%s: Neben dem Kasten ist frei (%.0f) %s" % [kennung, s, im_weg.map(func(t: Dictionary) -> Vector3: return t.collider.global_position)])
		form.size = Vector3(0.6, 0.2, 0.4)
		frage.transform.origin = mitleid.global_position + Vector3.UP * 0.05
		lauf.pruefe(z.get_world_3d().direct_space_state.intersect_shape(frage).size() == 1, "%s: Auch der Kasten aus Mitleid steht frei" % kennung)
		if kennung == "lager":
			lauf.pruefe(z.gegner_name() == "holger", "Im Lager heißt der Gegner Holger")
			z.holger.leben = 1.0
			z.holger.nimm_treffer(_treffer("tritt", 50.0))
			await Arena.warte(lauf, 0.3)
			lauf.pruefe(not Spiel.stand.dauerhaft.niederlagen.has("holger") and z.gegner_name().is_empty(), "Besiegt: Die Niederlagen gegen ihn sind vergessen")
		await Zonenlauf.weg(z, lauf)


## Der Laufsteg ist kein sicherer Platz: Die Roadies steigen hinauf, und Holger ruft erst wieder, wenn sie oben sind
func test_laufsteg_ist_nicht_sicher() -> void:
	for ort: Vector3 in [Vector3(35.5, 2.82, -7.2), Vector3(30.0, 2.82, -7.0), Vector3(41.0, 2.82, -7.2)]:
		var z := await Zonenlauf.neu(lauf, 3)
		z.oeffne_lager()
		z.holger.global_position = Vector3(38, 0, -3)
		z.holger.lage = Holger.Lage.LAGER
		z.schritt_nr = z.Schritt.LAGER
		z._ruft = 1.0
		await _stelle(ort)
		Spiel.fistus.schutz_zeit = 0.0
		Spiel.koerper.leben = 100.0
		var oben := func() -> bool: return z.lager_leute.any(func(r: Variant) -> bool: return is_instance_valid(r) and r.global_position.y > ort.y - 0.8)
		lauf.pruefe(await _bis(oben, 15.0), "%s: Ein Roadie kommt herauf" % ort)
		lauf.pruefe(z.holger.rufe_uebrig() == 3, "%s: Bis dahin behält Holger seine Zettel" % ort)
		lauf.pruefe(await _bis(func() -> bool: return Spiel.koerper.leben < 100.0, 15.0), "%s: Oben wird man getroffen" % ort)
		await Zonenlauf.weg(z, lauf)


## Steht etwas in Holgers Ecke, rennt er nicht ewig dagegen, sondern in eine andere
func test_holger_steckt_nicht_fest() -> void:
	var z := await _ruhig()
	var h: Holger = z.holger
	z.set_physics_process(false)
	h.global_position = Vector3(35, 0, 0)
	h.lage = Holger.Lage.LAGER
	await _stelle(Vector3(31.4, 0.02, 0.4))
	var klotz := Bau.koerper(Vector3(2.4, 2, 2.4))
	klotz.position = z.ECKEN[1] + Vector3.UP
	z.add_child(klotz)
	lauf.pruefe(await _bis(func() -> bool: return h._ecke == z.ECKEN[1], 2.0), "Er will in die versperrte Ecke")
	lauf.pruefe(await _bis(func() -> bool: return h.geduckt > 0.0, 10.0) and Kaempfer.weit(h.global_position, z.ECKEN[1]) > 2.0, "Und duckt sich in einer anderen, bei %s" % h.global_position)
	await Zonenlauf.weg(z, lauf)


## Auf jedem Kampfplatz liegt etwas zum Werfen, und mindestens zwei Dinge fallen um oder gehen zu Bruch
func test_kampfplaetze() -> void:
	var z := await _ruhig()
	for r: String in ["kreuzung", "garderobe", "lager"]:
		var werfen := 0
		for s: Node in lauf.get_nodes_in_group("benutzbar"):
			if s is Vorrat.Stueck and s.sache.art.begins_with("flasche") and BackstagePlan.raum_bei(s.global_position) == r:
				werfen += 1
		var hier := func(n: Node3D) -> bool: return BackstagePlan.raum_bei(n.global_position + Vector3.UP * 0.1) == r
		var um: int = lauf.get_nodes_in_group("zerstoerbar").filter(func(n: Node) -> bool: return n is Zerstoerbar and not n is Kistenstapel and hier.call(n)).size()
		var bruch: int = lauf.get_nodes_in_group("zerstoerbar").filter(func(n: Node) -> bool: return n is Kistenstapel and hier.call(n)).size() + z.find_children("*", "Faellt", true, false).filter(func(n: Node3D) -> bool: return BackstagePlan.raum_bei(Vector3(n.global_position.x, 0.1, n.global_position.z)) == r).size()
		lauf.pruefe(werfen >= 1, "%s: %d Flaschen zum Werfen" % [r, werfen])
		lauf.pruefe(um >= 1, "%s: %d Dinge zum Umwerfen" % [r, um])
		lauf.pruefe(bruch >= 1, "%s: %d Dinge zum Zerschlagen" % [r, bruch])
	await Zonenlauf.weg(z, lauf)


## L-GEGN-03: Auch das Messer macht Holger nur K. o.
func test_holger_und_messer() -> void:
	var z := await _ruhig()
	var h: Holger = z.holger
	h.lage = Holger.Lage.LAGER
	h.leben = 5.0
	var m := _treffer("messer", 999.0)
	m.toetet = true
	h.nimm_treffer(m)
	lauf.pruefe(h.liegt and not h.tot, "Er liegt, lebt aber")
	await Zonenlauf.weg(z, lauf)


## L-BACK-02: Außer den wenigen Leuten mit Bändchen kommt hier kein Gast herein, und die bleiben auf ihrem Platz
func test_nur_mit_baendchen() -> void:
	var z := await Zonenlauf.neu(lauf, 3)
	var mit_baendchen := 0
	for k: Kaempfer in lauf.get_nodes_in_group("figuren"):
		if k is Gast and k.kennung.is_empty():
			mit_baendchen += 1
			lauf.pruefe(z.LEUTE.any(func(l: Array) -> bool: return Kaempfer.weit(k.global_position, l[0]) < 1.0) or k.treiben.sitzt, "Der Gast bei %s steht auf seinem Platz" % k.global_position.snappedf(0.1))
		else:
			lauf.pruefe(k is Roadie or k is Holger or k is Till, "%s gehört hierher" % k.name_text)
	lauf.pruefe(mit_baendchen == z.LEUTE.size() + 1, "Genau die Leute mit Bändchen: %d" % mit_baendchen)
	await Zonenlauf.weg(z, lauf)


## Jeder Bodenbelag klingt, und jeder Klang ist da
func test_boden() -> void:
	var z := await _ruhig()
	var da := {}
	for r: String in BackstagePlan.RAEUME:
		da[BackstagePlan.RAEUME[r].klang] = true
	lauf.pruefe(da.size() >= 5, "Mindestens fünf Böden: %s" % [da.keys()])
	for k: String in da:
		lauf.pruefe(Ton.gibt_es(k), k + " ist aufgenommen")
	lauf.pruefe(z.schritt_bei(Vector3(6, 0, 3.3)) == "schritt_fliesen" and z.schritt_bei(Vector3(35, 2.8, -7.2)) == "schritt_gitter", "Küche Fliesen, Laufsteg Gitter")
	await Zonenlauf.weg(z, lauf)


## Gezeichnet werden nur Räume, in die man hineinsehen kann. Was man sieht, fehlt nie.
func test_nur_sichtbare_raeume() -> void:
	var z := await _ruhig()
	var s: BackstageSicht = z.get_node("Sicht")
	# Holger soll nicht fliehen und dabei Türen aufstoßen
	z.set_physics_process(false)
	lauf.pruefe(s.lichter.size() == 4 and not "" in s.lichter.values(), "Vier Lichter mit Schatten: %s" % [s.lichter.values()])
	lauf.pruefe(BackstagePlan.RAEUME.keys().all(func(r: String) -> bool: return s.raeume.has(r) or r in ["automat", "windfang", "spinde"]), "Jeder Raum lässt sich ausblenden")
	lauf.pruefe(not "garderobe" in s.raeume_ab(Vector3(16, 1.6, 2)) and not "lager" in s.raeume_ab(Vector3(16, 1.6, 0)), "Garderobe und Lager sind zu")
	z.garderobe.oeffne()
	lauf.pruefe("garderobe" in s.raeume_ab(Vector3(16, 1.6, 2)) and not "garderobe" in s.raeume_ab(Vector3(1, 1.6, 0)), "Offen sieht man von der Kreuzung hinein, vom Eingang nicht")
	lauf.pruefe("kreuzung" in s.raeume_ab(Vector3(1, 1.6, 0)), "Vom Eingang sieht man die Kreuzung")
	await _stelle(Vector3(16, 0.02, 2), Vector3(16, 1.6, 8))
	z.garderobe.schliesse()
	await lauf.process_frame
	await lauf.process_frame
	lauf.pruefe(s.raeume.garderobe[0].visible and z.garderobe != null and not z.garderobe.offen, "Während die Tür zufällt, bleibt der Raum dahinter stehen")
	await Arena.warte(lauf, 1.6)
	lauf.pruefe(not s.raeume.garderobe[0].visible and s.raeume.kreuzung[0].visible, "Dann ist er weg")
	# Gegenprobe mit Strahlen, erst mit geschlossenen, dann mit offenen Türen
	var raum := z.get_world_3d().direct_space_state
	for offen: bool in [false, true]:
		if offen:
			z.oeffne_lager()
			for t: Tuer in z.tueren.values():
				t.oeffne()
		await Arena.warte(lauf, 1.6)
		var gesehen := 0
		var fehlt := {}
		for n: String in BackstagePlan.RAEUME:
			for stelle: Vector2 in [Vector2(0.5, 0.5), Vector2(0.2, 0.3), Vector2(0.8, 0.7), Vector2(0.15, 0.85), Vector2(0.85, 0.15)]:
				var g: Rect2 = BackstagePlan.RAEUME[n].flaeche
				var von := Vector3(g.position.x + g.size.x * stelle.x, BackstagePlan.boden(n) + 1.66, g.position.y + g.size.y * stelle.y)
				var liste := s.raeume_ab(von)
				for m: String in BackstagePlan.RAEUME:
					var h: Rect2 = BackstagePlan.RAEUME[m].flaeche
					for i in 72:
						var nach := Vector3(h.position.x + h.size.x * (0.08 + 0.168 * (i % 6)), BackstagePlan.boden(m) + [0.4, 2.0][i / 36], h.position.y + h.size.y * (0.08 + 0.168 * (i / 6 % 6)))
						if raum.intersect_ray(PhysicsRayQueryParameters3D.create(von, nach, Kaempfer.EBENE_WELT)).is_empty():
							gesehen += 1
							if not m in liste:
								fehlt["%s -> %s" % [n, m]] = [von, nach]
		lauf.pruefe(gesehen > 1000 and fehlt.is_empty(), "Türen offen %s: %d freie Blicke, es fehlt %s" % [offen, gesehen, fehlt])
	await Zonenlauf.weg(z, lauf)


## Bei offenen Türen: In jede Richtung ist jedes Feld da, das ein freier Blick trifft, sonst fast nichts
func test_felder_im_blick() -> void:
	var z := await _ruhig()
	var s: BackstageSicht = z.get_node("Sicht")
	z.set_physics_process(false)
	z.oeffne_lager()
	for t: Tuer in z.tueren.values():
		t.oeffne()
	await Arena.warte(lauf, 0.6)
	var raum := z.get_world_3d().direct_space_state
	var k: Camera3D = Spiel.fistus.kamera
	var gesehen := 0
	var fehlt := {}
	var da := 0
	var alle := 0
	s.set_process(false)
	Spiel.fistus.set_process(false)
	Spiel.fistus.set_physics_process(false)
	for n: String in BackstagePlan.RAEUME:
		var g: Rect2 = BackstagePlan.RAEUME[n].flaeche
		for stelle: Vector2 in [Vector2(0.5, 0.5), Vector2(0.2, 0.25), Vector2(0.8, 0.8)]:
			for grad in range(0, 360, 45):
				for kipp: float in [0.0, -0.7, 1.2]:
					k.global_transform = Transform3D(Basis.from_euler(Vector3(kipp, deg_to_rad(grad), 0)), Vector3(g.position.x + g.size.x * stelle.x, BackstagePlan.boden(n) + 1.66, g.position.y + g.size.y * stelle.y))
					s._process(0.016)
					for r: String in s._felder:
						for f: Array in s._felder[r]:
							var m: MeshInstance3D = f[0]
							var mitte: Vector2 = f[1].get_center()
							var hell := m.is_visible_in_tree() and m.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
							alle += 1
							da += int(hell)
							var ziel := Vector3(mitte.x, BackstagePlan.boden(r) + 1.5 if BackstagePlan.RAEUME.has(r) else 0.3, mitte.y)
							if not hell and k.is_position_in_frustum(ziel) and raum.intersect_ray(PhysicsRayQueryParameters3D.create(k.global_position, ziel, Kaempfer.EBENE_WELT)).is_empty():
								fehlt["%s -> %s" % [n, r]] = [k.global_position, grad, kipp, ziel]
							elif hell and k.is_position_in_frustum(ziel):
								gesehen += 1
	lauf.pruefe(gesehen > 1000 and fehlt.is_empty(), "%d Felder im Bild, es fehlt %s" % [gesehen, fehlt])
	lauf.pruefe(da < alle * 0.4, "Höchstens 40 % der Felder werden gezeichnet: " + "%.2f" % (float(da) / alle))
	Spiel.fistus.set_process(true)
	Spiel.fistus.set_physics_process(true)
	await Zonenlauf.weg(z, lauf)


## Nie mehr als zwei Lichter mit Schatten, das im eigenen Raum ist dabei, und keins springt an oder aus
func test_hoechstens_zwei_schatten() -> void:
	var stufe: String = Einstellungen.werte.grafikstufe
	Einstellungen.werte.grafikstufe = "hoch"
	var z := await _ruhig()
	var s: BackstageSicht = z.get_node("Sicht")
	z.set_physics_process(false)
	s.mit_schatten = true
	z.oeffne_lager()
	for t: Tuer in z.tueren.values():
		t.oeffne()
	var meiste := 0
	var sprung := 0.0
	var fehlt := []
	var vorher := {}
	# Einmal quer durch: Küche, Kreuzung, Garderobe, zurück, Flur Ost, Lager
	var weg: Array[Vector3] = [Vector3(5.7, 0.02, 5), Vector3(10, 0.02, 3.2), Vector3(16, 0.02, 3), Vector3(16, 0.02, 12), Vector3(16, 0.02, 3), Vector3(20, 0.02, 0), Vector3(36, 0.02, 0)]
	Spiel.fistus.global_position = weg[0]
	await Arena.warte(lauf, 1.0)
	for i in range(1, weg.size()):
		var schritte := ceili(weg[i - 1].distance_to(weg[i]) / 0.08)
		for j in schritte:
			Spiel.fistus.global_position = weg[i - 1].lerp(weg[i], (j + 1.0) / schritte)
			await lauf.process_frame
			var an: Array = s.lichter.keys().filter(func(l: Light3D) -> bool: return l.shadow_enabled)
			meiste = maxi(meiste, an.size())
			for l: Light3D in s.lichter:
				var staerke := l.shadow_opacity if l.shadow_enabled else 0.0
				sprung = maxf(sprung, absf(staerke - vorher.get(l, staerke)))
				vorher[l] = staerke
		await Arena.warte(lauf, 0.9)
		var hier := BackstagePlan.raum_bei(weg[i] + Vector3.UP)
		for l: Light3D in s.lichter:
			vorher[l] = l.shadow_opacity if l.shadow_enabled else 0.0
			if s.lichter[l] == hier and vorher[l] < 1.0:
				fehlt.append(hier)
	lauf.pruefe(meiste == 2, "Zwei Lichter mit Schatten auf dem ganzen Weg: %d" % meiste)
	lauf.pruefe(sprung < 0.15, "Schatten blenden über: %.2f" % sprung)
	lauf.pruefe(fehlt.is_empty(), "Im eigenen Raum ist der Schatten ganz da: %s" % [fehlt])
	Einstellungen.werte.grafikstufe = "niedrig"
	Einstellungen.geaendert.emit()
	await Arena.warte(lauf, 0.2)
	lauf.pruefe(s.lichter.keys().all(func(l: Light3D) -> bool: return not l.shadow_enabled), "Auf der niedrigen Stufe wirft hier kein Licht Schatten")
	Einstellungen.werte.grafikstufe = stufe
	Einstellungen.geaendert.emit()
	await Zonenlauf.weg(z, lauf)
