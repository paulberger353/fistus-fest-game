extends RefCounted
## Greta, Vivi, Kopfstand-Gast, Bärtiger, Leopold im Club und die Wunschliste der Krawatte

var lauf: SceneTree


func _club(vorher := Callable()) -> Zone:
	var z := await Zonenlauf.neu(lauf, 2, vorher)
	Spiel.koerper.leben = 100.0
	# Niemand stört: keine Gäste, keine Wachen
	z.sollzahl = 0
	for k: Kaempfer in lauf.get_nodes_in_group("figuren"):
		if k is Gast and k.kennung.is_empty() or k is Security:
			k.queue_free()
	z.set_meta("raufbolde", [])
	z._wache_neu = 9999.0
	await Arena.warte(lauf, 0.05)
	return z


func _schlag(wen: Kaempfer, schaden := 5.0) -> void:
	wen.nimm_treffer(Treffer.neu(Spiel.fistus, "faust", schaden).ziele(wen))


func _stelle(ort: Vector3, zu: Vector3) -> void:
	Spiel.fistus.global_position = ort + Vector3.UP * 0.02
	Spiel.fistus.schaue_an(zu)
	Spiel.fistus.velocity = Vector3.ZERO


## Schritte, bis die Bedingung gilt, höchstens so viele Sekunden
func _bis(ja: Callable, sekunden: float) -> float:
	var n := 0
	while n < sekunden * 60.0:
		if ja.call():
			return n / 60.0
		await lauf.physics_frame
		n += 1
	return INF


