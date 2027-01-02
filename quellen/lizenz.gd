extends SceneTree
## Schreibt die Lizenztexte. Aufruf: godot --headless --path . -s quellen/lizenz.gd -- build/LIZENZEN.txt [texte/lizenzen.txt]
## Erste Datei: Godot, alle Zeilen aus docs/ASSETS.md und die Lizenztexte aus schrift/, für das ZIP.
## Zweite Datei: jede Quelle einmal in einer Zeile, für den Abspann.

var fehler := 0


func _init() -> void:
	var ziele := OS.get_cmdline_user_args()
	var fremd := _fremde_dateien()
	var aufnahmen := _aufnahmen()
	var t := "Dieses Programm nutzt die Godot Engine (https://godotengine.org/license).\n\n" + Engine.get_license_text()
	if fremd:
		t += "\n\nFremde Dateien im Spiel:\n"
		for z in fremd:
			t += "\n%s\n  Quelle: %s\n  Lizenz: %s\n  %s\n" % [z[0], z[1], z[3], z[4]]
	if aufnahmen:
		t += "\n\nAufnahmen, aus denen die Geräusche und Laute geschnitten sind (freesound.org, bezogen über FSD50K):\n"
		for z in aufnahmen:
			t += "\n%s\n  Quelle: %s\n  Lizenz: %s\n  %s\n" % [z[0], z[1], z[3], z[2]]
	if DirAccess.dir_exists_absolute("res://schrift"):
		for d in DirAccess.get_files_at("res://schrift"):
			if d.get_extension() == "txt":
				t += "\n\n===== %s =====\n%s\n" % [d, FileAccess.get_file_as_string("res://schrift/" + d)]
	t += "\n\nBestandteile Dritter in der Engine:\n"
	for b in Engine.get_copyright_info():
		for p in b.parts:
			t += "\n%s\n  %s\n  Lizenz: %s\n" % [b.name, "\n  ".join(p.copyright), p.license]
	var l := Engine.get_license_info()
	for k: String in l:
		t += "\n\n===== %s =====\n%s\n" % [k, l[k]]
	_schreiben(ziele[0], t)
	if ziele.size() > 1:
		var kurz: Array[String] = []
		for z in fremd:
			# Von einem Paket reicht der Name, nicht jede Datei daraus
			var zeile := "%s (%s)" % [z[1].get_slice("/", 0).trim_suffix(", Einzelliste unten"), z[3]]
			if zeile not in kurz:
				kurz.append(zeile)
		if aufnahmen:
			kurz.append("%d Aufnahmen von freesound.org, FSD50K (CC0 1.0), alle Namen in LIZENZEN.txt" % aufnahmen.size())
		kurz.append("Godot Engine (MIT)")
		_schreiben(ziele[1], "\n".join(kurz) + "\n")
	quit(fehler)


## Zeilen der Tabelle „Aufnahmen für Geräusche und Laute": Titel, Urheber, Link, Lizenz, Töne
func _aufnahmen() -> Array[PackedStringArray]:
	var aus: Array[PackedStringArray] = []
	for zeile in FileAccess.get_file_as_string("res://docs/ASSETS.md").split("\n"):
		if zeile.begins_with("|") and "freesound.org/s/" in zeile:
			var s := zeile.trim_prefix("|").trim_suffix("|").split("|")
			for i in s.size():
				s[i] = s[i].strip_edges()
			aus.append(s)
	return aus


## Zeilen der Tabelle in ASSETS.md: Datei, Quelle, Stand, Lizenz, Link, Datum
func _fremde_dateien() -> Array[PackedStringArray]:
	var aus: Array[PackedStringArray] = []
	for zeile in FileAccess.get_file_as_string("res://docs/ASSETS.md").split("\n"):
		var s := zeile.trim_prefix("|").trim_suffix("|").split("|")
		if zeile.begins_with("|") and s.size() == 6 and s[0].strip_edges() != "Datei" and not s[0].begins_with("---"):
			for i in 6:
				s[i] = s[i].strip_edges().replace("`", "")
			aus.append(s)
	return aus


func _schreiben(pfad: String, text: String) -> void:
	var f := FileAccess.open(pfad, FileAccess.WRITE)
	if f == null:
		printerr("%s lässt sich nicht schreiben" % pfad)
		fehler = 1
		return
	f.store_string(text)
	f.close()
