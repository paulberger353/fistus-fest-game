class_name Netzstufen
## Legt fest, ab welcher Entfernung Godot die vereinfachten Netze nimmt.
## Von selbst rechnet es bei harten Kanten und Vertexfarben so vorsichtig, dass eine Figur erst ab 100 m gröber wird.

## So viele Meter je Einheit der Kantenlänge, mit der Godot rechnet, bei 1080 Zeilen und normalem Blickwinkel
const JE_KANTE := 704.0


## weiten: Meter, ab denen die 1., 2. und 3. Vereinfachung gilt. anteile: höchstens so viel der Dreiecke bleibt dann.
static func waehle(liste: Array, voll: int, weiten: Array, anteile := [0.6, 0.3, 0.14]) -> Dictionary:
	var stufen := {}
	var letzte := voll
	for i in weiten.size():
		for l: PackedInt32Array in liste:
			if l.size() <= voll * float(anteile[i]) or l == liste[-1]:
				if l.size() < letzte:
					stufen[weiten[i] / JE_KANTE] = l
					letzte = l.size()
				break
	return stufen


## Für Netze, die erst im Spiel zusammengesetzt werden
static func rechne(netz: ArrayMesh, weiten: Array, anteile := [0.6, 0.3, 0.14]) -> ArrayMesh:
	var vorlage := ImporterMesh.new()
	for i in netz.get_surface_count():
		vorlage.add_surface(Mesh.PRIMITIVE_TRIANGLES, netz.surface_get_arrays(i), [], {}, netz.surface_get_material(i), "", netz.surface_get_format(i))
	vorlage.generate_lods(60.0, 60.0, [])
	var neu := ArrayMesh.new()
	for i in vorlage.get_surface_count():
		var liste := []
		for j in vorlage.get_surface_lod_count(i):
			liste.append(vorlage.get_surface_lod_indices(i, j))
		var felder := vorlage.get_surface_arrays(i)
		var ecken: Variant = felder[Mesh.ARRAY_INDEX]
		var voll: int = ecken.size() if ecken else felder[Mesh.ARRAY_VERTEX].size()
		neu.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, felder, [], waehle(liste, voll, weiten, anteile), vorlage.get_surface_format(i))
		neu.surface_set_material(i, vorlage.get_surface_material(i))
	return neu


## Dasselbe Netz noch einmal, mit Mimikformen und Vereinfachungen.
## aendere(felder) darf die Ecken einer Fläche umfärben, stufe(liste, voll) gibt die Vereinfachungen neu vor.
static func kopiere(alt: ArrayMesh, aendere := Callable(), stufe := Callable()) -> ArrayMesh:
	var neu := ArrayMesh.new()
	neu.resource_name = alt.resource_name
	neu.blend_shape_mode = alt.blend_shape_mode
	for i in alt.get_blend_shape_count():
		neu.add_blend_shape(alt.get_blend_shape_name(i))
	for i in alt.get_surface_count():
		var roh := RenderingServer.mesh_get_surface(alt.get_rid(), i)
		var liste := []
		var stufen := {}
		for l: Dictionary in roh.get("lods", []):
			liste.append(_ecken(l.index_data, roh.vertex_count <= 65536))
			stufen[l.edge_length] = liste[-1]
		if stufe.is_valid():
			stufen = stufe.call(liste, alt.surface_get_array_index_len(i))
		var felder := alt.surface_get_arrays(i)
		if aendere.is_valid():
			aendere.call(felder)
		neu.add_surface_from_arrays(alt.surface_get_primitive_type(i), felder, alt.surface_get_blend_shape_arrays(i), stufen, alt.surface_get_format(i))
		neu.surface_set_material(i, alt.surface_get_material(i))
		neu.surface_set_name(i, alt.surface_get_name(i))
	return neu


## Zerlegt ein Netz, das sich durch den ganzen Raum zieht, in Felder von weite Metern. Dann fällt weg, was hinter der
## Kamera liegt. Je Netz wird einmal gerechnet. Nur für Netze ohne Ecken-Nummern, wie Kulisse sie baut.
static func teile(m: MeshInstance3D, weite: float) -> void:
	var netz := m.mesh as ArrayMesh
	if not netz.has_meta("felder"):
		var teile_ := {}
		var felder := netz.surface_get_arrays(0)
		var ecken: PackedVector3Array = felder[Mesh.ARRAY_VERTEX]
		for i in range(0, ecken.size(), 3):
			var mitte := (ecken[i] + ecken[i + 1] + ecken[i + 2]) / 3.0
			var feld := Vector2i(floori(mitte.x / weite), floori(mitte.z / weite))
			if not teile_.has(feld):
				teile_[feld] = PackedInt32Array()
			teile_[feld].append(i)
		var netze: Array[ArrayMesh] = []
		for feld: Vector2i in teile_:
			var a := []
			a.resize(Mesh.ARRAY_MAX)
			for art: int in [Mesh.ARRAY_VERTEX, Mesh.ARRAY_NORMAL, Mesh.ARRAY_COLOR, Mesh.ARRAY_TEX_UV]:
				var neu: Variant = felder[art].duplicate()
				neu.resize(teile_[feld].size() * 3)
				var n := 0
				for i: int in teile_[feld]:
					for e in 3:
						neu[n] = felder[art][i + e]
						n += 1
				a[art] = neu
			var teil := ArrayMesh.new()
			teil.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
			netze.append(teil)
		netz.set_meta("felder", netze)
	for teil: ArrayMesh in netz.get_meta("felder"):
		var k: MeshInstance3D = m.duplicate()
		k.mesh = teil
		m.add_sibling(k)
	m.queue_free()


static func _ecken(roh: PackedByteArray, klein: bool) -> PackedInt32Array:
	if not klein:
		return roh.to_int32_array()
	var e := PackedInt32Array()
	e.resize(roh.size() / 2)
	for i in e.size():
		e[i] = roh.decode_u16(i * 2)
	return e
