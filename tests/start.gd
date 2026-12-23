extends SceneTree
## Kleiner Testlauf ohne Zusatzpakete. Aufruf: godot --headless --path . -s tests/start.gd
## Führt in jeder Datei tests/test_*.gd alle Methoden aus, die mit test_ beginnen.
## Nur einzelne Dateien: Namen anhängen, etwa -- test_ton test_werte

var fehler := 0
var geprueft := 0


func _initialize() -> void:
	_lauf.call_deferred()


func _lauf() -> void:
	var nur := OS.get_cmdline_user_args()
	for datei in DirAccess.get_files_at("res://tests"):
		if not (datei.begins_with("test_") and datei.ends_with(".gd")):
			continue
		if not nur.is_empty() and not datei.get_basename() in nur:
			continue
		var skript: GDScript = load("res://tests/" + datei)
		if skript == null or not skript.can_instantiate():
			fehler += 1
			printerr("FEHLER  %s lässt sich nicht laden" % datei)
			continue
		var fall: Object = skript.new()
		fall.lauf = self
		for m in fall.get_method_list():
			if m.name.begins_with("test_"):
				var vorher := fehler
				var zuvor := geprueft
				await fall.call(m.name)
				if geprueft == zuvor:
					fehler += 1
					printerr("  %s hat nichts geprüft" % m.name)
				print("%s  %s.%s" % ["ok    " if fehler == vorher else "FEHLER", datei.get_basename(), m.name])
	await create_timer(0.3).timeout
	print("ERGEBNIS: %d Prüfungen, %d Fehler" % [geprueft, fehler])
	quit(1 if fehler > 0 or geprueft == 0 else 0)


func pruefe(ok: bool, text: String) -> void:
	geprueft += 1
	if not ok:
		fehler += 1
		printerr("  Prüfung fehlgeschlagen: ", text)
