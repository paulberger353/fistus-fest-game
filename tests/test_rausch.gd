extends RefCounted
## Substanzen, Kotzen, Überschäumen, Filmriss und Mischungen (Pflichtenheft, Kapitel 9)

var lauf: SceneTree


## L-SUBST-02: Jede Substanz hat ihre Vorteile, Nachteile und Dauer
func test_wirkungen() -> void:
	var a := await Arena.neu(lauf)
	var k := Spiel.koerper
	for p: Array in [["bier", 60.0], ["schnaps", 35.0], ["cannabis", 40.0], ["kokain", 15.0], ["pilze", 60.0], ["pille", 20.0]]:
		k.wirkungen.clear()
		k.wirke(p[0])
		lauf.pruefe(k.hat(p[0]) and is_equal_approx(k.wirkungen[p[0]], p[1]), "%s wirkt %d s, ist %s" % [p[0], p[1], k.wirkungen[p[0]]])
	k.wirkungen.clear()
	k.wirke("kokain")
	k.wirkungen.kokain = 0.02
	await Arena.warte(lauf, 0.1)
	lauf.pruefe(k.nachhall > 59.0, "Nach dem Kokain kommen Erscheinungen 60 s doppelt so oft")
	lauf.pruefe(k.hat("absturz"), "Nach dem Kokain kommt der Absturz")
	# Bei bunten Pillen kommt reihum jede vor, nie zweimal dieselbe hintereinander
	var gesehen := {}
	for i in 200:
		var vorher := k.pille
		k.wirke("pille")
		gesehen[k.pille] = true
		lauf.pruefe(k.pille != vorher, "Nie zweimal hintereinander dieselbe Pille")
	lauf.pruefe(gesehen.size() == 5, "Alle fünf Pillen kommen vor")
	await Arena.weg(a, lauf)


## L-SUBST-02: Jede Substanz hat ihr eigenes Bild und ihren eigenen Klang, in einer Sekunde übergeblendet
func test_bild_und_ton() -> void:
	var a := await Arena.neu(lauf)
	var k := Spiel.koerper
	for s: String in Rauschbild.SUBSTANZEN:
		k.wirkungen.clear()
		k.wirke(s)
		await Arena.warte(lauf, 0.4)
		var halb: float = Rauschbild.staerke.get(s, 0.0)
		lauf.pruefe(halb > 0.2 and halb < 0.7, "%s blendet über, nach 0,4 s %.2f" % [s, halb])
		await Arena.warte(lauf, 0.9)
		for t: String in Rauschbild.SUBSTANZEN:
			lauf.pruefe(is_equal_approx(Rauschbild.staerke[t], 1.0 if t == s else 0.0), "Bei %s steht der Regler %s auf %.2f" % [s, t, Rauschbild.staerke[t]])
		var b := AudioServer.get_bus_index("Rausch")
		var tief: float = AudioServer.get_bus_effect(b, 0).cutoff_hz
		match s:
			"schnaps": lauf.pruefe(absf(tief - 2500.0) < 5.0, "Schnaps klingt dumpf, %d Hz" % tief)
			"cannabis": lauf.pruefe(absf(tief - 1800.0) < 5.0 and AudioServer.is_bus_effect_enabled(b, 1), "Cannabis klingt dumpf mit Hall, %d Hz" % tief)
			"kokain": lauf.pruefe(AudioServer.is_bus_effect_enabled(b, 2), "Kokain klingt schärfer")
			"pille": lauf.pruefe(AudioServer.is_bus_effect_enabled(b, 3), "Pillen haben mehr Bass")
	for n: String in ["Musik", "Umgebung"]:
		lauf.pruefe(AudioServer.get_bus_send(AudioServer.get_bus_index(n)) == &"Rausch", n + " läuft durch den Rausch")
	await Arena.weg(a, lauf)
	lauf.pruefe(not AudioServer.is_bus_effect_enabled(AudioServer.get_bus_index("Rausch"), 0), "Nach der Zone ist der Ton wieder klar")


