@tool
extends EditorScenePostImport
## Läuft beim Import und setzt die Entfernungen aus skripte/welt/netzstufen.gd.
## Eingetragen als import_script/path in den .import-Dateien, im fertigen Spiel steckt nur das Ergebnis.

## Meter, ab denen die 1., 2. und 3. Vereinfachung gilt, bei 1080 Zeilen und normalem Blickwinkel
const FIGUR := [8.0, 16.0, 30.0]
const DING := [12.0, 24.0, 42.0]


func _post_import(szene: Node) -> Object:
	var fertig := {}
	for m: MeshInstance3D in szene.find_children("*", "MeshInstance3D", true, false):
		if not fertig.has(m.mesh):
			var weiten := DING if m.skin == null else FIGUR
			fertig[m.mesh] = Netzstufen.kopiere(m.mesh, Callable(), func(liste: Array, voll: int) -> Dictionary: return Netzstufen.waehle(liste, voll, weiten))
		m.mesh = fertig[m.mesh]
	return szene
