extends RefCounted
## Was vom Spielstand in der Welt ankommt und was Treffer sonst noch auslösen: Zerstörtes, Figuren mit Namen,
## Leuchten im Entzug, schwere Bossangriffe, Umgeworfenes, Durchsuchen.

var lauf: SceneTree


func _treffer(art: String, schaden := 10.0) -> Treffer:
	var t := Treffer.neu(Spiel.fistus, art, schaden)
	t.taumeln = 0.8
	t.schwer = true
	return t


## L-WERT-07: Im Entzug leuchtet alles Konsumierbare im Umkreis von 25 m, Essen schwächer
func test_leuchten() -> void:
	var z := await Zonenlauf.neu(lauf, 2)
	var leuchten: Entzugsleuchten = z.find_children("*", "Entzugsleuchten", true, false)[0]
	Spiel.fistus.global_position = Vector3(-6, 0.02, 2)
	await Arena.warte(lauf, 0.5)
	lauf.pruefe(leuchten.an.is_empty(), "Ohne Entzug leuchtet nichts")
	var nah := LoseSache.wirf_hin(Sache.neu("flasche_gruen"), Vector3(-6, 0.1, 0))
	var essen := LoseSache.wirf_hin(Sache.neu("pizza"), Vector3(-5, 0.1, 0))
	var leer := LoseSache.wirf_hin(Sache.neu("flasche_braun", false), Vector3(-7, 0.1, 0))
	var weit := LoseSache.wirf_hin(Sache.neu("flasche_gruen"), Vector3(23, 0.1, 0))
	Spiel.koerper.steht_still = false
	Spiel.koerper.pegel = 0.0
	await Arena.warte(lauf, 0.6)
	# Nur das Leuchten im Entzug zählt, die Hervorhebung in der Nähe hat einen anderen Shader
	var ueber := func(n: Node) -> Material:
		var m: ShaderMaterial = n.find_children("*", "MeshInstance3D", true, false)[0].material_overlay
		return m if m and m.shader.resource_path == "res://shader/entzug.gdshader" else null
	lauf.pruefe(Spiel.koerper.entzug > 0 and ueber.call(nah) != null, "Bier leuchtet")
	lauf.pruefe(ueber.call(essen) != null and ueber.call(essen).get_shader_parameter("staerke") < ueber.call(nah).get_shader_parameter("staerke") / 2.0, "Essen deutlich schwächer")
	lauf.pruefe(ueber.call(leer) == null and ueber.call(weit) == null, "Leeres und Fernes nicht")
	lauf.pruefe(ueber.call(z.zapfhahn) != null and z.raum.fass.material_overlay != null and ueber.call(z.bong) != null and ueber.call(z.bierpong) != null, "Zapfhahn, Fass, Bong und Bierpong auch")
	var vergessen := []
	for s: Node3D in lauf.get_nodes_in_group("benutzbar"):
		if s is Vorrat.Stueck and s.sache.voll() and not s.sache.ist_waffe() and s.global_position.distance_to(Spiel.fistus.global_position) < 24.0 and ueber.call(s) == null:
			vergessen.append(s.sache.art)
		if s is Gast and s.sache and s.sache.voll() and s.abstand(Spiel.fistus) < 24.0 and s.figur.sache_in_hand(s.sache_seite).material_overlay == null:
			vergessen.append("Hand: " + s.sache.art)
	lauf.pruefe(vergessen.is_empty(), "Nichts vergessen: %s" % [vergessen])
	lauf.pruefe("depth_test_disabled" in FileAccess.get_file_as_string("res://shader/entzug.gdshader"), "Auch durch Wände")
	Spiel.koerper.konsumiere("schnaps")
	await Arena.warte(lauf, 0.4)
	lauf.pruefe(leuchten.an.is_empty() and ueber.call(nah) == null, "Nach dem Schluck ist es vorbei")
	await Zonenlauf.weg(z, lauf)


## L-ZONE-06: Zerstörtes bleibt nach dem Laden zerstört, auch das Aussehen und der Vorrat
func test_zerstoertes_bleibt() -> void:
	for nummer: int in [2, 4]:
		var z := await Zonenlauf.neu(lauf, nummer, func() -> void: Spiel.stand.zerstoert = ["tanztisch_1", "buffet"])
		for d: Zerstoerbar in lauf.get_nodes_in_group("zerstoerbar"):
			if d.kennung in ["tanztisch_1", "buffet"]:
				lauf.pruefe(d.kaputt and d.collision_layer == 0 and absf(d._modell.global_basis.y.y) < 0.1, "Zone %d: %s liegt" % [nummer, d.kennung])
				lauf.pruefe(d.vorrat == null or not d.vorrat.aktiv and d.vorrat.stuecke().is_empty() and d.vorrat.get_child_count() == 0, "Zone %d: %s ist leer" % [nummer, d.kennung])
			elif d.kennung == "tanztisch_2":
				lauf.pruefe(not d.kaputt and d.vorrat.stuecke().size() == 4, "Zone %d: Der Nachbartisch steht" % nummer)
		await Zonenlauf.weg(z, lauf)


