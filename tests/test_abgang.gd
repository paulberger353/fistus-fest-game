extends RefCounted
## L-KAMPF-17: Gegner an festen Orten unterbringen. Orte, Ablauf, Abbruch, Spielstand, Tasten, Udo.

## Darin darf er stecken, auch mit dem Kopf in der Wand des Dings
const DRIN := ["klo", "dixi", "container", "trommel", "box", "thron", "eiswanne"]

var lauf: SceneTree


func _orte(z: Zone) -> Array[Abgangsort]:
	var l: Array[Abgangsort] = []
	for o: Abgangsort in lauf.get_nodes_in_group("abgangsorte"):
		if z.is_ancestor_of(o):
			l.append(o)
	return l


func _ort(z: Zone, art: String) -> Abgangsort:
	for o in _orte(z):
		if o.art == art and o.frei():
			return o
	return null


func _opfer(z: Node, ort: Vector3) -> Kaempfer:
	var k := Kaempfer.new()
	k.position = ort
	k.figur = Figur.spielfigur("gast_03")
	k.add_child(k.figur)
	z.add_child(k)
	return k


## Räumt die Leute weg, sie stören sonst beim Zählen
func _raeume(z: Zone) -> void:
	for k: Node in lauf.get_nodes_in_group("figuren"):
		if k is Kaempfer and not k is Boss:
			k.process_mode = Node.PROCESS_MODE_DISABLED
			k.collision_layer = 0
			k.remove_from_group("figuren")
	z.set_process(false)
	z.set_physics_process(false)
	Spiel.szene = null
	Spiel.fistus.gehalten = false


## Fistus steht vor dem Ort und schaut hin
func _stell_davor(o: Abgangsort, mehr := 0.75) -> void:
	var f := Spiel.fistus
	f.global_position = o.global_transform * Vector3(0, 0.02, float(Abgangsort.ARTEN[o.art].vorn) + mehr)
	f.velocity = Vector3.ZERO
	f.handlung = {}
	f.boden_zeit = 0.0
	f.taumel_zeit = 0.0
	f.schaue_an(o.blickpunkt(f.global_position))


func _pack(z: Node, o: Abgangsort, mehr := 0.75) -> Kaempfer:
	_stell_davor(o, mehr)
	await _schritt(2)
	var k := _opfer(z, Spiel.fistus.global_position + Spiel.fistus.vorn())
	await _schritt(1)
	Spiel.fistus.angriffe.greife(k)
	await _schritt(2)
	return k


func _schritt(n := 1) -> void:
	for i in n:
		await lauf.physics_frame


func _bild(n := 1) -> void:
	for i in n:
		await lauf.process_frame


func _e() -> void:
	Input.action_press("benutzen")
	await _schritt(1)
	await _bild(1)
	Input.action_release("benutzen")


## Echte Sekunden, bis die Bedingung gilt
func _zeit_bis(was: Callable, hoechstens := 4.0) -> float:
	var t := 0.0
	while not was.call() and t < hoechstens:
		await lauf.process_frame
		t += Spiel.echt
	return t


func test_jede_zone_hat_orte() -> void:
	var arten := {}
	for nr in [1, 2, 3, 4]:
		var z := await Zonenlauf.neu(lauf, nr)
		var immer := 0
		for o in _orte(z):
			arten[o.art] = true
			if not o.objekt is Zerstoerbar:
				immer += 1
			lauf.pruefe(Texte.gibt_es("wort.abgang_" + o.art), "%s hat ein Wort" % o.art)
			lauf.pruefe(Ton.gibt_es(o.wert("klang")) if Ton.has_method("gibt_es") else not o.wert("klang").is_empty(), "%s klingt" % o.art)
		lauf.pruefe(immer >= 2, "Zone %d hat %d Orte, die nie verbraucht sind" % [nr, immer])
		await Zonenlauf.weg(z, lauf)
	lauf.pruefe(arten.size() >= 8 and arten.size() == Abgangsorte.ARTEN, "%d Arten von Orten" % arten.size())


