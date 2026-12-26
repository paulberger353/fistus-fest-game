extends RefCounted
## Albrecht: Glatze, zerrissenes Tanktop, Haltungen beim Rammen und Dreschen, Zuschauer im Halbkreis. Dazu Kai und Jannik.

## Was Gäste sonst tun, in der Prügelei hat es nichts verloren
const ALLTAG := ["plaudern", "zuprosten", "telefon", "arme_verschraenkt", "tanzen_1", "anlehnen", "breitbeinig", "aengstlich"]

var lauf: SceneTree


func _kampf(phase: int) -> Zone:
	var z := await Zonenlauf.neu(lauf, 2)
	z.starte_boss("broesel", phase)
	await Arena.warte(lauf, 1.2)
	var b: Broesel = z.broesel
	b._abbrechen()
	b.pause = 99.0
	for n: String in ["_griff_in", "_ramme_in", "_wild_in", "_glatze_in"]:
		b.set(n, 99.0)
	b._geht_trinken = false
	return z


## L-BOSS-02: Die Glatze blendet nur, wer hinsieht, und danach kommt der Griff.
func test_glatze() -> void:
	var z := await _kampf(1)
	var b: Broesel = z.broesel
	var f := Spiel.fistus
	var gehoert := []
	var hoere := func(text: String, _d: float) -> void: gehoert.append(text)
	Ereignisse.krawatte.connect(hoere)
	for hin: bool in [false, true]:
		b.global_position = Vector3(9, 0.03, 6)
		f.global_position = Vector3(3.5, 0.02, 6)
		f.schutz_zeit = 0.0
		f.schaue_an(b.mitte() if hin else Vector3(-8, 1.4, 6))
		b.schaue_zu(f.global_position)
		b._griff_in = 99.0
		b._glatze_in = 0.0
		await lauf.physics_frame
		await lauf.physics_frame
		lauf.pruefe(b.angriff == "broesel_glatze", "Er setzt an")
		await Arena.warte(lauf, 0.4)
		lauf.pruefe(b._glanz.visible and b._blendung.staerke() == 0.0, "Vorher glitzert sie")
		var weiss := 0.0
		for i in 60:
			await lauf.process_frame
			weiss = maxf(weiss, b._blendung.staerke())
		lauf.pruefe((weiss > 0.95) == hin, "%s: Bild %.2f weiß" % ["Hingeschaut" if hin else "Weggeschaut", weiss])
		lauf.pruefe((b._griff_in <= 0.0 or b._haelt > 0.0 or b.angriff == "broesel_griff") == hin, "Danach %s Griff" % ("kommt der" if hin else "kein"))
		lauf.pruefe(b._glatze_in > 8.0 and b._glatze_in <= 14.0, "Die nächste in %.0f s" % b._glatze_in)
		lauf.pruefe(gehoert.has(Texte.text("hinweis.glatze")) == hin, "Den Rat gibt es erst, wenn sie ihn erwischt hat")
	Ereignisse.krawatte.disconnect(hoere)
	await Arena.warte(lauf, 1.0)
	lauf.pruefe(b._blendung.staerke() == 0.0, "Nach 1,2 s sieht er wieder")
	# Zu weit weg wirkt sie nicht
	b._abbrechen()
	b.global_position = Vector3(12, 0.03, 6)
	f.global_position = Vector3(0, 0.02, 6)
	f.schaue_an(b.mitte())
	lauf.pruefe(not b.schaut_hin(), "Aus 12 m blendet nichts")
	await Zonenlauf.weg(z, lauf)


## L-BOSS-02: Der Wurf trägt Fistus rund 8 m weit
func test_wurfweite() -> void:
	var z := await _kampf(1)
	var b: Broesel = z.broesel
	var f := Spiel.fistus
	b.global_position = Vector3(-5.5, 0.03, -3)
	f.global_position = Vector3(-4.3, 0.02, -3)
	b.schaue_zu(f.global_position)
	b.beginne("broesel_griff")
	while not f.gehalten:
		await lauf.physics_frame
	while f.gehalten:
		await lauf.physics_frame
	var von := f.global_position
	await Arena.warte(lauf, 1.6)
	var weit := Kaempfer.weit(von, f.global_position)
	lauf.pruefe(weit > 6.0 and weit < 10.0, "Fliegt %.1f m" % weit)
	await Zonenlauf.weg(z, lauf)


