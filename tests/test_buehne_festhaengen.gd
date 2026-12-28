extends RefCounted
## L-ZONE-14, L-BOSS-06: Auf der Bühne hängt man nirgends fest und gewinnt nirgends ohne Risiko: Portal, Möbel, trödeln, leerer Kasten, verlieren.

const B := 1.02
const O := 4.82
const U := -1.58

## Hier geht es nach einer Niederlage im Trip weiter
const TRIP_START := Vector3(0, 1.0, -13.6)

var lauf: SceneTree


func _bis(frage: Callable, sekunden: float) -> bool:
	for i in int(sekunden * 60.0):
		if frage.call():
			return true
		await lauf.physics_frame
	return frage.call()


func _hau(k: Kaempfer, schaden: float) -> void:
	k.wechsel_zeit = 0.0
	k.nimm_treffer(Treffer.neu(Spiel.fistus, "faust", schaden))


## Steht fest an einer Stelle und klickt stumpf alle 0,5 s. Gibt zurück, was Udo dabei tut und was es kostet.
func _klicke(z: Zone, ort: Vector3, sekunden: float) -> Dictionary:
	var i: Ingo = z.ingo
	var f := Spiel.fistus
	var e := {"ingo_staender": 0, "ingo_platte": 0, "schaden": 0.0, "weit": 0.0}
	var alt := ""
	for n in int(sekunden * 60.0):
		await lauf.physics_frame
		f.global_position = ort
		f.velocity = Vector3.ZERO
		f.schaue_an(i.mitte())
		e.schaden += 100.0 - Spiel.koerper.leben
		Spiel.koerper.leben = 100.0
		if n % 30 == 0:
			Input.action_press("schlagen")
		elif n % 30 == 4:
			Input.action_release("schlagen")
		if i.angriff != alt:
			alt = i.angriff
			if e.has(alt):
				e[alt] += 1
		e.weit = maxf(e.weit, absf(i.global_position.x))
		if i.phase > 2:
			break
	Input.action_release("schlagen")
	return e


## Im Portal ist es genauso gefährlich wie auf der Bühne. Weiter hinten treffen ihn zurückgehauene Platten nicht mehr.
func test_portal_ist_keine_deckung() -> void:
	for s: float in [1.0, -1.0]:
		var z := await Zonenlauf.neu(lauf, 4)
		z.starte_boss("ingo", 1)
		z.ingo._eroeffnet = true
		z.ingo.global_position = Vector3(s * 3.5, 1.0, -19.0)
		var e := await _klicke(z, Vector3(s * 8.1, B, -19.5), 60.0)
		lauf.pruefe(e.ingo_staender >= 5 and e.schaden >= 30.0, "Portal %.0f: Er schlägt mit dem Ständer, %d-mal, %.0f Schaden" % [s, e.ingo_staender, e.schaden])
		lauf.pruefe(e.weit < 7.65, "Er selbst bleibt auf der Bühne: %.2f" % e.weit)
		await Zonenlauf.weg(z, lauf)
		z = await Zonenlauf.neu(lauf, 4)
		z.starte_boss("ingo", 1)
		z.ingo.global_position = Vector3(s * 3.5, 1.0, -19.0)
		for ort: Vector3 in [Vector3(s * 10.35, B, -19.5), Vector3(s * 11.0, B, -19.5), Vector3(0.6, O, -13.0)]:
			var vorher: float = z.ingo.leben
			e = await _klicke(z, ort, 20.0)
			lauf.pruefe(z.ingo.leben == vorher and e.ingo_platte >= 3, "%s: %d Platten, aus der Deckung verliert er kein Leben: %.0f" % [ort, e.ingo_platte, vorher - z.ingo.leben])
		await Zonenlauf.weg(z, lauf)


const RAEUME := [["Hauptbühne", BuehnenPlan.HAUPT, 1.0], ["Seitenbühne Ost", BuehnenPlan.OST, 1.0], ["Seitenbühne West", BuehnenPlan.WEST, 1.0], ["Unterbühne", BuehnenPlan.KELLER, -1.6], ["Lichtbrücke", BuehnenPlan.BRUECKE, 4.8]]


