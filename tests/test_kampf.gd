extends RefCounted
## Fistus in der Arena: Bewegung, Angriffe, Hand, Gegner. Kapitel 7, 10 und 11.

var lauf: SceneTree


func _lerne(namen: Array) -> void:
	for n: String in namen:
		Spiel.stand.dauerhaft.angriffe.append(n)


## L-KAMPF-06: kein Blocken, Ausweichen bringt 2,2 m und schützt von 0,05 bis 0,35 s
func test_ausweichen() -> void:
	lauf.pruefe(not Belegung.STANDARD.has("blocken"), "Es gibt keine Blocktaste")
	var a := await Arena.neu(lauf)
	var f := Spiel.fistus
	Spiel.koerper.pegel = 10.0
	var ort := f.global_position
	Input.action_press("ausweichen")
	await lauf.physics_frame
	Input.action_release("ausweichen")
	var schutz := []
	for i in 40:
		if f.ausweicht():
			schutz.append(f.ist_unverwundbar())
		await lauf.physics_frame
	lauf.pruefe(absf(f.global_position.distance_to(ort) - 2.2) < 0.15, "Abstand danach: %.2f" % f.global_position.distance_to(ort))
	lauf.pruefe(not schutz[0] and schutz.count(true) >= 17, "Schutz ab 0,05 s bis zum Ende: %s" % [schutz])
	ort = f.global_position
	await Arena.tippe(lauf, "ausweichen")
	lauf.pruefe(f.global_position.distance_to(ort) < 0.1, "Danach ist 0,8 s Pause")
	await Arena.weg(a, lauf)


## Kapitel 7: beide Hände immer im Bild, unten links und rechts, die Sache ragt aus der Faust
func test_haende_im_bild() -> void:
	var a := await Arena.neu(lauf)
	var f := Spiel.fistus
	for art: String in ["flasche_gruen", "flasche_gruen_ohne_boden", "flasche_gruen_zacken", "becher", "dose"]:
		Spiel.hand = Sache.aus_netzname(art)
		for i in 30:
			await lauf.physics_frame
		for seite: String in ["Left", "Right"]:
			# Mitte der Faust, 8 cm vor dem Handgelenk
			var s := f.figur.skelett
			var lage := s.global_transform * s.get_bone_global_pose(s.find_bone(seite + "Hand"))
			var p := _im_bild(f.kamera, lage * Vector3(0, 0.08, 0))
			lauf.pruefe(p.y > -1.0 and p.y < -0.3 and absf(p.x) > 0.35 and absf(p.x) < 1.0 and (p.x < 0.0) == (seite == "Left"), "%s, %s bei %s" % [art, seite, p])
		var oben := -INF
		for m: MeshInstance3D in f.figur.find_child("*BoneAttachment3D*", true, false).find_children("*", "MeshInstance3D", true, false):
			for i in 8:
				oben = maxf(oben, _im_bild(f.kamera, m.global_transform * m.get_aabb().get_endpoint(i)).y)
		lauf.pruefe(oben > -0.45, "%s ragt bis %.2f ins Bild" % [art, oben])
	await Arena.weg(a, lauf)


## Bildort von -1 bis 1, unten links ist (-1, -1)
func _im_bild(k: Camera3D, ort: Vector3) -> Vector2:
	var p := k.global_transform.affine_inverse() * ort
	if p.z > -k.near:
		return Vector2(9, 9)
	var h := tan(deg_to_rad(k.fov) / 2.0) * -p.z
	return Vector2(p.x / (h * 16.0 / 9.0), p.y / h)


func test_laufen() -> void:
	var a := await Arena.neu(lauf)
	var f := Spiel.fistus
	Spiel.koerper.pegel = 10.0
	for p: Array in [[["vor"], 3.6], [["vor", "rennen"], 5.8], [["rechts"], 3.24], [["zurueck"], 2.52]]:
		for t: String in p[0]:
			Input.action_press(t)
		await Arena.warte(lauf, 0.2)
		var ort := f.global_position
		await Arena.warte(lauf, 0.5)
		var v := f.global_position.distance_to(ort) / 0.5
		for t: String in p[0]:
			Input.action_release(t)
		lauf.pruefe(absf(v - p[1]) < 0.15, "%s: %.2f statt %.2f m/s" % [p[0], v, p[1]])
	await Arena.weg(a, lauf)


