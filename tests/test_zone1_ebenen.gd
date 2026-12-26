extends RefCounted
## Grundriss des Vorplatzes: zwei Höhen, Rundwege, Kampfplätze, keine leere Fläche

var lauf: SceneTree


func _zone() -> Zone:
	# Nicht neues_spiel(), das lädt nebenher die echte Zone und hält den Baum an
	Spiel.zufall.seed = 3
	Spiel._setze_stand(Spielstand.new())
	Spiel.stand.dauerhaft.pflichtbier = true
	Spiel._prueft_angriffe = false
	var z: Zone = load("res://skripte/zonen/zone1.gd").new()
	lauf.root.add_child(z)
	Ton.musik("")
	for i in 4:
		await lauf.physics_frame
	for k: Node in lauf.get_nodes_in_group("figuren") + [Spiel.fistus]:
		k.process_mode = Node.PROCESS_MODE_DISABLED
	for i in 2:
		await lauf.physics_frame
	return z


func _weg(z: Zone, von: Vector3, bis: Vector3) -> PackedVector3Array:
	var karte := z.netz.get_navigation_map()
	var ende := Time.get_ticks_msec() + 20000
	while NavigationServer3D.map_get_path(karte, von, bis, true).is_empty() and Time.get_ticks_msec() < ende:
		await lauf.physics_frame
	return NavigationServer3D.map_get_path(karte, von, bis, true)


## Beide Runden im Westen und Osten, in beide Richtungen, dazu jede Höhe
func test_rundwege() -> void:
	var z := await _zone()
	var west := [Vector3(-10, 0, 5), Vector3(-22, 0, 10), Vector3(-33, 0, 6.2), Vector3(-31, 1.2, -1.9), Vector3(-22.4, 3.4, -1), Vector3(-19.2, 3.4, -3.1), Vector3(-11.8, 0, -3.1)]
	var ost := [Vector3(14, 0, 1), Vector3(22, 0, 1), Vector3(28, 0.6, -4), Vector3(28, 0, -9.4), Vector3(27, 0, 8), Vector3(27, 0, 18), Vector3(3, 0, 17.4), Vector3(3, 0, 11)]
	for runde: Array in [west, ost]:
		for i in runde.size():
			for paar: Array in [[runde[i], runde[(i + 1) % runde.size()]], [runde[(i + 1) % runde.size()], runde[i]]]:
				var w := await _weg(z, paar[0], paar[1])
				lauf.pruefe(not w.is_empty() and w[-1].distance_to(paar[1]) < 0.7, "Weg von %s nach %s endet bei %s" % [paar[0], paar[1], w[-1] if not w.is_empty() else null])
	z.free()


## Fistus läuft beide Aufgänge hoch und wieder herunter und fällt nirgends durch das Geländer
func test_gehen_und_gelaender() -> void:
	var z := await _zone()
	var g := CharacterBody3D.new()
	g.collision_layer = 0
	g.collision_mask = Kaempfer.EBENE_WELT
	g.floor_snap_length = 0.35
	var form := CollisionShape3D.new()
	var kapsel := CapsuleShape3D.new()
	kapsel.radius = 0.35
	kapsel.height = 1.8
	form.shape = kapsel
	form.position.y = 0.9
	g.add_child(form)
	lauf.root.add_child(g)
	for weg: Array in [[Vector3(-11.6, 0.05, -3.13), Vector3(-22, 3.4, -3.13)], [Vector3(-22, 3.45, -3.13), Vector3(-11.6, 0, -3.13)],
			[Vector3(-33, 0.05, 6), Vector3(-33, 1.2, -2)], [Vector3(-30.8, 1.25, -3.2), Vector3(-24, 3.4, -3.2)], [Vector3(-24, 3.45, -3.2), Vector3(-30.8, 1.2, -3.2)],
			[Vector3(28, 0.05, 0.6), Vector3(28, 0.6, -4)], [Vector3(28, 0.65, -4), Vector3(28, 0, -8.8)]]:
		g.position = weg[0]
		await _laufe(g, weg[1] - weg[0], 6.0)
		lauf.pruefe(Kaempfer.weit(g.position, weg[1]) < 1.5 or absf(g.position.y - weg[1].y) < 0.1 and Vector2(g.position.x - weg[0].x, g.position.z - weg[0].z).length() > Vector2(weg[1].x - weg[0].x, weg[1].z - weg[0].z).length() - 1.5, "Von %s nach %s, steht bei %s" % [weg[0], weg[1], g.position])
	# Gegen jedes Geländer rennen
	for p: Array in [[Vector3(-23, 3.45, 0), Vector3(0, 0, 1)], [Vector3(-23, 3.45, 0), Vector3(1, 0, 0)], [Vector3(-23, 3.45, -1), Vector3(-1, 0, 0)], [Vector3(-23, 3.45, 0), Vector3(0, 0, -1)],
			[Vector3(-19, 3.45, -3.1), Vector3(0, 0, 1)], [Vector3(-19, 3.45, -3.1), Vector3(0, 0, -1)], [Vector3(-15.4, 1.8, -3.1), Vector3(0, 0, 1)], [Vector3(-15.4, 1.8, -3.1), Vector3(0, 0, -1)],
			[Vector3(-28, 2.4, -3.2), Vector3(0, 0, 1)], [Vector3(-31.5, 1.25, -2), Vector3(0, 0, 1)]]:
		g.position = p[0]
		await _laufe(g, p[1] * 5.0, 6.0)
		lauf.pruefe(g.position.y > p[0].y - 0.8, "Von %s nach %s gerannt, steht bei %s" % [p[0], p[1], g.position])
	g.free()
	z.free()


