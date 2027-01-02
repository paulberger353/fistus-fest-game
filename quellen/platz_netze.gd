extends SceneTree
## Backt die Kulissen von Zone 1 nach modelle/platz_fein.res:
##   godot --headless --path . -s quellen/platz_netze.gd
## Danach einmal importieren ist nicht nötig, die Datei ist schon im Format der Engine.


func _initialize() -> void:
	_backe.call_deferred()


func _backe() -> void:
	# Erst jetzt laden, vorher kennt die Engine die Autoloads noch nicht
	var PlatzFein: GDScript = load("res://skripte/zonen/platz_fein.gd")
	var Netzlager: GDScript = load("res://skripte/welt/netzlager.gd")
	var Kulisse: GDScript = load("res://skripte/welt/kulisse.gd")
	DirAccess.remove_absolute("res://modelle/%s.res" % PlatzFein.LAGER)
	Netzlager.leeren()
	Kulisse.leeren()
	var z: Node = load("res://szenen/zone1_draussen.tscn").instantiate()
	root.add_child(z)
	for i in 4:
		await process_frame
	var netze := {}
	for n: String in Kulisse._fertig:
		if PlatzFein.NAMEN.any(func(a: String) -> bool: return n.begins_with(a)):
			netze[n] = Kulisse._fertig[n]
	var kacheln := {}
	var summe := 0
	for s: Array in PlatzFein.stuecke():
		kacheln[s[0]] = PlatzFein.baue(s)
		var teil := 0
		for t: Dictionary in kacheln[s[0]]:
			for m: ArrayMesh in t.values():
				teil += m.surface_get_array_len(0) / 3
		print("%8d Dreiecke in %3d Kacheln: %s" % [teil, kacheln[s[0]].size(), s[0]])
		summe += teil
	for n: String in netze:
		if n.begins_with("fein_") or n.begins_with("moebel_"):
			var teil := 0
			for m: ArrayMesh in netze[n].values():
				teil += m.surface_get_array_len(0) / 3
			print("%8d Dreiecke: %s" % [teil, n])
	print("%8d Dreiecke in Kacheln, %d benannte Netze" % [summe, netze.size()])
	var fehler: int = Netzlager.speichere(PlatzFein.LAGER, {"netze": netze, "kacheln": kacheln}, PlatzFein.QUELLEN)
	print("gespeichert: ", error_string(fehler), ", ", FileAccess.get_file_as_bytes("res://modelle/%s.res" % PlatzFein.LAGER).size() / 1024, " KB")
	quit(fehler)
