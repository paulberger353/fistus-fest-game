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
	# L-KLAU-06: vor ABSTECHEN nur die Faust
	namen.clear()
	for art: String in ["flasche_gruen", "dose", "becher"]:
		Spiel.hand = Sache.neu(art)
		await Arena.tippe(lauf, "schlagen")
		await Arena.warte(lauf, 0.7)
	lauf.pruefe(namen == ["leicht", "leicht", "leicht"], "Vor ABSTECHEN schlägt nur die Faust: %s" % [namen])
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
	await Arena.tippe(lauf, "kopfnuss")
	await Arena.warte(lauf, 0.9)
	lauf.pruefe(namen == ["flasche", "dose", "becher", "schwer", "tritt", "kopfnuss"], "Danach bestimmt die Hand, halten ist immer schwer: %s" % [namen])
	await Arena.weg(a, lauf)


## L-KAMPF-05: eigene Taste, mit und ohne Sache in der Hand, Satz nach vorn, 4 s Pause
func test_kopfnuss_taste() -> void:
	var a := await Arena.neu(lauf, 2)
	var f := Spiel.fistus
	Spiel.koerper.steht_still = true
	var namen := []
	f.angriffe.zugeschlagen.connect(func(n: String) -> void: namen.append(n))
	await Arena.tippe(lauf, "kopfnuss")
	lauf.pruefe(namen.is_empty(), "Ungelernt tut B nichts")
	_lerne(["kopfnuss"])
	Spiel.hand = Sache.neu("flasche_gruen")
	var ort := f.global_position
	await Arena.tippe(lauf, "kopfnuss")
	lauf.pruefe(namen == ["kopfnuss"] and f.angriffe.kopfnuss_bereit() < 0.1, "Sie kommt auch mit der Flasche in der Hand: %s" % [namen])
	await Arena.warte(lauf, 0.7)
	var weit := (f.global_position - ort).dot(f.vorn())
	lauf.pruefe(weit > 0.9 and weit < 1.4, "Kurzer Satz nach vorn: %.2f m" % weit)
	lauf.pruefe(Spiel.hand != null and Spiel.hand.voll(), "Die Flasche bleibt voll in der Hand")
	await Arena.warte(lauf, 2.6)
	await Arena.tippe(lauf, "kopfnuss")
	lauf.pruefe(namen.size() == 1 and f.angriffe.kopfnuss_bereit() > 0.7 and f.angriffe.kopfnuss_bereit() < 1.0, "Vor 4 s geht sie nicht noch einmal: %.2f" % f.angriffe.kopfnuss_bereit())
	await Arena.warte(lauf, 0.7)
	await Arena.tippe(lauf, "kopfnuss")
	lauf.pruefe(namen.size() == 2, "Nach 4 s schon")
	await Arena.weg(a, lauf)


## Der Getroffene taumelt 2 s, blutet aus der Nase und nimmt genau einen Treffer lang doppelten Schaden
func test_kopfnuss_macht_verwundbar() -> void:
	var a := await Arena.neu(lauf, 2)
	_lerne(["kopfnuss"])
	Spiel.koerper.steht_still = true
	var g := a.gegner(Vector3(0, 0, -1.8), 900.0)
	g.figur = Figur.spielfigur("gast_05")
	g.add_child(g.figur)
	await lauf.physics_frame
	await Arena.tippe(lauf, "kopfnuss")
	await Arena.warte(lauf, 0.35)
	lauf.pruefe(g.letzter_angriff == "kopfnuss" and g.taumel_zeit > 1.7 and g.wund_zeit > 1.7, "Er taumelt noch %.2f s" % g.taumel_zeit)
	lauf.pruefe(g.figur.skelett.get_node_or_null("Nasenbluten") != null, "Die Nase blutet")
	var schaden := []
	for i in 2:
		var vorher := g.leben
		var t := Spiel.fistus.angriffe.baue_treffer("leicht").ziele(g)
		g.nimm_treffer(t)
		schaden.append(vorher - g.leben)
	lauf.pruefe(is_equal_approx(schaden[0], schaden[1] * 2.0), "Der nächste Treffer zählt doppelt, der danach nicht: %s" % [schaden])
	g.nimm_treffer(Spiel.fistus.angriffe.baue_treffer("kopfnuss").ziele(g))
	await Arena.warte(lauf, 2.2)
	lauf.pruefe(g.wund_zeit <= 0.0 and g.taumel_zeit <= 0.0, "Nach 2 s ist es vorbei")
	await Arena.weg(a, lauf)