func _laufe(g: CharacterBody3D, weg: Vector3, tempo: float) -> void:
	var flach := Vector3(weg.x, 0, weg.z)
	g.velocity = Vector3.ZERO
	for i in int(flach.length() / tempo * 60.0 * 1.4):
		await lauf.physics_frame
		var v := flach.normalized() * tempo
		g.velocity = Vector3(v.x, -0.5 if g.is_on_floor() else g.velocity.y - 0.16, v.z)
		g.move_and_slide()


func _belegt(z: Zone, m: Vector3, g: Vector3) -> bool:
	var f := PhysicsShapeQueryParameters3D.new()
	var k := BoxShape3D.new()
	k.size = g
	f.shape = k
	f.transform.origin = m
	f.collision_mask = Kaempfer.EBENE_WELT
	return not z.get_world_3d().direct_space_state.intersect_shape(f, 1).is_empty()


func test_kampfplaetze_sind_frei() -> void:
	var z := await _zone()
	for p in PlatzEbenen.KAMPFPLAETZE:
		var m := p.get_center()
		for i in 64:
			var o := p.position + Vector2(0.5 + i % 8, 0.5 + i / 8) * p.size / 8.0
			lauf.pruefe(not _belegt(z, Vector3(o.x, 1.0, o.y), Vector3(p.size.x / 8.0 - 0.1, 1.2, p.size.y / 8.0 - 0.1)), "Kampfplatz um %s ist bei %s frei" % [m, o])
	z.free()


const RASTER := 0.25


## Legt ein Raster über alle Räume des Grundrisses. Belegt ist, wo etwas Festes 0,3 bis 1,8 m über dem Boden steht.
## Gibt jedes größte leere Quadrat über 5 × 5 m zurück, das nicht auf einem eingetragenen Kampfplatz liegt.
func _leere_quadrate(z: Zone) -> Array[Rect2]:
	var riss := z.bau.riss
	var r := riss.ausdehnung()
	var n := Vector2i((r.size / RASTER).round())
	var frei := PackedInt32Array()
	frei.resize(n.x * n.y)
	var f := PhysicsShapeQueryParameters3D.new()
	var k := BoxShape3D.new()
	k.size = Vector3(RASTER - 0.01, 1.5, RASTER - 0.01)
	f.shape = k
	f.collision_mask = Kaempfer.EBENE_WELT | Kaempfer.EBENE_FIGUREN
	for y in n.y:
		for x in n.x:
			var p := r.position + Vector2(x + 0.5, y + 0.5) * RASTER
			var hoehe := -INF
			for raum in riss.raeume:
				if raum.flaeche.has_point(p):
					hoehe = maxf(hoehe, raum.hoehe)
			if hoehe == -INF or riss.kampfplaetze.any(func(q: Rect2) -> bool: return q.has_point(p)):
				continue
			f.transform.origin = Vector3(p.x, hoehe + 1.05, p.y)
			# Leute laufen herum und zählen nicht
			if z.get_world_3d().direct_space_state.intersect_shape(f).any(func(t: Dictionary) -> bool: return t.collider is StaticBody3D):
				continue
			var i := y * n.x + x
			frei[i] = 1 if x == 0 or y == 0 else 1 + mini(frei[i - 1], mini(frei[i - n.x], frei[i - n.x - 1]))
	var leer: Array[Rect2] = []
	while true:
		var b := 0
		for i in frei.size():
			if frei[i] > frei[b]:
				b = i
		if frei[b] * RASTER <= 5.0:
			return leer
		var q := Rect2(r.position + Vector2(b % n.x + 1 - frei[b], b / n.x + 1 - frei[b]) * RASTER, Vector2.ONE * frei[b] * RASTER)
		leer.append(q)
		for i in frei.size():
			if frei[i] > 0 and q.intersects(Rect2(r.position + Vector2(i % n.x + 1 - frei[i], i / n.x + 1 - frei[i]) * RASTER, Vector2.ONE * frei[i] * RASTER)):
				frei[i] = 0
	return leer


