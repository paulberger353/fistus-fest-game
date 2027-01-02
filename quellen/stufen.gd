@tool
extends EditorScenePostImport
## Läuft beim Import und setzt die Entfernungen aus skripte/welt/netzstufen.gd.
## Eingetragen als import_script/path in den .import-Dateien, im fertigen Spiel steckt nur das Ergebnis.

## Meter, ab denen die 1., 2. und 3. Vereinfachung gilt, bei 1080 Zeilen und normalem Blickwinkel
const FIGUR := [8.0, 16.0, 30.0]
## So viele Dreiecke bleiben einer Figur dann höchstens, egal wie fein sie nah ist
const FIGUR_ZIEL := [7500, 3300, 1200]
const DING := [12.0, 24.0, 42.0]


func _post_import(szene: Node) -> Object:
	var fertig := {}
	for m: MeshInstance3D in szene.find_children("*", "MeshInstance3D", true, false):
		if not fertig.has(m.mesh):
			var weiten := DING if m.skin == null else FIGUR
			var netz: Mesh = m.mesh
			fertig[netz] = Netzstufen.kopiere(netz, Callable(), func(liste: Array, voll: int) -> Dictionary:
				if weiten == DING:
					return Netzstufen.waehle(liste, voll, weiten, [0.6, 0.3, 0.14])
				var aus := Netzstufen.waehle(liste, voll, weiten, _anteile(voll))
				if aus.size() < 2 and netz.get_surface_count() == 1:
					return Netzstufen.waehle(_nach_form(netz), voll, weiten, _anteile(voll))
				return aus)
		m.mesh = fertig[m.mesh]
	return szene


## Viele Farbgrenzen halten Godot vom Vereinfachen ab. In der Ferne zählt nur die Form, also rechnet es dort ohne Farben.
static func _nach_form(netz: Mesh) -> Array:
	var alles := netz.surface_get_arrays(0)
	var form := []
	form.resize(Mesh.ARRAY_MAX)
	for feld in [Mesh.ARRAY_VERTEX, Mesh.ARRAY_NORMAL, Mesh.ARRAY_INDEX]:
		form[feld] = alles[feld]
	var vorlage := ImporterMesh.new()
	vorlage.add_surface(Mesh.PRIMITIVE_TRIANGLES, form)
	vorlage.generate_lods(180.0, 180.0, [])
	return range(vorlage.get_surface_lod_count(0)).map(func(i: int) -> PackedInt32Array: return vorlage.get_surface_lod_indices(0, i))


## voll: Zahl der Ecken. Anteile der Dreiecke je Stufe, nie mehr als bei den einfachen Figuren
static func _anteile(voll: int) -> Array:
	var aus := []
	for i in 3:
		aus.append(minf([0.6, 0.3, 0.14][i], FIGUR_ZIEL[i] * 3.0 / voll))
	return aus
