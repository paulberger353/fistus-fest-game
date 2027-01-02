extends RefCounted
## Das Ende des Spiels: Schild, Schmieren, Schlussgag, Partyfotos und Endabrechnung.

var lauf: SceneTree


# --- Schild ---------------------------------------------------------------

func test_schild_reisst() -> void:
	var s := Neonschild.neu("UDOPIA")
	s.position = Vector3(0, 5.6, 0)
	lauf.root.add_child(s)
	var was: Array[String] = []
	s.reisst.connect(func(w: String, _o: Vector3) -> void: was.append(w))
	s.zerlege(1.0)
	var hoch := s.global_position.y
	var tiefste := 99.0
	var schraeg := 0.0
	var t := 0.0
	while t < 8.4:
		t += 1.0 / 60.0
		s.stelle(t)
		if s.lage == Neonschild.Lage.AM_SEIL:
			schraeg = maxf(schraeg, -s.rotation.z)
			lauf.pruefe(s.halterung(0).distance_to(Vector3(-s.breit / 2.0 * Neonschild.SEIL_BEI, 5.6 + Neonschild.HOCH / 2.0, 0)) < 0.05, "Es dreht sich um das linke Seil") if int(t * 60.0) % 40 == 0 else null
		for h in 2:
			tiefste = minf(tiefste, s.to_global(Vector3((h * 2 - 1) * s.breit / 2.0, -Neonschild.HOCH / 2.0, 0)).y) if s.lage in [Neonschild.Lage.AM_SEIL, Neonschild.Lage.AM_BODEN] else tiefste
	lauf.pruefe(was.find("kabel") > was.find("seil") and was.find("kabel") < was.rfind("seil"), "Erst reißt ein Seil, dann das Kabel: %s" % [was.slice(0, 5)])
	lauf.pruefe(was.count("seil") == 2 and was.count("kracht") == 1 and was.count("teil") == 6, "Dann das zweite Seil, und alle sechs Buchstaben schlagen auf: %s" % [was])
	lauf.pruefe(was.find("kracht") > was.rfind("seil"), "Es kracht erst, wenn nichts mehr hält")
	lauf.pruefe(schraeg > 0.5, "Es hängt vorher richtig schief: %.2f" % schraeg)
	lauf.pruefe(tiefste > 0.95, "Keine Ecke steckt im Boden: %.2f" % tiefste)
	lauf.pruefe(s.lage == Neonschild.Lage.KAPUTT and s.global_position.y < 2.0 and hoch > 5.0, "Unten ist es kaputt")
	var orte := s.teile.map(func(n: Node3D) -> Vector3: return n.global_position)
	s.liegt()
	for i in orte.size():
		lauf.pruefe(orte[i].distance_to(s.teile[i].global_position) < 0.05, "Buchstabe %d liegt schon, wo er liegen bleibt" % i)
	s.free()


## Übersprungen sieht es genauso aus
func test_schild_uebersprungen() -> void:
	var s := Neonschild.neu("UDOPIA")
	s.position = Vector3(0, 5.6, 0)
	lauf.root.add_child(s)
	s.liegt()
	lauf.pruefe(s.teile.size() == 6 and s.global_position.y < 2.0, "Alles liegt")
	s.stelle(200.0)
	lauf.pruefe(s.teile[3].global_position.y < 3.0, "Und bleibt liegen")
	s.free()


func test_seil() -> void:
	var stoff := StandardMaterial3D.new()
	var s := Seil.neu(Vector3(0, 5, 0), Vector3(1, 3, 0), 0.02, stoff, 16, 1.3)
	lauf.root.add_child(s)
	for i in 120:
		s.rechne(1.0 / 60.0)
	lauf.pruefe(s._punkte[0].distance_to(Vector3(0, 5, 0)) < 0.01 and s._punkte[-1].distance_to(Vector3(1, 3, 0)) < 0.01, "Fest an beiden Enden")
	lauf.pruefe(s._punkte[10].y < 3.75, "Zu lang hängt es durch: %.2f" % s._punkte[10].y)
	s.boden = 0.0
	s.unten_fest = false
	s.reisse(0.5)
	for i in 180:
		s.rechne(1.0 / 60.0)
	lauf.pruefe(s._punkte[7].y > 3.0 and s._punkte[-1].y < 0.1, "Der obere Rest baumelt, der untere liegt am Boden")
	for p in s._punkte:
		lauf.pruefe(p.is_finite() and p.length() < 12.0, "Nichts fliegt davon")
	s.free()