## L-BOSS-02: Das Schulterrammen in Phase 2 wirft Fistus um
func test_rammen_wirft_um() -> void:
	var z := await _kampf(2)
	var b: Broesel = z.broesel
	var f := Spiel.fistus
	b.global_position = Vector3(2, 0.03, 7)
	f.global_position = Vector3(6, 0.02, 7)
	f.schutz_zeit = 0.0
	Spiel.koerper.leben = 100.0
	b.schaue_zu(f.global_position)
	b.beginne("broesel_ramme")
	var lag := false
	for i in 240:
		await lauf.physics_frame
		lag = lag or f.boden_zeit > 0.0
	lauf.pruefe(lag and Spiel.koerper.leben < 100.0, "Er liegt am Boden, Leben %.0f" % Spiel.koerper.leben)
	await Zonenlauf.weg(z, lauf)


## L-BOSS-04: Phase 3 zerreißt das Tanktop, er heult, und beim Dreschen und Rammen passen die Haltungen.
func test_phase_drei() -> void:
	var z := await _kampf(2)
	var b: Broesel = z.broesel
	var f := Spiel.fistus
	lauf.pruefe(b.figur.name == "albrecht", "Bis dahin ist das Tanktop heil: %s" % b.figur.name)
	b.global_position = Vector3(2, 0.03, 7)
	f.global_position = Vector3(9, 0.02, 7)
	b.beginne("broesel_ramme")
	await Arena.warte(lauf, 1.0)
	lauf.pruefe(not b.sturm.is_empty() and b.figur.gangart == "rammen", "Er rammt mit der Schulter voran")
	while not b.sturm.is_empty():
		await lauf.physics_frame
	lauf.pruefe(b.figur.gangart.is_empty(), "Danach läuft er normal")
	b.leben = b.kerben[1]
	b.naechste_phase()
	b._geht_trinken = false
	lauf.pruefe(b.figur.name == "albrecht", "Erst greift er zu")
	await Arena.warte(lauf, 0.8)
	lauf.pruefe(b.figur.name.begins_with("albrecht_riss") and b.figur.mimik.ruhe == "heult", "Dann reißt es, und er heult: %s" % b.figur.name)
	lauf.pruefe(b.find_children("*", "Skeleton3D", true, false).size() == 1, "Es gibt ihn nur einmal")
	await Arena.warte(lauf, 0.4)
	b._wild_in = 0.0
	f.global_position = b.global_position + Vector3(2.5, 0, 0)
	f.schutz_zeit = 99.0
	await Arena.warte(lauf, 0.8)
	lauf.pruefe(b._wild > 0.0 and b.figur.gangart == "blind_dreschen", "Er drischt blind um sich")
	await Arena.warte(lauf, 3.1)
	lauf.pruefe(b._schluchzt > 0.0 and b.ist_offen() and b.figur.gangart.is_empty(), "Danach schluchzt er und ist offen")
	await Arena.warte(lauf, 0.3)
	lauf.pruefe("schluchzen" in b.figur.unten.current_animation, "Hände vor dem Gesicht: %s" % b.figur.unten.current_animation)
	b.wechsel_zeit = 0.0
	b.nimm_treffer(Treffer.neu(f, "faust", 9999.0))
	lauf.pruefe(b.liegt and not b._glanz.visible, "Umgehauen")
	await Zonenlauf.weg(z, lauf)


