extends RefCounted
## Prüft das Grundgerüst: Projekteinstellungen, Modelle, Grafikstufen, Messung und Probeszene.

const MAX_DREIECKE_JE_FIGUR := 22000
const MAX_DREIECKE_JE_HAND := 7000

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
	# Die Gäste gast_01 bis gast_24 prüft test_gaeste.gd
	for paar: Array in [["fistus", ["ruhe", "schlag", "titelpose"]], ["hawaiigast", ["ruhe", "umfallen"]], ["albrecht", ["drohen"]], ["albrecht_riss", []], ["kante", []]] + (Security.MODELLE + Roadie.MODELLE).map(func(m: String) -> Array: return [m, []]):
		var f := Figur.neu(paar[0])
		for a: String in paar[1]:
			lauf.pruefe(f.spieler.has_animation(a), "%s hat Animation %s" % [paar[0], a])
		lauf.pruefe(f.skelett.find_bone("RightHand") >= 0, "%s hat Knochen RightHand" % paar[0])
		var dreiecke := 0
		for m: MeshInstance3D in f.find_children("*", "MeshInstance3D", true, false):
			# Von den Händen ist je Seite immer nur eine Haltung zu sehen
			if m.visible and not m.get_parent() is BoneAttachment3D:
				dreiecke += m.mesh.get_faces().size() / 3
			elif m.get_parent() is BoneAttachment3D:
				lauf.pruefe(m.mesh.get_faces().size() / 3 <= MAX_DREIECKE_JE_HAND, "%s hat %d Dreiecke" % [m.name, m.mesh.get_faces().size() / 3])
		var grenze: int = {"fistus": MAX_DREIECKE_JE_FIGUR, "albrecht": 16000, "albrecht_riss": 16000, "kante": 16000, "hawaiigast": 20000}.get(paar[0], 14000 if paar[0] in Security.MODELLE + Roadie.MODELLE else 3500)
		lauf.pruefe(dreiecke > 500 and dreiecke <= grenze, "%s hat %d Dreiecke" % [paar[0], dreiecke])
		f.free()
	for i in Menge.VORBILDER.size():
		var szene: Node = load("res://modelle/menge%d.glb" % (i + 1)).instantiate()
		var netz: Mesh = szene.find_children("*", "MeshInstance3D", true, false)[0].mesh
		lauf.pruefe(netz.get_faces().size() / 3 <= 6100, "menge%d hat %d Dreiecke" % [i + 1, netz.get_faces().size() / 3])
		szene.free()


## L-GRAFIK-01: Farbe steckt in den Ecken, nie in einer Textur, und die Dreiecke bleiben unter den Grenzen aus Kapitel 21
func test_figuren_ohne_textur() -> void:
	var grenzen := {"fistus": 22000, "albrecht": 16000, "albrecht_riss": 16000, "kante": 16000, "kai": 23000, "udo": 23000, "malte": 23000, "banane": 23000, "greta": 23000, "holger": 23000, "spitzer": 23000, "winge": 23000, "maurice": 23000, "raucher": 23000,
		"hawaiigast": 20000}
	# Jeder sieht anders aus, das kostet etwas mehr
	for n: String in Roadie.MODELLE:
		grenzen[n] = 14000
	for nr in range(1, 25):
		grenzen["gast_%02d" % nr] = 16000
	for name_: String in Security.MODELLE:
		grenzen[name_] = 14000
	for nr in Menge.VORBILDER.size():
		grenzen["menge%d" % (nr + 1)] = 6100
	for name_: String in grenzen:
		var f: Node3D = load("res://modelle/%s.glb" % name_).instantiate() if name_.begins_with("menge") else Figur.spielfigur(name_)
		var dreiecke := 0
		var glatt := true
		var gefaerbt := true
		for m: MeshInstance3D in f.find_children("*", "MeshInstance3D", true, false):
			if m.visible and not m.get_parent() is BoneAttachment3D:
				dreiecke += m.mesh.get_faces().size() / 3
			for i in m.mesh.get_surface_count():
				var stoff := m.get_active_material(i)
				if stoff is BaseMaterial3D:
					glatt = glatt and stoff.albedo_texture == null
				elif stoff is ShaderMaterial:
					glatt = glatt and not "sampler2D" in stoff.shader.code
				gefaerbt = gefaerbt and m.mesh.surface_get_arrays(i)[Mesh.ARRAY_COLOR] != null
		lauf.pruefe(glatt and gefaerbt, "%s kommt ohne Textur aus" % name_)
		lauf.pruefe(dreiecke > 500 and dreiecke <= grenzen[name_], "%s hat %d von %d Dreiecken" % [name_, dreiecke, grenzen[name_]])
		f.free()