## Was im Weg steht, hält ihn auch auf, und außer dem Kampfplatz ist nirgends mehr als 5 × 5 m leer.
func test_moebel_und_leere() -> void:
	var z := await Zonenlauf.neu(lauf, 4)
	z.ingo.global_position = Vector3(0, B, -14)
	await Arena.warte(lauf, 0.2)
	z.get_node("Buehne_unten").visible = true
	z.set_physics_process(false)
	z.set_process(false)
	var messer: RefCounted = load("res://tests/test_club_leere.gd").new()
	var welt := z.get_world_3d().direct_space_state
	var kugel := SphereShape3D.new()
	# Fistus selbst ist 0,35 m dick, Stoff an der Wand darf ihn streifen
	kugel.radius = 0.42
	var frage := PhysicsShapeQueryParameters3D.new()
	frage.shape = kugel
	frage.collision_mask = Kaempfer.EBENE_WELT | ClubAnbauten.EBENE_FISTUS_SPERRE
	for r: Array in RAEUME:
		var voll: Dictionary = messer._raster(z, r[2])
		var q: Array = messer._groesstes_quadrat(r[1], voll, [BuehnenPlan.KAMPF] as Array[Rect2])
		lauf.pruefe(q[0] < 5.0, "%s: %.2f m leeres Quadrat ab %s" % [r[0], q[0], q[1]])
		var hohl := []
		for feld: Vector2i in voll:
			var p: Vector2 = (Vector2(feld) + Vector2(0.5, 0.5)) * messer.RASTER
			# Treppen steigt er hinauf, und auf der Brücke hängen nur Kabel
			if p.distance_to(Vector2(0, -18.4)) < 0.4 and r[2] < 0.0:
				# Hier hängt nur die Glühbirne über ihm
				continue
			if not r[1].grow(-0.45).has_point(p) or r[2] > 2.0 or r[2] == 1.0 and absf(p.x) > 11.4 and p.y > BuehnenPlan.AUF_VON:
				continue
			frage.transform.origin = Vector3(p.x, r[2] + 0.65, p.y)
			if welt.intersect_shape(frage, 1).is_empty():
				hohl.append(p)
		lauf.pruefe(hohl.is_empty(), "%s: %d Stellen, durch die er hindurchläuft: %s" % [r[0], hohl.size(), hohl])
	await Zonenlauf.weg(z, lauf)


## Er stellt sich an den Rand und tut nichts. Der Durst holt ihn, danach geht es am Start mit Bier weiter.
func test_troedeln() -> void:
	for wo: Array in [["Brücke", Vector3(3, O, -13)], ["Unterbühne", Vector3(0, U, -18.4)], ["Seitenbühne Ost", Vector3(9.2, B, -14)], ["Seitenbühne West", Vector3(-9.2, B, -17)]]:
		var z := await Zonenlauf.neu(lauf, 4)
		Spiel.speichere()
		Spiel.koerper.steht_still = false
		Spiel.fistus.global_position = wo[1]
		var t := 0
		while t < 36000 and not Spiel.szene is Niederlage:
			t += 1
			await lauf.physics_frame
		lauf.pruefe(Spiel.fistus.global_position.distance_to(wo[1]) < 4.0, "%s: Er steckt nirgends drin: %s" % [wo[0], Spiel.fistus.global_position.snappedf(0.1)])
		if Spiel.szene is Niederlage:
			await _geht_weiter(z, "%s, nach %.0f s" % [wo[0], t / 60.0])
		else:
			lauf.pruefe(z.wegziel().is_finite(), "%s: Nach zehn Minuten geht es immer noch weiter" % wo[0])
			await Zonenlauf.weg(z, lauf)


## Alles ausgetrunken: Es kommt neues Bier, im Kampf wie im Trip, auch wenn er schon zittert.
func test_kasten_leer() -> void:
	for im_trip: bool in [false, true]:
		var z := await Zonenlauf.neu(lauf, 4)
		Spiel.stand.dauerhaft.angriffe.append("raserei")
		Spiel.fistus.schutz_zeit = 9999.0
		z.starte_boss("ingo", 2)
		if im_trip:
			await _in_den_trip(z)
		for i: Kaempfer in [z.ingo] + (z.trip.ingos if im_trip else []):
			i.set_physics_process(false)
		Spiel.fistus.global_position = Vector3(6.3, B, -17.3)
		Spiel.fistus.schaue_an(Vector3(7.35, 1.2, -17.3))
		var volle := func() -> Array: return lauf.get_nodes_in_group("benutzbar").filter(func(n: Node) -> bool: return n is Vorrat.Stueck and not n.is_queued_for_deletion() and BuehnenPlan.auf_der_buehne(n.global_position))
		for s: Vorrat.Stueck in volle.call():
			s.vorrat.entnimm(s)
		Spiel.koerper.steht_still = false
		Spiel.koerper.pegel = 0.0
		await lauf.process_frame
		await lauf.process_frame
		lauf.pruefe(await _bis(func() -> bool: return not volle.call().is_empty(), 60.0), "%s: Neues Bier auf der Bühne" % ("Trip" if im_trip else "Kampf"))
		lauf.pruefe(Spiel.szene == null, "Vorher verliert er nicht")
		await Zonenlauf.weg(z, lauf)