## Kapitel 15: Halbkreis, verstopfte Ausgänge, und die Gaffer weichen aus
func test_zuschauer() -> void:
	var z := await Zonenlauf.neu(lauf, 2)
	lauf.pruefe(z.zuschauer == null, "Vor dem Kampf schaut keiner zu")
	z.starte_boss("broesel", 1)
	var b: Broesel = z.broesel
	b.pause = 99.0
	var f := Spiel.fistus
	f.schutz_zeit = 999.0
	await Arena.warte(lauf, 2.0)
	var g: Zuschauer = z.zuschauer
	lauf.pruefe(g.kreis.anzahl() == Zuschauer.LEUTE and z.menge.flaechen == Zuschauer.TANZENDE, "Halbkreis aus %d, die Tanzfläche rückt zusammen" % g.kreis.anzahl())
	lauf.pruefe(z.menge.blick.distance_to(b.global_position) < 1.5, "Alle schauen zu Albrecht")
	for ort: Vector3 in [Vector3(6.0, 0.02, -5.0), Vector3(9.0, 0.02, -1.2), Vector3(3.0, 0.02, -4.0)]:
		f.global_position = ort
		await Arena.warte(lauf, 0.1)
		for m: Menge in [g.kreis, z.menge]:
			for i in m.anzahl():
				var nah: float = (m._lagen[i].origin * Vector3(1, 0, 1)).distance_to(Vector3(f.global_position.x, 0, f.global_position.z))
				if nah < Zuschauer.PLATZ - 0.2:
					lauf.pruefe(false, "Bei %s steht einer im Weg: %.2f m" % [ort, nah])
	# Klos, Hof und Stahltür: Fistus kommt nicht durch, Albrecht schon
	for p: Array in Zuschauer.PFROPFEN:
		var mitte: Vector2 = p[0].get_center()
		var o := Vector3(mitte.x, p[1] + 1.0, mitte.y)
		var frage := PhysicsPointQueryParameters3D.new()
		frage.position = o
		frage.collision_mask = f.collision_mask
		lauf.pruefe(not z.get_world_3d().direct_space_state.intersect_point(frage).is_empty(), "Bei %s kommt Fistus nicht durch" % o)
		frage.collision_mask = b.collision_mask
		frage.exclude = [b.get_rid(), f.get_rid()]
		lauf.pruefe(z.get_world_3d().direct_space_state.intersect_point(frage).is_empty(), "Albrecht schon")
	b.wechsel_zeit = 0.0
	b.kerben.clear()
	b.nimm_treffer(Treffer.neu(f, "faust", 9999.0))
	await Arena.warte(lauf, 0.2)
	lauf.pruefe(b.liegt and z.zuschauer == null and not is_instance_valid(g), "Danach löst sich alles auf")
	await Arena.warte(lauf, 2.0)
	lauf.pruefe(z.menge.flaechen == [Pruegelei.FLAECHE] and z.menge.blick.z < -10.0, "Und die Tanzfläche tanzt wieder")
	await Zonenlauf.weg(z, lauf)


## Wer im Weg steht, geht auf Abstand, und nach dem Kampf wieder an seinen Platz.
func test_ring_frei() -> void:
	var z := await _kampf(1)
	var b: Broesel = z.broesel
	var f := Spiel.fistus
	f.schutz_zeit = 999.0
	b.set_physics_process(false)
	b.global_position = Vector3(9.5, 0.03, 5)
	f.global_position = Vector3(9.5, 0.02, 7.6)
	var k: Konstantin = z.konstantin
	var weit := func(g: Node3D) -> float: return Geometry3D.get_closest_point_to_segment(g.global_position, b.global_position, f.global_position).distance_to(g.global_position)
	lauf.pruefe(weit.call(k) < 1.5, "Leopold steht erst im Weg: %.1f m" % weit.call(k))
	await Arena.warte(lauf, 6.0)
	var nah := []
	for g: Node in lauf.get_nodes_in_group("figuren"):
		if g is Gast and (g.get_script() == Gast or g is Konstantin) and not g.liegt and g.global_position.y < 1.0 and weit.call(g) < 2.0:
			nah.append([g.name_text, snappedf(weit.call(g), 0.1)])
	lauf.pruefe(nah.is_empty(), "Der Ring ist frei, noch da: %s" % [nah])
	lauf.pruefe(k.abstand_zu(b.global_position) < 9.0, "Leopold schaut aus der Nähe zu: %.1f m" % k.abstand_zu(b.global_position))
	b.leben = 0.0
	z._broesel_liegt()
	b.global_position = Vector3(0, 0.03, 0)
	f.global_position = Vector3(0, 0.02, 3)
	await Arena.warte(lauf, 9.0)
	lauf.pruefe(k.abstand_zu(k.platz.ort) < 0.8, "Danach steht er wieder am Stehtisch: %.1f m" % k.abstand_zu(k.platz.ort))
	await Zonenlauf.weg(z, lauf)


## Kai sitzt Jannik im Nacken, hält ihm beim Trick die Augen zu und lässt danach wieder los.
func test_huckepack_haltung() -> void:
	var z := await Zonenlauf.neu(lauf, 2)
	z.beginne_pruegelei()
	await Zonenlauf.einmarsch_vorbei(lauf)
	var h: Huckepack = z.pruegelei.huckepack
	h.pause = 99.0
	h._becher_in = 99.0
	h._sturm_in = 99.0
	await Arena.warte(lauf, 0.3)
	lauf.pruefe("huckepack_oben" in h._reiter.unten.current_animation, "Kai sitzt oben: %s" % h._reiter.unten.current_animation)
	var sk := h.figur.skelett
	var schulter := (sk.global_transform * sk.get_bone_global_pose(sk.find_bone("UpperChest"))).origin
	var rk := h._reiter.skelett
	var po := (rk.global_transform * rk.get_bone_global_pose(rk.find_bone("Hips"))).origin
	lauf.pruefe(absf(po.y - schulter.y) < 0.35 and Kaempfer.weit(po, schulter) < 0.35, "Er sitzt auf den Schultern: %.2f über, %.2f daneben" % [po.y - schulter.y, Kaempfer.weit(po, schulter)])
	h.blind_lauf = 1.0
	h._blind(true)
	lauf.pruefe(h.figur.gangart == "blind_rennen" and h._reiter.grundhaltung == "augen_zuhalten", "Blind: Er rennt, Kai hält ihm die Augen zu")
	h._sturm_vorbei(true)
	lauf.pruefe(h.figur.gangart.is_empty() and h._reiter.grundhaltung == "huckepack_oben", "Nach dem Aufprall sieht er wieder")
	await Zonenlauf.weg(z, lauf)


