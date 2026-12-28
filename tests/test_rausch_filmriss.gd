extends RefCounted
## Filmriss mit allen acht Aufwach-Orten und den Fundstücken (Pflichtenheft, Kapitel 9)

var lauf: SceneTree


## L-SUBST-03: Nach 12,5 s Überschäumen Blackout von 8 s, danach Pegel 45 an einem anderen Ort der Zone
## L-BLACK-05: Danach trägt er eins der fünf Fundstücke, das er vorher nicht trug
func test_ablauf() -> void:
	var z := await Zonenlauf.neu(lauf, 1)
	var k := Spiel.koerper
	var f := Spiel.fistus
	k.steht_still = false
	f.gehalten = false
	k.leben = 63.0
	k.wirke("schnaps")
	k.wirke("pilze")
	Spiel.hand = Sache.neu("flasche_gruen")
	Spiel.stand.kleidung = ["taucherbrille", "brautschleier"]
	var vorher := f.global_position
	var arten := []
	var merke := func(art: String, _o: Vector3, _w: Node) -> void: arten.append(art)
	Ereignisse.schandtat.connect(merke)
	k.pegel = 112.0
	await Arena.warte(lauf, 2.0)
	Ereignisse.krawatte.emit("Zu viel! Finger in den Hals, K! Oder gute Nacht.", 4.0)
	await Arena.warte(lauf, 0.3)
	var kasten: Rect2 = z.anzeige._schaum._feld.get_rect()
	lauf.pruefe(z.anzeige._schaum.visible and z.anzeige.blasen.belegt().all(func(r: Rect2) -> bool: return not r.intersects(kasten)), "Keine Sprechblase liegt unter dem Kasten zur Überdosis")
	await Arena.warte(lauf, 9.8)
	lauf.pruefe(Spiel.szene == null and k.schaeumt, "Nach 12,1 s ist er noch da")
	await Arena.warte(lauf, 0.8)
	lauf.pruefe(Spiel.szene is Filmriss, "Nach 12,5 s reißt der Film")
	var s: Filmriss = Spiel.szene
	while s.zeit < 2.0:
		await lauf.process_frame
	var tafel: Label = s._tafel.get_node("Satz")
	lauf.pruefe(tafel.text in Texte.alle("filmriss"), "Tafel: " + tafel.text)
	while s.zeit < 8.1:
		await lauf.process_frame
	lauf.pruefe(not s.naechstes_ziel().is_empty(), "Nach 8 s kann er aufstehen")
	Input.action_press("benutzen")
	await lauf.process_frame
	await lauf.process_frame
	Input.action_release("benutzen")
	var ab := s.zeit
	var zuletzt := ab
	while Spiel.szene and zuletzt < 12.0:
		zuletzt = s.zeit
		await lauf.process_frame
	lauf.pruefe(Spiel.szene == null, "Er ist frei")
	lauf.pruefe(absf(zuletzt - ab - 1.5) < 0.2, "Er befreit sich in 1,5 s, war %.2f" % (zuletzt - ab))
	lauf.pruefe(absf(k.pegel - 45.0) < 0.5, "Pegel danach 45, ist %.1f" % k.pegel)
	lauf.pruefe(absf(k.leben - 63.0) < 1.0, "Das Leben bleibt, ist %.1f" % k.leben)
	lauf.pruefe(k.wirkungen.is_empty(), "Alle Substanzen sind vorbei")
	lauf.pruefe(Spiel.hand == null, "Die Hand ist leer")
	lauf.pruefe(f.schutz_zeit > 4.5, "5 s Schutz")
	lauf.pruefe(f.global_position.distance_to(vorher) > 2.0, "Er ist woanders aufgewacht")
	lauf.pruefe("blackout" in arten, "Der Filmriss ist eine Schandtat")
	var neu := Spiel.stand.kleidung.filter(func(t: String) -> bool: return not t in ["taucherbrille", "brautschleier"])
	lauf.pruefe(neu.size() == 1 and neu[0] in Aussehen.FUNDSTUECKE, "Neues Fundstück: %s" % [Spiel.stand.kleidung])
	Ereignisse.schandtat.disconnect(merke)
	await Zonenlauf.weg(z, lauf)