## L-ZONE-06: Wer mit Namen zu Boden ging, kommt erst zur Schlussparty wieder
func test_namen_bleiben_weg() -> void:
	var z := await Zonenlauf.neu(lauf, 2, func() -> void:
		Spiel.stand.verletzt = ["ralle", "runa", "vivi"]
		Spiel.stand.tot = ["konstantin", "bierpong_1"])
	var da := lauf.get_nodes_in_group("figuren").map(func(k: Kaempfer) -> String: return k.kennung)
	for n: String in ["ralle", "runa", "vivi", "konstantin", "bierpong_1"]:
		lauf.pruefe(not n in da, n + " ist weg")
	lauf.pruefe("bierpong_2" in da and "broesel" in da, "Die anderen sind da")
	await Arena.warte(lauf, 1.0)
	z._zapfe()
	await Arena.warte(lauf, 2.0)
	await Zonenlauf.weg(z, lauf)
	z = await Zonenlauf.neu(lauf, 2)
	lauf.pruefe(z.ralle != null and z.runa != null and z.vivi != null and z.konstantin != null and z.spieler.size() == 4, "Sonst sind alle da")
	await Zonenlauf.weg(z, lauf)


## Kapitel 10: Angesagte schwere Angriffe der Bosse laufen weiter, leichte bricht ein schwerer Treffer ab
func test_schwere_bossangriffe() -> void:
	var z := await Zonenlauf.neu(lauf, 2, func() -> void: Spiel.stand.merker["pruegelei_gewonnen"] = true)
	z.starte_boss("broesel", 1)
	var b: Broesel = z.broesel
	await Arena.warte(lauf, 0.1)
	for art: String in ["tritt", "schwer", "flasche", "kopfnuss"]:
		b.taumel_zeit = 0.0
		b._taumelschutz = 0.0
		b.beginne("broesel_griff")
		b.nimm_treffer(_treffer(art))
		lauf.pruefe(b.angriff == "broesel_griff" and b.taumel_zeit <= 0.0, "%s bricht den Griff nicht ab" % art)
		b.angriff = ""
		b.beginne("broesel_faust")
		b.nimm_treffer(_treffer(art))
		lauf.pruefe(b.angriff.is_empty() and b.taumel_zeit > 0.0, "%s bricht die Faust ab" % art)
	await Zonenlauf.weg(z, lauf)
	z = await Zonenlauf.neu(lauf, 1)
	z.beginne_kampf()
	await Arena.warte(lauf, 0.1)
	z.kante.beginne("kante_schwinger")
	z.kante.nimm_treffer(_treffer("tritt"))
	lauf.pruefe(z.kante.angriff == "kante_schwinger", "Janniks Schwinger auch nicht")
	await Zonenlauf.weg(z, lauf)


## Kapitel 8: Der Regler für die Schwierigkeit gilt nur für Schaden von Figuren
func test_umgeworfenes_zaehlt_voll() -> void:
	var a := await Arena.neu(lauf)
	Spiel.koerper.steht_still = true
	var f := Spiel.fistus
	f.nimm_treffer(Treffer.neu(null, "turm", 20.0))
	lauf.pruefe(is_equal_approx(Spiel.koerper.leben, 80.0), "Der Turm macht 20: %.0f" % Spiel.koerper.leben)
	f.schutz_zeit = 0.0
	f.nimm_treffer(Treffer.neu(a.gegner(Vector3(0, 0, -9)), "x", 20.0))
	lauf.pruefe(is_equal_approx(Spiel.koerper.leben, 80.0 - 20.0 * Werte.zahl("fistus", "leben.erlitten")), "Eine Figur macht 12: %.0f" % Spiel.koerper.leben)
	await Arena.weg(a, lauf)