## L-SUBST-02: Die fünf Pillen tun, was sie sollen
func test_pillen() -> void:
	var a := await Arena.neu(lauf)
	var k := Spiel.koerper
	var f := Spiel.fistus
	k.wirke("pille")
	k.pille = "mond"
	lauf.pruefe(is_equal_approx(Spiel.flugschwere(), 0.17), "Mondpille: 0,17-fache Schwerkraft")
	k.pille = "vertauscht"
	Input.action_press("vor")
	await Arena.warte(lauf, 0.5)
	Input.action_release("vor")
	lauf.pruefe(f.global_position.z > 0.3, "Vertauscht: vor heißt zurück, z = %.2f" % f.global_position.z)
	k.pille = "faeuste"
	f.global_position = Vector3.ZERO
	await Arena.warte(lauf, 0.4)
	var p := a.puppe(f.global_position + f.vorn() * 2.3, 100.0)
	await Arena.warte(lauf, 0.1)
	f.angriffe.schlage("leicht")
	await Arena.warte(lauf, 0.6)
	lauf.pruefe(p.leben < 100.0, "Riesige Fäuste treffen auf 2,3 m, Leben %d" % p.leben)
	p.free()
	k.pille = "koepfe"
	var g := Gast.neu()
	g.position = Vector3(4, 0, 0)
	a.add_child(g)
	await Arena.warte(lauf, 0.6)
	var kopf := g.figur.skelett.get_bone_pose_scale(g.figur.skelett.find_bone("Head"))
	lauf.pruefe(kopf.x > 2.9, "Riesenköpfe sind dreimal so groß, sind %.1f" % kopf.x)
	k.wirkungen.clear()
	await Arena.warte(lauf, 0.6)
	lauf.pruefe(is_equal_approx(g.figur.skelett.get_bone_pose_scale(g.figur.skelett.find_bone("Head")).x, 1.0), "Danach sind die Köpfe wieder normal")
	k.wirke("pille")
	k.pille = "superkraft"
	var q := a.puppe(f.global_position + f.vorn() * 1.1, 500.0)
	await Arena.warte(lauf, 0.1)
	f.angriffe.schlage("leicht")
	await Arena.warte(lauf, 2.0)
	lauf.pruefe(q.global_position.distance_to(f.global_position) > 4.5, "Superkraft: Getroffene fliegen, %.1f m" % q.global_position.distance_to(f.global_position))
	await Arena.weg(a, lauf)


## L-SUBST-07: Unter 70 % kotzt er nie, darüber mit den Chancen aus Kapitel 9. L-ASO-03: Reste machen es wahrscheinlicher
func test_kotzchance() -> void:
	var a := await Arena.neu(lauf)
	var k := Spiel.koerper
	var gezaehlt := [0]
	k.kotzt.connect(func() -> void: gezaehlt[0] += 1)
	Spiel.fistus.rausch.process_mode = Node.PROCESS_MODE_DISABLED
	for p: Array in [[69.0, 0.0], [75.0, 0.15], [90.0, 0.30]]:
		gezaehlt[0] = 0
		for i in 10000:
			k.pegel = p[0]
			k.kotzruhe = 0.0
			k._kotztakt = 30.0
			k._kotzschritt(0.0)
		lauf.pruefe(absf(gezaehlt[0] / 10000.0 - p[1]) < 0.02 and (p[1] > 0.0 or gezaehlt[0] == 0), "Pegel %d: %.1f von 100 Würfen, soll %d" % [p[0], gezaehlt[0] / 100.0, p[1] * 100.0])
	k.pegel = 50.0
	k.konsumiere("reste")
	lauf.pruefe(absf(k.pegel + k._kommt - 58.0) < 0.1, "Reste bringen 8 %%, Pegel %.1f" % (k.pegel + k._kommt))
	k.pegel = 75.0
	lauf.pruefe(is_equal_approx(k.kotzchance(), 0.35), "Ein Rest: 20 Punkte mehr, ist %.2f" % k.kotzchance())
	k.konsumiere("reste")
	k.pegel = 75.0
	lauf.pruefe(is_equal_approx(k.kotzchance(), 0.55), "Zwei Reste: 40 Punkte mehr, ist %.2f" % k.kotzchance())
	k._uhr += 61.0
	lauf.pruefe(is_equal_approx(k.kotzchance(), 0.15), "Nach 60 s zählen Reste nicht mehr")
	await Arena.weg(a, lauf)