func test_erreichbar() -> void:
	for nr in [1, 2, 3, 4]:
		var z := await Zonenlauf.neu(lauf, nr)
		_raeume(z)
		var karte := Spiel.fistus.get_world_3d().navigation_map
		for o in _orte(z):
			var davor := o.global_transform * Vector3(0, 0, float(Abgangsort.ARTEN[o.art].vorn) + 0.75)
			var nav := NavigationServer3D.map_get_closest_point(karte, davor)
			lauf.pruefe(Kaempfer.weit(nav, davor) < 0.9, "Zone %d, %s: Davor kann er stehen (%.2f m daneben)" % [nr, o.name, Kaempfer.weit(nav, davor)])
			o._lage = o.lage_fuer(davor)
			var r := o.raus()
			nav = NavigationServer3D.map_get_closest_point(karte, r)
			lauf.pruefe(Kaempfer.weit(nav, r) < 0.35 and absf(r.y - o.global_position.y) < 0.5, "Zone %d, %s: raus liegt auf freiem Boden (%.2f m, %.2f hoch)" % [nr, o.name, Kaempfer.weit(nav, r), r.y - o.global_position.y])
		await Zonenlauf.weg(z, lauf)


func _spiele(z: Zone, o: Abgangsort, was: String) -> void:
	var f := Spiel.fistus
	var k := await _pack(z, o)
	var vorher := Spiel.stand.punkte
	var taten := []
	var merke := func(art: String, _ort: Vector3, _wer: Node) -> void: taten.append(art)
	Ereignisse.schandtat.connect(merke)
	lauf.pruefe(f.abgang.finde().get("ort") == o, "%s: bietet sich an" % was)
	await _e()
	lauf.pruefe(f.abgang.laeuft() and f.angriffe.gepackter == null, "%s: Ein Druck startet" % was)
	var t := Spiel.echt
	t += await _zeit_bis(func() -> bool: return f.ist_frei())
	lauf.pruefe(t <= 0.95 + 0.05, "%s: Fistus ist nach %.2f s frei" % [was, t])
	t += await _zeit_bis(func() -> bool: return not f.abgang.laeuft())
	lauf.pruefe(t <= 1.5, "%s: nach %.2f s vorbei" % [was, t])
	Ereignisse.schandtat.disconnect(merke)
	lauf.pruefe(k.liegt and not k.tot, "%s: K. o., nicht tot" % was)
	lauf.pruefe(taten.count("ko") == 1 and taten.count("abgang") + taten.count("abgang_neu") == 1 and taten.size() == 2, "%s: Es zählt genau einmal (%s)" % [was, taten])
	lauf.pruefe(Spiel.stand.punkte > vorher, "%s: bringt Punkte" % was)
	await _bild(2)
	lauf.pruefe(Engine.time_scale == Spiel.zeitlauf, "%s: Die Zeit läuft normal" % was)
	lauf.pruefe((k.steckt_in == o) == o.steckt(), "%s: steckt, wenn er soll" % was)
	if not o.steckt():
		lauf.pruefe(k.global_basis.y.y > 0.99 and absf(k.global_position.y - f.global_position.y) < 0.4, "%s: liegt am Boden" % was)
	o._vergiss()
	k.queue_free()
	await _schritt(2)


func test_jeder_ort() -> void:
	for nr in [1, 2, 3, 4]:
		var z := await Zonenlauf.neu(lauf, nr)
		_raeume(z)
		for o in _orte(z):
			if o.frei():
				await _spiele(z, o, "Zone %d, %s" % [nr, o.name])
		await Zonenlauf.weg(z, lauf)


func test_in_jedem_tempo() -> void:
	var z := await Zonenlauf.neu(lauf, 2)
	_raeume(z)
	Spiel.zeitlauf = 0.5
	await _spiele(z, _ort(z, "klo"), "halbes Tempo")
	Spiel.zeitlauf = 1.0
	# 20 Bilder je Sekunde: dieselbe Rechnung mit groben Schritten
	var f := Spiel.fistus
	var k := await _pack(z, _ort(z, "theke"))
	var was := f.abgang.finde()
	f.abgang.starte(was.ort, was.opfer)
	f.abgang.set_process(false)
	var t := 0.0
	while f.abgang.laeuft() and t < 3.0:
		t += 0.05
		f.abgang.setze(t)
	f.abgang.set_process(true)
	lauf.pruefe(t <= 1.5 and k.liegt and not k.tot, "20 Bilder: fertig nach %.2f s" % t)
	await Zonenlauf.weg(z, lauf)


