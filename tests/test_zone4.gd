extends RefCounted
## Bühne: Ingos drei Phasen, Pult, Platten, Turm, der Trip und das Ende (L-ZONE-04, L-ZONE-11)

var lauf: SceneTree


func _hau(k: Kaempfer, schaden: float, schwer := false) -> void:
	var t := Treffer.neu(Spiel.fistus, "tritt" if schwer else "leicht", schaden)
	t.schwer = schwer
	k.nimm_treffer(t)


func _bis(frage: Callable, sekunden: float) -> bool:
	for i in int(sekunden * 60.0):
		if frage.call():
			return true
		await lauf.physics_frame
	return frage.call()


## Bühne im Kampf, Fistus verträgt alles
func _buehne(phase := 1) -> Zone:
	var z := await Zonenlauf.neu(lauf, 4)
	Spiel.stand.dauerhaft.angriffe.append("raserei")
	Spiel.fistus.schutz_zeit = 999.0
	z.starte_boss("ingo", 1)
	if phase == 2:
		_hau(z.ingo, 901.0)
		await Arena.warte(lauf, 1.1)
	return z


## Menge, Kante und die vier Bier neben dem Aufgang (L-ZONE-11)
func test_aufbau() -> void:
	var z := await Zonenlauf.neu(lauf, 4)
	var bier := lauf.get_nodes_in_group("benutzbar").filter(func(n: Node) -> bool: return n is Vorrat.Stueck and n.sache.art == "flasche_braun" and n.global_position.distance_to(z.start) < 3.0)
	lauf.pruefe(bier.size() == 4, "Vier Bier am Aufgang: %d" % bier.size())
	lauf.pruefe(not z.ingo.kampf_laeuft, "Erst redet Detlef")
	lauf.pruefe(await _bis(func() -> bool: return z.ingo.kampf_laeuft, 3.5), "Nach 3 s geht es los")
	var f := Spiel.fistus
	f.global_position = Vector3(1, z.start.y, -12.6)
	await Arena.warte(lauf, 0.8)
	lauf.pruefe(f.global_position.z < -13.5 and f.global_position.y > 0.9, "Die Menge schubst ihn zurück: %.1f" % f.global_position.z)
	await Zonenlauf.weg(z, lauf)


## Mikrofonständer, Pose nach jedem dritten Schlag, danach ist er offen
func test_phase_1() -> void:
	var z := await _buehne()
	var i: Ingo = z.ingo
	lauf.pruefe(i.leben == 2000.0 and i.kerben == [1100.0, 1.0], "2.000 Leben, Kerbe bei 1.100")
	lauf.pruefe(i.waehle_angriff(2.0) == "ingo_platte", "Der Kampf beginnt mit einer Platte")
	i._eroeffnet = true
	lauf.pruefe(i.waehle_angriff(4.9) == "ingo_staender" and i.waehle_angriff(5.0) == "ingo_platte", "Platten ab 5 m")
	for n in 3:
		lauf.pruefe(i.pose_zeit <= 0.0, "Vor dem dritten Schlag keine Pose")
		i.triff("ingo_staender")
	lauf.pruefe(is_equal_approx(i.pose_zeit, 2.5) and i.offen_zeit >= 2.5, "Nach dem dritten posiert er 2,5 s und ist offen")
	var vorher := i.leben
	_hau(i, 100.0)
	lauf.pruefe(vorher - i.leben > 100.0, "Offen nimmt er mehr Schaden: %.0f" % (vorher - i.leben))
	_hau(i, 5000.0)
	lauf.pruefe(i.leben == 1100.0 and i.phase == 2, "Nichts überspringt die Kerbe")
	await Zonenlauf.weg(z, lauf)


## Ein leichter Schlag im richtigen Moment schickt die Platte zurück
func test_platte() -> void:
	var z := await _buehne()
	var i: Ingo = z.ingo
	var f := Spiel.fistus
	i.set_physics_process(false)
	i.global_position = Vector3(-4, 1, -15)
	f.global_position = Vector3(3, 1.02, -15)
	f.schaue_an(i.mitte())
	await Arena.warte(lauf, 0.05)
	i.triff("ingo_platte")
	var platte: Platte = z.get_children().filter(func(n: Node) -> bool: return n is Platte)[0]
	lauf.pruefe(await _bis(func() -> bool: return not is_instance_valid(platte) or platte.global_position.distance_to(f.mitte()) < 2.4, 2.0) and is_instance_valid(platte), "Die Platte fliegt auf Fistus zu")
	await Arena.tippe(lauf, "schlagen")
	lauf.pruefe(await _bis(func() -> bool: return i.leben < 2000.0, 2.0), "Zurückgehauen trifft sie Detlef")
	lauf.pruefe(is_equal_approx(2000.0 - i.leben, 25.0), "25 Schaden: %.1f" % (2000.0 - i.leben))
	i.triff("ingo_platte")
	lauf.pruefe(await _bis(func() -> bool: return lauf.get_nodes_in_group("platten").size() > 0, 3.0), "Platten bleiben am Boden liegen")
	await Zonenlauf.weg(z, lauf)


