extends RefCounted
## Konter, Abgang, Udo-Double und Ruf gleichzeitig mit dem, was es schon gab: Was passiert, wenn das eine ins andere läuft?

var lauf: SceneTree


func _schritt(n := 1) -> void:
	for i in n:
		await lauf.physics_frame


func _ort(z: Node, art: String, bei := Vector3.INF) -> Abgangsort:
	var bester: Abgangsort = null
	for o: Abgangsort in lauf.get_nodes_in_group("abgangsorte"):
		if z.is_ancestor_of(o) and o.art == art and (bester == null or o.position.distance_to(bei) < bester.position.distance_to(bei)):
			bester = o
	return bester


## Stellt Fistus davor und bringt den Gegner in groben Schritten unter
func _bring_unter(o: Abgangsort, k: Kaempfer, weite := 0.05) -> void:
	var f := Spiel.fistus
	f.global_position = o.global_transform * Vector3(0, 0.02, float(Abgangsort.ARTEN[o.art].vorn) + 0.75)
	f.velocity = Vector3.ZERO
	f.handlung = {}
	await _schritt(2)
	f.abgang.starte(o, k)
	f.abgang.set_process(false)
	var t := 0.0
	while f.abgang.laeuft():
		t += weite
		f.abgang.setze(t)
	f.abgang.set_process(true)
	await _schritt(2)


func _gast(z: Zone) -> Gast:
	var g := Gast.neu("meckerer")
	g.position = Spiel.fistus.global_position + Vector3(0, 0, 1)
	z.add_child(g)
	await _schritt(2)
	return g


## Zone im freien Spiel
func _frei(nummer: int) -> Zone:
	return await Zonenlauf.neu(lauf, nummer, func() -> void:
		Spiel._setze_stand(Spielstand.aus_daten(Speicher.lies_json("res://tests/stand_ende.json")))
		Spiel.stand.merker.fest = "danach"
		Spiel.koerper.neustart()
		Spiel.stand.zone = nummer)


func _als_udo() -> Zone:
	var z := await Zonenlauf.neu(lauf, 3)
	Spiel.stand.kleidung.assign(["peruecke", "sonnenbrille", "udo_shirt"])
	z.tarnung._setze("")
	z.holger.process_mode = Node.PROCESS_MODE_DISABLED
	z.schritt_nr = z.Schritt.TREPPE
	await _schritt(3)
	return z


# --- Udo-Double ---------------------------------------------------------------

## Wer beim Stullenholen umgehauen wird, liegt wie jeder andere: Niemand stößt an ihn
func test_stulle_umgehauen() -> void:
	for wie: String in ["Schlag", "Abgang"]:
		var z := await _als_udo()
		var r: Roadie = z.flur_leute[0]
		r.befolge("stulle")
		await _schritt(2)
		if wie == "Schlag":
			r.nimm_treffer(Treffer.neu(Spiel.fistus, "tritt", 99999.0))
		else:
			await _bring_unter(_ort(z, "thron"), r)
		lauf.pruefe(r.liegt and r.collision_layer == 0 and r.befehl.is_empty(), "%s: Er liegt und steht niemandem im Weg (Ebene %d)" % [wie, r.collision_layer])
		await Zonenlauf.weg(z, lauf)


## Trägt Fistus einen der beiden weg, ist das Duell vorbei: Der Getragene schlägt nicht weiter, der andere geht
func test_duell_gepackt() -> void:
	for wer in 2:
		var z := await _als_udo()
		var zwei: Array[Roadie] = [z.flur_leute[0], z.flur_leute[1]]
		zwei[0].global_position = Vector3(15, 0, 0)
		zwei[1].global_position = Vector3(16, 0, 0)
		var d := Roadieduell.beginne(zwei[0], zwei[1])
		await Arena.warte(lauf, 1.0)
		var k := zwei[wer]
		var f := Spiel.fistus
		f.global_position = k.global_position + Vector3(0, 0.02, 0.9)
		f.angriffe.greife(k)
		f.angriffe._packzeit = 99.0
		await _schritt(3)
		lauf.pruefe(not is_instance_valid(d) or d.is_queued_for_deletion(), "Roadie %d getragen: Das Duell ist vorbei" % wer)
		await Arena.warte(lauf, 2.0)
		lauf.pruefe(k.gepackt and k.betaeubt_zeit <= 0.0 and k.duell == null and not k.geht, "Er hängt still in Fistus' Händen und ist nicht auf dem Heimweg")
		lauf.pruefe(not is_instance_valid(zwei[1 - wer]) or zwei[1 - wer].duell == null and zwei[1 - wer].geht, "Der andere geht nach Hause")
		f.angriffe.lass_los()
		await _schritt(2)
		lauf.pruefe(not k.gepackt and k.befehl.is_empty() and k.collision_layer == Kaempfer.EBENE_FIGUREN, "Losgelassen ist er wieder ein gewöhnlicher Roadie")
		await Zonenlauf.weg(z, lauf)