## In jedem Bild kann etwas dazwischenkommen: Dann gilt genau vorher oder genau nachher.
func test_abbruch() -> void:
	var z := await Zonenlauf.neu(lauf, 2)
	_raeume(z)
	var f := Spiel.fistus
	var o := _ort(z, "klo")
	var einschlag := Abgang.wert("heben") + Abgang.wert("flug")
	for art: String in ["beende", "sturz", "krampf", "opfer weg"]:
		var gut := true
		var t := 0.0
		while t < Abgang.dauer():
			f.krampf_zeit = 0.0
			f.koerper.leben = 100.0
			var k := await _pack(z, o)
			var punkte := Spiel.stand.punkte
			f.abgang.starte(o, k)
			f.abgang.setze(minf(t, einschlag - 0.001))
			if t >= einschlag:
				f.abgang.setze(t)
			match art:
				"beende": f.abgang.beende()
				"sturz": f.stuerze(0.3)
				"krampf": f.krampf_zeit = 0.3
				"opfer weg": k.free()
			await _bild(2)
			if art != "beende" and art != "opfer weg" and t >= einschlag:
				await _zeit_bis(func() -> bool: return not f.abgang.laeuft())
			# Der Bildstopp darf noch auslaufen
			await _zeit_bis(func() -> bool: return Engine.time_scale > 0.9, 0.3)
			gut = gut and not f.abgang.laeuft() and not f.abgang.sperrt() and Engine.time_scale > 0.9
			if is_instance_valid(k):
				if t < einschlag:
					gut = gut and not k.liegt and not k.gepackt and not k.geht_ab and k.leben == k.leben_max and o.frei() and Spiel.stand.punkte == punkte and k.global_basis.y.y > 0.99 and k.collision_layer != 0
				else:
					gut = gut and k.liegt and not k.tot and Spiel.stand.punkte > punkte and k.steckt_in == o
				k.queue_free()
			if not gut:
				lauf.pruefe(false, "Abbruch durch %s bei %.2f s" % [art, t])
				break
			o._vergiss()
			await _schritt(1)
			t += 0.12
		lauf.pruefe(gut, "Abbruch durch %s: immer ganz vorher oder ganz nachher" % art)
		f.boden_zeit = 0.0
	# Mehrfach beenden schadet nicht
	f.krampf_zeit = 0.0
	var k := await _pack(z, o)
	f.abgang.starte(o, k)
	for i in 3:
		f.abgang.beende()
	lauf.pruefe(not k.liegt and o.frei(), "dreimal beendet ist einmal beendet")
	# Eine Szene hält an
	await _schritt(1)
	f.angriffe.greife(k)
	f.abgang.starte(o, k)
	f.abgang.setze(0.4)
	var s := Zwischenszene.new()
	Spiel.szene_beginnt(s)
	lauf.pruefe(not f.abgang.laeuft() and not k.liegt and Engine.time_scale == 1.0, "Eine Szene bricht ab")
	Spiel.szene = null
	lauf.paused = false
	s.free()
	# Das Pausenmenü lässt ihn nur stillstehen
	f.angriffe.greife(k)
	f.abgang.starte(o, k)
	lauf.paused = true
	await _bild(20)
	lauf.pruefe(f.abgang.laeuft() and not f.abgang._geprallt, "In der Pause steht er still")
	lauf.paused = false
	# Zone weg mitten im Flug
	f.abgang.setze(0.5)
	await Zonenlauf.weg(z, lauf)
	lauf.pruefe(Engine.time_scale == 1.0, "Nach dem Zonenwechsel läuft die Zeit normal")