## L-BLACK-05: Nie eins, das er schon trägt, und je Körperstelle nur eins
func test_fundstuecke() -> void:
	var a := await Arena.neu(lauf)
	var gesehen := {}
	for i in 200:
		var vorher: Array = Spiel.stand.kleidung.duplicate()
		var teil := Filmriss.waehle_fundstueck()
		gesehen[teil] = true
		if i == 0 or teil in vorher:
			lauf.pruefe(not teil in vorher, "Trägt er schon: " + teil)
		Filmriss.ziehe_an(teil)
		var stellen := {}
		for t: String in Spiel.stand.kleidung:
			stellen[Aussehen.stelle(t)] = true
		if stellen.size() != Spiel.stand.kleidung.size() or i == 199:
			lauf.pruefe(stellen.size() == Spiel.stand.kleidung.size(), "Je Stelle nur eins: %s" % [Spiel.stand.kleidung])
	lauf.pruefe(gesehen.size() == 5, "Alle fünf kommen vor")
	Aussehen.wende_an(Spiel.fistus.figur)
	lauf.pruefe(Spiel.fistus.figur.skelett.find_children("*", "BoneAttachment3D", false, false).size() >= 4, "Er trägt sie auch wirklich")
	await Arena.weg(a, lauf)


## L-BLACK-06: Alle Orte gehen, auch wenn die Leute dort liegen oder ein Ort brennt, und er steht danach frei
func test_alle_orte() -> void:
	for nummer: int in Aufwachort.ORTE:
		var z := await Zonenlauf.neu(lauf, nummer)
		await Arena.warte(lauf, 0.3)
		for k: Kaempfer in z.get_tree().get_nodes_in_group("figuren"):
			if k is Gast or k is Roadie:
				k.liegt = true
		for ort: String in Aufwachort.ORTE[nummer]:
			var s := Filmriss.new()
			s.ort = ort
			s.starte(z)
			s.zeit = 5.01
			await lauf.process_frame
			await lauf.process_frame
			lauf.pruefe(s.platz != null and s.platz.ort == ort, "Er wacht auf: " + ort)
			s.zeit = 8.01
			await lauf.process_frame
			await lauf.process_frame
			s.ende()
			await Arena.warte(lauf, 0.4)
			var f := Spiel.fistus
			lauf.pruefe(f.global_position.distance_to(s.platz.boden if is_instance_valid(s) else f.global_position) < 1.8, ort + ": steht am Platz")
			var frei := 0
			for grad in [0, 90, 180, 270]:
				if not f.test_move(f.global_transform, Vector3.FORWARD.rotated(Vector3.UP, deg_to_rad(grad)) * 0.6):
					frei += 1
			lauf.pruefe(frei >= 2 and f.is_on_floor(), "%s: Er kommt weg, %d Seiten frei, Höhe %.2f" % [ort, frei, f.global_position.y])
		# Nie zweimal derselbe, und ein brennender Ort fällt aus
		var beide: Array = Aufwachort.ORTE[nummer]
		Spiel.stand.dauerhaft["filmriss_ort"] = beide[0]
		lauf.pruefe(Aufwachort.waehle(z) == beide[1], "Nicht zweimal hintereinander " + beide[0])
		var feuer := Node3D.new()
		feuer.add_to_group("feuer")
		z.add_child(feuer)
		feuer.global_position = Aufwachort.lage(beide[1])
		lauf.pruefe(Aufwachort.waehle(z) == beide[0], beide[1] + " brennt, also " + beide[0])
		await Zonenlauf.weg(z, lauf)


## L-BLACK-06: Jede Tafel aus A.5 passt auf den Bildschirm
func test_tafeln() -> void:
	var alle := Texte.alle("filmriss")
	lauf.pruefe(alle.size() >= 5, "Es gibt %d Tafeln" % alle.size())
	for t: String in alle:
		var l := Flaechen.text(t, 48, "blase")
		var hoch := l.get_theme_font("font").get_multiline_string_size(t, HORIZONTAL_ALIGNMENT_CENTER, 1300, 48).y
		lauf.pruefe(hoch <= 240.0, "Passt: " + t)
		l.free()


## L-SUBST-05: Der Gegner erholt sich um 20 %, wartet und fällt nie in eine frühere Phase zurück
func test_boss() -> void:
	var z := await Zonenlauf.neu(lauf, 4)
	z.starte_boss("ingo", 2)
	await Arena.warte(lauf, 0.3)
	var b: Boss = z.ingo
	for p: Array in [[b.kerben[0] - b.leben_max * 0.25, b.leben_max * 0.2], [b.kerben[0] - 5.0, 5.0]]:
		b.leben = p[0]
		var vorher := b.leben
		var s := Filmriss.new()
		s.starte(z)
		await lauf.process_frame
		s.ende()
		lauf.pruefe(absf(b.leben - vorher - p[1]) < 0.5, "Er erholt sich um %.0f, soll %.0f" % [b.leben - vorher, p[1]])
		lauf.pruefe(b.phase == 2 and b.leben <= b.kerben[0], "Die Phase bleibt")
		lauf.pruefe(b.pause > 4.0 and b.angriff.is_empty(), "Er wartet")
		await Arena.warte(lauf, 0.2)
	await Zonenlauf.weg(z, lauf)
