extends RefCounted
## Schilder und Imbisswagen: jeder Name passt, Umlaute, Lesbarkeit, freie Wege am Wagen

const ZEICHEN := "ABCDEFGHIJKLMNOPQRSTUVWXYZÄÖÜabcdefghijklmnopqrstuvwxyzäöüß0123456789.,!?-&'"

const SZENEN := ["zone1_draussen", "zone2_club", "zone3_backstage", "zone4_buehne"]

var lauf: SceneTree


func _neu(szene := "zone1_draussen") -> Zone:
	Spiel.zufall.seed = 3
	Spiel._setze_stand(Spielstand.new())
	Spiel.stand.dauerhaft.pflichtbier = true
	Spiel.kampf = Kampfleitung.new()
	Spiel._prueft_angriffe = false
	var z: Zone = load("res://szenen/%s.tscn" % szene).instantiate()
	lauf.root.add_child(z)
	await Arena.warte(lauf, 0.1)
	return z


func _weg(z: Zone) -> void:
	z.queue_free()
	await lauf.process_frame
	await lauf.process_frame


func _flaeche(m: Array) -> float:
	var summe := 0.0
	var p: PackedVector3Array = m[Mesh.ARRAY_VERTEX]
	var n: PackedVector3Array = m[Mesh.ARRAY_NORMAL]
	var i: PackedInt32Array = m[Mesh.ARRAY_INDEX]
	for k in range(0, i.size(), 3):
		if n[i[k]].z > 0.5:
			summe += (p[i[k + 1]] - p[i[k]]).cross(p[i[k + 2]] - p[i[k]]).length() / 2.0
	return summe


func test_name_passt_immer() -> void:
	for t: String in ["RAUS", "ZWÖLFZEICHEN", "ÜBERÄLL & NIRGENDS", "WWWWWWWWWWWWWWWWWW", "I", Texte.alle("schild.eingang")[0]]:
		var l := Leuchtschild.neu(t)
		lauf.pruefe(l.masse.stellen.size() == t.replace(" ", "").length(), "%s: jeder Buchstabe ist da" % t)
		lauf.pruefe(l.masse.breite <= Leuchtschild.BREITE + 0.001 and l.masse.hoehe <= Leuchtschild.HOEHE + 0.001 and l.masse.em > 0.35, "%s: %.2f x %.2f m, Schrift %.2f m" % [t, l.masse.breite, l.masse.hoehe, l.masse.em])
		if l.lose == null:
			lauf.pruefe(l.defekt == l.masse.stellen.size() / 2, "%s: der zweite mittlere Buchstabe ist defekt" % t)
		else:
			lauf.pruefe(l.masse.stellen[l.defekt].zeichen.to_upper() == "P", "%s: ein P in der Mitte ist defekt" % t)
		# Buchstaben stehen auf der Tafel, das Ganze bleibt unter dem Bunkeraufsatz und zwischen den Rohren
		var hell: MeshInstance3D = l.get_child(1)
		var r := hell.mesh.get_aabb()
		lauf.pruefe(r.size.x <= l.tafel.x and r.size.y <= l.tafel.y and absf(r.get_center().x) < 0.6, "%s: Schrift liegt auf der Tafel" % t)
		lauf.pruefe(l.tafel.x / 2.0 <= 6.6 and l.tafel.y / 2.0 <= 0.75, "%s: Tafel %.2f x %.2f m" % [t, l.tafel.x, l.tafel.y])
		l.free()


func test_loses_stueck() -> void:
	var l := Leuchtschild.neu("Spitzer's Schuppen")
	lauf.pruefe(l.lose != null and l.lose.get_child_count() == 3, "Das 's hängt als eigenes Stück am Kabel")
	l.free()
	l = Leuchtschild.neu("Schuppen")
	lauf.pruefe(l.lose == null, "Ohne 's hängt nichts herunter")
	l.free()


## Die Umrisse beider Schriften müssen sich auch verstärkt zerlegen lassen, sonst fehlt ein Buchstabe
func test_jedes_zeichen_hat_flaeche() -> void:
	for name_: String in ["titel", "blase"]:
		var fett := FontVariation.new()
		fett.base_font = Flaechen.schrift(name_)
		fett.variation_embolden = 0.5
		var schlecht := ""
		for z in ZEICHEN:
			var duenn := _flaeche(Schriftzug._form(z, fett.base_font, 4.0))
			if duenn < 10.0 or _flaeche(Schriftzug._form(z, fett, 4.0)) < duenn:
				schlecht += z
		lauf.pruefe(schlecht.is_empty(), "Schrift %s zeichnet alle Zeichen: %s" % [name_, schlecht])


func test_weltschrift() -> void:
	var l := Bau.beschriftung("Größe ÄÖÜ", 0.3)
	lauf.pruefe(l.font.multichannel_signed_distance_field and is_equal_approx(l.font_size * l.pixel_size, 0.3), "Schrift ist in jeder Größe scharf und 0,3 m groß")
	lauf.pruefe(is_equal_approx(l.width * l.pixel_size, 900.0 * 0.3 / 64.0), "Zeilen sind so breit wie zuvor")
	var d := Bau.beschriftung("x", 0.3, Color("#302820"))
	lauf.pruefe(d.outline_size == 0 and l.outline_size > 0, "Dunkle Schrift hat keinen schwarzen Umriss")
	for z in "ÄÖÜäöüß":
		lauf.pruefe(l.font.has_char(z.unicode_at(0)), "Die Schrift kennt " + z)
	d.free()
	l.free()


func test_speisekarte() -> void:
	var z := Imbisswagen.zeilen(Texte.alle("schild.imbiss")[1])
	lauf.pruefe(z.size() == 5 and z[0] == ["Currywurst", "4,50"] and z[3] == ["Pommes, kalt", "3,50"] and z[4] == ["Gabel", "1,00 Pfand"], "Fünf Zeilen mit Preis: %s" % [z])