## L-KAMPF-05: kurz ist leicht, lang ist schwer, die Sache in der Hand bestimmt den Angriff
func test_welcher_angriff() -> void:
	var a := await Arena.neu(lauf, 4)
	var namen := []
	Spiel.fistus.angriffe.zugeschlagen.connect(func(n: String) -> void: namen.append(n))
	await Arena.tippe(lauf, "schlagen", 0.1)
	await Arena.warte(lauf, 0.6)
	await Arena.tippe(lauf, "schlagen", 0.30)
	await Arena.warte(lauf, 0.6)
	await Arena.tippe(lauf, "schlagen", 0.42)
	await Arena.warte(lauf, 0.8)
	lauf.pruefe(namen == ["leicht", "leicht", "schwer"], "Unter 0,35 s leicht, darüber schwer: %s" % [namen])
	# L-KLAU-06: vor FLASCHENPOST nur die Faust
	namen.clear()
	for art: String in ["flasche_gruen", "dose", "becher"]:
		Spiel.hand = Sache.neu(art)
		await Arena.tippe(lauf, "schlagen")
		await Arena.warte(lauf, 0.7)
	lauf.pruefe(namen == ["leicht", "leicht", "leicht"], "Vor FLASCHENPOST schlägt nur die Faust: %s" % [namen])
	_lerne(["flasche", "kopfnuss"])
	namen.clear()
	for art: String in ["flasche_gruen", "dose", "becher"]:
		Spiel.hand = Sache.neu(art)
		await Arena.tippe(lauf, "schlagen")
		await Arena.warte(lauf, 0.7)
	Spiel.hand = null
	await Arena.tippe(lauf, "schlagen", 0.42)
	await Arena.warte(lauf, 0.8)
	await Arena.tippe(lauf, "treten")
	await Arena.warte(lauf, 0.9)
	lauf.pruefe(namen == ["flasche", "dose", "becher", "kopfnuss", "tritt"], "Danach bestimmt die Hand: %s" % [namen])
	await Arena.weg(a, lauf)


## Reichweite, Schaden und Wirkung aller Schläge
func test_schaden() -> void:
	var a := await Arena.neu(lauf)
	_lerne(["flasche", "kopfnuss"])
	Spiel.stand.dauerhaft.messer = true
	Spiel.koerper.steht_still = true
	var s := Spiel.koerper.staerke()
	for p: Array in [["leicht", null], ["schwer", "joint"], ["kopfnuss", null], ["tritt", null], ["messer", null], ["flasche", "flasche_gruen"], ["dose", "dose"], ["becher", "becher"]]:
		var k := a.puppe(Spiel.fistus.global_position + Vector3(0, 0, -1.2), 500.0)
		await lauf.physics_frame
		await lauf.physics_frame
		Spiel.hand = Sache.neu(p[1]) if p[1] else null
		Spiel.fistus.angriffe.schlage(p[0])
		await Arena.warte(lauf, 0.8)
		var soll: float = Werte.zahl("kampf", p[0] + ".schaden") * s
		lauf.pruefe(absf(500.0 - k.leben - soll) < 0.1, "%s macht %.1f statt %.1f" % [p[0], 500.0 - k.leben, soll])
		if p[0] == "becher":
			lauf.pruefe(k.blind_zeit > 0.5 and k.ist_offen(), "Voller Becher macht blind")
		if p[0] == "tritt":
			lauf.pruefe(k.global_position.z < -2.2, "Tritt stößt weg: %.1f" % -k.global_position.z)
		k.free()
		var fern := a.puppe(Spiel.fistus.global_position + Vector3(0, 0, -3.2), 500.0)
		await lauf.physics_frame
		Spiel.hand = null
		Spiel.fistus.angriffe.schlage(p[0])
		await Arena.warte(lauf, 0.8)
		lauf.pruefe(fern.leben == 500.0, "%s reicht keine 3 m" % p[0])
		fern.free()
	await Arena.weg(a, lauf)


