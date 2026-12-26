extends RefCounted
## Unfug mit Sachen: Mülleimer, Zertreten, Pinkeln, Zigaretten und Feuer.

var lauf: SceneTree


func _ab(a: Arena, ort := Vector3(0, 0.02, 0)) -> Fistus:
	var f := Spiel.fistus
	f.global_position = ort
	f.rotation.y = 0.0
	f.neigung = 0.0
	return f


## L-CLUB-09: 35 % Reste, 35 % räudiges Essen, 20 % leere Flasche, 10 % volle Dose
func test_muell_anteile() -> void:
	var a := await Arena.neu(lauf)
	var zahl := {"rest": 0, "essen": 0, "leer": 0, "dose": 0}
	for i in 2000:
		var s := Muelleimer.ziehe()
		if s.art == "rest":
			zahl.rest += 1
		elif s.art in Muelleimer.ESSEN:
			zahl.essen += 1
		elif s.klasse() == "flasche" and not s.voll():
			zahl.leer += 1
		elif s.art == "dose" and s.voll():
			zahl.dose += 1
	for p: Array in [["rest", 35], ["essen", 35], ["leer", 20], ["dose", 10]]:
		lauf.pruefe(absf(zahl[p[0]] / 20.0 - p[1]) < 4.0, "%s: %.1f %% statt %d" % [p[0], zahl[p[0]] / 20.0, p[1]])
	await Arena.weg(a, lauf)


## L-CLUB-09: E bringt nach 1,2 s eine Sache, nach dreien ist er 120 s leer. Ein Tritt wirft drei Sachen heraus.
func test_muelleimer() -> void:
	var a := await Arena.neu(lauf)
	var f := _ab(a)
	var m := Muelleimer.neuer("test_eimer", Vector3(0, 0, -1.1))
	a.add_child(m)
	await Arena.warte(lauf, 0.2)
	f.schaue_an(m.griffpunkt())
	await Arena.warte(lauf, 0.15)
	lauf.pruefe(f.haende.ziel == m and f.haende.wort == Texte.text("wort.durchsuchen"), "E bietet Durchsuchen an")
	for i in 3:
		Spiel.hand = null
		await Arena.tippe(lauf, "benutzen", 0.05)
		lauf.pruefe(f.handlung.get("name", "") == "durchsuchen", "Er wühlt")
		await Arena.warte(lauf, 0.9)
		lauf.pruefe(Spiel.hand == null, "Vor 1,2 s hat er noch nichts")
		await Arena.warte(lauf, 0.4)
		lauf.pruefe(Spiel.hand != null, "Fund %d ist in der Hand" % (i + 1))
	lauf.pruefe(m.ist_leer() and m.hinweis(f).is_empty(), "Nach drei Funden ist er leer")
	await Arena.warte(lauf, 118.0)
	lauf.pruefe(m.ist_leer(), "Nach 118 s noch leer")
	await Arena.warte(lauf, 3.0)
	lauf.pruefe(not m.hinweis(f).is_empty(), "Nach 120 s ist wieder etwas darin")
	for l: Node in lauf.get_nodes_in_group("lose_sachen"):
		l.free()
	var taten := []
	Ereignisse.schandtat.connect(func(art: String, _o: Vector3, _w: Node) -> void: taten.append(art))
	f.angriffe.schlage("tritt")
	await Arena.warte(lauf, 1.2)
	lauf.pruefe(m.kaputt, "Ein Tritt wirft ihn um")
	lauf.pruefe(lauf.get_nodes_in_group("lose_sachen").size() == 3, "Drei Sachen kullern heraus: %d" % lauf.get_nodes_in_group("lose_sachen").size())
	lauf.pruefe("zerstoeren" in taten, "Zählt als Zerstören")
	await Arena.weg(a, lauf)


## L-CLUB-09: Einer steht an der Tanzfläche und kippt immer darauf, egal von wo er getreten wird
func test_muelleimer_tanzflaeche() -> void:
	var z := await Zonenlauf.neu(lauf, 2)
	var m: Muelleimer = null
	for n: Zerstoerbar in lauf.get_nodes_in_group("zerstoerbar"):
		if n.kennung == "muelleimer_tanz":
			m = n
	lauf.pruefe(m != null, "Im Club steht ein Mülleimer")
	var tanz := Rect2(-6, -8, 12, 10)
	var rand := Vector2(clampf(m.global_position.x, -6, 6), clampf(m.global_position.z, -8, 2))
	lauf.pruefe(rand.distance_to(Vector2(m.global_position.x, m.global_position.z)) < 3.0, "Er steht am Rand der Tanzfläche")
	Spiel.fistus.global_position = m.global_position + Vector3(0.6, 0, -0.6)
	m.zerstoere(true)
	await Arena.warte(lauf, 2.5)
	var drauf := lauf.get_nodes_in_group("lose_sachen").filter(func(l: Node3D) -> bool: return tanz.grow(0.3).has_point(Vector2(l.global_position.x, l.global_position.z))).size()
	lauf.pruefe(drauf >= 2, "Der Müll liegt auf der Tanzfläche: %d %s" % [drauf, lauf.get_nodes_in_group("lose_sachen").map(func(l: Node3D) -> Vector3: return l.global_position.snappedf(0.1))])
	await Zonenlauf.weg(z, lauf)


