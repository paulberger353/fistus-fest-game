extends RefCounted
## Die sieben Entdeckungen im Club und ihre Folgen.

var lauf: SceneTree


func _tritt(z: Zerstoerbar, wie_oft := 1) -> void:
	for i in wie_oft:
		z.nimm_treffer(Treffer.neu(Spiel.fistus, "tritt", 1).ziele(z))


## Hinstellen, hinschauen und E drücken, so wie es ein Spieler tut
func _benutze(ort: Vector3, ding: Benutzbar) -> void:
	var f := Spiel.fistus
	f.global_position = ort
	f.velocity = Vector3.ZERO
	await Arena.warte(lauf, 0.15)
	f.schaue_an(ding.griffpunkt())
	await Arena.warte(lauf, 0.15)
	lauf.pruefe(f.haende.ziel == ding, "Mit Blick auf „%s\" geht E genau dorthin (statt %s)" % [ding.wort, f.haende.ziel])
	ding.benutze(f)
	await Arena.warte(lauf, 1.4)


func test_lichtpult() -> void:
	var z := await Zonenlauf.neu(lauf, 2)
	var f: ClubFunde = z.funde
	var o := Vector3(-13.6, ClubAnbauten.OBEN + 0.02, 0)
	var saetze := []
	var hoere := func(wer: Node3D, text: String, _d: float) -> void:
		if is_instance_valid(z) and wer == z.ingo:
			saetze.append(text)
	Ereignisse.sprechblase.connect(hoere)
	await _benutze(o + Vector3(0, 0, -9.15), f.hebel[0])
	lauf.pruefe(z.raum.lichtspiel.strobo > 3.0, "Strobo läuft")
	await Arena.warte(lauf, 1.0)
	lauf.pruefe(saetze.any(func(s: String) -> bool: return s in Texte.alle("ingo.lichtpult")), "Detlef schimpft über die Anlage")
	f._pultpause = 0.0
	await _benutze(o + Vector3(0, 0, -8.6), f.hebel[1])
	var aus := func() -> int: return z.find_children("*", "Light3D", true, false).filter(func(l: Light3D) -> bool: return not l.visible).size()
	lauf.pruefe(f.dunkel > 0.0 and aus.call() > 5 and not z.raum.lichtspiel.visible, "Alles aus")
	Spiel.fistus.global_position = Vector3(0, 0.02, 6)
	await Arena.warte(lauf, 0.1)
	var nah := z.get_tree().get_nodes_in_group("figuren").any(func(k: Kaempfer) -> bool: return k.sieht_fistus() and k.abstand(Spiel.fistus) <= 2.5)
	lauf.pruefe(nah or z.zeuge() == null, "Im Dunkeln sieht ihn keiner klauen")
	await Arena.warte(lauf, 5.2)
	lauf.pruefe(f.dunkel <= 0.0 and aus.call() == 0 and z.raum.lichtspiel.visible, "Nach 5 s ist alles wieder an")
	f._pultpause = 0.0
	var vorher: float = z.raum.kugel.rotation.y
	await _benutze(o + Vector3(0, 0, -8.05), f.hebel[2])
	lauf.pruefe(f.schleudert > 0.0 and absf(z.raum.kugel.rotation.y - vorher) > 5.0, "Die Discokugel schleudert")
	var zerstoert := []
	Ereignisse.schandtat.connect(func(art: String, _o: Vector3, _w: Node) -> void: zerstoert.append(art))
	_tritt(z.raum.anbauten.lichtpult, 3)
	lauf.pruefe("zerstoeren" in zerstoert and f.hebel.all(func(b: Benutzbar) -> bool: return not b.aktiv), "Umgetreten: Schandtat, die Hebel sind tot")
	Ereignisse.sprechblase.disconnect(hoere)
	await Zonenlauf.weg(z, lauf)