## Im Flug bleibt er im Bild und fliegt nicht durch Wände
func test_flug_bleibt_sichtbar() -> void:
	for nr in [1, 2, 3, 4]:
		var z := await Zonenlauf.neu(lauf, nr)
		_raeume(z)
		var gesehen := {}
		for o in _orte(z):
			if gesehen.has(o.art) or not o.frei():
				continue
			gesehen[o.art] = true
			var f := Spiel.fistus
			var k := await _pack(z, o)
			f.abgang.starte(o, k)
			f.abgang.set_process(false)
			var draussen := 0
			var tief := 0.0
			var heben := Abgang.wert("heben")
			for i in 12:
				f.abgang.setze(heben + 0.001 + i / 12.0 * (Abgang.wert("flug") - 0.01))
				var mitte := k.global_transform * Vector3(0, 0.95, 0)
				if rad_to_deg(f.blick().angle_to(mitte - f.augen())) > 48.0:
					draussen += 1
				if not o.art in DRIN:
					for h: float in [0.1, 0.9, 1.6]:
						tief = maxf(tief, _steckt_in_wand(k.global_transform * Vector3(0, h, 0), o))
			lauf.pruefe(draussen == 0, "Zone %d, %s: %d von 12 Bildern außerhalb der Sicht" % [nr, o.art, draussen])
			lauf.pruefe(tief < 0.15, "Zone %d, %s: %.2f m tief in einer Wand" % [nr, o.art, tief])
			f.abgang.beende()
			f.abgang.set_process(true)
			o._vergiss()
			k.queue_free()
			await _schritt(1)
		await Zonenlauf.weg(z, lauf)


## Wie tief steckt dieser Punkt in etwas Festem, das nicht der Ort selbst ist? 0,15 heißt: mindestens so tief.
func _steckt_in_wand(p: Vector3, o: Abgangsort) -> float:
	var q := PhysicsShapeQueryParameters3D.new()
	var k := SphereShape3D.new()
	k.radius = 0.01
	q.shape = k
	q.collision_mask = Kaempfer.EBENE_WELT
	q.transform.origin = p
	if o.objekt:
		var ohne: Array[RID] = []
		for n: Node in [o.objekt] + o.objekt.find_children("*", "CollisionObject3D", true, false):
			if n is CollisionObject3D:
				ohne.append(n.get_rid())
		q.exclude = ohne
	var raum := o.get_world_3d().direct_space_state
	if raum.intersect_shape(q, 1).is_empty():
		return 0.0
	for r: Vector3 in [Vector3.UP, Vector3.LEFT, Vector3.RIGHT, Vector3.FORWARD, Vector3.BACK]:
		q.transform.origin = p + r * 0.15
		if raum.intersect_shape(q, 1).is_empty():
			return 0.05
	return 0.15


func test_ramponiert_bleibt() -> void:
	var z := await Zonenlauf.neu(lauf, 2)
	_raeume(z)
	for art: String in ["theke", "box"]:
		var o := _ort(z, art)
		var k := await _pack(z, o)
		Spiel.fistus.abgang.starte(o, k)
		Spiel.fistus.abgang.setze(0.9)
		Spiel.fistus.abgang.beende()
		o._vergiss()
		k.queue_free()
		await _schritt(2)
	lauf.pruefe("theke" in Spiel.stand.dauerhaft.abgaenge and "box" in Spiel.stand.dauerhaft.abgaenge, "Beide Arten sind gemerkt")
	var daten: Variant = JSON.parse_string(JSON.stringify(Spiel.stand.als_daten()))
	var neu := Spielstand.aus_daten(daten)
	lauf.pruefe(neu != null and neu.dauerhaft.abgaenge == Spiel.stand.dauerhaft.abgaenge, "Der Spielstand trägt sie")
	daten.dauerhaft.erase("abgaenge")
	var alt := Spielstand.aus_daten(daten)
	lauf.pruefe(alt != null and alt.dauerhaft.abgaenge == [], "Ein alter Stand ohne Abgänge lädt")
	await Zonenlauf.weg(z, lauf)
	var vorher := func() -> void: Spiel.stand.zerstoert = neu.zerstoert.duplicate()
	z = await Zonenlauf.neu(lauf, 2, vorher)
	var theke: Abgangsort = _orte(z).filter(func(o: Abgangsort) -> bool: return o.art == "theke")[0]
	lauf.pruefe(theke.ramponiert and theke._schaden != null and theke.frei(), "Die Theke ist nach dem Laden ramponiert und wieder frei")
	lauf.pruefe(_orte(z).filter(func(o: Abgangsort) -> bool: return o.art == "box" and o.frei()).size() == 3, "Die Box ist verbraucht")
	await Zonenlauf.weg(z, lauf)
	z = await Zonenlauf.neu(lauf, 4, vorher)
	theke = _orte(z).filter(func(o: Abgangsort) -> bool: return o.art == "theke")[0]
	lauf.pruefe(theke.ramponiert, "In der Halle ist es dieselbe Theke")
	await Zonenlauf.weg(z, lauf)