# --- Ruf ------------------------------------------------------------------------

## Gäste mit Rolle treten erst an ihre Stelle, wenn Fistus nicht hinsieht. Wen er bis dahin gepackt hat, der bleibt ihm.
func test_ruf_tauscht_niemanden_weg() -> void:
	var z := await Zonenlauf.neu(lauf, 2)
	for wie: String in ["gepackt", "im Klo", "wütend"]:
		for k: Node in lauf.get_nodes_in_group("figuren"):
			if k is Gast and k.has_meta("ruf"):
				k.remove_meta("ruf")
		var neu := RufFolgen._gast("mann_1")
		var vorher: int = z.ruf._spaeter.size()
		z.ruf.folgen._stelle(neu, Vector3(-3.8, 0, 5.3))
		lauf.pruefe(z.ruf._spaeter.size() == vorher + 1, wie + ": Der Tausch wartet")
		var tausch: Dictionary = z.ruf._spaeter.pop_back()
		# Wen trifft es? Der nächste am Platz
		var p: Dictionary = {}
		for q: Dictionary in z.plaetze:
			if (q.ort + Vector3.UP * 1.2).distance_to(tausch.ort) < 0.01:
				p = q
		if not is_instance_valid(p.get("wer")):
			z.stelle_gast(p)
			await _schritt(1)
		var g: Gast = p.wer
		match wie:
			"gepackt": Spiel.fistus.angriffe.greife(g)
			"im Klo": await _bring_unter(_ort(z, "klo"), g)
			"wütend": g.werde_wuetend()
		await _schritt(2)
		tausch.tut.call()
		while z.ruf._spaeter.size() > vorher:
			z.ruf._spaeter.pop_back().tut.call()
		await _schritt(2)
		lauf.pruefe(is_instance_valid(neu) and neu.is_inside_tree(), wie + ": Der Neue findet trotzdem einen Platz")
		lauf.pruefe(is_instance_valid(g) and not g.is_queued_for_deletion(), wie + ": Der Gast verschwindet nicht")
		lauf.pruefe(wie != "gepackt" or Spiel.fistus.angriffe.gepackter == g, wie + ": Fistus hat noch, was er hatte")
		Spiel.fistus.angriffe.lass_los()
		await _schritt(2)
	await Zonenlauf.weg(z, lauf)


# --- Besetzte Orte ----------------------------------------------------------------

## Steckt in der mittleren Kabine schon einer, tunkt die Security Fistus nicht in denselben Topf
func test_rauswurf_ins_besetzte_klo() -> void:
	var z := await Zonenlauf.neu(lauf, 2)
	var o := _ort(z, "klo", Vector3(5.2, 0, 19.3))
	var g := await _gast(z)
	await _bring_unter(o, g)
	lauf.pruefe(g.steckt_in == o, "Einer steckt in der mittleren Schüssel")
	var wachen: Array[Security] = []
	for i in 2:
		var s := Security.neu(false)
		s.position = Spiel.fistus.global_position + Vector3(-0.6 + i * 1.2, 0, -1.0)
		z.add_child(s)
		s.auftrag = "rauswurf"
		wachen.append(s)
	await _schritt(2)
	z.aerger.trupp = wachen
	z.aerger._beginne_rauswurf(wachen[0])
	lauf.pruefe(z.rauswurf != null, "Der Rauswurf läuft")
	for i in 1200:
		if z.rauswurf == null or z.rauswurf._im_klo >= 0.0:
			break
		await lauf.physics_frame
	lauf.pruefe(z.rauswurf != null and z.rauswurf._im_klo >= 0.0, "Er hängt über der Schüssel")
	await _schritt(3)
	var schuessel := Kloschuessel.bei(Spiel.fistus.global_position, lauf)
	var drin := lauf.get_nodes_in_group("figuren").filter(func(k: Kaempfer) -> bool: return k.steckt_in != null and k.steckt_in.objekt == schuessel)
	lauf.pruefe(drin.is_empty(), "In seiner Schüssel steckt sonst niemand")
	await Zonenlauf.weg(z, lauf)