## L-ASO-04: Alles aus der Tabelle fällt nach der genannten Zahl Tritte und lenkt Gäste im Umkreis von 10 m 4 s ab.
func test_zertreten() -> void:
	var soll := {1: {"muelleimer_vorplatz": 1, "tonne_strasse_1": 1, "imbisstisch": 1, "absperrpfosten_2_3": 1, "campingstuhl_1": 1, "klapptisch": 2, "lastenrad": 2, "hof_kisten": 2, "dixi_1": 3},
		2: {"muelleimer_tanz": 1, "tanztisch_1": 1, "hocker": 1, "jackenstaender": 1, "aufsteller": 1, "bierpong": 2, "chilltisch": 2, "buffet": 2},
		3: {"bjoerntisch": 2, "flurkisten_1": 2, "lagerkisten_1": 2, "shirtkisten": 2}}
	for nr: int in soll:
		var z := await Zonenlauf.neu(lauf, nr, func() -> void: Spiel.stand.zerstoert.clear())
		var alle := {}
		for n: Zerstoerbar in lauf.get_nodes_in_group("zerstoerbar"):
			alle[n.kennung] = n
			if n.kennung.begins_with("box_"):
				soll[nr][n.kennung] = 3
		for k: String in soll[nr]:
			if not alle.has(k):
				lauf.pruefe(false, "Fehlt: " + k)
				continue
			var n: Zerstoerbar = alle[k]
			for i in soll[nr][k]:
				lauf.pruefe(not n.kaputt, "%s steht nach %d Tritten" % [k, i])
				var t := Treffer.neu(Spiel.fistus, "tritt", 10.0)
				n.nimm_treffer(t.ziele(n))
			lauf.pruefe(n.kaputt, "%s fällt nach %d Tritten" % [k, soll[nr][k]])
		await Zonenlauf.weg(z, lauf)
	var a := await Arena.neu(lauf)
	var f := _ab(a)
	# Das Tor im Hinterhof steht nur, solange Fistus noch nicht draußen war
	var tor := Holztor.neues()
	tor.position = Vector3(-20, 0, 0)
	a.add_child(tor)
	for i in 2:
		lauf.pruefe(not tor.kaputt, "Das Tor steht nach %d Tritten" % i)
		tor.nimm_treffer(Treffer.neu(f, "tritt", 10.0).ziele(tor))
	lauf.pruefe(tor.kaputt, "Das Tor fällt nach 2 Tritten")
	var nah := Gast.neu("meckerer")
	nah.position = Vector3(0, 0, -5)
	nah.rotation.y = PI
	var weit := Gast.neu("meckerer")
	weit.position = Vector3(0, 0, 14)
	a.add_child(nah)
	a.add_child(weit)
	await Arena.warte(lauf, 0.3)
	nah.rotation.y = PI
	lauf.pruefe(nah.hat_im_blick(), "Vorher sieht er Fistus")
	a.bau.stehtisch("test_tisch", Vector3(3, 0, -4)).zerstoere(false)
	await Arena.warte(lauf, 0.5)
	lauf.pruefe(nah.abgelenkt > 0.0 and not nah.hat_im_blick(), "Danach ist er abgelenkt")
	lauf.pruefe(weit.abgelenkt <= 0.0, "Weiter als 10 m wirkt es nicht")
	await Arena.warte(lauf, 2.0)
	lauf.pruefe(nah.winkel_zu(Vector3(3, 0, -4)) < 20.0, "Er sieht zum Krach")
	await Arena.warte(lauf, 1.2)
	lauf.pruefe(nah.abgelenkt > 0.0, "Nach 3,7 s noch")
	await Arena.warte(lauf, 0.6)
	lauf.pruefe(nah.abgelenkt <= 0.0, "Nach 4 s vorbei")
	f.neigung = 0.0
	await Arena.weg(a, lauf)


