extends RefCounted
## Leute und Geschichten auf dem Vorplatz: Bio-Bernd, Schläfer, Entdeckungen, Kleidung, Zustecken, Vorspiel an der Tür

var lauf: SceneTree


## Zone 1, in der alle Figuren außer den genannten stillstehen
func _zone(wach: Callable = Callable(), saat := 3) -> Zone:
	Spiel.zufall.seed = saat
	Spiel._setze_stand(Spielstand.new())
	Spiel.stand.dauerhaft.pflichtbier = true
	Spiel.koerper.pegel = 40.0
	Spiel.koerper.steht_still = true
	Spiel.kampf = Kampfleitung.new()
	Spiel._prueft_angriffe = false
	Spiel.hand = null
	var z: Zone = load("res://szenen/zone1_draussen.tscn").instantiate()
	lauf.root.add_child(z)
	await Arena.warte(lauf, 0.05)
	Spiel.fistus.gehalten = false
	for k: Node in lauf.get_nodes_in_group("figuren"):
		if not wach.is_valid() or not wach.call(k):
			k.process_mode = Node.PROCESS_MODE_DISABLED
	return z


func _weg(z: Zone) -> void:
	z.queue_free()
	await lauf.process_frame
	await lauf.process_frame


func _warte(sekunden: float, bis: Callable = Callable()) -> bool:
	for i in int(sekunden * 60.0):
		await lauf.physics_frame
		if bis.is_valid() and bis.call():
			return true
	return not bis.is_valid()


func test_lauch() -> void:
	var z := await _zone(func(k: Node) -> bool: return k is BioBernd)
	var m: BioBernd = z.malte
	var f := Spiel.fistus
	f.global_position = m.global_position + Vector3(0, 0, 1.0)
	var rad: Zerstoerbar = z._rad
	lauf.pruefe(not m.wuetend, "Von allein greift er nicht an")
	rad.zerstoere(true)
	lauf.pruefe(m.wuetend, "Liegt sein Rad um, wird er wütend")
	var schlaege := []
	var offen := 0.0
	var laengen := [m.lauch]
	var war := ""
	for i in 60 * 14:
		await lauf.physics_frame
		Spiel.koerper.leben = 100.0
		f.velocity = Vector3.ZERO
		f.global_position = m.global_position + (f.global_position - m.global_position).limit_length(0.95)
		if m.angriff != war:
			war = m.angriff
			if not war.is_empty() and offen <= 0.0:
				schlaege.append(i)
		if not is_equal_approx(m.lauch, laengen[-1]):
			laengen.append(m.lauch)
		if m.offen_zeit > 0.0:
			offen += 1.0 / 60.0
		elif offen > 0.0:
			break
	lauf.pruefe(schlaege.size() == 3, "Drei Schläge vor der Pause, gezählt: %d" % schlaege.size())
	lauf.pruefe(absf(offen - 2.5) < 0.1, "Danach 2,5 s offen, gemessen %.2f" % offen)
	lauf.pruefe(laengen.size() >= 2 and absf(laengen[0] - laengen[1] - 0.15) < 0.001, "Je Treffer 15 cm kürzer: %s" % [laengen])
	lauf.pruefe(absf(m.reichweite("lauch_schlag") - lerpf(0.9, 1.8, (m.lauch - 0.3) / 1.1)) < 0.001, "Reichweite sinkt mit dem Lauch")
	for i in 12:
		m.bei_erfolg("lauch_schlag")
	lauf.pruefe(is_equal_approx(m.lauch, 0.3) and is_equal_approx(m.reichweite("lauch_schlag"), 0.9), "Kürzer als 30 cm wird er nicht: %.2f" % m.lauch)
	var pilze := lauf.get_nodes_in_group("lose_sachen").size()
	m.nimm_treffer(Treffer.neu(f, "schlag", 500.0))
	await _warte(0.2)
	var neu := lauf.get_nodes_in_group("lose_sachen").filter(func(l: LoseSache) -> bool: return l.sache.art == "pilz")
	lauf.pruefe(m.liegt and neu.size() == 3, "Liegt er, liegen drei Pilze da: %d (vorher %d Sachen)" % [neu.size(), pilze])
	await _weg(z)


