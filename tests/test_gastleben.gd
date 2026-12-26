extends RefCounted
## Was die Gäste tun, wenn sie niemand stört: sitzen, trinken, rauchen, telefonieren, reden, anstoßen, kotzen

const DRAUSSEN := ["bier", "radler", "alkoholfrei", "hugo", "schnaps", "joint"]

var lauf: SceneTree


## Zone 1 mit wachen Gästen. Fistus steht weit weg im Hinterhof und rührt sich nicht.
func _zone(saat := 3) -> Zone:
	Gastleben.wuerfel.seed = saat
	var z := await Zonenlauf.neu(lauf, 1)
	Spiel.koerper.steht_still = true
	Spiel.fistus.gehalten = true
	return z


func _gaeste(z: Zone) -> Array:
	return z.find_children("*", "", true, false).filter(func(k: Node) -> bool: return k is Gast and k.treiben != null)


func _gast(z: Zone, ort: Vector3, blick: Vector3, art := "flasche_gruen") -> Gast:
	var g := Gast.neu("meckerer")
	g.sache = Sache.neu(art) if not art.is_empty() else null
	z.stelle_gast(z.platz(ort.x, ort.z, blick.x, blick.z), g)
	g.treiben.ruhe = 0.0
	g.treiben.pause = 1000.0
	g._platzwechsel = 1000.0
	return g


## Nur die genannten bleiben wach
func _still(z: Zone, wach: Array) -> void:
	for g: Node in lauf.get_nodes_in_group("figuren"):
		if not g in wach:
			g.process_mode = Node.PROCESS_MODE_DISABLED
	for n in z.find_children("*", "", true, false):
		if n is Gesellschaft:
			n._takt = 1000.0
			n.bis_kotzen = 1000.0


func _gesellschaft(z: Zone) -> Gesellschaft:
	for n in z.get_children():
		if n is Gesellschaft:
			return n
	return null