## Stecken in allen drei Kabinen welche, fliegt der aus der mittleren hinaus, bevor Fistus dort landet
func test_rauswurf_alle_klos_besetzt() -> void:
	var z := await Zonenlauf.neu(lauf, 2)
	var drin := []
	for x: float in [3.4, 5.2, 7.0]:
		var o := _ort(z, "klo", Vector3(x, 0, 19.3))
		var g := await _gast(z)
		await _bring_unter(o, g)
		lauf.pruefe(g.steckt_in == o, "Kabine bei %.1f ist besetzt" % x)
		drin.append(g)
	var wachen: Array[Security] = []
	for i in 2:
		var s := Security.neu(false)
		s.position = Spiel.fistus.global_position + Vector3(-0.6 + i * 1.2, 0, -1.0)
		z.add_child(s)
		s.auftrag = "rauswurf"
		wachen.append(s)
	await _schritt(2)
	z.aerger.trupp = wachen
	z.aerger._beginne_rauswurf(wachen[0])
	for i in 1800:
		if z.rauswurf == null:
			break
		await lauf.physics_frame
		if z.rauswurf and z.rauswurf._im_klo >= 0.0:
			for g: Kaempfer in drin:
				if g.steckt_in and g.steckt_in.objekt == Kloschuessel.bei(z.rauswurf.ziel, lauf):
					lauf.pruefe(false, "In seiner Schüssel steckt noch einer")
					z.rauswurf._im_klo = 0.0
	lauf.pruefe(z.rauswurf == null, "Der Rauswurf ist vorbei")
	var nah := drin.map(func(g: Kaempfer) -> float: return snappedf(g.abstand(Spiel.fistus), 0.01))
	lauf.pruefe(nah.all(func(w: float) -> bool: return w > 1.0), "Er steht in keinem drin, Abstände %s" % [nah])
	lauf.pruefe(drin[1].steckt_in == null and drin[0].steckt_in != null and drin[2].steckt_in != null, "Nur der Mittlere musste weichen")
	lauf.pruefe(not Spiel.fistus.test_move(Spiel.fistus.global_transform.translated(Vector3.UP * 0.05), Vector3.UP * 0.01), "Er steht frei bei %s" % Spiel.fistus.global_position)
	await Zonenlauf.weg(z, lauf)


## Nach dem Filmriss liegt er nie in jemandem, den er vorher selbst dort hineingesteckt hat
func test_filmriss_am_besetzten_ort() -> void:
	for e: Array in [[1, "dixi", "dixi"], [4, "basstrommel", "trommel"]]:
		var z := await Zonenlauf.neu(lauf, e[0]) if e[0] == 1 else await _frei(e[0])
		var o := _ort(z, e[2], Aufwachort.lage(e[1]))
		var g := await _gast(z)
		await _bring_unter(o, g)
		lauf.pruefe(g.steckt_in == o, "%s: Einer steckt drin" % e[1])
		var s := Filmriss.new()
		s.ort = e[1]
		s.starte(z)
		for i in 2000:
			if s._teil >= 2:
				break
			await lauf.process_frame
		lauf.pruefe(s._teil >= 2 and (not g.visible or g.steckt_in == null and Kaempfer.weit(g.global_position, o.global_position) > 0.9), "%s: Im Bild ist nur Fistus" % e[1])
		s.ende()
		await _schritt(5)
		lauf.pruefe(g.visible and g.liegt and not g.gepackt and Engine.time_scale == 1.0, "%s: Danach ist der andere wieder da" % e[1])
		await Zonenlauf.weg(z, lauf)


## Im Container, aus dem er klettert, steckt niemand mehr kopfüber
func test_aufrappeln_im_besetzten_container() -> void:
	var z := await Zonenlauf.neu(lauf, 1)
	var o := _ort(z, "container", Vector3(-17, 0, -11.4))
	var g := await _gast(z)
	await _bring_unter(o, g)
	lauf.pruefe(g.steckt_in == o, "Einer steckt im Container")
	z.erwischt()
	await lauf.process_frame
	lauf.pruefe(Spiel.szene is Containerwurf, "Fistus fliegt")
	Spiel.szene.ende()
	for i in 20:
		if Spiel.szene is Aufrappeln:
			break
		await lauf.process_frame
	lauf.pruefe(Spiel.szene is Aufrappeln and (not g.visible or g.steckt_in == null), "Im Container liegt nur er")
	await Zonenlauf.szene_vorbei(lauf)
	await _schritt(3)
	lauf.pruefe(g.visible and g.liegt, "Danach ist der andere wieder zu sehen")
	await Zonenlauf.weg(z, lauf)


