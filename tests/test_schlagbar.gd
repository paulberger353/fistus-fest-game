extends RefCounted
## Alle lassen sich schlagen, jeder reagiert auf seine Art, und auch Dinge antworten. Auf der Party wird niemand sauer.

var lauf: SceneTree


func _treffer(schwer: bool, richtung := Vector3.FORWARD) -> Treffer:
	var t := Treffer.new()
	t.taeter = Spiel.fistus
	t.angriff = "faust"
	t.schaden = 5.0
	t.schwer = schwer
	t.rueckstoss = 1.5 if schwer else 0.3
	t.richtung = richtung
	return t


## Jede sichtbare Figur gehört zu einem Kämpfer oder steckt in einer treffbaren Hülle
func test_jeder_in_jeder_zone() -> void:
	for nummer: int in [1, 2, 3, 4, 5]:
		var z := await Zonenlauf.neu(lauf, mini(nummer, 4))
		if nummer == 5:
			await Zonenlauf.party(z, lauf)
		await Arena.warte(lauf, 0.3)
		var huellen := lauf.get_nodes_in_group("einstecker").map(func(e: Einstecker) -> Figur: return e.figur)
		var zahl := 0
		for f: Figur in z.find_children("*", "Figur", true, false):
			if not f.is_visible_in_tree() or f == Spiel.fistus.figur:
				continue
			zahl += 1
			lauf.pruefe(f in huellen or _steckt_ein(f), "Zone %d: %s bei %s lässt sich schlagen" % [nummer, str(f.name), f.global_position])
		lauf.pruefe(zahl > 0, "Zone %d hat %d Figuren" % [nummer, zahl])
		await Zonenlauf.weg(z, lauf)


## Kämpfer und das Pärchen nehmen den Treffer selbst an
func _steckt_ein(f: Node) -> bool:
	while f:
		if f is CollisionObject3D and f.has_method("nimm_treffer"):
			return true
		f = f.get_parent()
	return false


func _huelle(a: Arena, art: Einstecker.Art, saetze := "") -> Einstecker:
	var f := Figur.spielfigur("gast_05")
	f.position = Vector3(0, 0, -3)
	a.add_child(f)
	return Einstecker.mit_mund(f, "mann_hell", saetze, art)


func test_steht_wieder_auf() -> void:
	var a := await Arena.neu(lauf)
	var e := _huelle(a, Einstecker.Art.FEIERT, "party.getroffen")
	var ort := e.figur.global_position
	await Arena.warte(lauf, 0.1)
	var gesagt: Array[String] = []
	var hoere := func(_wer: Node3D, text: String, _d: float) -> void: gesagt.append(text)
	Ereignisse.sprechblase.connect(hoere)
	lauf.pruefe(e.nimm_treffer(_treffer(true)) and e.liegt, "Ein schwerer Schlag wirft ihn um")
	lauf.pruefe(not e.nimm_treffer(_treffer(true)), "Am Boden lässt man ihn in Ruhe")
	await Arena.warte(lauf, 1.0)
	lauf.pruefe(e.figur.global_position.distance_to(ort) > 0.9, "Er ist geflogen: %.1f m" % e.figur.global_position.distance_to(ort))
	var t := 0.0
	while e.beschaeftigt() and t < 14.0:
		await Arena.warte(lauf, 0.1)
		t += 0.1
	lauf.pruefe(not e.beschaeftigt() and e.figur.global_position.distance_to(ort) < 0.05, "Nach %.1f s steht er wieder auf seinem Platz" % t)
	e.zahl = 0
	for i in 3:
		lauf.pruefe(not e.liegt and e.nimm_treffer(_treffer(false)), "Leichter Schlag %d" % (i + 1))
		await Arena.warte(lauf, 0.4)
	lauf.pruefe(e.liegt, "Drei leichte Schläge werfen ihn auch um")
	lauf.pruefe(gesagt.all(func(s: String) -> bool: return s in Texte.alle("party.getroffen")), "Er lacht darüber: %s" % [gesagt])
	Ereignisse.sprechblase.disconnect(hoere)
	await Arena.weg(a, lauf)


