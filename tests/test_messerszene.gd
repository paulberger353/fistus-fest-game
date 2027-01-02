extends RefCounted
## Messer-Szene als Film: Ablauf und Takt, Look des Spiels, Fistus' Zustand, Augen und Mund des Messers, nur Melodie
## (L-MESSER-03, L-MESSER-06 und L-MESSER-08)

const ERLAUBT := ["farbe", "flecken", "leuchten", "gebraucht", "menge", "qualm", "lichtkegel", "klingenbild"]

var lauf: SceneTree


## Lässt die Szene bis zu dieser Zeit nach dem fünften Griff laufen
func _bis(s: Messerszene, zeit: float) -> void:
	while is_instance_valid(s) and not s.beendet and s._refrain < zeit:
		await lauf.process_frame


static func _dreiecke(wurzel: Node) -> int:
	var n := 0
	for m: MeshInstance3D in wurzel.find_children("*", "MeshInstance3D", true, false):
		if m.is_visible_in_tree() and m.layers & 1:
			for f in m.mesh.get_surface_count():
				var a := m.mesh.surface_get_arrays(f)
				n += ((a[Mesh.ARRAY_INDEX] as PackedInt32Array).size() if a[Mesh.ARRAY_INDEX] else (a[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()) / 3
	return n


## Winkel in Grad zwischen der Blickrichtung ihrer Augen und einem Ort
static func _blickfehler(b: Blondie, ziel: Vector3) -> float:
	var summe := 0.0
	for a in b.augen:
		var blick := a.global_basis.orthonormalized() * ((a.get_child(0) as Node3D).basis * Vector3(0, 0, 1))
		summe += rad_to_deg(blick.angle_to(ziel - a.global_position))
	return summe / 2.0


func test_film() -> void:
	var z := await Zonenlauf.neu(lauf, 2)
	var s := Messerszene.new()
	s.starte(z)
	lauf.pruefe(s.darf_ueberspringen() and s._hinweis != null, "Schon beim ersten Mal überspringbar, mit Hinweis")
	while s.zeit < 4.0:
		await lauf.process_frame
	lauf.pruefe(s.griffe == 1 and s._teile[0].visible, "Der erste Griff kommt von selbst")
	lauf.pruefe(s._messer.lid == 1.0 and not s._messer.visible, "Vom Messer ist noch nichts zu sehen")
	await _bis(s, 2.1)
	var b := s._messer
	lauf.pruefe(s.griffe == 5 and b.is_visible_in_tree() and Ton.musikstueck == "refrain", "Das Messer erscheint mit dem Refrain")
	var klein_ := Node3D.new()
	klein_.add_child(Sache.hole_netz("messer"))
	z.add_child(klein_)
	var im_kampf := _dreiecke(klein_)
	klein_.free()
	lauf.pruefe(im_kampf > 150 and _dreiecke(b) > maxi(im_kampf * 5 / 2, 2400), "Messer: %d Dreiecke, im Spiel %d" % [_dreiecke(b), im_kampf])
	var oberlid := b.augen[0].get_child(1) as Node3D
	var zu := oberlid.rotation_degrees.x
	await _bis(s, 3.13)
	var offen := oberlid.rotation_degrees.x
	lauf.pruefe(b.lid < 0.05 and absf(offen - zu) > 50.0, "Es schlägt die Augen auf: %.0f auf %.0f Grad" % [zu, offen])
	var quer := (b.augen[0].get_child(0) as Node3D).rotation.y
	await _bis(s, 3.28)
	lauf.pruefe(b.lid > 0.9, "Es blinzelt")
	await _bis(s, 4.4)
	lauf.pruefe(absf((b.augen[0].get_child(0) as Node3D).rotation.y - quer) > 0.2, "Der Blick wandert")
	lauf.pruefe(_blickfehler(b, s._kamera.global_position) < 12.0, "Es schaut ihm in die Augen: %.0f Grad daneben" % _blickfehler(b, s._kamera.global_position))
	lauf.pruefe(b.mundform("froh") > 0.9 and b.mundform("mund_auf") > 0.2, "Es lächelt und öffnet den Mund")
	await _bis(s, 6.0)
	var kopf := s.gesichtsort()
	var ohne := 0.0
	for a in b.augen:
		ohne += rad_to_deg((a.global_basis.z).angle_to(kopf - a.global_position)) / 2.0
	lauf.pruefe(_blickfehler(b, kopf) < ohne - 25.0, "Neben ihm schaut es zu ihm auf: %.0f statt %.0f Grad" % [_blickfehler(b, kopf), ohne])
	await _bis(s, 7.9)
	var klein := 1.0
	var gross := 0.0
	var rund := 0.0
	while s._refrain < 10.2:
		klein = minf(klein, b.mundform("mund_auf"))
		gross = maxf(gross, b.mundform("mund_auf"))
		rund = maxf(rund, b.mundform("rund"))
		await lauf.process_frame
	lauf.pruefe(klein < 0.05 and gross > 0.7 and rund > 0.5, "Der Mund formt etwas: %.2f bis %.2f, rund %.2f" % [klein, gross, rund])
	for l: Label in s.find_children("*", "Label", true, false):
		lauf.pruefe(not "tonight" in l.text.to_lower(), "Kein Liedtext im Bild")
	while is_instance_valid(s) and not s.beendet:
		await lauf.process_frame
	lauf.pruefe(Spiel.szene == null and Spiel.stand.dauerhaft.messer and Spiel.fistus.schutz_zeit > 1.0, "Danach geht der Kampf mit dem Messer weiter")
	await Zonenlauf.weg(z, lauf)


## Ohne Tastendruck kommt jeder Griff von selbst
func test_dauer() -> void:
	var z := await Zonenlauf.neu(lauf, 2)
	var s := Messerszene.new()
	s.starte(z)
	var dauer := 0.0
	while is_instance_valid(s) and not s.beendet:
		dauer = s.zeit
		await lauf.process_frame
	lauf.pruefe(dauer > 23.0 and dauer < 32.0, "Ohne Tastendruck %.1f s" % dauer)
	await Zonenlauf.weg(z, lauf)


## Leertaste halten beendet sie schon beim ersten Sehen, das Messer hat er trotzdem
func test_ueberspringen() -> void:
	var z := await Zonenlauf.neu(lauf, 2)
	Spiel.stand.dauerhaft.messer = false
	var s := Messerszene.new()
	s.starte(z)
	while s.zeit < 1.5:
		await lauf.process_frame
	lauf.pruefe(lauf.root.disable_3d, "Hinter dem Film malt niemand die Zone")
	Input.action_press("ausweichen")
	var ab := s.zeit
	while is_instance_valid(s) and not s.beendet and s.zeit < ab + 2.0:
		await lauf.process_frame
	Input.action_release("ausweichen")
	lauf.pruefe(Spiel.szene == null and Spiel.stand.dauerhaft.messer and not lauf.root.disable_3d, "Übersprungen, das Messer bleibt, die Zone ist wieder da")
	await Zonenlauf.weg(z, lauf)


## Im Refrain spielt nur Musik
func test_ohne_stimme() -> void:
	var quelle := FileAccess.get_file_as_string("res://skripte/ablauf/messerszene.gd") + FileAccess.get_file_as_string("res://skripte/ablauf/blondie.gd")
	lauf.pruefe(not "Ton.stimme" in quelle and not "Ton.rede" in quelle and not Texte.gibt_es("messer.refrain"), "Keine Stimme und kein Liedtext")


## Jeder Schnitt liegt auf einem Schlag des Refrains: 12,50 / 15,00 / 18,33 / 21,67 / 25,83 s, wenn der fünfte Griff bei 10,5 s kommt
func test_takt() -> void:
	var soll := [12.5, 15.0, 18.33, 21.67, 25.83]
	for i in 5:
		lauf.pruefe(absf(10.5 + Messerszene.SCHNITTE[i + 1] - soll[i]) < 0.011, "Schnitt %d bei %.2f s" % [i + 1, 10.5 + Messerszene.SCHNITTE[i + 1]])


## Fistus kommt so in den Film, wie er gerade im Spiel aussieht, und nichts auf der Bühne glänzt mehr als dort
func test_zustand_und_stoff() -> void:
	var z := await Zonenlauf.neu(lauf, 2)
	Spiel.stand.dauerhaft.wahnsinn = Werte.zahl("fistus", "wahnsinn.stufe_3") + 1.0
	Spiel.stand.kleidung.assign(["pylon"])
	Spiel.stand.flecken.blut = 0.6
	var s := Messerszene.new()
	s.starte(z)
	await lauf.process_frame
	var f := s._figur
	var namen := f.skelett.find_children("*", "MeshInstance3D", false, false).filter(func(m: MeshInstance3D) -> bool: return m.visible).map(func(m: Node) -> String: return String(m.name))
	lauf.pruefe(f.stufe == 3 and Spiel.koerper.stufe() == 3 and "hemd_%d" % f.stufe in namen, "Stufe %d wie im Spiel: %s" % [f.stufe, namen])
	lauf.pruefe(is_equal_approx(Materialien.hole("Flecken").get_shader_parameter("blut"), Spiel.stand.flecken.blut), "Seine Flecken auch")
	lauf.pruefe(f.skelett.find_children("*", "BoneAttachment3D", false, false).any(func(n: Node) -> bool: return n.has_meta("teil")), "Den Pylon behält er auf")
	var fremd := {}
	var rauh := 1.0
	for m: MeshInstance3D in s._buehne.find_children("*", "MeshInstance3D", true, false):
		for i in m.mesh.get_surface_count():
			var stoff := m.get_active_material(i)
			if stoff is StandardMaterial3D:
				if stoff.albedo_texture or stoff.normal_texture or stoff.roughness_texture:
					fremd[m.name] = "Textur"
				if stoff.shading_mode != BaseMaterial3D.SHADING_MODE_UNSHADED and stoff.transparency == BaseMaterial3D.TRANSPARENCY_DISABLED:
					rauh = minf(rauh, stoff.roughness)
			elif stoff is ShaderMaterial and not stoff.shader.resource_path.get_file().get_basename() in ERLAUBT:
				fremd[m.name] = stoff.shader.resource_path
	lauf.pruefe(fremd.is_empty(), "Nur die Stoffe des Spiels und keine Textur: %s" % [fremd])
	lauf.pruefe(rauh >= 0.2, "Kein Glanz über den Werten des Spiels: Rauheit mindestens %.2f" % rauh)
	s.ende()
	await Zonenlauf.weg(z, lauf)


## Vom früheren glatten Look ist nichts übrig, weder Modell noch Skript noch Shader
func test_kein_glatter_look() -> void:
	var weg := ["Filmfistus", "film_messer", "film_auge", "film_klinge", "film_holz", "film_korn", "film_himmel", "film_licht", "film_rauch", "res://shader/film.gdshader"]
	for w: String in weg:
		lauf.pruefe(not ResourceLoader.exists("res://shader/%s.gdshader" % w) and not ResourceLoader.exists("res://modelle/%s.glb" % w), "%s gibt es nicht mehr" % w)
	for ordner: String in ["res://skripte/ablauf", "res://skripte/figuren", "res://skripte/grafik", "res://skripte/anzeige"]:
		for d in DirAccess.get_files_at(ordner):
			if d.ends_with(".gd"):
				var text := FileAccess.get_file_as_string(ordner.path_join(d))
				for w: String in weg:
					lauf.pruefe(not w in text, "%s verweist auf %s" % [d, w])


## L-MESSER-07: Bis zum Ende seine große Liebe, mit den Chancen aus Kapitel 17 und selten etwas über Blut
func test_grosse_liebe() -> void:
	var z := await Zonenlauf.neu(lauf, 2, func() -> void: Spiel.stand.dauerhaft.messer = true)
	var f := Spiel.fistus
	f.schutz_zeit = 0.0
	var liebe: Messerliebe = f.find_children("*", "Messerliebe", true, false)[0]
	var saetze: Array[String] = []
	var merke := func(wer: Node3D, text: String, _d: float) -> void:
		if wer == f:
			saetze.append(text)
	Ereignisse.sprechblase.connect(merke)
	var gast: Kaempfer = lauf.get_nodes_in_group("figuren").filter(func(k: Node) -> bool: return k is Gast)[0]
	var stich := Treffer.neu(f, "messer", 0.0)
	var hieb := Treffer.neu(gast, "faust", 0.0)
	var zaehle := func(abschnitt: String) -> int:
		return saetze.filter(func(s: String) -> bool: return s in Texte.alle(abschnitt)).size()
	var alle := Texte.alle("fistus.blondie") + Texte.alle("fistus.blondie_getroffen") + Texte.alle("fistus.blondie_blutig")
	lauf.pruefe(alle.size() == 5 and alle[0] == "Blondie, zeig dem Herrn mal, was du kannst.", "Fünf Sätze aus A.7")
	Spiel.zufall.seed = 7
	for i in 1000:
		liebe._erster = true
		liebe._schlag("messer")
		liebe._schlag("messer")
		liebe._schlag("leicht")
	lauf.pruefe(absi(zaehle.call("fistus.blondie") - 300) < 50, "Beim ersten Stich etwa 30 %%: %d von 1000" % zaehle.call("fistus.blondie"))
	f.angriffe.messer_zeit = 0.0
	for i in 200:
		liebe._treffer(hieb, f)
	lauf.pruefe(zaehle.call("fistus.blondie_getroffen") == 0, "Steckt sie im Bund, sagt er nichts")
	f.angriffe.messer_zeit = 3.0
	for i in 1000:
		liebe._treffer(hieb, f)
	lauf.pruefe(absi(zaehle.call("fistus.blondie_getroffen") - 300) < 50, "Getroffen etwa 30 %%: %d von 1000" % zaehle.call("fistus.blondie_getroffen"))
	# Über Blut erst ab dem dritten Stich, dann 120 s Ruhe
	var fruehste := 99
	var gesagt := 0
	for i in 500:
		liebe._stiche = 0
		liebe._blut_pause = 0.0
		for n in 3:
			var vorher: int = zaehle.call("fistus.blondie_blutig")
			liebe._treffer(stich, gast)
			if zaehle.call("fistus.blondie_blutig") > vorher:
				fruehste = mini(fruehste, n + 1)
				gesagt += 1
	lauf.pruefe(fruehste == 3 and absi(gesagt - 100) < 35, "Blutig frühestens nach %d Stichen, %d von 500" % [fruehste, gesagt])
	saetze.clear()
	liebe._blut_pause = 0.0
	for s in 1200:
		liebe._treffer(stich, gast)
		liebe._physics_process(0.5)
	var oft: int = zaehle.call("fistus.blondie_blutig")
	lauf.pruefe(oft >= 4 and oft <= 6, "In zehn Minuten Dauerstechen %d-mal, höchstens alle 120 s" % oft)
	Ereignisse.sprechblase.disconnect(merke)
	await Zonenlauf.weg(z, lauf)


## Im echten Kampf mit Taste: der erste Stich zählt je Kampf einmal, und kein Kampfspruch fährt ihm über den Mund
func test_erster_stich() -> void:
	var z := await Zonenlauf.neu(lauf, 2, func() -> void: Spiel.stand.dauerhaft.messer = true)
	var f := Spiel.fistus
	f.global_position = Vector3(8, 0.02, 5)
	f.schutz_zeit = 99.0
	var liebe: Messerliebe = f.find_children("*", "Messerliebe", true, false)[0]
	lauf.pruefe(liebe._erster, "Noch kein Stich")
	await Arena.tippe(lauf, "zustechen")
	await Arena.warte(lauf, 0.3)
	lauf.pruefe(not liebe._erster, "Der erste Stich ist getan")
	while f.angriffe.messer_zeit > 0.0:
		await lauf.physics_frame
	await Arena.warte(lauf, 0.1)
	lauf.pruefe(liebe._erster, "Kampf vorbei, Messer weg: Der nächste ist wieder der erste")
	f._sprueche = 0.1
	f.verschiebe_spruch(Werte.zahl("sprache", "chancen.blondie_ruhe"))
	lauf.pruefe(f._sprueche >= 3.0, "Kein FRESSE direkt darüber")
	await Zonenlauf.weg(z, lauf)


## L-MESSER-04, soweit ein Programm es prüfen kann: Die geprüfte Melodie ist noch dieselbe, die Suche bei RISM ist
## bestanden, und jede der drei Prüfungen hat ihre Zeile. Musipedia und der Hörvergleich gehen nur von Hand,
## bis dahin steht dort „offen".
func test_eigene_melodie() -> void:
	var quelle := FileAccess.get_file_as_string("res://quellen/musik.py")
	lauf.pruefe("REFRAIN = 'G4. Bb4 Eb5-- | D5. C5 F5-- | C5- Eb5- G5-- | F5. Eb5 D5-- |'" in quelle, "Der Refrain ist der geprüfte. Geändert? Dann Kapitel 20 von vorn")
	var stand := {}
	for z: String in FileAccess.get_file_as_string("res://quellen/melodien.txt").split("\n"):
		var t := Array(z.split("|")).map(func(s: String) -> String: return s.strip_edges())
		if t.size() == 5 and "Refrain" in t[1]:
			stand[t[2]] = t
	lauf.pruefe(stand.keys() == ["RISM Online", "Musipedia", "Hörvergleich mit dem Vorbild"], "Alle drei Prüfungen haben eine Zeile: %s" % [stand.keys()])
	lauf.pruefe(stand["RISM Online"][4].begins_with("bestanden") and stand["RISM Online"][0].length() == 10, "RISM: %s" % [stand["RISM Online"]])
	for s: String in stand:
		var t: Array = stand[s]
		lauf.pruefe(t[0] == "offen" and t[4].is_empty() or t[0].length() == 10 and t[4].begins_with("bestanden"), "%s: entweder offen oder mit Datum bestanden" % s)