## Alle 15 s bedient er sich. Ein Treffer unterbricht ihn, Fistus darf ihm alles wegnehmen.
func test_pult() -> void:
	var z := await _buehne(2)
	var i: Ingo = z.ingo
	lauf.pruefe(i.phase == 2 and z.pult.rest() == 8, "Acht Portionen auf dem Pult")
	Spiel.fistus.global_position = Vector3(6.4, 1.02, -17.5)
	i._pult_in = 0.0
	lauf.pruefe(await _bis(func() -> bool: return i._nimmt > 0.0, 8.0), "Er läuft zum Pult")
	_hau(i, 10.0)
	lauf.pruefe(i._nimmt < 0.0 and z.pult.rest() == 8 and i.wirkung == "", "Ein Treffer unterbricht ihn")
	i.wechsel_zeit = 0.0
	i._pult_in = 0.0
	lauf.pruefe(await _bis(func() -> bool: return z.pult.rest() == 7, 12.0), "Beim nächsten Mal klappt es")
	lauf.pruefe(i.wirkung != "", "Und es wirkt: " + i.wirkung)
	i.wirkung = ""
	var normal := i.kampftempo()
	i.wirke("kokain")
	lauf.pruefe(is_equal_approx(i.kampftempo(), normal * 1.6), "Kokain macht ihn 1,6-mal so schnell")
	i.wirkung = ""
	var schaden := i.baue_treffer("ingo_staender").schaden
	i.wirke("schnaps")
	lauf.pruefe(is_equal_approx(i.baue_treffer("ingo_staender").schaden, schaden * 1.3), "Schnaps gibt 1,3-fachen Schaden")
	i.wirkung = ""
	var pegel := Spiel.koerper.pegel
	z.pult._an_fistus(z.pult.portionen[0])
	lauf.pruefe(await _bis(func() -> bool: return z.pult.rest() == 6, 4.0), "Fistus nimmt ihm etwas weg")
	lauf.pruefe(await _bis(func() -> bool: return Spiel.koerper.pegel > pegel, 2.0), "Und es wirkt bei ihm")
	while z.pult.rest() > 0:
		z.pult.nimm_eine()
	lauf.pruefe(is_equal_approx(i.baue_treffer("ingo_staender").schaden, schaden * 0.6) and is_equal_approx(i.kampftempo(), normal * 0.8), "Nüchtern ist er schwächer und langsamer")
	await Zonenlauf.weg(z, lauf)


## Fünf Tritte, dann wartet der Turm auf Ingo. Nur einer fällt.
func test_turm() -> void:
	var z := await _buehne()
	var i: Ingo = z.ingo
	i.set_physics_process(false)
	i.global_position = Vector3(3, 1, -15)
	Spiel.fistus.global_position = Vector3(6.4, 1.02, -17.5)
	var t: Turm = z.tuerme[0]
	for n in 5:
		t.nimm_treffer(Treffer.neu(Spiel.fistus, "tritt", 12.0))
	await Arena.warte(lauf, 0.3)
	lauf.pruefe(t.wackelt and not t.kaputt and i.leben == 2000.0, "Er wackelt, bis Detlef nah genug ist")
	i.global_position = Vector3(-4, 1, -15)
	lauf.pruefe(await _bis(func() -> bool: return i.leben < 2000.0, 2.0), "Unter 4 m kippt er auf ihn")
	lauf.pruefe(is_equal_approx(2000.0 - i.leben, 200.0), "200 Schaden: %.0f" % (2000.0 - i.leben))
	lauf.pruefe(Spiel.koerper.leben == 100.0, "Fistus stand nicht darunter")
	var zwei: Turm = z.tuerme[1]
	i.global_position = Vector3(5, 1, -15)
	for n in 6:
		zwei.nimm_treffer(Treffer.neu(Spiel.fistus, "tritt", 12.0))
	await Arena.warte(lauf, 1.0)
	lauf.pruefe(not zwei.kaputt and is_equal_approx(i.leben, 1800.0), "Der zweite fällt nicht")
	await Zonenlauf.weg(z, lauf)