func _in_den_trip(z: Zone) -> void:
	_hau(z.ingo, 5000.0)
	await _bis(func() -> bool: return Spiel.szene is Uebergang, 1.0)
	Spiel.szene.ende()
	lauf.pruefe(await _bis(func() -> bool: return z.trip.teil == Trip.Teil.KAMPF, 9.0), "Der Trip läuft")


## Nach der Niederlage lädt das Spiel selbst: neuer Kampf von vorn, volles Leben, Bier ums Eck.
func _geht_weiter(z: Zone, name_: String) -> void:
	lauf.pruefe(Spiel.szene is Niederlage and Spiel.szene._kulisse.art == "haende", "%s: verloren, die Menge trägt ihn hinaus" % name_)
	lauf.pruefe(await _bis(func() -> bool: return Spiel.laedt, 14.0), "%s: Danach wird geladen" % name_)
	var alt := z.get_instance_id()
	z.queue_free()
	await _bis(func() -> bool: return not Spiel.laedt and Spiel.zone != null and Spiel.zone.get_instance_id() != alt and Spiel.fistus != null, 60.0)
	var neu := Spiel.zone
	await Zonenlauf.szene_vorbei(lauf)
	await Arena.warte(lauf, 0.3)
	lauf.pruefe(neu != null and neu.nummer == 4 and Spiel.koerper.leben == 100.0 and Spiel.koerper.pegel > 20.0, "%s: Wieder auf der Bühne, Leben %.0f, Pegel %.0f" % [name_, Spiel.koerper.leben, Spiel.koerper.pegel])
	if neu == null or neu.nummer != 4:
		return
	var f := Spiel.fistus
	# Seit 0.2.9 gibt es vor dem Trip einen Zwischenspeicher
	var im_trip := name_ == "Trip"
	lauf.pruefe(f.global_position.distance_to(TRIP_START if im_trip else neu.start) < 0.6 and not lauf.root.disable_3d and f.kamera.current, "%s: Am Start, mit Bild: %s" % [name_, f.global_position.snappedf(0.1)])
	var bier := INF
	for n in lauf.get_nodes_in_group("benutzbar"):
		if n is Vorrat.Stueck and n.sache.art == "flasche_braun":
			bier = minf(bier, n.global_position.distance_to(f.global_position))
	lauf.pruefe(bier < 4.5, "%s: Bier nach %.1f m" % [name_, bier])
	if im_trip:
		lauf.pruefe(neu.ingo.phase == 3 and await _bis(func() -> bool: return neu.trip != null and neu.trip.teil == Trip.Teil.KAMPF, 12.0), "Trip: Es geht direkt davor weiter")
		lauf.pruefe(neu.trip.wut < 5.0 and is_equal_approx(neu.trip.ingos.size(), 3), "Trip: Er beginnt von vorn")
		await Zonenlauf.weg(neu, lauf)
		return
	lauf.pruefe(neu.ingo.phase == 1 and neu.ingo.leben == 2000.0 and neu.trip == null and neu.pult.rest() == 8, "%s: Udo fängt von vorn an" % name_)
	f.schutz_zeit = 999.0
	f.global_position = Vector3(5.0, B, -19.0)
	lauf.pruefe(neu.wegziel().is_finite() and await _bis(func() -> bool: return neu.ingo.kampf_laeuft, 8.0), "%s: Der Kampf beginnt wieder" % name_)
	await Zonenlauf.weg(neu, lauf)


## Verlieren in Phase 1, in Phase 2 und mitten im Trip
func test_verlieren() -> void:
	for teil in [1, 2, 3]:
		var z := await Zonenlauf.neu(lauf, 4)
		Spiel.stand.dauerhaft.angriffe.append("raserei")
		Spiel.speichere()
		Spiel.fistus.schutz_zeit = 999.0
		z.starte_boss("ingo", mini(teil, 2))
		if teil == 3:
			await _in_den_trip(z)
		await Arena.warte(lauf, 0.5)
		var vorher: int = Spiel.stand.dauerhaft.niederlagen.get("ingo", 0)
		Spiel.koerper.nimm_schaden(9999.0, false)
		var name_: String = ["Phase 1", "Phase 2", "Trip"][teil - 1]
		await _bis(func() -> bool: return Spiel.szene is Niederlage, 8.0)
		lauf.pruefe(Spiel.stand.dauerhaft.niederlagen.get("ingo", 0) == vorher + 1, "%s: Die Niederlage zählt gegen Udo" % name_)
		await _geht_weiter(z, name_)
