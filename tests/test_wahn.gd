extends RefCounted
## Die zwölf Erscheinungen (Pflichtenheft, Kapitel 13)

var lauf: SceneTree


func _trug() -> Trugbilder:
	return lauf.get_first_node_in_group("trugbilder")


func _gast(a: Arena, ort: Vector3) -> Gast:
	var g := Gast.neu()
	g.position = ort
	a.add_child(g)
	g.nimm_platz({"ort": ort, "blick": Vector3.ZERO})
	return g


func _stufe(n: int) -> void:
	Spiel.stand.dauerhaft.wahnsinn = 0.0 if n == 1 else Werte.zahl("fistus", "wahnsinn.stufe_%d" % n)


## L-WAHN-01: Alle zwölf lassen sich einzeln auslösen, laufen und räumen hinter sich auf. L-WAHN-02: Keine schadet
func test_alle_zwoelf() -> void:
	var a := await Arena.neu(lauf)
	var t := _trug()
	t.von_selbst = false
	Spiel.koerper.steht_still = true
	_stufe(4)
	for i in 3:
		_gast(a, Vector3(-3 + i * 3.0, 0, -11))
	a.add_child(Bau.klotz(Vector3(0, 0, -14), Vector3(20, 4, 0.3), Color.GRAY))
	Ton.musikstueck = "techno"
	await Arena.warte(lauf, 0.3)
	lauf.pruefe(Trugbilder.NAMEN.size() == 12, "Es sind zwölf")
	for n: String in Trugbilder.NAMEN:
		Spiel.koerper.leben = 100.0
		Spiel.fistus.global_position = Vector3.ZERO
		Spiel.fistus.rotation = Vector3.ZERO
		var e := t.loese_aus(n)
		lauf.pruefe(e != null, "Beginnt: " + n)
		if e == null:
			continue
		await Arena.warte(lauf, minf(e.dauer * 0.6, 3.0))
		lauf.pruefe(Spiel.koerper.leben >= 100.0, n + " verletzt nicht")
		e.zeit = maxf(e.zeit, e.dauer - 0.15)
		await Arena.warte(lauf, 0.4)
		lauf.pruefe(t.aktive.is_empty() and not is_instance_valid(e), n + " ist wieder weg")
	lauf.pruefe(lauf.get_nodes_in_group("scheingegner").is_empty(), "Keine Schein-Gegner bleiben übrig")
	Ton.musikstueck = ""
	await Arena.weg(a, lauf)