## Jeder Anlass bringt ihn auf, aufs Dach und in den Park geht er nicht mit
func test_bernds_anlaesse() -> void:
	for anlass: String in ["beleidigt", "angepinkelt", "beklaut", "schlag"]:
		var z := await _zone()
		var m: BioBernd = z.malte
		match anlass:
			"beklaut":
				m.beklaut("dose")
			"schlag":
				m.nimm_treffer(Treffer.neu(Spiel.fistus, "schlag", 2.0))
			_:
				m.call(anlass)
		lauf.pruefe(m.wuetend, "Anlass %s macht ihn wütend" % anlass)
		for o: Array in [[Vector3(-10, 0, 8), true], [Vector3(-24, 0, 8), true], [Vector3(-23, 3.4, -1), false], [Vector3(26, 0, 4), false], [Vector3(-30, 1.2, -2), false]]:
			Spiel.fistus.global_position = o[0]
			lauf.pruefe(m.erreichbar() == o[1], "Bei %s folgt er: %s" % o)
		await _weg(z)


## Im Beet pinkeln heißt Ärger mit Bio-Bernd, Lauch in der Hand hat er immer
func test_lauch_in_der_hand() -> void:
	var z := await _zone()
	lauf.pruefe(z.malte.figur.sache_in_hand("Right") != null, "Der Lauch ist in der Hand")
	lauf.pruefe(z.malte.figur.skelett.get_children().any(func(k: Node) -> bool: return k.get_meta("teil", "") == "fahrradhelm"), "Er trägt den Fahrradhelm")
	await _weg(z)


func test_schlaefer() -> void:
	var z := await _zone()
	var alle := z.find_children("*", "Node3D", true, false).filter(func(n: Node) -> bool: return n is Schlaefer)
	lauf.pruefe(alle.size() == 2, "Banane und Uwe schlafen: %d" % alle.size())
	for s: Schlaefer in alle:
		var becken := s.griffpunkt()
		lauf.pruefe(Vector2(becken.x - s.global_position.x, becken.z - s.global_position.z).length() < 0.15, "Becken von %s liegt auf dem Platz" % s.name_text)
		lauf.pruefe(becken.y - s.global_position.y < 0.35, "%s liegt, Becken %.2f hoch" % [s.name_text, becken.y - s.global_position.y])
	var banane: Schlaefer = alle.filter(func(s: Schlaefer) -> bool: return s.fund != null)[0]
	var f := Spiel.fistus
	f.global_position = Vector3(-3.9, 0.05, 12.7)
	await _warte(0.3)
	lauf.pruefe(not banane.hinweis(f).is_empty(), "Lässt sich durchsuchen")
	f.handlung = {}
	banane.benutze(f)
	var da := await _warte(6.0, func() -> bool: return Spiel.hand != null)
	lauf.pruefe(da and Spiel.hand.substanz() == "bier", "Fund ist ein Bier")
	lauf.pruefe(banane.hinweis(f).is_empty(), "Nur einmal")
	await _weg(z)


## Jede Entdeckung hat etwas zum Anfassen in Reichweite
func test_entdeckungen_haben_inhalt() -> void:
	var z := await _zone()
	for e: Array in PlatzEbenen.ENTDECKUNGEN:
		var nah := lauf.get_nodes_in_group("benutzbar").filter(func(b: Node3D) -> bool: return b.griffpunkt().distance_to(e[1] + Vector3.UP * 0.5) < e[2] + 1.2)
		lauf.pruefe(not nah.is_empty(), "Entdeckung %s: nichts zum Benutzen" % e[0])
	await _weg(z)


## Der Automat fällt nie um, scheppert und zieht die Blicke auf sich
func test_leergut() -> void:
	var z := await _zone()
	var a: Zerstoerbar = lauf.get_nodes_in_group("zerstoerbar").filter(func(n: Zerstoerbar) -> bool: return n.kennung == "leergutautomat")[0]
	var g := Gast.neu("meckerer")
	g.position = a.global_position + Vector3(3, 0, -5)
	z.add_child(g)
	await lauf.physics_frame
	var saetze := []
	var merke := func(_w: Node3D, text: String, _d: float) -> void: saetze.append(text)
	Ereignisse.sprechblase.connect(merke)
	for i in 6:
		a.nimm_treffer(Treffer.neu(Spiel.fistus, "tritt", 5.0))
		await _warte(0.7)
	Ereignisse.sprechblase.disconnect(merke)
	lauf.pruefe(not a.kaputt, "Er steht nach sechs Tritten noch")
	lauf.pruefe(saetze.any(func(s: String) -> bool: return s in Texte.alle("leergut.flucht")), "Drin flucht jemand: %s" % [saetze])
	lauf.pruefe(g.abgelenkt > 0.0, "Der Gast schaut hin")
	await _weg(z)