## Auf dem Thron sitzt schon einer: Dann setzt sich Fistus nicht dazu
func test_thron_besetzt() -> void:
	var z := await Zonenlauf.neu(lauf, 3)
	var b: Benutzbar = z.get_node("Thron")
	lauf.pruefe(not b.hinweis(Spiel.fistus).is_empty(), "Leer lädt er ein")
	var o := _ort(z, "thron")
	var g := await _gast(z)
	await _bring_unter(o, g)
	lauf.pruefe(g.steckt_in == o and b.hinweis(Spiel.fistus).is_empty(), "Besetzt nicht")
	o.gib_frei()
	await Arena.warte(lauf, 0.6)
	lauf.pruefe(g.steckt_in == null and not b.hinweis(Spiel.fistus).is_empty(), "Danach wieder")
	await Zonenlauf.weg(z, lauf)


# --- Match im freien Spiel ----------------------------------------------------------

## Kai steckt im Klo, da reicht es Jannik: Beide treten auf freiem Boden an, und danach steckt keiner mehr
func test_match_mit_steckendem() -> void:
	var z := await _frei(4)
	z.frei.fertig_machen()
	await _schritt(3)
	var kai: Feiernder = z.frei.feiernde["strich"]
	await _bring_unter(_ort(z, "klo"), kai)
	lauf.pruefe(kai.steckt_in != null, "Kai steckt im Klo")
	z.match_._beginne(["kante", "strich"] as Array[String])
	await _schritt(2)
	var b: Boss = z.match_._bosse["strich"]
	var karte := b.get_world_3d().navigation_map
	var boden := NavigationServer3D.map_get_closest_point(karte, b.global_position)
	lauf.pruefe(Kaempfer.weit(boden, b.global_position) < 0.35 and b.global_position.y < 0.3, "Er tritt auf freiem Boden an (%.2f m daneben, %.2f hoch)" % [Kaempfer.weit(boden, b.global_position), b.global_position.y])
	b.global_position = Vector3(0, 0.02, 0)
	z.match_.brich_ab()
	await _schritt(3)
	lauf.pruefe(kai.steckt_in == null and kai.visible and Kaempfer.weit(kai.global_position, Vector3.ZERO) < 1.0 and kai.global_basis.y.y > 0.95, "Danach ist er, wo er gekämpft hat, und nicht wieder im Klo")
	await Zonenlauf.weg(z, lauf)


## Beim dritten Mal reicht es ihm genau im Einschlag, und das Bild hängt gerade: Das Banner platzt nicht mitten hinein
func test_match_im_einschlag() -> void:
	var z := await _frei(4)
	z.frei.fertig_machen()
	await _schritt(3)
	var jannik: Feiernder = z.frei.feiernde["kante"]
	jannik.geaergert = 2
	jannik._letzter_aerger = 0.0
	jannik.gnade = 0.0
	var arten: Array[String] = []
	var merke := func(art: String, _wer: Kaempfer, _wo: Vector3) -> void: arten.append(art)
	Ereignisse.abgang.connect(merke)
	await _bring_unter(_ort(z, "klo"), jannik, 0.24)
	Ereignisse.abgang.disconnect(merke)
	lauf.pruefe(arten == (["klo"] as Array[String]) and jannik.liegt and jannik.steckt_in != null, "Der Abgang zählt und endet wie immer: %s" % [arten])
	# Der Bildstopp darf noch auslaufen
	await _schritt(20)
	lauf.pruefe(Spiel.szene == null and not lauf.paused and Engine.time_scale == 1.0, "Kein Banner, keine Zeitlupe")
	await Zonenlauf.weg(z, lauf)


## Er trägt Kai, da reicht es Jannik: Kai kämpft und hängt nicht unsichtbar weiter in seinen Händen
func test_match_mit_getragenem() -> void:
	var z := await _frei(4)
	z.frei.fertig_machen()
	await _schritt(3)
	var f := Spiel.fistus
	var kai: Feiernder = z.frei.feiernde["strich"]
	f.angriffe.greife(kai)
	await _schritt(2)
	z.match_._beginne(["kante", "strich"] as Array[String])
	await _schritt(3)
	lauf.pruefe(f.angriffe.gepackter == null and not kai.gepackt, "Seine Hände sind leer")
	z.match_.brich_ab()
	await _schritt(3)
	lauf.pruefe(kai.visible and not kai.gepackt and kai.collision_layer == Kaempfer.EBENE_FIGUREN, "Danach steht Kai wieder da wie jeder andere (Ebene %d)" % kai.collision_layer)
	await Zonenlauf.weg(z, lauf)