## L-CLUB-01, L-CLUB-13: Greta klebt, brüllt Parolen, wehrt sich mit Ohrfeige und Megafon
func test_greta() -> void:
	var z := await _club()
	var g: Greta = z.runa
	var f := Spiel.fistus
	var steht := g.global_position
	lauf.pruefe(g.leben_max == 110.0 and g.redet == "runa.parole" and g.redet_von == 10.0 and g.redet_bis == 16.0, "110 Leben, alle 10 bis 16 s eine Parole")
	var hand: float = g._arm.hand.Left.distance_to(z.GRETA_HAND)
	lauf.pruefe(hand < 0.12, "Die linke Hand klebt auf der Theke: %.2f m daneben" % hand)
	lauf.pruefe(g.hinweis(f).is_empty() and g.nicht_packbar, "Nichts zu holen, nicht zu packen")
	# Provozieren wie bei Bio-Bernd
	for art: String in ["beleidigt", "angepinkelt"]:
		g.beruhige_dich()
		g.call(art)
		lauf.pruefe(g.wuetend, "%s: Greta wird wütend" % art)
	g.beruhige_dich()
	g.beklaut("")
	lauf.pruefe(g.wuetend, "beklaut: Greta wird wütend")
	# Ohrfeige: 7 Schaden, trifft auch den Gast daneben
	_stelle(g.global_position + Vector3(1.3, 0, 0), g.mitte())
	var daneben := Gast.neu("meckerer")
	z.stelle_gast({"ort": g.global_position + Vector3(0.6, 0, 1.2), "blick": Vector3.ZERO}, daneben)
	daneben.steht_fest = true
	g._schall = 99.0
	g.pause = 0.0
	var leben := Spiel.koerper.leben
	var beginn := await _bis(func() -> bool: return g.angriff == "runa_ohrfeige", 3.0)
	var bis := await _bis(func() -> bool: return Spiel.koerper.leben < leben, 1.0)
	lauf.pruefe(beginn < 3.0 and absf(bis - 0.45) < 0.08, "Ohrfeige nach 0,45 s Ansage: %.2f" % bis)
	lauf.pruefe(absf(leben - Spiel.koerper.leben - 7.0) < 0.6 * 7.0, "Ohrfeige kostet etwa 7 Leben: %.1f" % (leben - Spiel.koerper.leben))
	lauf.pruefe(daneben.leben < daneben.leben_max, "Sie trifft jeden in Reichweite")
	daneben.queue_free()
	# Megafon: 0,8 s Luft holen, wirft vier Meter zurück
	Spiel.koerper.leben = 100.0
	_stelle(g.global_position + Vector3(3.0, 0, 0.3), g.mitte())
	g.pause = 0.0
	g._schall = 0.0
	await _bis(func() -> bool: return g.angriff == "runa_megafon", 3.0)
	lauf.pruefe(g.angriff == "runa_megafon" and absf(g.ansage_rest - 0.8) < 0.05, "0,8 s Luft holen")
	var vorher := f.global_position
	await _bis(func() -> bool: return Spiel.koerper.leben < 100.0, 1.2)
	lauf.pruefe(Spiel.koerper.leben < 100.0, "Der Schall trifft auf 3 m")
	await Arena.warte(lauf, 1.2)
	var weit := vorher.distance_to(f.global_position)
	lauf.pruefe(weit > 3.0 and weit < 5.0, "Er wirft vier Meter zurück: %.1f" % weit)
	# Hinter ihr und außer Reichweite trifft er nicht
	lauf.pruefe(Werte.zahl("figuren", "runa_megafon.reichweite") == 5.0 and Werte.zahl("figuren", "runa_megafon.winkel") == 60.0, "5 m, 60 Grad")
	# Treffer beim Luftholen: Es pfeift, sie ist 3 s betäubt
	_stelle(g.global_position + Vector3(1.4, 0, 0.3), g.mitte())
	g.betaeubt_zeit = 0.0
	g.pause = 0.0
	g._schall = 0.0
	await _bis(func() -> bool: return g.angriff == "runa_megafon", 3.0)
	_schlag(g)
	lauf.pruefe(g.angriff.is_empty() and g.betaeubt_zeit > 2.8, "Ein Treffer beim Luftholen betäubt sie 3 s: %.1f" % g.betaeubt_zeit)
	# Sie kommt nie vom Fleck, auch nicht durch schwere Treffer, Schubser und Pfützen
	var schwer := Treffer.neu(f, "raserei", 10.0).ziele(g)
	schwer.rueckstoss = 5.0
	g.nimm_treffer(schwer)
	g.schleudere(Vector3.RIGHT, 5.0)
	g.rutsche_aus()
	g.flieh()
	await Arena.warte(lauf, 1.5)
	lauf.pruefe(g.global_position.distance_to(steht) < 0.1, "Sie bleibt kleben: %.2f m" % g.global_position.distance_to(steht))
	# K. o.: Sie hängt an der Hand, daneben steht das Einmachglas
	_schlag(g, 500.0)
	await Arena.warte(lauf, 1.5)
	lauf.pruefe(g.liegt and not g.fliegt and g.global_position.distance_to(steht) < 0.4, "K. o. hängt sie an der Theke")
	hand = g._arm.hand.Left.distance_to(z.GRETA_HAND)
	lauf.pruefe(hand < 0.25, "Die Hand klebt weiter: %.2f m daneben" % hand)
	lauf.pruefe(lauf.get_nodes_in_group("lose_sachen").any(func(l: LoseSache) -> bool: return l.sache.art == "einmachglas"), "Das Einmachglas steht daneben")
	g.liege_zeit = 0.0
	await Arena.warte(lauf, 2.0)
	lauf.pruefe(g.liegt, "Sie bleibt bis zum Zonenende dort")
	await Zonenlauf.weg(z, lauf)