## L-ASO-04: Das Buffet lässt sich nicht essen, 0,5 s Pinkeln macht es hin
func test_buffet() -> void:
	var z := await Zonenlauf.neu(lauf, 2)
	for n: Zerstoerbar in lauf.get_nodes_in_group("zerstoerbar"):
		if n.kennung == "buffet":
			lauf.pruefe(not n.is_in_group("benutzbar") and n.vorrat == null, "Vom Buffet kann man nichts nehmen")
			n.pinkel_an(0.4)
			lauf.pruefe(not n.kaputt, "0,4 s reichen nicht")
			n.pinkel_an(0.15)
			lauf.pruefe(n.kaputt, "0,5 s reichen")
	await Zonenlauf.weg(z, lauf)


## L-ASO-01: Leer tröpfelt es 1,5 s, voll läuft es gut 8 s, dazu jede Sekunde eine Pfütze
func test_pinkeln_dauer() -> void:
	var a := await Arena.neu(lauf)
	_ab(a)
	for p: Array in [[0.0, 1.5], [100.0, 8.3]]:
		Spiel.koerper.drang = p[0]
		var zeit := 0.0
		Input.action_press("pinkeln")
		await lauf.physics_frame
		await lauf.physics_frame
		while Spiel.fistus.unfug.strahlt and zeit < 14.0:
			zeit += 1.0 / 60.0
			await lauf.physics_frame
		Input.action_release("pinkeln")
		var erwartet: float = p[1]
		if p[0] > 0.0:
			erwartet += 1.5 if zeit > 9.0 else 0.0
		lauf.pruefe(absf(zeit - erwartet) < 0.4, "Drang %d läuft %.1f s" % [p[0], zeit])
		await Arena.warte(lauf, 11.0)
	lauf.pruefe(a.get_children().filter(func(n: Node) -> bool: return n is Pfuetze).size() >= 7, "Pfützen liegen da")
	await Arena.weg(a, lauf)


## L-ASO-01: Auf einer Pfütze rutschen 60 % (±5) aus und liegen 1,5 s. Fistus nicht.
func test_pfuetze() -> void:
	var a := await Arena.neu(lauf)
	var f := _ab(a)
	var p := Pfuetze.neu(Vector3(10, 0, 0))
	a.add_child(p)
	var k := a.puppe(Vector3(10, 0, 0))
	await lauf.physics_frame
	k.set_physics_process(false)
	p.set_physics_process(false)
	var liegt := 0
	for i in 2000:
		k.betaeubt_zeit = 0.0
		k.velocity = Vector3(1.4, 0, 0)
		p._drin.clear()
		p._physics_process(0.0)
		if k.betaeubt_zeit > 0.0:
			liegt += 1
			lauf.pruefe(is_equal_approx(k.betaeubt_zeit, 1.5), "Er liegt 1,5 s") if liegt == 1 else null
	lauf.pruefe(absf(liegt / 20.0 - 60.0) <= 5.0, "%.1f %% rutschen aus" % (liegt / 20.0))
	f.global_position = Vector3(10, 0.02, 0)
	await Arena.warte(lauf, 0.5)
	lauf.pruefe(f.boden_zeit <= 0.0 and f.taumel_zeit <= 0.0, "Fistus rutscht nicht")
	await Arena.weg(a, lauf)


## L-ASO-13: Im Klo gibt es genau „+0 Bestimmungsgemäßer Gebrauch"
func test_klo() -> void:
	var a := await Arena.neu(lauf)
	_ab(a)
	var klo := Node3D.new()
	klo.position = Vector3(0, 0, -1.5)
	klo.add_to_group("klo")
	a.add_child(klo)
	var taten := []
	Ereignisse.schandtat.connect(func(art: String, _o: Vector3, _w: Node) -> void: taten.append(art))
	Spiel.koerper.drang = 40.0
	var vorher := Spiel.stand.punkte
	Input.action_press("pinkeln")
	await Arena.warte(lauf, 2.0)
	Input.action_release("pinkeln")
	await Arena.warte(lauf, 0.2)
	lauf.pruefe(taten == ["klo"], "Zählt als Klo: %s" % [taten])
	lauf.pruefe(Spiel.stand.punkte == vorher and Wertung.punkte("klo") == 0, "Null Punkte")
	lauf.pruefe(Texte.text("schandtat.klo") == "Bestimmungsgemäßer Gebrauch", "Der Text dazu: " + Texte.text("schandtat.klo"))
	await Arena.weg(a, lauf)


# --- Zigaretten und Feuer --------------------------------------------------

## Brennbares ohne Umkippen, mitten in der Arena
func _holz(a: Arena, ort: Vector3) -> Brennbar:
	a.add_child(Bau.klotz(ort, Vector3(1, 1, 1), Color("#a07040")))
	var b := Brennbar.am_ort("test_holz", ort, Vector3.ONE)
	a.add_child(b)
	return b