func test_festes_bleibt_fest() -> void:
	for p: Array in [[1, "imbiss"], [2, "theke"], [4, "trommel"]]:
		var z := await Zonenlauf.neu(lauf, p[0])
		lauf.pruefe(not _ort(z, p[1]).objekt is Zerstoerbar, "%s bleibt unzerstörbar" % p[1])
		await Zonenlauf.weg(z, lauf)


## In Zone 1 kann er noch nicht packen: Benommene gehen trotzdem, Wache nicht
func test_ohne_packen() -> void:
	var z := await Zonenlauf.neu(lauf, 1)
	_raeume(z)
	Spiel.stand.dauerhaft.angriffe = []
	var f := Spiel.fistus
	var o := _ort(z, "container")
	_stell_davor(o)
	await _schritt(2)
	var k := _opfer(z, f.global_position + f.vorn().rotated(Vector3.UP, 0.8) * 0.9)
	await _schritt(2)
	lauf.pruefe(f.abgang.finde().is_empty(), "Wach geht er nicht hinein")
	Input.action_press("packen")
	await _schritt(2)
	Input.action_release("packen")
	lauf.pruefe(f.angriffe.gepackter == null, "Packen kann er noch nicht")
	k.betaeubt_zeit = 2.0
	lauf.pruefe(f.abgang.finde().get("opfer") == k, "Benommen geht er hinein")
	await _e()
	lauf.pruefe(f.abgang.opfer() == k, "Ein Druck genügt")
	await _zeit_bis(func() -> bool: return not f.abgang.laeuft())
	lauf.pruefe(k.liegt and k.steckt_in == o, "und er steckt")
	await Zonenlauf.weg(z, lauf)


func test_werfen_und_loslassen_bleiben() -> void:
	var z := await Zonenlauf.neu(lauf, 3)
	_raeume(z)
	var f := Spiel.fistus
	Spiel.stand.dauerhaft.angriffe = ["packen", "kopfnuss"]
	var o := _ort(z, "fritteuse")
	var k := await _pack(z, o)
	await Arena.tippe(lauf, "packen")
	lauf.pruefe(f.angriffe.gepackter == null and not k.gepackt and not k.liegt, "R stellt ihn ab")
	k.queue_free()
	k = await _pack(z, o)
	await Arena.tippe(lauf, "werfen", 0.1)
	await _schritt(60)
	lauf.pruefe(f.angriffe.gepackter == null and not f.abgang.laeuft() and Spiel.stand.dauerhaft.abgaenge.is_empty(), "G wirft ihn, ohne Abgang")
	await Zonenlauf.weg(z, lauf)