## Fünf Minuten im Zeitraffer: Alles kommt vor, alles hört wieder auf, keiner steht im anderen oder in der Tür
func test_fuenf_minuten() -> void:
	var z := await _zone()
	var ges := _gesellschaft(z)
	var taten := {}
	var lang := {}
	var gespraeche := 0
	var prost := 0
	var drehung := 0.0
	var drehungen := 0
	var gesessen := {}
	var aufgestanden := 0
	var saass := {}
	var naechste := INF
	var wo := ""
	var in_gasse := {}
	var fremd := {}
	var gezaehlt := {}
	for i in 60 * 300:
		await lauf.physics_frame
		if i % 6 > 0:
			continue
		var da := _gaeste(z).filter(func(g: Gast) -> bool: return not (g.liegt or g.fliegt or g.gepackt))
		for r in ges.runden:
			if not gezaehlt.has(r.wer[0].get_instance_id() * 7 + int(r.bis * 1000.0)):
				gezaehlt[r.wer[0].get_instance_id() * 7 + int(r.bis * 1000.0)] = true
				gespraeche += 1
			if r.prost >= 0.0 and not r.has("gesehen"):
				r["gesehen"] = true
				prost += 1
			if not r.kommt and r.uhr > 2.0 and r.uhr < r.bis and not r.wer.any(func(g: Gast) -> bool: return g.treiben.sitzt or g.figur.grundhaltung in Gastleben.FEST):
				drehung += r.wer[0].winkel_zu(r.wer[1].global_position) + r.wer[1].winkel_zu(r.wer[0].global_position)
				drehungen += 2
		for n in da.size():
			var g: Gast = da[n]
			var id := g.get_instance_id()
			var tut := g.treiben.tut
			if tut.is_empty():
				lang.erase(id)
			else:
				taten[tut] = true
				lang[id] = lang.get(id, 0.0) + 0.1
				if lang[id] > 25.0:
					lauf.pruefe(false, "%s hört nicht mehr auf zu %s" % [g.modell, tut])
					lang[id] = -1000.0
			if g.sache and not g.sache.substanz() in DRAUSSEN:
				fremd[g.sache.substanz()] = true
			if g.treiben.sitzt:
				gesessen[id] = true
				saass[id] = true
			elif saass.has(id):
				saass.erase(id)
				aufgestanden += 1
			for m in range(n + 1, da.size()):
				var weit := Kaempfer.weit(g.global_position, da[m].global_position)
				if weit < naechste and not g.treiben.gleitet() and not da[m].treiben.gleitet():
					naechste = weit
					wo = "%s %s und %s %s" % [g.modell, g.global_position, da[m].modell, da[m].global_position]
			if g._lauftempo <= 0.0 and not g.has_meta("schlange") and g.tut == Gast.Tut.ALLTAG and Rect2(4.6, -16, 2.8, 7).has_point(Vector2(g.global_position.x, g.global_position.z)):
				in_gasse[id] = in_gasse.get(id, 0.0) + 0.1
	for t: String in ["trinken", "rauchen", "telefon", "handy", "tanzen_1", "frieren", "kotzen"]:
		lauf.pruefe(taten.has(t), "In fünf Minuten kam vor: %s (%s)" % [t, taten.keys()])
	lauf.pruefe(gespraeche >= 15, "%d Gespräche" % gespraeche)
	lauf.pruefe(prost >= 3, "%d-mal angestoßen" % prost)
	lauf.pruefe(drehungen > 0 and drehung / maxf(drehungen, 1.0) < 20.0, "Wer redet, sieht den anderen an: %.0f Grad" % (drehung / maxf(drehungen, 1.0)))
	lauf.pruefe(gesessen.size() >= 10 and aufgestanden >= 3, "%d saßen, %d standen wieder auf" % [gesessen.size(), aufgestanden])
	lauf.pruefe(naechste > 0.45, "Keine zwei stehen ineinander: %.2f m, %s" % [naechste, wo])
	lauf.pruefe(in_gasse.values().all(func(s: float) -> bool: return s < 6.0), "Die Clubtür bleibt frei: %s" % [in_gasse])
	lauf.pruefe(fremd.is_empty(), "Draußen nur Bier, Schnaps und Cannabis: %s" % [fremd.keys()])
	await Zonenlauf.weg(z, lauf)


func test_reden_und_anstossen() -> void:
	var z := await _zone()
	var a := _gast(z, Vector3(-10, 0, 7), Vector3(-10, 0, 0))
	var b := _gast(z, Vector3(-8.0, 0, 7), Vector3(-8, 0, 12))
	_still(z, [a, b])
	var ges := _gesellschaft(z)
	lauf.pruefe(ges.beginne([a, b]), "Das Gespräch beginnt")
	var r: Dictionary = ges.runden[0]
	var geredet := {}
	var zugleich := false
	var hand := INF
	var getrunken := false
	for i in 60 * 40:
		await lauf.physics_frame
		for g: Gast in [a, b]:
			if g.plaudert:
				geredet[g] = true
		zugleich = zugleich or a.plaudert and b.plaudert
		if r.prost > 0.8 and r.prost < 2.0:
			hand = minf(hand, a.figur.handort("Left").distance_to(b.figur.handort("Left")))
		getrunken = getrunken or a.treiben.tut == "trinken" and b.treiben.tut == "trinken"
		if ges.runden.is_empty():
			break
	lauf.pruefe(geredet.size() == 2 and not zugleich, "Beide reden, aber nie zugleich")
	lauf.pruefe(hand < 0.4, "Beim Anstoßen treffen sich die Flaschen: %.2f m" % hand)
	lauf.pruefe(getrunken, "Danach trinken beide")
	lauf.pruefe(ges.runden.is_empty() and a.treiben.runde.is_empty() and b.treiben.runde.is_empty(), "Es hört auf")
	await Arena.warte(lauf, 4.0)
	lauf.pruefe(a.abstand_zu(a.platz.ort) < 0.6 and b.abstand_zu(b.platz.ort) < 0.6, "Jeder geht an seinen Platz zurück")
	# Kommt etwas dazwischen, ist sofort Schluss
	ges.beginne([a, b])
	await Arena.warte(lauf, 3.0)
	a.nimm_treffer(Treffer.neu(Spiel.fistus, "leicht", 1.0).ziele(a))
	await Arena.warte(lauf, 0.2)
	lauf.pruefe(ges.runden.is_empty() and not b.plaudert and not a.plaudert, "Wird einer geschlagen, ist das Gespräch vorbei")
	await Zonenlauf.weg(z, lauf)