## L-CLUB-06: Vorn am Rand prügeln sich Paare der dichten Menge in vier Haltungen, dahinter wird gejubelt.
func test_menge_pruegelt() -> void:
	var z := await Zonenlauf.neu(lauf, 2)
	z.beginne_pruegelei()
	await Zonenlauf.einmarsch_vorbei(lauf)
	await Arena.warte(lauf, 2.0)
	var m: Menge = z.menge
	var paare := 0
	var vorn := 0.0
	var hinten := 0.0
	for i in m.anzahl():
		var p := Vector2(m._orte[i].x, m._orte[i].z)
		var weit := p.distance_to(p.clamp(Pruegelei.FLAECHE.position, Pruegelei.FLAECHE.end))
		if not m.rauft(i):
			hinten += weit
			continue
		paare += 1
		vorn += weit
		var j: int = m._gegenueber[i]
		var zu := (m._orte[j] - m._orte[i]).normalized()
		lauf.pruefe(m._orte[i].distance_to(m._orte[j]) < 1.0 and m._lagen[i].basis.z.normalized().dot(zu) > 0.99, "%d und %d stehen sich gegenüber" % [i, j])
	lauf.pruefe(paare == 2 * int(Werte.zahl("zonen", "pruegelei.menge_paare")), "%d prügeln sich" % paare)
	lauf.pruefe(vorn / paare < hinten / (m.anzahl() - paare), "Vorn wird geprügelt (%.1f m), hinten gejubelt (%.1f m)" % [vorn / paare, hinten / (m.anzahl() - paare)])
	var netze := {}
	var mm := m._netze[m._hiebnetz[Menge.SCHLAEGER[0].x]]
	var gegen := m._netze[m._hiebnetz[Menge.SCHLAEGER[0].y]]
	for i in 90:
		await lauf.process_frame
		netze[mm.mesh] = true
		if mm.mesh == m._hiebe[Vector2i(Menge.SCHLAEGER[0].x, 1)]:
			lauf.pruefe(gegen.mesh == m._hiebe[Vector2i(Menge.SCHLAEGER[0].y, 3)], "Schlägt der eine zu, steckt der andere ein")
	lauf.pruefe(netze.size() == 4, "%d Haltungen in 1,5 s" % netze.size())
	z.pruegelei._gewinne()
	lauf.pruefe(not m.rauft(0) and m._gegenueber.is_empty(), "Nach dem Sieg ist Ruhe")
	await Zonenlauf.weg(z, lauf)


## Nach dem Sieg kommen die Nächsten und klopfen Fistus auf die Schulter. Danach gehen sie wieder ihrer Wege.
func test_schulterklopfen() -> void:
	var z := await Zonenlauf.neu(lauf, 2)
	z.beginne_pruegelei()
	Spiel.fistus.global_position = z.TANZMITTE
	Spiel.stand.dauerhaft.messer = true
	await Zonenlauf.einmarsch_vorbei(lauf)
	var h: Huckepack = z.pruegelei.huckepack
	h.nimm_treffer(Treffer.neu(Spiel.fistus, "faust", 9999.0))
	lauf.pruefe(h.liegt and not z.pruegelei.laeuft, "Gewonnen")
	Spiel.koerper.leben = 100.0
	var leute: Array = z.pruegelei._gaeste.filter(func(g: Pruegelgast) -> bool: return g.was == Pruegelgast.Was.GRATULIERT)
	lauf.pruefe(leute.size() == Pruegelei.GRATULANTEN, "%d kommen" % leute.size())
	var geklopft := {}
	for i in 60 * 10:
		await lauf.physics_frame
		for g: Gast in leute:
			if "schulterklopfen" in str(g.figur.unten.current_animation):
				geklopft[g] = true
				lauf.pruefe(g.abstand(Spiel.fistus) < 1.8, "Aus %.1f m klopft keiner" % g.abstand(Spiel.fistus))
		if leute.all(func(g: Pruegelgast) -> bool: return g.was == Pruegelgast.Was.FREI):
			break
	lauf.pruefe(geklopft.size() >= 2, "%d haben geklopft" % geklopft.size())
	lauf.pruefe(z.pruegelei._gaeste.all(func(g: Pruegelgast) -> bool: return g.was == Pruegelgast.Was.FREI and not g.gesteuert), "Danach sind alle wieder frei")
	lauf.pruefe(Spiel.koerper.leben == 100.0, "Es tut nicht weh")
	await Zonenlauf.weg(z, lauf)


