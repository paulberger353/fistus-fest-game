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
	var bier := lauf.get_nodes_in_group("benutzbar").filter(func(n: Node) -> bool: return n is Vorrat.Stueck and n.sache.art == "flasche_braun" and n.global_position.distance_to(z.start) < 4.5 and BuehnenPlan.auf_der_buehne(n.global_position))
	lauf.pruefe(bier.size() == 4, "Vier Bier am Aufgang: %d" % bier.size())
	lauf.pruefe(not z.ingo.kampf_laeuft, "Erst redet Udo")
	await Arena.warte(lauf, 4.0)
	lauf.pruefe(not z.ingo.kampf_laeuft, "An der Seite hat Fistus seine Ruhe")
	Spiel.fistus.global_position = Vector3(6.6, 1.02, -19.5)
	lauf.pruefe(await _bis(func() -> bool: return z.ingo.kampf_laeuft, 3.5), "Nach 3 s geht es los")
	var f := Spiel.fistus
	f.global_position = Vector3(1, z.start.y, -12.6)
	await Arena.warte(lauf, 0.8)
	lauf.pruefe(f.global_position.z < -13.5 and f.global_position.y > 0.9, "Die Menge schubst ihn zurück: %.1f" % f.global_position.z)
	await Zonenlauf.weg(z, lauf)


## L-BOSS-06: Mikrofonständer, Pose nach jedem dritten Schlag, danach ist er offen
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


## L-BOSS-06: Ein leichter Schlag im richtigen Moment schickt die Platte zurück
func test_platte() -> void:
	# Mit leerer Hand und mit einer Schlagwaffe
	for hand: String in ["", "gitarre"]:
		var z := await _buehne()
		var i: Ingo = z.ingo
		var f := Spiel.fistus
		i.set_physics_process(false)
		i.global_position = Vector3(-4, 1, -15)
		f.global_position = Vector3(3, 1.02, -15)
		f.schaue_an(i.mitte())
		Spiel.hand = null if hand.is_empty() else Sache.neu(hand)
		await Arena.warte(lauf, 0.05)
		i.triff("ingo_platte")
		var platte: Platte = z.get_children().filter(func(n: Node) -> bool: return n is Platte)[0]
		lauf.pruefe(await _bis(func() -> bool: return not is_instance_valid(platte) or platte.global_position.distance_to(f.mitte()) < 2.4, 2.0) and is_instance_valid(platte), "Die Platte fliegt auf Fistus zu")
		await Arena.tippe(lauf, "schlagen")
		lauf.pruefe(await _bis(func() -> bool: return i.leben < 2000.0, 2.0), "Zurückgehauen trifft sie Udo")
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


## L-BUEHNE-04: Fünf Tritte, dann wartet der Turm auf Ingo. Nur einer fällt.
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
	lauf.pruefe(t.wackelt and not t.kaputt and i.leben == 2000.0, "Er wackelt, bis Udo nah genug ist")
	var klang := AudioServer.get_bus_index("Musik")
	lauf.pruefe(not AudioServer.is_bus_effect_enabled(klang, 1), "Noch klingt die Musik voll")
	i.global_position = Vector3(-4, 1, -15)
	lauf.pruefe(await _bis(func() -> bool: return i.leben < 2000.0, 2.0), "Unter 4 m kippt er auf ihn")
	lauf.pruefe(is_equal_approx(2000.0 - i.leben, 200.0), "200 Schaden: %.0f" % (2000.0 - i.leben))
	lauf.pruefe(AudioServer.is_bus_effect_enabled(klang, 1), "Danach klingt sie blechern")
	lauf.pruefe(Spiel.koerper.leben == 100.0, "Fistus stand nicht darunter")
	var zwei: Turm = z.tuerme[1]
	i.global_position = Vector3(5, 1, -15)
	for n in 6:
		zwei.nimm_treffer(Treffer.neu(Spiel.fistus, "tritt", 12.0))
	await Arena.warte(lauf, 1.0)
	lauf.pruefe(not zwei.kaputt and is_equal_approx(i.leben, 1800.0), "Der zweite fällt nicht")
	await Zonenlauf.weg(z, lauf)


## L-BUEHNE-03: 12 s dichter Nebel. Udo schlägt dorthin, wo er Fistus zuletzt sah.
func test_nebel() -> void:
	var z := await _buehne()
	var i: Ingo = z.ingo
	var f := Spiel.fistus
	f.schutz_zeit = 0.0
	i._eroeffnet = true
	i.global_position = Vector3(-4, 1, -15.5)
	var alt := Vector3(0, 1.02, -15.5)
	f.global_position = alt
	z.nebel.nimm_treffer(Treffer.neu(f, "tritt", 12.0))
	lauf.pruefe(z.nebel.kaputt and z.nebel.dicht(), "Ein Tritt genügt")
	await Arena.warte(lauf, 0.1)
	i._blick_in = 5.0
	f.global_position = Vector3(6, 1.02, -17.4)
	var leben := Spiel.koerper.leben
	lauf.pruefe(await _bis(func() -> bool: return i.angriff == "ingo_staender", 4.0), "Er schlägt zu")
	lauf.pruefe(i.weit(i.global_position, alt) < 2.0 and i.abstand(f) > 3.0, "Und zwar dort, wo Fistus vorher stand: %.1f m daneben" % i.abstand(f))
	await _bis(func() -> bool: return i.angriff.is_empty(), 2.0)
	lauf.pruefe(Spiel.koerper.leben == leben, "Fistus trifft er dort nicht")
	i._blick_in = 0.0
	lauf.pruefe(await _bis(func() -> bool: return i.weit(i._zuletzt, f.global_position) < 0.5, 0.5), "Ab und zu erkennt er ihn wieder")
	lauf.pruefe(z.umwelt.fog_enabled and z.umwelt.fog_depth_end < 8.0, "Auf der Bühne sieht man nur noch Umrisse")
	i.set_physics_process(false)
	var rest: float = z.nebel.rest
	lauf.pruefe(rest < 12.0 and rest > 3.0, "Von zwölf Sekunden sind %.1f übrig" % rest)
	await Arena.warte(lauf, rest - 0.3)
	lauf.pruefe(z.nebel.dicht(), "Bis kurz vor Schluss bleibt er dicht")
	await Arena.warte(lauf, 0.5)
	lauf.pruefe(not z.nebel.dicht(), "Nach 12 s ist es vorbei")
	await Arena.warte(lauf, 2.0)
	lauf.pruefe(not z.umwelt.fog_enabled, "Und die Sicht ist wieder frei")
	i.set_physics_process(true)
	await Arena.warte(lauf, 0.1)
	lauf.pruefe(i._zuletzt == Vector3.INF, "Udo sieht ihn wieder")
	await Zonenlauf.weg(z, lauf)


