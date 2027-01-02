extends RefCounted
## Fistus als Filmfigur: gleiche Maße und Farben wie die Spielfigur, Finger, Blick, Mimik und Kleidung.

var lauf: SceneTree


func _figur(z: Dictionary) -> Filmfigur:
	var f := Filmfigur.neu(z)
	lauf.root.add_child(f)
	f.atem = 0.0
	return f


func _sichtbar(f: Filmfigur) -> Array:
	return f.skelett.find_children("*", "MeshInstance3D", false, false).filter(func(m: MeshInstance3D) -> bool: return m.visible)


static func _dreiecke(netze: Array) -> int:
	return netze.reduce(func(n: int, m: MeshInstance3D) -> int: return n + m.mesh.get_faces().size() / 3, 0)


## Jede Stufe zeigt genau Körper, Krawatte, Hände und Kopf, 2- bis 4-mal so fein wie im Spiel und mit denselben Maßen
func test_stufen() -> void:
	var skelette := {}
	for s in range(1, 5):
		var f := _figur({"stufe": s, "kleidung": []})
		var netze := _sichtbar(f)
		var figur := Figur.spielfigur("fistus")
		lauf.root.add_child(figur)
		Aussehen.wende_an(figur, s, [])
		var spiel := figur.skelett.find_children("*", "MeshInstance3D", true, false).filter(func(m: MeshInstance3D) -> bool: return m.visible)
		var mal := float(_dreiecke(netze)) / _dreiecke(spiel)
		lauf.pruefe(mal >= 2.0 and mal <= 4.0, "Stufe %d: %d statt %d Dreiecke, %.1f-mal so viele" % [s, _dreiecke(netze), _dreiecke(spiel), mal])
		var gross := AABB()
		# Die Filmhände sind offen, im Spiel sind es Fäuste: gemessen wird bis zum Handgelenk
		for m: MeshInstance3D in netze.filter(func(n: MeshInstance3D) -> bool: return n.name != "haende"):
			gross = m.get_aabb() if gross.size == Vector3.ZERO else gross.merge(m.get_aabb())
		var klein: AABB = figur.skelett.find_children("*", "MeshInstance3D", false, false)[0].get_aabb()
		lauf.pruefe(absf(gross.position.y - klein.position.y) < 0.02 and absf(gross.size.x - klein.size.x) < 0.04, "Stufe %d: gleich breit und gleich tief wie im Spiel, %s und %s" % [s, gross, klein])
		for k: String in ["Hips", "Spine", "Head", "LeftHand", "RightFoot"]:
			var a := f.skelett.get_bone_global_rest(f.skelett.find_bone(k)).origin
			var b := figur.skelett.get_bone_global_rest(figur.skelett.find_bone(k)).origin
			skelette[k] = a.distance_to(b) < 0.001
		lauf.pruefe(not false in skelette.values(), "Die Knochen sitzen gleich %s" % [skelette])
		f.free()
		figur.free()


## Haut, Hemd und Hose haben im Film genau die Farbwerte der Spielfigur und dieselben Materialien
func test_farben() -> void:
	var f := _figur({"stufe": 1, "kleidung": []})
	var figur := Figur.spielfigur("fistus")
	lauf.root.add_child(figur)
	Aussehen.wende_an(figur, 1, [])
	var spiel := figur.skelett.find_children("*", "MeshInstance3D", true, false).filter(func(m: MeshInstance3D) -> bool: return m.visible)
	var im_film := _farben(_sichtbar(f))
	var im_spiel := _farben(spiel)
	for t: Array in [["Haut", "#dba583"], ["Hemd", "#ddd6cb"], ["Hose", "#2e2c36"], ["Krawatte", "#c2141c"]]:
		var ton := Color(t[1]).to_rgba32() >> 8
		lauf.pruefe(im_film.keys().any(func(k: int) -> bool: return im_spiel.has(k) and _gleich(k, ton)), "%s %s ist im Film genau derselbe Wert wie im Spiel" % t)
	var stoffe := func(netze: Array) -> Dictionary:
		var d := {}
		for m: MeshInstance3D in netze:
			for i in m.mesh.get_surface_count():
				d[m.get_active_material(i)] = true
		return d
	var fremd: Array = stoffe.call(_sichtbar(f)).keys().filter(func(m: Material) -> bool: return not m in [Materialien.hole("Farbe"), Materialien.hole("Flecken"), Materialien.hole("Spiegel"), Materialien.hole("Glas"), Materialien.hole("Leuchten")])
	lauf.pruefe(fremd.is_empty(), "Nur Materialien des Spiels %s" % [fremd])
	f.free()
	figur.free()


## Vertexfarben als sRGB ohne Alpha, Wert -> Zahl der Ecken
static func _farben(netze: Array) -> Dictionary:
	var d := {}
	for m: MeshInstance3D in netze:
		for i in m.mesh.get_surface_count():
			var c: Variant = m.mesh.surface_get_arrays(i)[Mesh.ARRAY_COLOR]
			if c != null:
				for k: Color in c:
					var w := k.linear_to_srgb().to_rgba32() >> 8
					d[w] = d.get(w, 0) + 1
	return d


## Dunkle Kanäle sind als lineare Bytes im Modell gespeichert und deshalb um einige Stufen gerundet
static func _gleich(a: int, b: int) -> bool:
	for k in 3:
		if absi((a >> (k * 8) & 255) - (b >> (k * 8) & 255)) > 8:
			return false
	return true


