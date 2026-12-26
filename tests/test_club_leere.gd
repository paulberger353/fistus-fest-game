extends RefCounted
## Keine leere Fläche über 5 × 5 m in Halle, Empore und Anbauten, außer auf den eingetragenen Kampfplätzen.
## Es zählt, was man sieht: alles Feste, das mindestens 0,3 m aus dem Boden ragt. Leute zählen nicht.

const RASTER := 0.25
const HOECHSTENS := 5.0

var lauf: SceneTree


func test_leere() -> void:
	var z := await Zonenlauf.neu(lauf, 2)
	await Arena.warte(lauf, 0.3)
	# Für den Raster muss alles zu sehen sein, auch was von hier aus ausgeblendet ist
	z.funde.set_process(false)
	for k: Node3D in z.raum.anbauten.knoten.values():
		k.visible = true
	var unten := _raster(z, 0.0)
	var oben := _raster(z, ClubAnbauten.OBEN)
	lauf.pruefe(unten.has(_feld(Vector2(13.6, 8.4))) and not unten.has(_feld(Vector2(9.1, -7.1))), "Das Sofa steht im Raster, Albrechts Kampfplatz ist frei")
	for r: Array in [["Halle", Rect2(-15, -12, 30, 24), unten], ["Kühlraum", ClubAnbauten.KUEHL, unten], ["Leergut", ClubAnbauten.LEERGUT, unten], ["Spielecke", ClubAnbauten.SPIEL, unten],
			["Klos", ClubAnbauten.KLOS, unten], ["Gasse", ClubAnbauten.GASSE, unten], ["Raucherhof", ClubAnbauten.HOF, unten], ["Empore West", ClubAnbauten.WEST, oben], ["Empore Süd", ClubAnbauten.SUED, oben]]:
		var q := _groesstes_quadrat(r[1], r[2])
		lauf.pruefe(q[0] < HOECHSTENS, "%s: %.2f m leeres Quadrat ab %s" % [r[0], q[0], q[1]])
	await Zonenlauf.weg(z, lauf)


func _feld(p: Vector2) -> Vector2i:
	return Vector2i((p / RASTER).floor())


## Alle Felder, in denen etwas Festes zwischen 0,3 und 2 m über dem Boden zu sehen ist
func _raster(z: Zone, boden: float) -> Dictionary:
	var voll := {}
	for m: MeshInstance3D in z.find_children("*", "MeshInstance3D", true, false):
		if not m.is_visible_in_tree() or m.mesh == null or _gehoert_zu_leuten(m, z) or _ist_licht(m):
			continue
		var box := m.global_transform * m.get_aabb()
		if box.end.y < boden + 0.3 or box.position.y > boden + 2.0:
			continue
		for s in m.mesh.get_surface_count():
			var a := m.mesh.surface_get_arrays(s)
			var p: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
			p = m.global_transform * p
			var n: PackedInt32Array = a[Mesh.ARRAY_INDEX] if a[Mesh.ARRAY_INDEX] else PackedInt32Array(range(p.size()))
			for i in range(0, n.size() - 2, 3):
				_trage_ein(voll, p[n[i]], p[n[i + 1]], p[n[i + 2]], boden)
	return voll


func _trage_ein(voll: Dictionary, a: Vector3, b: Vector3, c: Vector3, boden: float) -> void:
	if maxf(a.y, maxf(b.y, c.y)) < boden + 0.3 or minf(a.y, minf(b.y, c.y)) > boden + 2.0:
		return
	var von := _feld(Vector2(minf(a.x, minf(b.x, c.x)), minf(a.z, minf(b.z, c.z))))
	var bis := _feld(Vector2(maxf(a.x, maxf(b.x, c.x)), maxf(a.z, maxf(b.z, c.z))))
	for x in range(von.x, bis.x + 1):
		for y in range(von.y, bis.y + 1):
			if (bis.x - von.x) * (bis.y - von.y) <= 1 or _deckt(a, b, c, Vector2(x + 0.5, y + 0.5) * RASTER, boden):
				voll[Vector2i(x, y)] = true
	# Senkrechte Flächen haben von oben keine Breite, sie zählen an ihren Kanten
	for k: Array in [[a, b], [b, c], [c, a]]:
		var schritte := ceili(k[0].distance_to(k[1]) / (RASTER * 0.5))
		for i in schritte + 1:
			var p: Vector3 = k[0].lerp(k[1], float(i) / maxi(schritte, 1))
			if p.y >= boden + 0.3 and p.y <= boden + 2.0:
				voll[_feld(Vector2(p.x, p.z))] = true


## Liegt der Punkt unter dem Dreieck, und ist es dort zwischen 0,3 und 2 m hoch?
func _deckt(a: Vector3, b: Vector3, c: Vector3, p: Vector2, boden: float) -> bool:
	var u := Vector2(b.x - a.x, b.z - a.z)
	var v := Vector2(c.x - a.x, c.z - a.z)
	var n := u.cross(v)
	if absf(n) < 0.0001:
		return false
	var w := p - Vector2(a.x, a.z)
	var s := w.cross(v) / n
	var t := u.cross(w) / n
	var hoch := a.y + (b.y - a.y) * s + (c.y - a.y) * t - boden
	return s >= 0.0 and t >= 0.0 and s + t <= 1.0 and hoch >= 0.3 and hoch <= 2.0


func _gehoert_zu_leuten(n: Node, z: Node) -> bool:
	while n != null and n != z:
		if n is Kaempfer or n is Menge or n is Fistus:
			return true
		n = n.get_parent()
	return false