## Die Kappe in der unteren Zeile füllt sich wieder, umgelegt zeigt sie die neue Taste
func test_kopfnuss_in_der_zeile() -> void:
	var z := await Zonenlauf.neu(lauf, 2)
	var h: Hilfen = z.anzeige.hilfen
	var da := func() -> bool: return h._uebersicht._zeilen.any(func(e: Array) -> bool: return e[0] == ["kopfnuss"])
	Spiel.stand.dauerhaft.angriffe = ["flasche"]
	await Arena.warte(lauf, 0.1)
	lauf.pruefe(not da.call(), "Ungelernt steht sie nicht da")
	Spiel.stand.dauerhaft.angriffe = ["flasche", "kopfnuss"]
	Einstellungen.setze_taste("kopfnuss", KEY_J)
	await Arena.warte(lauf, 0.1)
	lauf.pruefe(da.call() and Kappe.wort("kopfnuss") == "J", "Gelernt steht sie unten, mit der eigenen Taste %s" % Kappe.wort("kopfnuss"))
	Input.action_press("kopfnuss")
	await Arena.warte(lauf, 1.0)
	Input.action_release("kopfnuss")
	var halb: float = h._uebersicht._voll.kopfnuss
	lauf.pruefe(halb > 0.1 and halb < 0.4, "Nach 1 s zu einem Viertel voll: %.2f" % halb)
	await Arena.warte(lauf, 3.3)
	lauf.pruefe(h._uebersicht._voll.kopfnuss == 1.0, "Nach 4 s voll")
	Einstellungen.standard_tasten()
	await Zonenlauf.weg(z, lauf)


## 60 s nach dem Lernen nie benutzt: Die Krawatte sagt es einmal. Wer sie benutzt hat, hört nichts.
func test_krawatte_erinnert_an_kopfnuss() -> void:
	for benutzt: bool in [false, true]:
		var z := await Zonenlauf.neu(lauf, 2, func() -> void: _lerne(["flasche", "kopfnuss"]))
		var gesagt := []
		var merke := func(t: String, _d: float) -> void: gesagt.append(t)
		Ereignisse.krawatte.connect(merke)
		z.krawatte.set_process(false)
		if benutzt:
			await Arena.tippe(lauf, "kopfnuss")
		await Arena.warte(lauf, 58.0)
		var wartet := func() -> bool: return z.krawatte._wartend.any(func(w: Dictionary) -> bool: return w.name == "kopfnuss")
		lauf.pruefe(not wartet.call(), "Vor 60 s sagt sie nichts dazu")
		await Arena.warte(lauf, 4.0)
		lauf.pruefe(wartet.call() == not benutzt, "Nach 60 s, benutzt %s: Hinweis %s" % [benutzt, wartet.call()])
		if not benutzt:
			z.krawatte.set_process(true)
			await Arena.warte(lauf, 12.0)
			lauf.pruefe(gesagt.count(Texte.text("hinweis.kopfnuss")) == 1 and "kopfnuss" in Spiel.stand.dauerhaft.hinweise, "Genau einmal")
		Ereignisse.krawatte.disconnect(merke)
		await Zonenlauf.weg(z, lauf)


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


