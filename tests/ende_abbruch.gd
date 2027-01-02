extends SceneTree
## Hört an jeder Stelle des Endes mittendrin auf: Pause auf und zu, ins Hauptmenü, dort wieder Weiterfeiern. Prüft, dass nichts hängen bleibt.
## Aufruf: godot --headless --fixed-fps 60 --path . -s tests/ende_abbruch.gd

## [Name, merker.fest, Sprung in der Zone (leer: es kommt von selbst), Sekunden bis zum Abbruch, Phase danach]
const STELLEN := [
	["Sprung vom Pult", "party", "", 3.0, "party"], ["Flug über die Menge", "party", "", 8.0, "party"], ["Tanz", "party", "", 22.0, "party"],
	["Fahrt in den Kopf", "party", "fahrt", 0.8, "party"], ["Freies Spiel davor", "frei", "", 5.0, "frei"],
	["Schlussgag", "frei", "schlussgag", 4.0, "abspann"], ["Blackout", "frei", "schlussgag", 15.6, "abspann"],
	["Partyfotos", "abspann", "", 6.0, "abspann"], ["Urkunde und Bon", "abspann", "", 12.0, "abspann"], ["Abspann", "abspann", "", 28.0, "abspann"],
	["Aufwachen, Lider", "danach", "aufwachen", 1.5, "danach"], ["Aufwachen, Harry", "danach", "aufwachen", 8.0, "danach"], ["Match-Banner", "danach", "match", 0.8, "danach"],
	["Kampf im freien Spiel", "danach", "kampf", 6.0, "danach"], ["Freies Spiel danach", "danach", "", 5.0, "danach"]]

var spiel: Node
var fehler := 0


func _initialize() -> void:
	_los.call_deferred()


func _warte(sekunden: float) -> void:
	for i in int(sekunden * 60.0):
		await physics_frame


func _geladen() -> void:
	while spiel.laedt or not spiel.laeuft():
		await process_frame


func _pruefe(gut: bool, was: String) -> void:
	if not gut:
		fehler += 1
		print("  FEHLER ", was)


func _los() -> void:
	spiel = root.get_node("Spiel")
	for s: Array in STELLEN:
		spiel.setze_uebungsstand(4)
		var m: Dictionary = spiel.stand.merker
		m.fest = s[1]
		if s[2] == "aufwachen":
			m.tuer = "aufwachen"
		spiel.speichere()
		spiel.lies_stand()
		_pruefe(spiel.lade_stand(), "Stand ladbar")
		await _geladen()
		match s[2]:
			"schlussgag":
				await _warte(1.0)
				spiel.zone.springe_zu("schlussgag")
			"fahrt":
				await _warte(20.0)
				if spiel.zone.party:
					spiel.zone.party.ueberspringe()
			"match", "kampf":
				await _warte(1.0)
				spiel.zone.frei.fertig_machen()
				spiel.zone.match_.fordere(spiel.zone.frei.feiernde.broesel)
				if s[2] == "kampf":
					await _warte(1.2)
					_taste(KEY_A)
		await _warte(s[3])
		var szene: Object = spiel.szene
		var lief := str(szene.get_script().get_global_name()) if szene else ("Party" if spiel.zone.party else "Spiel")
		# Pause auf und zu
		var stand_vorher: bool = paused
		spiel.pausiere()
		await _warte(0.3)
		var offen: bool = is_instance_valid(spiel.pause)
		if offen:
			spiel.pause.schliesse()
		await _warte(0.3)
		_pruefe(offen, "die Pause geht nicht auf")
		_pruefe(paused == stand_vorher, "nach der Pause steht der Baum anders als davor")
		# Aufhören
		spiel.ins_menue()
		while spiel.laedt:
			await process_frame
		await _warte(0.5)
		_pruefe(not paused and Engine.time_scale == 1.0, "im Menü: angehalten %s, Zeit %.2f" % [paused, Engine.time_scale])
		_pruefe(spiel.szene == null and spiel.zone == null, "im Menü hängt noch eine Szene")
		var reste := root.get_children().filter(func(n: Node) -> bool: return n is CanvasLayer and n.get_script() and not n.name in ["Hinweise"]).map(func(n: Node) -> String: return "%s (%s)" % [n.name, n.get_script().resource_path.get_file()])
		spiel.lies_stand()
		var phase: String = str(spiel._gespeichert.merker.get("fest", ""))
		_pruefe(phase == s[4], "gespeichert ist „%s“, erwartet „%s“" % [phase, s[4]])
		_pruefe(spiel.stand_ist_frei() or phase in ["party", "abspann"], "Menü bietet kein Weiterfeiern an")
		_pruefe(spiel.lade_stand(), "danach lädt der Stand nicht")
		await _geladen()
		await _warte(2.0)
		var weiter: String = str(spiel.szene.get_script().get_global_name()) if spiel.szene else ("Party" if spiel.zone.party else "Spiel")
		_pruefe(not spiel.koerper.steht_still or phase == "party", "nach dem Laden noch unverwundbar")
		print("%-22s lief %s, danach %s, Reste im Baum: %s" % [s[0], lief, weiter, reste])
		spiel.ins_menue()
		while spiel.laedt:
			await process_frame
	print("ENDE_ABBRUCH %d Stellen, %d Fehler" % [STELLEN.size(), fehler])
	quit(1 if fehler else 0)


func _taste(k: Key) -> void:
	for an: bool in [true, false]:
		var e := InputEventKey.new()
		e.keycode = k
		e.physical_keycode = k
		e.pressed = an
		Input.parse_input_event(e)
		await _warte(0.1)