# --- Was sich vertragen muss ----------------------------------------------------------

## Die Auswahl für Roadies ist offen, und er packt, stürzt, verliert die Maske oder drückt Benutzen vor einem Abgangsort
func test_auswahl_und_abgang() -> void:
	var z := await _als_udo()
	var f := Spiel.fistus
	var r: Roadie = z.flur_leute[0]
	var o := _ort(z, "fritteuse")
	var g := await _gast(z)
	f.global_position = o.global_transform * Vector3(0, 0.02, 1.15)
	await _schritt(2)
	r.global_position = f.global_position + Vector3(0.9, 0, 0)
	f.schaue_an(o.blickpunkt(f.global_position))
	z.tarnung.kommandiere(r)
	await Arena.warte(lauf, 0.3)
	lauf.pruefe(Dreierwahl.offene() != null, "Die Auswahl ist offen")
	f.angriffe.greife(g)
	await _schritt(3)
	await Arena.tippe(lauf, "benutzen")
	await _schritt(2)
	lauf.pruefe(Dreierwahl.offene() == null, "Benutzen schließt sie")
	for i in 120:
		if not f.abgang.laeuft():
			break
		await lauf.process_frame
	Input.action_press("antwort_2")
	await _schritt(2)
	Input.action_release("antwort_2")
	lauf.pruefe(r.befehl.is_empty() and Engine.time_scale > 0.0 and not g.gepackt, "Danach gilt keine Antwort mehr, und niemand hängt fest")
	await Zonenlauf.weg(z, lauf)


## Rächer und Fan kommen wie jeder andere aus dem Klo wieder heraus
func test_raecher_und_fan_im_klo() -> void:
	var z: Zone = await Zonenlauf.neu(lauf, 2, func() -> void: Spiel.stand.merker["ruf"] = {"1": {"dixi": 1, "tuersteher": 1}})
	var fan: Fan = null
	for k: Node in lauf.get_nodes_in_group("figuren"):
		if k is Fan:
			fan = k
	lauf.pruefe(fan != null, "Ein Fan ist da")
	Spiel.stand.merker.pruegelei_gewonnen = true
	Spiel.fistus.global_position = Vector3(-8.0, 0.02, 2.5)
	Spiel.fistus.look_at(Vector3(-8, 0.02, -5))
	await Arena.warte(lauf, 0.3)
	z.ruf._uhr = 30.0
	Spiel.kampf._buehne_frei = 999.0
	Spiel.kampf.ruhe = 999.0
	z.ruf.schicke_raecher()
	var r: Raecher = z.ruf.raecher
	lauf.pruefe(r != null, "Der Rächer kommt")
	if r == null or fan == null:
		await Zonenlauf.weg(z, lauf)
		return
	var klos: Array[Abgangsort] = [_ort(z, "klo", Vector3(3.4, 0, 19.3)), _ort(z, "klo", Vector3(7.0, 0, 19.3))]
	var zwei: Array[Gast] = [r, fan]
	for i in 2:
		await _bring_unter(klos[i], zwei[i])
		lauf.pruefe(zwei[i].steckt_in == klos[i] and zwei[i].liegt and not zwei[i].tot, "%d steckt" % i)
	lauf.pruefe(Spiel.kampf.buehne != r, "Die Bühne ist wieder frei")
	for g in zwei:
		g.liege_zeit = 0.1
	await Arena.warte(lauf, 6.0)
	for g: Variant in zwei:
		lauf.pruefe(not is_instance_valid(g) or not g.liegt and g.steckt_in == null and not g.geht_ab and g.global_basis.y.y > 0.95, "Er steht wieder auf und geht")
	lauf.pruefe(klos[0].frei() and klos[1].frei(), "Beide Klos sind wieder frei")
	await Zonenlauf.weg(z, lauf)