## L-ASO-08: Aus dem Aschenbecher in den Mund, die Hand bleibt frei, Entzug und Pegel ändern sich nicht
func test_zigarette() -> void:
	var a := await Arena.neu(lauf)
	var f := _ab(a)
	var v := Vorrat.neu("standaschenbecher", Vector3(0, 0.9, -0.9), false).platz(["zigarette"], Vector3.ZERO)
	a.add_child(v)
	Spiel.hand = Sache.neu("flasche_gruen")
	Spiel.koerper.steht_still = false
	Spiel.koerper.pegel = 0.0
	await Arena.warte(lauf, 0.3)
	lauf.pruefe(Spiel.koerper.entzug > 0, "Er ist auf Entzug")
	f.schaue_an(v.global_position + Vector3.UP * 0.08)
	await Arena.warte(lauf, 0.15)
	await Arena.tippe(lauf, "benutzen", 0.05)
	await Arena.warte(lauf, 0.7)
	lauf.pruefe(f.handlung.get("name", "") == "rauchen", "Er steckt sie sich an")
	lauf.pruefe(f.glut.seite == "Right" and f.figur.sache_in_hand("Right") != null, "Mit der freien Hand, links ist die Flasche")
	await Arena.warte(lauf, Werte.zahl("welt", "feuer.rauchen") + 0.1)
	lauf.pruefe(Spiel.mund == "zigarette" and Spiel.hand != null and Spiel.hand.art == "flasche_gruen", "Sie steckt im Mund, die Flasche bleibt in der Hand")
	lauf.pruefe(Spiel.koerper.entzug > 0 and Spiel.koerper.pegel <= 0.0, "Der Entzug geht weiter")
	lauf.pruefe(v.stuecke().is_empty() and is_equal_approx(v.dauer, 60.0), "Neu erst nach 60 s")
	await lauf.process_frame
	var n: Node3D = f.glut._netz
	lauf.pruefe(n != null and n.visible and not f.kamera.is_position_behind(f.glut.glutort()), "Man sieht sie vor sich")
	f.glut.nimm("joint")
	await Arena.warte(lauf, Werte.zahl("welt", "feuer.rauchen") + 0.2)
	lauf.pruefe(Spiel.mund == "joint", "Neues ersetzt das Alte")
	await Arena.weg(a, lauf)


## L-ASO-08: Zigaretten gibt es nur an den Aschenbechern der Tabelle, nirgends als Beute
func test_zigaretten_orte() -> void:
	for p: Array in [[1, "standaschenbecher", 2], [2, "aschenbecher", 2], [3, "", 0]]:
		var z := await Zonenlauf.neu(lauf, p[0])
		var zahl := 0
		for v: Vorrat in z.find_children("*", "Vorrat", true, false):
			for s: Vorrat.Stueck in v.stuecke():
				if s.sache.art == "zigarette":
					zahl += 1
					lauf.pruefe(v.wo == p[1], "Sie liegt im Aschenbecher")
		lauf.pruefe(zahl == p[2], "Zone %d: %d Zigaretten" % [p[0], zahl])
		await Zonenlauf.weg(z, lauf)


## L-ASO-08: Der Joint bleibt nach dem Rauchen im Mund, H schnippt ihn weg
func test_joint_bleibt() -> void:
	var a := await Arena.neu(lauf)
	var f := _ab(a)
	Spiel.hand = Sache.neu("joint")
	Spiel.hand.portionen = 1
	f.haende.konsumiere()
	await Arena.warte(lauf, Werte.zahl("substanzen", "joint.dauer") + 0.3)
	lauf.pruefe(Spiel.hand == null and Spiel.mund == "joint", "Der Stummel steckt im Mund")
	await Arena.tippe(lauf, "schnippen", 0.05)
	lauf.pruefe(f.handlung.get("name", "") == "schnippen", "H schnippt")
	await Arena.warte(lauf, 0.5)
	lauf.pruefe(Spiel.mund.is_empty(), "Danach ist der Mund leer")
	await Arena.tippe(lauf, "schnippen", 0.05)
	lauf.pruefe(f.handlung.is_empty(), "Ohne Glut tut H nichts")
	await Arena.weg(a, lauf)


