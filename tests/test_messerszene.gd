extends RefCounted
## Messer-Szene als Film: Ablauf, feine Modelle, Augen und Mund des Messers, nur Melodie (L-MESSER-03, 06 und 08)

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
	var spielfigur := Figur.spielfigur("fistus")
	Aussehen.wende_an(spielfigur, 2, [])
	z.add_child(spielfigur)
	var im_spiel := _dreiecke(spielfigur)
	spielfigur.free()
	while s.zeit < 4.0:
		await lauf.process_frame
	lauf.pruefe(s.griffe == 1 and s._teile[0].visible, "Der erste Griff kommt von selbst")
	lauf.pruefe(s._messer.lid == 1.0 and not s._messer.visible, "Vom Messer ist noch nichts zu sehen")
	var fein := _dreiecke(s._figur)
	lauf.pruefe(fein > im_spiel * 2.5, "Fistus: %d Dreiecke, im Spiel %d" % [fein, im_spiel])
	await _bis(s, 2.1)
	var b := s._messer
	lauf.pruefe(s.griffe == 5 and b.is_visible_in_tree() and Ton.musikstueck == "refrain", "Das Messer erscheint mit dem Refrain")
	lauf.pruefe(_dreiecke(b) > 24 * 100, "Messer: %d Dreiecke, im Spiel 24" % _dreiecke(b))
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
	var kopf := s._figur.kopf.global_transform * Vector3(0, 0.15, 0.12)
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


## Im Refrain spielt nur Musik
func test_ohne_stimme() -> void:
	var quelle := FileAccess.get_file_as_string("res://skripte/ablauf/messerszene.gd") + FileAccess.get_file_as_string("res://skripte/ablauf/blondie.gd")
	lauf.pruefe(not "Ton.stimme" in quelle and not "Ton.rede" in quelle and not Texte.gibt_es("messer.refrain"), "Keine Stimme und kein Liedtext")


## Matt und derb statt glänzend
func test_rustikal() -> void:
	var f := Filmfistus.neu(2, [])
	lauf.root.add_child(f)
	for n: String in ["Stoff", "Haar", "Leder"]:
		var m := f._stoff(n) as ShaderMaterial
		lauf.pruefe(m.get_shader_parameter("rau") >= 0.8, "%s ist matt" % n)
	var klinge := Filmfistus.film_stoff("Klinge") as ShaderMaterial
	lauf.pruefe(klinge != null and klinge.shader.resource_path.ends_with("film_klinge.gdshader"), "Alter Stahl")
	lauf.pruefe((Filmfistus.film_stoff("Holz") as ShaderMaterial).shader.resource_path.ends_with("film_holz.gdshader"), "Abgegriffenes Holz")
	f.free()
