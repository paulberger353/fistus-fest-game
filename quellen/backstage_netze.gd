extends SceneTree
## Backt den Durchblick vom Bühneneingang (modelle/backstage_durchblick.res) und die Räume (modelle/backstage_fein.res):
##   godot --headless --path . -s quellen/backstage_netze.gd


func _initialize() -> void:
	_backe.call_deferred()


func _backe() -> void:
	# Erst jetzt laden, vorher kennt die Engine die Autoloads noch nicht
	var lager: GDScript = load("res://skripte/welt/netzlager.gd")
	var blick: GDScript = load("res://skripte/zonen/backstage_durchblick.gd")
	var kacheln: Array = blick.baue_netze()
	_zaehle("Durchblick", kacheln)
	var fehler: int = lager.speichere(blick.DATEI, {"kacheln": {"alles": kacheln}}, blick.QUELLEN)
	print(error_string(fehler), ", ", FileAccess.get_file_as_bytes("res://modelle/%s.res" % blick.DATEI).size() / 1024, " KB")
	fehler = maxi(fehler, await _backe_raeume(lager))
	quit(fehler)


## Baut Zone 3 einmal ganz ohne fertige Netze und sichert, was dabei entsteht
func _backe_raeume(lager: GDScript) -> int:
	var fein: GDScript = load("res://skripte/zonen/backstage_fein.gd")
	var raum: GDScript = load("res://skripte/zonen/backstage_raum.gd")
	var kulisse: GDScript = load("res://skripte/welt/kulisse.gd")
	DirAccess.remove_absolute("res://modelle/%s.res" % fein.LAGER)
	lager.leeren()
	kulisse.leeren()
	root.add_child(load("res://szenen/zone3_backstage.tscn").instantiate())
	for i in 4:
		await process_frame
	var netze := {}
	for n: String in kulisse._fertig:
		if n.begins_with("backstage_") and not raum._zerlegt.has(n):
			netze[n] = kulisse._fertig[n]
	var kacheln: Dictionary = raum._zerlegt.duplicate()
	for n: String in kacheln:
		_zaehle(n, kacheln[n])
	kacheln[fein.wortstempel()] = []
	var fehler: int = lager.speichere(fein.LAGER, {"netze": netze, "kacheln": kacheln}, fein.QUELLEN)
	print(netze.size(), " einzelne Netze, ", error_string(fehler), ", ", FileAccess.get_file_as_bytes("res://modelle/%s.res" % fein.LAGER).size() / 1024, " KB")
	return fehler


func _zaehle(name_: String, kacheln: Array) -> void:
	var summe := 0
	for t: Dictionary in kacheln:
		for m: ArrayMesh in t.values():
			summe += m.surface_get_array_len(0) / 3
	print("%8d Dreiecke in %d Kacheln: %s" % [summe, kacheln.size(), name_])
