extends RefCounted
## Vorplatz: die Regeln der drei Wege, Zeile für Zeile aus der Abnahmeliste (Pflichtenheft, L-DRAUSSEN-01 bis 18)

var lauf: SceneTree


func _neu() -> Zone:
	Spiel.zufall.seed = 11
	Spiel._setze_stand(Spielstand.new())
	Spiel.stand.dauerhaft.pflichtbier = true
	Spiel.stand.dauerhaft.hinweise = ["pruefung", "hemd", "hawaiigast", "kante", "provokation"]
	Spiel.koerper.pegel = 40.0
	Spiel.kampf = Kampfleitung.new()
	Spiel._prueft_angriffe = false
	var z: Zone = load("res://szenen/zone1_draussen.tscn").instantiate()
	lauf.root.add_child(z)
	Spiel.koerper.steht_still = true
	await Arena.warte(lauf, 1.2)
	z.lage = z.Lage.VORPLATZ
	return z


func _weg(z: Zone) -> void:
	for aktion: String in Belegung.STANDARD:
		Input.action_release(aktion)
	z.queue_free()
	await lauf.process_frame
	await lauf.process_frame


func _szene_vorbei() -> void:
	for i in 900:
		if Spiel.szene == null:
			return
		await lauf.process_frame


func _stelle_an(z: Zone) -> void:
	Spiel.stand.merke(Spiel.stand.kleidung, "hawaiihemd")
	z._stelle_dich_an()
	z.pruefung.vorlauf = 0.0
	await Arena.warte(lauf, 0.05)


## L-DRAUSSEN-01: Bei 100 % kippt er sechsmal so schnell wie bei 0 %
func test_waage_sechsfach() -> void:
	var mal := Gleichgewicht.staerke(100.0) / Gleichgewicht.staerke(0.0)
	lauf.pruefe(absf(mal - 6.0) < 0.01, "Schwung bei 100 %%: %.2f-mal so stark" % mal)


## L-DRAUSSEN-02: Ohne Hemd gibt es bei jedem Pegel nur einen Schubs
func test_ohne_hemd() -> void:
	var z := await _neu()
	for pegel: float in [0.0, 30.0, 60.0, 95.0]:
		Spiel.koerper.pegel = pegel
		z._schubs_pause = 0.0
		z._stelle_dich_an()
		lauf.pruefe(z.pruefung == null and z.erwischt_zahl == 0 and z.lage == z.Lage.VORPLATZ, "Bei %.0f %% nur ein Schubs" % pegel)
		await Arena.warte(lauf, 0.3)
		lauf.pruefe(Spiel.fistus.global_position.distance_to(z.VOR_TUER) > 0.5, "Er ist weggeschoben")
	await _weg(z)


## L-DRAUSSEN-03, 13: Während der Schlägerei sind beide weg von der Tür. Wer dann noch davorsteht, ist erwischt, wer nie kam, nicht.
func test_aufhetzen_zu_spaet() -> void:
	for nah: bool in [false, true]:
		var z := await _neu()
		Spiel.fistus.global_position = Vector3(10, 0.05, 6)
		z.schlange.provokationen = 2
		z.schlange._seit = 100.0
		z.schlange.provoziere(z.schlange.gaeste()[0])
		await Arena.warte(lauf, Werte.zahl("zonen", "aufhetzen.beginn") + 4.0)
		lauf.pruefe(z.lage == z.Lage.FREI and [z.kante, z.strich].all(func(t: Tuersteher) -> bool: return Kaempfer.weit(t.global_position, z.TUER) > 6.5), "Beide sind von der Tür weg")
		if nah:
			Spiel.fistus.global_position = Vector3(6, 0.05, -13.4)
			Spiel.fistus.velocity = Vector3.ZERO
		var leben := Spiel.koerper.leben
		await Arena.warte(lauf, Werte.zahl("zonen", "aufhetzen.frei") - 3.6)
		await _szene_vorbei()
		lauf.pruefe(z.erwischt_zahl == (1 if nah else 0), "%s: %d-mal erwischt" % ["Zu spät an der Tür" if nah else "Nie hingegangen", z.erwischt_zahl])
		if nah:
			lauf.pruefe(Spiel.fistus.global_position.distance_to(z.start) < 0.6 and Spiel.koerper.leben == leben, "Er steht am Container, ohne Schaden")
			for i in 1800:
				if z.schlange.lage == Schlange.Lage.RUHIG and not z._verfolgt():
					break
				await lauf.physics_frame
			# L-DRAUSSEN-04: Beim zweiten Mal gibt es Prügel, auch wenn es der andere Weg ist
			await _stelle_an(z)
			z.pruefung.zaehle_fehler()
			z.pruefung.zaehle_fehler()
			await Arena.warte(lauf, 1.0)
			lauf.pruefe(z.lage == z.Lage.KAMPF and z.kante.kampf_laeuft, "Danach in der Prüfung erwischt heißt Kampf")
			# L-DRAUSSEN-11: Das Hemd behält er
			lauf.pruefe("hawaiihemd" in Spiel.stand.kleidung, "Durchgefallen trägt er das Hemd weiter")
		await _weg(z)