func test_hut_und_zwei_euro() -> void:
	var z := await _zone()
	Spiel.stand.kleidung = ["pylon"]
	var hut: Benutzbar = lauf.get_nodes_in_group("benutzbar").filter(func(b: Node3D) -> bool: return b is Benutzbar and b.griffpunkt().distance_to(Vector3(29.1, 0.75, -4.5)) < 0.2)[0]
	var f := Spiel.fistus
	f.global_position = Vector3(28.3, 0.65, -3.9)
	await _warte(0.4)
	f.handlung = {}
	hut.benutze(f)
	await _warte(4.0, func() -> bool: return "hut" in Spiel.stand.kleidung)
	lauf.pruefe(Spiel.stand.kleidung == ["hut"], "Hut statt Pylon: %s" % [Spiel.stand.kleidung])
	lauf.pruefe(not hut.aktiv, "Den Hut gibt es einmal")
	await _weg(z)


## Nur in der Schlange, zählt als Provokation, bringt Punkte
func test_zustecken() -> void:
	var z := await _zone()
	var g: Gast = z.schlange.gaeste().filter(func(k: Gast) -> bool: return k != z.hawaii)[0]
	g.sache = null
	Spiel.hand = Sache.neu("flasche_braun")
	lauf.pruefe(g.hinweis(null) == Texte.text("wort.zustecken"), "In der Schlange lässt sich zustecken: %s" % g.hinweis(null))
	var fremd: Gast = lauf.get_nodes_in_group("figuren").filter(func(k: Node) -> bool: return k is Gast and not k.has_meta("schlange") and k.kennung.is_empty())[0]
	fremd.sache = null
	lauf.pruefe(fremd.hinweis(null).is_empty(), "Anderswo steht das Angebot nicht im Weg")
	var vorher: int = z.schlange.provokationen
	var f := Spiel.fistus
	f.global_position = g.global_position + Vector3(0, 0, 0.9)
	await _warte(0.3)
	f.handlung = {}
	g.benutze(f)
	await _warte(3.0, func() -> bool: return g.sache != null)
	lauf.pruefe(g.sache != null and g.sache.art == "flasche_braun" and Spiel.hand == null, "Der Gast hat jetzt das Bier")
	lauf.pruefe(z.schlange.provokationen == vorher + 1, "Das zählt als Provokation: %d" % z.schlange.provokationen)
	await _weg(z)


func test_verlallte_antworten() -> void:
	for a: Array in [[0.0, "Nur Wasser.", "Nur Wasser."], [30.0, "Nur Wasser.", "Nuur Wasser."], [30.0, "Was haste denn da?", "Waas haste denn da?"], [50.0, "Nur Wasser.", "Nur Wasesr."], [50.0, "Was haste denn da?", "Was hatse dnen da?"]]:
		lauf.pruefe(Lallen.antwort(a[1], a[0]) == a[2], "Bei %d %%: %s statt %s" % [a[0], Lallen.antwort(a[1], a[0]), a[2]])
	for satz: String in ["Nur Wasser.", "Was haste denn da?", "Ich heiße Thomas."]:
		var buchstaben := func(t: String) -> int: return Array(t.split("")).filter(func(z: String) -> bool: return z.to_lower() != z.to_upper() or z in ["~", "ß"]).size()
		var n: int = buchstaben.call(satz)
		var wirr := Lallen.antwort(satz, 70.0)
		lauf.pruefe(buchstaben.call(wirr) == n + n / 4, "Jeder vierte Buchstabe doppelt: %s" % wirr)
		var blau := Lallen.antwort(satz, 90.0)
		lauf.pruefe(blau.count("~") == (n + n / 4) / 3, "Jeder dritte fehlt: %s" % blau)
		lauf.pruefe(Lallen.antwort(satz, 90.0) == blau, "Bleibt beim Zeichnen gleich")