# --- Schmieren ------------------------------------------------------------

## Der Körper gleitet: Er folgt der Hand ohne Ruck und ohne zu rasen
func test_schmieren_ruhig() -> void:
	var a := Auflegen.new()
	var z := Node3D.new()
	lauf.root.add_child(z)
	a._schrift = Auflegen._neue_schrift(z, -20.0)
	a._plane()
	var je := int(1.0 / 60.0 / Auflegen.TAKT)
	var tempi: Array[float] = []
	var ruck := 0.0
	for i in range(2 * je, a._steht.size(), je):
		var v := (a._steht[i] - a._steht[i - je]) * 60.0
		var davor := (a._steht[i - je] - a._steht[i - 2 * je]) * 60.0
		tempi.append(v.length())
		ruck = maxf(ruck, (v - davor).length() * 60.0)
	var schnell := tempi.find(tempi.max()) / 60.0
	tempi.sort()
	var meist := tempi[int(tempi.size() * 0.9)]
	print("Schmieren: Bahn %.1f m, Körper meist unter %.1f m/s, höchstens %.1f bei %.1f s, %.0f m/s²" % [a._schrift.laenge(), meist, tempi[-1], schnell, ruck])
	lauf.pruefe(meist < 5.0 and tempi[-1] < 9.0, "Körper meist unter %.1f, höchstens %.1f m/s" % [meist, tempi[-1]])
	lauf.pruefe(a._fertig[-1] <= Auflegen.STOLZ and a._fertig[-1] > 7.0, "Fertig nach %.1f s" % a._fertig[-1])
	z.free()
	a.free()


func test_schrift_waechst() -> void:
	var s := Schmierschrift.neu("Fistus  fest", 1.35)
	lauf.root.add_child(s)
	lauf.pruefe(s.buchstaben() == 10, "Zehn Buchstaben")
	s.stelle(2.5)
	lauf.pruefe(s.get_child(1).visible and s.get_child(2).visible and not s.get_child(3).visible, "Der dritte ist halb fertig")
	lauf.pruefe(absf(float((s.get_child(2) as MeshInstance3D).material_override.get_shader_parameter("fertig")) - 0.5) < 0.01, "Halb geschrieben")
	var vorher := s.stift(0.0)
	var weiter := 0.0
	var sprung := 0.0
	for i in range(1, 1001):
		var p := s.stift(i * 0.01)
		weiter += p.distance_to(vorher)
		if int(i * 0.01) == int((i - 1) * 0.01):
			sprung = maxf(sprung, p.distance_to(vorher))
		vorher = p
	lauf.pruefe(s.stift(9.99).x > s.stift(0.0).x + 5.0 and weiter > 15.0, "Die Flasche fährt die ganze Schrift ab: %.1f m" % weiter)
	lauf.pruefe(sprung < 1.2, "Ohne große Sprünge im Buchstaben: %.2f" % sprung)
	s.free()