## L-ZONE-04: Ist Ingo besiegt, folgt das Ende bis zur Statistik.
func test_trip_und_ende() -> void:
	var z := await _buehne(2)
	var i: Ingo = z.ingo
	_hau(i, 5000.0)
	lauf.pruefe(i.phase == 3 and i.unverwundbar and z.trip != null, "Bei 1 Leben beginnt der Trip")
	lauf.pruefe(await _bis(func() -> bool: return z.trip.teil == Trip.Teil.KAMPF, 8.0), "Nach 6 s stehen da drei Detlefs")
	lauf.pruefe(z.trip.ingos.size() == 3 and z.trip.ingos.filter(func(n: TripIngo) -> bool: return n.echt).size() == 1, "Zwei falsche, ein echter")
	lauf.pruefe(Spiel.koerper.stufe() == 4, "Der Trip bringt Stufe 4")
	var falsch: TripIngo = z.trip.ingos[0]
	_hau(falsch, 8.0)
	lauf.pruefe(not falsch.visible, "Ein falscher zerplatzt")
	lauf.pruefe(await _bis(func() -> bool: return falsch.visible, 6.5), "Nach 6 s ist er wieder da")
	var wut: float = z.trip.wut
	for n in 20:
		_hau(z.trip.echter(), 8.0)
	await Arena.warte(lauf, 5.0)
	lauf.pruefe(absf(z.trip.wut - wut - 10.0) < 0.5, "Wut steigt höchstens um 2 je Sekunde: %.1f in 5 s" % (z.trip.wut - wut))
	lauf.pruefe(is_equal_approx(i.anteil(), z.trip.wut / 100.0), "Die Leiste zeigt die Wut")
	z.trip.wut = 99.9
	lauf.pruefe(await _bis(func() -> bool: return z.trip.teil == Trip.Teil.WARTET, 1.0), "Bei 100 wartet alles auf die Raserei")
	await Arena.tippe(lauf, "raserei", 0.2)
	lauf.pruefe(await _bis(func() -> bool: return i.liegt, 6.0) and z.trip == null, "Nach der Raserei liegt Detlef")
	lauf.pruefe(z.gegner_name() == "", "Der Kampf ist vorbei")
	lauf.pruefe(await _bis(func() -> bool: return Spiel.szene is Auflegen, 6.0), "Fistus legt sein Lied auf")
	Spiel.szene.ende()
	await Arena.warte(lauf, 0.1)
	lauf.pruefe(z.party != null and z.raum.ingo_schild.text == Texte.text("schild.ende"), "Das Schild heißt um, die Party läuft")
	var f := Spiel.fistus
	var ort := f.global_position
	var leben := Spiel.koerper.leben
	f.schutz_zeit = 0.0
	Input.action_press("vor")
	await Arena.warte(lauf, 1.0)
	Input.action_release("vor")
	lauf.pruefe(f.global_position.distance_to(ort) > 1.0, "Fistus kann gehen")
	await Arena.tippe(lauf, "ausweichen", 0.3)
	Input.action_press("ausweichen")
	await Arena.warte(lauf, 0.1)
	lauf.pruefe(z.party.tanzt and Spiel.koerper.leben == leben, "Und tanzen")
	Input.action_release("ausweichen")
	Spiel.speichere()
	lauf.pruefe(FileAccess.file_exists(Spiel.ordner + "spielstand.json"), "Noch gibt es einen Spielstand")
	z.party.rest = 0.0
	lauf.pruefe(await _bis(func() -> bool: return Spiel.szene is Endabrechnung, 1.0), "Dann kommt die Statistik")
	Spiel.loesche_stand()
	lauf.pruefe(not Spiel.lies_stand() and not Spiel.stand_veraltet(), "Danach gibt es nur noch „Neu anfangen“")
	# Der echte Ablauf wechselt jetzt ins Menü, das prüfen die Selbstläufe
	Spiel.laedt = true
	Spiel.szene.ende()
	await lauf.process_frame
	Spiel.laedt = false
	lauf.paused = false
	await Zonenlauf.weg(z, lauf)