func test_umbelegt() -> void:
	var z := await Zonenlauf.neu(lauf, 2)
	_raeume(z)
	var f := Spiel.fistus
	var vorher: Array = InputMap.action_get_events("benutzen")
	InputMap.action_erase_events("benutzen")
	var t := InputEventKey.new()
	t.physical_keycode = KEY_K
	InputMap.action_add_event("benutzen", t)
	var k := await _pack(z, _ort(z, "klo"))
	await _schritt(8)
	lauf.pruefe(not f.abgang.angebot.is_empty(), "Das Angebot steht")
	var h: Node = lauf.root.find_children("*", "Hilfen", true, false)[0]
	h.zeige(f)
	lauf.pruefe(h._tafel.visible, "Die Tafel hängt am Ort")
	var lage: Array = h._lage(f, true)
	lauf.pruefe(lage.size() == 3 and lage[0][0] == "benutzen" and lage[0][1] == Texte.text("wort.abgang_klo"), "Die Leiste nennt Ort, Werfen und Loslassen")
	lauf.pruefe(Texte.text("hinweis.abgang").contains("{taste:benutzen}"), "Der Hinweis nennt die Taste als Kappe")
	for an in [true, false]:
		var e := t.duplicate()
		e.pressed = an
		Input.parse_input_event(e)
		Input.flush_buffered_events()
		await _schritt(2)
	lauf.pruefe(f.abgang.laeuft() and f.abgang.opfer() == k, "Die neue Taste löst aus")
	InputMap.action_erase_events("benutzen")
	for e: InputEvent in vorher:
		InputMap.action_add_event("benutzen", e)
	await _zeit_bis(func() -> bool: return not f.abgang.laeuft())
	await Zonenlauf.weg(z, lauf)


func test_kein_angebot() -> void:
	var z := await Zonenlauf.neu(lauf, 2)
	_raeume(z)
	var f := Spiel.fistus
	var o := _ort(z, "klo")
	_stell_davor(o)
	await _schritt(2)
	var k := _opfer(z, f.global_position + f.vorn() * 0.9)
	k.betaeubt_zeit = 60.0
	await _schritt(1)
	lauf.pruefe(not f.abgang.finde().is_empty(), "Grundlage: Es geht")
	k.nicht_packbar = true
	lauf.pruefe(f.abgang.finde().is_empty(), "nicht bei wem, der nicht packbar ist")
	k.nicht_packbar = false
	f.raserei_zeit = 1.0
	lauf.pruefe(f.abgang.finde().is_empty(), "nicht im Amoklauf")
	f.raserei_zeit = 0.0
	f.in_pruefung = true
	lauf.pruefe(f.abgang.finde().is_empty(), "nicht in der Türprüfung")
	f.in_pruefung = false
	f.umleitung = func(_a: float, _b: float) -> void: pass
	lauf.pruefe(f.abgang.finde().is_empty(), "nicht in der Außensicht")
	f.umleitung = Callable()
	var s := Zwischenszene.new()
	Spiel.szene = s
	lauf.pruefe(f.abgang.finde().is_empty(), "nicht in einer Szene")
	Spiel.szene = null
	s.free()
	o.opfer = k
	lauf.pruefe(f.abgang.finde().get("ort") != o, "nicht, wenn schon einer drin ist")
	o.opfer = null
	f.rotation.y += PI
	lauf.pruefe(f.abgang.finde().is_empty(), "nicht mit dem Rücken zum Ort")
	await Zonenlauf.weg(z, lauf)


func test_steht_wieder_auf() -> void:
	var z := await Zonenlauf.neu(lauf, 2)
	_raeume(z)
	var f := Spiel.fistus
	var o := _ort(z, "klo")
	var k := await _pack(z, o)
	await _e()
	await _zeit_bis(func() -> bool: return not f.abgang.laeuft())
	await _schritt(20)
	lauf.pruefe(k.steckt_in == o and k.global_basis.y.y < -0.8 and not o.frei(), "Er steckt kopfüber, das Klo ist besetzt")
	lauf.pruefe(k.hinweis(f).is_empty() and k.hinweis_halten().is_empty(), "Feststeckende durchsucht man nicht")
	k.liege_zeit = 0.1
	await _schritt(50)
	lauf.pruefe(k.steckt_in == null and o.frei() and k.global_basis.y.y > 0.99, "Nach seiner Zeit kommt er frei")
	await _schritt(150)
	var nav := NavigationServer3D.map_get_closest_point(f.get_world_3d().navigation_map, k.global_position)
	lauf.pruefe(not k.liegt and k.leben > 0.0 and Kaempfer.weit(nav, k.global_position) < 0.4, "und steht auf freiem Boden")
	await Zonenlauf.weg(z, lauf)


