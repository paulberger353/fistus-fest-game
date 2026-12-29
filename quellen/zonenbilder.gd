extends SceneTree
## Bilder für den Ladebildschirm, eins je Zone, ohne Hände und Anzeigen:
## xvfb-run -a -s "-screen 0 1920x1080x24" godot --path . --resolution 1600x900 -s quellen/zonenbilder.gd -- 1 2 3 4

## Kamera, Blick, Sichtfeld
const PLAETZE := {
	1: [Vector3(-3.5, 2.6, 3.5), Vector3(4.5, 3.4, -16), 62.0],
	2: [Vector3(-4.5, 3.0, 7.0), Vector3(1.0, 2.0, -10), 66.0],
	3: [Vector3(12.2, 2.0, 3.6), Vector3(17.5, 1.9, -2.0), 70.0],
	4: [Vector3(4.6, 2.9, -13.4), Vector3(-1.8, 1.7, -25.0), 68.0],
}


func _initialize() -> void:
	_los.call_deferred()


func _los() -> void:
	await process_frame
	var spiel: Node = root.get_node("Spiel")
	spiel.schreibt = false
	for n: String in OS.get_cmdline_user_args():
		var z: Node3D = await load("res://tests/zonenlauf.gd").neu(self, n.to_int(), func() -> void: spiel.koerper.pegel = 40.0)
		z.anzeige.visible = false
		var p: Array = PLAETZE[n.to_int()]
		var k := Camera3D.new()
		k.fov = p[2]
		z.add_child(k)
		k.look_at_from_position(p[0], p[1])
		k.make_current()
		for i in 45:
			await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_jpg("res://bilder/laden_%s.jpg" % n, 0.86)
		await load("res://tests/zonenlauf.gd").weg(z, self)
	quit()