## L-GAST-04, L-CLUB-05: Vivi filmt, zählt, blendet und verliert ihr Handy
func test_vivi() -> void:
	var z := await _club()
	var v: Vivi = z.vivi
	var f := Spiel.fistus
	_stelle(Vector3(1.5, 0, 6.5), Vector3(0, 1.5, 0))
	lauf.pruefe(int(v.handy.zuschauer) == 312, "Sie beginnt mit 312 Zuschauern")
	Ereignisse.schandtat.emit("beleidigen", v.global_position + Vector3(-3, 0, 0), null)
	lauf.pruefe(int(v.handy.zuschauer) == int(312 * 1.15), "Eine Schandtat im Bild bringt 15 %%: %d" % int(v.handy.zuschauer))
	Ereignisse.schandtat.emit("beleidigen", v.global_position + Vector3(-20, 0, 0), null)
	lauf.pruefe(int(v.handy.zuschauer) == int(312 * 1.15), "Außer Sicht zählt nichts")
	# Ringlicht: nur nah und nur, wenn er hinschaut
	_stelle(v.global_position * Vector3(1, 0, 1) + Vector3(-3.5, 0, 0), v.kopf())
	v._blendet_in = 0.0
	var hell := 0.0
	var lang := 0
	for i in 90:
		await lauf.process_frame
		hell = maxf(hell, v.weiss())
		lang += 1 if v.weiss() > 0.05 else 0
	lauf.pruefe(absf(hell - 0.6) < 0.02 and absf(lang / 60.0 - 0.8) < 0.15, "Das Bild wird 0,8 s zu 60 %% weiß: %.2f, %.2f s" % [hell, lang / 60.0])
	lauf.pruefe(v._blendet_in > 4.0, "Erst nach 6 s wieder: %.1f" % v._blendet_in)
	Spiel.fistus.schaue_an(f.global_position + Vector3(-5, 1.5, 0))
	lauf.pruefe(not v.blendet_gerade(), "Schaut er weg, blendet es nicht")
	_stelle(Vector3(1.0, 0, -2.2), v.kopf())
	lauf.pruefe(not v.blendet_gerade(), "Ab 6 m blendet es nicht")
	# E schlägt es weg
	_stelle(v.global_position * Vector3(1, 0, 1) + Vector3(-1.4, 0, 0), v.kopf())
	var taten := []
	Ereignisse.schandtat.connect(func(a: String, _o: Vector3, _w: Node) -> void: taten.append(a))
	var zahl := v.handy.zuschauer
	lauf.pruefe(not v.hinweis(f).is_empty(), "E bietet das Wegschlagen an")
	v.benutze(f)
	await Arena.warte(lauf, 1.0)
	lauf.pruefe(not v.handy.gehalten and "handy" in taten, "E schlägt ihr das Handy weg")
	lauf.pruefe(v.handy.zuschauer >= zahl * 2.0, "Das verdoppelt die Zuschauer")
	await Arena.warte(lauf, 2.0)
	lauf.pruefe(v.handy.liegt_schon() and v.handy.global_position.y < 0.6 and is_instance_valid(v.handy), "Es liegt am Boden: %.2f" % v.handy.global_position.y)
	zahl = v.handy.zuschauer
	await Arena.warte(lauf, 2.0)
	lauf.pruefe(absf(v.handy.zuschauer / zahl - exp(0.06)) < 0.02, "Danach 3 %% je Sekunde: %.3f" % (v.handy.zuschauer / zahl))
	v.handy.zuschauer = 99000.0
	await Arena.warte(lauf, 1.0)
	lauf.pruefe(v.handy.zuschauer == 99999.0, "Bei 99.999 ist Schluss")
	lauf.pruefe(v.hinweis(f).is_empty() and not v.blendet_gerade(), "Ohne Handy kein Licht und nichts wegzuschlagen")
	# Messer: nur K. o., und sie redet weiter
	var t := Treffer.neu(f, "messer", 999.0).ziele(v)
	t.toetet = true
	v.nimm_treffer(t)
	lauf.pruefe(v.liegt and not v.tot, "Sie geht nur K. o.")
	var saetze := []
	Ereignisse.sprechblase.connect(func(wer: Node, s: String, _d: float) -> void:
		if wer == v:
			saetze.append(s))
	await Arena.warte(lauf, 1.5)
	v._redepause = 0.0
	await Arena.warte(lauf, 0.2)
	lauf.pruefe(not saetze.is_empty(), "Auch am Boden kommentiert sie weiter")
	await Zonenlauf.weg(z, lauf)
	# Ein Treffer reicht auch
	z = await _club()
	_schlag(z.vivi, 1.0)
	lauf.pruefe(not z.vivi.handy.gehalten and not z.vivi.liegt, "Ein Treffer schlägt es ihr auch weg")
	await Zonenlauf.weg(z, lauf)


