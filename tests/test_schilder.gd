extends RefCounted
## Kein Schild schwebt: Hinter seiner Rückseite sitzt höchstens 3 cm entfernt etwas Sichtbares, eine Wand, ein Pfosten oder ein Ständer.
## Und nichts verdeckt ein Schild oder eine Stelle, an der ein Plakat zum Ruf hängen kann (L-HUMOR-08).
## Gemessen wird an den gezeichneten Netzen, nicht an der Kollision.

const HOECHSTENS := 0.03
const WEIT := 1.5
## So weit vor einem Schild darf nichts Festes hängen, das mehr als diesen Anteil verdeckt
const DAVOR := 0.25
const VERDECKT := 0.12

var lauf: SceneTree
var _dreiecke := {}
## Was zuletzt im Weg hing
var _davor := {}


func test_zone_1() -> void:
	await _zone(1)


func test_zone_2() -> void:
	await _zone(2)


func test_zone_3() -> void:
	await _zone(3)


func test_zone_4() -> void:
	await _zone(4)


func test_freies_spiel() -> void:
	for nr: int in FreiesSpiel.TUEREN:
		await _zone(nr, func() -> void:
			Spiel._setze_stand(Spielstand.aus_daten(Speicher.lies_json("res://tests/stand_ende.json")))
			Spiel.stand.merker.fest = "danach"
			Spiel.stand.zone = nr
			Spiel.koerper.neustart())


func _zone(nr: int, vorher := Callable()) -> void:
	var z := await Zonenlauf.neu(lauf, nr, vorher)
	await Arena.warte(lauf, 0.4)
	var netze := _netze(z)
	var gezaehlt := 0
	var weit := []
	for l: Label3D in z.find_children("*", "Label3D", true, false):
		if not _ist_schild(l):
			continue
		gezaehlt += 1
		var nah := abstand(l, netze)
		if nah > HOECHSTENS:
			weit.append("„%s\" bei %s: %.2f m" % [l.text.replace("\n", " / ").left(40), l.global_position.snappedf(0.01), nah])
	var zu := []
	for l: Label3D in z.find_children("*", "Label3D", true, false):
		if _ist_schild(l):
			var teil := verdeckt(l.global_transform, l.get_aabb(), netze, l)
			if teil > VERDECKT:
				zu.append("„%s\" bei %s: %d %% verdeckt von %s" % [l.text.replace("\n", " / ").left(40), l.global_position.snappedf(0.01), teil * 100, _davor.keys()])
	for s: Dictionary in z.ruf_stellen():
		var teil := verdeckt(z.global_transform * Transform3D(Basis(Vector3.UP, deg_to_rad(s.dreh)), s.ort), AABB(Vector3(-0.31, -0.43, 0.0), Vector3(0.62, 0.86, 0.0)), netze, null)
		if teil > 0.02:
			zu.append("Plakat zum Ruf bei %s: %d %% verdeckt von %s" % [s.ort, teil * 100, _davor.keys()])
	lauf.pruefe(zu.is_empty(), "Zone %d, %d Schilder oder Plakatstellen sind verdeckt:\n    %s" % [nr, zu.size(), "\n    ".join(zu)])
	lauf.pruefe(gezaehlt > 0, "Zone %d hat %d Schilder" % [nr, gezaehlt])
	lauf.pruefe(weit.is_empty(), "Zone %d, %d von %d Schildern schweben:\n    %s" % [nr, weit.size(), gezaehlt, "\n    ".join(weit)])
	await Zonenlauf.weg(z, lauf)


## Namen über Figuren und Anzeigen, die sich zur Kamera drehen, sind keine Schilder
static func _ist_schild(l: Label3D) -> bool:
	if not l.is_visible_in_tree() or l.billboard != BaseMaterial3D.BILLBOARD_DISABLED or l.text.strip_edges().is_empty():
		return false
	var n: Node = l
	while n:
		if n is Figur or n is CharacterBody3D or n.is_in_group("namen"):
			return false
		n = n.get_parent()
	return true


