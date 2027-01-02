extends RefCounted
## Blut, Zähne, Flecken auf Fistus, die übertriebenen letzten Treffer, die nasse Hose und Biersorten.

var lauf: SceneTree


func _gast(a: Node3D, ort: Vector3) -> Gast:
	var g := Gast.neu("meckerer")
	g.gesteuert = true
	g.kaempft = false
	g.position = ort
	a.add_child(g)
	return g


func _teilchen(name_: String) -> int:
	return lauf.get_nodes_in_group("teilchen").filter(func(t: Teilchen) -> bool: return t._name == name_).size()


## Kein Einlagenzufall in Tests, die ihn nicht prüfen
func _ruhe() -> void:
	Einlage._letzte = Einlage._jetzt()


## L-KAMPF-10: Blutmenge wie in der Tabelle, Zähne nur bei schweren Treffern, Scherben bei der Flasche
func test_blutmenge() -> void:
	var a := await Arena.neu(lauf)
	_ruhe()
	var f := Spiel.fistus
	f.global_position = Vector3(0, 0.02, 0)
	for p: Array in [["leicht", 6, 0, 0], ["schwer", 14, 1, 0], ["kopfnuss", 14, 1, 0], ["tritt", 14, 1, 0], ["flasche", 30, 0, 1], ["messer", 45, 0, 0], ["splitter", 45, 0, 0]]:
		for t: Node in lauf.get_nodes_in_group("teilchen"):
			t.free()
		var g := _gast(a, Vector3(0, 0, -1.3))
		g.leben = 5000.0
		await Arena.warte(lauf, 0.1)
		# Flecken früherer Zonen stehen noch in der Liste, bis der nächste dazukommt
		var flecken := _lebende_flecken()
		var blut: float = Spiel.stand.flecken.blut
		var vorher := a.get_children()
		f.angriffe.treffe(g, p[0])
		var mengen := a.get_children().filter(func(n: Node) -> bool: return n is CPUParticles3D and not n in vorher).map(func(n: CPUParticles3D) -> int: return n.amount)
		lauf.pruefe(mengen == [p[1]], "%s: %s Dreiecke statt %d" % [p[0], mengen, p[1]])
		var z := _teilchen("zahn")
		lauf.pruefe(z >= 1 and z <= 2 if p[2] == 1 else z == 0, "%s: %d Zähne" % [p[0], z])
		lauf.pruefe((_teilchen("scherbe") > 0) == (p[3] == 1), "%s: %d Scherben" % [p[0], _teilchen("scherbe")])
		if p[0] in ["messer", "splitter"]:
			lauf.pruefe(_lebende_flecken() > flecken, p[0] + ": Fleck an Wand oder Boden")
		lauf.pruefe(is_equal_approx(Spiel.stand.flecken.blut, blut + 0.01), p[0] + ": Fistus bekommt etwas ab")
		if p[2] == 1:
			await lauf.process_frame
			await lauf.process_frame
			lauf.pruefe(f.kamera.fov < Werte.zahl("fistus", "kamera.sichtfeld") - 1.5, p[0] + ": Das Bild ruckt heran")
		g.queue_free()
		await Arena.warte(lauf, 0.4)
	await Arena.weg(a, lauf)