func test_seil_und_wohnung() -> void:
	var z := await Zonenlauf.neu(lauf, 2)
	var f: ClubFunde = z.funde
	lauf.pruefe(f.seil.hat_bier() and is_equal_approx(f.seil.dauer, 60.0), "Im Eimer steht ein Bier, jede Minute ein neues")
	var stueck: Node3D = f.seil.stuecke()[0]
	Spiel.fistus.global_position = Vector3(-13.5, ClubAnbauten.OBEN + 0.02, -4.45)
	await Arena.warte(lauf, 0.15)
	Spiel.fistus.schaue_an(stueck.griffpunkt())
	await Arena.warte(lauf, 0.15)
	lauf.pruefe(Spiel.fistus.haende.ziel == stueck, "Von der Empore aus kommt er an das Bier")
	Spiel.hand = null
	await _benutze(Vector3(-5.4, ClubAnbauten.OBEN + 0.02, 9.9), f.kissen)
	lauf.pruefe(Spiel.hand != null and Spiel.hand.art == "joint" and not f.kissen.aktiv, "Unter dem Kissen liegt ein Joint")
	var brand: Brennbar = lauf.get_nodes_in_group("brennbar").filter(func(b: Brennbar) -> bool: return b.kennung == "matratze")[0]
	lauf.pruefe(brand.entzuende(brand.global_position), "Die Matratze fängt Feuer")
	await Arena.warte(lauf, Werte.zahl("welt", "feuer.zuendet") + 0.5)
	lauf.pruefe(brand.lage == Brennbar.Lage.BRENNT, "Sie brennt")
	await Zonenlauf.weg(z, lauf)


func test_garderobier() -> void:
	var z := await Zonenlauf.neu(lauf, 2)
	var g: Garderobier = z.funde.garderobier
	Spiel.stand.kleidung = []
	Spiel.hand = null
	Spiel.fistus.global_position = Vector3(-19.4, 0.02, -8.9)
	await Arena.warte(lauf, 0.2)
	Spiel.fistus.schaue_an(g.griffpunkt())
	await Arena.warte(lauf, 0.2)
	lauf.pruefe(Spiel.fistus.haende.ziel == g and g.hinweis(Spiel.fistus) == Texte.text("wort.befreien"), "E befreit ihn")
	g.benutze(Spiel.fistus)
	await Arena.warte(lauf, 2.5)
	lauf.pruefe(Spiel.hand != null and Spiel.hand.art == "schnaps" and Spiel.stand.kleidung.size() == 1, "Dafür gibt es Schnaps und Kleidung: %s" % [Spiel.stand.kleidung])
	lauf.pruefe(g.global_position.distance_to(g.klemmt_bei) > 0.8, "Er kommt heraus")
	await Arena.warte(lauf, 9.0)
	lauf.pruefe(g.global_position.distance_to(g.klemmt_bei) < 0.3 and g.hinweis(Spiel.fistus).is_empty(), "Und klemmt sich wieder ein, noch mal gibt es nichts")
	await Zonenlauf.weg(z, lauf)


func test_automat() -> void:
	var z := await Zonenlauf.neu(lauf, 2)
	var a: Snackautomat = z.raum.anbauten.automat
	var lose := func() -> Array: return lauf.get_nodes_in_group("lose_sachen").map(func(l: LoseSache) -> String: return l.sache.art)
	_tritt(a)
	lauf.pruefe(lose.call() == ["pommes"], "Erster Tritt: %s" % [lose.call()])
	_tritt(a)
	lauf.pruefe(lose.call() == ["pommes", "dose"] and not a.kaputt, "Zweiter Tritt: %s" % [lose.call()])
	_tritt(a)
	lauf.pruefe(a.kaputt and is_instance_valid(a.zahn), "Dritter Tritt: ein fremder Zahn, dann kippt er")
	await Arena.warte(lauf, 1.0)
	lauf.pruefe(lauf.get_nodes_in_group("lose_sachen").all(func(l: LoseSache) -> bool: return ClubAnbauten.in_flaeche(l.global_position, ClubAnbauten.SPIEL) and l.global_position.y > -0.1), "Alles liegt erreichbar in der Spielecke")
	await Zonenlauf.weg(z, lauf)