## L-SUBST-08: 3,5 s von außen, ohne Schaden, Pegel −15, Umstehende weichen zurück und rutschen aus
func test_kotzen() -> void:
	var a := await Arena.neu(lauf)
	var k := Spiel.koerper
	var f := Spiel.fistus
	k.pegel = 80.0
	k.leben = 70.0
	var g := a.gegner(f.global_position + f.vorn() * 1.5, 100.0)
	g.werde_wuetend()
	await Arena.warte(lauf, 0.1)
	var arten := []
	var merke := func(art: String, _o: Vector3, _w: Node) -> void: arten.append(art)
	Ereignisse.schandtat.connect(merke)
	k.kotzt.emit()
	await Arena.warte(lauf, 0.1)
	lauf.pruefe(f.rausch.kotzt(), "Die Kotz-Szene läuft")
	lauf.pruefe(lauf.root.get_camera_3d() != f.kamera, "Die Kamera steht außen")
	lauf.pruefe(f.figur.skelett.get_bone_pose_scale(f.figur.skelett.find_bone("Head")).x > 0.9, "Von außen hat er einen Kopf")
	lauf.pruefe(not f.angreifbar() and f.ist_unverwundbar(), "Beim Kotzen kann ihm keiner etwas")
	var t := 0.1
	var vorher := k.pegel
	var weg := 0.0
	var lang := 0
	var boden := false
	while f.rausch.kotzt() and t < 6.0:
		if is_instance_valid(f.rausch._schwall):
			lang = maxi(lang, f.rausch._schwall.laenge())
			boden = boden or f.rausch._schwall.liegt_flach
		weg = maxf(weg, vorher - k.pegel)
		vorher = k.pegel
		await Arena.warte(lauf, 0.05)
		t += 0.05
	lauf.pruefe(absf(t - 3.5) < 0.2, "Es dauert 3,5 s, war %.2f" % t)
	lauf.pruefe(lang > 8 and boden, "Der Schwall reicht vom Mund bis zum Boden: %d Stücke" % lang)
	lauf.pruefe(not is_instance_valid(f.rausch._schwall) or f.rausch._schwall.is_queued_for_deletion(), "Danach ist er weg")
	lauf.pruefe(absf(weg - 15.0) < 0.2, "Pegel −15, ist −%.1f" % weg)
	lauf.pruefe(k.leben >= 70.0, "Kein Schaden")
	lauf.pruefe(k.kotzruhe > 85.0, "Danach ist 90 s Ruhe")
	lauf.pruefe("kotzen" in arten, "Kotzen ist eine Schandtat")
	lauf.pruefe(lauf.root.get_camera_3d() == f.kamera, "Danach wieder Ich-Sicht")
	lauf.pruefe(g.abstand(f) > 2.2, "Der Gegner ist zurückgewichen, %.1f m" % g.abstand(f))
	var pfuetzen := a.find_children("*", "Pfuetze", true, false)
	lauf.pruefe(pfuetzen.size() == 1 and is_equal_approx(pfuetzen[0].radius, 1.0), "Eine Pfütze mit 1 m Radius")
	var gerutscht := false
	for i in 600:
		if i % 60 == 0 and not gerutscht and is_instance_valid(g):
			g.global_position = f.global_position + f.vorn() * 3.2
			k.leben = 100.0
		await lauf.physics_frame
		if is_instance_valid(g) and (g.betaeubt_zeit > 0.0 or g.taumel_zeit > 0.0 or g.liegt or g.fliegt):
			gerutscht = true
	lauf.pruefe(gerutscht, "Der Gegner rutscht darauf aus")
	Ereignisse.schandtat.disconnect(merke)
	await Arena.weg(a, lauf)