## L-ASO-07: Geschnippte Glut zündet Brennbares bis 6 m weit nach 1,5 s, dahinter nicht
func test_glut() -> void:
	var a := await Arena.neu(lauf)
	var f := _ab(a)
	var nah := _holz(a, Vector3(0, 0, -4.5))
	var taten := []
	Ereignisse.schandtat.connect(func(art: String, _o: Vector3, _w: Node) -> void: taten.append(art))
	f.schaue_an(Vector3(0, 0.9, -4.5))
	Spiel.mund = "zigarette"
	await Arena.tippe(lauf, "schnippen", 0.05)
	var n := 0
	while nah.lage == Brennbar.Lage.KALT and n < 180:
		n += 1
		await lauf.physics_frame
	lauf.pruefe(nah.lage == Brennbar.Lage.GLIMMT, "Die Glut liegt darauf")
	await Arena.warte(lauf, 1.4)
	lauf.pruefe(nah.lage == Brennbar.Lage.GLIMMT and not "feuer" in taten, "Nach 1,4 s glimmt es noch")
	await Arena.warte(lauf, 0.2)
	lauf.pruefe(nah.lage == Brennbar.Lage.BRENNT and "feuer" in taten, "Nach 1,5 s brennt es")
	var weit := Brennbar.am_ort("test_weit", Vector3(9.5, 0, 0), Vector3.ONE)
	a.add_child(weit)
	f.schaue_an(Vector3(9.5, 1.6, 0))
	Spiel.mund = "zigarette"
	await Arena.tippe(lauf, "schnippen", 0.05)
	await Arena.warte(lauf, 2.5)
	lauf.pruefe(Spiel.mund.is_empty() and weit.lage == Brennbar.Lage.KALT, "9 m weit fliegt sie nicht")
	await Arena.weg(a, lauf)


## L-ASO-09: Brennt 30 s, 6 Schaden je Sekunde im Umkreis von 1 m, auch bei Fistus, springt nicht über, bleibt schwarz
func test_feuer() -> void:
	var a := await Arena.neu(lauf)
	var f := _ab(a, Vector3(0, 0.02, 0.9))
	Spiel.koerper.steht_still = true
	Spiel.koerper.leben = 60.0
	var b := _holz(a, Vector3.ZERO)
	var daneben := Brennbar.am_ort("test_daneben", Vector3(1.3, 0, 0), Vector3.ONE)
	a.add_child(daneben)
	var nah := a.puppe(Vector3(0.9, 0, 0), 20.0)
	var weit := a.puppe(Vector3(-3.0, 0, 0), 20.0)
	b.entzuende(Vector3.ZERO)
	await Arena.warte(lauf, 1.52)
	var leben := Spiel.koerper.leben
	await Arena.warte(lauf, 2.0)
	lauf.pruefe(absf(leben - Spiel.koerper.leben - 12.0) < 0.6, "Fistus verliert in 2 s %.1f" % (leben - Spiel.koerper.leben))
	f.global_position = Vector3(0, 0.02, 12)
	await Arena.warte(lauf, 3.0)
	lauf.pruefe(nah.liegt and not nah.tot, "Der Nahe ist K. o., nicht tot")
	lauf.pruefe(weit.leben == 20.0, "3 m weiter passiert nichts")
	leben = Spiel.koerper.leben
	await Arena.warte(lauf, 24.6)
	lauf.pruefe(b.lage == Brennbar.Lage.BRENNT and b.feuer != null, "Nach 29,6 s brennt es noch")
	lauf.pruefe(Spiel.koerper.leben >= leben, "In 12 m Abstand tut es nicht weh")
	await Arena.warte(lauf, 0.8)
	lauf.pruefe(b.lage == Brennbar.Lage.VERRUSST and b.feuer == null, "Nach 30 s ist es aus")
	lauf.pruefe(daneben.lage == Brennbar.Lage.KALT, "Es springt nicht über")
	lauf.pruefe(not b.entzuende(Vector3.ZERO), "Verkohltes brennt nicht noch einmal")
	lauf.pruefe("verrusst:test_holz" in Spiel.stand.zerstoert, "Steht im Spielstand")
	await Arena.weg(a, lauf)


## L-ASO-09: Der Pinkelstrahl löscht
func test_feuer_pinkeln() -> void:
	var a := await Arena.neu(lauf)
	_ab(a)
	var b := _holz(a, Vector3(0, 0, -2.4))
	b.entzuende(b.position)
	await Arena.warte(lauf, 2.5)
	Spiel.koerper.drang = 60.0
	Input.action_press("pinkeln")
	await Arena.warte(lauf, 1.4)
	Input.action_release("pinkeln")
	lauf.pruefe(b.lage == Brennbar.Lage.VERRUSST, "Eine Sekunde Strahl löscht es")
	await Arena.weg(a, lauf)


