extends RefCounted
## Vor jedem Boss, vor der großen Prügelei und vor Holgers Lager geht es nach einer Niederlage gleich dort weiter.

var lauf: SceneTree


func _ab(nummer: int, kennung: String, wert := 0.0) -> Zone:
	return await Zonenlauf.neu(lauf, nummer, func() -> void:
		Spiel.stand.merker.speicher = kennung
		Spiel.stand.merker.speicher_wert = wert
		if kennung == "pruegelei":
			Spiel.stand.dauerhaft.pruegelei_ausgeloest = true
		if kennung == "broesel":
			Spiel.stand.merker.pruegelei_gewonnen = true
		Spiel.koerper.neustart())


func _bier_nah(z: Zone, weite: float) -> bool:
	return z.find_children("*", "Vorrat", true, false).any(func(v: Vorrat) -> bool:
		return v.immer_bier and v.hat_bier() and v.global_position.distance_to(Spiel.fistus.global_position) < weite)


## Fistus steht frei, nah am Gegner, mit vollem Leben und Bier in Reichweite
func _guter_start(z: Zone, gegner: Vector3, weite: float) -> void:
	var f := Spiel.fistus
	var vorher := f.global_position
	await Arena.warte(lauf, 0.5)
	var k: String = Spiel.stand.merker.speicher
	lauf.pruefe(f.global_position.distance_to(vorher) < 0.4, k + ": Er steckt in nichts drin")
	lauf.pruefe(Kaempfer.weit(f.global_position, gegner) < weite, "%s: %.1f m vor dem Gegner" % [k, Kaempfer.weit(f.global_position, gegner)])
	lauf.pruefe(Spiel.koerper.leben == 100.0 and Spiel.koerper.pegel > 20.0, k + ": volles Leben, kein Entzug")
	lauf.pruefe(_bier_nah(z, 2.5), k + ": Bier steht daneben")
	lauf.pruefe(z.wegziel() != Vector3.INF, k + ": Das Ziel ist markiert")
	Spiel.koerper.steht_still = false


func test_tuersteher() -> void:
	var z := await Zonenlauf.neu(lauf, 1)
	z.beginne_kampf()
	lauf.pruefe(Spiel.stand.merker.speicher == "tuersteher" and Spiel._gespeichert.merker.speicher == "tuersteher", "Beim Kampf wird gespeichert")
	await Zonenlauf.weg(z, lauf)
	z = await _ab(1, "tuersteher")
	await _guter_start(z, z.kante.global_position, 9.0)
	lauf.pruefe(z.lage == z.Lage.VORPLATZ and not z.kante.kampf_laeuft, "Erst wenn er will, geht es wieder los")
	z.erwischt()
	lauf.pruefe(z.lage == z.Lage.KAMPF, "Einmal erwischt reicht")
	await Zonenlauf.weg(z, lauf)


func test_pruegelei() -> void:
	var z := await Zonenlauf.neu(lauf, 2)
	z.beginne_pruegelei()
	lauf.pruefe(Spiel._gespeichert.merker.speicher == "pruegelei", "Vor der Prügelei wird gespeichert")
	await Zonenlauf.weg(z, lauf)
	z = await _ab(2, "pruegelei")
	await _guter_start(z, z.TANZMITTE, 11.0)
	lauf.pruefe(not z.pruegelei.laeuft, "Sie wartet, bis er die Tanzfläche betritt")
	Spiel.fistus.global_position = z.TANZMITTE + Vector3.UP * 0.02
	await Arena.warte(lauf, 0.2)
	lauf.pruefe(z.pruegelei.laeuft, "Dann geht sie los")
	await Zonenlauf.weg(z, lauf)


func test_albrecht() -> void:
	var z := await _ab(2, "broesel")
	await _guter_start(z, z.broesel.global_position, 8.0)
	lauf.pruefe(not z.pruegelei.laeuft and not z.broesel.kampf_laeuft, "Die Prügelei bleibt gewonnen, er spricht ihn selbst an")
	z._sprich_broesel_an()
	lauf.pruefe(z.broesel.kampf_laeuft, "Der Kampf beginnt")
	await Zonenlauf.weg(z, lauf)


## Nach Holgers erster Flucht geht es vor der Garderobe weiter
func test_garderobe() -> void:
	var z := await Zonenlauf.neu(lauf, 3)
	Spiel.fistus.schutz_zeit = 999.0
	Spiel.fistus.global_position = Vector3(12, 0.02, 0)
	z.holger.leben = 100.0
	for i in 900:
		if z.holger.lage == Holger.Lage.GARDEROBE:
			break
		await lauf.physics_frame
	lauf.pruefe(Spiel._gespeichert.merker.speicher == "garderobe" and Spiel._gespeichert.merker.speicher_wert == 100.0, "Ist er in der Garderobe, wird gespeichert")
	await Zonenlauf.weg(z, lauf)
	z = await _ab(3, "garderobe", 100.0)
	await _guter_start(z, z.holger.global_position, 12.0)
	lauf.pruefe(z.schritt_nr == z.Schritt.TUER and z.holger.lage == Holger.Lage.GARDEROBE and z.holger.leben == 100.0, "Holger wartet in der Garderobe")
	lauf.pruefe(z.holger.nicht_packbar and z.lager.verschlossen, "Das Lager ist noch zu, packen lässt er sich nicht")
	lauf.pruefe(z.flur_leute.is_empty() and z.garderobe_leute.size() == 2, "Wer vor der Tür stand, ist erledigt")
	Spiel.fistus.global_position = Vector3(16, 0.02, 6.6)
	await Arena.warte(lauf, 0.3)
	lauf.pruefe(z.schritt_nr == z.Schritt.GARDEROBE and z.garderobe_leute.any(func(r: Roadie) -> bool: return r.wuetend), "Drinnen geht es los")
	await Zonenlauf.weg(z, lauf)