## L-KAMPF-09: ein Schlag auf den Kopf und drei Stiche, Fehlschläge zählen nicht. L-KLAU-06: danach ist sie leer.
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
	var womit := []
	for i in 4:
		k.global_position = f.global_position + Vector3(0, 0, -1.1)
		var ort := f.global_position
		await Arena.tippe(lauf, "schlagen")
		await Arena.warte(lauf, 0.3)
		if i > 0:
			lauf.pruefe((f.global_position - ort).dot(f.vorn()) > 0.2, "Der Stich geht nach vorn: %.2f m" % (f.global_position - ort).dot(f.vorn()))
		await Arena.warte(lauf, 0.6)
		womit.append(k.letzter_angriff)
		if i == 0:
			lauf.pruefe(not Spiel.hand.voll(), "Nach dem ersten Treffer ist sie leer")
		namen.append(Spiel.hand.netzname() if Spiel.hand else "weg")
	lauf.pruefe(namen == ["flasche_gruen", "flasche_gruen_ohne_boden", "flasche_gruen_zacken", "flasche_gruen_zacken", "weg"], "Zustände: %s" % [namen])
	lauf.pruefe(womit == ["flasche", "splitter", "splitter", "splitter"], "Ein Schlag auf den Kopf, dann drei Stiche: %s" % [womit])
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
	var pause := roundi(Werte.zahl("kampf", "kopfnuss.pause") * 60.0)
	for i in 15 * 60:
		Spiel.koerper.leben = 100.0
		if i % 30 == 0:
			var t := Spiel.fistus.angriffe.baue_treffer("kopfnuss" if i % pause == 0 else "schwer")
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


## L-KAMPF-13: nur mit voller Wut, 12 s unverwundbar, voll steuerbar, danach 1 s Schnaufen
func test_raserei() -> void:
	var a := await Arena.neu(lauf, 3)
	_lerne(["raserei"])
	Spiel.koerper.steht_still = true
	var f := Spiel.fistus
	Spiel.koerper.wut = 99.0
	await Arena.tippe(lauf, "raserei")
	lauf.pruefe(f.raserei_zeit <= 0.0, "Mit 99 Wut geht es nicht")
	Spiel.koerper.wut = 100.0
	var k := a.puppe(Vector3(0, 0, 9), 900.0)
	await Arena.tippe(lauf, "raserei")
	lauf.pruefe(f.raserei_zeit > 11.5 and Spiel.koerper.wut < 10.0, "Er läuft, die Wut ist weg")
	lauf.pruefe(not f.nimm_treffer(Treffer.neu(k, "x", 50.0)) and Spiel.koerper.leben == 100.0, "Unverwundbar")
	var ort := f.global_position
	await Arena.warte(lauf, 0.5)
	lauf.pruefe(f.global_position.distance_to(ort) < 0.05, "Von selbst rennt er nicht mehr")
	var w := f.rotation.y
	f.drehe(1.2, 0.3)
	lauf.pruefe(is_equal_approx(f.rotation.y - w, 1.2) and is_equal_approx(f.neigung, 0.3), "Die Maus dreht sofort und ganz")
	f.drehe(-1.2, -0.3)
	Input.action_press("links")
	await Arena.warte(lauf, 0.6)
	Input.action_release("links")
	lauf.pruefe((f.global_position - ort).x < -1.5, "Er läuft, wohin er soll: %s" % (f.global_position - ort))
	await Arena.warte(lauf, 0.3)
	ort = f.global_position
	Input.action_press("rechts")
	await Arena.tippe(lauf, "ausweichen")
	Input.action_release("rechts")
	lauf.pruefe(f.ausweicht(), "Ausweichen geht")
	await Arena.warte(lauf, 0.6)
	lauf.pruefe((f.global_position - ort).x > 1.6, "Und trägt ihn zur Seite")
	var zeit := f.amoklauf.laeuft_seit
	while f.raserei_zeit > 0.0 and zeit < 30.0:
		await lauf.physics_frame
		zeit += 1.0 / 60.0
	lauf.pruefe(absf(zeit - 12.0) < 0.1, "Ohne Treffer nach 12 s vorbei: %.2f" % zeit)
	lauf.pruefe(f.wehrlos_zeit > 0.9 and not f.ist_frei() and Spiel.koerper.wut == 0.0, "Danach schnauft er, die Wut steht auf 0")
	await Arena.warte(lauf, 1.05)
	lauf.pruefe(f.ist_frei(), "Nach 1 s ist er wieder frei")
	await Arena.weg(a, lauf)


