extends RefCounted
## Backstage: Holgers Fluchten, Verstärkung, Roadies mit Trommel und Pause, die Treppe (L-ZONE-09)

var lauf: SceneTree


func _hau(k: Kaempfer, schaden: float, schwer := false) -> void:
	var t := Treffer.neu(Spiel.fistus, "tritt" if schwer else "leicht", schaden)
	t.schwer = schwer
	k.nimm_treffer(t)


func _bis(frage: Callable, sekunden: float) -> bool:
	for i in int(sekunden * 60.0):
		if frage.call():
			return true
		await lauf.physics_frame
	return frage.call()


func _stelle(ort: Vector3) -> void:
	Spiel.fistus.global_position = ort
	await Arena.warte(lauf, 0.05)


## L-ZONE-09: Der ganze Weg von der Ankunft bis zur Treppe
func test_holger() -> void:
	var z := await Zonenlauf.neu(lauf, 3)
	var h: Holger = z.holger
	var f := Spiel.fistus
	lauf.pruefe(z.lager.verschlossen and z.treppe.hinweis(f) == "", "Lager und Treppe sind zu")
	lauf.pruefe("Holger" in z.lager.grund and "Holger" in z.treppe.grund, "Beide nennen den Grund")
	lauf.pruefe(z.aufgabe() == Texte.text("aufgabe.zone3"), "Erst muss er ihn finden")
	await _stelle(Vector3(11.5, 0.02, 0.9))
	lauf.pruefe(z.flur_leute.all(func(r: Roadie) -> bool: return r.wuetend), "Im Flur greifen beide Roadies an")
	_hau(h, 999.0)
	await Arena.warte(lauf, 0.05)
	lauf.pruefe(h.lage == Holger.Lage.FLIEHT and h.leben == 40.0 and not h.liegt, "Ein Treffer löst die Flucht aus, unter 40 geht es nicht: %.0f" % h.leben)
	lauf.pruefe(not h.nimm_treffer(Treffer.neu(f, "leicht", 5.0)), "Auf der Flucht unverwundbar")
	h.leben = 120.0
	for r: Roadie in z.flur_leute:
		_hau(r, 999.0)
	lauf.pruefe(await _bis(func() -> bool: return h.lage == Holger.Lage.GARDEROBE, 5.0), "Er kommt in der Garderobe an")
	lauf.pruefe(not z.garderobe.offen and z.garderobe.hinweis(f) != "", "Die Tür ist zu, E öffnet sie")
	z.garderobe.benutze(f)
	await _stelle(Vector3(16, 0.02, 6.6))
	lauf.pruefe(z.garderobe_leute.size() == 2 and z.garderobe_leute.all(func(r: Roadie) -> bool: return r.wuetend), "Beide Roadies greifen an")
	f.schutz_zeit = 99.0
	await Arena.warte(lauf, 6.1)
	lauf.pruefe(z.garderobe_leute.size() == 4, "Nach 6 s kommen zwei weitere")
	lauf.pruefe(z.lager.verschlossen and h.nicht_packbar, "Das Lager ist noch zu, packen geht nicht")
	_hau(h, 41.0)
	await Arena.warte(lauf, 0.05)
	lauf.pruefe(h.lage == Holger.Lage.FLIEHT and z.lager.offen, "40 Leben weg: zweite Flucht, das Lager ist offen")
	lauf.pruefe(await _bis(func() -> bool: return h.lage == Holger.Lage.LAGER, 8.0) and not h.nicht_packbar, "Im Lager lässt er sich packen")
	await _stelle(Vector3(31, 0.02, 0))
	lauf.pruefe(z.lager_leute.filter(func(r: Roadie) -> bool: return r.wuetend).size() == 3, "Drei Roadies im Lager")
	z._ruft = 0.0
	await Arena.warte(lauf, 0.05)
	lauf.pruefe(z.lager_leute.size() == 5 and h.rufe_uebrig() == 2, "Er ruft zwei neue, ein Zettel ist weg")
	z._ruft = 0.0
	await Arena.warte(lauf, 0.05)
	lauf.pruefe(z.lager_leute.size() == 5 and h.rufe_uebrig() == 1, "Nie mehr als fünf, der Zettel ist trotzdem weg")
	_hau(h, 5.0, true)
	lauf.pruefe(h.betaeubt_zeit > 1.4 and h.ist_offen(), "Ein schwerer Treffer legt ihn 1,5 s lahm")
	lauf.pruefe(z.treppe.hinweis(f) == "", "Die Treppe wartet noch")
	h.nimm_treffer(Treffer.neu(f, "messer", 999.0))
	lauf.pruefe(h.liegt and not h.tot and z.treppe.hinweis(f) != "", "Holger ist K. o., die Treppe ist frei")
	# Von der untersten Stufe aus trifft er den Eingang links, in der Mitte und rechts
	for seite: float in [-1.3, 0.0, 1.3]:
		f.global_position = Vector3(38.4, 0.02, 2.5)
		f.schaue_an(Vector3(41.0, 1.9, 2.5 + seite))
		f._process(0.0)
		await _bis(func() -> bool: return f.haende.ziel == z.treppe, 1.0)
		lauf.pruefe(f.haende.ziel == z.treppe, "Der Eingang ist bei %.1f zu greifen: %s" % [seite, f.haende.ziel])
	lauf.pruefe(z.lager_leute.all(func(r: Roadie) -> bool: return not r.wuetend and r.feierabend), "Die übrigen geben auf")
	await Zonenlauf.weg(z, lauf)