## L-BUEHNE-03: Die Fontäne macht 25 Schaden bei beiden und schießt dorthin, wohin man sie tritt.
func test_pyro() -> void:
	var z := await _buehne()
	var i: Ingo = z.ingo
	var f := Spiel.fistus
	i.set_physics_process(false)
	var p: Pyro = z.pyro
	f.global_position = p.global_position + Vector3(-1.2, 0.02, 0)
	i.global_position = p.global_position + Vector3(4, 0, 0.2)
	await Arena.warte(lauf, 0.05)
	var taten: Array[String] = []
	var merke := func(art: String, _o: Vector3, _w: Node) -> void: taten.append(art)
	Ereignisse.schandtat.connect(merke)
	p.nimm_treffer(Treffer.neu(f, "leicht", 5.0))
	lauf.pruefe(not p.kaputt, "Ein Faustschlag reicht nicht")
	p.nimm_treffer(Treffer.neu(f, "tritt", 12.0))
	Ereignisse.schandtat.disconnect(merke)
	lauf.pruefe(p.kaputt and p.lage == Pyro.Lage.ZISCHT and taten == ["feuer"], "Ein Tritt, es zischt und zählt als Feuer legen: %s" % [taten])
	lauf.pruefe(p.richtung.dot(Vector3.RIGHT) > 0.99, "Sie kippt in Trittrichtung")
	await Arena.warte(lauf, 0.9)
	lauf.pruefe(p.lage == Pyro.Lage.ZISCHT and i.leben == 2000.0, "Eine Sekunde lang passiert nichts")
	await Arena.warte(lauf, 0.3)
	lauf.pruefe(p.lage == Pyro.Lage.BRENNT and is_equal_approx(2000.0 - i.leben, 25.0), "Udo bekommt 25: %.1f" % (2000.0 - i.leben))
	lauf.pruefe(is_equal_approx(p.weite, 8.0), "Acht Meter weit: %.1f" % p.weite)
	lauf.pruefe(Spiel.koerper.leben == 100.0, "Hinter dem Rohr passiert Fistus nichts")
	f.schutz_zeit = 0.0
	f.global_position = p.global_position + Vector3(2, 0.02, 0)
	await Arena.warte(lauf, 0.15)
	lauf.pruefe(is_equal_approx(100.0 - Spiel.koerper.leben, 25.0), "Fistus bekommt 25: %.1f" % (100.0 - Spiel.koerper.leben))
	await Arena.warte(lauf, 1.2)
	lauf.pruefe(is_equal_approx(100.0 - Spiel.koerper.leben, 25.0) and is_equal_approx(2000.0 - i.leben, 25.0), "Jeder nur einmal")
	lauf.pruefe(not p._im_strahl(p.global_position + Vector3(2, 0, 1.0)) and p._im_strahl(p.global_position + Vector3(2, 0, 0.6)), "Anderthalb Meter breit")
	lauf.pruefe(await _bis(func() -> bool: return p.lage == Pyro.Lage.AUS, 2.0), "Nach 3 s ist sie leer")
	await Zonenlauf.weg(z, lauf)


## L-BUEHNE-03, L-BOSS-07: Die Fontäne setzt Pult und Vorhang in Brand. Ohne Frühstück bleibt Udo nüchtern.
func test_pyro_zuendet() -> void:
	for ziel: String in ["djpult", "buehnenvorhang"]:
		var z := await _buehne(2)
		var i: Ingo = z.ingo
		i.set_physics_process(false)
		i.global_position = Vector3(6, 1, -14.2)
		var b: Brennbar = lauf.get_nodes_in_group("brennbar").filter(func(n: Brennbar) -> bool: return n.kennung == ziel)[0]
		var hin := Vector3(0, 0, -22) if ziel == "djpult" else Vector3(-3, 0, -23.8)
		var weg: Vector3 = (hin - z.pyro.global_position).slide(Vector3.UP).normalized()
		Spiel.fistus.global_position = z.pyro.global_position - weg + Vector3.UP * 0.02
		await Arena.warte(lauf, 0.05)
		var schaden := i.baue_treffer("ingo_staender").schaden
		z.pyro.nimm_treffer(Treffer.neu(Spiel.fistus, "tritt", 12.0))
		lauf.pruefe(await _bis(func() -> bool: return b.lage == Brennbar.Lage.BRENNT, 4.0), ziel + " brennt")
		await Arena.warte(lauf, 0.2)
		lauf.pruefe(z._brandsatz.size() == 1, "Udo merkt es")
		if ziel == "buehnenvorhang":
			lauf.pruefe(is_equal_approx(b.feuer.oben, Brennbar.LEUCHTWAND), "Er brennt über der Leuchtwand, wo man es sieht")
		if ziel == "djpult":
			lauf.pruefe(b.feuer.oben > 1.2, "Die Flammen schlagen oben heraus, nicht nur im Pult: %.2f m" % b.feuer.oben)
			lauf.pruefe(z.pult.rest() == 0 and i.nuechtern(), "Sein Frühstück ist hin")
			lauf.pruefe(is_equal_approx(i.baue_treffer("ingo_staender").schaden, schaden * 0.6), "Nur noch 0,6-facher Schaden")
		await Zonenlauf.weg(z, lauf)


