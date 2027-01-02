class_name Netzlager
## Fertig gebaute Kulissen auf Platte. Dichte Räume bauen sich in GDScript zu langsam, ihre Netze liegen deshalb
## vorab in modelle/ und werden nur noch geladen. Fehlt die Datei oder passt sie nicht zu den Quellen, wird wie früher gebaut.
## Neu backen nach jeder Änderung an den Quellen: siehe quellen/platz_netze.gd

static var _da := {}


## {"netze": {Name: {matt, hell, glas}}, "kacheln": {Name: [{matt, hell, glas}, …]}} oder leer
static func hole(name_: String, quellen: Array) -> Dictionary:
	if not _da.has(name_):
		_da[name_] = {}
		var pfad := "res://modelle/%s.res" % name_
		if ResourceLoader.exists(pfad):
			var r: Resource = load(pfad)
			if passt(r, quellen):
				_da[name_] = r.get_meta("inhalt")
			else:
				push_warning("%s ist älter als seine Quellen, bitte neu backen" % pfad)
	return _da[name_]


static func leeren() -> void:
	_da.clear()


## Legt die fertigen Netze dorthin, wo Kulisse sie sucht
static func verteile(inhalt: Dictionary) -> void:
	for n: String in inhalt.get("netze", {}):
		if not Kulisse._fertig.has(n):
			Kulisse._fertig[n] = inhalt.netze[n]


## Im fertigen Spiel gibt es keine lesbaren Quellen mehr, dort gilt die Datei immer
static func passt(r: Resource, quellen: Array) -> bool:
	return OS.has_feature("template") or r.get_meta("stempel", "") == stempel(quellen)


static func stempel(quellen: Array) -> String:
	var alles := ""
	for q: String in quellen:
		alles += FileAccess.get_file_as_string(q).replace("\r", "").md5_text()
	return alles.md5_text()


static func speichere(name_: String, inhalt: Dictionary, quellen: Array) -> int:
	var r := Resource.new()
	var fertig := {"netze": {}, "kacheln": {}}
	for n: String in inhalt.get("netze", {}):
		fertig.netze[n] = _packe_alle(inhalt.netze[n])
	for n: String in inhalt.get("kacheln", {}):
		fertig.kacheln[n] = inhalt.kacheln[n].map(_packe_alle)
	r.set_meta("inhalt", fertig)
	r.set_meta("stempel", stempel(quellen))
	return ResourceSaver.save(r, "res://modelle/%s.res" % name_, ResourceSaver.FLAG_COMPRESS)


static func _packe_alle(netze: Dictionary) -> Dictionary:
	var d := {}
	for s: String in netze:
		d[s] = packe(netze[s])
	return d


## Gleiche Ecken zusammenlegen und klein speichern
static func packe(netz: ArrayMesh) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.create_from(netz, 0)
	st.index()
	st.optimize_indices_for_cache()
	return st.commit(null, Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES)


## Zerlegt Netze ohne Ecken-Nummern in Felder von weite Metern, damit wegfällt, was hinter der Kamera oder weit weg liegt
static func kacheln(netze: Dictionary, weite: float) -> Array:
	var felder := {}
	for s: String in netze:
		var a: Array = netze[s].surface_get_arrays(0)
		var p: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
		var teile := {}
		for i in range(0, p.size(), 3):
			var m := (p[i] + p[i + 1] + p[i + 2]) / 3.0
			var f := Vector2i(floori(m.x / weite), floori(m.z / weite))
			if not teile.has(f):
				teile[f] = PackedInt32Array()
			teile[f].append(i)
		for f: Vector2i in teile:
			var b := []
			b.resize(Mesh.ARRAY_MAX)
			for art: int in [Mesh.ARRAY_VERTEX, Mesh.ARRAY_NORMAL, Mesh.ARRAY_COLOR, Mesh.ARRAY_TEX_UV]:
				var alt: Variant = a[art]
				var neu: Variant = alt.slice(0, 0)
				neu.resize(teile[f].size() * 3)
				var n := 0
				for i: int in teile[f]:
					neu[n] = alt[i]
					neu[n + 1] = alt[i + 1]
					neu[n + 2] = alt[i + 2]
					n += 3
				b[art] = neu
			var netz := ArrayMesh.new()
			netz.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, b)
			if not felder.has(f):
				felder[f] = {}
			felder[f][s] = netz
	return felder.values()