## Trommel aus der Ferne, Ständer aus der Nähe, nach drei Angriffen Pause
func test_roadie() -> void:
	var z := await Zonenlauf.neu(lauf, 3)
	var f := Spiel.fistus
	var r: Roadie = z.flur_leute[0]
	z.flur_leute[1].mach_feierabend()
	z.holger.global_position = Vector3(25, 0, 0)
	r.global_position = Vector3(13, 0, 0.6)
	f.global_position = Vector3(18.5, 0.02, 0.6)
	r.schaue_zu(f.global_position)
	r.werde_wuetend()
	lauf.pruefe(r.waehle_angriff(5.0) == "roadie_trommel" and r.waehle_angriff(3.0) == "roadie_staender", "Trommel ab 4 m")
	r.triff("roadie_trommel")
	await _bis(func() -> bool: return f.boden_zeit > 0.0, 2.0)
	lauf.pruefe(f.boden_zeit > 0.0 and absf(Spiel.koerper.leben - (100.0 - 14.0 * Werte.zahl("fistus", "leben.erlitten"))) < 0.1, "Die Trommel wirft um: %.0f" % Spiel.koerper.leben)
	r.triff("roadie_staender")
	lauf.pruefe(r.raucht == 0.0, "Zwei Angriffe, noch keine Pause")
	r.triff("roadie_staender")
	lauf.pruefe(r.raucht == 5.0 and r.ist_offen(), "Nach dem dritten 5 s Pause, dabei offen")
	r.leben = 80.0
	r.nimm_treffer(Treffer.neu(f, "leicht", 10.0))
	lauf.pruefe(absf(r.leben - (80.0 - 10.0 * Werte.zahl("kampf", "gegner.offen_faktor"))) < 0.1, "Offen zählt mehr: %.0f" % r.leben)
	await Zonenlauf.weg(z, lauf)


## Björns Tisch steht da und ist voll
func test_bjoerns_tisch() -> void:
	var z := await Zonenlauf.neu(lauf, 3)
	var zahl := {}
	for s: Node in lauf.get_nodes_in_group("benutzbar"):
		# Das Gericht an der Schnur daneben gehört nicht zum Tisch
		if s is Vorrat.Stueck and not s.find_parent("Fundessen") and BackstagePlan.raum_bei(s.global_position) == "vip":
			zahl[s.sache.art] = zahl.get(s.sache.art, 0) + 1
	lauf.pruefe(zahl == {"tuetchen": 4, "pille": 4, "pilz": 3, "joint": 2, "schnaps": 2}, "Alles da: %s" % zahl)
	z.vip.benutze(Spiel.fistus)
	lauf.pruefe(z.vip.offen, "Der VIP-Raum ist freiwillig offen")
	await Zonenlauf.weg(z, lauf)


