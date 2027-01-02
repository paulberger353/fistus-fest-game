extends RefCounted
## Regeln über mehrere Zonen: Kampfdauer, Niederlage, Nachschub, Version

const TABELLE := {
	1: {"kofferraum": {"bier": 4, "schnaps": 1, "joint": 1}, "imbisstisch": {"rest": 2, "pommes": 1}, "imbissboden": {"bratwurst": 1, "pizza": 1}},
	2: {"tanztisch": {"bier": 12, "rest": 4}, "theke": {"schnaps": 4}, "chill": {"tuetchen": 2, "pille": 2, "joint": 1}, "buffet": {"pizza": 1},
		"raucherhof": {"bier": 2, "joint": 2}},
	3: {"kasten": {"bier": 4}, "kreuzungskasten": {"bier": 4}, "garderobenkasten": {"bier": 3}, "bjoern": {"tuetchen": 4, "pille": 4, "pilz": 3, "joint": 2, "schnaps": 2}, "garderobe": {"tuetchen": 2, "schnaps": 1},
		"lager": {"bier": 6}, "lagerboden": {"pizza": 1}, "nest": {"bier": 2, "tuetchen": 1}, "kueche": {"bier": 3}, "automat": {}},
	4: {"kasten": {"bier": 4}},
}

var lauf: SceneTree


func _bis(frage: Callable, sekunden: float) -> bool:
	for i in int(sekunden * 60.0):
		if frage.call():
			return true
		await lauf.physics_frame
	return frage.call()


func _vorraete(z: Zone) -> Array:
	return z.find_children("*", "Node3D", true, false).filter(func(n: Node) -> bool: return n is Vorrat)


func _zaehle(z: Zone, wo: String) -> Dictionary:
	var hat := {}
	for v: Vorrat in _vorraete(z):
		if v.wo == wo:
			for s: Vorrat.Stueck in v.stuecke():
				var art := "bier" if s.sache.substanz() == "bier" else s.sache.art
				hat[art] = hat.get(art, 0) + 1
	return hat


func _bier_am_start(z: Zone) -> int:
	return _vorraete(z).filter(func(v: Vorrat) -> bool: return v.immer_bier and v.global_position.distance_to(z.start) < 4.5).reduce(func(n: int, v: Vorrat) -> int: return n + v.stuecke().size(), 0)


## L-ZONE-05: Gleicher Boss, gleiche Schläge. Nüchtern im Entzug dauert er mindestens viermal so lang.
func test_kampfdauer() -> void:
	var geprueft := []
	for fall: Array in [[1, "tuersteher", 20.0], [2, "huckepack", 55.0], [2, "broesel", 55.0], [4, "ingo", 55.0]]:
		var z := await Zonenlauf.neu(lauf, fall[0])
		z.starte_boss(fall[1], 1)
		await _bis(func() -> bool: return Spiel.szene == null and lauf.get_nodes_in_group("figuren").any(func(n: Node) -> bool: return n is Boss and n.kampf_laeuft), 12.0)
		var k := Spiel.koerper
		Spiel.fistus.schutz_zeit = 999.0
		var bosse := lauf.get_nodes_in_group("figuren").filter(func(n: Node) -> bool: return n is Boss and n.kampf_laeuft)
		lauf.pruefe(not bosse.is_empty(), "%s kämpft" % fall[1])
		for b: Boss in bosse:
			b.set_physics_process(false)
			var dauer := []
			for lage: Array in [[80.0, fall[2], 0], [0.0, 1.0, 1]]:
				k.pegel = lage[0]
				k.stand.dauerhaft.wahnsinn = lage[1]
				k.entzug = lage[2]
				b.wechsel_zeit = 0.0
				b.offen_zeit = 0.0
				b.leben = b.leben_max
				# Kante und Strich teilen sich ein Leben
				if b is Tuersteher:
					b.partner.leben = b.leben_max
				b.nimm_treffer(Spiel.fistus.angriffe.baue_treffer("leicht"))
				var ab := b.leben_max - b.leben
				lauf.pruefe(ab > 0.0, "%s nimmt bei %d %% Schaden" % [b.name_text, k.pegel])
				dauer.append(b.leben_max / (maxf(ab, 0.001) * k.tempo() / Werte.zahl("kampf", "leicht.dauer")))
			lauf.pruefe(dauer[1] >= dauer[0] * 4.0, "%s: %.0f s bei 80 %%, %.0f s nüchtern" % [b.name_text, dauer[0], dauer[1]])
			geprueft.append(b.kennung)
		k.entzug = 0
		await Zonenlauf.weg(z, lauf)
	lauf.pruefe(geprueft.size() >= 5, "Alle Bosse geprüft: %s" % [geprueft])