## Wer ausgezogen wird, gibt seine Teile her: je Stelle bleibt genau eins
func test_kleidung() -> void:
	var z := await _zone()
	var g := Gast.neu("meckerer")
	g.position = Vector3(-10, 0, 6)
	g.kleider.assign(["sonnenbrille", "hut"])
	z.add_child(g)
	Spiel.stand.kleidung = ["pylon", "taucherbrille"]
	g._gib_kleidung_her()
	var da: Array = Spiel.stand.kleidung.duplicate()
	da.sort()
	lauf.pruefe(da == ["hut", "sonnenbrille"], "Neues ersetzt Altes an derselben Stelle: %s" % [da])
	lauf.pruefe(g.kleider.is_empty(), "Der Gast trägt es nicht mehr")
	for teil: String in Aussehen.STELLEN:
		lauf.pruefe(Sache.hole_netz(teil) != null, "Netz für %s" % teil)
		var knoten := Figur.spielfigur("gast_05")
		z.add_child(knoten)
		Aussehen.trage(knoten, teil)
		lauf.pruefe(knoten.skelett.get_children().any(func(k: Node) -> bool: return k.get_meta("teil", "") == teil), "%s lässt sich anziehen" % teil)
		knoten.free()
	await _weg(z)


## Das Vorspiel: Hemd hinein, Pulli bleibt draußen, Tür wieder zu. Fistus rutscht nicht mit hinein.
func test_vorspiel() -> void:
	var z := await _zone(func(k: Node) -> bool: return k is Tuersteher)
	var f := Spiel.fistus
	z.lage = 1
	f.global_position = Vector3(3, 0.05, -4.0)
	var saetze := []
	var merke := func(_w: Node3D, text: String, _d: float) -> void: saetze.append(text)
	Ereignisse.sprechblase.connect(merke)
	var auf := await _warte(20.0, func() -> bool: return z.tuer.offen)
	lauf.pruefe(auf and z.leben.spielt(), "Die Tür geht für das Hemd auf")
	lauf.pruefe(not z._eingang_frei(), "Für Fistus zählt sie nicht als offen")
	var hemd: Gast = z.leben._mit_hemd
	var zu := await _warte(20.0, func() -> bool: return not z.tuer.offen)
	lauf.pruefe(zu and not is_instance_valid(hemd), "Er ist drin, die Tür wieder zu")
	await _warte(6.0, func() -> bool: return not z.leben.spielt())
	Ereignisse.sprechblase.disconnect(merke)
	lauf.pruefe(not z.leben.spielt() and Texte.text("tuersteher.hemd_rein") in saetze and Texte.text("tuersteher.pulli_raus") in saetze, "Beide Sätze fallen: %s" % [saetze])
	lauf.pruefe(z.lage == 1, "Danach ist alles wie vorher")
	await _weg(z)


## Schlägerei oder Kampf mitten im Vorspiel: Die Tür bleibt so, wie der Ablauf sie braucht
func test_vorspiel_bricht_ab() -> void:
	var z := await _zone(func(k: Node) -> bool: return k is Tuersteher)
	z.lage = 1
	Spiel.fistus.global_position = Vector3(3, 0.05, -4.0)
	await _warte(20.0, func() -> bool: return z.tuer.offen)
	z.kante.nimm_treffer(Treffer.neu(Spiel.fistus, "leicht", 5.0))
	await _warte(0.5)
	lauf.pruefe(not z.leben.spielt(), "Der Kampf bricht das Vorspiel ab")
	lauf.pruefe(not z.tuer.offen, "Im Kampf ist die Tür zu")
	await _weg(z)


## Steht die Tür noch für den im Hemd offen, wenn Fistus sich anstellt, geht sie zu und bleibt zu, auch wenn er durchfällt
func test_anstellen_im_vorspiel() -> void:
	var z := await _zone(func(k: Node) -> bool: return k is Tuersteher)
	z.lage = 1
	Spiel.fistus.global_position = Vector3(3, 0.05, -4.0)
	Spiel.stand.dauerhaft.hinweise = ["pruefung"]
	var auf := await _warte(20.0, func() -> bool: return z.tuer.offen)
	Spiel.stand.kleidung.append("hawaiihemd")
	z._stelle_dich_an()
	lauf.pruefe(auf and z.pruefung != null, "Die Prüfung beginnt mitten im Vorspiel")
	await _warte(0.2)
	lauf.pruefe(not z.tuer.offen and not z.leben.spielt(), "Das bricht das Vorspiel ab, und die Tür geht zu")
	z.pruefung.zaehle_fehler()
	z.pruefung.zaehle_fehler()
	await _warte(5.0, func() -> bool: return z.lage != z.Lage.PRUEFUNG)
	await Zonenlauf.szene_vorbei(lauf)
	lauf.pruefe(z.lage == z.Lage.VORPLATZ and z.erwischt_zahl == 1, "Durchgefallen, er liegt am Container: Lage %d, %d mal erwischt" % [z.lage, z.erwischt_zahl])
	lauf.pruefe(not z.tuer.offen and not z._eingang_frei() and z.aufgabe() != Texte.text("aufgabe.hinein"), "Die Tür ist zu, der Eingang nicht frei")
	await _weg(z)