## L-GEGN-03: drei Rufe, sichtbar am Klemmbrett. Danach kommt keiner mehr, und er wird langsamer.
func test_drei_rufe() -> void:
	var z := await _im_lager()
	var h: Holger = z.holger
	Spiel.fistus.schutz_zeit = 999.0
	lauf.pruefe(h.brett._liste.size() == 3 and h.rufe_uebrig() == 3, "Drei Zettel stecken am Klemmbrett")
	lauf.pruefe("3" in z.aufgabe(), "Die Aufgabe zählt mit: " + z.aufgabe())
	var schnell := h.lauftempo()
	for i in 3:
		for r: Variant in z.lager_leute:
			if is_instance_valid(r) and not r.liegt:
				_hau(r, 999.0)
		var vorher: Array = z.lager_leute.duplicate()
		z._ruft = 0.0
		await Arena.warte(lauf, 0.1)
		lauf.pruefe(h.velocity.length() < 0.1 and h.figur._oben_clip == "zuprosten", "Beim Rufen steht er und hält das Klemmbrett hoch")
		var neue: Array = z.lager_leute.filter(func(r: Variant) -> bool: return not r in vorher)
		lauf.pruefe(neue.size() == 2 or i == 2 and neue.size() >= 1, "Ruf %d bringt %d" % [i + 1, neue.size()])
		lauf.pruefe(h.rufe_uebrig() == 2 - i and h.brett._liste.size() == 2 - i, "Noch %d Zettel" % h.rufe_uebrig())
	var zahl: int = z.lager_leute.size()
	await Arena.warte(lauf, 1.6)
	lauf.pruefe(h.brett.find_children("*", "MeshInstance3D", true, false).filter(func(n: MeshInstance3D) -> bool: return Bau.ton_von(n.material_override if n.material_override else n.mesh.surface_get_material(0)).is_equal_approx(Klemmbrett.ZETTEL)).is_empty(), "Auch im Bild ist keiner mehr am Brett")
	for i in 4:
		z._ruft = 0.0
		await Arena.warte(lauf, 0.1)
	lauf.pruefe(z.lager_leute.size() <= zahl, "Danach kommt keiner mehr")
	lauf.pruefe(h.ausser_puste and h.lauftempo() < schnell * 0.6 and h.lauftempo() < Werte.zahl("fistus", "bewegung.gehen"), "Er ist langsamer als ein gehender Fistus: %.1f" % h.lauftempo())
	h.geduckt = 1.0
	h.leben = 100.0
	h.betaeubt_zeit = 0.0
	h.offen_zeit = 0.0
	_hau(h, 10.0)
	lauf.pruefe(h.leben <= 90.0, "Das Klemmbrett schützt ihn nicht mehr: %.0f" % h.leben)
	lauf.pruefe(z.aufgabe() == Texte.text("aufgabe.holger_muede"), z.aufgabe())
	await Zonenlauf.weg(z, lauf)


## Direkt in Holgers letzten Kampf
func _im_lager() -> Zone:
	var z := await Zonenlauf.neu(lauf, 3)
	z.set_physics_process(false)
	z.oeffne_lager()
	z.schritt_nr = z.Schritt.LAGER
	z.holger.global_position = Vector3(38, 0, -3)
	z.holger.lage = Holger.Lage.LAGER
	z.holger.nicht_packbar = false
	z._ruft = 99.0
	await _stelle(Vector3(31, 0.02, 0))
	z.set_physics_process(true)
	await Arena.warte(lauf, 0.05)
	return z