func test_auflegen() -> void:
	var z := await Zonenlauf.neu(lauf, 4)
	await Arena.warte(lauf, 0.3)
	z.springe_zu("auflegen")
	await lauf.process_frame
	var a: Auflegen = Spiel.szene
	var schild := Werte.zahl("szenen", "dauer.schild")
	var schmiert := Werte.zahl("szenen", "dauer.schmieren")
	var ganz := schild + schmiert + Werte.zahl("szenen", "dauer.lied")
	var nah := 0
	var geprueft := 0
	var orte := {}
	var weit := 0.0
	var ruck := 0.0
	var zuletzt := -1.0
	var tempo := 0.0
	while is_instance_valid(a) and not a.beendet and a.zeit < ganz + 1.0:
		await lauf.process_frame
		if not is_instance_valid(a) or a.beendet:
			break
		var t := a.zeit - schild
		if t > 0.1 and t < Auflegen.STOLZ - 0.02:
			# Das Tempo wechselt nie sprunghaft
			var schnell := a.meter(t) - a.meter(t - 1.0 / 60.0)
			if zuletzt >= 0.0:
				ruck = maxf(ruck, absf(schnell - zuletzt))
			zuletzt = schnell
			tempo = maxf(tempo, schnell)
		if t > Auflegen.TEMPO[0][0] + 0.05 and t < Auflegen.STOLZ - 0.05:
			var spitze: Vector3 = a._schrift.bei(a.meter(t)).ort
			var flasche: Node3D = a._flaschen[a._seite]
			geprueft += 1
			# Wo die Tülle in der wirklichen Hand läge
			var tuelle: Vector3 = flasche.global_position + flasche.global_basis.y.normalized() * Auflegen.FLASCHE + a._arm.hand[a._seite] - a._arm.ziele[a._seite]
			weit = maxf(weit, tuelle.distance_to(spitze))
			if tuelle.distance_to(spitze) < 0.04:
				nah += 1
			orte[roundi(a._figur.position.x)] = true
	lauf.pruefe(geprueft > 300 and nah == geprueft, "Hand, Flasche und Strich passen in jedem Bild zusammen: %d von %d, höchstens %.3f m" % [nah, geprueft, weit])
	lauf.pruefe(ruck < tempo * 0.08, "Das Tempo springt nie: höchstens %.4f m je Bild bei %.3f m" % [ruck, tempo])
	lauf.pruefe(orte.size() >= 5, "Er kommt an der ganzen Wand vorbei: %s" % [orte.keys()])
	lauf.pruefe(Spiel.szene is Pultsprung and z.raum.ingo_schild.global_position.y < 2.0, "Danach kommt der Sprung vom Pult")
	if Spiel.szene:
		Spiel.szene.ende()
	await Arena.warte(lauf, 0.3)
	lauf.pruefe(z.party != null, "Danach läuft die Party")
	# Mit der Kippe zündet er etwas an und bleibt darin stehen
	var brand := Brennbar.am_ort("test_holz", Spiel.fistus.global_position, Vector3.ONE)
	z.add_child(brand)
	brand.entzuende(brand.global_position)
	await Arena.warte(lauf, 1.8)
	var leben := Spiel.koerper.leben
	await Arena.warte(lauf, 1.0)
	lauf.pruefe(brand.im_feuer(Spiel.fistus.global_position) and Spiel.koerper.leben == leben, "Auf der Party tut auch Feuer nicht weh")
	brand.loesche()
	var schrift: Schmierschrift = z.get_node("Schmierschrift")
	lauf.pruefe(schrift != null and schrift.get_children().all(func(n: Node3D) -> bool: return n.visible), "Alles steht an der Wand")
	await Zonenlauf.weg(z, lauf)


# --- Schlussgag -----------------------------------------------------------

func test_schlussgag() -> void:
	var z := await Zonenlauf.neu(lauf, 4)
	await Arena.warte(lauf, 0.3)
	z.springe_zu("schlussgag")
	await lauf.process_frame
	var s: Schlussgag = Spiel.szene
	var stuecke: Array[String] = []
	var muede := 0.0
	while is_instance_valid(s) and not s.beendet and s.zeit < 20.0:
		if s.zeit < 11.5 and (stuecke.is_empty() or stuecke[-1] != Ton.musikstueck):
			stuecke.append(Ton.musikstueck)
		if s.film and s.film.durchgang() == 4 and s.zeit < 11.4:
			muede = s.film._lacher.filter(func(f: Figur) -> bool: return f.grundhaltung == "muede").size() / float(s.film._lacher.size())
		await lauf.process_frame
	lauf.pruefe(stuecke.filter(func(n: String) -> bool: return n.begins_with("cancan")).size() == 5, "Fünfmal dasselbe Lied: %s" % [stuecke])
	lauf.pruefe(muede == 1.0, "Beim fünften Mal jubelt keiner mehr")
	lauf.pruefe(await _bis(func() -> bool: return Spiel.szene is Endabrechnung, 1.0), "Danach kommt die Endabrechnung")
	await Zonenlauf.weg(z, lauf)


# --- Fotos ----------------------------------------------------------------

func _foto(art: String, zone: int, zeit: float) -> Dictionary:
	return {"datei": "%s_%.0f.jpg" % [art, zeit], "art": art, "zone": zone, "zeit": zeit}