func _tobe(a: Arena) -> Fistus:
	_lerne(["raserei"])
	Spiel.koerper.steht_still = true
	await Arena.warte(lauf, 0.1)
	Spiel.koerper.wut = 100.0
	await Arena.tippe(lauf, "raserei")
	return Spiel.fistus


## Zuschlagen: Alle vor ihm fallen um, auch wer es überlebt
func test_amok_zuschlagen() -> void:
	var a := await Arena.neu(lauf, 3)
	var f := await _tobe(a)
	var drei := [a.gegner(Vector3(-0.8, 0, -1.4), 400.0), a.gegner(Vector3(0, 0, -1.5), 400.0), a.gegner(Vector3(0.8, 0, -1.4), 400.0)]
	var hinten := a.gegner(Vector3(0, 0, 1.5), 400.0)
	await lauf.physics_frame
	await Arena.tippe(lauf, "schlagen")
	await Arena.warte(lauf, 0.3)
	lauf.pruefe(drei.all(func(g: Gegner) -> bool: return g.leben < 400.0 and g.betaeubt_zeit > 1.0), "Alle drei liegen: %s" % [drei.map(func(g: Gegner) -> float: return g.betaeubt_zeit)])
	lauf.pruefe(hinten.leben == 400.0, "Wer hinter ihm steht, bleibt heil")
	# Gehalten schlägt er immer weiter
	var harter := a.puppe(f.global_position + f.vorn().slide(Vector3.UP).normalized() * 1.3, 99999.0)
	harter.ist_boss = true
	await lauf.physics_frame
	var gezaehlt := f.amoklauf.treffer
	Input.action_press("schlagen")
	for i in 78:
		harter.global_position = f.global_position + f.vorn().slide(Vector3.UP).normalized() * 1.3
		await lauf.physics_frame
	Input.action_release("schlagen")
	lauf.pruefe(f.amoklauf.treffer >= gezaehlt + 2, "Gehalten drischt er weiter: %d" % (f.amoklauf.treffer - gezaehlt))
	await Arena.weg(a, lauf)


## Schleudern: rechts packt den Nächsten ringsum und wirft ihn. Der Schluck aus der Hand bleibt dabei drin.
func test_amok_schleudern() -> void:
	var a := await Arena.neu(lauf, 3)
	var f := await _tobe(a)
	# Erst jetzt: Zu Beginn des Amoklaufs lässt er alles fallen
	Spiel.hand = Sache.neu("dose")
	var g := a.gegner(Vector3(1.6, 0, 1.2), 400.0)
	var fern := a.gegner(Vector3(0, 0, 6), 400.0)
	await lauf.physics_frame
	var pegel := Spiel.koerper.pegel
	await Arena.tippe(lauf, "konsumieren")
	lauf.pruefe(f.angriffe.gepackter == g, "Er hat den Nächsten am Kragen")
	await Arena.warte(lauf, 1.9)
	lauf.pruefe(f.angriffe.gepackter == null and g.global_position.distance_to(f.global_position) > 5.0 and g.leben < 400.0, "Er fliegt %.1f m weit" % g.global_position.distance_to(f.global_position))
	lauf.pruefe(fern.leben == 400.0 and not fern.liegt and not fern.fliegt, "Der andere bleibt stehen")
	# Zum Packen lässt er die Dose fallen. Getrunken hieße: Der Pegel steigt oder es kommt noch etwas nach
	lauf.pruefe((f.konsum == null or not f.konsum.laeuft) and Spiel.koerper.pegel <= pegel and Spiel.koerper._kommt <= 0.0, "Getrunken hat er nicht: Pegel %.2f, vorher %.2f, unterwegs %.2f" % [Spiel.koerper.pegel, pegel, Spiel.koerper._kommt])
	await Arena.weg(a, lauf)