## L-CLUB-15: Handstand auf dem Tisch am Bierfass, drei Freunde feuern ihn an
func test_kopfstand() -> void:
	var z := await _club()
	var k: Kopfsteher = z.kopfsteher
	await Arena.warte(lauf, 1.0)
	var kopf_hoch := (k.figur.skelett.global_transform * k.figur.skelett.get_bone_global_pose(k.figur.skelett.find_bone("Head"))).origin.y
	var fuss_hoch := (k.figur.skelett.global_transform * k.figur.skelett.get_bone_global_pose(k.figur.skelett.find_bone("LeftFoot"))).origin.y
	lauf.pruefe(kopf_hoch > ClubRaum.TISCHHOCH + 0.1 and kopf_hoch < 1.4 and fuss_hoch > 2.2, "Er steht auf dem Tisch kopf: Kopf %.2f, Fuß %.2f" % [kopf_hoch, fuss_hoch])
	for s: String in ["Left", "Right"]:
		var hand: Vector3 = k._arm.hand[s]
		lauf.pruefe(hand.y - ClubRaum.TISCHHOCH > 0.0 and hand.y - ClubRaum.TISCHHOCH < 0.18 and Kaempfer.weit(hand, ClubRaum.FASSTISCH) < 0.45, "%s stützt sich auf die Platte, das Handgelenk %.2f darüber" % [s, hand.y - ClubRaum.TISCHHOCH])
	lauf.pruefe(k._schlauch.visible and k.freunde.size() == 3 and k.freunde.all(func(g: Fassfreund) -> bool: return Kaempfer.weit(g.global_position, ClubRaum.FASSTISCH) < 2.2), "Schlauch im Mund, drei Freunde stehen drumherum")
	lauf.pruefe(k.leben_max == 30.0 and k.modell == "gast_05", "30 Leben, Modell gast_05")
	# Vorbeigehen stört ihn nicht, Rennen wirft ihn um
	Spiel.fistus.global_position = k.global_position + Vector3(0.7, 0.02, 0)
	Spiel.fistus.velocity = Vector3(1.4, 0, 0)
	k._verhalten(0.016)
	lauf.pruefe(k.steht_kopf, "Vorbeigehen stört ihn nicht")
	Spiel.fistus.velocity = Vector3(5, 0, 0)
	k._verhalten(0.016)
	lauf.pruefe(not k.steht_kopf and not k.liegt, "Ein Rempler beim Rennen wirft ihn um")
	lauf.pruefe(k.freunde.all(func(g: Fassfreund) -> bool: return g._lacht > 0.0), "Die Freunde lachen ihn aus")
	# Wer seinen Platz verloren hat, kommt ohne ihn zurecht
	var ohne: Fassfreund = k.freunde[0]
	var sein_platz: Dictionary = ohne.platz
	ohne.platz = {}
	ohne._verhalten(0.1)
	ohne.platz = sein_platz
	await Arena.warte(lauf, 1.0)
	lauf.pruefe(k.figur.liegt and absf(k.figur.position.y) < 0.05 and Kaempfer.weit(k.global_position, k.fallort) < 0.1, "Er liegt vor dem Tisch am Boden: %s" % k.global_position.snappedf(0.01))
	Spiel.fistus.global_position = Vector3(3, 0.02, 6)
	var dauer := await _bis(func() -> bool: return k.steht_kopf, 25.0)
	lauf.pruefe(absf(dauer - 19.0) < 0.6, "20 s nach dem Sturz steht er wieder kopf: %.1f" % dauer)
	_schlag(k, 1.0)
	lauf.pruefe(not k.steht_kopf, "Jeder Treffer wirft ihn um")
	k._unten_rest = 0.0
	await Arena.warte(lauf, 0.1)
	_schlag(k, 100.0)
	lauf.pruefe(k.liegt, "Nach 30 Leben ist er K. o.")
	dauer = await _bis(func() -> bool: return not k.liegt and k.steht_kopf, 30.0)
	lauf.pruefe(dauer < 24.0 and is_instance_valid(k), "Auch danach steht er wieder kopf: %.1f" % dauer)
	await Zonenlauf.weg(z, lauf)