func test_fotoplatz() -> void:
	var fotos: Array = []
	lauf.pruefe(Fotograf.platz_fuer(fotos, 1, "klauen") == 0, "Das erste geht immer")
	fotos.append(_foto("klauen", 1, 0))
	lauf.pruefe(Fotograf.platz_fuer(fotos, 1, "klauen") == -1 and Fotograf.platz_fuer(fotos, 2, "klauen") == -1, "Klauen reicht einmal")
	for i in 5:
		fotos.append(_foto("flug", 1, i + 1))
	lauf.pruefe(Fotograf.platz_fuer(fotos, 1, "flug") == 6, "Fliegende gern öfter")
	fotos.append(_foto("feuer", 1, 7))
	fotos.append(_foto("kotzen", 1, 8))
	lauf.pruefe(Fotograf.platz_fuer(fotos, 1, "flug") == -1, "Bei acht ist die Zone voll")
	lauf.pruefe(Fotograf.platz_fuer(fotos, 1, "dixi") == 5, "Eine neue Art ersetzt das letzte Bild der häufigsten")
	lauf.pruefe(Fotograf.platz_fuer(fotos, 2, "flug") == 8, "In der nächsten Zone ist wieder Platz")


func test_auswahl() -> void:
	var fotos: Array = []
	for i in 8:
		fotos.append(_foto("flug", 1, i))
	for i in 8:
		fotos.append(_foto(["klauen", "pinkeln", "flug", "flug", "ko", "flug", "reste", "feuer"][i], 2, 10 + i))
	fotos.append(_foto("ko", 3, 30))
	fotos.append(_foto("boss", 4, 40))
	fotos.append(_foto("ausziehen", 4, 41))
	var acht := Fotograf.waehle(fotos)
	lauf.pruefe(acht.size() == 8, "Acht Bilder: %d" % acht.size())
	var arten := {}
	var zonen := {}
	for i in acht.size():
		arten[acht[i].art] = int(arten.get(acht[i].art, 0)) + 1
		zonen[acht[i].zone] = true
		lauf.pruefe(i == 0 or acht[i].zeit >= acht[i - 1].zeit, "Der Reihe nach")
	lauf.pruefe(arten.values().max() <= 2, "Höchstens zwei je Art: %s" % arten)
	lauf.pruefe(zonen.size() == 4, "Aus jeder Zone eins")
	lauf.pruefe(Fotograf.waehle([]).is_empty() and Fotograf.waehle([_foto("ko", 2, 1)]).size() == 1, "Auch mit wenigen")


func test_kommentare() -> void:
	var alle := Texte.alle("foto.kommentar")
	var pisse := alle.filter(func(s: String) -> bool: return "PISSE" in s)[0] as String
	var hose := alle.filter(func(s: String) -> bool: return "meine Hose an" in s)[0] as String
	for arten: Array in [["ko", "feuer", "klauen", "boss", "reste", "flug", "tot_messer", "kotzen"], ["pinkeln", "ko", "ausziehen", "flug", "anpinkeln", "feuer", "boss", "dixi"]]:
		var k := Endabrechnung.kommentare(arten)
		for i in arten.size():
			lauf.pruefe(not k[i].is_empty() and k.count(k[i]) == 1, "Zu %s ein eigener Satz: %s" % [arten[i], k[i]])
			lauf.pruefe(k[i] != pisse or arten[i] in Fotograf.PINKELN, "Pisse nur beim Pinkeln")
			lauf.pruefe(k[i] != hose or arten[i] == "ausziehen", "Die Hose nur beim Ausziehen")
	lauf.pruefe(pisse in Endabrechnung.kommentare(["ko", "pinkeln"]), "Beim Pinkeln kommt er auch")


