extends RefCounted
## Fahrt mit Maria auf dem Vorplatz: ein Extra, beliebig oft, je Fahrt +10 Pegel (Pflichtenheft, Kapitel 16)

var lauf: SceneTree
var _taten: Array = []


func _hoere(art: String, _ort: Vector3, _opfer: Node) -> void:
	_taten.append(art)


func _neu() -> Zone:
	_taten.clear()
	var z := await Zonenlauf.neu(lauf, 1)
	Spiel.fistus.gehalten = false
	Spiel.fistus.global_position = z.maria_auto.tuer.global_position + z.maria_auto.global_basis.x * 0.9
	Spiel.fistus.global_position.y = 0.02
	await Arena.warte(lauf, 0.1)
	return z


## Alles, was die Fahrt nicht anfassen darf
func _werte() -> Dictionary:
	var k := Spiel.koerper
	return {"pegel": k.pegel, "leben": k.leben, "wut": k.wut, "wahnsinn": k.stufe(), "drang": k.drang, "wirkungen": str(k.wirkungen),
		"punkte": Spiel.stand.punkte, "kleidung": str(Spiel.stand.kleidung), "dauerhaft": str(Spiel.stand.dauerhaft), "merker": str(Spiel.stand.merker), "hand": Spiel.hand}


func test_fahrt() -> void:
	var z := await _neu()
	var a: MariaAuto = z.maria_auto
	var f := Spiel.fistus
	lauf.pruefe(a.tuer.hinweis(f) == Texte.text("wort.einsteigen"), "Am Wagen steht Einsteigen")
	lauf.pruefe((a.get_node("Schild") as Label3D).text == "Maria", "Ihr Name steht über dem Wagen")
	Ereignisse.schandtat.connect(_hoere)
	Ton.musik("techno")
	var vorher := _werte()
	a.tuer.benutze(f)
	lauf.pruefe(Spiel.szene is Mariafahrt, "Die Fahrt beginnt")
	lauf.pruefe(a.tuer.hinweis(f).is_empty(), "Während der Fahrt kein Einsteigen")
	var s: Mariafahrt = Spiel.szene
	lauf.pruefe(s._schwarz.color.a == 1.0, "Zuerst ist alles schwarz")
	var gesehen := {}
	var radio := ""
	while is_instance_valid(s) and not s.beendet and s.zeit < 60.0:
		await lauf.process_frame
		if is_instance_valid(s) and not s.beendet and s._halter.visible:
			gesehen[s._buehne.einstellung] = true
			if s._buehne.einstellung == "feier":
				radio = Ton.musikstueck
	lauf.pruefe(gesehen.size() == Fahrtbuehne.EINSTELLUNGEN.size(), "Alle %d Einstellungen kamen vor" % gesehen.size())
	lauf.pruefe(radio == "ingo", "Aus dem Radio kommt Musik")
	lauf.pruefe(Ton.musikstueck == "techno", "Danach läuft wieder die Musik von vorher")
	lauf.pruefe(Spiel.szene == null and not lauf.paused, "Danach läuft das Spiel weiter")
	lauf.pruefe(not f.get_viewport().disable_3d, "Der Vorplatz ist wieder zu sehen")
	lauf.pruefe(f.global_position.distance_to(Aufwachort.lage("muelleimer_vorplatz")) < 3.0, "Er wacht am Mülleimer auf, %.1f m daneben" % f.global_position.distance_to(Aufwachort.lage("muelleimer_vorplatz")))
	lauf.pruefe(f.kamera.current and f.sicht.visible, "Er sieht wieder mit seinen Augen")
	lauf.pruefe(Spiel.maus_soll() == Input.MOUSE_MODE_CAPTURED, "Die Maus ist gefangen")
	var jetzt := _werte()
	lauf.pruefe(is_equal_approx(jetzt.pegel, vorher.pegel + 10.0), "Die Fahrt gibt 10 Pegel: %.1f statt %.1f" % [jetzt.pegel, vorher.pegel])
	vorher.erase("pegel")
	for n: String in vorher:
		lauf.pruefe(vorher[n] == jetzt[n], "%s bleibt gleich" % n)
	lauf.pruefe(_taten.is_empty(), "Keine Schandtat")
	lauf.pruefe(f.ist_frei(), "Er kann sich bewegen")
	# So oft er will
	f.global_position = a.tuer.global_position + a.global_basis.x * 0.9
	await Arena.warte(lauf, 0.2)
	lauf.pruefe(a.tuer.hinweis(f) == Texte.text("wort.einsteigen"), "Ein zweites Mal geht auch")
	var davor := Spiel.koerper.pegel
	a.tuer.benutze(f)
	lauf.pruefe(Spiel.szene is Mariafahrt, "Die zweite Fahrt beginnt")
	Spiel.szene.ende()
	await lauf.process_frame
	lauf.pruefe(Spiel.szene == null and absf(Spiel.koerper.pegel - davor - 10.0) < 0.1, "Und gibt wieder 10 Pegel: %.1f nach %.1f" % [Spiel.koerper.pegel, davor])
	Ereignisse.schandtat.disconnect(_hoere)
	await Zonenlauf.weg(z, lauf)
	# Niederlage und Neustart bauen die Zone neu
	z = await _neu()
	lauf.pruefe(not z.maria_auto.tuer.hinweis(Spiel.fistus).is_empty(), "Nach dem Neustart der Zone geht es wieder")
	await Zonenlauf.weg(z, lauf)