## L-ZONE-03: In Zone 3 wird gekämpft, aber nie gegen einen Boss.
func test_backstage_ohne_boss() -> void:
	var bosse := []
	var merke := func(b: Kaempfer) -> void: bosse.append(b)
	Ereignisse.boss_beginnt.connect(merke)
	var z := await Zonenlauf.neu(lauf, 3)
	var leben := Spiel.koerper.leben
	Spiel.fistus.global_position = Vector3(11.5, 0.02, 0.9)
	lauf.pruefe(await _bis(func() -> bool: return Spiel.koerper.leben < leben, 15.0), "Roadies greifen an und treffen")
	for r: Node in lauf.get_nodes_in_group("figuren"):
		lauf.pruefe(not r is Boss and not r.ist_boss, "%s ist kein Boss" % r.name_text)
	z.holger.nimm_treffer(Treffer.neu(Spiel.fistus, "leicht", 999.0))
	await Arena.warte(lauf, 1.0)
	lauf.pruefe(bosse.is_empty() and not z.anzeige._boss_feld.visible, "Keine Boss-Leiste")
	Ereignisse.boss_beginnt.disconnect(merke)
	await Zonenlauf.weg(z, lauf)


## L-KLAU-01: Bestand je Ort, Nachschub nur ungesehen, Bier geht nie aus.
func test_nachschub() -> void:
	for nummer: int in TABELLE:
		var z := await Zonenlauf.neu(lauf, nummer)
		z.set_physics_process(false)
		var f := Spiel.fistus
		f.set_physics_process(false)
		for wo: String in TABELLE[nummer]:
			var hat := _zaehle(z, wo)
			# In der Chill-Ecke liegt nur manchmal ein Pilz
			if wo == "chill":
				lauf.pruefe(hat.get("pilz", 0) <= 1, "Höchstens ein Pilz")
				hat.erase("pilz")
			lauf.pruefe(hat == TABELLE[nummer][wo], "Zone %d, %s: %s" % [nummer, wo, hat])
		for v: Vorrat in _vorraete(z):
			if not TABELLE[nummer].has(v.wo):
				continue
			for s: Vorrat.Stueck in v.stuecke():
				v.entnimm(s)
			for p in v.plaetze:
				p.rest = 0.0
				p.chance = 1.0
			f.global_position = v.global_position + Vector3(0, 0.3 - v.position.y, 2.0)
			f.rotation.y = 0.0
			f.neigung = 0.0
			f._process(0.0)
			if v._im_bild():
				v._process(0.1)
				lauf.pruefe(v.stuecke().is_empty(), "%s: Solange er hinsieht, kommt nichts" % v.wo)
			else:
				lauf.pruefe(false, "%s ist nicht im Bild" % v.wo)
			f.rotation.y = PI
			f._process(0.0)
			v._process(0.1)
			lauf.pruefe(v.stuecke().size() == v.plaetze.size(), "%s: Ungesehen ist alles wieder da" % v.wo)
		for d in z.find_children("*", "StaticBody3D", true, false):
			if d is Zerstoerbar and not d is Turm:
				d.zerstoere(true)
		f.rotation.y = 0.0
		await Arena.warte(lauf, 0.2)
		if nummer == 2:
			lauf.pruefe(z.zapfhahn.is_inside_tree() and z.zapfhahn.aktiv, "Der Zapfhahn läuft immer")
		else:
			lauf.pruefe(_vorraete(z).any(func(v: Vorrat) -> bool: return v.immer_bier and v.aktiv and v.hat_bier()), "Zone %d: Bier trotz Zerstörung" % nummer)
		await Zonenlauf.weg(z, lauf)


