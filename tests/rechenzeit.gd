extends SceneTree
## Rechenzeit der Spiellogik je Bild, ohne Grafikkarte. Kein Test, nur zum Vergleichen vor und nach Änderungen.
## Aufruf: godot --headless --fixed-fps 60 --path . -s tests/rechenzeit.gd -- 2 kampf   oder   -- 4 party

const BILDER := 500


func _initialize() -> void:
	_miss.call_deferred()


func _miss() -> void:
	var a := OS.get_cmdline_user_args()
	# Ohne Typ: Beim Laden dieses Skripts gibt es die Autoloads noch nicht
	var lauf: GDScript = load("res://tests/zonenlauf.gd")
	var z: Node3D = await lauf.neu(self, int(a[0]) if a.size() > 0 else 2)
	for i in 120:
		await process_frame
	if a.size() > 1 and a[1] == "kampf":
		z.beginne_pruegelei()
		await lauf.einmarsch_vorbei(self)
	elif a.size() > 1:
		z.springe_zu(a[1])
	for i in 60:
		await process_frame
	var zeiten := PackedFloat32Array()
	var summe := 0.0
	for i in BILDER:
		var ab := Time.get_ticks_usec()
		await process_frame
		zeiten.append((Time.get_ticks_usec() - ab) / 1000.0)
		summe += zeiten[-1]
	zeiten.sort()
	print("ZONE %s: Schnitt %.2f ms, schwächste 5 %% ab %.2f, schlechtestes Bild %.2f ms (60 Bilder/s: 16,7)   %d Figuren, %d Knoten" % [" ".join(a), summe / BILDER, zeiten[int(BILDER * 0.95)], zeiten[-1],
		get_nodes_in_group("figuren").size(), Performance.get_monitor(Performance.OBJECT_NODE_COUNT)])
	quit()