## Er trägt jemanden oder holt gerade aus, da rastet er aus
func test_amoklauf_mit_getragenem() -> void:
	for wann: float in [-1.0, 0.1, 0.5]:
		var z := await Zonenlauf.neu(lauf, 2)
		var f := Spiel.fistus
		var g := await _gast(z)
		f.angriffe.greife(g)
		if wann >= 0.0:
			f.abgang.starte(_ort(z, "klo"), g)
			f.abgang.setze(wann)
		f.beginne_raserei()
		await _schritt(5)
		lauf.pruefe(f.raserei_zeit > 0.0 and not f.abgang.laeuft(), "%.1f: Er rast" % wann)
		lauf.pruefe(f.angriffe.gepackter == null and (not is_instance_valid(g) or not g.gepackt and not g.geht_ab), "%.1f: Niemand hängt mehr in seinen Händen" % wann)
		f.raserei_zeit = 0.01
		await Arena.warte(lauf, 4.0)
		lauf.pruefe(Engine.time_scale == 1.0 and f.ist_frei(), "%.1f: Danach ist alles normal (%s)" % [wann, f.handlung.get("name", "")])
		await Zonenlauf.weg(z, lauf)


## Eine Welle Security: Wer im Klo steckt, zählt als erledigt, und die nächste kommt
func test_welle_im_klo() -> void:
	var z := await Zonenlauf.neu(lauf, 2, func() -> void: Spiel.stand.merker.tuersteher_besiegt = true)
	await Zonenlauf.pruegelei(z, lauf)
	var p: Pruegelei = z.pruegelei
	lauf.pruefe(p.variante == "security" and p.welle == 1, "Erste Welle")
	var vorher := p.verbleibend()
	var s: Security = p._gegner[0]
	await _bring_unter(_ort(z, "klo"), s)
	lauf.pruefe(s.steckt_in != null and (p.welle > 1 or p._naechste > 0.0 or p.verbleibend() == vorher - 1), "Einer weniger: %d" % p.verbleibend())
	for g: Variant in p._gegner.duplicate():
		if is_instance_valid(g) and not g.liegt:
			g.falle(Treffer.neu(Spiel.fistus, "abgang", 1.0))
	Spiel.fistus.schutz_zeit = 99.0
	for i in 900:
		if p.welle == 2:
			break
		await lauf.physics_frame
	lauf.pruefe(p.welle == 2, "Die zweite Welle kommt")
	await Zonenlauf.weg(z, lauf)


## Im freien Spiel hin und her: Was ramponiert ist, bleibt es, und niemand steckt noch darin
func test_ramponiert_ueber_zonen() -> void:
	var z := await _frei(4)
	z.frei.fertig_machen()
	await _schritt(2)
	await _bring_unter(_ort(z, "klo"), await _gast(z))
	var stand := Spiel.stand
	for nr: int in [3, 4, 1, 4]:
		await Zonenlauf.weg(z, lauf)
		z = await Zonenlauf.neu(lauf, nr, func() -> void:
			Spiel._setze_stand(Spielstand.aus_daten(stand.als_daten()) if stand.has_method("als_daten") else stand)
			Spiel.stand.zone = nr)
		stand = Spiel.stand
		var kaputt := 0
		for o: Abgangsort in lauf.get_nodes_in_group("abgangsorte"):
			if o.ramponiert:
				kaputt += 1
			if not is_instance_valid(o.objekt) or not o.objekt is Zerstoerbar:
				lauf.pruefe(o.frei(), "Zone %d: %s ist frei" % [nr, o.name])
		lauf.pruefe(Engine.time_scale == 1.0 and kaputt >= (1 if nr == 4 else 0), "Zone %d: %d ramponiert" % [nr, kaputt])
	await Zonenlauf.weg(z, lauf)


## Kein Plakat hängt dort, wo ein Abgangsort steht oder jemand herausfällt
func test_plakate_und_orte() -> void:
	for nr in [1, 2, 3, 4]:
		var z := await Zonenlauf.neu(lauf, nr) if nr < 4 else await _frei(4)
		var nah := INF
		var wo := ""
		for s: Dictionary in z.ruf_stellen():
			for o: Abgangsort in lauf.get_nodes_in_group("abgangsorte"):
				var weit := Vector2(s.ort.x - o.global_position.x, s.ort.z - o.global_position.z).length()
				if weit < nah:
					nah = weit
					wo = "%s %s" % [o.name, s.ort]
		lauf.pruefe(nah > 1.3, "Zone %d: nächster Ort %.1f m vom Plakat, %s" % [nr, nah, wo])
		await Zonenlauf.weg(z, lauf)