## L-KAMPF-10: Bodenflecken sind nach 45 s weg, höchstens 120. Flecken auf Fistus bleiben. Unter Toten wächst der Fleck.
func test_flecken() -> void:
	var a := await Arena.neu(lauf)
	_ruhe()
	Spiel.koerper.steht_still = true
	var f := Spiel.fistus
	for i in 130:
		Blut.fleck(Vector3(i * 0.1, 0, 5), 0.3)
	await lauf.process_frame
	lauf.pruefe(a.find_children("*", "MultiMeshInstance3D", false, false).size() <= 120, "Höchstens 120 Flecken")
	var g := _gast(a, Vector3(0, 0, -1.3))
	g.leben = 1.0
	await Arena.warte(lauf, 0.1)
	var knochen := g.figur.skelett.get_bone_count()
	f.angriffe.treffe(g, "messer")
	lauf.pruefe(g.tot, "Ein Messerstich tötet")
	var lache: Array = a.get_children().filter(func(n: Node) -> bool: return n.has_meta("lache"))
	lauf.pruefe(lache.size() == 1 and lache[0].scale.x < 0.2, "Unter ihm beginnt ein Fleck")
	await Arena.warte(lauf, 7.0)
	lauf.pruefe(lache[0].scale.x > 0.95 and (lache[0].global_position - g.huefte()).slide(Vector3.UP).length() < 0.4, "Er wächst unter dem Toten: %s %s" % [lache[0].global_position, g.huefte()])
	var stand: float = Spiel.stand.flecken.blut
	# Kein Körperteil löst sich: Skelett und Netze sind noch ganz
	lauf.pruefe(g.figur.skelett.get_bone_count() == knochen and range(knochen).all(func(i: int) -> bool: return g.figur.skelett.get_bone_pose_scale(i).is_equal_approx(Vector3.ONE)), "Alles ist noch dran")
	lauf.pruefe(lauf.get_nodes_in_group("teilchen").all(func(t: Teilchen) -> bool: return t._name in ["zahn", "scherbe"]), "Es fliegen nur Zähne und Scherben")
	await Arena.warte(lauf, 39.5)
	lauf.pruefe(a.find_children("*", "MultiMeshInstance3D", false, false).is_empty(), "Nach 45 s sind die Bodenflecken weg")
	lauf.pruefe(is_equal_approx(Spiel.stand.flecken.blut, stand) and stand > 0.0, "Die auf Fistus bleiben")
	lauf.pruefe(is_equal_approx(Materialien.hole("Flecken").get_shader_parameter("blut"), stand), "Und stehen im Shader")
	await Arena.weg(a, lauf)


## L-KAMPF-10: Hemd, Krawatte, Hose und Hände tragen die Orte, an denen der Shader malt
func test_flecken_orte() -> void:
	var a := await Arena.neu(lauf)
	var teile := {}
	for m: MeshInstance3D in Spiel.fistus.figur.skelett.find_children("*", "MeshInstance3D", true, false):
		for s in m.mesh.get_surface_count():
			if m.get_active_material(s) == Materialien.hole("Flecken"):
				for uv: Vector2 in m.mesh.surface_get_arrays(s)[Mesh.ARRAY_TEX_UV2]:
					teile[int(uv.y)] = int(teile.get(int(uv.y), 0)) + 1
	lauf.pruefe(_ganze_dreiecke(), "Jedes Dreieck gehört ganz zu einem Teil")
	for i: int in [1, 2, 3, 4]:
		lauf.pruefe(teile.get(i, 0) > 20, "Teil %d hat %d Ecken" % [i, teile.get(i, 0)])
	await Arena.weg(a, lauf)


## L-KAMPF-11: Beide kommen vor, je etwa 12 %, spätestens beim sechsten Toten, nie innerhalb von 60 s
func test_einlagen_haeufigkeit() -> void:
	var a := await Arena.neu(lauf)
	Einlage._letzte = -9999.0
	var zahl := {"rasensprenger": 0, "luftballon": 0}
	var ohne := 0
	var laengste := 0
	var jetzt := 0.0
	for i in 3000:
		jetzt += 61.0
		var e := Einlage.waehle(jetzt)
		ohne = ohne + 1 if e.is_empty() else 0
		laengste = maxi(laengste, ohne)
		if not e.is_empty():
			zahl[e] += 1
	lauf.pruefe(laengste == 5, "Spätestens der sechste Tote: %d ohne" % laengste)
	lauf.pruefe(zahl.rasensprenger > 300 and zahl.luftballon > 300, "Beide kommen vor: %s" % zahl)
	Spiel.stand.statistik.tote_ohne_einlage = 9.0
	Einlage._letzte = jetzt
	lauf.pruefe(Einlage.waehle(jetzt + 59.0).is_empty(), "Im Abstand von 60 s kommt keine")
	lauf.pruefe(not Einlage.waehle(jetzt + 61.0).is_empty(), "Der nächste danach bekommt sie sicher")
	await Arena.weg(a, lauf)