## Auch dem Gast aus dem Vorspiel kann man das Hemd abnehmen: am Liegenden und, wenn er wieder aufsteht, vom Boden
func test_zweites_hemd() -> void:
	for wach in 2:
		var z := await _zone(func(k: Node) -> bool: return k is Tuersteher)
		z.lage = 1
		Spiel.fistus.global_position = Vector3(3, 0.05, -4.0)
		await _warte(1.5, func() -> bool: return z.leben._mit_hemd != null)
		await _warte(0.5)
		var g: Hawaiigast = z.leben._mit_hemd
		g.nimm_treffer(Treffer.neu(Spiel.fistus, "leicht", 9999.0).ziele(g))
		await _warte(1.5)
		lauf.pruefe(g.liegt and g.hinweis(Spiel.fistus) == Texte.text("wort.hemd"), "Er liegt da und trägt das Hemd")
		if wach == 0:
			g.benutze(Spiel.fistus)
			await _warte(2.0)
			lauf.pruefe(z.hat_hemd() and not g.hat_hemd, "Fistus zieht es ihm aus")
		else:
			g.liege_zeit = 0.0
			await _warte(Werte.zahl("kampf", "ko.aufstehen") + 0.3)
			lauf.pruefe(is_instance_valid(g.liegendes) and g.tut == Gast.Tut.GEHT, "Er geht ohne das Hemd heim, es bleibt liegen")
			lauf.pruefe(z.schlange.plaetze[-1].get("wer") == z.hawaii and z.hawaii.hat_hemd, "Der andere steht weiter in der Schlange")
			g.liegendes.benutze(Spiel.fistus)
			await _warte(2.0)
			lauf.pruefe(z.hat_hemd(), "Vom Boden geht es auch")
		await _weg(z)


## Vor der Tür: Jannik knackt mit den Knöcheln und lockt dann mit der Hand
func test_jannik_lockt() -> void:
	var z := await _zone(func(k: Node) -> bool: return k is Tuersteher)
	z.lage = 1
	z.leben._vorspiel = 3
	Spiel.fistus.global_position = z.kante.global_position + Vector3(-1, 0.05, 4.0)
	await _warte(0.2)
	lauf.pruefe(z.leben._knackt > 0.0 and z.kante._hin_rest > 2.0, "Erst knacken die Knöchel, dabei schaut er Fistus an")
	var gelockt := await _warte(3.0, func() -> bool: return z.leben._knackt <= 0.0)
	lauf.pruefe(gelockt and z.kante._hin_rest > 1.0, "Dann lockt er ihn heran")
	for clip: String in ["knoechel", "heranwinken"]:
		lauf.pruefe(Bewegungen.gibt_es(clip), "Bewegung %s" % clip)
	await _weg(z)


## Der Verprügelte sitzt auf der Kiste, seine Beine hängen davor und stecken nicht darin
func test_eisbeutel_sitzt() -> void:
	var z := await _zone()
	var m: Statist = z.find_children("*", "Node3D", true, false).filter(func(n: Node) -> bool: return n is Statist and n.name_text == "Verprügelter")[0]
	var s := m.figur.skelett
	for knochen: String in ["LeftLowerLeg", "RightLowerLeg", "LeftFoot", "RightFoot"]:
		var o := s.global_transform * s.get_bone_global_pose(s.find_bone(knochen)).origin
		lauf.pruefe(o.x < 13.3 - 0.22 - 0.05, "%s ist vor der Kiste: %.2f" % [knochen, o.x])
	var h := s.global_transform * s.get_bone_global_pose(s.find_bone("Hips")).origin
	await _warte(0.5)
	var hand := m.figur.handort("Right")
	var schlaefe := m.kopf() - Vector3.UP * 0.13
	lauf.pruefe(hand.distance_to(schlaefe) < 0.5 and hand.y > h.y + 0.5, "Den Eisbeutel hält er an die Schläfe: %.2f m" % hand.distance_to(schlaefe))
	lauf.pruefe(absf(h.x - 13.3) < 0.2, "Er sitzt auf der Kiste: %.2f" % h.x)
	await _weg(z)


