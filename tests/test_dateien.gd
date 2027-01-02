extends RefCounted
## Prüft Herkunft der Dateien, Schriften und die übertragenen Bewegungen.

const ORDNER := ["modelle", "musik", "ton", "bilder", "schrift"]
const CLIPS := {
	1: "stehen gehen stolzieren laufen rennen plaudern tanzen_1 sitzen sitzen_reden schlag_links schlag_rechts staender treffer_brust treffer_kopf umfallen_1 aufheben benutzen schieben ducken knien purzeln",
	2: "arme_verschraenkt telefon kopfschuetteln zuprosten anlehnen rufen haken rueckstoss werfen werfen_links torkeln benommen tragen aufstehen_1 klettern",
	3: "tritt stich hieb hieb_links schwinger rundumschlag jubeln umfallen_2 umfallen_3 liegen aufstehen_2 aufheben_boden ausweichen_links ausweichen_rechts boden_sitzen hinlegen",
}
const SCHLEIFEN := "stehen gehen laufen rennen sitzen torkeln tragen jubeln liegen"

var lauf: SceneTree


## L-TECH-05, die Namen im Abspann prüft test_ende.gd
func test_herkunft_jeder_datei() -> void:
	var eigene := {}
	for zeile in FileAccess.get_file_as_string("res://quellen/erzeugt.txt").split("\n", false):
		eigene[zeile.get_slice(" ", 0)] = zeile.get_slice(" ", 1)
	# Geschnittene Aufnahmen stehen mit Quelle und Prüfsumme in einer eigenen Liste
	for zeile in FileAccess.get_file_as_string("res://quellen/geraeusche.csv").strip_edges().split("\n").slice(1):
		eigene[zeile.get_slice(";", 0)] = "geraeusche.py"
	var fremde := {}
	for zeile in FileAccess.get_file_as_string("res://docs/ASSETS.md").split("\n"):
		if zeile.begins_with("| `"):
			fremde[zeile.get_slice("`", 1)] = true
	for pfad in _dateien():
		lauf.pruefe(eigene.has(pfad) != fremde.has(pfad), "%s steht in genau einer der beiden Listen" % pfad)
	for pfad: String in eigene.keys() + fremde.keys():
		lauf.pruefe(FileAccess.file_exists("res://" + pfad), "%s aus der Liste gibt es" % pfad)
	for skript: String in eigene.values():
		lauf.pruefe(FileAccess.file_exists("res://quellen/" + skript), "Skript %s gibt es" % skript)


## Das Programmsymbol gibt es in sechs Größen, eingetragen im Projekt und im Export
func test_programmsymbol() -> void:
	var ico := FileAccess.get_file_as_bytes("res://bilder/icon.ico")
	var groessen: Array[int] = []
	for i in ico.decode_u16(4):
		var ab := 6 + i * 16
		var laenge := ico.decode_u32(ab + 8)
		var anfang := ico.decode_u32(ab + 12)
		var b := Image.new()
		var gut := b.load_png_from_buffer(ico.slice(anfang, anfang + laenge)) == OK
		groessen.append(b.get_width())
		lauf.pruefe(gut and b.get_width() == b.get_height() and b.get_width() % 256 == ico[ab], "Symbol %d × %d lässt sich lesen" % [b.get_width(), b.get_height()])
		lauf.pruefe(b.get_pixel(0, 0).a < 0.1 and b.get_pixel(b.get_width() / 2, b.get_width() / 2).a > 0.9, "Der Kopf ist freigestellt")
	groessen.sort()
	lauf.pruefe(groessen == [16, 32, 48, 64, 128, 256], "Sechs Größen im Symbol: %s" % [groessen])
	lauf.pruefe(ProjectSettings.get_setting("application/config/icon") == "res://bilder/icon.png", "Symbol steht in project.godot")
	var export := ConfigFile.new()
	export.load("res://export_presets.cfg")
	lauf.pruefe(export.get_value("preset.0.options", "application/icon") == "res://bilder/icon.ico", "Symbol steht im Export")
	lauf.pruefe(export.get_value("preset.0.options", "application/modify_resources"), "Der Export trägt es in die EXE ein")
	lauf.pruefe((load("res://bilder/icon.png") as Texture2D).get_size() == Vector2(256, 256), "icon.png hat 256 Pixel")


func _dateien() -> Array[String]:
	var aus: Array[String] = []
	var offen: Array[String] = []
	offen.assign(ORDNER)
	while offen:
		var o: String = offen.pop_back()
		if not DirAccess.dir_exists_absolute("res://" + o):
			continue
		for unter in DirAccess.get_directories_at("res://" + o):
			offen.append(o + "/" + unter)
		for d in DirAccess.get_files_at("res://" + o):
			if d.get_extension() not in ["import", "uid", "txt"]:
				aus.append(o + "/" + d)
	return aus


func test_schriften_haben_alle_zeichen() -> void:
	for d in ["LilitaOne-Regular", "Bungee-Regular", "CourierPrime-Bold", "Pacifico-Regular"]:
		var s: FontFile = load("res://schrift/%s.ttf" % d)
		for z in "ÄÖÜäöüß„“\"×€":
			lauf.pruefe(s.has_char(z.unicode_at(0)), "%s kennt %s" % [d, z])


func test_bewegungen() -> void:
	var figur := Figur.neu("fistus")
	for nr: int in CLIPS:
		var quelle: Node = load("res://modelle/bewegung_%d.glb" % nr).instantiate()
		var spieler: AnimationPlayer = quelle.find_children("*", "AnimationPlayer")[0]
		lauf.pruefe(spieler.get_animation_list().size() == CLIPS[nr].split(" ").size(), "Zahl der Clips in bewegung_%d" % nr)
		for name: String in CLIPS[nr].split(" "):
			lauf.pruefe(spieler.has_animation(name), "bewegung_%d hat %s" % [nr, name])
			if not spieler.has_animation(name):
				continue
			var a := spieler.get_animation(name)
			if name in SCHLEIFEN.split(" "):
				lauf.pruefe(a.loop_mode == Animation.LOOP_LINEAR, name + " ist eine Schleife")
			var fremd := 0
			for i in a.get_track_count():
				if figur.skelett.find_bone(a.track_get_path(i).get_concatenated_subnames()) < 0:
					fremd += 1
			lauf.pruefe(a.get_track_count() > 0 and fremd == 0, name + " passt auf das Skelett")
		quelle.free()
	figur.free()


func test_liegende_schweben_nicht() -> void:
	var quelle: Node = load("res://modelle/bewegung_3.glb").instantiate()
	lauf.root.add_child(quelle)
	var spieler: AnimationPlayer = quelle.find_children("*", "AnimationPlayer")[0]
	var skelett: Skeleton3D = quelle.find_children("*", "Skeleton3D")[0]
	spieler.play("liegen")
	spieler.advance(0.1)
	var hoehe := (skelett.global_transform * skelett.get_bone_global_pose(skelett.find_bone("Hips"))).origin.y
	lauf.pruefe(hoehe > 0.1 and hoehe < 0.45, "Hüfte liegt bei %.2f m" % hoehe)
	quelle.free()