## Stampfen: Er springt, die Druckwelle wirft ringsum alle um. Weiter weg passiert nichts.
func test_amok_stampfen() -> void:
	var a := await Arena.neu(lauf, 3)
	var f := await _tobe(a)
	var nah := []
	for i in 6:
		nah.append(a.gegner(Vector3(sin(i * TAU / 6), 0, cos(i * TAU / 6)) * 3.2, 400.0))
	var fern := a.gegner(Vector3(0, 0, 7), 400.0)
	await lauf.physics_frame
	await Arena.tippe(lauf, "treten")
	var hoch := 0.0
	for i in 60:
		await lauf.physics_frame
		hoch = maxf(hoch, f.global_position.y)
	lauf.pruefe(hoch > 0.5 and hoch < 1.5 and f.is_on_floor(), "Er springt %.2f m hoch und steht wieder" % hoch)
	lauf.pruefe(nah.all(func(g: Gegner) -> bool: return g.leben < 400.0), "Alle ringsum hat es umgeworfen: %s" % [nah.map(func(g: Gegner) -> Array: return [g.leben, snappedf(g.abstand(f), 0.1)])])
	lauf.pruefe(fern.leben == 400.0, "Weiter weg nicht")
	await Arena.weg(a, lauf)


## Brüllen: Wer nah steht, fällt, die anderen rennen
func test_amok_bruellen() -> void:
	var a := await Arena.neu(lauf, 3)
	var f := await _tobe(a)
	var gaeste := []
	for ort: Vector3 in [Vector3(0, 0, -2), Vector3(0, 0, -6), Vector3(5, 0, 2)]:
		var g := Gast.neu("meckerer")
		g.position = ort
		Spiel.zone.add_child(g)
		gaeste.append(g)
	await Arena.warte(lauf, 0.1)
	await Arena.tippe(lauf, "beleidigen")
	await Arena.warte(lauf, 0.6)
	lauf.pruefe(gaeste[0].betaeubt_zeit > 1.0, "Der Nächste fällt um")
	lauf.pruefe(gaeste.slice(1).all(func(g: Gast) -> bool: return g.tut == Gast.Tut.FLIEHT), "Die anderen rennen: %s" % [gaeste.map(func(g: Gast) -> int: return g.tut)])
	lauf.pruefe(f.raserei_zeit > 0.0 and f.unfug._beleidigen_pause <= 0.0, "Beleidigt hat er niemanden")
	await Arena.weg(a, lauf)


## Jeder Treffer gibt 0,5 s dazu, nach 18 s ist trotzdem Schluss. Bosse nehmen die Hälfte.
func test_amok_dauer() -> void:
	var a := await Arena.neu(lauf, 3)
	var f := await _tobe(a)
	Spiel.frisch.clear()
	var g := a.gegner(Vector3(0, 0, -1.4), 99999.0)
	await lauf.physics_frame
	var vorher := f.raserei_zeit
	lauf.pruefe(f.amoklauf._treffe(g, "schlag"), "Trifft")
	lauf.pruefe(is_equal_approx(f.raserei_zeit - vorher, 0.5), "Ein Treffer gibt %.2f s" % (f.raserei_zeit - vorher))
	var zeit := f.amoklauf.laeuft_seit
	while f.raserei_zeit > 0.0 and zeit < 30.0:
		if roundi(zeit * 60.0) % 20 == 0:
			f.amoklauf._treffe(g, "schlag")
		await lauf.physics_frame
		zeit += 1.0 / 60.0
	lauf.pruefe(absf(zeit - 18.0) < 0.1, "Mit lauter Treffern ist nach 18 s Schluss: %.2f" % zeit)
	var b := Boss.new()
	b.leben = 9999.0
	b.leben_max = 9999.0
	a.add_child(b)
	var t := f.angriffe.baue_treffer("raserei")
	b.nimm_treffer(t)
	lauf.pruefe(is_equal_approx(9999.0 - b.leben, t.schaden * 0.5), "Ein Boss nimmt die Hälfte")
	var i := TripIngo.neu(false, Vector3(3, 0, 3))
	lauf.pruefe(is_equal_approx(i._schadensfaktor(t), 1.0), "In Udopia zählt er ganz")
	i.free()
	await Arena.weg(a, lauf)