func test_udo() -> void:
	var z: Node = await Zonenlauf.neu(lauf, 4)
	z.starte_boss("ingo", 1)
	await _schritt(5)
	var f := Spiel.fistus
	var i: Ingo = z.ingo
	for p: Array in [["eiswanne", 1], ["trommel", 2]]:
		var o := _ort(z, p[0])
		if p[1] == 2:
			i.nimm_treffer(Treffer.neu(f, "leicht", 9000.0))
			i.wechsel_zeit = 0.0
		lauf.pruefe(i.phase == p[1], "Udo ist in Phase %d" % p[1])
		_stell_davor(o)
		f.schutz_zeit = 99.0
		await _schritt(5)
		i.global_position = f.global_position + f.vorn().rotated(Vector3.UP, 0.9) * 1.1
		i._abbrechen()
		i.gekontert_zeit = 0.0
		lauf.pruefe(f.abgang.finde().is_empty(), "%s: ungekontert geht es nicht" % p[0])
		i.gekontert_zeit = 1.5
		# Kurz vor der Kerbe darf er sie nicht reißen
		if p[1] == 2:
			i.leben = i.kerben[1] + 15.0
		var vorher := i.leben
		lauf.pruefe(f.abgang.finde().get("opfer") == i, "%s: gekontert geht es" % p[0])
		if f.abgang.finde().is_empty():
			continue
		await _e()
		await _zeit_bis(func() -> bool: return not f.abgang.laeuft())
		lauf.pruefe(i.steckt_in == o and i.gepackt and not i.liegt, "%s: Er sitzt fest" % p[0])
		if p[1] == 1:
			lauf.pruefe(absf(vorher - i.leben - 40.0) < 0.1, "%s: 40 Schaden (%.1f)" % [p[0], vorher - i.leben])
		else:
			lauf.pruefe(i.leben > i.kerben[1], "%s: Die Kerbe bleibt heil (%.1f)" % [p[0], i.leben])
		lauf.pruefe(i.phase == p[1], "%s: dieselbe Phase" % p[0])
		var t := await _zeit_bis(func() -> bool: return not i.gepackt)
		lauf.pruefe(t <= 1.6 and not i.unverwundbar and i.steckt_in == null and i.global_basis.y.y > 0.99, "%s: nach %.2f s kämpft er weiter" % [p[0], t])
		i.gekontert_zeit = 1.5
		f.global_position = o.global_transform * Vector3(0, 0.02, float(Abgangsort.ARTEN[o.art].vorn) + 0.75)
		i.global_position = f.global_position + f.vorn() * 1.1
		lauf.pruefe(f.abgang.finde().get("ort") != o, "%s: nur einmal je Kampf" % p[0])
	await Zonenlauf.weg(z, lauf)


## Im Endkampf sind die Klos zu, danach gehen sie auf
func test_freies_spiel() -> void:
	var z: Node = await Zonenlauf.neu(lauf, 4)
	_raeume(z)
	lauf.pruefe(_ort(z, "klo") == null and _ort(z, "theke") != null and _ort(z, "eiswanne") != null, "Im Endkampf: Theke und Wanne, kein Klo")
	z.raum.oeffne(true)
	await _schritt(3)
	var klos := _orte(z).filter(func(o: Abgangsort) -> bool: return o.art == "klo")
	lauf.pruefe(klos.size() == 3 and klos.all(func(o: Abgangsort) -> bool: return o.frei() and is_instance_valid(o.objekt)), "Im freien Spiel sind alle drei Klos dabei")
	await Zonenlauf.weg(z, lauf)


## Ein Zeichenaufruf je ramponiertem Ort, unbenutzte kosten nichts
func test_last() -> void:
	for nr in [1, 2, 3, 4]:
		var z := await Zonenlauf.neu(lauf, nr)
		var gut := true
		for o in _orte(z):
			var n := o.find_children("*", "MeshInstance3D", true, false).size()
			gut = gut and n <= (1 if o.art == "fritteuse" else 0)
			if o.kennung.is_empty():
				continue
			o._ramponiere()
			var netze := o.find_children("*", "MeshInstance3D", true, false)
			gut = gut and netze.size() == 1 and netze[0].mesh.get_surface_count() == 1 and netze[0].cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		lauf.pruefe(gut, "Zone %d: höchstens ein Netz ohne Schatten je Ort" % nr)
		await Zonenlauf.weg(z, lauf)