## L-GAST-09: Der Bärtige wacht nie auf, wird nur schwarz und lässt sich einmal beklauen
func test_baertiger() -> void:
	var z := await _club()
	var b: Baertiger = z.baertiger
	var f := Spiel.fistus
	var platz := b.global_position
	_schlag(b, 500.0)
	b.beleidigt()
	b.angepinkelt()
	b.erschrickt_vor_feuer(b.global_position)
	await Arena.warte(lauf, 0.3)
	lauf.pruefe(not b.liegt and not b.wuetend and b.tut == Gast.Tut.ALLTAG, "Nichts weckt ihn")
	lauf.pruefe(b.global_position.distance_to(platz) < 0.05, "Er bleibt auf dem Sofa liegen: %.2f m" % b.global_position.distance_to(platz))
	_stelle(b.global_position + Vector3(-1.2, 0, 0), b.griffpunkt())
	var taten := []
	Ereignisse.schandtat.connect(func(a: String, _o: Vector3, _w: Node) -> void: taten.append(a))
	lauf.pruefe(b.hinweis(f) == Texte.text("wort.durchsuchen"), "Er lässt sich durchsuchen")
	b.benutze(f)
	await Arena.warte(lauf, 3.0)
	lauf.pruefe(Spiel.hand != null and Spiel.hand.art == "joint" and "klauen_heimlich" in taten, "Er hat einen Joint, und keiner merkt es")
	lauf.pruefe(b.hinweis(f).is_empty(), "Aber nur einmal")
	Spiel.koerper.drang = 90.0
	Input.action_press("pinkeln")
	await Arena.warte(lauf, 2.5)
	Input.action_release("pinkeln")
	lauf.pruefe(taten.count("anpinkeln") == 1, "Anpinkeln zählt genau einmal: %d" % taten.count("anpinkeln"))
	Spiel.stand.zerstoert.append(Brennbar.RUSS + "sofa")
	await Arena.warte(lauf, 0.1)
	lauf.pruefe(b.verrusst and not b.liegt, "Nach dem Brand ist er schwarz und schläft weiter")
	# Die Knie hängen über der Kante, die Füße davor. Nichts davon steckt im Polster.
	for i in 20:
		b.figur.im_blick = 1.0
		await lauf.process_frame
	b.figur.offene_zeit = 0.3
	b.figur.rechne_skelett()
	_beine_vor_der_kante(b.figur, "Der Bärtige")
	await Zonenlauf.weg(z, lauf)


## Das Sofa schaut nach Westen, seine Vorderkante liegt 0,42 m vor der Mitte
func _beine_vor_der_kante(f: Figur, wer: String) -> void:
	var kante: float = Aufwachort.lage("sofa").x - 0.42
	for seite: String in ["Left", "Right"]:
		for teil: String in ["LowerLeg", "Foot"]:
			var o := _knochen(f, seite + teil)
			lauf.pruefe(o.x < kante - 0.04, "%s: %s%s liegt %.2f m vor der Kante" % [wer, seite, teil, kante - o.x])
	var huefte := _knochen(f, "Hips")
	lauf.pruefe(huefte.x > kante + 0.05 and huefte.y > 0.55 and huefte.y < 0.85, "%s: Er sitzt noch auf dem Polster: %s" % [wer, huefte.snappedf(0.01)])


func _knochen(f: Figur, name_: String) -> Vector3:
	return f.skelett.global_transform * f.skelett.get_bone_global_pose(f.skelett.find_bone(name_)).origin


## L-BLACK-02: Er hängt wirklich an der Discokugel und sitzt im Arm des Bärtigen, nicht daneben
func test_aufwachorte() -> void:
	var z := await _club()
	for ort: String in Aufwachort.ORTE[2]:
		var a := Aufwachort.neu(ort, z)
		z.add_child(a)
		a.stelle_auf()
		# Die Arme biegt erst ein Zusatz am Skelett zurecht, sichtbar nur in diesem Augenblick
		var wer: Figur = a._puppe if ort == "discokugel" else a._baeriger
		var haende := {}
		for n: Node in wer.skelett.get_children():
			if n is SkeletonModifier3D:
				n.modification_processed.connect(func() -> void:
					for s: String in ["LeftHand", "RightHand"]:
						haende[s] = _knochen(wer, s))
		await Arena.warte(lauf, 1.2)
		var kopf := _knochen(a._puppe, "Head")
		if ort == "discokugel":
			var m := Aufwachort.lage(ort)
			lauf.pruefe(m.distance_to(z.raum.kugel.global_position) < 0.1, "Die Kugel hängt da, wo er hängt")
			lauf.pruefe(kopf.distance_to(m) < Aufwachort.KUGEL + 0.6 and _knochen(a._puppe, "Hips").distance_to(m) < Aufwachort.KUGEL + 0.6, "Er hängt am Bauch an der Kugel: %.2f m" % kopf.distance_to(m))
			for s: String in ["LeftHand", "RightHand"]:
				var h := (haende[s] as Vector3).distance_to(m) if haende.has(s) else INF
				lauf.pruefe(h > Aufwachort.KUGEL * 0.85 and h < Aufwachort.KUGEL + 0.2, "%s liegt auf der Kugel: %.2f m" % [s, h])
			lauf.pruefe(kopf.y > 3.5, "Weit über dem Boden")
		else:
			var b: Figur = a._baeriger
			lauf.pruefe(kopf.distance_to(_knochen(b, "Head")) < 0.85, "Kopf an Kopf: %.2f m" % kopf.distance_to(_knochen(b, "Head")))
			var schulter := _knochen(a._puppe, "Neck")
			var hand := minf(schulter.distance_to(haende.get("LeftHand", Vector3.ZERO)), schulter.distance_to(haende.get("RightHand", Vector3.ZERO)))
			lauf.pruefe(hand < 0.4, "Der Arm liegt um seine Schulter: %.2f m" % hand)
			_beine_vor_der_kante(a._puppe, "Fistus")
			_beine_vor_der_kante(b, "Der Bärtige")
		a.raeume_auf()
		a.queue_free()
		await Arena.warte(lauf, 0.1)
	await Zonenlauf.weg(z, lauf)