## Laser, Nebel und Lichtkegel sind durchsichtig
func _ist_licht(m: MeshInstance3D) -> bool:
	var s := m.get_active_material(0)
	return s is BaseMaterial3D and s.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED


func _groesstes_quadrat(r: Rect2, voll: Dictionary, kampfplaetze: Array[Rect2] = ClubAnbauten.KAMPFPLAETZE) -> Array:
	var von := _feld(r.position)
	var bis := _feld(r.end)
	var bestes := 0
	var wo := Vector2.ZERO
	var seite := {}
	for x in range(von.x, bis.x):
		for y in range(von.y, bis.y):
			var f := Vector2i(x, y)
			var mitte := (Vector2(f) + Vector2(0.5, 0.5)) * RASTER
			if voll.has(f) or kampfplaetze.any(func(k: Rect2) -> bool: return k.has_point(mitte)):
				continue
			var n: int = 1 + mini(seite.get(f + Vector2i.LEFT, 0), mini(seite.get(f + Vector2i.UP, 0), seite.get(f - Vector2i.ONE, 0)))
			seite[f] = n
			if n > bestes:
				bestes = n
				wo = Vector2(f - Vector2i(n - 1, n - 1)) * RASTER
	return [bestes * RASTER, wo]


## Ausgeblendet wird nur, was er von dort aus nicht sehen kann
func test_blende() -> void:
	var z := await Zonenlauf.neu(lauf, 2)
	var a: ClubAnbauten = z.raum.anbauten
	for r: Array in [["Halle", Vector3(0, 1.7, 6), ["kuehl", "leergut", "spiel", "hof", "empore"], ["gasse"]], ["Empore", Vector3(-13, 5.4, 0), ["hof", "empore"], ["kuehl", "leergut", "spiel", "gasse", "hofhaus"]],
			["Klos", Vector3(4, 1.7, 16), ["gasse", "hof", "spiel"], ["kuehl", "leergut"]], ["Hof", Vector3(20, 1.7, 5), ["gasse", "hof", "vorplatz", "hofhaus"], ["spiel"]], ["Kühlraum", Vector3(-19, 1.7, -7), ["kuehl", "leergut"], []],
			["Eingang", Vector3(-12, 1.7, 11.2), ["hof", "empore", "leergut"], ["spiel", "gasse", "kuehl"]], ["Durchgang", Vector3(-5, 1.7, 11.2), ["spiel"], []], ["An der Stahltür", Vector3(13.5, 5.4, 10), ["hof", "hofhaus"], []], ["Außentreppe", Vector3(17, 5.0, 9), ["hof", "gasse"], []]]:
		a.blende(r[1])
		for k: String in r[2]:
			lauf.pruefe(a.knoten[k].visible, "%s: %s ist zu sehen" % [r[0], k])
		for k: String in r[3]:
			lauf.pruefe(not a.knoten[k].visible, "%s: %s kostet nichts" % [r[0], k])
	await Zonenlauf.weg(z, lauf)


## Pfützen dürfen glänzen, große Böden nicht: Flach betrachtet malt der Glanz (stoffe.gdshaderinc) sonst weiße Zacken über die ganze Fläche.
func test_boeden_stumpf() -> void:
	var z := await Zonenlauf.neu(lauf, 2)
	const GLAENZT := [Kulisse.METALL, Kulisse.LACK, Kulisse.GLAS, Kulisse.NASS]
	var glanz := 0.0
	var ganz := 0.0
	var wo := {}
	for m: MeshInstance3D in z.find_children("*", "MeshInstance3D", true, false):
		if m.mesh == null or m.skeleton != NodePath("") and m.get_node_or_null(m.skeleton) is Skeleton3D:
			continue
		for i in m.mesh.get_surface_count():
			var a := m.mesh.surface_get_arrays(i)
			if a[Mesh.ARRAY_TEX_UV] == null or a[Mesh.ARRAY_VERTEX] == null:
				continue
			var p: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
			var uv: PackedVector2Array = a[Mesh.ARRAY_TEX_UV]
			var nr: PackedInt32Array = a[Mesh.ARRAY_INDEX] if a[Mesh.ARRAY_INDEX] else PackedInt32Array(range(p.size()))
			for k in range(0, nr.size(), 3):
				if uv[nr[k]].y < 2.5:
					continue
				var kreuz := (p[nr[k + 1]] - p[nr[k]]).cross(p[nr[k + 2]] - p[nr[k]])
				var ort := m.global_transform * p[nr[k]]
				# Nur Bodenplatten: waagerecht, auf Höhe der Halle oder der Empore
				if absf(kreuz.y) < kreuz.length() * 0.99 or minf(absf(ort.y), absf(ort.y - ClubAnbauten.OBEN)) > 0.03:
					continue
				ganz += kreuz.length() / 2.0
				if int(uv[nr[k]].y - 2.5) in GLAENZT:
					glanz += kreuz.length() / 2.0
					var feld := Vector2i(int(ort.x / 8.0), int(ort.z / 8.0))
					wo[feld] = wo.get(feld, 0.0) + kreuz.length() / 2.0
	lauf.pruefe(ganz > 700.0, "Geprüfter Boden: %.0f m²" % ganz)
	lauf.pruefe(wo.values().all(func(q: float) -> bool: return q < 16.0), "Glänzender Boden: %.0f m², je 8 m: %s" % [glanz, wo])
	await Zonenlauf.weg(z, lauf)