## L-GAST-02: Ohne besondere Tätigkeit steht jede Art anders da, an einem Platz mit Tätigkeit tun alle dasselbe
func test_haltung_je_art() -> void:
	var z := await _zone()
	var haltungen := {}
	for art: String in Gast.HALTUNGEN:
		var g := Gast.neu(art)
		g.position = Vector3(-10, 0, 8)
		z.add_child(g)
		g.nimm_platz(z.platz(-10, 8, -9, 0))
		haltungen[g.figur.grundhaltung] = true
		g.nimm_platz(z.platz(-10, 8, -9, 0, "haende_waermen"))
		lauf.pruefe(g.figur.grundhaltung == "haende_waermen", "%s wärmt sich an der Tonne die Hände" % art)
	lauf.pruefe(haltungen.size() == 3, "Drei Arten, drei Haltungen: %s" % [haltungen.keys()])
	var taetig := {}
	for p: Dictionary in z.plaetze:
		taetig[p.get("haltung", "")] = true
		lauf.pruefe(not p.has("haltung") or Bewegungen.gibt_es(p.haltung), "Bewegung %s" % p.get("haltung", ""))
	lauf.pruefe(taetig.size() >= 7, "Auf dem Platz ist etwas los: %s" % [taetig.keys()])
	await _weg(z)


## Drängelt jemand in der Schlange, schauen beide Türsteher hin
func test_draengeln() -> void:
	var z := await _zone(func(k: Node) -> bool: return k is Tuersteher)
	for g: Gast in z.schlange.gaeste():
		g.sache = null
	lauf.pruefe(z.leben.draengle(), "In der Schlange stehen zwei nah genug beieinander")
	lauf.pruefe(z.kante._hin_rest > 0.0 and z.strich._hin_rest > 0.0, "Beide recken den Hals")
	lauf.pruefe(z.schlange.provokationen == 0, "Das zählt nicht als Aufhetzen")
	var vorher: Vector3 = -z.kante.global_basis.z
	await _warte(1.0)
	lauf.pruefe(vorher.angle_to(-z.kante.global_basis.z) > 0.2, "Jannik dreht sich hin")
	var weg: float = Kaempfer.weit(z.strich.global_position, z.strich.posten)
	lauf.pruefe(weg > 0.5 and z.strich.global_position.x > 7.6, "Kai macht einen Schritt von der Tür weg: %.2f m" % weg)
	await _warte(5.0)
	lauf.pruefe(Kaempfer.weit(z.strich.global_position, z.strich.posten) < 0.5, "Danach steht er wieder an seinem Posten")
	lauf.pruefe(z.kante._hin_rest <= 0.0 and not z.kante.kampf_laeuft, "Danach ist wieder Ruhe")
	await _weg(z)


## Statisten sind keine Kämpfer: nichts trifft sie, nichts zählt sie mit
func test_statisten() -> void:
	var z := await _zone()
	var alle := z.find_children("*", "Node3D", true, false).filter(func(n: Node) -> bool: return n is Statist)
	lauf.pruefe(alle.size() == 9, "Banane, Uwe, Musiker, Eisbeutel, zwei Sitzende und drei Fahrer: %d" % alle.size())
	for s: Statist in alle:
		lauf.pruefe(not s.is_in_group("figuren") and not s.name_text.is_empty(), "%s gehört nicht zu den Figuren" % s.name_text)
		if not s.saetze.is_empty():
			lauf.pruefe(not Texte.alle(s.saetze).is_empty(), "Sätze %s" % s.saetze)
		s.benutze(Spiel.fistus)
	await _weg(z)


