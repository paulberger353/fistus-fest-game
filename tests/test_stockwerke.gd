extends RefCounted
## Zwei begehbare Höhen: Abstand, Treppen, Grundriss

var lauf: SceneTree


func test_abstand_zaehlt_die_hoehe() -> void:
	lauf.pruefe(is_equal_approx(Kaempfer.weit(Vector3.ZERO, Vector3(3, 0.9, 4)), 5.0), "auf der Treppe zählt nur der Abstand am Boden")
	lauf.pruefe(Kaempfer.weit(Vector3.ZERO, Vector3(0.5, 3.2, 0)) > 8.0, "ein Stockwerk höher ist weit weg")


func test_wand_und_raum_im_grundriss() -> void:
	var zone := Node3D.new()
	lauf.root.add_child(zone)
	var bau := Bau.new(zone, zone)
	bau.wand(Vector2(0, 0), Vector2(6, 0), 3.0, Color.WHITE, [[2.0, 1.2, 2.2]], 0.3, 3.0)
	bau.raum("raum.probe", Vector2(0, 0), Vector2(6, 4))
	bau.raum("raum.probe_oben", Vector2(0, 0), Vector2(6, 4), 3.0)
	bau.treppe(Vector3(0, 0, 0), Vector3(0, 3, 5), 1.6, Color.WHITE)
	lauf.pruefe(bau.riss.waende.size() == 1, "eine Wand gemeldet")
	lauf.pruefe(bau.riss.tueren.size() == 1, "eine Tür gemeldet")
	lauf.pruefe(bau.riss.raum_bei(Vector3(1, 0.1, 1)) == "raum.probe", "unten")
	lauf.pruefe(bau.riss.raum_bei(Vector3(1, 3.1, 1)) == "raum.probe_oben", "oben")
	lauf.pruefe(bau.riss.raum_bei(Vector3(9, 0, 1)) == "", "draußen ist kein Raum")
	zone.queue_free()


func test_treppe_ist_begehbar() -> void:
	var zone := Node3D.new()
	lauf.root.add_child(zone)
	var bau := Bau.new(zone, zone)
	bau.boden(Vector2(-3, -4), Vector2(3, 0), Color.WHITE)
	bau.treppe(Vector3(0, 0, 0), Vector3(0, 3, 4.5), 1.6, Color.WHITE)
	bau.boden(Vector2(-3, 4.5), Vector2(3, 8), Color.WHITE, 3.0)
	var g := CharacterBody3D.new()
	g.collision_layer = 2
	g.collision_mask = 1
	g.floor_snap_length = 0.35
	var form := CollisionShape3D.new()
	var kapsel := CapsuleShape3D.new()
	kapsel.radius = 0.35
	kapsel.height = 1.8
	form.shape = kapsel
	form.position.y = 0.9
	g.add_child(form)
	g.position = Vector3(0, 0.05, -2)
	zone.add_child(g)
	for i in 200:
		await lauf.physics_frame
		g.velocity = Vector3(0, -0.5 if g.is_on_floor() else g.velocity.y - 0.16, 3.0)
		g.move_and_slide()
	lauf.pruefe(g.position.y > 2.9 and g.position.z > 5.0, "oben angekommen, steht bei %s" % g.position)
	for i in 240:
		await lauf.physics_frame
		g.velocity = Vector3(0, -0.5 if g.is_on_floor() else g.velocity.y - 0.16, -3.0)
		g.move_and_slide()
	lauf.pruefe(g.position.y < 0.1 and g.position.z < -1.0, "wieder unten, steht bei %s" % g.position)
	zone.queue_free()
