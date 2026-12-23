extends SceneTree
## Schreibt die Liste aller Sätze für quellen/sprecher.py: {Stimme: [[Datei, Satz], ...]}
## godot --headless --path . -s quellen/saetze.gd -- SAETZE.json


func _initialize() -> void:
	await process_frame
	var sprecher: GDScript = load("res://skripte/kern/sprecher.gd")
	var ordner: String = sprecher.ORDNER
	var alle: Dictionary = sprecher.alle_saetze()
	var aus := {}
	var zahl := 0
	for s: String in alle:
		aus[s] = []
		for satz: String in alle[s]:
			aus[s].append([(sprecher.pfad(s, satz) as String).trim_prefix(ordner), satz])
			zahl += 1
	FileAccess.open(OS.get_cmdline_user_args()[0], FileAccess.WRITE).store_string(JSON.stringify(aus, " "))
	print("%d Sätze" % zahl)
	quit()