func test_joint_macht_die_runde() -> void:
	var z := await _zone()
	var a := _gast(z, Vector3(-10, 0, 7), Vector3(-10, 0, 0), "joint")
	var b := _gast(z, Vector3(-9.0, 0, 7), Vector3(-8, 0, 12), "")
	_still(z, [a, b])
	var ges := _gesellschaft(z)
	for i in 12:
		if a.sache == null:
			break
		ges.beginne([a, b])
		while not ges.runden.is_empty():
			await lauf.physics_frame
		a.treiben.tut = ""
	lauf.pruefe(a.sache == null and b.sache != null and b.sache.art == "joint", "Der Joint wandert weiter")
	await Zonenlauf.weg(z, lauf)


## Wer sitzt, sitzt auf etwas. Kippt es um oder schlägt ihn jemand, steht er wieder.
func test_sitzen() -> void:
	var z := await _zone()
	var bank: Zerstoerbar
	for b: Zerstoerbar in lauf.get_nodes_in_group("zerstoerbar"):
		if b.kennung == "bierbank_1_links":
			bank = b
	var sitze: Array = z.plaetze.filter(func(p: Dictionary) -> bool: return p.has("sitz"))
	lauf.pruefe(sitze.size() >= 20, "%d Sitzplätze" % sitze.size())
	var karte := z.get_world_3d().navigation_map
	for p: Dictionary in sitze:
		lauf.pruefe(Kaempfer.weit(NavigationServer3D.map_get_closest_point(karte, p.ort), p.ort) < 0.3, "An den Sitz bei %s kommt man heran" % p.sitz)
	var hier: Array = sitze.filter(func(p: Dictionary) -> bool: return p.get("auf") == bank)
	lauf.pruefe(hier.size() == 2, "Auf der Bierbank sitzen zwei")
	for g: Gast in _gaeste(z):
		if g.platz in hier:
			g.verlasse_platz()
			g.queue_free()
	var a := Gast.neu("schlaeger")
	z.stelle_gast(hier[0], a)
	lauf.pruefe(a.treiben.sitzt, "Er sitzt von Anfang an")
	var b := Gast.neu("meckerer")
	b.position = Vector3(6.5, 0, 0.6)
	z.add_child(b)
	b.nimm_platz(hier[1])
	_still(z, [a, b])
	for i in 60 * 12:
		await lauf.physics_frame
		if b.treiben.sitzt and not b.treiben.gleitet():
			break
	lauf.pruefe(b.treiben.sitzt, "Der andere kommt und setzt sich dazu")
	await Arena.warte(lauf, 0.5)
	var s := b.figur.skelett
	var becken := (s.global_transform * s.get_bone_global_pose(s.find_bone("Hips"))).origin
	lauf.pruefe(Vector2(becken.x - hier[1].sitz.x, becken.z - hier[1].sitz.z).length() < 0.15 and absf(becken.y - 0.48 - 0.09) < 0.08, "Sein Hintern ist auf der Bank: %s, Sitz %s" % [becken, hier[1].sitz])
	a.nimm_treffer(Treffer.neu(Spiel.fistus, "leicht", 1.0).ziele(a))
	lauf.pruefe(not a.treiben.sitzt and a.abstand_zu(hier[0].sitz) > 0.4 and a.figur.grundhaltung != "sitzen", "Wer geschlagen wird, steht sofort")
	bank.zerstoere(true)
	await Arena.warte(lauf, 0.3)
	lauf.pruefe(not b.treiben.sitzt, "Ohne Bank sitzt keiner")
	await Arena.warte(lauf, 1.0)
	lauf.pruefe(not b.treiben.sitzt and b.global_position.y < 0.2, "Er setzt sich nicht in die Luft")
	await Zonenlauf.weg(z, lauf)