## L-SUBST-04: 12,5 Sekunden über 100 %, nur der Finger im Hals rettet. Wie, steht groß im Bild.
func test_ueberschaeumen() -> void:
	var a := await Arena.neu(lauf)
	var k := Spiel.koerper
	k.pegel = 108.0
	await Arena.warte(lauf, 0.2)
	lauf.pruefe(k.schaeumt, "Über 100 % schäumt er über")
	lauf.pruefe(is_equal_approx(Werte.zahl("fistus", "filmriss.schaum"), 12.5), "Zweieinhalbmal so lang wie früher")
	await Arena.warte(lauf, 6.0)
	lauf.pruefe(k.schaeumt and Spiel.szene == null and absf(Schaum.rest() - 0.5) < 0.05, "Nach sechs Sekunden ist noch die Hälfte übrig: %.2f" % Schaum.rest())
	var s := Schaum.new()
	lauf.root.add_child(s)
	await lauf.process_frame
	await lauf.process_frame
	lauf.pruefe(s.visible and Texte.tastenname_fuer("hals") in s._taste.lesbar() and s._taste.hat_kappen() and "kotzen" in s._taste.lesbar(), "Die Taste steht groß da: %s" % s._taste.lesbar())
	s.free()
	k.pegel = 80.0
	await Arena.warte(lauf, 0.5)
	lauf.pruefe(k.schaeumt, "Absinken allein rettet ihn nicht")
	k.pegel = 125.0
	await Arena.tippe(lauf, "hals")
	await Arena.warte(lauf, 1.4)
	lauf.pruefe(Spiel.fistus.rausch.kotzt(), "Finger in den Hals: Nach 1,2 s kotzt er")
	await Arena.warte(lauf, 3.8)
	lauf.pruefe(not k.schaeumt and k.pegel <= 90.0 and Spiel.szene == null, "Gerettet, Pegel %.1f" % k.pegel)
	# Auch ohne Not
	k.pegel = 50.0
	await Arena.tippe(lauf, "hals")
	await Arena.warte(lauf, 5.2)
	lauf.pruefe(k.pegel < 26.0 and k.pegel > 21.0, "Ohne Not: Pegel −25, ist %.1f" % k.pegel)
	# Solange er gehalten wird, steht die Uhr
	k.pegel = 110.0
	await Arena.warte(lauf, 0.2)
	Spiel.fistus.gehalten = true
	await Arena.warte(lauf, 6.0)
	lauf.pruefe(k.schaeumt and Spiel.szene == null, "Im Griff steht die Uhr")
	await Arena.weg(a, lauf)