## L-ASO-09: Alles aus der Tabelle „Feuer" kann brennen und wird schwarz, auch nach dem Laden
func test_feuer_tabelle() -> void:
	var soll := {1: ["muelleimer_imbiss", "muelleimer_vorplatz", "hof_tonne", "tonne_strasse_1", "tonne_park", "absperrband_1", "absperrband_2", "absperrband_3", "unterschriftenliste", "bushaltestelle"],
		2: ["muelleimer_tanz", "eingangsvorhang", "jackenstaender", "sofa", "theke", "buffet", "aufsteller"],
		3: ["flurkisten_1", "lagerkisten_1", "vip_sofa", "portraet", "shirtkisten"], 4: ["buehnenvorhang", "djpult"]}
	for nr: int in soll:
		var z := await Zonenlauf.neu(lauf, nr, func() -> void: Spiel.stand.zerstoert = ["verrusst:" + soll[nr][0]])
		var da := {}
		for b: Brennbar in lauf.get_nodes_in_group("brennbar"):
			da[b.kennung] = b
		lauf.pruefe(da[soll[nr][0]].lage == Brennbar.Lage.VERRUSST, "%s ist vom letzten Mal schwarz" % soll[nr][0])
		for k: String in soll[nr]:
			lauf.pruefe(da.has(k), "Zone %d: %s brennt" % [nr, k])
			if da.has(k):
				var vorher := _schwarze(z)
				da[k].schwaerze()
				lauf.pruefe(da[k].lage == Brennbar.Lage.VERRUSST or _schwarze(z) > vorher, "Zone %d: %s wird schwarz" % [nr, k])
		await Zonenlauf.weg(z, lauf)


func _schwarze(z: Zone) -> int:
	var zahl := 0
	for g: Node in z.find_children("*", "GeometryInstance3D", true, false):
		if g.material_override is StandardMaterial3D and g.material_override.roughness == 1.0:
			zahl += 1
		elif g is MeshInstance3D and g.get_instance_shader_parameter("toenung") == Color("#2c2623"):
			zahl += 1
	return zahl


## L-ASO-09: Gäste im Umkreis von 6 m rennen weg. Nach 10 s kommen zwei Security, löschen und werden dann wütend.
func test_feuer_club() -> void:
	var z := await Zonenlauf.neu(lauf, 2)
	Spiel.fistus.global_position = Vector3(-3, 0.02, 9)
	var b: Brennbar = lauf.get_nodes_in_group("brennbar").filter(func(x: Brennbar) -> bool: return x.kennung == "aufsteller")[0]
	var g := Gast.neu("meckerer")
	g.position = b.global_position + Vector3(2.5, 0, -2.0)
	z.add_child(g)
	b.entzuende(b.global_position + Vector3.UP)
	await Arena.warte(lauf, 2.2)
	lauf.pruefe(not is_instance_valid(g) or g.tut == Gast.Tut.FLIEHT, "Der Gast flieht")
	await Arena.warte(lauf, 9.0)
	lauf.pruefe(lauf.get_nodes_in_group("loescher").is_empty(), "Nach 9,7 s ist noch keiner da")
	await Arena.warte(lauf, 0.8)
	var l := lauf.get_nodes_in_group("loescher")
	lauf.pruefe(l.size() == 2, "Nach 10 s kommen zwei: %d" % l.size())
	lauf.pruefe(l.all(func(s: Loescher) -> bool: return not s.wuetend and s.figur.sache_in_hand("Left") != null), "Mit Feuerlöscher, noch nicht wütend")
	var n := 0
	while b.lage == Brennbar.Lage.BRENNT and n < 900:
		n += 1
		await lauf.physics_frame
	lauf.pruefe(b.lage == Brennbar.Lage.VERRUSST and n < 780, "Sie löschen nach %.1f s" % (n / 60.0))
	await Arena.warte(lauf, 0.2)
	lauf.pruefe(l.any(func(s: Variant) -> bool: return is_instance_valid(s) and s.wuetend), "Erst danach werden sie wütend")
	await Zonenlauf.weg(z, lauf)


# --- Liegende --------------------------------------------------------------

func _liegender(z: Node3D, ort: Vector3, modell := "") -> Gast:
	var g := Gast.neu("meckerer")
	if not modell.is_empty():
		g.nimm_modell(modell)
	g.gesteuert = true
	g.position = ort
	z.add_child(g)
	await Arena.warte(lauf, 0.1)
	var t := Treffer.neu(Spiel.fistus, "schwer", 999.0)
	t.richtung = Vector3.FORWARD
	g.nimm_treffer(t)
	g.liege_zeit = 999.0
	await Arena.warte(lauf, 2.0)
	g.global_position = ort
	await Arena.warte(lauf, 0.1)
	return g


