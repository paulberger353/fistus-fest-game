extends RefCounted
## Räudige Gerichte an unmöglichen Orten: in jeder Zone mehrere, jedes Mal woanders, überall zu greifen

var lauf: SceneTree


func _fund(z: Zone) -> Fundessen:
	return z.find_children("*", "Node3D", true, false).filter(func(n: Node) -> bool: return n is Fundessen)[0]


func test_verteilung() -> void:
	for nummer in [1, 2, 3, 4]:
		var z := await Zonenlauf.neu(lauf, nummer)
		var f := _fund(z)
		var soll := int(Werte.zahl("welt", "fundessen.zone%d" % nummer))
		lauf.pruefe(f.stuecke().size() == soll and soll >= 3, "Zone %d: %d Gerichte" % [nummer, f.stuecke().size()])
		var orte := f.plaetze.map(func(p: Dictionary) -> int: return p.stelle)
		orte.sort()
		var arten := {}
		for s: Vorrat.Stueck in f.stuecke():
			arten[s.sache.art] = true
			lauf.pruefe(Gerichte.ist(s.sache.art), "%s ist ein Fundgericht" % s.sache.art)
		lauf.pruefe(arten.size() >= 2, "Zone %d: verschiedene Gerichte: %s" % [nummer, arten.keys()])
		# Andere Würfel, andere Stellen. Im Spiel würfelt jeder Besuch neu
		Spiel.zufall.seed = 1234
		var zweite := Fundessen.verteile(z)
		var andere := zweite.plaetze.map(func(p: Dictionary) -> int: return p.stelle)
		andere.sort()
		lauf.pruefe(andere != orte, "Zone %d: beim nächsten Mal woanders: %s statt %s" % [nummer, andere, orte])
		zweite.free()
		await _zu_greifen(z, f)
		await Zonenlauf.weg(z, lauf)


## Jede Stelle liegt an einem Weg, steckt in nichts drin und lässt sich von dort greifen
func _zu_greifen(z: Zone, f: Fundessen) -> void:
	var held := Spiel.fistus
	held.set_physics_process(false)
	held.gehalten = false
	var raum := z.get_world_3d().direct_space_state
	var karte := z.get_world_3d().navigation_map
	for i in f.stellen.size():
		var ort: Vector3 = f.stellen[i][0]
		var was := "Zone %d, %s bei %s" % [z.nummer, f.stellen[i][1], ort]
		var weg := NavigationServer3D.map_get_path(karte, z.start, ort, true)
		# Hinter Türen, die erst später aufgehen, endet der Weg davor. Dann zählt die nächste begehbare Stelle
		var hin := NavigationServer3D.map_get_closest_point(karte, ort)
		lauf.pruefe(not weg.is_empty() and Vector2(hin.x - ort.x, hin.z - ort.z).length() < 1.0 and absf(hin.y - ort.y) < 0.6, was + " liegt am Weg")
		var frage := PhysicsShapeQueryParameters3D.new()
		var form := BoxShape3D.new()
		form.size = Vector3(0.36, 1.2, 0.36)
		frage.shape = form
		frage.collision_mask = Kaempfer.EBENE_WELT
		frage.transform.origin = ort + Vector3.UP * 0.7
		lauf.pruefe(raum.intersect_shape(frage).is_empty(), was + " steht frei")
		for p in f.plaetze:
			if p.stueck:
				# Sofort, sonst liegt es noch in der Gruppe der greifbaren Dinge
				p.stueck.free()
				p.stueck = null
		for j: int in f._da.keys():
			f._raeume(j)
		var p: Dictionary = f.plaetze[0]
		var alle := f.stellen
		f.stellen = [alle[i]]
		p.erase("zuletzt")
		p.erase("stelle")
		held.global_position = ort + Vector3(60, 0, 0)
		f._fuelle(p)
		f.stellen = alle
		lauf.pruefe(p.stueck != null, was + " wird belegt")
		if p.stueck == null:
			continue
		f._da.clear()
		var greift := false
		for w in 12:
			held.global_position = ort + Vector3(1.1, 0.02, 0).rotated(Vector3.UP, w * TAU / 12.0)
			held.schaue_an(p.stueck.griffpunkt())
			held._process(0.0)
			held.haende._suche_ziel()
			greift = greift or held.haende.ziel == p.stueck
		lauf.pruefe(greift, was + " ist zu greifen")
		p.stelle = i
	held.set_physics_process(true)
	await lauf.physics_frame


## Aufgegessen: Das nächste kommt an einer anderen Stelle, und nie vor seinen Augen
func test_nachschub() -> void:
	var z := await Zonenlauf.neu(lauf, 2)
	var f := _fund(z)
	f.set_process(false)
	var held := Spiel.fistus
	held.set_physics_process(false)
	var p: Dictionary = f.plaetze[0]
	var alt: int = p.stelle
	var ort: Vector3 = f.stellen[alt][0]
	f.entnimm(p.stueck)
	held.global_position = ort + Vector3(1.5, 0.02, 0)
	held.schaue_an(ort + Vector3.UP * 0.5)
	held._process(0.0)
	f._process(1.0)
	lauf.pruefe(p.stueck == null and f._da.has(alt), "Vor seinen Augen bleibt der leere Halter stehen")
	held.schaue_an(ort + Vector3(3, 1.6, 0))
	held._process(0.0)
	f._process(1.0)
	lauf.pruefe(not f._da.has(alt), "Schaut er weg, ist der Halter weg")
	f._process(f.dauer)
	lauf.pruefe(p.stueck != null and p.stelle != alt, "Das nächste Gericht liegt woanders")
	lauf.pruefe(not f._sieht(f.stellen[p.stelle][0]), "Und nicht da, wo er gerade hinsieht")
	held.set_physics_process(true)
	await Zonenlauf.weg(z, lauf)