# --- Niederlage -----------------------------------------------------------

## Geladen wird nebenher in echter Zeit, Bilder zu zählen hilft hier nicht
func _fertig_geladen() -> void:
	var ab := Time.get_ticks_msec()
	while (Spiel.laedt or not Spiel.laeuft()) and Time.get_ticks_msec() - ab < 30000:
		await lauf.process_frame
	await lauf.process_frame


## Echter Ablauf mit Ladebildschirm: betreten, verlieren, neu starten (L-ZONE-06, L-ZONE-11)
func test_niederlage() -> void:
	Spiel.schreibt = true
	var tafeln := []
	var saetze := []
	var lies := func(t: String) -> void: tafeln.append(t)
	var hoere := func(t: String, _d: float) -> void: saetze.append(t)
	Ereignisse.tafel.connect(lies)
	Ereignisse.krawatte.connect(hoere)
	for nummer in range(1, 5):
		Spiel.setze_uebungsstand(nummer)
		var s := Spiel.stand
		s.dauerhaft.pflichtbier = true
		s.punkte = 500
		s.merker.pruegelei_gewonnen = nummer >= 2
		Spiel.betrete(nummer)
		await _fertig_geladen()
		var start := Spiel.zone.start
		if nummer >= 3:
			lauf.pruefe(_bier_am_start(Spiel.zone) == 4, "Zone %d: vier Bier beim Betreten" % nummer)
		s.punkte = 900
		s.dauerhaft.wahnsinn += 7.0
		s.dauerhaft.messer = true
		var wahnsinn: float = s.dauerhaft.wahnsinn
		if nummer == 2:
			Spiel.zone.starte_boss("broesel", 1)
			await Arena.warte(lauf, 0.2)
		await Zonenlauf.szene_vorbei(lauf)
		Spiel.fistus.schutz_zeit = 0.0
		Spiel.fistus.global_position += Vector3(0.5, 0, 0)
		# Der Pegel überlebt die Niederlage, mindestens 25, höchstens 99 (L-ZONE-06)
		Spiel.koerper.pegel = [10.0, 62.0, 25.0, 108.0][nummer - 1]
		var pegel := clampf(Spiel.koerper.pegel, 25.0, 99.0)
		Spiel.koerper.nimm_schaden(99999.0)
		lauf.pruefe(await _bis(func() -> bool: return Spiel.szene is Niederlage, 2.0), "Zone %d: Niederlage läuft" % nummer)
		await _bis(func() -> bool: return Spiel.laedt, 12.0)
		await _fertig_geladen()
		var k := Spiel.koerper
		if nummer == 2:
			lauf.pruefe(Spiel.zone.nummer == 2 and Spiel.fistus.global_position.distance_to(Spiel.zone.broesel.global_position) < 8.0, "Zone 2: am Zwischenspeicher vor Albrecht")
		else:
			lauf.pruefe(Spiel.zone.nummer == nummer and Spiel.fistus.global_position.distance_to(start) < 0.7, "Zone %d: am Anfang der Zone" % nummer)
		lauf.pruefe(k.leben == 100.0 and absf(k.pegel - pegel) < 1.0, "Leben %.0f, Pegel %.1f statt %.0f" % [k.leben, k.pegel, pegel])
		lauf.pruefe(Spiel.stand.punkte == (900 if nummer == 2 else 500), "Punkte wie gespeichert: %d" % Spiel.stand.punkte)
		if nummer == 1:
			# L-START-03: keine Tafeln, kein Bier, kein „Hallo“ der Krawatte ein zweites Mal
			await Arena.warte(lauf, 4.0)
			lauf.pruefe(tafeln.is_empty() and Spiel.zone.tor == null and not Texte.text("krawatte.hallo") in saetze, "Keine zweite Einführung: %s %s" % [tafeln, saetze])
		lauf.pruefe(Spiel.stand.dauerhaft.wahnsinn >= wahnsinn and Spiel.stand.dauerhaft.messer, "Dauerhaftes bleibt")
		if nummer == 2:
			lauf.pruefe(Spiel.stand.merker.pruegelei_gewonnen and Spiel.stand.dauerhaft.niederlagen.get("broesel", 0) == 1, "Die große Prügelei bleibt gewonnen")
		if nummer >= 3:
			lauf.pruefe(_bier_am_start(Spiel.zone) == 4, "Zone %d: vier Bier auch nach der Niederlage" % nummer)
	Ereignisse.tafel.disconnect(lies)
	Ereignisse.krawatte.disconnect(hoere)
	await Zonenlauf.szene_vorbei(lauf)
	# „Zone neu starten" im Pausenmenü
	Spiel.stand.punkte = 777
	Spiel.pausiere()
	for t: String in ["menue.zone_neu", "menue.ja"]:
		await lauf.process_frame
		await lauf.process_frame
		for b: Button in Spiel.pause.find_children("*", "Button", true, false):
			if b.text == Texte.text(t) and not b.is_queued_for_deletion():
				b.pressed.emit()
				break
		if Spiel.pause == null:
			break
	lauf.pruefe(Spiel.laedt and Spiel.szene == null, "Zone neu starten wirkt gleich, ohne Szene")
	await _fertig_geladen()
	lauf.pruefe(Spiel.stand.punkte == 500 and not lauf.paused, "Und lädt den letzten Stand")
	Spiel.vergiss_zone()
	lauf.current_scene.queue_free()
	Spiel.loesche_stand()
	await lauf.process_frame
	await lauf.process_frame