## Leiste, Zieltext und goldene Marke gibt es in jedem Schritt, auch wenn ein Wütender danebensteht
func test_ziel_in_jedem_schritt() -> void:
	var z := await Zonenlauf.neu(lauf, 3)
	var f := Spiel.fistus
	var h: Holger = z.holger
	var texte := {}
	f.schutz_zeit = 999.0
	for r: Kaempfer in lauf.get_nodes_in_group("figuren"):
		if r is Roadie:
			r.set_physics_process(false)
	h.set_physics_process(false)
	z.set_physics_process(false)
	for s: String in z.Schritt.keys():
		z.schritt_nr = z.Schritt[s]
		z.flur_leute[0].werde_wuetend()
		z.flur_leute[0].global_position = f.global_position + f.vorn() * 1.2
		var ziel: Vector3 = z.wegziel()
		lauf.pruefe(ziel.is_finite(), "%s hat eine Marke" % s)
		lauf.pruefe(ziel.distance_to(z.flur_leute[0].global_position) > 2.5, "%s: Sie zeigt nicht auf den Roadie" % s)
		var text: String = z.aufgabe()
		lauf.pruefe(not text.is_empty() and (not texte.has(text) or s in ["LAGER"]), "%s hat einen eigenen Zieltext: %s" % [s, text])
		texte[text] = true
	lauf.pruefe(z.wegziel().distance_to(z.treppe.global_position) < 1.0, "Zuletzt zeigt sie auf die Treppe")
	z.schritt_nr = z.Schritt.TUER
	z.garderobe.oeffne()
	h.lage = Holger.Lage.GARDEROBE
	h.global_position = Vector3(13, 0, 12.5)
	f.global_position = Vector3(16, 0.02, 7)
	z.set_physics_process(true)
	await Arena.warte(lauf, 0.3)
	lauf.pruefe(z.anzeige._boss == h and z.anzeige._boss_feld.visible and z.anzeige._boss_name.text == "Holger", "Holger hat eine Lebensleiste")
	h.leben = 60.0
	await Arena.warte(lauf, 0.1)
	lauf.pruefe(absf(z.anzeige._boss_leiste._wert - 0.5) < 0.05, "Sie zeigt sein Leben: %.2f" % z.anzeige._boss_leiste._wert)
	h.lage = Holger.Lage.LAGER
	h.nimm_treffer(Treffer.neu(f, "leicht", 999.0))
	await Arena.warte(lauf, 0.1)
	lauf.pruefe(h.liegt and not z.anzeige._boss_feld.visible, "Liegt er, ist sie weg")
	await Zonenlauf.weg(z, lauf)


## Die Krawatte sagt beim ersten Weglaufen, was zu tun ist
func test_krawatte_nennt_holger() -> void:
	var z := await Zonenlauf.neu(lauf, 3)
	lauf.pruefe("Holger um" in Texte.text("hinweis.holger") and "Bändchen" in Texte.text("hinweis.holger"), Texte.text("hinweis.holger"))
	_hau(z.holger, 5.0)
	await Arena.warte(lauf, 0.1)
	_hau(z.holger, 5.0)
	await Arena.warte(lauf, 0.1)
	var kennt: Array = z.krawatte._wartend.map(func(w: Dictionary) -> String: return w.name) + Spiel.stand.dauerhaft.hinweise
	lauf.pruefe("holger" in kennt, "Der Hinweis kommt: %s" % [kennt])
	await Zonenlauf.weg(z, lauf)