## L-KAMPF-11: Der Getroffene fällt erst danach, und erst dann zählt die Tat. Umstehende spannen Schirme auf.
func test_einlagen_ablauf() -> void:
	for p: Array in [["rasensprenger", 5.0], ["luftballon", 4.0]]:
		var a := await Arena.neu(lauf)
		_ruhe()
		var g := _gast(a, Vector3(0, 0, -3))
		var schau: Array[Gast] = []
		for i in 10:
			var s := Gast.neu("meckerer")
			s.position = Vector3(sin(i * 0.63) * 4.0, 0, -3 + cos(i * 0.63) * 4.0)
			a.add_child(s)
			schau.append(s)
		await Arena.warte(lauf, 0.2)
		var taten := []
		Ereignisse.schandtat.connect(func(art: String, _o: Vector3, _w: Node) -> void: taten.append(art))
		var t := Treffer.neu(Spiel.fistus, "messer", 999.0)
		t.toetet = true
		g.letzter_angriff = "messer"
		var e := Einlage.beginne(p[0], g, t.ziele(g))
		await Arena.warte(lauf, 1.0)
		var von := g.rotation.y
		var ort := g.global_position
		await Arena.warte(lauf, 0.5)
		if p[0] == "rasensprenger":
			lauf.pruefe(absf(absf(angle_difference(von, g.rotation.y)) - PI) < 0.3, "Er dreht sich einmal je Sekunde")
			var schirme := e.find_children("*", "MeshInstance3D", false, false).filter(func(n: Node3D) -> bool: return n.visible)
			lauf.pruefe(schirme.size() == 8, "Acht Schirme: %d" % schirme.size())
		else:
			lauf.pruefe(g.global_position.distance_to(ort) > 0.4, "Er saust durch den Raum")
			lauf.pruefe(g.global_position.y > 0.3, "In der Luft")
		await Arena.warte(lauf, p[1] - 1.7)
		lauf.pruefe(not g.liegt and taten.is_empty(), "%s: Vorher zählt nichts, keiner flieht %s" % [p[0], taten])
		lauf.pruefe(schau.all(func(s: Gast) -> bool: return s.tut != Gast.Tut.FLIEHT and not s.hat_im_blick()), "Alle schauen ihm zu")
		await Arena.warte(lauf, 0.4)
		lauf.pruefe(g.liegt and g.tot and p[0] in taten and "tot_messer" in taten, "%s: Danach ist er tot und es zählt: %s" % [p[0], taten])
		await Arena.warte(lauf, 2.5)
		lauf.pruefe(not g.fliegt and g.global_position.y < 0.2, "Er liegt am Boden")
		await Arena.weg(a, lauf)


## L-KAMPF-11: Nie bei Figuren, die nur K. o. gehen, und nie bei Bossen oder K.-o.-Schlägen
func test_einlagen_nie_bei_ko() -> void:
	var a := await Arena.neu(lauf)
	var g := _gast(a, Vector3(0, 0, -2))
	await lauf.physics_frame
	for i in 40:
		Einlage._letzte = -9999.0
		var t := Treffer.neu(Spiel.fistus, "messer", 999.0)
		t.toetet = i % 3 != 0
		g.nur_ko = i % 3 == 1
		g.ist_boss = i % 3 == 2
		lauf.pruefe(not Einlage.faengt_ab(g, t), "Keine Einlage bei K. o. und Bossen") if i < 3 or g.has_meta("einlage") else null
	g.nur_ko = true
	g.ist_boss = false
	await Arena.weg(a, lauf)