## L-KAMPF-09: drei Treffer, drei Zustände, Fehlschläge zählen nicht. L-KLAU-06: danach ist sie leer.
func test_flasche() -> void:
	var a := await Arena.neu(lauf)
	_lerne(["flasche"])
	Spiel.koerper.steht_still = true
	Spiel.hand = Sache.neu("flasche_gruen")
	var f := Spiel.fistus
	await Arena.tippe(lauf, "schlagen")
	await Arena.warte(lauf, 0.8)
	lauf.pruefe(Spiel.hand.schlaege == 0 and Spiel.hand.voll(), "Ein Fehlschlag ändert nichts")
	var k := a.puppe(f.global_position + Vector3(0, 0, -1.1), 900.0)
	var namen := [Spiel.hand.netzname()]
	for i in 3:
		k.global_position = f.global_position + Vector3(0, 0, -1.1)
		await Arena.tippe(lauf, "schlagen")
		await Arena.warte(lauf, 0.9)
		if i == 0:
			lauf.pruefe(not Spiel.hand.voll(), "Nach dem ersten Treffer ist sie leer")
		namen.append(Spiel.hand.netzname() if Spiel.hand else "weg")
	lauf.pruefe(namen == ["flasche_gruen", "flasche_gruen_ohne_boden", "flasche_gruen_zacken", "weg"], "Zustände: %s" % [namen])
	await Arena.weg(a, lauf)


## L-KAMPF-14: Mit der Flasche links sticht die rechte Hand zu
func test_messer_mit_flasche() -> void:
	var a := await Arena.neu(lauf)
	_lerne(["flasche"])
	Spiel.stand.dauerhaft.messer = true
	Spiel.hand = Sache.neu("flasche_gruen")
	var k := a.puppe(Spiel.fistus.global_position + Vector3(0, 0, -1.1), 900.0)
	await lauf.physics_frame
	await Arena.tippe(lauf, "zustechen")
	await Arena.warte(lauf, 0.9)
	lauf.pruefe(k.leben < 900.0 and k.letzter_angriff == "messer", "Stich trifft")
	lauf.pruefe(Spiel.hand != null and Spiel.hand.schlaege == 0 and Spiel.hand.voll(), "Flasche bleibt unverändert")
	await Arena.weg(a, lauf)


## L-KAMPF-08: Nur Messer und zersplitterte Flasche töten, K. o. steht nach 30 bis 50 s auf
func test_ko_und_tod() -> void:
	var a := await Arena.neu(lauf)
	_lerne(["flasche", "kopfnuss", "packen", "raserei"])
	for n: String in ["leicht", "schwer", "kopfnuss", "tritt", "flasche", "dose", "becher", "schwingen", "gepackten_werfen", "raserei", "splitter", "messer"]:
		var k := a.puppe(Vector3(20, 0, 0), 1.0)
		await lauf.physics_frame
		Spiel.fistus.angriffe.treffe_mit(k, Spiel.fistus.angriffe.baue_treffer(n))
		lauf.pruefe(k.liegt and k.tot == (n in ["splitter", "messer"]), "%s: tot ist %s" % [n, k.tot])
		k.free()
	var ko := a.puppe(Vector3(20, 0, 0), 1.0)
	var tot := a.puppe(Vector3(-20, 0, 0), 1.0)
	await lauf.physics_frame
	Spiel.fistus.angriffe.treffe_mit(ko, Spiel.fistus.angriffe.baue_treffer("schwer"))
	Spiel.fistus.angriffe.treffe_mit(tot, Spiel.fistus.angriffe.baue_treffer("messer"))
	Spiel.koerper.steht_still = true
	var zeit := 0.0
	while ko.liegt and zeit < 60.0:
		await lauf.physics_frame
		zeit += 1.0 / 60.0
	lauf.pruefe(zeit > 30.0 and zeit < 54.0, "Steht nach %.0f s wieder" % zeit)
	lauf.pruefe(tot.liegt and tot.tot, "Tote bleiben liegen")
	await Arena.weg(a, lauf)


