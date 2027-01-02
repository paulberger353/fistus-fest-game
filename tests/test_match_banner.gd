extends RefCounted
## Freies Spiel: Die vier Bosse feiern mit, lassen sich dreimal ärgern, dann fragt das Match-Banner

var lauf: SceneTree


func _club() -> Zone:
	var z: Zone = await Zonenlauf.neu(lauf, 4, func() -> void:
		Spiel._setze_stand(Spielstand.aus_daten(Speicher.lies_json("res://tests/stand_ende.json")))
		Spiel.stand.merker.fest = "danach"
		Spiel.stand.merker.tuer = "backstage"
		Spiel.koerper.neustart())
	z.frei.fertig_machen()
	Spiel.koerper.steht_still = false
	await Arena.warte(lauf, 0.5)
	return z


func _taste(k: Key, an := true) -> void:
	var e := InputEventKey.new()
	e.keycode = k
	e.physical_keycode = k
	e.pressed = an
	Input.parse_input_event(e)
	Input.flush_buffered_events()


func _aergere(z: Zone, wer: String) -> void:
	for i in 3:
		z.frei.feiernde[wer].beleidigt()
	await Arena.warte(lauf, 0.2)


func test_banner_und_kampf() -> void:
	var z: Zone = await _club()
	for wer: String in ["broesel", "ingo", "kante"]:
		z.frei.feiernde[wer].beleidigt()
		z.frei.feiernde[wer].beleidigt()
		await lauf.process_frame
		lauf.pruefe(Spiel.szene == null, "%s: Nach zweimal ist er nur sauer" % wer)
		z.frei.feiernde[wer].geaergert = 0
		_taste(KEY_A)
		await _aergere(z, wer)
		var b := Spiel.szene as Matchbanner
		lauf.pruefe(b != null and lauf.paused and Spiel.eigener_zeiger and Spiel.maus_soll() == Input.MOUSE_MODE_CONFINED_HIDDEN, "%s: Beim dritten Mal ruht das Spiel, und das Banner fragt mit eigenem Zeiger" % wer)
		if b == null:
			continue
		await Arena.warte(lauf, 0.8)
		_taste(KEY_A)
		lauf.pruefe(b.wahl.is_empty(), "%s: Wer A noch vom Laufen hält, hat nichts gewählt" % wer)
		_taste(KEY_A, false)
		await Arena.warte(lauf, 0.1)
		_taste(KEY_A)
		lauf.pruefe(b.wahl == "a" and b.faust.lage == Faustzeiger.Lage.AUSHOLEN, "%s: A heißt aufs Maul, die Faust holt aus" % wer)
		_taste(KEY_A, false)
		await Arena.warte(lauf, 0.8)
		lauf.pruefe(z.match_.laeuft() and not Spiel.eigener_zeiger and z.gegner_name() == wer, "%s: Der Kampf läuft" % wer)
		var boss: Boss = z.match_.bosse()[0]
		lauf.pruefe(boss.kampf_laeuft and boss.leben_max >= 400.0, "%s: Es ist der echte Boss mit %.0f Leben" % [wer, boss.leben_max])
		var fest: String = Spiel.stand.merker.fest
		for i in 60:
			if not is_instance_valid(boss) or boss.liegt:
				break
			boss.wechsel_zeit = 0.0
			var t := Treffer.new()
			t.taeter = Spiel.fistus
			t.angriff = "leicht"
			t.schaden = 200.0
			boss.nimm_treffer(t)
			Spiel.koerper.leben = 100.0
			await lauf.physics_frame
		lauf.pruefe(boss.liegt and not z.match_.laeuft(), "%s: besiegt, in Phase %d" % [wer, boss.phase])
		lauf.pruefe(z.trip == null and Spiel.stand.merker.fest == fest and Spiel.szene == null, "%s: ohne Trip und ohne Folgen für den Fortschritt" % wer)
		await Arena.warte(lauf, 6.5)
		var g: Feiernder = z.frei.feiernde[wer]
		lauf.pruefe(g.visible and not g.liegt and g.gnade > 40.0 and z.match_.bosse().is_empty() and z.gegner_name().is_empty(), "%s: Danach steht er auf und feiert weiter" % wer)
	await Zonenlauf.weg(z, lauf)


func test_weiter_feiern() -> void:
	var z: Zone = await _club()
	await _aergere(z, "broesel")
	var b := Spiel.szene as Matchbanner
	await Arena.warte(lauf, 0.3)
	_taste(KEY_B)
	lauf.pruefe(b != null and b.wahl.is_empty(), "Vor 0,5 s zählt nichts")
	_taste(KEY_B, false)
	await Arena.warte(lauf, 0.4)
	_taste(KEY_B)
	lauf.pruefe(b.wahl == "b" and b.faust.lage == Faustzeiger.Lage.DAUMEN, "B heißt weiter feiern, der Daumen geht hoch")
	_taste(KEY_B, false)
	await Arena.warte(lauf, 0.8)
	lauf.pruefe(not z.match_.laeuft() and z.frei.feiernde.broesel.gnade > 55.0, "Er stößt an und gibt 60 s Ruhe")
	await _aergere(z, "broesel")
	lauf.pruefe(Spiel.szene == null, "In dieser Minute fragt niemand")
	await Zonenlauf.weg(z, lauf)


func test_niederlage_im_match() -> void:
	var z: Zone = await _club()
	z.match_._beginne(["broesel"] as Array[String])
	await Arena.warte(lauf, 0.3)
	Spiel.koerper.nimm_schaden(5000.0)
	await Arena.warte(lauf, 5.0)
	lauf.pruefe(not z.match_.laeuft() and z.frei.feiernde.broesel.visible and Spiel.fistus.kann_steuern(), "Verloren heißt: kurz liegen, der Boss feiert weiter")
	await Zonenlauf.weg(z, lauf)