## L-BUEHNE-02: Was Fistus nimmt, fehlt Udo und umgekehrt, bis nichts mehr da ist.
func test_portionen() -> void:
	var z := await _buehne(2)
	z.ingo.set_physics_process(false)
	var zahl := {}
	for p: Dictionary in z.pult.portionen:
		zahl[p.name] = zahl.get(p.name, 0) + 1
	lauf.pruefe(zahl == {"kokain": 3, "schnaps": 3, "pilze": 2}, "Drei, drei, zwei: %s" % [zahl])
	var rest := 8
	while rest > 0:
		if rest % 2 == 0:
			var p: Dictionary = z.pult.portionen[0]
			var knoten: Node = p.knoten
			await _bis(func() -> bool: return Spiel.fistus.ist_frei(), 6.0)
			z.pult._an_fistus(p)
			lauf.pruefe(await _bis(func() -> bool: return z.pult.rest() == rest - 1, 4.0), "Fistus nimmt %s" % p.name)
			await Arena.warte(lauf, 0.1)
			lauf.pruefe(not is_instance_valid(knoten), "Sie liegt nicht mehr da")
		else:
			lauf.pruefe(not z.pult.nimm_eine().is_empty() and z.pult.rest() == rest - 1, "Udo nimmt eine")
		rest -= 1
	lauf.pruefe(z.pult.nimm_eine().is_empty() and z.ingo.nuechtern(), "Dann bleibt er nüchtern")
	await Zonenlauf.weg(z, lauf)


## L-BOSS-07: Jede Droge sieht man ihm an, und jede ändert Tempo oder Treffer.
func test_wirkung_sichtbar() -> void:
	var z := await _buehne(2)
	var i: Ingo = z.ingo
	var f := Spiel.fistus
	i._pult_in = 999.0
	i.wechsel_zeit = 0.0
	i.set_physics_process(false)
	i.wirke("kokain")
	i._zeige_wirkung(0.016)
	lauf.pruefe(i._staub != null and i._staub.is_inside_tree() and i.figur.position.length() > 0.0, "Kokain: Pulver im Gesicht, er zuckt")
	lauf.pruefe(is_equal_approx(i.stimmhoehe, 1.15), "Er redet höher")
	var staub := i._staub
	i.wirke("schnaps")
	await lauf.process_frame
	await lauf.process_frame
	lauf.pruefe(i.figur.gangart == "torkeln" and i.figur.position == Vector3.ZERO and not is_instance_valid(staub), "Schnaps: Er torkelt, das Pulver ist weg")
	f.global_position = i.global_position + Vector3(1.4, 0.02, 0)
	i.look_at(f.global_position * Vector3(1, 0, 1) + Vector3.UP * i.global_position.y)
	var trifft := func() -> Array:
		var liste := []
		for n in 6:
			f.schutz_zeit = 0.0
			Spiel.koerper.leben = 100.0
			i.triff("ingo_staender")
			liste.append(Spiel.koerper.leben < 100.0)
		return liste
	lauf.pruefe(trifft.call() == [true, true, false, true, true, false], "Schnaps: Jeder dritte geht daneben")
	i.wirke("pilze")
	lauf.pruefe(trifft.call() == [true, false, true, false, true, false], "Pilze: Jeder zweite geht daneben")
	lauf.pruefe(i.zielt_auf().distance_to(f.global_position) < 0.1, "Zum ersten Schlag zielt er auf Fistus")
	i._schlaege = 1
	lauf.pruefe(i.zielt_auf().distance_to(f.global_position) > 1.0, "Zum zweiten in die Luft neben ihm")
	var gesagt: Array[String] = []
	var hoere := func(wer: Node, satz: String, _d: float) -> void:
		if wer == i:
			gesagt.append(satz)
	Ereignisse.sprechblase.connect(hoere)
	for n in 5:
		i._zeige_wirkung(1.0)
	Ereignisse.sprechblase.disconnect(hoere)
	lauf.pruefe(gesagt.size() == 1 and gesagt[0] in Texte.alle("ingo.pilze_redet"), "Pilze: Er redet mit Leuten, die nicht da sind: %s" % [gesagt])
	i.wirkung_zeit = 0.01
	i.set_physics_process(true)
	await Arena.warte(lauf, 0.1)
	lauf.pruefe(i.wirkung.is_empty() and i.stimmhoehe == 1.0, "Danach ist er wieder klar")
	await Zonenlauf.weg(z, lauf)


## L-BOSS-05: Udo redet nur in der dritten Person.
func test_dritte_person() -> void:
	var wort := RegEx.create_from_string("(?i)\\b(ich|mich|mir|mein\\w*)\\b")
	var falsch := []
	var saetze := 0
	for ab: String in Texte._abschnitte:
		if ab.begins_with("ingo."):
			for s: String in Texte.alle(ab):
				saetze += 1
				if wort.search(s):
					falsch.append(s)
	lauf.pruefe(saetze > 25 and falsch.is_empty(), "%d Sätze ohne ich, mich, mir, mein: %s" % [saetze, falsch])