func test_merch() -> void:
	var z := await Zonenlauf.neu(lauf, 2)
	var saetze := []
	var hoere := func(wer: Node3D, text: String, _d: float) -> void:
		if is_instance_valid(z) and wer == z.ingo:
			saetze.append(text)
	Ereignisse.sprechblase.connect(hoere)
	Spiel.stand.kleidung = ["pylon"]
	await _benutze(Vector3(-4.8, 0.02, 18.1), z.funde.shirts)
	lauf.pruefe(Spiel.stand.kleidung == ["pylon", Aussehen.DETLEFSHIRT], "Er trägt das Shirt und behält den Rest an: %s" % [Spiel.stand.kleidung])
	var netz: MeshInstance3D = Spiel.fistus.figur.skelett.find_children("*", "MeshInstance3D", false, false)[0]
	var rosa := Array(netz.mesh.surface_get_arrays(0)[Mesh.ARRAY_COLOR]).filter(func(c: Color) -> bool: return c.r > c.g * 3.0 and c.b > c.g * 1.5).size()
	lauf.pruefe(rosa > 50, "Das Hemd ist rosa: %d Ecken" % rosa)
	await Arena.warte(lauf, 1.5)
	lauf.pruefe(Texte.text("ingo.merch_weg") in saetze, "Detlef feiert den ersten Verkauf")
	Filmriss.ziehe_an("klobrille")
	lauf.pruefe(Aussehen.DETLEFSHIRT in Spiel.stand.kleidung, "Ein Fundstück verdrängt es nicht")
	z.raum.anbauten.merch.pinkel_an(5.0)
	await Arena.warte(lauf, 2.0)
	lauf.pruefe(z.raum.anbauten.merch.kaputt and Texte.text("ingo.merch_nass") in saetze, "Angepinkelt: Preissenkung per Durchsage")
	Ereignisse.sprechblase.disconnect(hoere)
	await Zonenlauf.weg(z, lauf)


func test_schlaefer() -> void:
	var z := await Zonenlauf.neu(lauf, 2)
	var s: Sitzschlaefer = z.funde.schlaefer
	lauf.pruefe(z.funde.pfanne.stuecke().size() == 2, "Auf seinem Bauch liegen Pilze")
	Spiel.fistus.global_position = Vector3(15.9, 0.02, 18.6)
	await Arena.warte(lauf, 0.2)
	Spiel.fistus.schaue_an(s.griffpunkt())
	await Arena.warte(lauf, 0.2)
	lauf.pruefe(not s.hinweis_halten().is_empty(), "Halten zieht ihn aus")
	var taten := []
	Ereignisse.schandtat.connect(func(art: String, _o: Vector3, _w: Node) -> void: taten.append(art))
	s.zieh_aus()
	lauf.pruefe(s.ausgezogen and "ausziehen" in taten, "Hose weg")
	await Arena.warte(lauf, 25.0)
	lauf.pruefe(is_instance_valid(s) and s.liegt and s.figur.grundhaltung == "sitzen", "Er schläft weiter und verschwindet nicht")
	await Zonenlauf.weg(z, lauf)


func test_feuertonne() -> void:
	var z := await Zonenlauf.neu(lauf, 2)
	z.sollzahl = 0
	var g := Gast.neu("aengstlich")
	g.position = ClubUmbau.FEUER + Vector3(0, 0, 0.75)
	z.add_child(g)
	await Arena.warte(lauf, 0.3)
	lauf.pruefe(not g.has_meta("russ"), "Danebenstehen schadet nicht")
	var leben := g.leben
	var t := Treffer.neu(Spiel.fistus, "leicht", 1.0)
	t.taumeln = 0.6
	t.richtung = Vector3(0, 0, -1)
	g.nimm_treffer(t)
	await Arena.warte(lauf, 0.4)
	lauf.pruefe(g.has_meta("russ") and g.leben < leben - 1.5, "Dagegengeschlagen: verrußt, Leben %.0f statt %.0f" % [g.leben, leben])
	lauf.pruefe(g.find_children("*", "Feuer", false, false).size() == 1, "Er brennt")
	await Arena.warte(lauf, 3.0)
	lauf.pruefe(not is_instance_valid(g) or g.find_children("*", "Feuer", false, false).is_empty(), "Aber nur kurz")
	await Zonenlauf.weg(z, lauf)