## L-WAHN-02: Welche ab welcher Stufe, mit den Abständen aus Kapitel 13, nie zweimal dieselbe, nie zur Unzeit
## L-WAHN-07: In Stufe 4 höchstens 18 s zwischen zwei Erscheinungen
func test_auswahl() -> void:
	var a := await Arena.neu(lauf)
	var t := _trug()
	for p: Array in [[1, ["augen"]], [2, ["augen", "tuscheln", "schatten", "schritte", "koepfe"]], [3, ["augen", "tuscheln", "schatten", "schritte", "koepfe", "gesichter", "zweiter_fistus", "ohne_gesicht", "waende", "musik"]]]:
		t.letzte = ""
		lauf.pruefe(t.moeglich(p[0]) == p[1], "Stufe %d: %s" % [p[0], t.moeglich(p[0])])
	lauf.pruefe("gegner" in t.moeglich(4), "Eingebildete Gegner nur in Stufe 4")
	t.letzte = "augen"
	lauf.pruefe(not "augen" in t.moeglich(4), "Nie zweimal hintereinander dieselbe")
	for p: Array in [[1, 45.0, 75.0], [2, 30.0, 50.0], [3, 20.0, 35.0], [4, 10.0, 18.0]]:
		_stufe(p[0])
		var kurz := 999.0
		var lang := 0.0
		for i in 300:
			var x := t._abstand()
			kurz = minf(kurz, x)
			lang = maxf(lang, x)
		lauf.pruefe(kurz >= p[1] and kurz < p[1] + 2.0 and lang <= p[2] and lang > p[2] - 2.0, "Stufe %d: alle %.0f bis %.0f s" % [p[0], kurz, lang])
	# Zwei Minuten in Stufe 4 mitzählen
	for i in 3:
		_gast(a, Vector3(-3 + i * 3.0, 0, -11))
	_stufe(4)
	Spiel.koerper.nachhall = 0.0
	t.letzte = ""
	t._rest = t._abstand()
	var seit := 0.0
	var groesste := 0.0
	var anzahl := 0
	var vorher := ""
	var doppelt := false
	for i in 60 * 120:
		await lauf.physics_frame
		Spiel.koerper.pegel = 50.0
		Spiel.koerper.leben = 100.0
		seit += 1.0 / 60.0
		if t._rest > 9.0 and seit > 1.0 and t.letzte != vorher:
			groesste = maxf(groesste, seit)
			seit = 0.0
			anzahl += 1
			doppelt = doppelt or t.letzte == vorher
			vorher = t.letzte
	lauf.pruefe(groesste <= 18.2 and anzahl >= 6, "Stufe 4: %d in zwei Minuten, höchstens %.1f s dazwischen" % [anzahl, groesste])
	lauf.pruefe(not doppelt, "Keine kam zweimal hintereinander")
	# Nie bei der Türprüfung, in Szenen oder während ein Boss schwer ausholt
	lauf.pruefe(t.darf(), "Sonst dürfen sie")
	Spiel.fistus.in_pruefung = true
	lauf.pruefe(not t.darf(), "Nicht bei der Türprüfung")
	Spiel.fistus.in_pruefung = false
	Spiel.koerper.steht_still = true
	lauf.pruefe(not t.darf(), "Nicht im Trip und auf der Party")
	Spiel.koerper.steht_still = false
	var s := Zwischenszene.new()
	Spiel.szene = s
	lauf.pruefe(not t.darf(), "Nicht in Szenen")
	Spiel.szene = null
	s.free()
	await Arena.weg(a, lauf)


## L-WAHN-03: Die Gäste tragen Fistus' Gesicht, nach dem Blinzeln ist alles normal
func test_gesichter() -> void:
	var a := await Arena.neu(lauf)
	var t := _trug()
	t.von_selbst = false
	_stufe(3)
	var g := _gast(a, Vector3(0, 0, -4))
	await Arena.warte(lauf, 0.2)
	var kopf := g.figur.skelett.find_bone("Head")
	var e: Erscheinung.Gesichter = t.loese_aus("gesichter")
	await Arena.warte(lauf, 0.5)
	var fremd := g.figur.skelett.find_children("*", "BoneAttachment3D", false, false).filter(func(n: Node) -> bool: return n.has_meta("aussehen") and not n.has_meta("teil"))
	lauf.pruefe(g in e.opfer and fremd.size() == 1 and g.figur.skelett.get_bone_pose_scale(kopf).x < 0.01, "Er trägt Fistus' Kopf statt seinem")
	var schwarz := 0
	for i in 90:
		await lauf.process_frame
		if float(a.anzeige.bild.get_shader_parameter("schwarz")) > 0.5:
			schwarz += 1
	lauf.pruefe(schwarz >= 6 and schwarz <= 9, "Ein Blinzeln von 0,12 s, waren %d Bilder" % schwarz)
	fremd = g.figur.skelett.find_children("*", "BoneAttachment3D", false, false).filter(func(n: Node) -> bool: return n.has_meta("aussehen") and not n.has_meta("teil"))
	lauf.pruefe(fremd.is_empty() and is_equal_approx(g.figur.skelett.get_bone_pose_scale(kopf).x, 1.0), "Danach hat er sein eigenes Gesicht")
	await Arena.weg(a, lauf)


