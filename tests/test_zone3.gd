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
	await _stelle(Vector3(5.6, 0.02, 0.9))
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
	await _stelle(Vector3(14, 0.02, 2.6))
	lauf.pruefe(z.garderobe_leute.size() == 2 and z.garderobe_leute.all(func(r: Roadie) -> bool: return r.wuetend), "Beide Roadies greifen an")
	f.schutz_zeit = 99.0
	await Arena.warte(lauf, 6.1)
	lauf.pruefe(z.garderobe_leute.size() == 4, "Nach 6 s kommen zwei weitere")
	lauf.pruefe(z.lager.verschlossen and h.nicht_packbar, "Das Lager ist noch zu, packen geht nicht")
	_hau(h, 41.0)
	await Arena.warte(lauf, 0.05)
	lauf.pruefe(h.lage == Holger.Lage.FLIEHT and z.lager.offen, "40 Leben weg: zweite Flucht, das Lager ist offen")
	lauf.pruefe(await _bis(func() -> bool: return h.lage == Holger.Lage.LAGER, 8.0) and not h.nicht_packbar, "Im Lager lässt er sich packen")
	await _stelle(Vector3(25.5, 0.02, 0))
	lauf.pruefe(z.lager_leute.filter(func(r: Roadie) -> bool: return r.wuetend).size() == 3, "Drei Roadies im Lager")
	z._ruft = 0.0
	await Arena.warte(lauf, 0.05)
	lauf.pruefe(z.lager_leute.size() == 5, "Er ruft zwei neue")
	z._ruft = 0.0
	await Arena.warte(lauf, 0.05)
	lauf.pruefe(z.lager_leute.size() == 5, "Nie mehr als fünf")
	_hau(h, 5.0, true)
	lauf.pruefe(h.betaeubt_zeit > 1.4 and h.ist_offen(), "Ein schwerer Treffer legt ihn 1,5 s lahm")
	lauf.pruefe(z.treppe.hinweis(f) == "", "Die Treppe wartet noch")
	h.nimm_treffer(Treffer.neu(f, "messer", 999.0))
	lauf.pruefe(h.liegt and not h.tot and z.treppe.hinweis(f) != "", "Holger ist K. o., die Treppe ist frei")
	lauf.pruefe(z.lager_leute.all(func(r: Roadie) -> bool: return not r.wuetend and r.feierabend), "Die übrigen geben auf")
	await Zonenlauf.weg(z, lauf)


## Trommel aus der Ferne, Ständer aus der Nähe, nach drei Angriffen Pause
func test_roadie() -> void:
	var z := await Zonenlauf.neu(lauf, 3)
	var f := Spiel.fistus
	var r: Roadie = z.flur_leute[0]
	z.flur_leute[1].mach_feierabend()
	z.holger.global_position = Vector3(23, 0, 0)
	r.global_position = Vector3(16, 0, -0.6)
	f.global_position = Vector3(21.5, 0.02, -0.6)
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
		if s is Vorrat.Stueck and s.global_position.z < -3.0 and s.global_position.x < 13.0:
			zahl[s.sache.art] = zahl.get(s.sache.art, 0) + 1
	lauf.pruefe(zahl == {"tuetchen": 4, "pille": 4, "pilz": 3, "joint": 2, "schnaps": 2}, "Alles da: %s" % zahl)
	z.vip.benutze(Spiel.fistus)
	lauf.pruefe(z.vip.offen, "Der VIP-Raum ist freiwillig offen")
	await Zonenlauf.weg(z, lauf)
