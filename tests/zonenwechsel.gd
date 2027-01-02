extends SceneTree
## Misst das freie Spiel: viele Zonenwechsel nacheinander, Ladezeit und Speicher, danach Beenden und Weiterfeiern am selben Ort.
## Aufruf: godot --headless --fixed-fps 60 --path . -s tests/zonenwechsel.gd -- WECHSEL

## Runde durch alle Türen: [Zone, Tür dort, Blende]
const RUNDE := [[1, "club", "streifen"], [4, "vorplatz", "streifen"], [3, "club", "tuer"], [4, "backstage", "tuer"], [3, "buehne", "buehne"], [4, "buehne", "buehne"]]

var spiel: Node


func _initialize() -> void:
	_los.call_deferred()


func _warte(sekunden: float) -> void:
	for i in int(sekunden * 60.0):
		await physics_frame


func _los() -> void:
	spiel = root.get_node("Spiel")
	spiel.setze_uebungsstand(4)
	spiel.stand.merker.fest = "danach"
	spiel.speichere()
	spiel.lies_stand()
	spiel.springe_frei(2)
	while spiel.laedt or not spiel.laeuft():
		await process_frame
	await _warte(5.0)
	var zahl := OS.get_cmdline_user_args()[0].to_int()
	var mitte: Array[float] = []
	var laengste := 0.0
	var anfang := []
	for i in zahl:
		var r: Array = RUNDE[i % RUNDE.size()]
		var ab := Time.get_ticks_msec()
		spiel.wechsle(r[0], r[1], r[2])
		while spiel.laedt or not spiel.laeuft():
			await process_frame
		var dauer := (Time.get_ticks_msec() - ab) / 1000.0
		mitte.append(dauer)
		laengste = maxf(laengste, dauer)
		await _warte(4.0)
		if i % RUNDE.size() == RUNDE.size() - 1:
			var werte := [i + 1, OS.get_static_memory_usage() / 1048576.0, Performance.get_monitor(Performance.OBJECT_COUNT), Performance.get_monitor(Performance.OBJECT_NODE_COUNT), Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT), Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT)]
			if anfang.is_empty():
				anfang = werte
			print("nach %d Wechseln: %.1f MB, %d Objekte, %d Knoten, %d verwaist, %d Ressourcen" % werte)
	var summe := 0.0
	for d in mitte:
		summe += d
	print("Ladezeit im Mittel %.2f s, höchstens %.2f s" % [summe / zahl, laengste])
	# Beenden und Weiterfeiern
	var f: Node3D = spiel.fistus
	f.global_position = Vector3(-6.0, 0.05, 5.0)
	spiel.koerper.pegel = 63.0
	await _warte(0.5)
	var hier := f.global_position
	spiel.ins_menue()
	while spiel.laedt:
		await process_frame
	spiel.lies_stand()
	print("Menü bietet Weiterfeiern an: ", spiel.stand_ist_frei())
	spiel.lade_stand()
	while spiel.laedt or not spiel.laeuft():
		await process_frame
	await _warte(0.2)
	print("Weiterfeiern: %.2f m neben dem alten Ort, Zone %d, Pegel %.0f" % [hier.distance_to(spiel.fistus.global_position), spiel.zone.nummer, spiel.koerper.pegel])
	quit(0)