## L-BACK-02: In der Raucherpause ist er friedlich, gibt eine Zigarette ab und hört sich das Lied an. Danach kämpft er weiter.
func test_raucherpause() -> void:
	var z := await Zonenlauf.neu(lauf, 3)
	var f := Spiel.fistus
	for r: Kaempfer in lauf.get_nodes_in_group("figuren"):
		if r is Roadie and r != z.flur_leute[0]:
			r.mach_feierabend()
	var r: Roadie = z.flur_leute[0]
	z.holger.set_physics_process(false)
	z.set_physics_process(false)
	f.schutz_zeit = 999.0
	r.werde_wuetend()
	await _stelle(Vector3(15, 0.02, 0.5))
	r.global_position = f.global_position + f.vorn() * 1.6
	r._mache_pause()
	lauf.pruefe(r.raucht > 0.0 and not r.wuetend and r.ist_offen(), "Er raucht und ist nicht mehr wütend")
	await Arena.warte(lauf, 0.1)
	r.werde_wuetend()
	r.beleidigt()
	lauf.pruefe(not r.wuetend, "Nichts bringt ihn aus der Ruhe")
	lauf.pruefe(f.anquatschen._zuhoerer(3.0) == r, "Er hört zu")
	var was := []
	f.anquatschen.geschnorrt.connect(func(wer: Kaempfer, w: String) -> void: was.append([wer, w]))
	r.raucht = 0.6
	await Arena.tippe(lauf, "schnorren")
	await Arena.warte(lauf, 2.0)
	lauf.pruefe(was.size() == 1 and was[0][0] == r, "Schnorren mit der Taste kommt an, auch wenn die Pause fast um ist: %s" % [was])
	r.raucht = 5.0
	var ja := range(300).filter(func(_i: int) -> bool: return f.anquatschen.bettle(r, "") == "zigarette").size()
	lauf.pruefe(ja > 85 and ja < 155, "In 40 %% gibt er eine: %d von 300" % ja)
	lauf.pruefe(f.anquatschen.spiele_vor(r), "Beim Lied lacht er")
	r.raucht = 0.05
	await _bis(func() -> bool: return r.wuetend, 1.0)
	lauf.pruefe(r.wuetend, "Nach der Pause kämpft er weiter")
	await Zonenlauf.weg(z, lauf)


## Nie zwei gleiche in der Zone, auch nicht mit Nachschub, Liegenden und Heimgehern
func test_keine_doppelgaenger() -> void:
	lauf.pruefe(Roadie.MODELLE.size() >= 8, "Mindestens acht verschiedene: %d" % Roadie.MODELLE.size())
	var gleich := 0
	var hoechstens := 0
	var gesehen := {}
	var z := await _im_lager()
	Spiel.fistus.schutz_zeit = 9999.0
	var alle: Array[Roadie] = []
	for schritt in 60:
		var da := {}
		alle.clear()
		for r: Kaempfer in lauf.get_nodes_in_group("figuren"):
			if r is Roadie:
				alle.append(r)
				gleich += 1 if da.has(r.aussehen) else 0
				da[r.aussehen] = true
				gesehen[r.aussehen] = true
		hoechstens = maxi(hoechstens, alle.size())
		if schritt % 10 == 5:
			for r in alle:
				if not r.liegt and Spiel.zufall.randf() < 0.6:
					_hau(r, 999.0)
			z._ruft = 0.0
		await Arena.warte(lauf, 0.5)
	lauf.pruefe(gleich == 0, "Nie doppelt: %d-mal" % gleich)
	lauf.pruefe(hoechstens >= 10 and hoechstens <= Roadie.MODELLE.size(), "Höchstens %d zugleich" % hoechstens)
	lauf.pruefe(gesehen.size() == Roadie.MODELLE.size(), "Alle kommen dran: %d" % gesehen.size())
	# Sind alle da, kommt keiner. Geht einer, wird sein Aussehen frei
	while true:
		var r: Roadie = z._roadie(Vector3(25, 0, 0), 0)
		if r == null:
			break
	lauf.pruefe(Roadie.freies_aussehen(lauf) == "", "Sind alle da, ist keines frei")
	var weg: Roadie = lauf.get_nodes_in_group("figuren").filter(func(k: Kaempfer) -> bool: return k is Roadie)[0]
	var seins := weg.aussehen
	weg.queue_free()
	await lauf.process_frame
	await lauf.process_frame
	lauf.pruefe(Roadie.freies_aussehen(lauf) == seins, "Wer geht, macht seines frei")
	await Zonenlauf.weg(z, lauf)


