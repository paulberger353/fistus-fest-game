extends RefCounted
## Zone 4 geht auch ohne gelernten Amoklauf auf, und Udopia ist mit halbem Leben durch Draufhauen zu schaffen

var lauf: SceneTree


func _bis(frage: Callable, sekunden: float) -> bool:
	for i in int(sekunden * 60.0):
		if frage.call():
			return true
		await lauf.physics_frame
	return frage.call()


func _bis_trip(vorher := Callable()) -> Zone:
	var z := await Zonenlauf.neu(lauf, 4, vorher)
	Spiel.fistus.schutz_zeit = 999.0
	z.starte_boss("ingo", 2)
	await Arena.warte(lauf, 1.2)
	var t := Treffer.neu(Spiel.fistus, "leicht", 9000.0)
	z.ingo.nimm_treffer(t)
	await _bis(func() -> bool: return z.trip != null, 3.0)
	return z


## L-KAMPF-12: Fehlt der Amoklauf, kommt sein Film genau im Übergang, ohne die 60 s, und danach geht es bis zum Sieg
func test_sieg_ohne_amoklauf() -> void:
	for alt: bool in [false, true]:
		var name_ := "Alter Stand" if alt else "Neuer Stand"
		var z := await _bis_trip(func() -> void:
			if alt:
				var daten: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://tests/stand_ende.json"))
				daten.zone = 4
				Spiel._setze_stand(Spielstand.aus_daten(daten))
			Spiel.stand.dauerhaft.angriffe.erase("raserei")
			Spiel._gesehen.erase("idee_raserei")
			Spiel._seit_gelernt = 0.0)
		lauf.pruefe(z.trip != null and not Spiel.kann("raserei"), "%s: Im Trip, ohne Amoklauf" % name_)
		Spiel._seit_gelernt = 0.0
		var filme := 0
		var ideen := {}
		for i in 60 * 20:
			if Spiel.szene is Idee and not ideen.has(Spiel.szene.get_instance_id()):
				ideen[Spiel.szene.get_instance_id()] = z.trip.teil
				filme += 1
			if z.trip.teil == Trip.Teil.KAMPF:
				break
			await lauf.physics_frame
		lauf.pruefe(filme == 1 and ideen.values() == [Trip.Teil.UEBERGANG] and Spiel.kann("raserei"), "%s: Ein Film, im Übergang" % name_)
		lauf.pruefe(z.trip.teil == Trip.Teil.KAMPF, "%s: Der Trip geht los" % name_)
		z.trip.wut = 99.9
		lauf.pruefe(await _bis(func() -> bool: return z.trip.teil == Trip.Teil.WARTET, 12.0), "%s: Volle Wut" % name_)
		await Arena.tippe(lauf, "raserei")
		lauf.pruefe(Spiel.fistus.raserei_zeit > 0.0 or z.trip.teil == Trip.Teil.RASTET_AUS, "%s: Er rastet aus" % name_)
		lauf.pruefe(await _bis(func() -> bool: return z.ingo.liegt, 20.0), "%s: Udo liegt, gewonnen" % name_)
		await Zonenlauf.weg(z, lauf)


## L-BOSS-09: halbes Leben, nie ausweichen, nichts trinken, nur draufhauen
func test_draufhauen() -> void:
	for start: int in 3:
		var z := await _bis_trip()
		await _bis(func() -> bool: return z.trip.teil == Trip.Teil.KAMPF, 20.0)
		Spiel.zufall.seed = 50 + start
		var f := Spiel.fistus
		var k := Spiel.koerper
		f.schutz_zeit = 0.0
		k.leben = 50.0
		k.steht_still = false
		var tiefste := 50.0
		var verloren := [false]
		var merke := func() -> void: verloren[0] = true
		Ereignisse.fistus_verliert.connect(merke)
		var zeit := 0.0
		while z.trip.teil == Trip.Teil.KAMPF and zeit < 130.0 and not verloren[0]:
			var u: TripIngo = z.trip.echter()
			if u and Engine.get_physics_frames() % 4 == 0:
				f.schaue_an(u.mitte())
				if u.abstand(f) > 1.4:
					Input.action_press("vor")
				else:
					Input.action_release("vor")
			if Engine.get_physics_frames() % 24 == 0:
				Input.action_press("schlagen")
			elif Engine.get_physics_frames() % 24 == 4:
				Input.action_release("schlagen")
			await lauf.physics_frame
			zeit += 1.0 / 60.0
			tiefste = minf(tiefste, k.leben)
		Ereignisse.fistus_verliert.disconnect(merke)
		Input.action_release("vor")
		Input.action_release("schlagen")
		lauf.pruefe(not verloren[0] and z.trip.teil != Trip.Teil.KAMPF, "Start %d: geschafft in %.0f s, tiefstes Leben %.0f" % [start, zeit, tiefste])
		print("UDOPIA %d: %.0f s, tiefstes Leben %.0f" % [start, zeit, tiefste])
		await Zonenlauf.weg(z, lauf)
