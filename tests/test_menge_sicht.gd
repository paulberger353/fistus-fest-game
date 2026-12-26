extends RefCounted
## Die dichte Menge zeichnet nur, wen man sieht: nicht hinter der Kamera, nicht hinter der Hallenwand.

var lauf: SceneTree


func _gezeichnet(m: Menge) -> int:
	return m._netze.reduce(func(n: int, mm: MultiMesh) -> int: return n + mm.visible_instance_count, 0)


func _bild(m: Menge, von: Vector3, nach: Vector3) -> int:
	var k := lauf.root.get_camera_3d()
	k.look_at_from_position(von, nach)
	m._ordne()
	return _gezeichnet(m)


func test_nur_wer_zu_sehen_ist() -> void:
	var z := await Zonenlauf.neu(lauf, 2)
	z.set_physics_process(false)
	Spiel.fistus.set_process(false)
	var k := Camera3D.new()
	k.fov = 75.0
	z.add_child(k)
	k.make_current()
	var m: Menge = z.menge
	var alle := m.anzahl()
	var mitte := Vector3(0, 1, -3)
	lauf.pruefe(_bild(m, Vector3(0, 5.5, 9.4), mitte) == alle, "Von der Empore stehen alle da: %d" % alle)
	lauf.pruefe(_bild(m, Vector3(0, 1.7, 4.0), Vector3(0, 1.7, 12)) == 0, "Hinter dem Rücken steht keiner")
	var tuer := _bild(m, Vector3(24.0, 1.7, 0.6), mitte)
	lauf.pruefe(tuer > 5 and tuer < alle, "Durch die Hoftür sieht man %d" % tuer)
	lauf.pruefe(_bild(m, Vector3(26.0, 1.7, 9.0), mitte) < tuer, "Schräg aus der Hofecke weniger")
	# Wer im Bild steht und keine Wand davor hat, ist da
	var von := Vector3(5, 1.7, 5)
	k.look_at_from_position(von, mitte)
	m._ordne()
	var soll := 0
	for i in m.anzahl():
		if k.is_position_in_frustum(m.ort(i) + Vector3.UP):
			soll += 1
	lauf.pruefe(_gezeichnet(m) >= soll and soll > 20, "Im Bild stehen %d, gezeichnet %d" % [soll, _gezeichnet(m)])
	# Beim schnellen Umdrehen ist die Menge sofort da
	k.look_at_from_position(Vector3(0, 1.7, 4.0), Vector3(0, 1.7, 12))
	m._ordne()
	k.look_at_from_position(Vector3(0, 1.7, 4.0), mitte)
	m._process(0.001)
	lauf.pruefe(_gezeichnet(m) > alle / 3, "Nach einer schnellen Drehung stehen sofort %d da" % _gezeichnet(m))
	lauf.pruefe(not ClubAnbauten.hinter_wand(Vector3(17, 1.7, 0), Vector3(3, 1, 0)) and ClubAnbauten.hinter_wand(Vector3(17, 1.7, 8), Vector3(3, 1, 8)), "Offene Tür ja, Mauer nein")
	await Zonenlauf.weg(z, lauf)