## Wer sitzt, liegt oder tot in der Polonaise hängt, bleibt, wo er ist
func test_bleibt_am_platz() -> void:
	for art: Einstecker.Art in [Einstecker.Art.SITZT, Einstecker.Art.LIEGT, Einstecker.Art.SCHLAFF]:
		var a := await Arena.neu(lauf)
		var e := _huelle(a, art, "statist.geschlagen_schlaf")
		await Arena.warte(lauf, 0.1)
		var ort := e.figur.global_position
		var ruhe: Transform3D = e.figur.get_child(0).transform
		e.nimm_treffer(_treffer(true, Vector3.RIGHT))
		await Arena.warte(lauf, 0.12)
		var bewegt: bool = not e.figur.get_child(0).transform.is_equal_approx(ruhe)
		await Arena.warte(lauf, 1.4)
		lauf.pruefe(bewegt and not e.liegt and e.figur.global_position.is_equal_approx(ort) and e.figur.get_child(0).transform.is_equal_approx(ruhe), "Art %d zuckt und bleibt sitzen" % art)
		await Arena.weg(a, lauf)


func test_dinge_antworten() -> void:
	var z := await Zonenlauf.neu(lauf, 1)
	var arten := {}
	for m: Moebelstueck in z.find_children("*", "Moebelstueck", true, false):
		if not arten.has(m.art):
			arten[m.art] = m
	lauf.pruefe(arten.size() >= 5, "Verschiedene Dinge: %s" % [arten.keys()])
	for art: String in arten:
		var m: Moebelstueck = arten[art]
		var ort := m.global_position
		m.nimm_treffer(_treffer(true))
		await Arena.warte(lauf, 0.05)
		lauf.pruefe(m.schlaege == 1 and m._wackler != null and not m._wackler.basis.is_equal_approx(Basis()), "%s wackelt" % art)
		if art in Moebelstueck.AUTOS:
			await Arena.warte(lauf, 0.3)
			lauf.pruefe(m._alarm > 3.0 and m._blinker.size() == 2, "%s hupt und blinkt" % art)
			await Arena.warte(lauf, 4.2)
			lauf.pruefe(m._alarm <= 0.0 and not m._blinker[0].visible, "%s gibt wieder Ruhe" % art)
		lauf.pruefe(m.global_position == ort, "%s steht noch da" % art)
	await Zonenlauf.weg(z, lauf)


## Wer in der dichten Menge getroffen wird, fliegt um, steht auf und verschwindet wieder in ihr
func test_menge() -> void:
	var z := await Zonenlauf.neu(lauf, 4)
	await Zonenlauf.party(z, lauf)
	await Arena.warte(lauf, 0.3)
	var s: Mengenschlag = lauf.get_first_node_in_group("mengenschlag")
	var m := s.mengen[0]
	for i in Mengenschlag.HOECHSTENS + 2:
		var nr := -1
		for k in m.anzahl():
			if not m.ist_versteckt(k):
				nr = k
				break
		var ort := m.steht_bei(nr)
		Spiel.fistus.global_position = ort + Vector3(0, 0, 1.0)
		Spiel.fistus.rotation = Vector3.ZERO
		await lauf.physics_frame
		s.schlag(_treffer(true), 1.6)
		lauf.pruefe(s.da.size() <= Mengenschlag.HOECHSTENS, "Höchstens fünf zugleich")
	lauf.pruefe(s.da.size() >= 1, "Er hat welche erwischt: %d" % s.da.size())
	Spiel.fistus.global_position = Vector3(0, 0.02, 0)
	var t := 0.0
	while not s.da.is_empty() and t < 25.0:
		await Arena.warte(lauf, 0.5)
		t += 0.5
	lauf.pruefe(s.da.is_empty() and range(m.anzahl()).all(func(k: int) -> bool: return not m.ist_versteckt(k)), "Nach %.0f s sind alle wieder in der Menge" % t)
	await Zonenlauf.weg(z, lauf)


