extends SceneTree
## Kleiner Testlauf ohne Zusatzpakete. Aufruf: godot --headless --path . -s tests/start.gd
## Führt in jeder Datei tests/test_*.gd alle Methoden aus, die mit test_ beginnen.
## Nur einzelne Dateien oder Prüfungen: Namen anhängen, etwa -- test_ton test_werte.test_einleser

var fehler := 0
var geprueft := 0


func _initialize() -> void:
	_lauf.call_deferred()


func _lauf() -> void:
	var nur := Array(OS.get_cmdline_user_args())
	for datei in DirAccess.get_files_at("res://tests"):
		if not (datei.begins_with("test_") and datei.ends_with(".gd")):
			continue
		var name_ := datei.get_basename()
		var ganz := nur.is_empty() or name_ in nur
		if not ganz and not nur.any(func(n: String) -> bool: return n.begins_with(name_ + ".")):
			continue
		var skript: GDScript = load("res://tests/" + datei)
		if skript == null or not skript.can_instantiate():
			fehler += 1
			printerr("FEHLER  %s lässt sich nicht laden" % datei)
			continue
		var fall: Object = skript.new()
		fall.lauf = self
		for m in fall.get_method_list():
			if m.name.begins_with("test_") and (ganz or "%s.%s" % [name_, m.name] in nur):
				var vorher := fehler
				var zuvor := geprueft
				await fall.call(m.name)
				_melde_ab(fall)
				if geprueft == zuvor:
					fehler += 1
					printerr("  %s hat nichts geprüft" % m.name)
				if paused:
					# Sonst stehen alle folgenden Prüfungen still und scheitern ohne eigene Schuld
					paused = false
					fehler += 1
					printerr("  %s lässt das Spiel angehalten zurück" % m.name)
				print("%s  %s.%s" % ["ok    " if fehler == vorher else "FEHLER", name_, m.name])
	await create_timer(0.3).timeout
	print("ERGEBNIS: %d Prüfungen, %d Fehler" % [geprueft, fehler])
	quit(1 if fehler > 0 or geprueft == 0 else 0)


## Was eine Prüfung an den Ereignissen mithört, hört danach auf. Sonst rufen alle folgenden ins Leere.
func _melde_ab(fall: Object) -> void:
	var ereignisse := root.get_node("Ereignisse")
	for s in ereignisse.get_signal_list():
		for c in ereignisse.get_signal_connection_list(s.name):
			if c.callable.get_object() == fall:
				ereignisse.disconnect(s.name, c.callable)


func pruefe(ok: bool, text: String) -> void:
	geprueft += 1
	if not ok:
		fehler += 1
		printerr("  Prüfung fehlgeschlagen: ", text)
