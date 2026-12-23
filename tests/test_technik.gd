extends RefCounted
## Prüft das Grundgerüst: Projekteinstellungen, Modelle, Grafikstufen, Messung und Probeszene.

const MAX_DREIECKE_JE_FIGUR := 6000

var lauf: SceneTree


func test_projekteinstellungen() -> void:
	lauf.pruefe(ProjectSettings.get_setting("physics/3d/physics_engine") == "Jolt Physics", "Physik ist Jolt")
	lauf.pruefe(ProjectSettings.get_setting("rendering/renderer/rendering_method") == "forward_plus", "Renderer ist Forward+")
	lauf.pruefe(ProjectSettings.get_setting("rendering/rendering_device/driver.windows") == "vulkan", "Treiber unter Windows ist Vulkan")


func test_physik_laeuft() -> void:
	var boden := StaticBody3D.new()
	var klotz := RigidBody3D.new()
	for k: PhysicsBody3D in [boden, klotz]:
		var f := CollisionShape3D.new()
		f.shape = BoxShape3D.new()
		k.add_child(f)
		lauf.root.add_child(k)
	klotz.position.y = 2.0
	for i in 90:
		await lauf.physics_frame
	lauf.pruefe(absf(klotz.position.y - 1.0) < 0.05, "Klotz fällt und bleibt auf dem Boden liegen")
	boden.free()
	klotz.free()


func test_figuren() -> void:
	for paar: Array in [["fistus", ["ruhe", "schlag", "titelpose"]], ["gast", ["ruhe", "umfallen"]], ["chef", ["drohen"]]]:
		var f := Figur.neu(paar[0])
		for a: String in paar[1]:
			lauf.pruefe(f.spieler.has_animation(a), "%s hat Animation %s" % [paar[0], a])
		lauf.pruefe(f.skelett.find_bone("RightHand") >= 0, "%s hat Knochen RightHand" % paar[0])
		var dreiecke := 0
		for m: MeshInstance3D in f.find_children("*", "MeshInstance3D", true, false):
			# Von den Händen ist je Seite immer nur eine Haltung zu sehen
			if m.visible:
				dreiecke += m.mesh.get_faces().size() / 3
		lauf.pruefe(dreiecke > 500 and dreiecke <= MAX_DREIECKE_JE_FIGUR, "%s hat %d Dreiecke" % [paar[0], dreiecke])
		f.free()


func test_grafikkarte_erkennen() -> void:
	var karte := RenderingDevice.DEVICE_TYPE_DISCRETE_GPU
	for n in ["Microsoft Basic Render Driver", "llvmpipe (LLVM 20.1.2, 256 bits)", "ANGLE (Microsoft, Microsoft Basic Render Driver Direct3D11)"]:
		lauf.pruefe(Grafikstufe.ohne_grafikkarte(n, karte), n + " ist keine Grafikkarte")
	for n in ["NVIDIA GeForce GTX 1050", "AMD Radeon RX 460", "Intel(R) UHD Graphics 620"]:
		lauf.pruefe(not Grafikstufe.ohne_grafikkarte(n, karte), n + " ist eine Grafikkarte")
	lauf.pruefe(Grafikstufe.ohne_grafikkarte("unbekannt", RenderingDevice.DEVICE_TYPE_CPU), "Prozessor als Grafikgerät wird erkannt")


func test_messung() -> void:
	var zeiten: PackedFloat32Array = []
	for i in 990:
		zeiten.append(0.01)
	for i in 10:
		zeiten.append(0.1)
	var w := Messanzeige.auswerten(zeiten)
	lauf.pruefe(absf(w.schnitt - 1000 / 10.9) < 0.1, "Schnitt stimmt")
	lauf.pruefe(absf(w.schwach - 10.0) < 0.1, "Schwächste 1 % stimmen")
	zeiten.fill(0.1)
	lauf.pruefe(absi(Messanzeige.auswerten(zeiten).zeiten.size() - 200) <= 1, "Nur die letzten 20 Sekunden zählen")


func test_ton_ist_kurz_und_nicht_leer() -> void:
	var t: AudioStreamWAV = load("res://ton/schlag.wav")
	lauf.pruefe(t.get_length() > 0.1 and t.get_length() < 0.6, "Länge des Schlagtons")
	lauf.pruefe(t.data.size() > 1000, "Schlagton hat Daten")


func test_probeszene() -> void:
	var szene: Node = load("res://szenen/probe.tscn").instantiate()
	lauf.root.add_child(szene)
	await lauf.process_frame
	await lauf.process_frame
	lauf.pruefe(not szene.gast.liegt, "Gast steht am Anfang")
	await szene.schlagen()
	lauf.pruefe(szene.gast.liegt, "Gast liegt nach dem Schlag")
	lauf.pruefe(szene.gast.spieler.current_animation == "umfallen", "Umfall-Animation läuft")
	var menge: Array = szene.find_children("*", "MultiMeshInstance3D", true, false).filter(func(m: Node) -> bool: return m.is_in_group("menge"))
	for zeile: Array in [["niedrig", false, 28, 1], ["mittel", true, 55, 4], ["hoch", true, 55, 4], ["test", false, 19, 0]]:
		szene.stufe_setzen(zeile[0])
		lauf.pruefe(szene.umwelt.volumetric_fog_enabled == zeile[1], "Nebel in Stufe " + zeile[0])
		lauf.pruefe(menge.size() == 2 and menge[0].multimesh.visible_instance_count == zeile[2], "Menge in Stufe " + zeile[0])
		var schatten := szene.find_children("*", "Light3D", true, false).filter(func(l: Light3D) -> bool: return l.shadow_enabled).size()
		lauf.pruefe(schatten == zeile[3], "Schattenlichter in Stufe %s: %d" % [zeile[0], schatten])
	szene.queue_free()
	await lauf.process_frame