## Steht jemand genau dort, wo er von der Bank aufsteht, stellt er sich daneben. Beim ruhigen Aufstehen wie beim Aufspringen.
func test_aufstehen_neben_anderen() -> void:
	var z := await _zone()
	var sitze: Array = z.plaetze.filter(func(p: Dictionary) -> bool: return p.has("sitz") and Gastleben.kann_sitzen(p))
	for g: Gast in _gaeste(z):
		g.verlasse_platz()
		g.queue_free()
	await lauf.physics_frame
	var karte := z.get_world_3d().navigation_map
	for springt: bool in [false, true]:
		for p: Dictionary in sitze:
			var a := Gast.neu("schlaeger")
			z.stelle_gast(p, a)
			var b := _gast(z, p.ort, p.sitz)
			b.steht_fest = true
			_still(z, [a, b])
			for i in 3:
				await lauf.physics_frame
			if springt:
				a.treiben.brich_ab()
			else:
				a.treiben.erhebe_dich()
			var frist := 120
			while a.treiben.gleitet() and frist > 0:
				await lauf.physics_frame
				frist -= 1
			var o := a.global_position
			lauf.pruefe(Kaempfer.weit(o, b.global_position) > 0.45, "Sitz %s, springt %s: %.2f m neben dem anderen" % [p.sitz, springt, Kaempfer.weit(o, b.global_position)])
			lauf.pruefe(Kaempfer.weit(NavigationServer3D.map_get_closest_point(karte, o), o) < 0.35, "Sitz %s: Er steht auf freiem Boden, %s" % [p.sitz, o])
			for g: Gast in [a, b]:
				g.verlasse_platz()
				g.free()
	await Zonenlauf.weg(z, lauf)


func test_kotzen() -> void:
	var z := await _zone()
	var karte := z.get_world_3d().navigation_map
	for k: Array in z.KOTZORTE:
		lauf.pruefe(Kaempfer.weit(NavigationServer3D.map_get_closest_point(karte, k[0]), k[0]) < 0.2, "Zum Kotzen bei %s kommt man hin" % k[0])
	var g := _gast(z, Vector3(1.6, 0, 1.4), Vector3(3, 0, 0))
	var nachbar := _gast(z, Vector3(6.4, 0, 0.6), Vector3(3, 0, 0))
	_still(z, [g, nachbar])
	var ges := _gesellschaft(z)
	nachbar.steht_fest = true
	lauf.pruefe(ges.schicke_kotzen() and ges.kotzer == g, "Er muss mal zur Seite")
	var pfuetze := false
	var geekelt := false
	for i in 60 * 25:
		await lauf.physics_frame
		pfuetze = pfuetze or z.get_children().any(func(n: Node) -> bool: return n is Pfuetze and n.brocken)
		geekelt = geekelt or nachbar.abgelenkt > 0.0
		if pfuetze and g.treiben.tut != "kotzen":
			break
	lauf.pruefe(pfuetze, "Es bleibt eine Pfütze")
	lauf.pruefe(geekelt, "Der Nachbar schaut angewidert hin")
	lauf.pruefe(g.treiben.tut != "kotzen" and g.figur.gangart.is_empty(), "Danach ist es gut")
	lauf.pruefe(not z.get_children().any(func(n: Node) -> bool: return n is Strahl), "Nichts läuft weiter")
	await Arena.warte(lauf, 6.0)
	lauf.pruefe(g.abstand_zu(g.platz.ort) < 0.7, "Er geht zurück an seinen Platz")
	# Mittendrin umgehauen
	g.treiben.kotze(g.global_position + Vector3(0, 0, 0.3), g.global_position + Vector3(0, 0, 3))
	await Arena.warte(lauf, 2.2)
	g.nimm_treffer(Treffer.neu(Spiel.fistus, "schwer", 999.0).ziele(g))
	await Arena.warte(lauf, 0.2)
	lauf.pruefe(g.liegt and not z.get_children().any(func(n: Node) -> bool: return n is Strahl), "Umgehauen kotzt er nicht weiter")
	await Zonenlauf.weg(z, lauf)