## Danach tun Trinken, Treten und Beleidigen wieder, was sie sollen: nach dem Ende, nach einer Szene und mit eigenen Tasten
func test_amok_tasten_zurueck() -> void:
	for ende: String in ["schnaufen", "szene", "laden"]:
		var a := await Arena.neu(lauf, 3)
		Einstellungen.setze_taste("treten", KEY_J)
		var f := await _tobe(a)
		var namen := []
		f.angriffe.zugeschlagen.connect(func(n: String) -> void: namen.append(n))
		var vorher := InputMap.action_get_events("treten")[0].physical_keycode as int
		await _drueck(KEY_J)
		lauf.pruefe(f.amoklauf.zuletzt == "stampfen" and namen.is_empty(), "%s: Die eigene Taste stampft" % ende)
		await Arena.warte(lauf, 1.0)
		match ende:
			"schnaufen":
				f.raserei_zeit = 0.05
				await Arena.warte(lauf, 1.3)
			"szene":
				var s := Zwischenszene.new()
				s.starte(Spiel.zone)
				await lauf.process_frame
				s.ende()
				await Arena.warte(lauf, 0.2)
			"laden":
				await Arena.weg(a, lauf)
				a = await Arena.neu(lauf, 3)
				f = Spiel.fistus
				namen.clear()
				f.angriffe.zugeschlagen.connect(func(n: String) -> void: namen.append(n))
				await Arena.warte(lauf, 0.2)
		lauf.pruefe(f.raserei_zeit <= 0.0 and f.ist_frei(), "%s: vorbei und frei" % ende)
		lauf.pruefe(InputMap.action_get_events("treten")[0].physical_keycode == vorher, "%s: Belegung unverändert" % ende)
		await _drueck(KEY_J)
		lauf.pruefe(namen == ["tritt"], "%s: Er tritt wieder: %s" % [ende, namen])
		await Arena.warte(lauf, 1.0)
		Spiel.hand = Sache.neu("dose")
		await Arena.tippe(lauf, "konsumieren")
		lauf.pruefe(f.handlung.get("name", "") == "konsumieren", "%s: Er trinkt wieder: %s" % [ende, f.handlung.get("name", "")])
		await Arena.warte(lauf, 4.0)
		await Arena.tippe(lauf, "beleidigen")
		lauf.pruefe(f.handlung.get("name", "") == "beleidigen", "%s: Er beleidigt wieder: %s" % [ende, f.handlung.get("name", "")])
		Einstellungen.standard_tasten()
		await Arena.weg(a, lauf)


func _drueck(code: Key) -> void:
	for unten: bool in [true, false]:
		var e := InputEventKey.new()
		e.physical_keycode = code
		e.keycode = code
		e.pressed = unten
		Input.parse_input_event(e)
		Input.flush_buffered_events()
		await lauf.physics_frame
		await lauf.physics_frame


## L-KAMPF-12: Der neue Angriff kommt in der nächsten ruhigen Sekunde und hält das Spiel an, der erste Treffer zählt doppelt
func test_neuer_angriff() -> void:
	var a := await Arena.neu(lauf)
	Spiel.koerper.steht_still = true
	Spiel._gesehen.clear()
	for art: String in ["klauen", "ko", "reste"]:
		Ereignisse.schandtat.emit(art, Vector3.ZERO, null)
	await Arena.warte(lauf, 0.5)
	lauf.pruefe(Spiel.szene == null, "Er wartet eine ruhige Sekunde ab")
	for i in 60:
		if Spiel.szene:
			break
		await lauf.physics_frame
	lauf.pruefe(Spiel.szene is Idee and lauf.paused, "Die Zeit steht")
	var texte: Array = Spiel.szene.flaeche.find_children("*", "Label", true, false).map(func(l: Tastentext) -> String: return l.lesbar()) if Spiel.szene else []
	lauf.pruefe("SKILL FREIGESCHALTET" in texte and "ABSTECHEN" in texte and Einstellungen.taste_text("schlagen") in texte, "Name und Taste stehen da: %s" % [texte])
	var zeit := 0.0
	while Spiel.szene and zeit < 8.0:
		await lauf.process_frame
		zeit += 1.0 / 60.0
	lauf.pruefe(absf(zeit - 5.0) < 0.1 and not lauf.paused, "Nach 5 s geht es weiter: %.2f" % zeit)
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
	var zonen := {"kopfnuss": 2, "packen": 3, "raserei": 3}
	for name_: String in zonen:
		var a := await Arena.neu(lauf, zonen[name_])
		Spiel.koerper.steht_still = true
		Spiel._gesehen.clear()
		_lerne(Freischaltung.REIHE.slice(0, Freischaltung.REIHE.find(name_)))
		Spiel.koerper.erhoehe_wahnsinn(90.0)
		Spiel._seit_gelernt = 999.0
		await Arena.warte(lauf, 1.2)
		lauf.pruefe(Spiel.szene is Idee and Spiel.szene.angriff == name_ and lauf.paused, "%s: Die Zeit steht" % name_)
		var texte: Array = Spiel.szene.flaeche.find_children("*", "Label", true, false).map(func(l: Tastentext) -> String: return l.lesbar()) if Spiel.szene else []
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