## L-ZONE-04: Ist Ingo besiegt, folgt das Ende bis zur Statistik.
func test_trip_und_ende() -> void:
	var z := await _buehne(2)
	var i: Ingo = z.ingo
	_hau(i, 5000.0)
	lauf.pruefe(i.phase == 3 and i.unverwundbar and z.trip != null, "Bei 1 Leben beginnt der Trip")
	lauf.pruefe(await _bis(func() -> bool: return z.trip.teil == Trip.Teil.KAMPF, 8.0), "Nach 6 s stehen da drei Udos")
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
	lauf.pruefe(is_equal_approx(i.anteil(), 0.5 * (1.0 - z.trip.wut / 100.0)), "Die Leiste zeigt Udos Rest, er beginnt bei der Hälfte: %.2f" % i.anteil())
	z.trip.wut = 99.9
	lauf.pruefe(await _bis(func() -> bool: return z.trip.teil == Trip.Teil.WARTET, 1.0), "Bei 100 wartet alles auf die Raserei")
	# Länger als ein falscher Udo zum Wiederkommen braucht
	var wieder := false
	var platten: int = z.trip.riese.gespuckt
	for n in 60:
		await Arena.warte(lauf, 0.15)
		wieder = wieder or z.trip.ingos.any(func(t: TripIngo) -> bool: return t.visible and not t.echt)
	lauf.pruefe(not wieder and z.trip.teil == Trip.Teil.WARTET and z.trip.riese.gespuckt == platten, "Danach kommt kein Udo mehr nach, auch nicht nach 9 s")
	lauf.pruefe(z.trip.echter().angriff.is_empty(), "Der letzte schlägt nicht mehr")
	lauf.pruefe(await _bis(func() -> bool: return z.trip.teil == Trip.Teil.RASTET_AUS, 6.0), "Ohne Taste rastet er nach 12 s von selbst aus")
	lauf.pruefe(await _bis(func() -> bool: return i.liegt, 6.0) and z.trip == null, "Nach der Raserei liegt Udo")
	lauf.pruefe(await _bis(func() -> bool: return Spiel.szene is Schnitt, 1.0), "Harter Schnitt auf die normale Bühne")
	lauf.pruefe(z.gegner_name() == "", "Der Kampf ist vorbei")
	lauf.pruefe(await _bis(func() -> bool: return Spiel.szene is Auflegen, 6.0), "Fistus legt sein Lied auf")
	Spiel.szene.ende()
	lauf.pruefe(await _bis(func() -> bool: return Spiel.szene is Pultsprung, 1.0), "Er springt vom Pult in die Menge")
	Spiel.szene.ende()
	await Arena.warte(lauf, 0.1)
	lauf.pruefe(z.party != null and z.raum.ingo_schild.position.y < 2.0, "Das Schild liegt unten, die Party läuft")
	var schrift: Schmierschrift = z.get_node("Schmierschrift")
	lauf.pruefe(Texte.text("schild.ende") == "Fistus  fest" and schrift.buchstaben() == 10 and schrift.get_children().all(func(n: Node3D) -> bool: return n.is_visible_in_tree()), "„Fistus  fest“ steht an der Wand")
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
	lauf.pruefe(await _bis(func() -> bool: return z.party == null and z.freies_spiel != null, Party.FAHRT + 1.0), "Dann beginnt das freie Spiel, ohne Schnitt")
	Ende.mach_weiter(z)
	lauf.pruefe(await _bis(func() -> bool: return Spiel.szene is Schlussgag, 1.0), "Mit „Weitermachen“ kommt der Schlussgag")
	Spiel.szene.ende()
	lauf.pruefe(await _bis(func() -> bool: return Spiel.szene is Endabrechnung, 1.0), "Dann kommt die Endabrechnung")
	lauf.pruefe(Spiel.lies_stand(), "Der Spielstand bleibt, danach geht es frei weiter")
	# Der echte Ablauf lädt jetzt den Club neu, das prüfen die Selbstläufe
	Spiel.laedt = true
	Spiel.szene.ende()
	await lauf.process_frame
	Spiel.laedt = false
	lauf.paused = false
	await Zonenlauf.weg(z, lauf)


## L-BOSS-01: Auch der letzte Stich mit dem Messer schickt Bosse nur k. o. Sie bleiben liegen und stöhnen.
func test_bosse_nur_ko() -> void:
	for nummer: int in [1, 2]:
		var z := await Zonenlauf.neu(lauf, nummer)
		z.set_physics_process(false)
		Spiel.fistus.schutz_zeit = 999.0
		var bosse: Array[Boss] = []
		if nummer == 1:
			bosse = [z.kante, z.strich]
			z.kante.beginne_kampf()
		else:
			var h := Huckepack.new()
			h.position = Vector3(0, 0.02, 0)
			z.add_child(h)
			bosse = [h, z.broesel]
			for b in bosse:
				b.beginne_kampf()
		for b in bosse:
			for n in 40:
				if b.liegt:
					break
				b.wechsel_zeit = 0.0
				b.unverwundbar = false
				var t := Treffer.neu(Spiel.fistus, "messer", 9000.0)
				t.toetet = true
				t.richtung = Vector3.FORWARD
				b.nimm_treffer(t)
				await lauf.physics_frame
			lauf.pruefe(b.liegt and not b.tot, "%s liegt und lebt" % b.name_text)
		await Arena.warte(lauf, 1.5)
		for b in bosse:
			Kaempfer._stoehnende = []
			b._stoehnt_in = 0.01
			b._liege(0.02)
			lauf.pruefe(Kaempfer._stoehnende.size() == 1, "%s stöhnt" % b.name_text)
			b._liege(300.0)
			b._liege(300.0)
			lauf.pruefe(b.liegt, "%s steht nicht mehr auf" % b.name_text)
		await Zonenlauf.weg(z, lauf)


## Trip, in dem schon gekämpft wird. Die Szene davor läuft oder wird übersprungen.
func _trip(z: Zone, springen := true) -> Trip:
	_hau(z.ingo, 5000.0)
	await _bis(func() -> bool: return Spiel.szene is Uebergang, 1.0)
	if springen:
		Spiel.szene.ende()
	await _bis(func() -> bool: return z.trip.teil == Trip.Teil.KAMPF, 8.0)
	return z.trip


## Beide Köpfe sind ganz zwischen den Balken, Udos Blase hat neben Fistus Platz, und die Kamera steckt in keinem Turm.
func _pruefe_bild(s: Uebergang, turm: AABB) -> void:
	var k := s._kamera
	var g := k.get_viewport().get_visible_rect().size
	var x := []
	for f in s._figuren:
		var halb := f.skelett.global_transform * f.skelett.get_bone_global_pose(f.skelett.find_bone("Head")).origin
		var unten := k.unproject_position(halb) / g
		var oben := k.unproject_position(halb + Vector3.UP * 0.36) / g
		x.append(unten.x)
		lauf.pruefe(oben.y > Zwischenszene.BALKEN and unten.y < 1.0 - Zwischenszene.BALKEN and unten.x > 0.05 and unten.x < 0.95, "%.1f s: Der Kopf ist ganz im Bild: %s bis %s" % [s.zeit, unten.snappedf(0.01), oben.snappedf(0.01)])
	if s._teil < 2:
		lauf.pruefe(absf(x[0] - x[1]) > 0.17, "%.1f s: Neben Udos Blase bleibt Fistus frei: %.2f" % [s.zeit, absf(x[0] - x[1])])
	lauf.pruefe(not turm.grow(0.1).has_point(k.global_position), "%.1f s: Die Kamera steht frei" % s.zeit)