func test_ueberspringen() -> void:
	var z := await _neu()
	Spiel.merke_gesehen("maria")
	z.maria_auto.tuer.benutze(Spiel.fistus)
	var s: Mariafahrt = Spiel.szene
	lauf.pruefe(s.darf_ueberspringen(), "Wer sie kennt, darf überspringen")
	while s.zeit < 9.0:
		await lauf.process_frame
	Input.action_press("ausweichen")
	var n := 0
	while Spiel.szene and n < 120:
		await lauf.process_frame
		n += 1
	Input.action_release("ausweichen")
	lauf.pruefe(Spiel.szene == null and n < 60, "0,6 s Halten genügt")
	lauf.pruefe(Spiel.fistus.global_position.distance_to(Aufwachort.lage("muelleimer_vorplatz")) < 3.0, "Auch dann steht er am Mülleimer")
	lauf.pruefe(not Spiel.fistus.get_viewport().disable_3d and Spiel.fistus.kamera.current and not lauf.paused, "Bild, Kamera und Spiel sind zurück")
	lauf.pruefe(Spiel.maus_soll() == Input.MOUSE_MODE_CAPTURED, "Die Maus ist gefangen")
	await Zonenlauf.weg(z, lauf)


## Wer mitten in der Zeitlupe überspringt, hört die Musik danach im richtigen Tempo
func test_tempo_der_musik() -> void:
	var z := await _neu()
	z.maria_auto.tuer.benutze(Spiel.fistus)
	var s: Mariafahrt = Spiel.szene
	while s.zeit < Werte.zahl("szenen", "maria.ab_joint") + 1.7:
		await lauf.process_frame
	lauf.pruefe(_tempi().has(snappedf(Werte.zahl("szenen", "maria.zeitlupe"), 0.01)), "Mit dem Joint wird das Radio langsamer")
	s.ende()
	await lauf.process_frame
	lauf.pruefe(_tempi() == [1.0], "Danach läuft die Musik normal")
	await Zonenlauf.weg(z, lauf)


## Alle Tempi der beiden Musikspieler, jedes einmal
func _tempi() -> Array:
	var alle := []
	for p: AudioStreamPlayer in Ton._spieler:
		var t := snappedf(p.pitch_scale, 0.01)
		if not alle.has(t):
			alle.append(t)
	return alle