## Die 20 Gäste stehen sich wirklich gegenüber und schlagen sich, statt drei Meter entfernt in die Luft zu hauen.
func test_gaeste_pruegeln() -> void:
	var z := await Zonenlauf.neu(lauf, 2)
	z.beginne_pruegelei()
	Spiel.fistus.schutz_zeit = 999.0
	await Zonenlauf.einmarsch_vorbei(lauf)
	await Arena.warte(lauf, 3.0)
	var schlaeger := {}
	var steckt := {}
	var falsch := {}
	var nah := 0
	for g: Pruegelgast in z.pruegelei._gaeste:
		if g.kann_einstecken() and g.gegenueber and g.abstand(g.gegenueber) < 1.6:
			nah += 1
	lauf.pruefe(nah >= 14, "%d von 20 stehen Mann gegen Mann" % nah)
	for i in 60 * 5:
		await lauf.physics_frame
		for g: Pruegelgast in z.pruegelei._gaeste:
			var clip := str(g.figur.unten.current_animation)
			if clip in Pruegelgast.SCHLAEGE:
				schlaeger[g] = true
			if clip in Pruegelgast.STECKT_EIN:
				steckt[g] = true
			if clip in ALLTAG:
				falsch[clip] = true
	lauf.pruefe(falsch.is_empty(), "In der Prügelei macht keiner %s" % [falsch.keys()])
	lauf.pruefe(schlaeger.size() >= 14 and steckt.size() >= 12, "%d schlagen, %d stecken ein" % [schlaeger.size(), steckt.size()])
	await Zonenlauf.weg(z, lauf)


## Von der Empore fliegt Bier. Es landet auf der Tanzfläche oder bei Fistus, macht ihn nass, aber tut nicht weh.
func test_bierregen() -> void:
	var z := await Zonenlauf.neu(lauf, 2)
	z.beginne_pruegelei()
	await Zonenlauf.einmarsch_vorbei(lauf)
	var b: Bierregen = z.pruegelei.bierregen
	z.pruegelei.huckepack.pause = 99.0
	z.pruegelei.huckepack._sturm_in = 99.0
	z.pruegelei.huckepack._becher_in = 99.0
	z.set_physics_process(false)
	z.pruegelei.set_physics_process(false)
	Spiel.fistus.global_position = Vector3(3, 0.02, 1)
	for g: Pruegelgast in z.pruegelei._gaeste:
		g.set_physics_process(false)
	Spiel.koerper.leben = 100.0
	Spiel.stand.flecken.bier = 0.0
	b._in = 999.0
	var getroffen := 0
	for i in 12:
		b._wirf()
		var n: Node3D = b._fliegt[-1].netz
		var von := n.position
		lauf.pruefe(von.y > ClubAnbauten.OBEN + 1.0, "Der Becher kommt von oben")
		var ort := von
		var hoch := von.y
		while is_instance_valid(n) and not n.is_queued_for_deletion():
			ort = n.position
			hoch = maxf(hoch, ort.y)
			await lauf.physics_frame
		lauf.pruefe(hoch < 6.6, "Er fliegt nicht durch die Decke: %.1f m" % hoch)
		lauf.pruefe(Pruegelei.FLAECHE.grow(0.8).has_point(Vector2(ort.x, ort.z)), "Landet auf der Tanzfläche: %s" % ort)
		if Spiel.stand.flecken.bier > 0.0:
			getroffen += 1
	lauf.pruefe(getroffen > 0 and Spiel.koerper.leben == 100.0, "Fistus ist nass (%d-mal), aber heil (%.0f)" % [getroffen, Spiel.koerper.leben])
	lauf.pruefe(b._lachen.size() <= Bierregen.LACHEN, "%d Lachen" % b._lachen.size())
	b.an = false
	await Arena.warte(lauf, 0.2)
	lauf.pruefe(not is_instance_valid(b), "Nach der Prügelei ist Schluss")
	await Zonenlauf.weg(z, lauf)