## Mehr als 5 × 5 m am Stück sind nur auf den Kampfplätzen leer, auch auf Straße, Dach und Parkwiese
func test_keine_leere_flaeche() -> void:
	var z := await _zone()
	var leer := _leere_quadrate(z)
	lauf.pruefe(leer.is_empty(), "Leere Flächen: %s" % [leer.map(func(q: Rect2) -> String: return "%.2f m bei x %.1f, z %.1f (%s)" % [q.size.x, q.get_center().x, q.get_center().y, z.bau.riss.raum_bei(Vector3(q.get_center().x, 0, q.get_center().y))])])
	z.free()


func test_karte() -> void:
	var z := await _zone()
	var riss := z.bau.riss
	lauf.pruefe(riss.raeume.size() == 15 and riss.entdeckungen.size() == 7, "%d Räume, %d Entdeckungen" % [riss.raeume.size(), riss.entdeckungen.size()])
	for e in riss.raeume + riss.entdeckungen:
		lauf.pruefe(Texte.gibt_es(e.name), "Text zu %s" % e.name)
	for p: Array in [[Vector3(-23, 3.4, -1), "raum.dach"], [Vector3(-31, 1.2, -2), "raum.laderampe"], [Vector3(28, 0.6, -4), "raum.pavillon"], [Vector3(28, 0, 6), "raum.park"], [Vector3(6, 0, -10), "raum.eingang"]]:
		lauf.pruefe(riss.raum_bei(p[0]) == p[1], "%s ist %s" % [p[0], riss.raum_bei(p[0])])
	z.free()


## Vom Dach geworfen: Auf dem Platz trifft es. Wer hinter einer Mauer steht, auch dicht dran, bekommt nichts ab
func test_wurf_vom_dach() -> void:
	var z := await _zone()
	for p: Array in [[Vector3(-13.6, 0, 0.6), true], [Vector3(-19.2, 0, 2.6), false], [Vector3(-12.4, 0, -8), false]]:
		var g := Gast.neu()
		g.position = p[0]
		z.add_child(g)
		g.set_physics_process(false)
		g.set_process(false)
		var t := Treffer.neu(null, "leicht", 5.0)
		var von := Vector3(-20.6, 5.0, 0.0) if p[1] else Vector3(-20.6, 4.0, 2.6)
		var vorher := g.leben
		var ziel: Vector3 = g.mitte()
		if p[0].z < -4:
			von = Vector3(-9.0, ziel.y, -8)
		var wurf := Geschoss.neu(t, null, von, (ziel - von).normalized() * 30.0)
		wurf.schwere = 0.0
		wurf.process_mode = Node.PROCESS_MODE_ALWAYS
		z.add_child(wurf)
		for i in 60:
			await lauf.physics_frame
		lauf.pruefe(not is_instance_valid(wurf), "Der Wurf ist gelandet")
		lauf.pruefe((g.leben < vorher) == p[1], "Wurf auf %s: Leben %.0f statt %.0f" % [p[0], g.leben, vorher])
		g.free()
	z.free()