## L-ASO-05: Liegende anpinkeln, ausziehen, einmal beklauen. Schläge ändern nichts mehr.
func test_liegende() -> void:
	var a := await Arena.neu(lauf)
	var f := _ab(a)
	var g := await _liegender(a, Vector3(0, 0, -1.2))
	for l: Node in lauf.get_nodes_in_group("lose_sachen"):
		l.free()
	var taten := []
	Ereignisse.schandtat.connect(func(art: String, _o: Vector3, w: Node) -> void: taten.append([art, w]))
	f.schaue_an(g.griffpunkt())
	await Arena.warte(lauf, 0.2)
	lauf.pruefe(f.haende.ziel == g and f.haende.wort == Texte.text("wort.durchsuchen") and f.haende.wort_halten == Texte.text("wort.ausziehen"), "Beides steht zur Wahl")
	# Zu kurz gehalten zieht nichts aus
	Input.action_press("benutzen")
	await Arena.warte(lauf, 0.6)
	lauf.pruefe(f.handlung.get("name", "") == "ausziehen" and not g.ausgezogen, "Nach 0,6 s zieht er noch")
	Input.action_release("benutzen")
	await Arena.warte(lauf, 0.3)
	lauf.pruefe(not g.ausgezogen and f.handlung.is_empty(), "Losgelassen: nichts passiert")
	Input.action_press("benutzen")
	await Arena.warte(lauf, 0.88)
	Input.action_release("benutzen")
	lauf.pruefe(g.ausgezogen and taten == [["ausziehen", g]], "Nach 0,8 s ist die Hose ab: %s" % [taten])
	lauf.pruefe(not g.durchsucht, "Durchsucht ist er dabei nicht")
	await Arena.warte(lauf, 0.5)
	await Arena.tippe(lauf, "benutzen", 0.05)
	lauf.pruefe(f.handlung.get("name", "") == "durchsuchen", "Kurz gedrückt durchsucht")
	await Arena.warte(lauf, 1.6)
	lauf.pruefe(g.durchsucht and taten.size() == 2 and taten[1][0].begins_with("klauen"), "Einmal beklaut")
	Spiel.hand = null
	await Arena.tippe(lauf, "benutzen", 0.05)
	await Arena.warte(lauf, 1.6)
	lauf.pruefe(taten.size() == 2 and f.haende.ziel != g, "Ein zweites Mal geht nicht")
	Spiel.koerper.drang = 60.0
	Input.action_press("pinkeln")
	await Arena.warte(lauf, 0.8)
	Input.action_release("pinkeln")
	await Arena.warte(lauf, 0.6)
	lauf.pruefe(["anpinkeln", g] in taten, "Anpinkeln geht auch im Liegen")
	var ort := g.global_position
	f.angriffe.schlage("tritt")
	await Arena.warte(lauf, 1.0)
	lauf.pruefe(not g.nimm_treffer(Treffer.neu(f, "messer", 50.0)) and g.liegt and not g.tot and g.global_position.is_equal_approx(ort), "Treten ändert nichts")
	await Arena.weg(a, lauf)


## Farben an den Ecken sind auf 8 Bit gerundet, ein, zwei Stufen daneben sind dieselbe Farbe
func _fast(k: String, soll: String) -> bool:
	var a := Color(k)
	var b := Color(soll)
	return maxf(absf(a.r - b.r), maxf(absf(a.g - b.g), absf(a.b - b.b))) < 0.02


## L-ASO-05: Bei allen 24 Gästen kommt eine einfarbige Unterhose zum Vorschein, das Oberteil bleibt, nichts ist nackt
func test_ausziehen_modelle() -> void:
	for name_: String in Gast.MODELLE.keys() + Security.MODELLE + Roadie.MODELLE + ["albrecht", "kante", "udo", "spitzer", "greta", "maurice", "raucher"]:
		var figur := Figur.spielfigur(name_)
		lauf.root.add_child(figur)
		var vorher := _farben(figur, 1.10, 9.0)
		var da := _farben(figur, 0.74, 0.86)
		Entkleidung.zieh_aus(figur, name_, Entkleidung.FARBEN[0])
		var rumpf := _farben(figur, 1.10, 9.0)
		var schritt := _farben(figur, 0.74, 0.86)
		var ton: String = Entkleidung.FARBEN[0].to_html(false)
		lauf.pruefe(rumpf.keys() == vorher.keys() or vorher.keys().all(func(k: String) -> bool: return rumpf.has(k)), name_ + ": Das Oberteil bleibt")
		lauf.pruefe(schritt.has(ton), name_ + ": trägt eine Unterhose")
		# Gürtel, Tasche und was vorher schon frei war dürfen bleiben, neue Haut hat dort nichts zu suchen
		var fremd := schritt.keys().filter(func(k: String) -> bool: return k != ton and not da.has(k) and not _fast(k, Entkleidung.MUSTER[0][0][0]))
		lauf.pruefe(schritt.keys().any(_fast.bind(Entkleidung.MUSTER[0][0][0])), name_ + ": Die Unterhose hat Herzen")
		lauf.pruefe(fremd.is_empty(), name_ + ": Im Schritt ist nichts anderes zu sehen %s" % [fremd])
		figur.queue_free()
		await lauf.process_frame