## L-BOSS-08: Sechs Sekunden Übergang, auch mit umgetretener Nebelmaschine und leerem Pult
func test_uebergang() -> void:
	var fenster := lauf.root.size
	lauf.root.size = Vector2i(1920, 1080)
	var z := await _buehne(2)
	z.nebel.nimm_treffer(Treffer.neu(Spiel.fistus, "tritt", 12.0))
	while z.pult.rest() > 0:
		z.pult.nimm_eine()
	_hau(z.ingo, 5000.0)
	lauf.pruefe(await _bis(func() -> bool: return Spiel.szene is Uebergang, 1.0), "Der Trip kommt auch bei leerem Pult")
	var s: Uebergang = Spiel.szene
	var d: Figur = s._figuren[0]
	var ab := d.position.x
	var clips := {}
	var bild := 0
	var turm: AABB = z.tuerme[1].global_transform * AABB(Vector3(-z.tuerme[1].groesse.x / 2.0, 0, -z.tuerme[1].groesse.z / 2.0), z.tuerme[1].groesse)
	while is_instance_valid(s) and not s.beendet and bild < 600:
		if bild % 20 == 10:
			_pruefe_bild(s, turm)
		for f in s._figuren:
			clips[f.unten.current_animation] = true
		if s._teil == 1:
			lauf.pruefe(d.position.distance_to(z.nebel.global_position) < 0.7, "Er kniet an der Maschine") if bild % 40 == 0 else null
		bild += 1
		await lauf.physics_frame
	lauf.pruefe(absf(bild / 60.0 - 6.0) < 0.3, "Sechs Sekunden: %.2f" % (bild / 60.0))
	for c: String in ["robben", "vorrat_kippen", "einatmen"]:
		lauf.pruefe(clips.has(c), "Man sieht: " + c)
	lauf.pruefe(ab < z.nebel.global_position.x - 2.5, "Er robbt fast drei Meter")
	lauf.pruefe(await _bis(func() -> bool: return z.trip.teil == Trip.Teil.KAMPF, 1.0), "Dann geht es los")
	lauf.pruefe(Spiel.stand.dauerhaft.wahnsinn >= 85.0, "Mindestens 85 Wahnsinn: %.0f" % Spiel.stand.dauerhaft.wahnsinn)
	lauf.pruefe(Spiel.fistus.sicht.visible and Spiel.fistus.kamera.current, "Fistus sieht wieder aus seinen Augen")
	await Zonenlauf.weg(z, lauf)
	lauf.root.size = fenster


## L-BOSS-08: Riesenkopf, Menge mit Fistus' Gesicht, drei Udos, und danach steht die Bühne wieder wie zuvor
func test_verwandlung() -> void:
	var z := await _buehne(2)
	var vorher := _sichtbares(z)
	var luft := [z.umwelt.background_color, z.umwelt.fog_enabled, z.umwelt.volumetric_fog_enabled]
	var trip := await _trip(z)
	var riese := trip.riese
	var hoch: float = (riese._netz.global_transform * riese._netz.get_aabb()).size.y
	lauf.pruefe(hoch > 11.0 and hoch < 14.5, "Zwölf Meter Kopf: %.1f" % hoch)
	lauf.pruefe(riese._netz.mesh.get_blend_shape_count() >= 6 and riese._netz.mesh.get_faces().size() < 45000, "Mit Gesicht, aber ohne Körper")
	var koepfe: MultiMeshInstance3D = trip.welt.get_node("Koepfe")
	lauf.pruefe(koepfe.multimesh.instance_count == z.menge.anzahl(), "Jeder in der Menge hat sein Gesicht")
	lauf.pruefe(koepfe.multimesh.mesh.get_faces().size() / 3 < 500, "Und zwar sparsam: %d Dreiecke" % (koepfe.multimesh.mesh.get_faces().size() / 3))
	await Arena.warte(lauf, 2.0)
	var fort := vorher.keys().filter(func(n: Variant) -> bool: return is_instance_valid(n) and not n.is_visible_in_tree()).size()
	lauf.pruefe(fort > vorher.size() / 2, "Die Halle ist davongeflogen: %d von %d" % [fort, vorher.size()])
	var bier := lauf.get_nodes_in_group("benutzbar").filter(func(n: Node) -> bool: return n is Vorrat.Stueck and n.sache.art == "flasche_braun" and n.global_position.distance_to(z.start) < 4.5 and BuehnenPlan.auf_der_buehne(n.global_position))
	lauf.pruefe(bier.size() == 4 and bier.all(func(n: Node3D) -> bool: return n.is_visible_in_tree()), "Der Bierkasten bleibt stehen")
	var gespuckt: int = riese.gespuckt
	var leben := Spiel.koerper.leben
	Spiel.fistus.schutz_zeit = 0.0
	for i in trip.ingos:
		i.set_physics_process(false)
	await Arena.warte(lauf, 10.2)
	lauf.pruefe(riese.gespuckt - gespuckt == 2, "Alle fünf Sekunden eine Platte: %d" % (riese.gespuckt - gespuckt))
	lauf.pruefe(Spiel.koerper.leben == leben, "Sie tut nicht weh")
	# Nur der Trip selbst, ohne die Szene danach
	trip.vorbei.disconnect(z._sieg)
	trip._schnitt()
	await Arena.warte(lauf, 0.1)
	var falsch := vorher.keys().filter(func(n: Variant) -> bool: return is_instance_valid(n) and n.is_inside_tree() and (not n.visible or not n.position.is_equal_approx(vorher[n]))).map(func(n: Node3D) -> String: return "%s %s %s %s" % [n.get_path(), n.visible, n.position, vorher[n]])
	lauf.pruefe(falsch.is_empty(), "Danach steht alles wieder da: %s" % [falsch.slice(0, 5)])
	lauf.pruefe(luft == [z.umwelt.background_color, z.umwelt.fog_enabled, z.umwelt.volumetric_fog_enabled], "Und die Luft ist wieder normal")
	await Zonenlauf.weg(z, lauf)


func _sichtbares(z: Zone) -> Dictionary:
	var alle := {}
	for n in z.raum.zone.find_children("*", "GeometryInstance3D", true, false):
		if n.is_visible_in_tree() and not n.find_parent("Schwaden") and not _beweglich(n):
			alle[n] = n.position
	return alle


func _beweglich(n: Node) -> bool:
	while n and not n is Zone:
		if n is Kaempfer or n is Fistus or n is Figur or n is Menge or n is Lichtspiel:
			return true
		n = n.get_parent()
	return false