## L-TECH-06: überall dieselbe Nummer, der Begleittext beginnt mit dem Altershinweis
func test_version() -> void:
	var v: String = ProjectSettings.get_setting("application/config/version")
	var e := FileAccess.get_file_as_string("res://export_presets.cfg")
	for feld: String in ["file_version", "product_version"]:
		lauf.pruefe(e.contains("application/%s=\"%s.0\"" % [feld, v]), "%s ist %s.0" % [feld, v])
	var t := FileAccess.get_file_as_string("res://.github/testversion.md")
	lauf.pruefe(t.begins_with("**Ab 18 Jahren.**"), "Begleittext beginnt mit dem Altershinweis")


## Im Entzug füllt sich ein leerer Bierkasten auch, wenn man davorsteht und ihn ansieht.
func test_kasten_fuellt_sich_im_entzug() -> void:
	var z := await Zonenlauf.neu(lauf, 1)
	var f := Spiel.fistus
	var kasten: Vorrat = _vorraete(z).filter(func(v: Vorrat) -> bool: return v.immer_bier)[0]
	for i in 8:
		f.global_position = (kasten.global_position + Vector3.BACK.rotated(Vector3.UP, TAU * i / 8.0) * 1.6) * Vector3(1, 0, 1) + Vector3.UP * 0.02
		f.schaue_an(kasten.global_position)
		await Arena.warte(lauf, 0.1)
		if kasten._im_bild():
			break
	lauf.pruefe(kasten._im_bild(), "Er steht davor und sieht den Kasten")
	for s: Node3D in kasten.stuecke():
		kasten.entnimm(s)
	Spiel.koerper.pegel = 50.0
	Spiel.koerper.entzug = 0
	await Arena.warte(lauf, 0.5)
	lauf.pruefe(not kasten.hat_bier(), "Ohne Entzug bleibt er vor seinen Augen leer")
	Spiel.stand.dauerhaft.pflichtbier = true
	Spiel.koerper.steht_still = false
	Spiel.koerper._kommt = 0.0
	Spiel.koerper.pegel = 0.0
	await Arena.warte(lauf, 0.3)
	lauf.pruefe(kasten.hat_bier(), "Im Entzug steht wieder ein Bier da")
	await Zonenlauf.weg(z, lauf)