## L-WAHN-04: Jeder Gegenstand aus A.8 spricht ab Stufe 2 (hier mit Chance 100 % und ohne Pause)
func test_gegenstaende() -> void:
	var a := await Arena.neu(lauf)
	var t := _trug()
	t.von_selbst = true
	t.chance = 1.0
	var saetze := []
	var merke := func(_w: Node3D, text: String, _d: float) -> void: saetze.append(text)
	Ereignisse.sprechblase.connect(merke)
	for stufe in [1, 2]:
		_stufe(stufe)
		for p: Array in [["becken", func() -> void: Ereignisse.schandtat.emit("klo", Vector3.ZERO, null)],
				["muelleimer", func() -> void: Ereignisse.zerstoert.emit("muelleimer_tanz", Vector3.ZERO)],
				["zapfhahn", func() -> void: Ereignisse.konsum.emit("zapfhahn")],
				["bierflasche", func() -> void:
					Spiel.hand = Sache.neu("flasche_gruen")
					Ereignisse.konsum.emit("bier")],
				["boxen", func() -> void: Ereignisse.zerstoert.emit("box_1_2", Vector3.ZERO)]]:
			t._pause = 0.0
			saetze.clear()
			p[1].call()
			await lauf.physics_frame
			var spricht := saetze.any(func(s: String) -> bool: return s in Texte.alle("gegenstand." + p[0]))
			lauf.pruefe(spricht == (stufe == 2), "Stufe %d, %s: %s" % [stufe, p[0], saetze])
	lauf.pruefe(t._pause > 19.0, "Danach sind 20 s Pause")
	Ereignisse.sprechblase.disconnect(merke)
	await Arena.weg(a, lauf)


## L-WAHN-05: Schritte enden 0,4 s nach ihm, Köpfe drehen sich nur beim Wegschauen, Geflüster ist nie verständlich
func test_schritte_und_koepfe() -> void:
	var a := await Arena.neu(lauf)
	var t := _trug()
	t.von_selbst = false
	var e: Erscheinung.Schritte = t.loese_aus("schritte")
	Input.action_press("vor")
	Input.action_press("rennen")
	await Arena.warte(lauf, 3.0)
	Input.action_release("vor")
	Input.action_release("rennen")
	lauf.pruefe(e.gezaehlt >= 4, "Er hört %d Schritte" % e.gezaehlt)
	while Vector2(Spiel.fistus.velocity.x, Spiel.fistus.velocity.z).length() > 0.4:
		await lauf.physics_frame
	var steht := e.zeit
	await Arena.warte(lauf, 2.0)
	lauf.pruefe(e.letzter <= steht + 0.42 and e._nach <= 0.0, "Der letzte kommt spätestens 0,4 s nach ihm, war %.2f" % (e.letzter - steht))
	e.zeit = e.dauer
	await Arena.warte(lauf, 0.1)
	var f := Spiel.fistus
	f.global_position = Vector3.ZERO
	f.rotation = Vector3.ZERO
	var leute := [_gast(a, Vector3(-1, 0, -5)), _gast(a, Vector3(1, 0, -5))]
	await Arena.warte(lauf, 0.2)
	var k: Erscheinung.Koepfe = t.loese_aus("koepfe")
	await Arena.warte(lauf, 0.6)
	for g: Gast in leute:
		lauf.pruefe(k.blicke[g].staerke < 0.01, "Er schaut hin, also schaut keiner")
	f.rotation.y = PI
	await Arena.warte(lauf, 0.6)
	for g: Gast in leute:
		lauf.pruefe(k.blicke[g].staerke > 0.9, "Er schaut weg, alle starren")
	f.rotation.y = 0.0
	await Arena.warte(lauf, 0.1)
	lauf.pruefe(k.blicke[leute[0]].staerke > 0.1 and k.blicke[leute[0]].staerke < 0.9, "Er schaut zurück und sieht sie noch zucken")
	await Arena.warte(lauf, 0.4)
	lauf.pruefe(k.blicke[leute[0]].staerke < 0.01, "Dann tun alle unschuldig")
	lauf.pruefe(Ton.gibt_es("fluestern_zischen"), "Geflüster ist nur Zischen")
	await Arena.weg(a, lauf)