## L-BOSS-08: Falsche tun nichts, der dritte schlägt zu, hüpft steif und zeigt immer die Vorderseite
func test_drei_udos() -> void:
	var z := await _buehne(2)
	var trip := await _trip(z)
	var f := Spiel.fistus
	f.schutz_zeit = 0.0
	for i in trip.ingos:
		i.set_physics_process(false)
	var leben := Spiel.koerper.leben
	trip.ingos[0].global_position = f.global_position + Vector3(0, 0, -1.0)
	trip.ingos[0].triff("trip_ingo")
	lauf.pruefe(Spiel.koerper.leben == leben, "Ein falscher trifft nicht")
	var echt := trip.echter()
	echt.global_position = f.global_position + Vector3(0, 0, -1.2)
	echt._huepfe(0.1)
	echt.triff("trip_ingo")
	lauf.pruefe(is_equal_approx(echt.baue_treffer("trip_ingo").schaden, 7.2) and Spiel.koerper.leben < leben - 2.0, "Der dritte macht 7,2 Schaden, der Rausch dämpft: %.1f" % (leben - Spiel.koerper.leben))
	for n in 8:
		echt.global_position = f.global_position + Vector3.FORWARD.rotated(Vector3.UP, n * TAU / 8.0) * 2.0
		echt._huepfe(0.05)
		var hin := (f.global_position - echt.global_position).normalized()
		lauf.pruefe((-echt.global_basis.z).dot(hin) > 0.99, "Immer die Vorderseite, Richtung %d" % n)
	echt.figur.laufe(3.0)
	lauf.pruefe(echt.figur.unten.current_animation.begins_with("pose_starr"), "Auch beim Laufen steif: " + echt.figur.unten.current_animation)
	for n in 30:
		_hau(echt, 500.0)
	lauf.pruefe(echt.visible and not echt.liegt, "Er hält alles aus")
	await Zonenlauf.weg(z, lauf)


## L-BOSS-09: Ohne Treffer 100 s, mit Dauertreffern 50 s, und bis dahin haben Krawatte und Blondie fünfmal gestritten
func test_wut_dauer() -> void:
	var z := await _buehne(2)
	var trip := await _trip(z)
	trip.set_physics_process(false)
	trip.riese.set_physics_process(false)
	var saetze: Array[String] = []
	Ereignisse.blondie.connect(func(t: String, _d: float) -> void: saetze.append("B:" + t))
	Ereignisse.krawatte_schreit.connect(func(t: String, _d: float) -> void: saetze.append("K:" + t))
	for treffer: bool in [true, false]:
		trip.wut = 0.0
		trip._offen = 0.0
		trip.teil = Trip.Teil.KAMPF
		var bilder := 0
		while trip.teil == Trip.Teil.KAMPF and bilder < 9000:
			if treffer:
				trip._bei_treffer(true)
			trip._physics_process(1.0 / 60.0)
			bilder += 1
		var dauer := bilder / 60.0
		lauf.pruefe(absf(dauer - (50.0 if treffer else 100.0)) < 0.5, "%s Treffer voll nach %.1f s" % ["Mit" if treffer else "Ohne", dauer])
		if treffer:
			lauf.pruefe(trip.paare >= 5, "Fünf Wortwechsel bis dahin: %d" % trip.paare)
	# Feste Reihenfolge, danach schweigen beide
	var soll: Array[String] = []
	for n in 6:
		var teile := Texte.dialog(Texte.text("trip.%d" % (n + 1)))
		soll.append("B:" + teile[0].text)
		soll.append("K:" + teile[1].text)
	lauf.pruefe(saetze == soll, "Sechs Paare in fester Reihenfolge: %s" % [saetze.size()])
	await Zonenlauf.weg(z, lauf)


## L-MESSER-09: Blondies Blase ist rosa, die der Krawatte riesig. Ihre übrigen Sätze ruhen so lange.
func test_blondie_spricht() -> void:
	var z := await _buehne(2)
	var blasen: Tripblasen = z.anzeige.blasen.im_trip
	lauf.pruefe(not blasen.blondie.visible, "Vor dem Trip schweigt sie")
	var trip := await _trip(z)
	lauf.pruefe(await _bis(func() -> bool: return blasen.blondie.visible, 5.0), "Im Trip spricht Blondie")
	lauf.pruefe((blasen.blondie.get_theme_stylebox("panel") as StyleBoxFlat).bg_color == Color("#f7a6c8"), "In Rosa")
	lauf.pruefe(await _bis(func() -> bool: return blasen.krawatte.visible, 5.0), "Und die Krawatte schreit zurück")
	lauf.pruefe(blasen.krawatte.get_child(0).get_theme_font_size("font_size") > blasen.blondie.get_child(0).get_theme_font_size("font_size"), "Größer als sie")
	lauf.pruefe(not z.krawatte.can_process(), "Hinweise und Hetze ruhen")
	# Nur der Trip selbst, ohne die Szene danach
	trip.vorbei.disconnect(z._sieg)
	trip._schnitt()
	await Arena.warte(lauf, 0.1)
	lauf.pruefe(z.krawatte.process_mode == Node.PROCESS_MODE_INHERIT, "Danach redet sie wieder wie sonst")
	await Zonenlauf.weg(z, lauf)


## L-BOSS-09: Im Trip steht der Pegel still. Kein Blackout, kein Kotzen, kein Entzug, und der Rand schubst.
func test_trip_koerper() -> void:
	var z := await _buehne(2)
	await _trip(z)
	var k := Spiel.koerper
	var schlimm := []
	k.kotzt.connect(func() -> void: schlimm.append("kotzt"))
	k.filmriss.connect(func() -> void: schlimm.append("filmriss"))
	for pegel: float in [100.0, 0.0]:
		k.pegel = pegel
		await Arena.warte(lauf, 6.0)
		lauf.pruefe(k.pegel == pegel and schlimm.is_empty() and k.entzug == 0, "Pegel %.0f bleibt ohne Folgen: %.2f %s, Entzug %d" % [pegel, k.pegel, schlimm, k.entzug])
	var f := Spiel.fistus
	for ort: Vector3 in [Vector3(-7.55, 1.02, -16), Vector3(7.55, 1.02, -18.6), Vector3(-1, 1.02, -31.4), Vector3(1.5, 1.02, -12.6)]:
		f.global_position = ort
		z._geschubst = 0.0
		await Arena.warte(lauf, 0.6)
		var mitte := Vector3(0, 1.02, -18)
		lauf.pruefe(f.global_position.distance_to(mitte) < ort.distance_to(mitte) - 0.4 and f.global_position.y > 0.9, "Der Rand schubst ihn zurück: %s" % f.global_position)
	await Zonenlauf.weg(z, lauf)


