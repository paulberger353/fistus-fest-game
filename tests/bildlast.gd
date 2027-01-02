extends SceneTree
## Zeichenlast je Zone, Stufe Mittel: 30 feste Stellen in Augenhöhe, sechs Richtungen. Kein Test, nur zum Vergleichen vor und nach Änderungen.
## Aufruf: godot --path . --windowed --resolution 192x108 --audio-driver Dummy -s tests/bildlast.gd -- 2 --stufe=mittel

const STELLEN := 30
const RICHTUNGEN := 6


func _initialize() -> void:
	_miss.call_deferred()


func _miss() -> void:
	var nr := int(OS.get_cmdline_user_args()[0])
	# Ohne Typ: Beim Laden dieses Skripts gibt es die Autoloads noch nicht
	var lauf: GDScript = load("res://tests/zonenlauf.gd")
	var z: Node3D = await lauf.neu(self, nr)
	var fistus: Node3D = root.get_node("Spiel").fistus
	for i in 30:
		await process_frame
	var karte := root.find_world_3d().navigation_map
	var zufall := RandomNumberGenerator.new()
	zufall.seed = 7
	seed(7)
	var kamera := Camera3D.new()
	kamera.fov = 75.0
	kamera.far = 400.0
	z.add_child(kamera)
	kamera.current = true
	var primitive := [0, Vector3.ZERO, 0]
	var aufrufe := [0, Vector3.ZERO, 0]
	var summe := Vector2.ZERO
	for i in STELLEN:
		var p := NavigationServer3D.map_get_random_point(karte, 1, true)
		fistus.global_position = p
		kamera.global_position = p + Vector3.UP * 1.65
		for r in RICHTUNGEN:
			kamera.rotation = Vector3(0, TAU * r / RICHTUNGEN, 0)
			fistus.rotation.y = kamera.rotation.y
			for w in 2:
				await process_frame
			await RenderingServer.frame_post_draw
			var a := RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)
			var b := RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)
			summe += Vector2(a, b)
			if a > aufrufe[0]:
				aufrufe = [a, p.snappedf(0.1), r * 60]
			if b > primitive[0]:
				primitive = [b, p.snappedf(0.1), r * 60]
	print("ZONE %d: Primitive höchstens %d bei %s/%d Grad, Zeichenaufrufe höchstens %d bei %s/%d Grad, im Schnitt %d und %d" % [nr, primitive[0], primitive[1], primitive[2], aufrufe[0], aufrufe[1], aufrufe[2],
		summe.y / STELLEN / RICHTUNGEN, summe.x / STELLEN / RICHTUNGEN])
	quit()