func test_fotograf() -> void:
	var z := await Zonenlauf.neu(lauf, 1)
	await Arena.warte(lauf, 0.5)
	var f: Fotograf = z.get_node("Fotograf")
	f._seit = 99.0
	var vorher: int = Spiel.stand.fotos.size()
	Ereignisse.schandtat.emit("klauen", Spiel.fistus.global_position, null)
	lauf.pruefe(await _bis(func() -> bool: return Spiel.stand.fotos.size() == vorher + 1, 3.0), "Eine Schandtat, ein Bild")
	lauf.pruefe(Spiel.stand.fotos[-1].art == "klauen" and int(Spiel.stand.fotos[-1].zone) == 1, "Mit Art und Zone")
	Ereignisse.schandtat.emit("feuer", Spiel.fistus.global_position, null)
	await Arena.warte(lauf, 0.5)
	lauf.pruefe(Spiel.stand.fotos.size() == vorher + 1, "Dazwischen liegen sechs Sekunden")
	# Während das Bild entsteht, geht ihm die Sache in der Hand kaputt. Der Rest ist trotzdem wieder zu sehen.
	Spiel.hand = Sache.neu("klappstuhl")
	await Arena.warte(lauf, 0.2)
	var netze: Array = Spiel.fistus.figur.find_children("*", "GeometryInstance3D", true, false).map(func(m: GeometryInstance3D) -> Array: return [m, m.layers])
	var versteckt := f._zeige_abbild()
	var stuhl := Spiel.fistus.figur.sache_in_hand("Left")
	lauf.pruefe(stuhl != null and versteckt.keys().any(func(m: Node) -> bool: return stuhl == m or stuhl.is_ancestor_of(m)), "Der Stuhl ist fürs Foto versteckt")
	stuhl.free()
	f._zeige_wieder(versteckt)
	lauf.pruefe(netze.all(func(n: Array) -> bool: return not is_instance_valid(n[0]) or n[0].layers == n[1]), "Danach ist alles wieder da")
	f._abbild.visible = false
	Spiel.hand = null
	# Standorte: rundum frei oder nichts, immer mit freier Sicht
	for ort: Vector3 in [Vector3(0, 0.02, 0), Vector3(-8, 0.02, -2), Spiel.fistus.global_position]:
		Spiel.fistus.global_position = ort
		await lauf.physics_frame
		var t := f._suche()
		if t != Transform3D():
			var hin: Vector3 = t.origin - Spiel.fistus.global_position
			var weit := Vector2(hin.x, hin.z).length()
			lauf.pruefe(weit > 1.9 and weit < 3.6 and hin.y > 0.9 and hin.y < 2.3, "Zwei bis dreieinhalb Meter weg: %.1f" % weit)
	await Zonenlauf.weg(z, lauf)


# --- Endabrechnung --------------------------------------------------------

func test_endabrechnung() -> void:
	var z := await Zonenlauf.neu(lauf, 4)
	Spiel.stand.punkte = 61240
	Spiel.stand.statistik = {"liter": 7.92, "ko": 58.0, "braende": 3.0}
	Spiel.stand.merker["ruf"] = {"1": {"dixi": Ruf.schwelle("dixi")}}
	var bild := Image.create(96, 72, false, Image.FORMAT_RGB8)
	var e := Endabrechnung.new()
	e.starte(z)
	lauf.pruefe(e.teil == Endabrechnung.Teil.URKUNDE, "Ohne Fotos geht es mit der Urkunde los")
	e.ende()
	await lauf.process_frame
	e = Endabrechnung.new()
	e.starte(z)
	# Bilder von Hand, ohne Grafikkarte gibt es keine
	e._urkunde.queue_free()
	for i in 3:
		e.bilder.append({"bild": bild, "art": "ko", "text": "Satz %d" % i})
	e.teil = -1
	e._naechster_teil()
	lauf.pruefe(e.teil == Endabrechnung.Teil.FOTOS and absf(e.dauer_teil() - 10.5) < 0.01, "Dreieinhalb Sekunden je Foto")
	var folge: Array[int] = []
	var a := Time.get_ticks_msec()
	while is_instance_valid(e) and not e.beendet and Time.get_ticks_msec() - a < 60000:
		if folge.is_empty() or folge[-1] != e.teil:
			folge.append(e.teil)
			if e.teil == Endabrechnung.Teil.BON:
				await _bis(func() -> bool: return e.zeit - e._ab > 5.0, 6.0)
				lauf.pruefe(e._zahlen[0].text.ends_with("61240") and e._zahlen[1].text == "7,9" and e._zahlen[5].text == "58" and e._zahlen[10].text == "3", "Die Zahlen stimmen: %s" % [e._zahlen.map(func(l: Label) -> String: return l.text)])
				lauf.pruefe(e._zahlen.size() == Endabrechnung.ZEILEN.size() + 1, "Alle Werte stehen da")
				lauf.pruefe(e._bon.get_children().any(func(l: Node) -> bool: return l is Label and l.text == Texte.text("ruf.bon") % [1, Ruf.TATEN.size()]), "Ganz unten die Gerüchte")
		await lauf.process_frame
	lauf.pruefe(str(folge) == "[0, 1, 2, 3]", "Fotos, Titel, Statistik, Abspann: %s" % [folge])
	await Zonenlauf.weg(z, lauf)