func _farben(figur: Figur, von: float, bis: float) -> Dictionary:
	var da := {}
	for m: MeshInstance3D in figur.skelett.find_children("*", "MeshInstance3D", true, false):
		if m.skin == null:
			continue
		for s in m.mesh.get_surface_count():
			var t := m.mesh.surface_get_arrays(s)
			for i in t[Mesh.ARRAY_VERTEX].size():
				if t[Mesh.ARRAY_VERTEX][i].y > von and t[Mesh.ARRAY_VERTEX][i].y < bis:
					da[(t[Mesh.ARRAY_COLOR][i] as Color).linear_to_srgb().to_html(false)] = true
	return da


## Nach einem Streit geht der Wirt zurück hinter die Theke und steht niemandem im Weg
func test_ralle_geht_heim() -> void:
	var z := await Zonenlauf.neu(lauf, 2)
	var r: Ralle = z.ralle
	Spiel.fistus.global_position = Vector3(-10.2, 0.02, -5.5)
	await Arena.warte(lauf, 0.3)
	var heim: Vector3 = r.platz.ort
	r.werde_wuetend()
	await Arena.warte(lauf, 3.0)
	r.beruhige_dich()
	Spiel.fistus.global_position = Vector3(12, 0.02, 5)
	await Arena.warte(lauf, 9.0)
	lauf.pruefe(not r.wuetend and r.abstand_zu(heim) < 0.6, "Er steht wieder an seinem Platz: %.1f m" % r.abstand_zu(heim))
	await Zonenlauf.weg(z, lauf)


## L-CLUB-09, L-ASO-05: Die Krawatte weist auf Mülleimer und auf den ersten Liegenden hin, aber nur auf Unbekanntes
func test_hinweise() -> void:
	var a := await Arena.neu(lauf)
	_ab(a)
	var m := Muelleimer.neuer("test_eimer", Vector3(2.5, 0, 0))
	a.add_child(m)
	await Arena.warte(lauf, 0.4)
	var g := await _liegender(a, Vector3(0, 0, -1.2))
	await Arena.warte(lauf, 0.4)
	var wartend: Array = a.krawatte._wartend.map(func(w: Dictionary) -> String: return w.name)
	var kennt: Array = wartend + Spiel.stand.dauerhaft.hinweise
	lauf.pruefe("muelleimer" in kennt and "liegt" in kennt, "Beide Hinweise kommen: %s" % [kennt])
	Spiel.stand.dauerhaft.hinweise.clear()
	g.zieh_aus()
	lauf.pruefe("liegt" in Spiel.stand.dauerhaft.hinweise, "Wer schon ausgezogen hat, braucht ihn nicht")
	await Arena.weg(a, lauf)


## Unter dem Rock fehlen am Modell Flächen, die man nie sah. Ohne Rock gehen die Beine trotzdem ganz herum, vom Schuh bis zur Hose.
func test_beine_ohne_luecke() -> void:
	for name_: String in Gast.MODELLE.keys():
		var figur := Figur.spielfigur(name_)
		lauf.root.add_child(figur)
		Entkleidung.zieh_aus(figur, name_, Entkleidung.FARBEN[1])
		var offen := []
		for hoch: float in [0.2, 0.3, 0.4, 0.46, 0.5, 0.55, 0.59, 0.65, 0.72]:
			for seite: float in [-1.0, 1.0]:
				var rund := {}
				for m: MeshInstance3D in figur.skelett.find_children("*", "MeshInstance3D", true, false):
					if m.skin == null:
						continue
					for s in m.mesh.get_surface_count():
						var e: PackedVector3Array = m.mesh.surface_get_arrays(s)[Mesh.ARRAY_VERTEX]
						for i in range(0, e.size() - 2, 3):
							if minf(e[i].y, minf(e[i + 1].y, e[i + 2].y)) <= hoch and maxf(e[i].y, maxf(e[i + 1].y, e[i + 2].y)) >= hoch:
								var o := (e[i] + e[i + 1] + e[i + 2]) / 3.0 - Vector3(seite * 0.10, 0, 0)
								if absf(o.x) < 0.14 and absf(o.z) < 0.2:
									rund[int(floorf((atan2(o.z, o.x) + PI) / TAU * 5.99))] = true
				if rund.size() < 6:
					offen.append("%.2f m %s" % [hoch, "links" if seite > 0.0 else "rechts"])
		lauf.pruefe(offen.is_empty(), "%s: rundum geschlossen %s" % [name_, offen])
		figur.queue_free()
		await lauf.process_frame