## L-BOSS-09: Fünf Sekunden Schnitt. Fistus kniet auf den Fetzen, Udo liegt drei Meter daneben und war auf Usedom.
func test_schnitt() -> void:
	for springen: bool in [false, true]:
		var z := await _buehne(2)
		var trip := await _trip(z)
		var gesagt := []
		var hoere := func(wer: Node, satz: String, _d: float) -> void: gesagt.append([wer, satz])
		Ereignisse.sprechblase.connect(hoere)
		Tripbeute.streue(Spiel.fistus.global_position + Vector3(4, 1, 0), 3)
		trip._schnitt()
		await _bis(func() -> bool: return Spiel.szene is Schnitt, 1.0)
		lauf.pruefe(lauf.get_nodes_in_group("tripbeute").is_empty(), "Vom Trip bleibt kein Bier in der Luft hängen")
		var s: Schnitt = Spiel.szene
		var bilder := 0
		if springen:
			s.ende()
		else:
			await Arena.warte(lauf, 0.5)
			bilder = 30
			lauf.pruefe(s._figur.unten.current_animation.begins_with("schnaufen"), "Fistus kniet und schnauft")
			lauf.pruefe(z.has_node("Fetzen") and z.get_node("Fetzen").position.distance_to(s._figur.position) < 0.3, "Auf dem zerfetzten Aufsteller")
			lauf.pruefe(absf(z.ingo.global_position.distance_to(s._figur.position) - 3.0) < 1.0 and z.ingo.liegt, "Udo liegt daneben: %.1f m" % z.ingo.global_position.distance_to(s._figur.position))
			while is_instance_valid(s) and not s.beendet and bilder < 600:
				bilder += 1
				await lauf.physics_frame
			lauf.pruefe(absf(bilder / 60.0 - 5.0) < 0.3, "Fünf Sekunden: %.2f" % (bilder / 60.0))
			lauf.pruefe(gesagt.size() == 1 and "Usedom" in gesagt[0][1], "Er beichtet genau einmal: %s" % [gesagt.size()])
		Ereignisse.sprechblase.disconnect(hoere)
		lauf.pruefe(z.has_node("Fetzen") and not z._aufsteller.visible and Spiel.fistus.sicht.visible, "Der Aufsteller ist hin, auch beim Überspringen")
		lauf.pruefe(await _bis(func() -> bool: return Spiel.szene is Auflegen, 1.0), "Dann kommen Schild und Lied")
		Spiel.szene.ende()
		await lauf.process_frame
		await Zonenlauf.weg(z, lauf)


## L-ZONE-07: Von der Bühne trägt ihn die Menge hinaus und lässt ihn fallen, dann kommt die Ausrede.
func test_niederlage_auf_haenden() -> void:
	var z := await _buehne()
	Spiel.stand.zone = 4
	var n := Niederlage.new()
	n.starte(z)
	await lauf.process_frame
	lauf.pruefe(n.kennung == "niederlage_4" and n._kulisse.art == "haende", "Auf Händen: " + n._kulisse.art)
	var f: Figur = n._kulisse._figuren[0]
	await Arena.warte(lauf, 1.0)
	lauf.pruefe(f.position.y > 1.2 and n._kulisse._figuren.size() >= 9, "Oben auf den Händen")
	lauf.pruefe(lauf.root.disable_3d, "Hinter dem Bild wird die Bühne nicht gemalt")
	var ab := f.position.x
	await Arena.warte(lauf, 2.2)
	lauf.pruefe(f.position.y < 0.1 and f.position.x > ab + 2.0, "Am Ausgang lassen sie ihn fallen: %s" % f.position)
	var bilder := 192
	while is_instance_valid(n) and not n.beendet and bilder < 600:
		bilder += 1
		await lauf.physics_frame
	lauf.pruefe(absf(bilder / 60.0 - 5.0) < 0.5, "Fünf Sekunden: %.2f" % (bilder / 60.0))
	await Zonenlauf.weg(z, lauf)
	lauf.pruefe(not lauf.root.disable_3d, "Danach ist das Spiel wieder zu sehen")