## L-KAMPF-07: Bildstopp und Wackeln nach der Tabelle, Dauerklicken hält keinen im Taumeln
func test_wucht_und_dauertaumeln() -> void:
	var a := await Arena.neu(lauf)
	_lerne(["flasche", "kopfnuss"])
	var gemeldet := []
	var merke := func(s: float, w: float) -> void: gemeldet.append([s, w])
	Ereignisse.wucht.connect(merke)
	for p: Array in [["leicht", 0.05, 0.15], ["schwer", 0.09, 0.3], ["kopfnuss", 0.09, 0.3], ["tritt", 0.09, 0.3], ["flasche", 0.09, 0.3], ["messer", 0.09, 0.25], ["splitter", 0.09, 0.25]]:
		var k := a.puppe(Vector3(20, 0, 0), 900.0)
		await lauf.physics_frame
		gemeldet.clear()
		Spiel.fistus.angriffe.treffe_mit(k, Spiel.fistus.angriffe.baue_treffer(p[0]))
		lauf.pruefe(gemeldet == [[p[1], p[2]]], "%s: Bildstopp und Wackeln %s" % [p[0], gemeldet])
		lauf.pruefe(k.taumel_zeit > 0.0, "%s lässt taumeln" % p[0])
		k.leben = 1.0
		gemeldet.clear()
		k._taumelschutz = 0.0
		Spiel.fistus.angriffe.treffe_mit(k, Spiel.fistus.angriffe.baue_treffer(p[0]))
		lauf.pruefe(gemeldet == [[0.14, 0.5]], "%s als letzter Treffer: %s" % [p[0], gemeldet])
		k.free()
	Ereignisse.wucht.disconnect(merke)
	await Arena.warte(lauf, 1.0)
	var g := a.gegner(Spiel.fistus.global_position + Vector3(0, 0, -1.2), 9999.0)
	g.werde_wuetend()
	Spiel.koerper.steht_still = true
	var vorher := Spiel.koerper.leben
	var zeit := 0.0
	var laengste := 0.0
	var seit := 0.0
	while zeit < 14.0:
		if Spiel.fistus.ist_frei():
			Spiel.fistus.angriffe.schlage("leicht")
		await lauf.physics_frame
		zeit += 1.0 / 60.0
		seit += 1.0 / 60.0
		if not g.angriff.is_empty():
			laengste = maxf(laengste, seit)
			seit = 0.0
	lauf.pruefe(laengste <= 4.0 and seit <= 4.0, "Längste Zeit ohne Angriff: %.1f s" % maxf(laengste, seit))
	lauf.pruefe(Spiel.koerper.leben < vorher, "Er kommt auch durch")
	await Arena.weg(a, lauf)


## L-KAMPF-07: Auch Kopfnüsse im Dauertakt halten niemanden fest
func test_kein_dauerbetaeuben() -> void:
	var a := await Arena.neu(lauf)
	_lerne(["kopfnuss"])
	Spiel.koerper.steht_still = true
	var g := a.gegner(Vector3(0, 0, -1.2), 9000.0)
	await lauf.physics_frame
	g.werde_wuetend()
	var laengste := 0.0
	var seit := 0.0
	for i in 15 * 60:
		Spiel.koerper.leben = 100.0
		if i % 30 == 0:
			var t := Spiel.fistus.angriffe.baue_treffer("kopfnuss")
			t.rueckstoss = 0.0
			g.nimm_treffer(t.ziele(g))
		await lauf.physics_frame
		seit += 1.0 / 60.0
		if not g.angriff.is_empty():
			laengste = maxf(laengste, seit)
			seit = 0.0
	lauf.pruefe(maxf(laengste, seit) <= 4.0, "Längste Zeit ohne Angriff: %.1f s" % maxf(laengste, seit))
	await Arena.weg(a, lauf)