## Ein Tastendruck springt zum nächsten Foto und zum nächsten Teil, ein Dauerdruck nicht
func test_weiter_mit_taste() -> void:
	var z := await Zonenlauf.neu(lauf, 4)
	var e := Endabrechnung.new()
	e.starte(z)
	for teil in [1, 2, 3]:
		lauf.pruefe(e.teil == teil, "Teil %d" % teil)
		var k := InputEventKey.new()
		k.keycode = KEY_E
		k.pressed = true
		e._input(k)
		lauf.pruefe(e.teil == teil, "Der letzte Schlag überspringt nichts")
		await _bis(func() -> bool: return e.zeit - e._ab > Endabrechnung.FRUEHESTENS + 0.05, 2.0)
		k.echo = true
		e._input(k)
		lauf.pruefe(e.teil == teil, "Gehalten zählt nicht")
		k.echo = false
		e._input(k)
	lauf.pruefe(e.beendet, "Nach dem Abspann ist Schluss")
	await Zonenlauf.weg(z, lauf)


## Weiter geht es mit Klick und Taste. Anhalten, Mausrad und Fensterwechsel überspringen nichts.
func test_blaettert_nicht() -> void:
	var taste := func(k: Key, alt := false) -> InputEventKey:
		var e := InputEventKey.new()
		e.keycode = k
		e.physical_keycode = k
		e.alt_pressed = alt
		e.pressed = true
		return e
	var maus := func(k: MouseButton) -> InputEventMouseButton:
		var e := InputEventMouseButton.new()
		e.button_index = k
		e.pressed = true
		return e
	for e: InputEvent in [taste.call(KEY_E), taste.call(KEY_SPACE), taste.call(KEY_ENTER), maus.call(MOUSE_BUTTON_LEFT), maus.call(MOUSE_BUTTON_RIGHT)]:
		lauf.pruefe(Endabrechnung.blaettert(e), "Blättert: " + e.as_text())
	for e: InputEvent in [taste.call(KEY_ESCAPE), taste.call(KEY_TAB, true), taste.call(KEY_ALT), taste.call(KEY_PRINT), taste.call(KEY_VOLUMEUP), maus.call(MOUSE_BUTTON_WHEEL_UP), maus.call(MOUSE_BUTTON_WHEEL_DOWN), InputEventMouseMotion.new()]:
		lauf.pruefe(not Endabrechnung.blaettert(e), "Blättert nicht: " + e.as_text())


## „Überspringen" steht im Pausenmenü nur, solange die Party läuft
func test_party_ueberspringen() -> void:
	Spiel.merke_gesehen(Party.KENNUNG)
	var z := await Zonenlauf.neu(lauf, 4)
	z.springe_zu("party")
	await Arena.warte(lauf, 0.4)
	Spiel.szene.ende()
	await Arena.warte(lauf, 0.4)
	var da := func() -> bool:
		var p := Pausenmenue.new()
		Spiel.pause = p
		lauf.root.add_child(p)
		var gibt: bool = p.find_children("*", "Button", true, false).any(func(b: Button) -> bool: return b.text.begins_with(Texte.text("menue.ueberspringen")))
		p.schliesse()
		await lauf.process_frame
		return gibt
	lauf.pruefe(await da.call(), "Während der Party lässt sie sich überspringen")
	z.party.ueberspringe()
	await Arena.warte(lauf, 0.2)
	lauf.pruefe(not await da.call(), "Danach nicht mehr")
	await Zonenlauf.weg(z, lauf)


func test_lizenzen() -> void:
	var t := FileAccess.get_file_as_string("res://texte/lizenzen.txt")
	for name_: String in ["Godot", "Quaternius", "Kay Lousberg", "Kenney", "Lilita One", "Bungee", "Courier Prime", "Pacifico"]:
		lauf.pruefe(name_ in t, "%s steht im Abspann" % name_)
	lauf.pruefe(t.count("\n") < 20, "Kurz genug für zwanzig Sekunden")


func _bis(ist: Callable, hoechstens: float) -> bool:
	for i in int(hoechstens * 60.0):
		if ist.call():
			return true
		await lauf.process_frame
	return false