# --- Schlussparty ---------------------------------------------------------

func test_party() -> void:
	var z := await Zonenlauf.neu(lauf, 4, func() -> void:
		Spiel.stand.tot = ["kante", "runa"] as Array[String]
		Spiel.stand.verletzt = ["strich"] as Array[String])
	await Zonenlauf.party(z, lauf)
	await Arena.warte(lauf, 0.4)
	var p: Party = z.party
	# Sein Vortanz ist vorbei, ab jetzt spielt der Spieler
	p._von_selbst = false
	await Arena.warte(lauf, 0.3)
	var f := Spiel.fistus
	var punkte := Spiel.stand.punkte
	var pol: Polonaise = z.fest.polonaise
	lauf.pruefe(pol.glieder.size() >= Polonaise.MINDESTENS and pol.glieder.size() <= Polonaise.HOECHSTENS, "Polonaise mit %d Gliedern" % pol.glieder.size())
	var huellen: Array = lauf.get_nodes_in_group("einstecker")
	var schlaff := huellen.filter(func(e: Einstecker) -> bool: return e.art == Einstecker.Art.SCHLAFF)
	lauf.pruefe(schlaff.size() == 2, "Der Tote und Greta hängen drin: %d" % schlaff.size())
	for e: Einstecker in schlaff:
		lauf.pruefe(_traegt(e.figur, "partyhut"), "Tote tragen Partyhütchen")
	lauf.pruefe(huellen.any(func(e: Einstecker) -> bool: return _traegt(e.figur, "verband")), "Besiegte tragen Verband")
	# Trinken, pinkeln und beleidigen gehen, nichts davon hat Folgen
	Spiel.koerper.drang = 80.0
	var opfer: Einstecker = huellen.filter(func(e: Einstecker) -> bool: return e.art == Einstecker.Art.FEIERT)[0]
	f.global_position = opfer.figur.global_position + Vector3(0, 0.02, 1.1)
	f.rotation = Vector3.ZERO
	await Arena.tippe(lauf, "schlagen", 0.1)
	await Arena.warte(lauf, 0.8)
	lauf.pruefe(lauf.get_nodes_in_group("einstecker").any(func(e: Einstecker) -> bool: return e.zahl > 0), "Der Schlag kommt an")
	var silben := p.karaoke.zahl
	for i in 4:
		var k := InputEventKey.new()
		k.keycode = KEY_K
		k.pressed = true
		p.karaoke._input(k)
		p.karaoke._input(_echo(k))
	lauf.pruefe(p.karaoke.zahl == silben + 4, "Vier Tastendrücke, vier Silben, Halten zählt nicht")
	lauf.pruefe(p.karaoke.silben.any(func(s: Dictionary) -> bool: return s.menge), "Die vierte grölt die Menge zurück")
	await Arena.warte(lauf, 1.0)
	lauf.pruefe(Spiel.koerper.leben == 100.0 and Spiel.stand.punkte == punkte and not Spiel.kampf.laeuft(), "Kein Schaden, keine Punkte, kein Kampf")
	Input.action_press("ausweichen")
	await Arena.warte(lauf, 0.3)
	lauf.pruefe(p.tanzt and f.figur.unten.current_animation.contains("cancan"), "Er tanzt: %s" % f.figur.unten.current_animation)
	Input.action_release("ausweichen")
	await Zonenlauf.weg(z, lauf)


func _echo(k: InputEventKey) -> InputEventKey:
	var e: InputEventKey = k.duplicate()
	e.echo = true
	return e


func _traegt(f: Figur, teil: String) -> bool:
	return f.skelett.get_children().any(func(k: Node) -> bool: return k.get_meta("teil", "") == teil)
