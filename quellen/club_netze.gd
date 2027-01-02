extends SceneTree
## Backt die Kulissen von Zone 2 und Zone 4 nach modelle/club_fein.res:
##   godot --headless --path . -s quellen/club_netze.gd
## Danach backstage_netze.gd laufen lassen, falls club_kulisse.gd geändert wurde.


func _initialize() -> void:
	_backe.call_deferred()


func _backe() -> void:
	# Erst jetzt laden, vorher kennt die Engine die Autoloads noch nicht
	var fein: GDScript = load("res://skripte/zonen/club_fein.gd")
	var lager: GDScript = load("res://skripte/welt/netzlager.gd")
	var kulisse: GDScript = load("res://skripte/welt/kulisse.gd")
	DirAccess.remove_absolute("res://modelle/%s.res" % fein.LAGER)
	lager.leeren()
	kulisse.leeren()
	root.add_child(load("res://szenen/zone2_club.tscn").instantiate())
	for i in 4:
		await process_frame
	var netze := {}
	for n: String in kulisse._fertig:
		if fein.NAMEN.any(func(a: String) -> bool: return n.begins_with(a)):
			netze[n] = kulisse._fertig[n]
			_zaehle(n, [netze[n]])
	var kacheln := {}
	for s: Array in fein.stuecke():
		kacheln[s[1]] = fein.baue(s)
		_zaehle(s[1], kacheln[s[1]])
	var fehler: int = lager.speichere(fein.LAGER, {"netze": netze, "kacheln": kacheln}, fein.QUELLEN)
	print("gespeichert: ", error_string(fehler), ", ", FileAccess.get_file_as_bytes("res://modelle/%s.res" % fein.LAGER).size() / 1024, " KB")
	quit(fehler)


func _zaehle(name_: String, kacheln: Array) -> void:
	var summe := 0
	for t: Dictionary in kacheln:
		for m: ArrayMesh in t.values():
			summe += m.surface_get_array_len(0) / 3
	print("%8d Dreiecke in %d Kacheln: %s" % [summe, kacheln.size(), name_])
