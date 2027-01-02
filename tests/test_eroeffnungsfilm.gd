extends RefCounted
## Bilder der Eröffnung: Jede Einstellung zeigt nur, was sie braucht, und bleibt unter dem, was der Club selbst zeigt (Pflichtenheft, Kapitel 3: rund 1,5 Millionen).

const GRENZE := 1000000

var lauf: SceneTree


func test_einstellungen_sind_sparsam() -> void:
	var e := Eroeffnung.new()
	e.starte(lauf.root)
	var film: Eroeffnungsfilm = e.film
	for n in Eroeffnungsfilm.SCHNITTE.size():
		film.stelle(Eroeffnungsfilm.SCHNITTE[n] + 0.3)
		film._bewege(0.016)
		lauf.pruefe(film.einstellung == n, "Einstellung %d läuft" % n)
		var zahl := 0
		for m: Node in film.find_children("*", "GeometryInstance3D", true, false):
			if m.is_visible_in_tree():
				zahl += _dreiecke(m)
		lauf.pruefe(zahl < GRENZE, "Einstellung %d: %d Dreiecke, höchstens %d" % [n, zahl, GRENZE])
	film.stelle(Eroeffnungsfilm.SCHNITTE[3] + 0.3)
	film._bewege(0.016)
	lauf.pruefe(not film._menge.visible and not film._udo.visible and film._nah.visible, "Beim Blick in sein Gesicht rechnet niemand den Saal hinter der Kamera")
	var hemd: Array = film._nah.skelett.find_children("hemd_1", "MeshInstance3D", false, false)
	lauf.pruefe(film._nah is Filmfigur and hemd.size() == 1 and hemd[0].visible and hemd[0].get_active_material(0) == Materialien.hole("Flecken"), "Sein Gesicht gehört der Filmfigur mit den Stoffen des Spiels")
	e.ende()
	await lauf.process_frame


func _dreiecke(m: Node) -> int:
	var netz: Mesh = null
	var mal := 1
	if m is MeshInstance3D:
		netz = m.mesh
	elif m is MultiMeshInstance3D and m.multimesh:
		netz = m.multimesh.mesh
		mal = m.multimesh.visible_instance_count if m.multimesh.visible_instance_count >= 0 else m.multimesh.instance_count
	if netz == null:
		return 0
	var zahl := 0
	for s in netz.get_surface_count():
		var ecken: int = netz.surface_get_array_index_len(s) if netz is ArrayMesh else 0
		if netz is ArrayMesh and ecken == 0:
			ecken = netz.surface_get_array_len(s)
		zahl += ecken / 3
	return zahl * mal