## Der schlimmste Fall: alle umhauen, 60 s trödeln, die Aufgestandenen wieder umhauen, in jedem Schritt zweimal. Es geht immer weiter.
func test_troedeln_und_alle_umhauen() -> void:
	var z := await Zonenlauf.neu(lauf, 3)
	var f := Spiel.fistus
	var h: Holger = z.holger
	f.schutz_zeit = 99999.0
	await _stelle(Vector3(11.5, 0.02, 0.9))
	lauf.pruefe(z.schritt_nr == z.Schritt.FLUR, "Holger ist entdeckt")
	await _raeume_auf(2)
	lauf.pruefe(z.schritt_nr == z.Schritt.TUER and h.lage == Holger.Lage.GARDEROBE, "Holger wartet in der Garderobe")
	lauf.pruefe(z.wegziel().is_finite(), "Die Marke zeigt hin")
	if not z.garderobe.offen:
		z.garderobe.benutze(f)
	await _stelle(Vector3(16, 0.02, 6.6))
	await Arena.warte(lauf, 0.2)
	await _raeume_auf(3)
	lauf.pruefe(z.schritt_nr == z.Schritt.LAGER and z.lager.offen, "Ohne einen Schlag gegen Holger geht das Lager auf")
	await _bis(func() -> bool: return h.lage == Holger.Lage.LAGER, 10.0)
	await _stelle(Vector3(31, 0.02, 0))
	await _raeume_auf(3)
	lauf.pruefe(h.ausser_puste and h.rufe_uebrig() == 0, "Nach drei Rufen ist Schluss")
	lauf.pruefe(not lauf.get_nodes_in_group("figuren").any(func(k: Kaempfer) -> bool: return k is Roadie and k.im_dienst()), "Kein Roadie kämpft mehr")
	# Hinterher und schlagen: Zu Fuß ist er jetzt einzuholen
	var zeit := 0.0
	while not h.liegt and zeit < 60.0:
		var weg := h.global_position - f.global_position
		weg.y = 0
		if weg.length() > 1.2:
			f.global_position += weg.normalized() * Werte.zahl("fistus", "bewegung.gehen") / 60.0
		elif Engine.get_physics_frames() % 40 == 0:
			_hau(h, 8.0)
		zeit += 1.0 / 60.0
		await lauf.physics_frame
	lauf.pruefe(h.liegt and z.treppe.aktiv, "Zu Fuß eingeholt und umgehauen nach %.0f s" % zeit)
	await Zonenlauf.weg(z, lauf)


## Alle umhauen, 60 s warten und von vorn
func _raeume_auf(runden: int) -> void:
	for i in runden:
		for k: Kaempfer in lauf.get_nodes_in_group("figuren"):
			if k is Roadie and not k.liegt and (k.wuetend or k.raucht > 0.0 or k.besiegt):
				_hau(k, 999.0)
		for n in 6:
			await Arena.warte(lauf, 10.0)