## L-DRAUSSEN-05: groß und langsam, klein und schnell, beide zugleich im Kampf
func test_ungleiches_paar() -> void:
	var z := await _neu()
	var hoch := {}
	for t: Tuersteher in [z.kante, z.strich]:
		var kopf: Vector3 = t.figur.skelett.global_transform * t.figur.skelett.get_bone_global_pose(t.figur.skelett.find_bone("Head")).origin
		hoch[t.name_text] = kopf.y - t.global_position.y
	lauf.pruefe(hoch["Jannik"] > hoch["Kai"] * 1.2 and z.kante._hoehe() == 2.05 and z.strich._hoehe() == 1.6, "Jannik ist einen Kopf größer: %s" % [hoch])
	Spiel.fistus.global_position = Vector3(6, 0.05, -8)
	z.beginne_kampf()
	lauf.pruefe(z.kante.kampftempo() < z.strich.kampftempo() * 0.7, "Kai ist deutlich schneller")
	lauf.pruefe(z.kante.wuetend and z.strich.wuetend, "Beide greifen an")
	await _weg(z)


## L-DRAUSSEN-08: Zu früh ausweichen hilft nicht, nach jedem Schwinger ist das Bein frei
func test_zu_frueh() -> void:
	var z := await _neu()
	Spiel.fistus.global_position = Vector3(5, 0.02, -8)
	z.beginne_kampf()
	var k: Kante = z.kante
	var s: Strich = z.strich
	k.pause = 99.0
	s.pause = 99.0
	k.global_position = Vector3(5, 0, -9.6)
	s.global_position = Vector3(6, 0, -8.6)
	await Arena.warte(lauf, 0.1)
	k.beginne("kante_schwinger")
	lauf.pruefe(s.klammert and absf(Spiel.fistus.bremse - 0.3) < 0.001, "L-DRAUSSEN-16: Kai hängt am Bein, Tempo ×%.1f" % Spiel.fistus.bremse)
	await Arena.warte(lauf, 0.1)
	lauf.pruefe(not k.im_fenster(), "Noch zu früh")
	await Arena.tippe(lauf, "ausweichen")
	lauf.pruefe(s.klammert, "Er hängt noch immer dran")
	for i in 300:
		if k.angriff.is_empty():
			break
		await lauf.physics_frame
	lauf.pruefe(k.leben == k.leben_max and not k.ist_offen(), "Kein Trick, kein Schaden an den beiden")
	lauf.pruefe(not s.klammert and Spiel.fistus.bremse == 1.0, "Nach dem Schwinger ist das Bein frei")
	await _weg(z)