## L-KAMPF-12: Nie im Kampf, nie dicht hintereinander, gleich beim ersten Mal zu überspringen, danach 1 s Schutz
func test_freischaltung_wartet() -> void:
	var a := await Arena.neu(lauf, 3)
	Spiel.koerper.steht_still = true
	Spiel._gesehen.clear()
	Spiel._seit_gelernt = 999.0
	var gelernt := []
	var merke := func(n: String) -> void: gelernt.append(n)
	Ereignisse.angriff_gelernt.connect(merke)
	_lerne(["flasche", "kopfnuss"])
	var g := a.gegner(Vector3(0, 0, -5), 900.0)
	await lauf.physics_frame
	g.werde_wuetend()
	Spiel.koerper.erhoehe_wahnsinn(90.0)
	Spiel._prueft_angriffe = true
	for i in 60 * 8:
		Spiel.koerper.leben = 100.0
		await lauf.physics_frame
	lauf.pruefe(gelernt.is_empty() and Spiel.szene == null, "Mitten im Kampf kommt nichts")
	g.queue_free()
	Spiel.kampf.ruhe = 999.0
	await Arena.warte(lauf, 1.3)
	lauf.pruefe(gelernt == ["packen"] and Spiel.szene is Idee, "Danach in der ruhigen Sekunde: %s" % [gelernt])
	var hinweise: Array = Spiel.szene.flaeche.find_children("*", "Label", true, false).filter(func(l: Tastentext) -> bool: return l.roh == Texte.text("szene.ueberspringen")) if Spiel.szene else []
	lauf.pruefe(hinweise.size() == 1 and hinweise[0].hat_kappen(), "Die Kappe zum Überspringen ist beim ersten Mal da")
	Input.action_press("ausweichen")
	var zeit := 0.0
	while Spiel.szene and zeit < 3.0:
		await lauf.process_frame
		zeit += 1.0 / 60.0
	Input.action_release("ausweichen")
	lauf.pruefe(zeit > 0.5 and zeit < 0.75, "Gehalten ist sie nach 0,6 s vorbei: %.2f" % zeit)
	var f := Spiel.fistus
	await lauf.physics_frame
	lauf.pruefe(f.schutz_zeit > 0.9 and f.schutz_zeit <= 1.0, "1 s Schutz: %.2f" % f.schutz_zeit)
	await Arena.warte(lauf, 0.1)
	lauf.pruefe(Spiel.kann("packen") and f.ist_frei(), "Die Taste wirkt sofort")
	await Arena.warte(lauf, 56.0)
	lauf.pruefe(gelernt == ["packen"], "Der Amoklauf hält 60 s Abstand: %s" % [gelernt])
	await Arena.warte(lauf, 5.0)
	lauf.pruefe(gelernt == ["packen", "raserei"], "Dann kommt er: %s" % [gelernt])
	await Zonenlauf.szene_vorbei(lauf)
	Spiel._prueft_angriffe = true
	Spiel._seit_gelernt = 999.0
	await Arena.warte(lauf, 3.0)
	lauf.pruefe(gelernt.size() == 2, "Jeder genau einmal")
	Ereignisse.angriff_gelernt.disconnect(merke)
	await Arena.weg(a, lauf)