## L-BACK-01, Grundriss: Alle Räume liegen auf einem Wegenetz, die drei Kampfplätze haben 8 × 8 m und zwei Ausgänge
func test_grundriss() -> void:
	var z := await Zonenlauf.neu(lauf, 3)
	var karte := z.get_world_3d().navigation_map
	var flaeche := 0.0
	for name_: String in BackstagePlan.RAEUME:
		var r: Dictionary = BackstagePlan.RAEUME[name_]
		flaeche += r.flaeche.get_area()
		var ziel := Vector3(r.flaeche.get_center().x, BackstagePlan.boden(name_), r.flaeche.get_center().y)
		if name_ in ["automat", "kueche", "gang_treppe"]:
			ziel = {"automat": Vector3(4, 0, -1.7), "kueche": Vector3(6, 0, 3.4), "gang_treppe": Vector3(29.5, 2.8, -11)}[name_]
		var weg := NavigationServer3D.map_get_path(karte, z.start, ziel, true)
		lauf.pruefe(weg.size() > 0 and weg[-1].distance_to(ziel) < 0.9, "%s ist zu erreichen: endet bei %s" % [name_, weg[-1] if weg.size() > 0 else "nichts"])
		lauf.pruefe(z.bau.riss.raum_bei(ziel) == "raum." + name_ or name_ == "gang_treppe", "%s steht auf der Karte" % name_)
		lauf.pruefe(Texte.gibt_es("raum." + name_), "%s hat einen Namen" % name_)
	lauf.pruefe(flaeche >= 1.5 * 244.0, "Mindestens 1,5-mal so groß wie vorher: %.0f m²" % flaeche)
	var raum := z.get_world_3d().direct_space_state
	for k: Array in [["kreuzung", Rect2(12, -4, 8, 8)], ["garderobe", Rect2(12, 6, 8, 8)], ["lager", Rect2(31, -5.2, 8.6, 8.8)]]:
		var form := BoxShape3D.new()
		form.size = Vector3(k[1].size.x - 0.1, 1.6, k[1].size.y - 0.1)
		var frage := PhysicsShapeQueryParameters3D.new()
		frage.shape = form
		frage.collision_mask = Kaempfer.EBENE_WELT
		frage.transform.origin = Vector3(k[1].get_center().x, 1.0, k[1].get_center().y)
		lauf.pruefe(raum.intersect_shape(frage).is_empty(), "%s ist in der Mitte frei" % k[0])
		var aus := BackstagePlan.TUEREN.filter(func(t: Dictionary) -> bool: return k[0] in [t.a, t.b] and not "rampe" in [t.a, t.b]).size()
		lauf.pruefe(aus >= 2, "%s hat %d Ausgänge" % [k[0], aus])
	for oben: Vector3 in [Vector3(35.5, 2.8, -7.2), Vector3(30, 2.8, -9)]:
		var weg := NavigationServer3D.map_get_path(karte, Vector3(35, 0, 0), oben, true)
		lauf.pruefe(weg.size() > 0 and weg[-1].distance_to(oben) < 0.6, "Vom Lager geht es hinauf nach %s" % oben)
	await Zonenlauf.weg(z, lauf)


## Verschlossen sind nur die drei Lagertüren, und jede sagt warum. Alle anderen gehen mit E auf.
func test_tueren() -> void:
	var z := await Zonenlauf.neu(lauf, 3)
	var gruende := {}
	for n: String in z.tueren:
		var t: Tuer = z.tueren[n]
		if n in z.LAGERTUEREN:
			gruende[t.grund] = true
			lauf.pruefe(t.verschlossen and not t.grund.is_empty(), "%s ist zu: %s" % [n, t.grund])
		else:
			t.benutze(Spiel.fistus)
			lauf.pruefe(t.offen, "%s geht mit E auf" % n)
	lauf.pruefe(gruende.size() == 3, "Drei verschiedene Gründe")
	z.oeffne_lager()
	lauf.pruefe(z.LAGERTUEREN.all(func(n: String) -> bool: return z.tueren[n].offen), "Danach sind alle offen")
	await Zonenlauf.weg(z, lauf)


## Beim Eintreten geht der Vorhang auf, Fistus steigt hinauf und kann nichts mehr tun. Hineinlaufen reicht auch.
func test_buehneneingang() -> void:
	await _vorhang_gesperrt()
	for wie: String in ["benutzen", "laufen"]:
		var z := await Zonenlauf.neu(lauf, 3)
		var f := Spiel.fistus
		z.schritt_nr = z.Schritt.TREPPE
		var e: Buehneneingang = z.treppe
		e.aktiv = true
		if wie == "benutzen":
			f.global_position = Vector3(38.8, 0.02, 2.2)
			await Arena.warte(lauf, 0.2)
			lauf.pruefe(e._geht < 0.0 and e._zug < Buehneneingang.ZU, "Frei: Der Vorhang geht ein Stück auf")
			e.benutze(f)
		else:
			f.global_position = Vector3(41.7, 0.77, 2.5)
			await Arena.warte(lauf, 0.3)
			lauf.pruefe(e._geht < 0.0 and not is_instance_valid(e._sperre), "Frei: Hinter dem Vorhang steht das Gitter offen")
			f.global_position = Vector3(42.4, 0.77, 2.5)
		await Arena.warte(lauf, 0.3)
		lauf.pruefe(e._geht > 0.0 and not f.kann_steuern() and e.hinweis(f) == "", "%s: Er geht hinein" % wie)
		# Der Szenenwechsel gehört nicht in diesen Test
		z._verlaesst = true
		await Arena.warte(lauf, 1.6)
		lauf.pruefe(f.global_position.y > 0.6 and f.global_position.x > 40.8, "%s: Er ist oben: %s" % [wie, f.global_position.snappedf(0.01)])
		lauf.pruefe(e._zug < 0.3 and e._weiss.color.a > 0.1, "%s: Der Vorhang ist auf, es wird hell" % wie)
		await Zonenlauf.weg(z, lauf)