## Wer ans Beet pinkelt oder es anzündet, hat Bio-Bernd am Hals, auch wenn der weit weg steht
func test_tomaten() -> void:
	for tat: String in ["pinkeln", "feuer", "pinkeln weit weg"]:
		var z := await _zone()
		Ereignisse.schandtat.emit(tat.split(" ")[0], Vector3(27, 0, -11.8) if not tat.contains(" ") else Vector3(27, 0, 4), null)
		lauf.pruefe(z.malte.wuetend != tat.contains(" "), "%s: wütend %s" % [tat, z.malte.wuetend])
		lauf.pruefe(z.get_tree().get_nodes_in_group("brennbar").any(func(b: Brennbar) -> bool: return b.kennung == "beet"), "Das Beet kann brennen")
		await _weg(z)


## Kein Gast sieht aus wie einer der festen Leute, solange andere Gesichter frei sind
func test_gesichter_der_statisten() -> void:
	var z := await _zone()
	var fest := lauf.get_nodes_in_group("statisten").map(func(s: Statist) -> String: return s.modell)
	var eigene := {}
	for m: String in fest:
		eigene[m] = true
	lauf.pruefe(eigene.size() == fest.size(), "Alle festen Leute sind verschieden: %s" % [fest])
	var zahl := {}
	for g: Node in lauf.get_nodes_in_group("figuren"):
		if g is Gast and g.kennung.is_empty():
			zahl[g.modell] = zahl.get(g.modell, 0) + 1
	lauf.pruefe(zahl.values().max() <= 3, "Höchstens drei mit demselben Gesicht: %s" % [zahl])
	await _weg(z)
	var nah := []
	for saat in 6:
		z = await _zone(Callable(), saat + 20)
		var alle := lauf.get_nodes_in_group("figuren").filter(func(g: Node) -> bool: return g is Gast and g.kennung.is_empty()) + lauf.get_nodes_in_group("statisten")
		for i in alle.size():
			for j in i:
				var weit := Kaempfer.weit(alle[i].position, alle[j].position)
				if alle[i].modell == alle[j].modell and weit < 12.0:
					nah.append("%s %.1f m" % [alle[i].modell, weit])
		await _weg(z)
	lauf.pruefe(nah.is_empty(), "Keine zwei gleichen Gesichter näher als 12 m: %s" % [nah])


## Der Bus hupt beim zweiten Anquatschen, dann schaut auch die Schlange weg
func test_hupe() -> void:
	var z := await _zone()
	var tuer: Benutzbar = lauf.get_nodes_in_group("benutzbar").filter(func(b: Node3D) -> bool: return b is Benutzbar and b.global_position.distance_to(Vector3(-9.2, 0, 18.7)) < 0.2)[0]
	tuer.benutze(Spiel.fistus)
	var g: Gast = z.schlange.gaeste().filter(func(k: Gast) -> bool: return k != z.hawaii)[0]
	lauf.pruefe(g.abgelenkt <= 0.0, "Beim ersten Mal redet er nur")
	tuer.benutze(Spiel.fistus)
	lauf.pruefe(z.schlange.gaeste().all(func(k: Gast) -> bool: return k.abgelenkt > 0.0), "Die Hupe lenkt die ganze Schlange ab")
	await _weg(z)


## Jede Provokation ist zu sehen: Köpfe zur Mitte, beide Türsteher schauen hin
func test_unruhe_ist_sichtbar() -> void:
	var z := await _zone()
	z.lage = 1
	Spiel.fistus.global_position = Vector3(-3, 0.05, -5.0)
	z.schlange._seit = 100.0
	z.schlange.provoziere(z.schlange.gaeste()[0])
	await _warte(0.1)
	lauf.pruefe(z.schlange.provokationen == 1 and z.strich._hin_rest > 0.0 and z.kante._hin_rest > 0.0, "Beide schauen hin")
	lauf.pruefe(z.schlange.gaeste().any(func(k: Gast) -> bool: return k.abgelenkt > 0.0), "Köpfe drehen sich")
	await _weg(z)