## L-GAST-03: Leopold hat sein eigenes Gesicht, lässt beim ersten Treffer alles fallen und rennt in den Hof
func test_leopold() -> void:
	var z := await _club()
	var k: Konstantin = z.konstantin
	lauf.pruefe(k.modell == "leopold" and k.sache.art == "gin", "Eigenes Modell, Gin in der Hand")
	_stelle(k.global_position + Vector3(-1.2, 0, 0), k.mitte())
	_schlag(k, 2.0)
	lauf.pruefe(k.sache == null and lauf.get_nodes_in_group("lose_sachen").filter(func(l: LoseSache) -> bool: return l.sache.art in ["gin", "tuetchen"]).size() == 2, "Gin und Tütchen fallen")
	var dauer := await _bis(func() -> bool: return ClubAnbauten.HOF.has_point(Vector2(k.global_position.x, k.global_position.z)), 25.0)
	lauf.pruefe(dauer < 25.0, "Er rennt in den Raucherhof: %.1f s" % dauer)
	var saetze := []
	Ereignisse.sprechblase.connect(func(wer: Node, s: String, _d: float) -> void:
		if wer == k:
			saetze.append(s))
	k._taumelschutz = 0.0
	_schlag(k, 2.0)
	lauf.pruefe(Texte.text("konstantin.anwalt") in saetze, "Bei jedem Treffer droht er mit dem Anwalt")
	await Zonenlauf.weg(z, lauf)


# --- Wunschliste ----------------------------------------------------------

func _warte_wunsch(w: Wunschliste, nr: int, laengstens := 20.0) -> bool:
	return await _bis(func() -> bool: return w.aktiv == nr, laengstens) < INF


