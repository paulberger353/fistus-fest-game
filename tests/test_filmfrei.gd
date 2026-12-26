extends RefCounted
## Zwischenszenen laufen im freien Bild: keine Krawatte, keine alten Sprechblasen, keine Anzeige und keine Namen.

var lauf: SceneTree


func test_jede_szene() -> void:
	for fall: Array in [[1, Containerwurf], [2, Niederlage], [2, Messerszene], [2, Filmriss], [2, Mariafahrt], [2, Fernblick], [4, Auflegen], [4, Endabrechnung]]:
		var z := await Zonenlauf.neu(lauf, fall[0])
		var s: Zwischenszene = fall[1].new()
		var name_ := "Zone %d, %s" % [fall[0], (fall[1] as GDScript).get_global_name()]
		await _bis_frei()
		_rede(z)
		await lauf.process_frame
		await lauf.process_frame
		lauf.pruefe("Anzeige" in Filmprobe.stoert(z) and "Krawatte" in Filmprobe.stoert(z), name_ + ": Vorher ist alles voll")
		if s is Auflegen:
			s.schild = z.raum.ingo_schild
			s.pult = Vector3(0, z.BODEN, -17.2)
		s.starte(z)
		lauf.pruefe(Ton._reden.is_empty(), name_ + ": Kein alter Satz redet weiter")
		var da: Array[String] = []
		while is_instance_valid(s) and not s.beendet and s.zeit < 2.5:
			da.append_array(Filmprobe.stoert(z))
			if s.zeit > 1.0:
				# Auch wer mittendrin von außen kommt, bleibt draußen
				Ereignisse.krawatte.emit("Hörst du mir zu?", 5.0)
			await lauf.process_frame
		lauf.pruefe(da.is_empty(), "%s: Im Bild stört %s" % [name_, da.slice(0, 4)])
		if is_instance_valid(s):
			s.ende()
		await Zonenlauf.weg(z, lauf)


## Nach der Szene redet sie weiter wie zuvor
func test_danach() -> void:
	var z := await Zonenlauf.neu(lauf, 2)
	await _bis_frei()
	Fernblick.zeige(z)
	await lauf.process_frame
	Spiel.szene.ende()
	await lauf.process_frame
	await lauf.process_frame
	Ereignisse.krawatte.emit("Na also.", 2.0)
	await lauf.process_frame
	lauf.pruefe("Krawatte" in Filmprobe.stoert(z) and "Anzeige" in Filmprobe.stoert(z), "Danach ist alles wieder da")
	await Zonenlauf.weg(z, lauf)


func _rede(z: Zone) -> void:
	Ereignisse.krawatte.emit("Der braucht seine Hose gerade nicht.", 30.0)
	Spiel.fistus.sagt("Prost.", 30.0)
	for k: Node in lauf.get_nodes_in_group("figuren"):
		if k is Kaempfer and not k is Fistus and z.is_ancestor_of(k):
			k.sagt("Wo geht es hier zum Klo?", 30.0)
			break


func _bis_frei() -> void:
	while Spiel.szene != null:
		Spiel.szene.ende()
		await lauf.process_frame