## L-BLACK-04: In der Basstrommel, auf der weitergespielt wird, oder im Vorhang über der Bühne
func test_aufwachorte() -> void:
	for wo: String in ["basstrommel", "vorhang"]:
		var z := await _buehne()
		var a := Aufwachort.neu(wo, z)
		z.add_child(a)
		a.stelle_auf()
		await Arena.warte(lauf, 0.5)
		var kopf := a._puppe.skelett.global_transform * a._puppe.skelett.get_bone_global_pose(a._puppe.skelett.find_bone("Head")).origin
		if wo == "basstrommel":
			lauf.pruefe(kopf.y > 1.3 and kopf.y < 2.6 and absf(kopf.x + 5.0) < 0.5, "Er sitzt in der Trommel: %s" % kopf)
			lauf.pruefe(z._trommler.can_process() and z._trommler.unten.is_playing(), "Der Trommler macht weiter")
		else:
			lauf.pruefe(kopf.y > 4.0, "Er hängt über der Bühne: %s" % kopf)
		lauf.pruefe(z.raum != null and a.freier_boden().y > 0.9 and absf(a.freier_boden().x) < 7.6, "Danach steht er auf der Bühne: %s" % a.freier_boden())
		a.raeume_auf()
		a.queue_free()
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
	await Zonenlauf.party(z, lauf)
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
			["Gasse", Vector3(8.2, 0, 16.8), Vector3(1, 0, 0), ClubAnbauten.GASSE], ["Kühlraum", Vector3(-14, 0, -9), Vector3(-1, 0, 0), ClubAnbauten.KUEHL], ["Leergut", Vector3(-14, 0, 4.6), Vector3(-1, 0, 0), ClubAnbauten.LEERGUT],
			["Stahltür", Vector3(13.8, ClubAnbauten.OBEN, 10), Vector3(1, 0, 0), ClubAnbauten.PODEST]]:
		var p := await _renne(f, t[1], t[2], 40)
		lauf.pruefe(t[3].grow(0.2).has_point(Vector2(p.x, p.z)) and p.y > t[1].y - 0.2, "%s ist offen: Er steht bei %s" % [t[0], p.snappedf(0.1)])
	# Und was zu ist, bleibt zu: Eingang, Bühne, Mauern von Hof und Gasse, das Tor zur Straße
	for r: Array in [[Vector3(-12, 0, 11.2), Vector3(0, 0, 1)], [Vector3(0, 0, -11), Vector3(0, 0, -1)], [Vector3(27, 0, 1.0), Vector3(1, 0, 0)], [Vector3(19, 0, -4.8), Vector3(0, 0, -1)],
			[Vector3(20, 0, 10), Vector3(0, 0, 1)], [Vector3(13, 0, 18.6), Vector3(0, 0, 1)], [Vector3(17, 0, 13.4), Vector3(1, 0, 0)], [Vector3(-8, 0, 18), Vector3(0, 0, 1)], [Vector3(2, 0, 18), Vector3(0, 0, 1)], [Vector3(16, ClubAnbauten.OBEN, 9.6), Vector3(1, 0, 0)]]:
		var p := await _renne(f, r[0], r[1])
		var drin := [Rect2(-15.1, -12.6, 30.2, 25.6), ClubAnbauten.KLOS, ClubAnbauten.SPIEL, ClubAnbauten.GASSE, ClubAnbauten.HOF].any(func(q: Rect2) -> bool: return q.grow(0.1).has_point(Vector2(p.x, p.z)))
		lauf.pruefe(drin and p.y > -0.1, "Party, von %s geradeaus: Er steht bei %s" % [r[0], p.snappedf(0.1)])
	f.set_physics_process(true)
	await Zonenlauf.weg(z, lauf)


## Auch neben der Tanzfläche wird gefeiert, niemand steht in Möbeln oder neben seinem Doppelgänger, und die Menge macht Platz
func test_fest() -> void:
	var z := await Zonenlauf.neu(lauf, 4)
	await Zonenlauf.party(z, lauf)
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


## Im Trip hängt der Kopf vor der Spirale, nie dahinter, und der versteckte echte Udo bekommt keine Marke.
func test_trip_kopf_frei() -> void:
	var z := await _buehne(2)
	var trip := await _trip(z)
	var f := Spiel.fistus
	for dreh in 8:
		f.rotation.y = TAU * dreh / 8.0
		await Arena.warte(lauf, 1.0)
		var k := f.augen()
		var weg := trip.riese.global_position - k
		for n: Node3D in [trip.welt._spirale, trip.welt._gegen]:
			lauf.pruefe((n.global_position - k).dot(weg.normalized()) > weg.length() + 5.0, "Blick %d: %s steht hinter dem Kopf" % [dreh, n.name])
	# Auch mit Grinsen und offenem Mund bleibt jede Ecke am Kopf
	var netz: ArrayMesh = trip.riese._netz.mesh
	var ruhe: PackedVector3Array = netz.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	var weit := 0.0
	for form: Array in netz.surface_get_blend_shape_arrays(0):
		for i in ruhe.size():
			var ab: Vector3 = form[Mesh.ARRAY_VERTEX][i]
			weit = maxf(weit, ab.distance_to(ruhe[i]) if netz.blend_shape_mode == Mesh.BLEND_SHAPE_MODE_NORMALIZED else ab.length())
	lauf.pruefe(weit > 0.001 and weit < 0.1, "Das Gesicht bewegt sich höchstens %.3f m" % weit)
	var marken: Array[Dictionary] = z.anzeige.hilfen._wegweiser._suche(f)
	lauf.pruefe(not z.ingo.is_visible_in_tree() and marken.filter(func(m: Dictionary) -> bool: return m.get("wer") == z.ingo).is_empty(), "Der versteckte Udo hat keine Marke")
	lauf.pruefe(marken.filter(func(m: Dictionary) -> bool: return m.art == "gegner").size() == 3, "Die drei Udos schon")
	await Zonenlauf.weg(z, lauf)


## In einer Zwischenszene mit Balken wird keine Blase abgeschnitten, auch nicht über einem Kopf dicht am Balken.
func test_blasen_zwischen_den_balken() -> void:
	var z := await _buehne(2)
	var b: Sprechblasen = z.anzeige.blasen
	_hau(z.ingo, 5000.0)
	await _bis(func() -> bool: return Spiel.szene is Uebergang, 1.0)
	var s := Spiel.szene
	lauf.pruefe(s is Uebergang, "Der Weg in den Trip läuft")
	var gesehen := 0
	for i in 45:
		await Arena.warte(lauf, 0.1)
		if Spiel.szene != s:
			break
		var feld := Rect2(0, b.size.y * Zwischenszene.BALKEN, b.size.x, b.size.y * (1.0 - 2.0 * Zwischenszene.BALKEN))
		for r in b.belegt():
			gesehen += 1
			lauf.pruefe(feld.encloses(r), "Blase %s zwischen den Balken %s" % [r, feld])
		lauf.pruefe(b._fremde.size() <= 1, "Nur ein Udo redet: %d Blasen" % b._fremde.size())
		for e in b._fremde:
			var kopf: Vector3 = (s as Uebergang)._figuren[0].skelett.global_transform * (s as Uebergang)._figuren[0].skelett.get_bone_global_pose(1).origin
			lauf.pruefe(Sprecher.fuer(e.wer) == "udo", "Mit Udos Stimme: %s" % Sprecher.fuer(e.wer))
			lauf.pruefe(e.wer.kopf().distance_to(kopf) < 1.4, "Über der robbenden Figur: %s" % e.wer.kopf())
	lauf.pruefe(gesehen > 10, "Es war eine Blase zu sehen: %d" % gesehen)
	if Spiel.szene:
		Spiel.szene.ende()
	await Zonenlauf.weg(z, lauf)