## L-ASO-10: Nach 30 s vollem Drang 90 s nass: 300 Punkte, Fleck läuft in 1,5 s herunter, quatschende Schritte, Gäste halten 3 m Abstand
func test_nasse_hose() -> void:
	var a := await Arena.neu(lauf)
	_ruhe()
	var f := Spiel.fistus
	f.global_position = Vector3(0, 0.02, 0)
	var taten := []
	Ereignisse.schandtat.connect(func(art: String, _o: Vector3, _w: Node) -> void: taten.append(art))
	Spiel.koerper.drang = 100.0
	await Arena.warte(lauf, 29.5)
	lauf.pruefe(Spiel.koerper.nass <= 0.0, "Nach 29,5 s hält er noch dicht")
	await Arena.warte(lauf, 0.7)
	lauf.pruefe(Spiel.koerper.nass > 89.0 and taten == ["hose"] and Wertung.punkte("hose") == 300, "Nach 30 s ist die Hose nass, 300 Punkte")
	lauf.pruefe(Flecken.nass(90.0) == 0.0 and is_equal_approx(Flecken.nass(89.25), 0.5) and Flecken.nass(88.0) == 1.0 and is_equal_approx(Flecken.nass(7.5), 0.5) and Flecken.nass(0.0) == 0.0, "Der Fleck läuft herunter und trocknet am Ende")
	await Arena.warte(lauf, 2.0)
	await lauf.process_frame
	lauf.pruefe(Materialien.hole("Flecken").get_shader_parameter("nass") == 1.0, "Er ist zu sehen")
	var g := Gast.neu("meckerer")
	g.position = Vector3(1.5, 0, 0)
	a.add_child(g)
	await Arena.warte(lauf, 3.0)
	lauf.pruefe(g.abstand(f) >= 2.9, "Der Gast geht auf %.1f m Abstand" % g.abstand(f))
	lauf.pruefe("schritt_quatscht" in FileAccess.get_file_as_string("res://skripte/fistus/fistus.gd") and Ton.gibt_es("schritt_quatscht"), "Die Schritte quatschen")
	Spiel.koerper.neustart()
	await lauf.process_frame
	await lauf.process_frame
	lauf.pruefe(Materialien.hole("Flecken").get_shader_parameter("nass") == 0.0, "Ein Neustart macht trocken")
	await Arena.weg(a, lauf)


## L-ASO-10: Form und Schwellen des Flecks: im Schritt 22 cm breit, am Knie 12, unten 6, Rand 1,5 cm
func test_hosenfleck_form() -> void:
	var a := await Arena.neu(lauf)
	var netz: Mesh
	for m: MeshInstance3D in Spiel.fistus.figur.skelett.find_children("*", "MeshInstance3D", true, false):
		if m.skin and m.mesh.get_surface_count() > 0 and m.mesh.surface_get_arrays(0)[Mesh.ARRAY_TEX_UV2] != null:
			netz = m.mesh if netz == null else netz
	for p: Array in [[0.86, 0.22, 0.05], [0.48, 0.12, 0.5], [0.07, 0.06, 1.0]]:
		var innen := [9.0, -9.0]
		var rand := [9.0, -9.0]
		var ab := 0.0
		var bein := 0.0
		for s in netz.get_surface_count():
			var t := netz.surface_get_arrays(s)
			var ecken: PackedVector3Array = t[Mesh.ARRAY_VERTEX]
			var reihe := _reihe(t)
			for d in range(0, reihe.size(), 3):
				var i := reihe[d]
				if roundi(t[Mesh.ARRAY_TEX_UV2][i].y) != 1:
					continue
				for e in 3:
					var von := ecken[reihe[d + e]]
					var bis := ecken[reihe[d + (e + 1) % 3]]
					if (von.y - p[0]) * (bis.y - p[0]) >= 0.0:
						continue
					var x := lerpf(von.x, bis.x, inverse_lerp(von.y, bis.y, p[0]))
					if p[0] < 0.8 and x < 0.0:
						continue
					bein = maxf(bein, x)
					if t[Mesh.ARRAY_TEX_UV][i].x > 1.5:
						continue
					var wo: Array = rand if t[Mesh.ARRAY_TEX_UV][i].y > 0.5 else innen
					wo[0] = minf(wo[0], x)
					wo[1] = maxf(wo[1], x)
					ab = t[Mesh.ARRAY_TEX_UV][i].x
		lauf.pruefe(absf(innen[1] - innen[0] - p[1]) < 0.015, "Höhe %.2f: %.1f cm breit" % [p[0], (innen[1] - innen[0]) * 100.0])
		lauf.pruefe(absf(rand[1] - minf(innen[1] + 0.015, bein)) < 0.002, "Höhe %.2f: Rand %.1f cm" % [p[0], (rand[1] - innen[1]) * 100.0])
		lauf.pruefe(absf(ab - p[2]) < 0.05, "Höhe %.2f: nass ab %.2f" % [p[0], ab])
	await Arena.weg(a, lauf)