## L-WAHN-06: Den zweiten Fistus gibt es unter 4 m nicht, den Gast ohne Gesicht nicht unter 3 m, beide ab Stufe 3
func test_verschwinden() -> void:
	var a := await Arena.neu(lauf)
	var t := _trug()
	t.von_selbst = false
	for p: Array in [["zweiter_fistus", 4.0], ["ohne_gesicht", 3.0]]:
		lauf.pruefe(Werte.zahl("wahn", p[0] + ".stufe") == 3.0, p[0] + " ab Stufe 3")
		Spiel.fistus.global_position = Vector3.ZERO
		await Arena.warte(lauf, 0.2)
		var e := t.loese_aus(p[0])
		lauf.pruefe(e != null, "Findet einen Platz")
		await Arena.warte(lauf, 0.5)
		lauf.pruefe(not e.vorbei, p[0] + " steht da")
		var ort: Vector3 = e.figur.global_position
		Spiel.fistus.global_position = ort + Vector3(0, 0, p[1] + 0.3)
		await Arena.warte(lauf, 0.05)
		lauf.pruefe(is_instance_valid(e), "%s bleibt bei %.1f m" % [p[0], p[1] + 0.3])
		Spiel.fistus.schaue_an(ort + Vector3.UP * 1.6)
		Spiel.fistus.global_position = ort + Vector3(0, 0, p[1] - 0.2)
		await Arena.warte(lauf, 0.1)
		lauf.pruefe(not is_instance_valid(e), "%s ist unter %.0f m weg" % p)
	await Arena.weg(a, lauf)


## L-WAHN-07: Eingebildete Gegner zerplatzen beim ersten Treffer, ohne zu verletzen oder zu zählen
func test_eingebildete() -> void:
	var a := await Arena.neu(lauf)
	var t := _trug()
	t.von_selbst = false
	_stufe(4)
	var f := Spiel.fistus
	var punkte: int = Spiel.stand.punkte
	var wahn: float = Spiel.stand.dauerhaft.wahnsinn
	await Arena.warte(lauf, 0.2)
	var e: Erscheinung.EingebildeteGegner = t.loese_aus("gegner")
	lauf.pruefe(e.gegner.size() in [2, 3], "Es sind zwei oder drei, sind %d" % e.gegner.size())
	await Arena.warte(lauf, 4.0)
	lauf.pruefe(Spiel.koerper.leben >= 100.0, "Ihre Schläge tun nicht weh")
	lauf.pruefe(not Spiel.kampf.laeuft(), "Sie zählen nicht zum Kampf")
	var s: Scheingegner = e.gegner[0]
	lauf.pruefe(s.global_position.distance_to(f.global_position) < 2.0, "Sie greifen an")
	s.global_position = f.global_position + f.vorn() * 1.0
	for i in range(1, e.gegner.size()):
		e.gegner[i].global_position = f.global_position - f.vorn() * 3.0
	f.schaue_an(s.mitte())
	f.angriffe.schlage("leicht")
	await Arena.warte(lauf, 0.6)
	lauf.pruefe(not is_instance_valid(s), "Der erste Treffer lässt ihn platzen")
	lauf.pruefe(Spiel.stand.punkte == punkte and is_equal_approx(Spiel.stand.dauerhaft.wahnsinn, wahn), "Keine Punkte, kein Wahnsinn")
	await Arena.warte(lauf, 4.5)
	lauf.pruefe(lauf.get_nodes_in_group("scheingegner").is_empty(), "Nach 8 s sind alle weg")
	# Unter Pilzen kommen dieselben in Regenbogenfarben, höchstens drei
	t.von_selbst = true
	_stufe(1)
	Spiel.koerper.wirke("pilze")
	var meiste := 0
	for i in 30:
		await Arena.warte(lauf, 0.5)
		meiste = maxi(meiste, lauf.get_nodes_in_group("scheingegner").size())
		Spiel.koerper.pegel = 50.0
	lauf.pruefe(meiste >= 1 and meiste <= 3, "Unter Pilzen bis zu drei, waren %d" % meiste)
	await Arena.weg(a, lauf)