## L-SUBST-06: Vier Mischungen, je einmal je Auslösung, 60 s Pause, Wirkungen gelten zugleich
func test_mischungen() -> void:
	var a := await Arena.neu(lauf)
	var k := Spiel.koerper
	var f := Spiel.fistus
	var namen := []
	var merke := func(m: String) -> void: namen.append(m)
	k.mischt.connect(merke)
	var schilder := []
	var schild := func(_g: String, t: String, _u: String, _d: float) -> void: schilder.append(t)
	Ereignisse.mittelfeld.connect(schild)
	for p: Array in [["schnaps", "kokain", "rakete"], ["bier", "schnaps", "ruelpsbombe"], ["cannabis", "pilze", "stammtisch"], ["kokain", "cannabis", "wackelkontakt"]]:
		k.wirkungen.clear()
		k._mischpause.clear()
		namen.clear()
		k.wirke(p[0])
		k._mische([p[0]])
		lauf.pruefe(namen.is_empty(), "%s allein mischt nichts" % p[0])
		k.wirke(p[1])
		k._mische([p[1]])
		lauf.pruefe(namen == [p[2]], "%s und %s: %s" % [p[0], p[1], namen])
		lauf.pruefe(k.hat(p[0]) and k.hat(p[1]), "Beide Wirkungen gelten zugleich")
		k._mische([p[0], p[1]])
		lauf.pruefe(namen.size() == 1, "In der Pause löst sie nicht noch einmal aus")
		k._mischpause[p[2]] = 0.0
		k._mische([p[0]])
		lauf.pruefe(namen.size() == 2, "Nach 60 s löst neuer Konsum sie wieder aus")
		f.rausch._wartend.resize(1)
		await Arena.warte(lauf, 0.1)
		lauf.pruefe(f.rausch.mischung == p[2] and Texte.text("mischung." + p[2]) in schilder, "Der Name steht im Bild: %s" % [schilder])
		f.rausch.mischrest = 0.01
		await Arena.warte(lauf, 0.1)
	k.mischt.disconnect(merke)
	Ereignisse.mittelfeld.disconnect(schild)
	k.wirkungen.clear()
	await Arena.warte(lauf, 0.2)
	# Raketentreibstoff: 8 m Flug, Rückstoß 1,5 m
	f.global_position = Vector3.ZERO
	var q := a.puppe(f.vorn() * 1.1, 500.0)
	f.rausch._wartend.append("rakete")
	await Arena.warte(lauf, 0.1)
	f.angriffe.schlage("leicht")
	await Arena.warte(lauf, 2.0)
	lauf.pruefe(q.global_position.length() > 6.0, "Rakete: Er fliegt %.1f m" % q.global_position.length())
	var zurueck := f.global_position.dot(-f.vorn())
	lauf.pruefe(zurueck > 1.0 and zurueck < 2.0, "Rakete: Fistus rutscht %.2f m zurück" % zurueck)
	q.free()
	f.rausch.mischrest = 0.01
	await Arena.warte(lauf, 0.1)
	# Rülpsbombe: alle in 7 m, keine neuen Gegner
	var gast := Gast.neu()
	gast.position = f.global_position + Vector3(3, 0, 0)
	gast.leben = 30.0
	a.add_child(gast)
	var weit := a.puppe(f.global_position + Vector3(9, 0, 0))
	await Arena.warte(lauf, 0.1)
	f.rausch._wartend.append("ruelpsbombe")
	await Arena.warte(lauf, 1.5)
	lauf.pruefe(is_equal_approx(gast.leben, 25.0) and gast.betaeubt_zeit > 2.0, "Rülpsbombe: 5 Schaden und umgekippt, Leben %.0f" % gast.leben)
	lauf.pruefe(weit.leben == 30.0, "Rülpsbombe: Auf 9 m trifft sie nicht")
	await Arena.warte(lauf, 4.0)
	lauf.pruefe(not gast.wuetend and not gast.liegt, "Rülpsbombe: Niemand wird zum Gegner")
	# Stammtischphilosoph: Gegner hören zu, bis man sie schlägt
	var g := a.gegner(f.global_position + Vector3(0, 0, -4), 200.0)
	g.werde_wuetend()
	f.rausch._wartend.append("stammtisch")
	await Arena.warte(lauf, 0.5)
	lauf.pruefe(g.betaeubt_zeit > 6.0, "Stammtisch: Der Gegner hört zu")
	var t := Treffer.neu(f, "leicht", 8.0)
	t.richtung = Vector3.FORWARD
	g.nimm_treffer(t.ziele(g))
	Ereignisse.treffer.emit(t, g)
	await Arena.warte(lauf, 0.6)
	lauf.pruefe(g.betaeubt_zeit <= 0.0, "Stammtisch: Ein Schlag weckt ihn")
	g.free()
	f.rausch.mischrest = 0.01
	await Arena.warte(lauf, 0.1)
	# Wackelkontakt: Die Zeit springt
	f.rausch._wartend.append("wackelkontakt")
	var zeiten := {}
	for i in 400:
		await lauf.process_frame
		zeiten[snappedf(Spiel.zeitlauf, 0.1)] = true
	lauf.pruefe(zeiten.has(0.4) and zeiten.has(1.6), "Wackelkontakt: Die Zeit springt zwischen langsam und schnell, %s" % [zeiten.keys()])
	f.rausch.mischrest = 0.0
	await Arena.warte(lauf, 0.1)
	lauf.pruefe(Spiel.zeitlauf == 1.0, "Danach läuft die Zeit normal")
	await Arena.weg(a, lauf)