func test_lager() -> void:
	var z := await _ab(3, "lager", 60.0)
	await _guter_start(z, z.holger.global_position, 12.0)
	lauf.pruefe(z.schritt_nr == z.Schritt.LAGER and z.holger.lage == Holger.Lage.LAGER, "Holger ist im Lager")
	lauf.pruefe(z.holger.leben == 60.0 and z.holger.rufe_uebrig() == 3, "So angeschlagen wie beim ersten Mal, mit drei Zetteln")
	lauf.pruefe(z.lager.offen and not z.holger.nicht_packbar, "Die Tür steht offen")
	var roadies := lauf.get_nodes_in_group("figuren").filter(func(k: Kaempfer) -> bool: return k is Roadie and not k.macht_pause)
	lauf.pruefe(roadies.size() == 3, "Nur die drei im Lager sind da: %d" % roadies.size())
	Spiel.fistus.global_position = Vector3(30.6, 0.02, 0)
	await Arena.warte(lauf, 0.3)
	lauf.pruefe(z.lager_leute.any(func(r: Roadie) -> bool: return r.wuetend), "Drinnen geht es los")
	z.holger.leben = 1.0
	z.holger.nimm_treffer(Treffer.neu(Spiel.fistus, "test", 50.0))
	await Arena.warte(lauf, 0.5)
	lauf.pruefe(z.schritt_nr == z.Schritt.TREPPE and z.treppe.aktiv, "Liegt er, ist die Treppe frei")
	await Zonenlauf.weg(z, lauf)


## Auf der Bühne ist der Anfang schon direkt vor Udo, dort steht auch der Kasten
func test_buehne() -> void:
	var z := await _ab(4, "")
	await _guter_start(z, z.ingo.global_position, 10.0)
	await Zonenlauf.weg(z, lauf)


## Im Trip verloren: Er steht wieder auf der Bühne, der Ladebildschirm ist weg, dann erst beginnt die Szene. Beim vierten Versuch hilft das Mitleid.
func test_trip() -> void:
	var z := await Zonenlauf.neu(lauf, 4)
	z.starte_boss("ingo", 3)
	lauf.pruefe(Spiel.stand.merker.speicher == "trip" and Spiel._gespeichert.merker.speicher == "trip", "Vor dem Trip wird gespeichert")
	if Spiel.szene:
		Spiel.szene.ende()
	await Zonenlauf.weg(z, lauf)
	for verloren: int in [0, 3]:
		Spiel.laedt = true
		z = await Zonenlauf.neu(lauf, 4, func() -> void:
			Spiel.stand.merker.speicher = "trip"
			Spiel.stand.dauerhaft.niederlagen["ingo"] = verloren
			Spiel.stand.dauerhaft.angriffe.append("raserei")
			Spiel.koerper.neustart())
		lauf.pruefe(Spiel.szene == null and z.trip == null, "Hinter dem Ladebildschirm passiert noch nichts")
		var kasten := z.find_children("*", "Vorrat", true, false).filter(func(n: Vorrat) -> bool: return n.dauer == INF and n.wo == "kasten" and BuehnenPlan.HAUPT.has_point(Vector2(n.global_position.x, n.global_position.z)))
		lauf.pruefe(kasten.size() == (1 if verloren else 0), "Nach %d Niederlagen %d Kästen aus Mitleid auf der Bühne" % [verloren, kasten.size()])
		lauf.pruefe(_bier_nah(z, 5.0) and Spiel.koerper.leben == 100.0, "Volles Leben, Bier steht auf der Bühne")
		Spiel.laedt = false
		Spiel.zone_fertig.emit(4)
		await lauf.process_frame
		lauf.pruefe(Spiel.szene is Uebergang and lauf.paused and z.trip != null, "Danach geht es gleich mit der Szene weiter, das Spiel steht so lange")
		Spiel.szene.ende()
		await Arena.warte(lauf, 2.0)
		lauf.pruefe(not lauf.paused and z.trip != null and z.trip.teil == Trip.Teil.KAMPF, "Und dann in den Trip, nicht zu Udos erster Phase: Teil %s, Szene %s, Pause %s" % [z.trip.teil if z.trip else -1, Spiel.szene, lauf.paused])
		await Zonenlauf.weg(z, lauf)


## Der Zwischenspeicher gilt nur für seine Zone, ein Stand von früher hat keinen
func test_vergisst_beim_zonenwechsel() -> void:
	var alt := Spielstand.new().als_daten()
	alt.merker.erase("speicher")
	alt.merker.erase("speicher_wert")
	var s := Spielstand.aus_daten(JSON.parse_string(JSON.stringify(alt)))
	lauf.pruefe(s != null and s.merker.speicher == "", "Ein Stand aus 0.2.2 lädt und beginnt am Zonenanfang")


## Nach zwei Niederlagen erklärt die Krawatte alles noch einmal
func test_hinweise_wieder() -> void:
	var a := await Arena.neu(lauf)
	Spiel.stand.dauerhaft.hinweise = ["pinkeln", "holger", "stich"]
	Spiel._erklaere_noch_mal()
	lauf.pruefe("holger" in Spiel.stand.dauerhaft.hinweise, "Nach der ersten noch nicht")
	Spiel._erklaere_noch_mal()
	lauf.pruefe(Spiel.stand.dauerhaft.hinweise == ["stich"], "Nach der zweiten wieder: %s" % [Spiel.stand.dauerhaft.hinweise])
	await Arena.weg(a, lauf)