## L-GEGN-04: höchstens fünf greifen an, höchstens zwei holen aus, 1,2 s zwischen zwei Ansagen
func test_zehn_gegner() -> void:
	var a := await Arena.neu(lauf)
	Spiel.koerper.steht_still = true
	var alle: Array[Gegner] = []
	for i in 10:
		var g := a.gegner(Vector3(sin(i * TAU / 10), 0, cos(i * TAU / 10)) * 5.0)
		alle.append(g)
	await lauf.physics_frame
	for g in alle:
		g.werde_wuetend()
	var meiste := 0
	var meiste_ansagen := 0
	var kuerzester := 99.0
	var seit := 99.0
	var zahl := 0
	var waren := {}
	for i in 30 * 60:
		Spiel.koerper.leben = 100.0
		await lauf.physics_frame
		seit += 1.0 / 60.0
		meiste = maxi(meiste, Spiel.kampf.angreifer())
		var holen := 0
		for g in alle:
			var holt := not g.angriff.is_empty()
			holen += int(holt)
			if holt and not waren.get(g, false):
				kuerzester = minf(kuerzester, seit)
				seit = 0.0
				zahl += 1
			waren[g] = holt
		meiste_ansagen = maxi(meiste_ansagen, holen)
	lauf.pruefe(meiste == 5, "Angreifer gleichzeitig: %d" % meiste)
	lauf.pruefe(meiste_ansagen <= 2, "Ansagen gleichzeitig: %d" % meiste_ansagen)
	lauf.pruefe(kuerzester >= 1.18 and zahl > 10, "Abstand der Ansagen: %.2f s bei %d Ansagen" % [kuerzester, zahl])
	await Arena.weg(a, lauf)


## L-KLAU-03, L-KLAU-04: nur eine Sache, das Alte landet vor den Füßen, Treffer brechen das Trinken nicht ab
func test_hand() -> void:
	var a := await Arena.neu(lauf)
	var f := Spiel.fistus
	Spiel.koerper.steht_still = true
	f.haende.nimm(Sache.neu("becher"))
	f.haende.nimm(Sache.neu("flasche_gruen"))
	await Arena.warte(lauf, 1.0)
	var lose := lauf.get_nodes_in_group("lose_sachen")
	lauf.pruefe(Spiel.hand.art == "flasche_gruen" and lose.size() == 1, "Eine Sache in der Hand, eine am Boden")
	lauf.pruefe(lose[0].sache.art == "becher" and lose[0].sache.voll() and lose[0].global_position.distance_to(f.global_position) < 1.2, "Der Becher liegt voll vor den Füßen")
	f.schaue_an(lose[0].griffpunkt())
	await Arena.warte(lauf, 0.2)
	lauf.pruefe(f.haende.ziel == lose[0], "Er lässt sich wieder nehmen")
	await Arena.tippe(lauf, "benutzen")
	await Arena.warte(lauf, 0.6)
	lauf.pruefe(Spiel.hand.art == "becher", "Getauscht")
	var vorher := Spiel.koerper.pegel
	await Arena.tippe(lauf, "konsumieren")
	await Arena.warte(lauf, 0.5)
	var k := a.puppe(Vector3(0, 0, 3))
	f.nimm_treffer(Treffer.neu(k, "test", 4.0))
	await Arena.warte(lauf, 3.0)
	lauf.pruefe(Spiel.koerper.pegel > vorher + 11.0 and not Spiel.hand.voll(), "Trotz Treffer ausgetrunken")
	Spiel.hand = Sache.neu("flasche_gruen")
	await Arena.tippe(lauf, "konsumieren")
	await Arena.warte(lauf, 0.4)
	await Arena.tippe(lauf, "ausweichen")
	await Arena.warte(lauf, 2.0)
	lauf.pruefe(Spiel.hand.voll(), "Ausweichen bricht ab, die Flasche bleibt voll")
	await Arena.weg(a, lauf)


## L-KLAU-06: Würfe mit den Werten aus Kapitel 10
func test_werfen() -> void:
	var a := await Arena.neu(lauf)
	Spiel.koerper.steht_still = true
	for p: Array in [["flasche_gruen", 20.0], ["dose", 8.0], ["becher", 4.0], ["pizza", 2.0]]:
		var k := a.puppe(Vector3(0, 0, -6), 500.0)
		await lauf.physics_frame
		Spiel.fistus.schaue_an(k.mitte())
		Spiel.hand = Sache.neu(p[0])
		await Arena.tippe(lauf, "werfen")
		await Arena.warte(lauf, 1.2)
		lauf.pruefe(absf(500.0 - k.leben - p[1] * Spiel.koerper.staerke()) < 0.1 and Spiel.hand == null, "%s trifft mit %.1f" % [p[0], 500.0 - k.leben])
		k.free()
	await Arena.weg(a, lauf)