## Hände erreichen ihr Ziel, Finger beugen sich einzeln, Augen schauen auf den Punkt, der Mund hört auf die Laute
func test_fuehren() -> void:
	var f := _figur({"stufe": 1, "kleidung": []})
	f.schielen = 0.0
	f.clip("stehen")
	for seite: String in ["Left", "Right"]:
		var v := 1.0 if seite == "Left" else -1.0
		var ziel := Vector3(0.16 * v, 1.35, 0.32)
		f.arm(seite, ziel, Vector3(0.6 * v, 1.0, 0.0), Vector3(-0.3 * v, 0.6, 0.7), Vector3(0.5 * v, 0.2, 0.6))
		f.handform(seite, "gestreckt")
		f.zeige()
		lauf.pruefe(f.handort(seite).origin.distance_to(ziel) < 0.01, "%s: das Handgelenk liegt %.1f mm daneben" % [seite, f.handort(seite).origin.distance_to(ziel) * 1000.0])
		lauf.pruefe((-f.handort(seite).basis.z.normalized()).angle_to(Vector3(-0.3 * v, 0.6, 0.7)) < 0.1, "%s: die Finger zeigen in die Richtung" % seite)
		var spitze := _knochen(f, seite + "IndexDistal")
		var ring := _knochen(f, seite + "RingDistal")
		f.finger(seite, 0, Vector3(70, 80, 50))
		f.zeige()
		var hin := (_knochen(f, seite + "IndexDistal") - spitze).dot(-f.handort(seite).basis.y.normalized())
		lauf.pruefe(hin > 0.02 and _knochen(f, seite + "RingDistal").distance_to(ring) < 0.001, "%s: nur der Zeigefinger beugt sich zur Handfläche, %.1f cm" % [seite, hin * 100.0])
	f.blick = Vector3(0.4, 1.9, 1.5)
	f.zeige()
	for seite: String in ["Left", "Right"]:
		var auge := f.augenort(seite)
		lauf.pruefe((-auge.basis.z).angle_to(f.blick - auge.origin) < 0.03, "%s: das Auge schaut hin, %.1f Grad daneben" % [seite, rad_to_deg((-auge.basis.z).angle_to(f.blick - auge.origin))])
	lauf.pruefe(Filmfigur.FORMEN.all(func(n: String) -> bool: return f._kopf.find_blend_shape_by_name(n) >= 0), "Alle Formen des Gesichts sind da")
	f.laut("o")
	f.zeige()
	lauf.pruefe(f._kopf.get_blend_shape_value(f._kopf.find_blend_shape_by_name("mund_spitz")) > 0.5, "Beim O sind die Lippen rund")
	var ding := Node3D.new()
	f.gib(ding, "Right")
	lauf.pruefe(f.hand("Right").is_ancestor_of(ding) and f.nimm("Right") == ding, "Er hält etwas und gibt es wieder her")
	ding.free()
	f.free()


func _knochen(f: Filmfigur, name_: String) -> Vector3:
	return f.skelett.global_transform * f.skelett.get_bone_global_pose(f.skelett.find_bone(name_)).origin


## Unterwäsche statt Hemd, Hose und Krawatte, Flecken und Fundstücke bleiben
func test_kleidung() -> void:
	var f := _figur({"stufe": 3, "kleidung": ["pylon", "armbinde"], "waesche": true, "flecken": {"blut": 0.4}, "nass": 1.0})
	var namen := _sichtbar(f).map(func(m: Node) -> String: return String(m.name))
	lauf.pruefe("waesche_2" in namen and not namen.any(func(n: String) -> bool: return n.begins_with("hemd") or n.begins_with("krawatte") or n == "hose"), "Er steht in Unterwäsche da %s" % [namen])
	lauf.pruefe(f.skelett.find_children("*", "BoneAttachment3D", false, false).filter(func(n: Node) -> bool: return n.has_meta("teil")).size() == 2, "Pylon und Armbinde trägt er weiter")
	lauf.pruefe(is_equal_approx(Materialien.hole("Flecken").get_shader_parameter("blut"), 0.4), "Das Blut ist auch da")
	f.uebernimm({"stufe": 2, "kleidung": [], "waesche": false, "flecken": {}, "nass": 0.0})
	namen = _sichtbar(f).map(func(m: Node) -> String: return String(m.name))
	lauf.pruefe("hemd_2" in namen and "hose" in namen and not "waesche_2" in namen, "Wieder angezogen, Stufe 2")
	f.free()


## Auch im Spiel: Unterwäsche an und aus, ohne dass die Stufe verloren geht
func test_waesche_im_spiel() -> void:
	var figur := Figur.spielfigur("fistus")
	lauf.root.add_child(figur)
	Aussehen.wende_an(figur, 3, [])
	Aussehen.unterwaesche(figur, true, [])
	var netze := figur.skelett.find_children("*", "MeshInstance3D", false, false)
	lauf.pruefe(netze.filter(func(m: Node) -> bool: return m.has_meta("aussehen") and not m.is_queued_for_deletion()).is_empty() and netze[0].mesh == Aussehen._netze[22], "Unterhemd und Boxershorts, keine Krawatte")
	Aussehen.unterwaesche(figur, false, [])
	lauf.pruefe(figur.skelett.find_children("*", "MeshInstance3D", false, false)[0].mesh == Aussehen._netze[3], "Danach wieder das Hemd der Stufe 3")
	figur.free()