## L-DRAUSSEN-10: Jede Fehlerart zählt, nach der ersten kommt eine Warnung, nach der zweiten ist Schluss
func test_fehlerarten() -> void:
	var arten := {
		"falsche Antwort": func(p: Pruefung, _z: Zone) -> void: p.antworte((p.richtig + 1) % 3),
		"zu langsam": func(p: Pruefung, _z: Zone) -> void: p._zeit = Werte.zahl("zonen", "pruefung.frage"),
		"umgekippt": func(p: Pruefung, _z: Zone) -> void: p.waage.neigung = Werte.zahl("zonen", "pruefung.kippt") + 1.0,
		"gerülpst": func(_p: Pruefung, _z: Zone) -> void: Spiel.koerper.ruelpst.emit(),
		"nasse Hose": func(_p: Pruefung, _z: Zone) -> void: Spiel.koerper.macht_in_die_hose.emit(),
		"Türsteher beleidigt": func(_p: Pruefung, z: Zone) -> void: z.kante.beleidigt(),
		"Gast beleidigt": func(_p: Pruefung, z: Zone) -> void: Ereignisse.schandtat.emit("beleidigen", z.VOR_TUER, z.schlange.gaeste()[0]),
	}
	var gesagt := []
	var hoere := func(_wer: Node3D, satz: String, _d: float) -> void: gesagt.append(satz)
	Ereignisse.sprechblase.connect(hoere)
	for name_: String in arten:
		var z := await _neu()
		await _stelle_an(z)
		var p: Pruefung = z.pruefung
		p.waage.neigung = 0.0
		gesagt.clear()
		lauf.pruefe(p.wartet_auf_antwort() and p.fehler == 0, "%s: Die Frage läuft" % name_)
		arten[name_].call(p, z)
		await Arena.warte(lauf, 0.05)
		lauf.pruefe(p.fehler == 1 and z.lage == z.Lage.PRUEFUNG, "%s zählt einmal: %d" % [name_, p.fehler])
		lauf.pruefe(gesagt.any(func(s: String) -> bool: return s in Texte.alle("tuersteher.warnung")), "%s: Es gibt eine Warnung" % name_)
		p.zaehle_fehler()
		await Arena.warte(lauf, 1.0)
		await _szene_vorbei()
		lauf.pruefe(z.erwischt_zahl == 1 and z.pruefung == null, "%s: Nach dem zweiten ist er erwischt" % name_)
		await _weg(z)
	Ereignisse.sprechblase.disconnect(hoere)


## L-DRAUSSEN-10: Während der Prüfung steht der Körper still
func test_koerper_ruht() -> void:
	var z := await _neu()
	Spiel.koerper.steht_still = false
	Spiel.koerper.pegel = 99.0
	await _stelle_an(z)
	var vorher := Spiel.koerper.pegel
	lauf.pruefe(Spiel.koerper.steht_still, "Kein Kotzen, kein Blackout, kein Entzug")
	for i in 240:
		z.pruefung.waage.neigung = 0.0
		await lauf.physics_frame
	lauf.pruefe(Spiel.koerper.pegel == vorher, "Der Pegel bleibt stehen")
	z._ende_der_pruefung()
	lauf.pruefe(not Spiel.koerper.steht_still, "Danach geht es weiter")
	await _weg(z)


## L-DRAUSSEN-12: Ein abgefangener Petzer ändert nichts
func test_petzer_abgefangen() -> void:
	var z := await _neu()
	var g := Gast.neu("aengstlich")
	g.position = Vector3(2, 0, -5)
	z.add_child(g)
	g.petze()
	g.nimm_treffer(Treffer.neu(Spiel.fistus, "leicht", 2.0).ziele(g))
	await Arena.warte(lauf, 3.0)
	await _stelle_an(z)
	lauf.pruefe(z.pruefung.fragen.size() == 3, "Drei Fragen: %d" % z.pruefung.fragen.size())
	await _weg(z)


## L-DRAUSSEN-14: Der erste Treffer gegen einen der beiden startet den Kampf, in jeder Lage
func test_erster_treffer() -> void:
	for fall: String in ["ruhig", "schlange", "pruefung"]:
		for gegen: String in ["kante", "strich"]:
			var z := await _neu()
			Spiel.fistus.global_position = Vector3(6, 0.05, -10)
			if fall == "schlange":
				z.schlange.provokationen = 2
				z.schlange._seit = 100.0
				z.schlange.provoziere(z.schlange.gaeste()[0])
				await Arena.warte(lauf, Werte.zahl("zonen", "aufhetzen.beginn") + 0.3)
			elif fall == "pruefung":
				await _stelle_an(z)
			var t: Tuersteher = z.get(gegen)
			t.nimm_treffer(Treffer.neu(Spiel.fistus, "leicht", 5.0).ziele(t))
			lauf.pruefe(z.lage == z.Lage.KAMPF and z.kante.kampf_laeuft and z.strich.kampf_laeuft and z.pruefung == null, "%s, Treffer gegen %s: Kampf" % [fall, t.name_text])
			lauf.pruefe(z.tuer.verschlossen and not Spiel.fistus.in_pruefung, "Die Tür ist zu, Fistus frei")
			await _weg(z)