## Läuft mit 5 m/s stur geradeaus und sagt, wo er landet
func _renne(f: Fistus, von: Vector3, hin: Vector3, bilder := 90) -> Vector3:
	f.global_position = von + Vector3.UP * 0.05
	for i in bilder:
		await lauf.physics_frame
		f.velocity = hin * 5.0 + Vector3(0, -1, 0)
		f.move_and_slide()
	return f.global_position


## Auf der Bühne sind alle Türen des Clubraums zu. Zur Schlussparty gehen Klos, Raucherhof, Spielecke und Stahltür auf,
## Kühlraum, Leergut und Eingang bleiben zu, und Fistus kommt nirgends aus der Welt.
func test_neuer_raum() -> void:
	var z := await Zonenlauf.neu(lauf, 4)
	var karte := z.get_world_3d().navigation_map
	var f := Spiel.fistus
	f.set_physics_process(false)
	var tueren := [Vector3(-14, 0, -9), Vector3(-14, 0, 4.6), Vector3(14, 0, 0), Vector3(3, 0, 11.2), Vector3(-3, 0, 11.2), Vector3(-12, 0, 11.2), Vector3(14, 0, 9), Vector3(0, 0, -11), Vector3(13.8, ClubAnbauten.OBEN, 10)]
	for r: Vector3 in tueren:
		var p := await _renne(f, r, Vector3(signf(r.x), 0, 0) if absf(r.x) > 13.0 else Vector3(0, 0, signf(r.z)))
		lauf.pruefe(absf(p.x) < 15.1 and p.z < 12.9 and p.z > -12.6 and p.y > -0.1, "Vor der Party von %s geradeaus: Er steht bei %s" % [r, p.snappedf(0.1)])
	f.set_physics_process(true)
	z.beginne_party()
	await Arena.warte(lauf, 0.3)
	lauf.pruefe(z.party != null and f.global_position.y < 0.1, "Die Party beginnt auf der Tanzfläche")
	# Zu Bar, Chill-Ecke, Eingang und Bierpong kommt er zu Fuß
	for o: Vector3 in [Vector3(9.4, 0, 6), Vector3(-9, 0, 5.8), Vector3(-9, 0, -8), Vector3(0, 0, 8.6), Vector3(12, 0, -4)]:
		var weg := NavigationServer3D.map_get_path(karte, f.global_position, o, true)
		lauf.pruefe(not weg.is_empty() and weg[-1].distance_to(o) < 1.2, "Zu Fuß nach %s, Ende %s" % [o, weg[-1] if not weg.is_empty() else "nirgends"])
	f.set_physics_process(false)
	z.party.set_physics_process(false)
	# Was offen ist: hinein, bis er im Raum steht
	for t: Array in [["Klos", Vector3(4, 0, 11), Vector3(0, 0, 1), ClubAnbauten.KLOS], ["Spielecke", Vector3(-3, 0, 11), Vector3(0, 0, 1), ClubAnbauten.SPIEL], ["Raucherhof", Vector3(14, 0, 0), Vector3(1, 0, 0), ClubAnbauten.HOF],
			["Gasse", Vector3(8.2, 0, 16.8), Vector3(1, 0, 0), ClubAnbauten.GASSE], ["Stahltür", Vector3(13.8, ClubAnbauten.OBEN, 10), Vector3(1, 0, 0), ClubAnbauten.PODEST]]:
		var p := await _renne(f, t[1], t[2], 40)
		lauf.pruefe(t[3].grow(0.2).has_point(Vector2(p.x, p.z)) and p.y > t[1].y - 0.2, "%s ist offen: Er steht bei %s" % [t[0], p.snappedf(0.1)])
	# Und was zu ist, bleibt zu: Kühlraum, Leergut, Eingang, Bühne, Mauern von Hof und Gasse, das Tor zur Straße
	for r: Array in [[Vector3(-14, 0, -9), Vector3(-1, 0, 0)], [Vector3(-14, 0, 4.6), Vector3(-1, 0, 0)], [Vector3(-12, 0, 11.2), Vector3(0, 0, 1)], [Vector3(0, 0, -11), Vector3(0, 0, -1)], [Vector3(27, 0, 1.0), Vector3(1, 0, 0)], [Vector3(19, 0, -4.8), Vector3(0, 0, -1)],
			[Vector3(20, 0, 10), Vector3(0, 0, 1)], [Vector3(13, 0, 18.6), Vector3(0, 0, 1)], [Vector3(17, 0, 13.4), Vector3(1, 0, 0)], [Vector3(-8, 0, 18), Vector3(0, 0, 1)], [Vector3(2, 0, 18), Vector3(0, 0, 1)], [Vector3(16, ClubAnbauten.OBEN, 9.6), Vector3(1, 0, 0)]]:
		var p := await _renne(f, r[0], r[1])
		var drin := [Rect2(-15.1, -12.6, 30.2, 25.6), ClubAnbauten.KLOS, ClubAnbauten.SPIEL, ClubAnbauten.GASSE, ClubAnbauten.HOF].any(func(q: Rect2) -> bool: return q.grow(0.1).has_point(Vector2(p.x, p.z)))
		lauf.pruefe(drin and p.y > -0.1, "Party, von %s geradeaus: Er steht bei %s" % [r[0], p.snappedf(0.1)])
	f.set_physics_process(true)
	await Zonenlauf.weg(z, lauf)


