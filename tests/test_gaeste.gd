extends RefCounted
## Prüft die 24 Gästemodelle, ihre Auswahl und die Hemdfarbe.

const DICKE := ["gast_03", "gast_06", "gast_11", "gast_16", "gast_20", "gast_24"]

var lauf: SceneTree


static func _netze(f: Figur) -> Array:
	return f.skelett.find_children("*", "MeshInstance3D", true, false).filter(func(m: MeshInstance3D) -> bool: return m.skin != null)


## Größter Abstand der Rumpfecken von der Mitte: seitlich und nach vorn
static func _bauch(f: Figur) -> Vector2:
	var aus := Vector2.ZERO
	for m: MeshInstance3D in _netze(f):
		var teile := m.mesh.surface_get_arrays(0)
		var knochen: PackedInt32Array = teile[Mesh.ARRAY_BONES]
		var orte: PackedVector3Array = teile[Mesh.ARRAY_VERTEX]
		for i in orte.size():
			if m.skin.get_bind_name(knochen[i * knochen.size() / orte.size()]) in ["Hips", "Spine", "Chest"] and orte[i].y > 0.95 and orte[i].y < 1.1:
				aus = aus.max(Vector2(absf(orte[i].x), orte[i].z))
	return aus


func test_alle_modelle() -> void:
	lauf.pruefe(Gast.MODELLE.size() == 24, "24 Gäste in der Liste")
	var mass := {}
	for nr in range(1, 25):
		var name_ := "gast_%02d" % nr
		lauf.pruefe(ResourceLoader.exists("res://modelle/%s.glb" % name_) and Gast.MODELLE.has(name_), name_ + " gibt es")
		var f := Figur.spielfigur(name_, Gast.HEMDEN[0])
		var netze := _netze(f)
		var dreiecke := 0
		var hemd := 0
		var fest := 0
		var hoch := 0.0
		for m: MeshInstance3D in netze:
			dreiecke += m.mesh.get_faces().size() / 3
			hoch = maxf(hoch, m.get_aabb().end.y)
			for c: Color in m.mesh.surface_get_arrays(0)[Mesh.ARRAY_COLOR]:
				hemd += int(c.a < 0.01)
				fest += int(c.a > 0.99)
				if c.a >= 0.01 and c.a <= 0.99:
					lauf.pruefe(false, "%s: Alpha %.2f" % [name_, c.a])
					break
		lauf.pruefe(dreiecke > 8000 and dreiecke <= 16000, "%s hat %d Dreiecke" % [name_, dreiecke])
		# In der Ferne reichen gröbere Netze, sonst wird der Vorplatz zu teuer
		var stufen: Array = RenderingServer.mesh_get_surface(netze[0].mesh.get_rid(), 0).get("lods", [])
		lauf.pruefe(stufen.size() >= 2 and stufen[-1].index_data.size() / 6 < dreiecke * 0.35 and stufen[-1].edge_length < 0.06, "%s wird in der Ferne gröber: %s" % [name_, stufen.map(func(s: Dictionary) -> int: return s.index_data.size() / 6)])
		lauf.pruefe(netze.size() == 1 and fest > 0 and (hemd > 0) != (name_ in Gast.EINMALIG), "%s: Oberteil umfärbbar, %d Ecken" % [name_, hemd])
		lauf.pruefe(hoch > 1.75 and hoch < 1.9, "%s ist %.2f m hoch" % [name_, hoch])
		for k in Bewegungen.ARME + Bewegungen.RUMPF + ["Hips", "LeftFoot", "RightFoot"]:
			lauf.pruefe(f.skelett.find_bone(k) >= 0, "%s hat Knochen %s" % [name_, k])
		mass[name_] = _bauch(f)
		f.free()
	# Der schmalste Dicke ist deutlich breiter und tiefer als der stärkste andere
	var dick := Vector2(9, 9)
	var schlank := Vector2.ZERO
	for n: String in mass:
		if n in DICKE:
			dick = dick.min(mass[n])
		else:
			schlank = schlank.max(mass[n])
	lauf.pruefe(dick.x > schlank.x * 1.1 and dick.y > schlank.y * 1.1, "Dicke %s gegen andere %s (halbe Breite, Tiefe vorn)" % [dick, schlank])