## Nur die Gäste haben Flächen in der Hemdfarbe, alle anderen Modelle bleiben, wie sie sind.
func test_deckende_farben() -> void:
	for d in ["fistus", "hawaiigast", "albrecht", "kante", "requisiten", "strasse"] + Security.MODELLE + Roadie.MODELLE + range(1, Menge.VORBILDER.size() + 1).map(func(nr: int) -> String: return "menge%d" % nr):
		var szene: Node = load("res://modelle/%s.glb" % d).instantiate()
		var klein := 1.0
		for m: MeshInstance3D in szene.find_children("*", "MeshInstance3D", true, false):
			for s in m.mesh.get_surface_count():
				var farben: Variant = m.mesh.surface_get_arrays(s)[Mesh.ARRAY_COLOR]
				for c: Color in farben if farben else PackedColorArray():
					klein = minf(klein, c.a)
		lauf.pruefe(klein == 1.0, "%s: kleinstes Alpha %.2f" % [d, klein])
		szene.free()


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


## L-TECH-03: Je Bild rechnen höchstens 25 Skelette, trotzdem friert niemand im Bild ein
func test_skelette_verteilt() -> void:
	var z := await Zonenlauf.neu(lauf, 2)
	var leute: Array[Gast] = []
	for i in 45:
		var g := Gast.neu()
		z.add_child(g)
		g.global_position = Spiel.fistus.global_position - Spiel.fistus.global_basis.z * (4.0 + i / 9) + Vector3(i % 9 - 4, 0, 0)
		g.process_mode = Node.PROCESS_MODE_INHERIT
		g.set_physics_process(false)
		leute.append(g)
	await lauf.process_frame
	await lauf.process_frame
	var v := Skelettverteiler.einer()
	lauf.pruefe(v != null, "Es gibt einen Verteiler")
	var meiste := 0
	var laengste := 0.0
	for i in 60:
		await lauf.process_frame
		meiste = maxi(meiste, v.gerechnet)
		for g in leute:
			g.figur.laufe(0.0)
			laengste = maxf(laengste, g.figur.offene_zeit)
	lauf.pruefe(meiste == Skelettverteiler.GRENZE, "höchstens %d von %d Skeletten je Bild" % [meiste, leute.size()])
	lauf.pruefe(laengste < 0.35, "niemand wartet länger als %.2f s" % laengste)
	# Hinter der Kamera ruht das Skelett
	for g in leute:
		g.global_position = Spiel.fistus.global_position + Spiel.fistus.global_basis.z * 8.0
	await lauf.process_frame
	await lauf.process_frame
	lauf.pruefe(leute.all(func(g: Gast) -> bool: return g.figur.offene_zeit > 0.0), "hinter der Kamera rechnet keiner")
	await Zonenlauf.weg(z, lauf)


## L-TECH-03: F3 blendet die Bildrate im Spiel ein und wieder aus, die Taste lässt sich nicht vergeben
func test_messanzeige_im_spiel() -> void:
	var z := await Zonenlauf.neu(lauf, 1)
	lauf.pruefe(Belegung.setze(Belegung.STANDARD.duplicate(), "treten", KEY_F3) == "verboten", "F3 gehört der Anzeige")
	Einstellungen.schalte_messung()
	for i in 3:
		await lauf.process_frame
	var m: Messanzeige = Einstellungen._messung
	lauf.pruefe(m != null and "Bilder/s" in m._schild.text and "Wahnsinn: Stufe 1" in m._schild.text, "Text: %s" % (m._schild.text if m else ""))
	Einstellungen.schalte_messung()
	lauf.pruefe(Einstellungen._messung == null, "Noch einmal F3 blendet sie aus")
	await Zonenlauf.weg(z, lauf)