func test_gesperrt() -> void:
	var z := await _neu()
	var t: Benutzbar = z.maria_auto.tuer
	var f := Spiel.fistus
	for l: int in [z.Lage.HINTERHOF, z.Lage.PRUEFUNG, z.Lage.KAMPF]:
		var alt: int = z.lage
		z.lage = l
		lauf.pruefe(t.hinweis(f).is_empty(), "Gesperrt in Lage %s" % z.Lage.keys()[l])
		z.lage = alt
	f.in_pruefung = true
	lauf.pruefe(t.hinweis(f).is_empty(), "Gesperrt in der Prüfung")
	f.in_pruefung = false
	f.gehalten = true
	lauf.pruefe(t.hinweis(f).is_empty(), "Gesperrt, wenn er festgehalten wird")
	f.gehalten = false
	var g: Gast = null
	for k: Node in lauf.get_nodes_in_group("figuren"):
		if k is Gast and k.kennung.is_empty() and not k.has_meta("schlange"):
			g = k
	g.global_position = f.global_position + Vector3(-2.0, 0, 0)
	g.werde_wuetend()
	await Arena.warte(lauf, 0.3)
	lauf.pruefe(z._verfolgt() and t.hinweis(f).is_empty(), "Gesperrt, wenn jemand hinter ihm her ist")
	await Zonenlauf.weg(z, lauf)


## Brennt es am Mülleimer, wacht er am anderen auf
func test_brand() -> void:
	var z := await _neu()
	var feuer := Node3D.new()
	z.add_child(feuer)
	feuer.add_to_group("feuer")
	feuer.global_position = Aufwachort.lage("muelleimer_vorplatz")
	z.maria_auto.tuer.benutze(Spiel.fistus)
	Spiel.szene.ende()
	lauf.pruefe(Spiel.fistus.global_position.distance_to(Aufwachort.lage("muelleimer_imbiss")) < 3.0, "Er wacht am Imbiss auf")
	await Zonenlauf.weg(z, lauf)


## Nah bleibt der Wagen, wie er gebaut ist. Weiter weg stehen eigene grobe Netze da, ohne Lücke und ohne Überlappung.
func test_wagen_in_der_ferne() -> void:
	var auto := MariaAuto.new()
	auto._baue_wagen()
	var ecken := {}
	var von := {}
	var bis := {}
	for name_: String in ["Wagen", "Innen", "Fern", "Weit"]:
		var m: MeshInstance3D = auto.get_node(name_)
		von[name_] = m.visibility_range_begin
		bis[name_] = m.visibility_range_end
		ecken[name_] = 0
		for i in m.mesh.get_surface_count():
			ecken[name_] += m.mesh.surface_get_array_index_len(i) / 3
	var wagen: Mesh = auto.get_node("Wagen").mesh
	var stufen := 0
	for i in wagen.get_surface_count():
		stufen += RenderingServer.mesh_get_surface(wagen.get_rid(), i).get("lods", []).size()
	lauf.pruefe(stufen == 0, "Nah vereinfacht sich außen nichts, sonst fehlen Räder")
	lauf.pruefe(bis["Wagen"] >= 10.0 and bis["Wagen"] == bis["Innen"] and bis["Wagen"] == von["Fern"] and bis["Fern"] == von["Weit"] and bis["Weit"] == 0.0, "Es ist immer genau einer zu sehen: ab %s bis %s" % [von, bis])
	lauf.pruefe(ecken["Fern"] < ecken["Wagen"] * 0.35 and ecken["Weit"] < ecken["Fern"] * 0.4, "Jede Stufe spart: %s" % ecken)
	var nah: AABB = wagen.get_aabb()
	for name_: String in ["Fern", "Weit"]:
		var k: AABB = auto.get_node(name_).mesh.get_aabb()
		lauf.pruefe((k.position - nah.position).length() < 0.15 and (k.end - nah.end).length() < 0.15, "%s ist so groß wie der Wagen: %s statt %s" % [name_, k, nah])
	auto.free()