## L-CLUB-05: Reihenfolge, Lohn, Vorgemerktes, Wechsel, Unmögliches
func test_wunschliste() -> void:
	var z := await _club()
	var w: Wunschliste = z.wunschliste
	await Arena.warte(lauf, 8.0)
	lauf.pruefe(w.aktiv == 0, "In den ersten zehn Sekunden wünscht sie nichts")
	lauf.pruefe(await _warte_wunsch(w, 1, 4.0) and w.text() == Texte.text("wunsch.1"), "Nach 10 s kommt Wunsch 1")
	await Arena.warte(lauf, 0.05)
	lauf.pruefe(w._wort.visible and w.text() in w._wort.text, "Er steht im Bild")
	var punkte := Spiel.stand.punkte
	var irre: float = Spiel.stand.dauerhaft.wahnsinn
	# Fünfmal derselbe Gast zählt nur einmal
	var leute: Array[Gast] = []
	for i in 5:
		var g := Gast.neu("meckerer")
		z.stelle_gast({"ort": Vector3(-3 + i, 0, 6), "blick": Vector3.ZERO}, g)
		leute.append(g)
	for i in 5:
		Ereignisse.schandtat.emit("lied", leute[0].global_position, leute[0])
	lauf.pruefe(not w.ist_erfuellt(1), "Fünfmal derselbe Gast reicht nicht")
	punkte = Spiel.stand.punkte
	irre = Spiel.stand.dauerhaft.wahnsinn
	for g in leute.slice(1):
		Ereignisse.schandtat.emit("lied", g.global_position, g)
	lauf.pruefe(w.ist_erfuellt(1) and w.aktiv == 0, "Fünf verschiedene erfüllen Wunsch 1")
	lauf.pruefe(Spiel.stand.punkte - punkte >= 500, "Das bringt 500 Punkte: %d" % (Spiel.stand.punkte - punkte))
	lauf.pruefe(Spiel.stand.dauerhaft.wahnsinn - irre >= 5.0, "und fünf Wahnsinn: %.1f" % (Spiel.stand.dauerhaft.wahnsinn - irre))
	# Vorher Erledigtes zählt sofort, sobald es dran ist
	Ereignisse.schandtat.emit("ausziehen", Vector3.ZERO, null)
	lauf.pruefe(not w.ist_erfuellt(8), "Wunsch 8 ist noch nicht dran")
	var zeit := await _bis(func() -> bool: return w.aktiv == 2, 20.0)
	lauf.pruefe(absf(zeit - 15.0) < 0.6, "Der nächste kommt nach 15 s: %.1f" % zeit)
	# Ignoriert: nach 120 s der nächste, der alte ans Ende
	w._seit = 119.5
	lauf.pruefe(await _warte_wunsch(w, 3, 2.0), "Nach 120 s wechselt sie")
	lauf.pruefe(w._reihe[-1] == 2, "Der alte Wunsch kommt ans Ende: %s" % [w._reihe])
	# Unmöglich: Leopold und sein Gin sind weg
	z.konstantin.sache = null
	w.getan(3)
	w._naechster = 0.0
	await Arena.warte(lauf, 0.1)
	lauf.pruefe(w.aktiv == 5 and not 4 in w._reihe, "Unmögliches überspringt sie: %d" % w.aktiv)
	# Laufender Wunsch wird unmöglich
	w._reihe = [9, 8, 10] as Array[int]
	w._setze(9)
	z.vivi.queue_free()
	await Arena.warte(lauf, 0.1)
	lauf.pruefe(w.aktiv == 0 and not 9 in w._reihe, "Ist Vivi weg, ist der Wunsch weg")
	w._naechster = 0.0
	await Arena.warte(lauf, 0.1)
	lauf.pruefe(w.ist_erfuellt(8), "Vorgemerktes zählt sofort, wenn es dran ist")
	# Alles steht im Spielstand
	var kopie := Spielstand.aus_daten(JSON.parse_string(JSON.stringify(Spiel.stand.als_daten())))
	lauf.pruefe(kopie != null and kopie.wuensche.erfuellt.size() == Spiel.stand.wuensche.erfuellt.size(), "Die Wünsche stehen im Spielstand")
	Spiel.stand.wuensche = kopie.wuensche
	lauf.pruefe(w.ist_erfuellt(8) and not w.ist_erfuellt(9), "und zählen nach dem Laden weiter")
	await Zonenlauf.weg(z, lauf)


## Jeder Wunsch lässt sich mit der echten Tat erfüllen.
func test_wuensche_einzeln() -> void:
	var z := await _club()
	var w: Wunschliste = z.wunschliste
	var f := Spiel.fistus
	w._reihe = [] as Array[int]
	w._naechster = INF
	Ereignisse.schandtat.emit("bierpong", Vector3.ZERO, null)
	lauf.pruefe(w._hat("vorgemerkt", 2), "2: Bierpong")
	_stelle(Vector3(-12.0, 0, 8.8), Vector3(-14, 0.4, 8.8))
	Spiel.koerper.drang = 90.0
	f.neigung = deg_to_rad(-35)
	Input.action_press("pinkeln")
	await Arena.warte(lauf, 2.5)
	Input.action_release("pinkeln")
	lauf.pruefe(w._hat("vorgemerkt", 3), "3: in die Garderobe, getroffen bei %s" % f.unfug.strahl.ort)
	await Arena.warte(lauf, 1.0)
	Spiel.hand = Sache.neu("gin")
	await Arena.warte(lauf, 0.05)
	lauf.pruefe(w._hat("vorgemerkt", 4), "4: Gin")
	Spiel.stand.zerstoert.append("muelleimer_tanz")
	await Arena.warte(lauf, 0.05)
	lauf.pruefe(w._hat("vorgemerkt", 5), "5: Mülleimer")
	z._an_der_theke()
	lauf.pruefe(not w._hat("vorgemerkt", 6), "6: Bedienen allein reicht nicht")
	_schlag(z.ralle, 1.0)
	lauf.pruefe(w._hat("vorgemerkt", 6), "6: Bedienen und Spitzer hauen")
	Spiel.hand = Sache.neu("rest")
	Spiel.hand.kippe = false
	Ereignisse.schandtat.emit("reste", Vector3.ZERO, null)
	lauf.pruefe(not w._hat("vorgemerkt", 7), "7: Rest ohne Kippe zählt nicht")
	Spiel.hand.kippe = true
	Ereignisse.schandtat.emit("reste", Vector3.ZERO, null)
	lauf.pruefe(w._hat("vorgemerkt", 7), "7: Rest mit Kippe")
	Spiel.hand = null
	Ereignisse.schandtat.emit("ausziehen", Vector3.ZERO, null)
	lauf.pruefe(w._hat("vorgemerkt", 8), "8: Hose")
	z.vivi.verliere_handy(Vector3.RIGHT)
	lauf.pruefe(w._hat("vorgemerkt", 9), "9: Handy")
	var sofa: Brennbar = null
	for b: Brennbar in lauf.get_nodes_in_group("brennbar"):
		if b.kennung == "sofa":
			sofa = b
	lauf.pruefe(sofa != null and sofa.entzuende(sofa.global_position), "Das Sofa lässt sich anzünden")
	await Arena.warte(lauf, Werte.zahl("welt", "feuer.zuendet") + 0.5)
	lauf.pruefe(w._hat("vorgemerkt", 10), "10: Das Sofa brennt")
	await Zonenlauf.weg(z, lauf)


