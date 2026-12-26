extends RefCounted
## L-MENU-06: Wer dreimal am selben Boss oder in der Prügelei verliert, findet beim nächsten Versuch einen Kasten mehr.

var lauf: SceneTree

const FAELLE := [[1, "tuersteher", "tuersteher"], [2, "pruegelei", "pruegelei"], [2, "broesel", "broesel"], [3, "garderobe", "holger"], [3, "lager", "holger"], [4, "", "ingo"]]


func _zone(nummer: int, speicher: String, gegner: String, oft: int) -> Zone:
	return await Zonenlauf.neu(lauf, nummer, func() -> void:
		Spiel.stand.merker.speicher = speicher
		Spiel.stand.dauerhaft.niederlagen[gegner] = oft
		if speicher == "pruegelei":
			Spiel.stand.dauerhaft.pruegelei_ausgeloest = true
		if speicher == "broesel":
			Spiel.stand.merker.pruegelei_gewonnen = true)


## Leer, wenn frei, sonst was im Weg ist
func _im_weg(z: Zone, ort: Vector3) -> Array:
	var k := BoxShape3D.new()
	k.size = Vector3(0.5, 0.2, 0.3)
	var f := PhysicsShapeQueryParameters3D.new()
	f.shape = k
	f.transform = Transform3D(Basis(), ort + Vector3.UP * 0.45)
	f.collision_mask = Kaempfer.EBENE_WELT
	return z.get_world_3d().direct_space_state.intersect_shape(f).map(func(d: Dictionary) -> String: return "%s bei %s" % [d.collider.name, d.collider.global_position])


func test_kasten() -> void:
	var gesagt := []
	var merke := func(text: String, _dauer: float) -> void: gesagt.append(text)
	Ereignisse.krawatte.connect(merke)
	for fall: Array in FAELLE:
		var z := await _zone(fall[0], fall[1], fall[2], 2)
		lauf.pruefe(z.find_child("Mitleid", true, false) == null, "%s: Nach zwei Niederlagen noch nicht" % fall[2])
		await Zonenlauf.weg(z, lauf)
		gesagt.clear()
		z = await _zone(fall[0], fall[1], fall[2], 3)
		var v := z.find_child("Mitleid", true, false) as Vorrat
		lauf.pruefe(v != null, "%s: Nach der dritten steht er da" % fall[2])
		if v:
			var arten := v.stuecke().map(func(s: Node) -> String: return s.sache.art)
			lauf.pruefe(arten.count("flasche_braun") == 6 and arten.count("schnaps") == 2, "%s: 6 Bier, 2 Schnaps: %s" % [fall[2], arten])
			lauf.pruefe(Kaempfer.weit(v.global_position, Spiel.fistus.global_position) < 2.6, "%s: in Reichweite, %.1f m" % [fall[2], Kaempfer.weit(v.global_position, Spiel.fistus.global_position)])
			await lauf.physics_frame
			var im_weg := _im_weg(z, v.global_position)
			lauf.pruefe(im_weg.is_empty(), "%s %s: Er steckt in nichts drin: %s" % [fall[1], fall[2], im_weg])
		var warten := z.krawatte._wartend.map(func(s: Dictionary) -> String: return s.text)
		lauf.pruefe((gesagt + warten).any(func(s: String) -> bool: return s in Texte.alle("krawatte.mitleid")), "%s: Die Krawatte lästert" % fall[2])
		await Zonenlauf.weg(z, lauf)
	Ereignisse.krawatte.disconnect(merke)


## „Zone neu starten" zählt nicht, der Sieg setzt zurück
func test_zaehlen() -> void:
	var z := await _zone(4, "", "ingo", 3)
	z.beginne_trip()
	z._sieg()
	lauf.pruefe(not Spiel.stand.dauerhaft.niederlagen.has("ingo"), "Nach dem Sieg zählt es neu")
	# Übergang und Schnitt beginnen erst am Ende des Bildes
	await lauf.process_frame
	await Zonenlauf.weg(z, lauf)