## L-DRAUSSEN-15: Schandtaten neben den beiden bringen nur einen Kommentar, Beleidigen eine Antwort
func test_nur_kommentare() -> void:
	var z := await _neu()
	var gesagt := []
	var hoere := func(wer: Node3D, satz: String, _d: float) -> void:
		if wer is Tuersteher:
			gesagt.append(satz)
	Ereignisse.sprechblase.connect(hoere)
	Spiel.fistus.global_position = Vector3(6, 0.05, -10)
	for art: String in ["pinkeln", "kotzen", "klauen", "feuer", "ausziehen", "reste", "lied", "schnorren", "anmachen", "zerstoeren", "hose", "dixi"]:
		Ereignisse.schandtat.emit(art, Vector3(6, 0, -11), null)
	# So viele Punkte auf einmal bringen einen neuen Angriff, dessen Szene hielte das Spiel an
	Spiel._prueft_angriffe = false
	await Arena.warte(lauf, 0.3)
	lauf.pruefe(z.lage == z.Lage.VORPLATZ and not z.kante.wuetend and not z.strich.wuetend and z.erwischt_zahl == 0, "Kein Angriff")
	lauf.pruefe(not lauf.paused and gesagt.size() == 1, "Ein Kommentar: %s" % [gesagt])
	gesagt.clear()
	for t: Tuersteher in [z.kante, z.strich]:
		t.beleidigt()
	lauf.pruefe(gesagt.size() == 2 and gesagt.all(func(s: String) -> bool: return s in Texte.alle("tuersteher.beleidigt")) and not z.kante.wuetend, "Beide Male schimpfen sie zurück")
	Ereignisse.sprechblase.disconnect(hoere)
	await _weg(z)


## L-DRAUSSEN-18: Drei Tritte, dann liegt das Klo, und drinnen wird weiter geflucht
func test_dixi() -> void:
	var z := await _neu()
	var besetzt: Zerstoerbar = z._dixi
	for i in 3:
		lauf.pruefe(not besetzt.kaputt, "Vor dem %d. Tritt steht es" % (i + 1))
		lauf.pruefe(not z.get_node("DixiLache2").visible, "Es läuft noch nichts aus")
		besetzt.nimm_treffer(Treffer.neu(Spiel.fistus, "tritt", 1.0).ziele(besetzt))
	lauf.pruefe(besetzt.kaputt, "Nach drei Tritten liegt es")
	lauf.pruefe(z.get_node("DixiLache2").visible and not z.get_node("DixiLache1").visible, "Nur aus dem liegenden läuft es aus")
	await Arena.warte(lauf, 0.7)
	var tief := INF
	for m: MeshInstance3D in besetzt.modell().find_children("*", "MeshInstance3D", true, false):
		var kasten: AABB = m.global_transform * m.get_aabb()
		tief = minf(tief, kasten.position.y)
	lauf.pruefe(tief > -0.25, "Es liegt auf dem Boden, nicht darin: %.2f m" % tief)
	var gesagt := []
	var hoere := func(_wer: Node3D, satz: String, _d: float) -> void: gesagt.append(satz)
	Ereignisse.sprechblase.connect(hoere)
	Spiel.fistus.global_position = besetzt.global_position + Vector3(3, 0.05, 0)
	z._dixi_pause = 0.0
	await Arena.warte(lauf, 0.2)
	lauf.pruefe(gesagt.any(func(s: String) -> bool: return s in Texte.alle("dixi.liegt")), "Aus dem liegenden Klo kommt: %s" % [gesagt])
	Ereignisse.sprechblase.disconnect(hoere)
	await _weg(z)


## L-DRAUSSEN-11: Hinter der Tür ist das Hemd weg
func test_hemd_weg() -> void:
	var z := await _neu()
	Spiel.stand.merke(Spiel.stand.kleidung, "hawaiihemd")
	# So tun, als lade er schon, sonst wechselt die Zone mitten im Test
	Spiel.laedt = true
	z._hinein()
	lauf.pruefe(not "hawaiihemd" in Spiel.stand.kleidung and Spiel.stand.zone == 2 and Spiel.stand.merker.geschmuggelt, "Im Club hat er das Hemd nicht mehr an")
	Spiel.laedt = false
	await _weg(z)