## L-BLACK-01: Er liegt wirklich im umgekippten Klo und im Lastenrad, nicht daneben
func test_aufwachorte() -> void:
	var z := await _zone()
	var stelle := func(a: Aufwachort, knochen: String) -> Vector3:
		return a._puppe.skelett.global_transform * a._puppe.skelett.get_bone_global_pose(a._puppe.skelett.find_bone(knochen)).origin - Aufwachort.lage(a.ort)
	for ort: String in ["dixi", "lastenrad"]:
		var a := Aufwachort.neu(ort, z)
		z.add_child(a)
		a.stelle_auf()
		await _warte(1.2)
		var huefte: Vector3 = stelle.call(a, "Hips")
		var kopf: Vector3 = stelle.call(a, "Head")
		if ort == "dixi":
			var klo: Zerstoerbar = a._ding("dixi_1")
			var kasten := AABB()
			for m: MeshInstance3D in klo.modell().find_children("*", "MeshInstance3D", true, false):
				kasten = kasten.merge(m.global_transform * m.get_aabb()) if kasten.has_volume() else m.global_transform * m.get_aabb()
			kasten.position -= Aufwachort.lage(ort)
			lauf.pruefe(kasten.has_point(huefte), "Die Hüfte steckt im Klo: %s in %s" % [huefte, kasten])
			lauf.pruefe(kopf.x > 0.9 and kopf.y < 0.6 and kopf.y > 0.0, "Der Kopf hängt draußen: %s" % kopf)
		else:
			lauf.pruefe(absf(huefte.x) < 0.33 and huefte.z < 0.0 and huefte.z > -0.94, "Die Hüfte liegt in der Kiste: %s" % huefte)
			lauf.pruefe(kopf.y > 0.7 and kopf.z < huefte.z, "Der Kopf schaut vorn heraus: %s" % kopf)
		a.raeume_auf()
		a.queue_free()
	await _weg(z)


## L-ASO-11: Beleidigen geht bei jeder Figur auf dem Platz, auch bei denen, die nie kämpfen. Jede antwortet, jede zählt.
func test_beleidigen_bei_jedem() -> void:
	var z := await _zone()
	var f := Spiel.fistus
	var gesagt := []
	var getroffen := []
	var hoere := func(wer: Node, _t: String, _d: float) -> void: gesagt.append(wer)
	var zaehle := func(art: String, _ort: Vector3, wen: Node) -> void:
		if art == "beleidigen":
			getroffen.append(wen)
	Ereignisse.sprechblase.connect(hoere)
	Ereignisse.schandtat.connect(zaehle)
	var feste := lauf.get_nodes_in_group("beschimpfbar")
	lauf.pruefe(feste.size() >= 9 and feste.any(func(n: Node) -> bool: return n is Winge) and feste.any(func(n: Node) -> bool: return n is Schlaefer), "%d feste Figuren hören zu" % feste.size())
	for s: Node3D in feste:
		s.process_mode = Node.PROCESS_MODE_DISABLED
		gesagt.clear()
		getroffen.clear()
		f.brich_ab()
		f.unfug._beleidigen_pause = 0.0
		f.global_position = s.global_position + Vector3(0, 0, 1.2)
		f.velocity = Vector3.ZERO
		f.schaue_an(s.global_position + Vector3.UP)
		f.unfug.beleidige()
		f.gehalten = true
		await _warte(1.5, func() -> bool: return not getroffen.is_empty())
		f.gehalten = false
		lauf.pruefe(getroffen == [s] and s in gesagt, "%s: zählt %s, antwortet %s" % [s.modell if s is Statist else "Winge", getroffen, s in gesagt])
	Ereignisse.sprechblase.disconnect(hoere)
	Ereignisse.schandtat.disconnect(zaehle)
	# L-HUMOR-01: Welche Sätze möglich sind, hängt nur vom Aussehen ab, nie von der Stimme
	var g: Gast = lauf.get_nodes_in_group("figuren").filter(func(k: Node) -> bool: return k is Gast and k.kennung.is_empty())[0]
	var moeglich := []
	for stimme: String in ["frau", "mann_tief"]:
		g.stimme = stimme
		var haeufig := {}
		for i in 3000:
			var satz := f.anquatschen.beleidigung(g)
			haeufig[satz] = haeufig.get(satz, 0) + 1
		moeglich.append(haeufig)
	lauf.pruefe(moeglich[0].size() == moeglich[1].size() and moeglich[0].keys().all(func(t: String) -> bool: return absi(moeglich[0][t] - moeglich[1].get(t, 0)) < 7.0 * sqrt(moeglich[0][t] + 4.0)), "Dieselben %d Sätze mit denselben Chancen, egal welche Stimme" % moeglich[0].size())
	await _weg(z)
