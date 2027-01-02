extends SceneTree
## Backt die Kleinteile der Halle, Anbauten, Möbel und Seitenbühnen nach modelle/raum_fein.res, die der Räume im Backstage
## nach modelle/backstage_mehr.res:
##   godot --headless --path . -s quellen/raum_netze.gd


func _initialize() -> void:
	_backe.call_deferred()


func _backe() -> void:
	# Erst jetzt laden, vorher kennt die Engine die Autoloads noch nicht
	var fein: GDScript = load("res://skripte/zonen/raum_fein.gd")
	var lager: GDScript = load("res://skripte/welt/netzlager.gd")
	var kulisse: GDScript = load("res://skripte/welt/kulisse.gd")
	for l: String in [fein.LAGER, "backstage_mehr"]:
		DirAccess.remove_absolute("res://modelle/%s.res" % l)
	lager.leeren()
	var netze := {}
	var dinge: Dictionary = fein.dinge()
	for n: String in dinge:
		var k: RefCounted = kulisse.new(hash(n) % 1000)
		dinge[n].call(k)
		netze["raumfein_" + n] = k.netze()
		_zaehle(n, [netze["raumfein_" + n]])
	var kacheln := {}
	for s: Array in fein.stuecke():
		kacheln[s[1]] = fein.baue(s)
		_zaehle(s[1], kacheln[s[1]])
	var fehler := _speichere(lager, fein, {"netze": netze, "kacheln": kacheln})
	var mehr: GDScript = load("res://skripte/zonen/backstage_mehr.gd")
	var raeume := {}
	for r: String in mehr.FREI:
		raeume[r] = mehr.baue(r)
		_zaehle(r, raeume[r])
	quit(maxi(fehler, _speichere(lager, mehr, {"kacheln": raeume})))


func _speichere(lager: GDScript, fuer: GDScript, inhalt: Dictionary) -> int:
	var fehler: int = lager.speichere(fuer.LAGER, inhalt, fuer.QUELLEN)
	print("gespeichert: ", fuer.LAGER, " ", error_string(fehler), ", ", FileAccess.get_file_as_bytes("res://modelle/%s.res" % fuer.LAGER).size() / 1024, " KB")
	return fehler


func _zaehle(name_: String, kacheln: Array) -> void:
	var summe := 0
	for t: Dictionary in kacheln:
		for m: ArrayMesh in t.values():
			summe += m.surface_get_array_len(0) / 3
	print("%8d Dreiecke in %d Kacheln: %s" % [summe, kacheln.size(), name_])