## Vor der Freigabe: durch den Stoff geht es, am Gitter ist Schluss, und zurück kommt man immer
func _vorhang_gesperrt() -> void:
	var z := await Zonenlauf.neu(lauf, 3)
	var f := Spiel.fistus
	z.schritt_nr = z.Schritt.LAGER
	z.holger.lage = Holger.Lage.LAGER
	for k: Node in lauf.get_nodes_in_group("figuren"):
		if k != f:
			k.process_mode = Node.PROCESS_MODE_DISABLED
	var e: Buehneneingang = z.treppe
	e.aktiv = false
	for seite: float in [-0.9, 0.0, 1.0]:
		f.global_position = Vector3(40.2, 0.77, 2.5 + seite)
		f.rotation.y = -PI / 2.0
		f.velocity = Vector3.ZERO
		await Arena.warte(lauf, 0.3)
		lauf.pruefe(not e._pfeile.any(func(n: Node3D) -> bool: return n.visible) and not e._schrift.visible and e._licht.light_energy < 0.4, "Gesperrt: keine Pfeile, schwaches Licht")
		var steckt := 0
		Input.action_press("vor")
		for i in 150:
			await lauf.physics_frame
			steckt += int(_im_stoff(e, f))
		lauf.pruefe(e._geht < 0.0 and f.global_position.x > 41.9 and f.global_position.x < 42.9, "Gesperrt: Er kommt durch den Vorhang bis ans Gitter: %s" % f.global_position.snappedf(0.01))
		lauf.pruefe(e._durchblick != null and e._drin > 0.9, "Dahinter ist die Bühne da, Licht und Musik sind offen")
		var hand := func() -> Vector3:
			var udo: Figur = e._durchblick.get_children().filter(func(n: Node) -> bool: return n is Figur)[0]
			return e._durchblick.to_local(udo.skelett.to_global(udo.skelett.get_bone_global_pose(udo.skelett.find_bone("Hips")).origin))
		var orte := []
		for i in 4:
			orte.append(hand.call())
			await Arena.warte(lauf, 0.17)
		lauf.pruefe(range(1, 4).any(func(i: int) -> bool: return orte[i].distance_to(orte[0]) > 0.01), "Udo legt auf und steht nicht starr: %s" % [orte])
		lauf.pruefe(z._im_raum(z.LAGER) and BackstagePlan.raum_bei(f.global_position) == "lager", "Er zählt noch als im Lager")
		f.rotation.y = PI / 2.0
		for i in 170:
			await lauf.physics_frame
			steckt += int(_im_stoff(e, f))
		Input.action_release("vor")
		lauf.pruefe(f.global_position.x < 40.3, "Zurück in den Raum geht es immer: %s" % f.global_position.snappedf(0.01))
		lauf.pruefe(steckt == 0, "Nie steckt er im Stoff (Seite %.1f, %d Bilder)" % [seite, steckt])
	f.global_position = Vector3(30.5, 0.02, 0)
	await Arena.warte(lauf, 1.5)
	lauf.pruefe(e._durchblick == null and e._drin < 0.05, "Weit weg ist der Durchblick wieder entladen")
	await Zonenlauf.weg(z, lauf)


## Hängt eine Falte im Gesicht?
func _im_stoff(e: Buehneneingang, f: Node3D) -> bool:
	var o := e._lokal(f.global_position)
	if absf(o.z - Buehneneingang.STOFF) > 0.12:
		return false
	# Ohne Grafik merkt sich MultiMesh keine Lagen, deshalb zählt die Liste des Vorhangs
	for x in e._faltenorte:
		if absf(x - o.x) < 0.17:
			return true
	return false