## Packen, schwingen, werfen
func test_packen() -> void:
	var a := await Arena.neu(lauf, 3)
	_lerne(["packen"])
	Spiel.koerper.steht_still = true
	var f := Spiel.fistus
	var k := a.puppe(Vector3(0, 0, -1.4), 500.0)
	var anderer := a.puppe(Vector3(0, 0, -4.5), 500.0)
	await lauf.physics_frame
	await Arena.tippe(lauf, "packen")
	lauf.pruefe(f.angriffe.gepackter == k and k.gepackt, "Gepackt")
	await Arena.tippe(lauf, "werfen")
	await Arena.warte(lauf, 2.0)
	lauf.pruefe(f.angriffe.gepackter == null and k.leben < 500.0 and anderer.leben < 500.0, "Geworfener und Getroffener nehmen Schaden: %.0f, %.0f" % [k.leben, anderer.leben])
	lauf.pruefe(absf(-k.global_position.z - 7.9) < 3.5, "Er fliegt etwa 7 m: %.1f" % -k.global_position.z)
	k.global_position = Vector3(0, 0, -1.4)
	await Arena.warte(lauf, 1.0)
	await Arena.tippe(lauf, "packen")
	for i in 3:
		await Arena.tippe(lauf, "schlagen")
		await Arena.warte(lauf, 1.0)
	lauf.pruefe(k.liegt and not k.tot, "Nach drei Schwüngen ist er K. o.")
	anderer.global_position = f.global_position + Vector3(0, 0, -1.4)
	anderer.leben = 500.0
	await Arena.warte(lauf, 0.5)
	await Arena.tippe(lauf, "packen")
	await Arena.warte(lauf, 6.5)
	lauf.pruefe(not anderer.gepackt and f.angriffe.gepackter == null, "Nach 6 s reißt er sich los")
	await Arena.weg(a, lauf)


## L-KAMPF-13: nur mit voller Wut, 8 s unverwundbar und grob lenkbar, danach 2 s wehrlos
func test_raserei() -> void:
	var a := await Arena.neu(lauf, 4)
	_lerne(["raserei"])
	Spiel.koerper.steht_still = true
	var f := Spiel.fistus
	Spiel.koerper.wut = 99.0
	await Arena.tippe(lauf, "raserei")
	lauf.pruefe(f.raserei_zeit <= 0.0, "Mit 99 Wut geht es nicht")
	Spiel.koerper.wut = 100.0
	var k := a.puppe(Vector3(0, 0, -5), 900.0)
	await Arena.tippe(lauf, "raserei")
	lauf.pruefe(f.raserei_zeit > 7.5 and Spiel.koerper.wut < 10.0, "Sie läuft, die Wut ist weg")
	lauf.pruefe(not f.nimm_treffer(Treffer.neu(k, "x", 50.0)) and Spiel.koerper.leben == 100.0, "Unverwundbar")
	await Arena.warte(lauf, 1.0)
	lauf.pruefe(k.leben < 900.0, "Wer im Weg steht, wird getroffen")
	var w := f.rotation.y
	f.drehe(3.0, 0.0)
	await Arena.warte(lauf, 0.5)
	lauf.pruefe(absf(f.rotation.y - w) <= deg_to_rad(46.0) and absf(f.rotation.y - w) > 0.3, "Lenken höchstens 90° je Sekunde: %.0f°" % rad_to_deg(f.rotation.y - w))
	for i in 600:
		if f.raserei_zeit <= 0.0:
			break
		await lauf.physics_frame
	lauf.pruefe(f.raserei_zeit <= 0.0 and f.wehrlos_zeit > 1.0 and not f.ist_frei(), "Danach wehrlos")
	lauf.pruefe(Spiel.koerper.wut == 0.0, "Die Wut steht danach auf 0: %.0f" % Spiel.koerper.wut)
	await Arena.warte(lauf, 2.1)
	lauf.pruefe(f.ist_frei(), "Nach 2 s ist er wieder frei")
	await Arena.weg(a, lauf)