func test_auswahl() -> void:
	var a := await Arena.neu(lauf)
	Gast._da.clear()
	var alle: Array[Gast] = []
	var gesehen := {}
	for i in 12:
		alle.append(Gast.neu("meckerer"))
		gesehen[alle[-1].modell] = alle[-1].ton_farbe
	lauf.pruefe(gesehen.size() == 12 and not gesehen.has("gast_13"), "12 Meckerer sind 12 Modelle: %s" % [gesehen.keys()])
	for i in 12:
		var g := Gast.neu("meckerer")
		lauf.pruefe(g.ton_farbe != gesehen[g.modell], g.modell + " kommt in anderem Hemd wieder")
		alle.append(g)
	var schlaeger := {}
	for i in 14:
		var g := Gast.neu("schlaeger")
		schlaeger[g.modell] = schlaeger.get(g.modell, 0) + 1
		alle.append(g)
	lauf.pruefe(schlaeger.gast_13 == 1 and schlaeger.gast_14 == 1 and schlaeger.gast_15 == 3, "13 und 14 nur einmal zugleich: %s" % [schlaeger])
	lauf.pruefe(Gast.MODELLE.has(Gast._ziehe_modell("mitlaeufer")), "Unbekannte Art bekommt irgendein Modell")
	for g in alle:
		lauf.pruefe(g.stimme == Gast.MODELLE[g.modell][1] and is_equal_approx(g.groesse * 1.8, Gast.MODELLE[g.modell][0]), g.modell + ": Stimme und Größe aus der Liste")
		g.free()
	# Zwei Züge je Gast, damit Läufe mit gleichem Startwert vergleichbar bleiben
	Spiel.zufall.seed = 7
	Gast.neu("aengstlich").free()
	var stand := Spiel.zufall.state
	Spiel.zufall.seed = 7
	Spiel.zufall.randi()
	Spiel.zufall.randi()
	lauf.pruefe(Spiel.zufall.state == stand, "Genau zwei Züge aus dem Zufall")
	await Arena.weg(a, lauf)


func test_in_der_zone() -> void:
	var a := await Arena.neu(lauf)
	var g := Gast.neu("meckerer")
	a.add_child(g)
	g.global_position = Vector3(0, 0, -3)
	await lauf.physics_frame
	var netz: MeshInstance3D = _netze(g.figur)[0]
	lauf.pruefe(netz.get_instance_shader_parameter("hemd") == g.ton_farbe and netz.get_instance_shader_parameter("toenung") == null, "Nur das Hemd ist gefärbt")
	var form: CapsuleShape3D = g.get_node("Form").shape
	lauf.pruefe(is_equal_approx(form.height, 1.8) and is_equal_approx(form.radius, 0.32), "Kollision ist für alle gleich")
	for k: String in ["malte", "runa", "vivi", "ralle", "konstantin"]:
		var n := Gast.mit_namen(k, k, 30.0, Color.RED) if k in ["malte", "runa", "vivi"] else (Ralle.neuer() if k == "ralle" else Konstantin.neuer()) as Gast
		var soll: String = Gast.EIGENE[k][0]
		lauf.pruefe(n.modell == soll, "%s nutzt %s" % [k, n.modell])
		n.free()
	await Arena.weg(a, lauf)


## Der Gast im Hawaiihemd: Danach ist von Hemd und Blüten nichts mehr übrig
func test_hawaiihemd() -> void:
	var a := await Arena.neu(lauf)
	var h := Hawaiigast.neuer()
	a.add_child(h)
	lauf.pruefe(h.modell == "hawaiigast", "Er hat sein eigenes Modell")
	var zaehle := func() -> int:
		var zahl := 0
		for m: MeshInstance3D in _netze(h.figur):
			for s in m.mesh.get_surface_count():
				for c: Color in m.mesh.surface_get_arrays(s)[Mesh.ARRAY_COLOR]:
					zahl += int(Hawaiigast.HEMD.any(func(x: Color) -> bool: return Hawaiigast._gleich(x, c)))
		return zahl
	var vorher: int = zaehle.call()
	h._zieh_hemd_aus()
	lauf.pruefe(vorher > 1000 and zaehle.call() == 0, "Hemd weg: %d Ecken umgefärbt" % vorher)
	await Arena.weg(a, lauf)


## Eine Tönung färbt bei Figuren ohne eigene Hemdfläche auch Haut und Haare. Die bekommen im Spiel darum nie eine.
func test_nur_hemden_sind_gefaerbt() -> void:
	for nummer in [1, 2, 3]:
		var z := await Zonenlauf.neu(lauf, nummer)
		var gefaerbt := 0
		for f: Figur in z.find_children("*", "Figur", true, false):
			var modell := f.name.rstrip("0123456789")
			for m: MeshInstance3D in f.skelett.find_children("*", "MeshInstance3D", true, false):
				var ton: Variant = m.get_instance_shader_parameter("toenung")
				lauf.pruefe(ton == null or ton == Color.WHITE, "Zone %d: %s (%s) ist nicht im Ganzen gefärbt: %s" % [nummer, f.name, modell, ton])
				gefaerbt += int(m.get_instance_shader_parameter("hemd") != null)
		lauf.pruefe(gefaerbt > 0, "Zone %d: Gäste haben bunte Hemden" % nummer)
		await Zonenlauf.weg(z, lauf)