## Vom Vorplatz bringt er mit, was er dort schon getan hat.
func test_wuensche_vorplatz() -> void:
	var z := await Zonenlauf.neu(lauf, 1)
	Ereignisse.schandtat.emit("ausziehen", Vector3.ZERO, null)
	lauf.pruefe(z.wunschliste._hat("vorgemerkt", 8) and z.wunschliste.aktiv == 0, "Auf dem Vorplatz merkt sie sich nur, was er tut")
	await Zonenlauf.weg(z, lauf)


## L-CLUB-11: Der Spiegel zeigt den ganzen Fistus, sagt den Satz der Stufe und zwinkert.
func test_klospiegel() -> void:
	var z := await Zonenlauf.neu(lauf, 2)
	var s: Spiegel = z.raum.spiegel
	var f := Spiel.fistus
	var saetze := []
	var hoere := func(wer: Node3D, text: String, _d: float) -> void:
		if wer == s._stimme:
			saetze.append(text)
	Ereignisse.sprechblase.connect(hoere)
	f.global_position = Vector3(0, 0.02, 0)
	await Arena.warte(lauf, 0.2)
	lauf.pruefe(not s.laeuft and s._bild.render_target_update_mode == SubViewport.UPDATE_DISABLED, "Weit weg kostet er nichts")
	f.global_position = Vector3(4.6, 0.02, 14.5)
	f.schaue_an(s.global_position)
	await Arena.warte(lauf, 0.2)
	lauf.pruefe(s.laeuft and saetze.is_empty(), "Bis 6 m ist er an, spricht aber noch nicht")
	lauf.pruefe(s.abbild.visible and s.abbild.global_position.distance_to(f.global_position) < 0.4, "Im Glas steht er an seiner Stelle")
	for stufe: int in [1, 2, 3, 4]:
		saetze.clear()
		Spiel.stand.dauerhaft.wahnsinn = [10.0, 30.0, 60.0, 90.0][stufe - 1]
		Spiel.stand.kleidung = ["pylon"] if stufe > 2 else []
		s._pause = 0.0
		f.global_position = Vector3(7.0, 0.02, 14.5)
		f.schaue_an(s.global_position)
		var zu := false
		for i in 90:
			await lauf.physics_frame
			zu = zu or s.zwinkert()
		lauf.pruefe(Spiel.koerper.stufe() == stufe and saetze.size() == 1 and saetze[0] in Texte.alle("spiegel.%d" % stufe), "Stufe %d: %s" % [stufe, saetze])
		lauf.pruefe(s.abbild.get_meta("stufe") == stufe, "Im Glas ist er in Stufe %d" % stufe)
		lauf.pruefe(zu and not s.zwinkert(), "Er zwinkert kurz")
	f.global_position = Vector3(0, 0.02, 0)
	await Arena.warte(lauf, 0.3)
	lauf.pruefe(not s.laeuft and f.figur.find_children("*", "GeometryInstance3D", true, false).all(func(m: Node) -> bool: return not m.has_meta("ebene")), "Beim Weggehen ist alles wie vorher")
	Ereignisse.sprechblase.disconnect(hoere)
	await Zonenlauf.weg(z, lauf)