## L-SUBST-09: An keinem Ort liegt eine Droge, die es in der Zone nicht gibt
func test_fundorte() -> void:
	var erlaubt := {1: ["cannabis"], 2: ["cannabis", "kokain", "pille", "pilze"], 3: ["cannabis", "kokain", "pille", "pilze"], 4: ["cannabis", "kokain", "pille", "pilze"]}
	for nummer in 4:
		var z := await Zonenlauf.neu(lauf, nummer + 1)
		var gefunden := {}
		for v: Vorrat in z.find_children("*", "Vorrat", true, false):
			for n: Node in v.get_children():
				if n is Vorrat.Stueck and n.sache:
					var was: String = n.sache.substanz()
					gefunden[was] = true
					if Werte.wort("substanzen", was + ".art") == "droge":
						var w := Werte.wort("substanzen", was + ".wirkung")
						lauf.pruefe(w in erlaubt[nummer + 1], "Zone %d: %s liegt in %s" % [nummer + 1, was, v.wo])
		lauf.pruefe(not gefunden.is_empty(), "Zone %d hat Nachschub: %s" % [nummer + 1, gefunden.keys()])
		await Zonenlauf.weg(z, lauf)


## Kapitel 23: Die Bewegungen aus Meilenstein 4 sind da und so lang wie im Plan
func test_bewegungen() -> void:
	for p: Array in [["essen", 2.0], ["einwerfen", 0.7], ["schniefen", 1.2], ["bong", 2.5], ["finger_im_hals", 1.2], ["kotzen", 3.5], ["zittern", 1.0], ["krampf", 0.8], ["winken", 1.2]]:
		lauf.pruefe(Bewegungen.gibt_es(p[0]) and absf(Bewegungen.laenge(p[0]) - p[1]) < 0.05, "%s dauert %.1f s, war %.2f" % [p[0], p[1], Bewegungen.laenge(p[0])])


## L-SUBST-02: Husten eine halbe Sekunde nach dem Schnaps, Kichern unter Cannabis alle 8 bis 15 s, im Entzug zittern die Arme
func test_laute() -> void:
	var a := await Arena.neu(lauf)
	var r := Spiel.fistus.rausch
	Ereignisse.konsum.emit("schnaps")
	await Arena.warte(lauf, 0.4)
	lauf.pruefe(r._husten > 0.0, "Nach 0,4 s hustet er noch nicht")
	await Arena.warte(lauf, 0.2)
	lauf.pruefe(r._husten < 0.0, "Nach 0,5 s hat er gehustet")
	Spiel.koerper.wirke("cannabis")
	await Arena.warte(lauf, 0.1)
	lauf.pruefe(r._laut >= 7.8 and r._laut <= 15.0, "Bis zum Kichern: %.1f s" % r._laut)
	Spiel.koerper.neustart()
	Spiel.koerper.pegel = 0.0
	await Arena.warte(lauf, 0.3)
	lauf.pruefe(Spiel.koerper.entzug == 1 and Spiel.fistus.figur.get_meta("oben_clip") == "zittern", "Im Entzug zittern die Arme")
	Spiel.koerper.konsumiere("bier")
	await Arena.warte(lauf, 0.3)
	lauf.pruefe(Spiel.fistus.figur.get_meta("oben_clip") == "faeuste_hoch", "Danach wieder nicht")
	await Arena.weg(a, lauf)