func test_wagen_laesst_platz() -> void:
	var z := await _neu()
	var w: Imbisswagen = z.get_children().filter(func(k: Node) -> bool: return k is Imbisswagen)[0]
	var dreiecke := 0
	var stoffe := {}
	for m: MeshInstance3D in [w.get_child(0), w.roehre]:
		for i in m.mesh.get_surface_count():
			dreiecke += m.mesh.surface_get_array_index_len(i) / 3
			stoffe[m.mesh.surface_get_material(i).resource_name] = true
	lauf.pruefe(dreiecke > 3000 and dreiecke <= 12000 and stoffe.size() <= 4, "Wagen: %d Dreiecke, %s" % [dreiecke, stoffe.keys()])
	lauf.pruefe(w.schriftmasse.stellen.size() == Texte.alle("schild.imbiss")[0].replace(" ", "").length() and w.schriftmasse.breite < Imbisswagen.SCHILD.x, "Der Name passt auf das Schild")
	var raum := z.get_world_3d().direct_space_state
	var frage := func(ort: Vector3, groesse: Vector3) -> Array:
		var q := PhysicsShapeQueryParameters3D.new()
		var s := BoxShape3D.new()
		s.size = groesse
		q.shape = s
		q.transform.origin = ort
		q.collision_mask = Kaempfer.EBENE_WELT
		return raum.intersect_shape(q, 8).filter(func(t: Dictionary) -> bool: return not t.collider is Zerstoerbar)
	lauf.pruefe(frage.call(Vector3(14, 1.0, -7), Vector3(2.4, 1.6, 2.4)).is_empty(), "Um den Stehtisch ist frei")
	lauf.pruefe(frage.call(Vector3(19.4, 1.5, 1.0), Vector3(2.6, 2.6, 3.4)).is_empty(), "Der Durchgang zum Park ist frei")
	lauf.pruefe(frage.call(Vector3(15.4, 1.0, -3.4), Vector3(1.0, 1.6, 1.0)).is_empty(), "Am Mülleimer ist frei")
	lauf.pruefe(not frage.call(Vector3(17.6, 1.0, -7), Vector3(1, 1, 1)).is_empty() and not frage.call(Vector3(17.6, 1.0, -10.6), Vector3(1, 1, 0.6)).is_empty(), "Kasten und Fahrerhaus halten auf")
	# Das Wegenetz führt vom Vorplatz an Tisch und Wagen vorbei bis in den Park
	await Arena.warte(lauf, 0.3)
	var karte: RID = z.get_world_3d().navigation_map
	for ziel: Vector3 in [Vector3(13.2, 0, -6.2), Vector3(13.4, 0, -8.0), Vector3(15.3, 0, -7.0), Vector3(24, 0, 1.0)]:
		var weg := NavigationServer3D.map_get_path(karte, Vector3(6, 0, -8), ziel, true)
		lauf.pruefe(weg.size() > 1 and Vector2(weg[-1].x - ziel.x, weg[-1].z - ziel.z).length() < 0.4, "Weg nach %s" % ziel)
	await _weg(z)


## Kein Stroboskop: höchstens drei Wechsel je Sekunde, und die meiste Zeit ruhig
func test_flackern_bleibt_sanft() -> void:
	var m := MeshInstance3D.new()
	var f := Flackern.neu(m, 1.25, 0.3, Vector2(5.0, 12.0))
	var dunkel := 0
	var wechsel: Array[float] = []
	var unten := false
	var sprung := 0.0
	var zuvor := f.staerke
	for i in 60 * 120:
		f._process(1.0 / 60.0)
		sprung = maxf(sprung, absf(f.staerke - zuvor))
		zuvor = f.staerke
		var jetzt := f.staerke < 0.78
		if jetzt and not unten:
			wechsel.append(i / 60.0)
		unten = jetzt
		dunkel += int(jetzt)
	var dicht := 0
	for a in wechsel:
		dicht = maxi(dicht, wechsel.filter(func(b: float) -> bool: return b >= a and b < a + 1.0).size())
	lauf.pruefe(wechsel.size() > 10 and dicht <= 2, "%d Zucker in 2 Minuten, höchstens %d je Sekunde" % [wechsel.size(), dicht])
	lauf.pruefe(dunkel < 60 * 120 * 0.1 and sprung < 0.2, "Dunkel %.1f %% der Zeit, weich geblendet (%.2f je Bild)" % [dunkel / 72.0, sprung])
	f.free()
	m.free()


## Hinter jedem Schild liegt keine Fläche in derselben Ebene
func test_schilder_flimmern_nicht() -> void:
	for szene: String in SZENEN:
		var z := await _neu(szene)
		var eng := _zu_dicht(z)
		lauf.pruefe(eng.is_empty(), "%s, zu dicht an der Wand: %s" % [szene, eng])
		await _weg(z)


func _zu_dicht(z: Zone) -> Array:
	var eng := []
	for l: Label3D in z.find_children("*", "Label3D", true, false):
		if l.billboard != BaseMaterial3D.BILLBOARD_DISABLED or not l.is_visible_in_tree():
			continue
		var mass := Bau.textmass(l)
		for m: MeshInstance3D in z.find_children("*", "MeshInstance3D", true, false):
			if not m.mesh is BoxMesh:
				continue
			var r: AABB = (l.global_transform.affine_inverse() * m.global_transform) * m.mesh.get_aabb()
			if absf(r.end.z) < 0.004 and absf(r.get_center().x) < (r.size.x + mass.x) / 2.0 and absf(r.get_center().y) < (r.size.y + mass.y) / 2.0:
				eng.append(l.text)
	return eng