## L-KAMPF-12: Der neue Angriff hält das Spiel 2 s an, der erste Treffer zählt doppelt
func test_neuer_angriff() -> void:
	var a := await Arena.neu(lauf)
	Spiel.koerper.steht_still = true
	Spiel._gesehen.clear()
	for art: String in ["klauen", "ko", "reste"]:
		Ereignisse.schandtat.emit(art, Vector3.ZERO, null)
	for i in 3:
		await lauf.process_frame
	lauf.pruefe(Spiel.szene is Idee and lauf.paused, "Die Zeit steht")
	var texte: Array = Spiel.szene.flaeche.find_children("*", "Label", true, false).map(func(l: Label) -> String: return l.text) if Spiel.szene else []
	lauf.pruefe("FISTUS HATTE EINE IDEE" in texte and "FLASCHENPOST" in texte and Einstellungen.taste_text("schlagen") in texte, "Name und Taste stehen da: %s" % [texte])
	var zeit := 0.0
	while Spiel.szene and zeit < 5.0:
		await lauf.process_frame
		zeit += 1.0 / 60.0
	lauf.pruefe(absf(zeit - 2.0) < 0.1 and not lauf.paused, "Nach 2 s geht es weiter: %.2f" % zeit)
	lauf.pruefe(Spiel.kann("flasche") and Spiel.gesehen("idee_flasche"), "Gelernt")
	var k := a.puppe(Vector3(0, 0, -1.2), 900.0)
	await lauf.physics_frame
	Spiel.hand = Sache.neu("flasche_gruen")
	await Arena.tippe(lauf, "schlagen")
	await Arena.warte(lauf, 1.2)
	var soll := 50.0 * Spiel.koerper.staerke()
	lauf.pruefe(absf(900.0 - k.leben - soll) < 0.1, "Doppelter Schaden: %.1f statt %.1f" % [900.0 - k.leben, soll])
	lauf.pruefe(-k.global_position.z > 4.5, "Er fliegt weit: %.1f m" % (-k.global_position.z - 1.2))
	await Arena.weg(a, lauf)


## L-KAMPF-12: Auch die übrigen Angriffe halten das Spiel an, ihr erster Treffer zählt doppelt, der zweite nicht
func test_neue_angriffe_alle() -> void:
	var zonen := {"kopfnuss": 2, "packen": 3, "raserei": 4}
	for name_: String in zonen:
		var a := await Arena.neu(lauf, zonen[name_])
		Spiel.koerper.steht_still = true
		Spiel._gesehen.clear()
		_lerne(Freischaltung.REIHE.slice(0, Freischaltung.REIHE.find(name_)))
		Spiel.koerper.erhoehe_wahnsinn(90.0)
		for i in 3:
			await lauf.process_frame
		lauf.pruefe(Spiel.szene is Idee and Spiel.szene.angriff == name_ and lauf.paused, "%s: Die Zeit steht" % name_)
		var texte: Array = Spiel.szene.flaeche.find_children("*", "Label", true, false).map(func(l: Label) -> String: return l.text) if Spiel.szene else []
		lauf.pruefe(Texte.text("angriff." + name_) in texte and Einstellungen.taste_text(Freischaltung.TASTE[name_]) in texte, "%s: Name und Taste: %s" % [name_, texte])
		await Zonenlauf.szene_vorbei(lauf)
		lauf.pruefe(Spiel.kann(name_) and Spiel.frisch.has(name_), "%s: gelernt" % name_)
		var schaden := []
		for i in 2:
			var k := a.puppe(Vector3(0, 0, -1.3), 9000.0)
			await lauf.physics_frame
			var angriffe := Spiel.fistus.angriffe
			angriffe.treffe_mit(k, angriffe.baue_treffer({"packen": "schwingen"}.get(name_, name_)).ziele(k))
			schaden.append(9000.0 - k.leben)
			k.queue_free()
			await lauf.physics_frame
		lauf.pruefe(schaden[1] > 0.0 and is_equal_approx(schaden[0], schaden[1] * 2.0), "%s: erst doppelt, dann normal: %s" % [name_, schaden])
		await Arena.weg(a, lauf)
