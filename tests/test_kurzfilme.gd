extends RefCounted
## Kurzfilme zu den neuen Angriffen (L-KAMPF-12): Länge, Standbild, Überspringen, genau einmal, danach wirkt die Taste.

const ZONEN := {"flasche": 1, "kopfnuss": 2, "packen": 3, "raserei": 3}

var lauf: SceneTree



func _arena(name_: String) -> Arena:
	var a := await Arena.neu(lauf, ZONEN[name_])
	Spiel.koerper.steht_still = true
	Spiel._gesehen.clear()
	Spiel.stand.dauerhaft.angriffe.erase(name_)
	return a


func _texte(wo: Node) -> Array:
	return wo.find_children("*", "Label", true, false).map(func(l: Tastentext) -> String: return l.lesbar())


## Ganz angesehen: 4,5 bis 6 s, zuletzt das Standbild mit Überschrift, Name, Kappe und Satz
func test_jeder_film() -> void:
	for name_: String in ZONEN:
		var a := await _arena(name_)
		var gelernt := []
		var merke := func(n: String) -> void: gelernt.append(n)
		Ereignisse.angriff_gelernt.connect(merke)
		var kamera := lauf.root.get_camera_3d()
		var vorher := kamera.global_transform
		Spiel.lerne_sofort(name_)
		Spiel.lerne_sofort(name_)
		var s := Spiel.szene as Idee
		lauf.pruefe(s != null and s.film != null and lauf.paused, "%s: Der Film läuft, die Zeit steht" % name_)
		lauf.pruefe(lauf.root.disable_3d and s.film.gaeste.size() in [4, 5, 6], "%s: eigene Bühne mit %d Leuten" % [name_, s.film.gaeste.size()])
		var dauer := 0.0
		var stand := 0.0
		var blut := 0
		while is_instance_valid(s) and not s.beendet and dauer < 9.0:
			dauer = s.zeit
			blut = maxi(blut, s.film._fliegt.size())
			if s.tafel.visible:
				if stand == 0.0:
					var texte := _texte(s.tafel)
					lauf.pruefe("SKILL FREIGESCHALTET" in texte and Texte.text("angriff." + name_) in texte, "%s: Überschrift und Name: %s" % [name_, texte])
					lauf.pruefe(Einstellungen.taste_text(Freischaltung.TASTE[name_]) in texte and Texte.text("angriff.%s.satz" % name_) in texte, "%s: Taste und Satz" % name_)
					lauf.pruefe(s.tafel.get_children().any(func(l: Tastentext) -> bool: return l.hat_kappen()), "%s: Die Taste ist eine Kappe" % name_)
				stand = s.tafel.zeit
			await lauf.process_frame
		lauf.pruefe(dauer > 4.5 and dauer < 6.0, "%s: %.2f s" % [name_, dauer])
		lauf.pruefe(stand > 1.3 and stand < 1.7, "%s: Standbild %.2f s" % [name_, stand])
		lauf.pruefe(blut > 30, "%s: Es spritzt" % name_)
		lauf.pruefe(gelernt == [name_], "%s: genau einmal freigeschaltet: %s" % [name_, gelernt])
		lauf.pruefe(not lauf.root.disable_3d and lauf.root.get_camera_3d() == kamera and kamera.global_transform.is_equal_approx(vorher), "%s: derselbe Blick wie vorher" % name_)
		lauf.pruefe(Spiel.fistus.schutz_zeit > 0.9 and Spiel.fistus.schutz_zeit <= 1.0, "%s: 1 s Schutz: %.2f" % [name_, Spiel.fistus.schutz_zeit])
		Spiel.lerne_sofort(name_)
		await Arena.warte(lauf, 0.2)
		lauf.pruefe(Spiel.szene == null and Spiel.gesehen("idee_" + name_), "%s: kommt kein zweites Mal" % name_)
		Ereignisse.angriff_gelernt.disconnect(merke)
		await Arena.weg(a, lauf)


## Leertaste halten: gleich beim ersten Mal nach 0,6 s vorbei, der Angriff gilt trotzdem und trifft sofort
func test_ueberspringen() -> void:
	for name_: String in ZONEN:
		var a := await _arena(name_)
		Spiel.lerne_sofort(name_)
		var s := Spiel.szene as Idee
		lauf.pruefe(s._hinweis != null and s._hinweis.hat_kappen(), "%s: Hinweis mit Kappe" % name_)
		for i in 3:
			await lauf.process_frame
		Input.action_press("ausweichen")
		var zeit := 0.0
		while is_instance_valid(s) and not s.beendet and zeit < 3.0:
			await lauf.process_frame
			zeit += 1.0 / 60.0
		Input.action_release("ausweichen")
		lauf.pruefe(zeit > 0.5 and zeit < 0.8, "%s: nach %.2f s vorbei" % [name_, zeit])
		await lauf.physics_frame
		var f := Spiel.fistus
		lauf.pruefe(Spiel.kann(name_) and not lauf.paused and not lauf.root.disable_3d and f.ist_frei(), "%s: gelernt, es geht weiter" % name_)
		lauf.pruefe(f.schutz_zeit > 0.9 and f.schutz_zeit <= 1.0, "%s: 1 s Schutz: %.2f" % [name_, f.schutz_zeit])
		var k := a.puppe(Vector3(0, 0, -1.2), 9000.0)
		await lauf.physics_frame
		if name_ == "flasche":
			Spiel.hand = Sache.neu("flasche_gruen")
		if name_ == "raserei":
			Spiel.koerper.wut = 100.0
		await Arena.tippe(lauf, Freischaltung.TASTE[name_])
		var wirkt := false
		for i in 60:
			wirkt = wirkt or k.leben < 9000.0 or f.raserei_zeit > 0.0 or f.angriffe.gepackter == k
			await lauf.physics_frame
		lauf.pruefe(wirkt, "%s: Die Taste wirkt sofort" % name_)
		await Arena.weg(a, lauf)


## Die lange Messer-Szene endet mit demselben Standbild
func test_messer_standbild() -> void:
	var z := await Zonenlauf.neu(lauf, 2)
	var s := Messerszene.new()
	s.starte(z)
	while s.zeit < 1.5:
		await lauf.process_frame
	s.griffe = 5
	s._refrain = Messerszene.SCHNITTE[-1] - 0.1
	var ab := s.zeit
	while s.tafel == null and s.zeit < ab + 1.0:
		await lauf.process_frame
	lauf.pruefe(s.tafel != null and s.tafel.visible, "Das Standbild steht")
	var texte := _texte(s.tafel) if s.tafel else []
	lauf.pruefe("SKILL FREIGESCHALTET" in texte and Texte.text("angriff.messer") in texte and Einstellungen.taste_text("zustechen") in texte, "Name und Taste: %s" % [texte])
	ab = s.zeit
	var dauer := 0.0
	while is_instance_valid(s) and not s.beendet and dauer < 4.0:
		dauer = s.zeit - ab
		await lauf.process_frame
	lauf.pruefe(absf(dauer - KurzfilmTafel.DAUER) < 0.15 and Spiel.szene == null, "%.2f s lang" % dauer)
	await Zonenlauf.weg(z, lauf)
