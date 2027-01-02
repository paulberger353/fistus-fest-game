extends RefCounted
## Prüft quellen/geraeusche.csv gegen die Dateien: kein errechneter Laut, Länge, Lautheit und Spitze im Rahmen,
## häufige Laute in mindestens fünf Fassungen, jede Quelldatei mit Lizenz in docs/ASSETS.md.

const CSV := "res://quellen/geraeusche.csv"
## Alles andere in „ton" steht in der CSV. Ausnahmen:
## Gebrabbel ist Sprachsynthese (quellen/sprache.py), Sätze ebenso (quellen/sprecher.py), Kenney-Klänge stehen in ASSETS.md
const HAEUFIG := ["fistus_ruelpsen", "fistus_schlag", "fistus_schmerz", "fistus_husten", "fistus_lachen", "fistus_kotzen",
	"mann_tief_schmerz", "mann_hell_schmerz", "frau_schmerz", "kotze_platscht"]

var lauf: SceneTree


func _zeilen() -> Array:
	var zeilen := []
	for z in FileAccess.get_file_as_string(CSV).strip_edges().split("\n").slice(1):
		zeilen.append(z.split(";"))
	return zeilen


func test_kein_errechneter_laut() -> void:
	var gelistet := {}
	for z: PackedStringArray in _zeilen():
		gelistet["res://" + z[0]] = true
	var assets := FileAccess.get_file_as_string("res://docs/ASSETS.md")
	var erzeugt := FileAccess.get_file_as_string("res://quellen/erzeugt.txt")
	lauf.pruefe(not erzeugt.contains(" ton.py") and not erzeugt.contains(" stimme.py"), "keine errechneten Töne in erzeugt.txt")
	var fremd := []
	var offen := ["res://ton"]
	while not offen.is_empty():
		var ordner: String = offen.pop_back()
		for d in DirAccess.get_directories_at(ordner):
			offen.append(ordner + "/" + d)
		for d in DirAccess.get_files_at(ordner):
			if not d.get_extension() in ["wav", "ogg", "mp3"]:
				continue
			var pfad := ordner + "/" + d
			var kurz := pfad.trim_prefix("res://")
			if not (gelistet.has(pfad) or d.contains("_brabbeln_") or assets.contains("`%s`" % kurz) or erzeugt.contains(kurz + " sprecher.py")):
				fremd.append(kurz)
	lauf.pruefe(fremd.is_empty(), "%d Dateien ohne Herkunft: %s" % [fremd.size(), ", ".join(fremd.slice(0, 8))])


func test_dateien_wie_gelistet() -> void:
	var zeilen := _zeilen()
	lauf.pruefe(zeilen.size() > 500, "%d Zeilen in der Liste" % zeilen.size())
	var falsch := []
	for z: PackedStringArray in zeilen:
		var pfad := "res://" + z[0]
		if FileAccess.get_sha256(pfad) != z[8]:
			falsch.append(z[0] + " Prüfsumme")
			continue
		var s := AudioStreamWAV.load_from_file(ProjectSettings.globalize_path(pfad), {"compress/mode": 0})
		var spitze := 0
		var roh := s.data
		for i in roh.size() / 2:
			spitze = maxi(spitze, absi(roh.decode_s16(i * 2)))
		var db := linear_to_db(spitze / 32768.0)
		var lufs := z[4].to_float()
		if absf(s.get_length() - z[3].to_float()) > 0.01 or s.get_length() > 20.1:
			falsch.append(z[0] + " Länge %.2f" % s.get_length())
		if db > -1.4 or db < -16.0:
			falsch.append(z[0] + " Spitze %.1f" % db)
		if lufs > -11.0 or lufs < -27.0:
			falsch.append(z[0] + " Lautheit %.1f" % lufs)
	lauf.pruefe(falsch.is_empty(), "%d Abweichungen: %s" % [falsch.size(), ", ".join(falsch.slice(0, 8))])


func test_haeufige_laute() -> void:
	for name: String in HAEUFIG:
		var zahl: int = Ton._fassungen.get(name, []).size()
		lauf.pruefe(zahl >= 5, "%s hat %d Fassungen" % [name, zahl])


func test_lizenzen() -> void:
	var assets := FileAccess.get_file_as_string("res://docs/ASSETS.md")
	var quellen := {}
	for z: PackedStringArray in _zeilen():
		for nr in z[7].split(" "):
			quellen[nr] = true
	var fehlt := quellen.keys().filter(func(nr: String) -> bool: return not assets.contains("https://freesound.org/s/%s/" % nr))
	lauf.pruefe(fehlt.is_empty(), "%d Quellen, ohne Eintrag: %s" % [quellen.size(), ", ".join(fehlt.slice(0, 8))])