## L-HUMOR-06: Bei 35 % (±8) der Biere meckert er über die Sorte und trinkt trotzdem aus
func test_biersorten() -> void:
	var a := await Arena.neu(lauf)
	var saetze := Texte.alle("fistus.bier")
	var zahl := [0]
	Ereignisse.sprechblase.connect(func(_w: Node3D, text: String, _d: float) -> void:
		if text in saetze:
			zahl[0] += 1)
	for i in 1000:
		Spiel.fistus.haende._spruch(["bier", "zapfhahn", "radler", "hugo"][i % 4], "alkohol")
	lauf.pruefe(absf(zahl[0] / 10.0 - 35.0) <= 8.0, "%.1f %% meckern" % (zahl[0] / 10.0))
	Spiel.hand = Sache.neu("flasche_gruen")
	var voll := Spiel.hand.portionen
	for i in voll:
		Spiel.fistus.haende.konsumiere()
		await Arena.warte(lauf, Werte.zahl("substanzen", "bier.dauer") + 0.2)
	lauf.pruefe(Spiel.hand != null and not Spiel.hand.voll(), "Ausgetrunken wird immer")
	await Arena.weg(a, lauf)


func _ganze_dreiecke() -> bool:
	for m: MeshInstance3D in Spiel.fistus.figur.skelett.find_children("*", "MeshInstance3D", true, false):
		if m.skin == null:
			continue
		for s in m.mesh.get_surface_count():
			var t := m.mesh.surface_get_arrays(s)
			var uv: PackedVector2Array = t[Mesh.ARRAY_TEX_UV2]
			var reihe := _reihe(t)
			for i in reihe.size():
				if uv[reihe[i]].y != uv[reihe[i - i % 3]].y:
					return false
	return true


## Ecken der Dreiecke der Reihe nach, auch wenn sich Dreiecke Ecken teilen
func _reihe(teile: Array) -> PackedInt32Array:
	return teile[Mesh.ARRAY_INDEX] if teile[Mesh.ARRAY_INDEX] else PackedInt32Array(range(teile[Mesh.ARRAY_VERTEX].size()))


## L-KAMPF-10: Nach einem Wechsel der Wahnsinnsstufe sind die Flecken auf Fistus noch da
func test_flecken_nach_stufenwechsel() -> void:
	var z := await Zonenlauf.neu(lauf, 1)
	var figur := Spiel.fistus.figur
	var koerper: MeshInstance3D = figur.skelett.find_children("*", "MeshInstance3D", false, false)[0]
	for stufe in [2, 4, 1]:
		Aussehen.wende_an(figur, stufe, [], true)
		var namen := range(koerper.mesh.get_surface_count()).map(func(i: int) -> String: return koerper.mesh.surface_get_material(i).resource_name)
		lauf.pruefe("Flecken" in namen, "Stufe %d: der Körper trägt den Flecken-Shader %s" % [stufe, namen])
	await Zonenlauf.weg(z, lauf)


func _lebende_flecken() -> int:
	return Blut._flecken.filter(func(m: Variant) -> bool: return is_instance_valid(m)).size()