## Kapitel 11 und 18: Kisten treffen jeden im Weg, ein K. o. dadurch zählt für Fistus
func test_kistenstapel() -> void:
	var a := await Arena.neu(lauf)
	Spiel.koerper.steht_still = true
	var f := Spiel.fistus
	var kisten := Kistenstapel.neu_stapel("probe", Vector3(1, 1.5, 1))
	kisten.position = f.global_position + Vector3(0, 0, -1.2)
	a.add_child(kisten)
	var k := a.puppe(kisten.position + Vector3(0, 0, -1.2), 5.0)
	var taten := []
	var merke := func(art: String, _o: Vector3, _w: Node) -> void: taten.append(art)
	Ereignisse.schandtat.connect(merke)
	await lauf.physics_frame
	for i in kisten.tritte:
		kisten.nimm_treffer(_treffer("tritt"))
	lauf.pruefe(k.liegt and "ko" in taten, "Der K. o. zählt: %s" % [taten])
	lauf.pruefe(Spiel.koerper.leben == 100.0, "Fistus stand nicht im Weg")
	Ereignisse.schandtat.disconnect(merke)
	var zwei := Kistenstapel.neu_stapel("probe_2", Vector3(1, 1.5, 1))
	zwei.position = f.global_position + Vector3(1.2, 0, 0)
	a.add_child(zwei)
	zwei.zerstoere(false)
	lauf.pruefe(is_equal_approx(Spiel.koerper.leben, 90.0), "Wirft sie ein anderer um, trifft es auch ihn: %.0f" % Spiel.koerper.leben)
	await Arena.weg(a, lauf)


## Kapitel 11: Jeder Liegende lässt sich einmal durchsuchen. Kapitel 10: Roadies torkeln danach hinaus.
func test_durchsuchen() -> void:
	var a := await Arena.neu(lauf, 3)
	Spiel.koerper.steht_still = true
	a.ausgang = Vector3(0, 0, -6)
	for k: Kaempfer in [Security.neu(false), Roadie.neu(Vector3.ZERO)]:
		k.position = Vector3(0, 0, -1.2)
		a.add_child(k)
		await lauf.physics_frame
		lauf.pruefe(k.hinweis(Spiel.fistus).is_empty(), "Stehend nicht")
		k.nimm_treffer(_treffer("schwer", 999.0))
		await Arena.warte(lauf, 1.5)
		lauf.pruefe(k.liegt and k.hinweis(Spiel.fistus) == Texte.text("wort.durchsuchen"), "%s lässt sich durchsuchen" % k.name_text)
		k.benutze(Spiel.fistus)
		await Arena.warte(lauf, 1.5)
		lauf.pruefe(k.durchsucht and k.hinweis(Spiel.fistus).is_empty(), "%s nur einmal" % k.name_text)
		k.liege_zeit = 0.0
		await Arena.warte(lauf, 15.0)
		lauf.pruefe(not is_instance_valid(k), "Danach geht er hinaus und verschwindet")
	await Arena.weg(a, lauf)


## Kapitel 8: Jeder Treffer gegen Ingo, der ihm schadet, macht Fistus etwas wahnsinniger
func test_ingo_macht_wahnsinnig() -> void:
	var z := await Zonenlauf.neu(lauf, 4)
	z.starte_boss("ingo", 1)
	await Arena.warte(lauf, 0.1)
	Spiel.stand.dauerhaft.wahnsinn = 60.0
	z.ingo.wechsel_zeit = 0.0
	z.ingo.nimm_treffer(_treffer("tritt"))
	lauf.pruefe(is_equal_approx(Spiel.stand.dauerhaft.wahnsinn, 61.0), "Plus 1: %.1f" % Spiel.stand.dauerhaft.wahnsinn)
	await Zonenlauf.weg(z, lauf)


## Kapitel 14: Kisten im Flur abwechselnd an beiden Wänden, der Weg bleibt frei
func test_slalom_im_flur() -> void:
	var z := await Zonenlauf.neu(lauf, 3)
	var seiten := []
	for d: Zerstoerbar in lauf.get_nodes_in_group("zerstoerbar"):
		if d.kennung.begins_with("flurkisten"):
			seiten.append(Vector2(d.position.x, signf(d.position.z)))
	seiten.sort_custom(func(p: Vector2, q: Vector2) -> bool: return p.x < q.x)
	lauf.pruefe(seiten.size() == 2 and seiten[0].y == -seiten[1].y, "Abwechselnd: %s" % [seiten])
	var weg := NavigationServer3D.map_get_path(z.get_world_3d().navigation_map, z.start, Vector3(28, 0, 0), true)
	lauf.pruefe(weg.size() > 0 and weg[-1].distance_to(Vector3(28, 0, 0)) < 0.8, "Man kommt durch")
	await Zonenlauf.weg(z, lauf)