## Nebenbei bewegt sich nur, was zur Tätigkeit gehört, und das Handy ist danach wieder weg
func test_handgriffe() -> void:
	var z := await _zone()
	var g := _gast(z, Vector3(-10, 0, 7), Vector3(-10, 0, 0))
	_still(z, [g])
	await Arena.warte(lauf, 0.3)
	var kopf := func() -> Vector3: return g.treiben._mund()
	var unten := g.figur.handort("Left").distance_to(kopf.call())
	g.treiben.beginne("trinken")
	await Arena.warte(lauf, 0.7)
	var oben := g.figur.handort("Left").distance_to(kopf.call())
	lauf.pruefe(oben < 0.25 and oben < unten - 0.05, "Beim Trinken geht die Flasche an den Mund: %.2f statt %.2f" % [oben, unten])
	lauf.pruefe(g.figur.sache_in_hand("Left") != null, "Die Flasche ist in dieser Hand")
	await Arena.warte(lauf, 2.0)
	lauf.pruefe(g.treiben.tut.is_empty(), "Der Schluck ist vorbei")
	var schief := rad_to_deg(g.figur.sache_in_hand("Left").global_basis.y.angle_to(Vector3.UP))
	lauf.pruefe(schief < 25.0, "Zwischen den Schlucken hält er die Flasche aufrecht: %.0f°" % schief)
	g.sache = null
	g.treiben.beginne("handy")
	await Arena.warte(lauf, 0.6)
	var handy := g.figur.sache_in_hand("Right")
	var schraeg := rad_to_deg(handy.global_basis.z.angle_to(kopf.call() - handy.global_position))
	lauf.pruefe(schraeg < 65.0, "Der Bildschirm zeigt zu seinem Gesicht: %.0f° daneben" % schraeg)
	g.treiben.brich_ab()
	g.treiben.beginne("telefon")
	await Arena.warte(lauf, 0.5)
	lauf.pruefe(g.figur.sache_in_hand("Right") != null, "Beim Telefonieren hat er ein Telefon")
	g.treiben.rest = 0.05
	await Arena.warte(lauf, 0.3)
	lauf.pruefe(g.figur.sache_in_hand("Right") == null and g.treiben.tut.is_empty(), "Danach steckt er es weg")
	await Zonenlauf.weg(z, lauf)


## Wer vor lauter Angst oder Wut seinen Platz verloren hat und wieder ruhig wird, nimmt den nächsten freien oder geht heim
func test_ohne_platz() -> void:
	var z := await _zone()
	var g := _gast(z, Vector3(-10, 0, 7), Vector3(-10, 0, 0))
	_still(z, [g])
	g.art = "schlaeger"
	g.kaempft = true
	g.flieh()
	lauf.pruefe(g.platz.is_empty(), "Beim Fliehen gibt er den Platz auf")
	g._bei_treffer(Treffer.neu(Spiel.fistus, "leicht", 1.0).ziele(g))
	g.beruhige_dich()
	lauf.pruefe(g.tut == Gast.Tut.ALLTAG, "Danach ist er wieder im Alltag")
	await Arena.warte(lauf, 0.2)
	lauf.pruefe(not g.platz.is_empty() and g.platz.wer == g, "Er sucht sich einen neuen Platz")
	for p: Dictionary in z.plaetze:
		if not is_instance_valid(p.get("wer")):
			p.wer = z
	var letzter := g.platz
	g.verlasse_platz()
	letzter.wer = z
	await Arena.warte(lauf, 0.2)
	lauf.pruefe(g.tut == Gast.Tut.GEHT, "Ist keiner frei, geht er heim")
	await Zonenlauf.weg(z, lauf)