## Kleinster Abstand der Rückseite zu einem fremden Netz dahinter, gemessen an 9 × 7 Punkten
func abstand(l: Label3D, netze: Array) -> float:
	var hinten := 0.0
	var f := l.get_aabb()
	for k in l.get_children():
		if k is MeshInstance3D:
			f = (k.transform * k.mesh.get_aabb())
			hinten = f.position.z
	var mass := l.global_basis.get_scale()
	var zurueck := -l.global_basis.z.normalized()
	var nah := INF
	var feld := (l.global_transform * f).grow(WEIT)
	var in_frage := netze.filter(func(n: Array) -> bool: return n[2].intersects(feld) and not l.is_ancestor_of(n[0]))
	for i in 9:
		for j in 7:
			var von := l.global_transform * Vector3(lerpf(f.position.x, f.end.x, (i + 0.5) / 9.0), lerpf(f.position.y, f.end.y, (j + 0.5) / 7.0), hinten)
			# Ein Stück davor beginnen: Schilder dürfen in der Wand stecken
			var ab := von - zurueck * 0.02 * mass.z
			for n: Array in in_frage:
				var t := _trifft(n, ab, zurueck)
				if t < INF:
					nah = minf(nah, maxf(t - 0.02 * mass.z, 0.0))
			if nah <= 0.0:
				return 0.0
	return nah


## Anteil der Fläche, vor der höchstens DAVOR entfernt etwas Fremdes hängt
func verdeckt(lage: Transform3D, f: AABB, netze: Array, selbst: Node) -> float:
	var vor := lage.basis.z.normalized()
	var feld := (lage * f).grow(DAVOR)
	var oben: Node = selbst
	while oben and not (oben.get_parent() is Zone) and oben.get_parent() and oben.get_parent().get_child_count() < 12:
		oben = oben.get_parent()
	var in_frage := netze.filter(func(n: Array) -> bool: return n[2].intersects(feld) and not (oben and (oben == n[0] or oben.is_ancestor_of(n[0]))))
	var zu := 0
	_davor = {}
	for i in 9:
		for j in 7:
			var ab := lage * Vector3(lerpf(f.position.x, f.end.x, (i + 0.5) / 9.0), lerpf(f.position.y, f.end.y, (j + 0.5) / 7.0), f.end.z) + vor * 0.004
			for n: Array in in_frage:
				if _trifft(n, ab, vor) < DAVOR:
					zu += 1
					_davor[n[0].get_parent().name + "/" + n[0].name] = true
					break
	return zu / 63.0


func _trifft(n: Array, ab: Vector3, hin: Vector3) -> float:
	var m: Mesh = n[3]
	if not _dreiecke.has(m):
		_dreiecke[m] = m.generate_triangle_mesh()
	var t: TriangleMesh = _dreiecke[m]
	if t == null:
		return INF
	var zurueck: Transform3D = n[1].affine_inverse()
	var o := zurueck * ab
	var r := (zurueck.basis * hin).normalized()
	var s := t.intersect_ray(o, r)
	return ab.distance_to(n[1] * s.position) if not s.is_empty() else INF


## Alles Gezeichnete: [Knoten, Lage, Umriss in der Welt, Netz]
static func _netze(z: Node) -> Array:
	var alle := []
	for g: GeometryInstance3D in z.find_children("*", "GeometryInstance3D", true, false):
		if not g.visible:
			continue
		if g is MeshInstance3D and g.mesh:
			alle.append([g, g.global_transform, g.global_transform * g.mesh.get_aabb(), g.mesh])
		elif g is MultiMeshInstance3D and g.multimesh and g.multimesh.mesh and not g.get_parent() is Menge and not g.is_in_group("menge"):
			for i in g.multimesh.instance_count:
				var t: Transform3D = g.global_transform * g.multimesh.get_instance_transform(i)
				alle.append([g, t, t * g.multimesh.mesh.get_aabb(), g.multimesh.mesh])
	return alle