## L-WAHN-02, L-KAMPF-03: Mit jeder Stufe wechseln Kopf und Hemd, das Hemd wird fleckiger und hängt weiter heraus
func test_aussehen() -> void:
	var a := await Arena.neu(lauf)
	var figur := Spiel.fistus.figur
	var flecken := 0
	Spiel.koerper.zone = 4
	var tief := 9.0
	for s in range(1, 5):
		var wahn: float = 0.0 if s == 1 else Werte.zahl("fistus", "wahnsinn.stufe_%d" % s)
		if s > 1:
			Spiel.koerper.mindestens_wahnsinn(wahn)
		await Arena.warte(lauf, 0.1)
		lauf.pruefe(Spiel.koerper.stufe() == s, "Stufe %d" % s)
		var koepfe := figur.skelett.find_children("*", "BoneAttachment3D", false, false).filter(func(n: Node) -> bool: return n.has_meta("aussehen"))
		lauf.pruefe(koepfe.size() == 1 and figur.get_meta("stufe") == s, "Er trägt Kopf und Hemd der Stufe %d" % s)
		var netz: Mesh = figur.skelett.find_children("*", "MeshInstance3D", false, false)[0].mesh
		var ecken := 0
		for f in netz.get_surface_count():
			ecken += netz.surface_get_array_len(f)
		lauf.pruefe(ecken > flecken, "Stufe %d hat mehr Flecken, %d statt %d Ecken" % [s, ecken, flecken])
		flecken = ecken
		var saum := _saum(netz)
		lauf.pruefe(saum < tief - 0.01, "Stufe %d: Das Hemd hängt weiter heraus, bis %.2f m" % [s, saum])
		tief = saum
	await Arena.weg(a, lauf)


## Tiefste Stelle des Hemds
func _saum(netz: Mesh) -> float:
	var tief := 9.0
	for f in netz.get_surface_count():
		var a := netz.surface_get_arrays(f)
		var farben: PackedColorArray = a[Mesh.ARRAY_COLOR]
		for i in farben.size():
			if Flecken.gleich(Color(Aussehen.HEMD), farben[i]):
				tief = minf(tief, a[Mesh.ARRAY_VERTEX][i].y)
	return tief


## L-WAHN-01: Die Musik leiert vier Sekunden, von 2,5 bis 3,5 s läuft sie rückwärts, danach geht sie normal weiter
func test_musik() -> void:
	var a := await Arena.neu(lauf)
	var t := _trug()
	t.von_selbst = false
	Ton.musikstueck = "techno_kampf"
	var e: Erscheinung.MusikVerzerrt = t.loese_aus("musik")
	await Arena.warte(lauf, 2.0)
	lauf.pruefe(e.rueckwaerts == null and is_equal_approx(Ton._spieler[Ton._aktiv].pitch_scale, 0.92), "Erst leiert sie um 8 %")
	await Arena.warte(lauf, 1.0)
	lauf.pruefe(e.rueckwaerts != null and is_equal_approx(e.rueckwaerts.pitch_scale, 1.09 * 0.92), "Dann läuft sie im Kampftempo rückwärts")
	await Arena.warte(lauf, 0.7)
	lauf.pruefe(e.rueckwaerts == null and not Ton._spieler[Ton._aktiv].stream_paused, "Nach einer Sekunde wieder vorwärts")
	await Arena.warte(lauf, 0.5)
	lauf.pruefe(not is_instance_valid(e) and is_equal_approx(Ton._spieler[Ton._aktiv].pitch_scale, 1.0), "Danach ist alles normal")
	Ton.musikstueck = ""
	await Arena.weg(a, lauf)