## Auch neben der Tanzfläche wird gefeiert, niemand steht in Möbeln oder neben seinem Doppelgänger, und die Menge macht Platz
func test_fest() -> void:
	var z := await Zonenlauf.neu(lauf, 4)
	z.beginne_party()
	await Arena.warte(lauf, 0.3)
	var fest: ClubFest = z.fest
	# Er selbst tanzt mit, statt auf der Bühne stehen zu bleiben
	var er := Spiel.fistus.figur.skelett.global_position
	lauf.pruefe(er.distance_to(Spiel.fistus.global_position) < 0.5 and z.party._kamera.cull_mask == Aussehen.AUSSEN, "Fistus ist im Bild: %s" % er)
	for g: String in ["bar", "bierpong", "buffet", "eingang", "tische", "chill", "ost", "empore", "spiel", "klos", "hof"]:
		lauf.pruefe(fest.leute.get(g, []).size() >= 2, "%s: %d feiern" % [g, fest.leute.get(g, []).size()])
	var raum_ := z.get_world_3d().direct_space_state
	var alle: Array[Figur] = fest._alle
	var form := SphereShape3D.new()
	form.radius = 0.16
	for i in alle.size():
		var frage := PhysicsShapeQueryParameters3D.new()
		frage.shape = form
		frage.transform.origin = alle[i].global_position + Vector3.UP * 0.9
		frage.collision_mask = Kaempfer.EBENE_WELT
		var eng := raum_.intersect_shape(frage).filter(func(t: Dictionary) -> bool: return t.collider.get_parent() != fest and not "bank" in str(t.collider.get("kennung")))
		lauf.pruefe(eng.is_empty(), "%s bei %s steckt in %s" % [alle[i].get_meta("modell"), alle[i].global_position.snappedf(0.1), eng.map(func(t: Dictionary) -> String: return "%s %s" % [t.collider.name, t.collider.global_position])])
		for j in i:
			lauf.pruefe(alle[i].get_meta("modell") != alle[j].get_meta("modell") or alle[i].global_position.distance_to(alle[j].global_position) > 6.0, "%s steht nicht neben sich selbst: %s, %s" % [alle[i].get_meta("modell"), alle[i].global_position, alle[j].global_position])
	lauf.pruefe(not ClubFest.LEUTE.any(func(m: String) -> bool: return m in Menge.VORBILDER), "Und keiner kommt in der dichten Menge vor")
	# Wer mitten in die Menge läuft, steckt in niemandem
	for m: Menge in [z.menge, fest.rand]:
		while m.laeuft_gerade():
			await lauf.process_frame
		Spiel.fistus.global_position = m.ort(3) * Vector3(1, 0, 1) + Vector3(0.2, 0.02, 0)
		await Arena.warte(lauf, 0.1)
		var wo: Vector3 = Spiel.fistus.global_position * Vector3(1, 0, 1)
		var nah := INF
		for l in m._lagen:
			nah = minf(nah, (l.origin * Vector3(1, 0, 1)).distance_to(wo))
		lauf.pruefe(nah > ClubFest.PLATZ - 0.15, "Die Menge tritt zur Seite: %.2f m" % nah)
	# Auf den Klos bleibt die Kamera im Raum
	Spiel.fistus.global_position = Vector3(6.5, 0.02, 15.2)
	for i in 8:
		z.party._dreh = TAU * i / 8.0
		await lauf.physics_frame
		await lauf.physics_frame
		var k: Vector3 = z.party._kamera.global_position
		lauf.pruefe(Rect2(-1, 11.8, 10, 8.3).has_point(Vector2(k.x, k.z)), "Kamera in Richtung %d: %s" % [i * 45, k.snappedf(0.1)])
	await Zonenlauf.weg(z, lauf)
