extends RefCounted
## Udo-Double (L-BACK-03): drei Fundstücke, Tarnung, Befehle, Durchsage, Auffliegen, und ohne Verkleidung bleibt alles wie zuvor

const UDO := ["peruecke", "sonnenbrille", "udo_shirt"]

var lauf: SceneTree


func _bis(frage: Callable, sekunden: float) -> bool:
	for i in int(sekunden * 60.0):
		if frage.call():
			return true
		await lauf.physics_frame
	return frage.call()


func _udo(z: Zone) -> void:
	Spiel.stand.kleidung.assign(UDO)
	z.tarnung._setze("")
	Aussehen.wende_an(Spiel.fistus.figur, -1, Spiel.stand.kleidung, true)
	await Arena.warte(lauf, 0.05)


## Zone 3 mit einem fertigen Udo am Eingang
func _als_udo() -> Zone:
	var z := await Zonenlauf.neu(lauf, 3)
	await _udo(z)
	return z


## Holger steht still und löst nichts aus, hier geht es nur um die anderen
func _ohne_holger(z: Zone) -> void:
	z.holger.process_mode = Node.PROCESS_MODE_DISABLED
	z.schritt_nr = z.Schritt.TREPPE


func _stelle(ort: Vector3, blick := Vector3.INF) -> void:
	var f := Spiel.fistus
	f.global_position = ort + Vector3.UP * 0.02
	f.velocity = Vector3.ZERO
	await Arena.warte(lauf, 0.05)
	if blick != Vector3.INF:
		f.schaue_an(blick)
		f._process(0.0)
		await Arena.warte(lauf, 0.12)


func _hau(k: Kaempfer, schaden: float, schwer := false) -> void:
	var t := Treffer.neu(Spiel.fistus, "tritt" if schwer else "leicht", schaden)
	t.schwer = schwer
	k.nimm_treffer(t)


func _roadies() -> Array:
	return lauf.get_nodes_in_group("figuren").filter(func(k: Node) -> bool: return k is Roadie)


func _wilde() -> int:
	return _roadies().filter(func(r: Roadie) -> bool: return r.wuetend).size()


# --- Fundstücke -------------------------------------------------------------

## Alles ist vor Holger zu Fuß erreichbar und zu greifen, das Shirt von beiden Seiten
func test_fundstuecke() -> void:
	var z := await Zonenlauf.neu(lauf, 3)
	var f := Spiel.fistus
	_ohne_holger(z)
	var karte := z.get_world_3d().navigation_map
	lauf.pruefe(Spiel.stand.kleidung.is_empty() and z.find_children("Fund_*", "", true, false).size() == 3, "Drei Fundstücke, er trägt noch nichts")
	# Der Kabelboden hängt an der Treppe, deshalb dort oben gemessen
	for p: Array in [["Fund_sonnenbrille", Vector3(1.3, 0, -8.05)], ["Fund_peruecke", Vector3(30.2, BackstagePlan.OBEN, -9.0)], ["Fund_udo_shirt", Vector3(10.3, 0, 7.5)], ["Fund_udo_shirt", Vector3(12.1, 0, 7.5)]]:
		var b: Benutzbar = z.find_child(p[0], true, false)
		var weg := NavigationServer3D.map_get_path(karte, Vector3(1, 0, 0), p[1], true)
		if not (p[0] == "Fund_udo_shirt" and p[1].x > 11.0):
			lauf.pruefe(not weg.is_empty() and weg[-1].distance_to(p[1]) < 0.9, "%s: Ein Weg führt hin, er endet bei %s" % [p[0], weg[-1] if not weg.is_empty() else "nichts"])
		await _stelle(p[1], b.griffpunkt())
		lauf.pruefe(f.haende.ziel == b and not f.haende.wort.is_empty(), "%s ist von %s aus zu greifen: %s" % [p[0], p[1], f.haende.ziel])
	for n: String in ["sonnenbrille", "peruecke", "udo_shirt"]:
		lauf.pruefe(Tarnung.zustand() == "", "Zwei Teile tarnen nicht")
		var b: Benutzbar = z.find_child("Fund_" + n, true, false)
		await _stelle({"sonnenbrille": Vector3(1.3, 0, -8.05), "peruecke": Vector3(30.2, BackstagePlan.OBEN, -9.0), "udo_shirt": Vector3(10.3, 0, 7.5)}[n], b.griffpunkt())
		await Arena.tippe(lauf, "benutzen")
		await Arena.warte(lauf, 1.0)
		lauf.pruefe(n in Spiel.stand.kleidung and not b.aktiv and not b.netz.visible, n + " sitzt und hängt nicht mehr dort")
	lauf.pruefe(Tarnung.gilt(), "Mit dem dritten Teil ist er Udo")
	lauf.pruefe(Spiel.stand.merker.get("double_signiert", false), "Das Shirt trägt ein Autogramm")
	# Verliert er ein Teil, hängt es wieder da
	Aussehen.ziehe_an("hut")
	await Arena.warte(lauf, 0.1)
	lauf.pruefe(z.find_child("Fund_peruecke", true, false).aktiv and Tarnung.zustand() == "auf", "Mit Hut statt Perücke ist er aufgeflogen, sie liegt wieder oben")
	await Zonenlauf.weg(z, lauf)


func test_zettel() -> void:
	var z := await Zonenlauf.neu(lauf, 3)
	lauf.pruefe(not Tarnung.gesucht() and not z.anzeige.hilfen.tarnung.visible, "Ohne Zettel weiß er von nichts")
	await _stelle(Vector3(2.75, 0, 0.0), BackstageDouble.ZETTEL)
	lauf.pruefe(await _bis(func() -> bool: return Tarnung.gesucht(), 1.0), "Aus der Nähe liest er den Zettel")
	await Arena.warte(lauf, 0.1)
	lauf.pruefe(z.anzeige.hilfen.tarnung.text == Texte.alle("anzeige.double")[0], "Die Nebenaufgabe steht unter der Aufgabe")
	await Zonenlauf.weg(z, lauf)


## In jeder Reihenfolge macht erst das dritte Teil den Udo
func test_reihenfolge() -> void:
	var z := await Zonenlauf.neu(lauf, 3)
	_ohne_holger(z)
	for o: Array in [[0, 1, 2], [0, 2, 1], [1, 0, 2], [1, 2, 0], [2, 0, 1], [2, 1, 0]]:
		Spiel.stand.kleidung.clear()
		z.tarnung._setze("")
		for i in 3:
			lauf.pruefe(not Tarnung.gilt(), "%s: %d Teile tarnen nicht" % [o, i])
			Spiel.stand.kleidung.append(UDO[o[i]])
			await Arena.warte(lauf, 0.05)
		lauf.pruefe(Tarnung.gilt(), "%s: das dritte schon" % [o])
	lauf.pruefe(Spiel.stand.statistik.get("hochstapelei", 0) <= 1, "Die Schandtat zählt einmal")
	await Zonenlauf.weg(z, lauf)


## Mitten in der Prügelei glaubt es keiner, erst nach dem Blick in den Spiegel
func test_im_kampf_verkleidet() -> void:
	var z := await Zonenlauf.neu(lauf, 3)
	_ohne_holger(z)
	var r: Roadie = z.flur_leute[0]
	await _stelle(Vector3(12.5, 0, 0))
	r.werde_wuetend()
	await _udo(z)
	lauf.pruefe(Tarnung.zustand() == "auf" and r.wuetend, "Ein Wütender in der Nähe lässt sich nicht täuschen")
	for k: Roadie in _roadies():
		k.mach_feierabend()
	await _richte(z)
	lauf.pruefe(Tarnung.gilt(), "Vor dem Spiegel rückt er sie zurecht")
	await Zonenlauf.weg(z, lauf)


func _richte(z: Zone) -> void:
	var s: Spiegel = z.find_child("Rasierspiegel", true, false)
	await _stelle(Vector3(9.6, 0, 4.65), s.global_position)
	await Arena.warte(lauf, 0.2)
	lauf.pruefe(Spiel.fistus.haende.ziel == s._richten, "Am Rasierspiegel steht „Perücke richten“: %s" % Spiel.fistus.haende.ziel)
	await Arena.tippe(lauf, "benutzen", 0.5)
	await Arena.warte(lauf, 0.3)
	lauf.pruefe(not Tarnung.gilt(), "Kurz drücken reicht nicht")
	await Arena.tippe(lauf, "benutzen", 2.4)


# --- Roadies ----------------------------------------------------------------

## Flur, Kreuzung und Garderobe: 60 Sekunden im Blick aller Roadies
func test_keiner_greift_an() -> void:
	var z := await _als_udo()
	Spiel.koerper.pegel = 50.0
	_ohne_holger(z)
	var gruesse := []
	Ereignisse.sprechblase.connect(func(wer: Node3D, text: String, _d: float) -> void:
		if wer is Roadie and text in Texte.alle("double.roadie_gruss"):
			gruesse.append(wer))
	for r: Roadie in z.flur_leute + z.garderobe_leute:
		r.wachsam = true
	for o: Vector3 in [Vector3(5, 0, 0), Vector3(14, 0, -1), Vector3(16.5, 0, 0.5), Vector3(16, 0, 8)]:
		await _stelle(o)
		for r: Roadie in z.flur_leute + z.garderobe_leute:
			r.schaue_zu(o, 99.0)
			r.werde_wuetend()
		await Arena.warte(lauf, 15.0)
		lauf.pruefe(_wilde() == 0 and Tarnung.gilt(), "Bei %s wird in 15 s keiner wütend" % o)
	lauf.pruefe(gruesse.size() >= 2 and gruesse.size() <= 4, "Jeder grüßt höchstens einmal: %d Grüße" % gruesse.size())
	await Zonenlauf.weg(z, lauf)


func test_befehle() -> void:
	var z := await _als_udo()
	_ohne_holger(z)
	var f := Spiel.fistus
	var a: Roadie = z.flur_leute[0]
	var b: Roadie = z.flur_leute[1]
	await _stelle(a.global_position + Vector3(-1.6, 0, 0), a.griffpunkt())
	lauf.pruefe(f.haende.ziel == a and f.haende.wort == Texte.text("wort.double_befehl"), "Am Roadie steht „Herumkommandieren“: %s" % f.haende.wort)
	await Arena.tippe(lauf, "benutzen")
	var wahl := Dreierwahl.offene()
	lauf.pruefe(wahl != null and wahl.gesperrt.is_empty(), "Die Auswahl ist offen, alle drei gehen")
	await Arena.warte(lauf, 0.3)
	await Arena.tippe(lauf, "benutzen")
	await Arena.warte(lauf, 0.05)
	lauf.pruefe(Dreierwahl.offene() == null, "Zweites Benutzen schließt sie")
	# Pause
	await _stelle(a.global_position + Vector3(-1.6, 0, 0), a.griffpunkt())
	await Arena.tippe(lauf, "benutzen")
	await Arena.warte(lauf, 0.1)
	await Arena.tippe(lauf, "antwort_1")
	lauf.pruefe(a.macht_pause and not a.im_dienst() and Dreierwahl.offene() == null, "Antwort 1: Er macht Pause")
	# Für „Hau den da" braucht es einen zweiten
	b.global_position = Vector3(30, 0, -5)
	for r: Roadie in _roadies():
		if r != a and r.abstand(a) < 12.0:
			r.global_position = Vector3(36, 0, 5)
	z.tarnung.kommandiere(a)
	lauf.pruefe(Dreierwahl.offene().gesperrt.has(2), "Ohne zweiten Roadie ist „Hau den da“ gesperrt")
	await Arena.tippe(lauf, "antwort_3")
	lauf.pruefe(Dreierwahl.offene() != null and a.befehl.is_empty(), "Die gesperrte Zeile tut nichts")
	Dreierwahl.offene().queue_free()
	# Stulle
	z.tarnung.kommandiere(a)
	await Arena.tippe(lauf, "antwort_2")
	lauf.pruefe(a.befehl == "stulle" and not a.im_dienst(), "Antwort 2: Er geht")
	await _stelle(Vector3(1, 0, 0), Vector3(0, 1.6, 0))
	lauf.pruefe(await _bis(func() -> bool: return a.befehl == "fort", 20.0), "In der Küche ist er weg")
	lauf.pruefe(not a.visible and a.collision_layer == 0, "Unsichtbar und niemandem im Weg")
	Spiel.hand = null
	lauf.pruefe(await _bis(func() -> bool: return Spiel.hand != null, 60.0), "Nach 45 s bringt er etwas")
	lauf.pruefe(Spiel.hand != null and Spiel.hand.art == "flasche_braun" and a.visible and a.befehl.is_empty(), "Stulle war aus, es ist ein Bier")
	# Duell
	a.global_position = Vector3(15, 0, 0)
	b.global_position = Vector3(18, 0, 0)
	await _stelle(Vector3(12.5, 0, 0))
	z.tarnung.kommandiere(a)
	await Arena.tippe(lauf, "antwort_3")
	lauf.pruefe(a.befehl == "duell" and b.befehl == "duell", "Antwort 3: Die zwei hauen sich")
	await Arena.warte(lauf, 4.0)
	lauf.pruefe(a.abstand(b) < 1.6, "Sie stehen voreinander: %.1f m" % a.abstand(b))
	var nr_a := a.get_instance_id()
	var nr_b := b.get_instance_id()
	lauf.pruefe(await _bis(func() -> bool: return not is_instance_id_valid(nr_a) or instance_from_id(nr_a).geht, 10.0), "Nach 8 s ist Schluss")
	lauf.pruefe(not (is_instance_valid(a) and a.tot) and not (is_instance_valid(b) and b.tot) and Tarnung.gilt(), "Keiner stirbt, und er ist noch immer Udo")
	lauf.pruefe(await _bis(func() -> bool: return not is_instance_id_valid(nr_a) and not is_instance_id_valid(nr_b), 40.0), "Beide gehen nach Hause")
	await Zonenlauf.weg(z, lauf)


func test_auswahl_schliesst() -> void:
	var z := await _als_udo()
	_ohne_holger(z)
	var a: Roadie = z.flur_leute[0]
	for wie: String in ["weit weg", "Treffer", "Zeit", "aufgeflogen"]:
		await _udo(z)
		await _stelle(a.global_position + Vector3(-1.6, 0, 0))
		z.tarnung.kommandiere(a)
		await Arena.warte(lauf, 0.1)
		lauf.pruefe(Dreierwahl.offene() != null, wie + ": erst offen")
		match wie:
			"weit weg": await _stelle(Vector3(9, 0, 0))
			"Treffer": Spiel.koerper.nimm_schaden(4.0)
			"Zeit": await Arena.warte(lauf, 8.0)
			"aufgeflogen": z.tarnung.fliege_auf("treffer")
		await Arena.warte(lauf, 0.1)
		lauf.pruefe(Dreierwahl.offene() == null, wie + ": dann zu")
	await Zonenlauf.weg(z, lauf)


func test_umbelegte_tasten() -> void:
	var z := await _als_udo()
	_ohne_holger(z)
	var a: Roadie = z.flur_leute[0]
	await _stelle(a.global_position + Vector3(-1.6, 0, 0))
	Einstellungen.setze_taste("antwort_1", KEY_J)
	z.tarnung.kommandiere(a)
	await Arena.warte(lauf, 0.1)
	var zeilen := Dreierwahl.offene().find_children("*", "Label", true, false)
	lauf.pruefe(zeilen.any(func(l: Tastentext) -> bool: return "J" in l.lesbar() and Texte.alle("wahl.befehl")[1] in l.lesbar()), "Die neue Taste steht in der Auswahl")
	var e := InputEventKey.new()
	e.physical_keycode = KEY_J
	e.pressed = true
	Input.parse_input_event(e)
	await Arena.warte(lauf, 0.1)
	e = e.duplicate()
	e.pressed = false
	Input.parse_input_event(e)
	lauf.pruefe(a.macht_pause, "Und sie wirkt")
	Einstellungen.standard_tasten()
	await Zonenlauf.weg(z, lauf)


# --- Auffliegen -------------------------------------------------------------

func test_was_ihn_verraet() -> void:
	var z := await _als_udo()
	var f := Spiel.fistus
	var k := Spiel.koerper
	_ohne_holger(z)
	var gruende := []
	z.tarnung.aufgeflogen.connect(func(g: String) -> void: gruende.append(g))
	var a: Roadie = z.flur_leute[0]
	var wege := {
		"treffer": func() -> void: _hau(a, 1.0),
		"amok": func() -> void: f.raserei_zeit = 0.3,
		"pinkeln": func() -> void: Ereignisse.schandtat.emit("anpinkeln", f.global_position, a),
		"hose": func() -> void: Ereignisse.schandtat.emit("hose", f.global_position, null),
		"kotzen": func() -> void: f.rausch.beginne_kotzen(false),
		"teil": func() -> void: Spiel.stand.kleidung.erase("sonnenbrille"),
		"filmriss": func() -> void: Ereignisse.schandtat.emit("blackout", f.global_position, null),
	}
	for g: String in wege:
		await _stelle(Vector3(6, 0, 0))
		for r: Roadie in _roadies():
			r.beruhige_dich()
			r.wachsam = false
		await _udo(z)
		lauf.pruefe(Tarnung.gilt(), g + ": vorher Udo")
		gruende.clear()
		wege[g].call()
		await Arena.warte(lauf, 0.2)
		f.raserei_zeit = 0.0
		lauf.pruefe(gruende == [g] and Tarnung.zustand() == "auf", "%s lässt ihn auffliegen: %s" % [g, gruende])
		await _bis(func() -> bool: return f.kann_steuern() and not f.rausch.kotzt(), 8.0)
	# Strahl auf den Boden
	for r: Roadie in _roadies():
		r.beruhige_dich()
		r.wachsam = false
	await _stelle(Vector3(6, 0, 0), Vector3(3, 0, 0))
	await _udo(z)
	k.drang = 60.0
	gruende.clear()
	Input.action_press("pinkeln")
	await Arena.warte(lauf, 1.0)
	Input.action_release("pinkeln")
	lauf.pruefe(gruende == ["pinkeln"], "Ein Strahl auf den Boden auch: %s" % [gruende])
	await Arena.warte(lauf, 1.5)
	for r: Roadie in _roadies():
		r.beruhige_dich()
		r.wachsam = false
	# Was er sich als Udo leisten darf
	await _udo(z)
	gruende.clear()
	for art: String in ["beleidigen", "schnorren", "zerstoeren", "klauen", "klo"]:
		Ereignisse.schandtat.emit(art, f.global_position, null)
	f.unfug.beleidige()
	a.beleidigt()
	a.beklaut("")
	k.pegel = 89.0
	await _bis(func() -> bool:
		k.pegel = 89.0
		k.drang = 20.0
		return not Tarnung.gilt(), 30.0)
	lauf.pruefe(gruende.is_empty() and Tarnung.gilt() and not a.wuetend, "Beleidigen, Schnorren, Möbel, Klauen, Klo und 89 %% Pegel nicht: %s" % [gruende])
	lauf.pruefe(Tarnung.schraege() > 12.0, "Bei 89 %% sitzt sie schief: %.0f Grad" % Tarnung.schraege())
	await _bis(func() -> bool:
		k.pegel = 91.0
		return not Tarnung.gilt(), 6.0)
	lauf.pruefe(gruende == ["pegel"], "91 %% für sechs Sekunden schon: %s" % [gruende])
	k.pegel = 50.0
	await Zonenlauf.weg(z, lauf)


## Wen Holger schon abbekommen hat, den verrät er nach drei Sekunden im Blick
func test_holger_kennt_ihn() -> void:
	var z := await _als_udo()
	z.holger.rotation.y = PI / 2.0
	await _stelle(Vector3(13, 0, -0.5))
	z.schritt_nr = z.Schritt.TREPPE
	await Arena.warte(lauf, 5.0)
	lauf.pruefe(Tarnung.gilt(), "Ohne Vorgeschichte glaubt er es")
	Spiel.stand.merker["holger_kennt"] = true
	lauf.pruefe(await _bis(func() -> bool: return Tarnung.zustand() == "auf", 4.0), "Kennt er ihn, fliegt er auf")
	await Zonenlauf.weg(z, lauf)
	z = await Zonenlauf.neu(lauf, 3)
	lauf.pruefe(not z.holger.kennt_ihn(), "Im neuen Spiel kennt er ihn nicht")
	_hau(z.holger, 1.0)
	lauf.pruefe(z.holger.kennt_ihn(), "Nach dem ersten Treffer schon")
	await Zonenlauf.weg(z, lauf)


# --- Der ganze Weg ----------------------------------------------------------

func _bis_ins_lager(z: Zone) -> void:
	var h: Holger = z.holger
	await _stelle(Vector3(12.0, 0, 0.9))
	lauf.pruefe(await _bis(func() -> bool: return h.lage == Holger.Lage.FLIEHT, 4.0), "Erst die Ausrede, dann rennt er")
	lauf.pruefe(_wilde() == 0, "Im Flur greift keiner an")
	lauf.pruefe(await _bis(func() -> bool: return h.lage == Holger.Lage.GARDEROBE, 8.0), "Er versteckt sich in der Garderobe")
	z.garderobe.oeffne()
	await _stelle(Vector3(16, 0, 6.6))
	await Arena.warte(lauf, 6.5)
	lauf.pruefe(_wilde() == 0 and z.garderobe_leute.size() == 2, "Keine Verstärkung für Udo")
	await _stelle(h.global_position + Vector3(2.4, 0, -1.5))
	lauf.pruefe(await _bis(func() -> bool: return h.lage == Holger.Lage.FLIEHT, 3.0), "Rückt Udo ihm auf die Pelle, rennt er weiter")
	lauf.pruefe(await _bis(func() -> bool: return h.lage == Holger.Lage.LAGER, 10.0), "Bis ins Lager")
	lauf.pruefe(h.leben == h.leben_max, "Mit vollem Leben: %.0f" % h.leben)


func test_ganzer_weg() -> void:
	var z := await _als_udo()
	var h: Holger = z.holger
	await _bis_ins_lager(z)
	await _stelle(Vector3(33, 0, 0.0))
	var ort := h.global_position
	var gesagt := [0]
	# Die Tipps kennt er schon, sonst wartet die Mahnung, bis die Krawatte mit einem davon fertig ist
	for k: String in Texte._abschnitte:
		if k.begins_with("hinweis."):
			z.krawatte.erledigt(k.trim_prefix("hinweis."))
	Ereignisse.krawatte.connect(func(t: String, _d: float) -> void:
		if t == Texte.text("krawatte.double_lager"):
			gesagt[0] += 1)
	await Arena.warte(lauf, 42.0)
	lauf.pruefe(Tarnung.gilt() and _wilde() == 0 and h.rufe_uebrig() == 3, "40 s lang ruft er niemanden, keiner greift an")
	lauf.pruefe(Kaempfer.weit(h.global_position, ort) < 0.3, "Er steht still und redet")
	lauf.pruefe(gesagt[0] == 1, "Nach 40 s drängelt die Krawatte einmal: %d" % gesagt[0])
	# Der erste Schlag
	await _stelle(h.global_position + Vector3(-1.2, 0, 0))
	_hau(h, 5.0)
	await Arena.warte(lauf, 0.3)
	lauf.pruefe(Tarnung.zustand() == "auf" and h.rufe_uebrig() == 2, "Ein Schlag, und er ruft sofort")
	var meiste := 0
	Spiel.fistus.schutz_zeit = 999.0
	for i in 40:
		await Arena.warte(lauf, 1.0)
		meiste = maxi(meiste, _wilde())
	lauf.pruefe(h.rufe_uebrig() == 0 and h.ausser_puste, "Nach drei Rufen ist Schluss")
	lauf.pruefe(meiste <= 5, "Nie mehr als fünf Angreifer: %d" % meiste)
	h.nimm_treffer(Treffer.neu(Spiel.fistus, "messer", 999.0))
	await Arena.warte(lauf, 0.1)
	lauf.pruefe(h.liegt and z.treppe.hinweis(Spiel.fistus) != "", "Holger liegt, die Treppe ist frei")
	await Zonenlauf.weg(z, lauf)


## Egal wo er auffliegt, danach geht es auf dem alten Weg bis zum Ende
func test_auffliegen_in_jedem_schritt() -> void:
	for s in 5:
		var z := await _als_udo()
		var h: Holger = z.holger
		var f := Spiel.fistus
		f.schutz_zeit = 999.0
		if s >= 1:
			await _stelle(Vector3(11.5, 0, 0.9))
			await _bis(func() -> bool: return z.schritt_nr == z.Schritt.FLUR, 2.0)
		if s >= 2:
			await _bis(func() -> bool: return z.schritt_nr == z.Schritt.TUER, 5.0)
		if s >= 3:
			await _bis(func() -> bool: return h.lage == Holger.Lage.GARDEROBE, 8.0)
			z.garderobe.oeffne()
			await _stelle(Vector3(16, 0, 6.6))
			await Arena.warte(lauf, 0.1)
		if s >= 4:
			_draenge(z)
			await _bis(func() -> bool: return h.lage == Holger.Lage.LAGER, 14.0)
			await _stelle(Vector3(33, 0, 0))
			await Arena.warte(lauf, 0.2)
		lauf.pruefe(z.schritt_nr == s and Tarnung.gilt(), "Schritt %d erreicht, noch Udo: %d" % [s, z.schritt_nr])
		z.tarnung.fliege_auf("treffer")
		for i in 90:
			await Arena.warte(lauf, 1.0)
			f.schutz_zeit = 999.0
			lauf.pruefe(_wilde() <= 5, "Schritt %d: höchstens fünf Angreifer" % s) if _wilde() > 5 else null
			if z.schritt_nr == z.Schritt.TREPPE:
				break
			match z.schritt_nr:
				z.Schritt.ANKUNFT, z.Schritt.FLUR: await _stelle(Vector3(17, 0, 0))
				z.Schritt.TUER:
					if h.lage == Holger.Lage.GARDEROBE:
						z.garderobe.oeffne()
						await _stelle(Vector3(16, 0, 6.6))
				_:
					if h.lage in [Holger.Lage.GARDEROBE, Holger.Lage.LAGER]:
						await _stelle(h.global_position + Vector3(0.9, 0, 0))
						_hau(h, 30.0, true)
		lauf.pruefe(z.schritt_nr == z.Schritt.TREPPE and h.liegt, "Schritt %d: danach kommt er zum Ende" % s)
		await Zonenlauf.weg(z, lauf)


func _draenge(z: Zone) -> void:
	Spiel.fistus.global_position = z.holger.global_position + Vector3(2.4, 0.02, -1.5)


## Weggeschickte kommen nach dem Auffliegen wieder, die beiden Friedlichen nicht
func test_rueckkehr() -> void:
	var z := await _als_udo()
	_ohne_holger(z)
	var a: Roadie = z.flur_leute[0]
	var b: Roadie = z.flur_leute[1]
	await _stelle(Vector3(12.5, 0, 0))
	a.befolge("pause")
	b.befolge("stulle")
	await Arena.warte(lauf, 1.0)
	z.tarnung.fliege_auf("treffer")
	await Arena.warte(lauf, 1.0)
	lauf.pruefe(a.macht_pause and not a.wuetend, "Die Zigarette raucht er noch kurz")
	await Arena.warte(lauf, 1.5)
	lauf.pruefe(a.im_dienst() and a.wachsam, "Nach 2 s ist die Pause vorbei")
	lauf.pruefe(not b.im_dienst(), "Der andere ist noch unterwegs")
	lauf.pruefe(await _bis(func() -> bool: return b.im_dienst() and b.visible, 19.0), "Nach 20 s ist auch er zurück")
	lauf.pruefe(_roadies().filter(func(r: Roadie) -> bool: return r.ruht_immer and r.macht_pause).size() == 2, "Die zwei Friedlichen bleiben friedlich")
	await Zonenlauf.weg(z, lauf)


# --- Durchsage --------------------------------------------------------------

func test_durchsagen() -> void:
	var z := await Zonenlauf.neu(lauf, 3)
	_ohne_holger(z)
	var f := Spiel.fistus
	var m: Benutzbar = z.find_child("Wandmikrofon", true, false)
	await _stelle(Vector3(19.5, 0, -2.5), m.griffpunkt())
	lauf.pruefe(f.haende.ziel == null and m.grund == Texte.text("wort.double_mikro_zu"), "Ohne Verkleidung nur für Udo")
	await _udo(z)
	await _stelle(Vector3(19.5, 0, -2.5), m.griffpunkt())
	lauf.pruefe(f.haende.ziel == m, "Als Udo geht es: %s" % f.haende.ziel)
	var gesagt := []
	Ereignisse.sprechblase.connect(func(_w: Node3D, t: String, _d: float) -> void: gesagt.append(t))
	var taten := []
	Ereignisse.schandtat.connect(func(art: String, _o: Vector3, _w: Node) -> void: taten.append(art))
	for nr in 3:
		await _stelle(Vector3(19.5, 0, -2.5), m.griffpunkt())
		await Arena.tippe(lauf, "benutzen")
		await Arena.warte(lauf, 0.2)
		lauf.pruefe(Dreierwahl.offene() != null, "Die drei Sätze stehen da")
		await Arena.tippe(lauf, "antwort_%d" % (nr + 1))
		lauf.pruefe(await _bis(func() -> bool: return Texte.text("double.udo_antwort_%d" % (nr + 1)) in gesagt, 20.0), "Satz %d: Der echte Udo antwortet" % (nr + 1))
		lauf.pruefe(Texte.text("double.durchsage_%d" % (nr + 1)) in gesagt and Spiel.stand.merker.durchsage == nr + 1, "Satz %d ist gesagt und gemerkt" % (nr + 1))
		lauf.pruefe(not m.aktiv, "Danach ist 20 s Ruhe")
		match nr:
			0:
				lauf.pruefe(z.flur_leute.all(func(r: Roadie) -> bool: return r.macht_pause), "Freibier: Die Roadies im Umkreis machen Pause")
				for r: Roadie in z.flur_leute:
					r.macht_pause = false
			1: lauf.pruefe(z.holger._ohren > 0.0, "Kein Ton trifft Holger so: Er hält sich die Ohren zu")
			2: lauf.pruefe(z.flur_leute.any(func(r: Variant) -> bool: return not is_instance_valid(r) or r.befehl == "duell" or r.geht), "Der letzte kriegt die Theke: Zwei hauen sich")
		await _bis(func() -> bool: return m.aktiv, 22.0)
	z.tarnung.sage_durch(0)
	await Arena.warte(lauf, 0.2)
	lauf.pruefe(taten.count("durchsage") == 3, "Punkte gibt es je Satz einmal: %d" % taten.count("durchsage"))
	await Arena.warte(lauf, 10.0)
	await Zonenlauf.weg(z, lauf)


# --- Speichern, Spiegel, Zone 4, freies Spiel -------------------------------

func test_speichern() -> void:
	for kennung: String in ["garderobe", "lager"]:
		for wie: String in ["", "an", "auf"]:
			var z := await Zonenlauf.neu(lauf, 3, func() -> void:
				Spiel.stand.merker.speicher = kennung
				Spiel.stand.merker.speicher_wert = 100.0
				if not wie.is_empty():
					Spiel.stand.kleidung.assign(UDO)
					Spiel.stand.merker["tarnung"] = wie
				var daten: Dictionary = JSON.parse_string(JSON.stringify(Spiel.stand.als_daten()))
				Spiel._setze_stand(Spielstand.aus_daten(daten))
				Spiel.koerper.neustart())
			await Arena.warte(lauf, 0.5)
			lauf.pruefe(Tarnung.zustand() == wie and Tarnung.gilt() == (wie == "an"), "%s, „%s“: geladen ist „%s“" % [kennung, wie, Tarnung.zustand()])
			await _stelle(Vector3(16, 0, 6.6) if kennung == "garderobe" else Vector3(33, 0, 0))
			z.garderobe.oeffne()
			await Arena.warte(lauf, 1.0)
			lauf.pruefe((_wilde() == 0) == (wie == "an"), "%s, „%s“: %d Wütende" % [kennung, wie, _wilde()])
			await Zonenlauf.weg(z, lauf)
	var alt := Spielstand.aus_daten(Speicher.lies_json("res://tests/stand_ende.json"))
	lauf.pruefe(alt != null and alt.merker.get("tarnung", "") == "", "Ein alter Stand lädt und ist kein Udo")


func test_spiegel_und_peruecke() -> void:
	var z := await _als_udo()
	_ohne_holger(z)
	var s: Spiegel = z.find_child("Rasierspiegel", true, false)
	var gesagt := []
	s.hat_gesprochen.connect(func(t: String) -> void: gesagt.append(t))
	await _stelle(Vector3(9.8, 0, 4.65), s.global_position)
	await Arena.warte(lauf, 0.5)
	lauf.pruefe(gesagt == [Texte.text("double.spiegel")], "Beim ersten Blick gefällt er sich: %s" % [gesagt])
	s._pause = 0.0
	await Arena.warte(lauf, 0.2)
	lauf.pruefe(gesagt.size() == 2 and gesagt[1] != gesagt[0], "Danach redet der Spiegel wie immer")
	lauf.pruefe(_sitz(s.abbild) < 1.0, "Sie sitzt gerade")
	z.tarnung.fliege_auf("treffer")
	await Arena.warte(lauf, 0.3)
	lauf.pruefe(_sitz(s.abbild) > 25.0 and _sitz(Spiel.fistus.figur) > 25.0, "Aufgeflogen hängt sie im Glas und auf seinem Kopf schief")
	await Zonenlauf.weg(z, lauf)


func _sitz(figur: Figur) -> float:
	for k: Node in figur.skelett.get_children():
		if k.get_meta("teil", "") == "peruecke":
			var m: Node3D = k.get_child(0)
			var sitz: Transform3D = m.get_meta("sitz", m.transform)
			return rad_to_deg(sitz.basis.orthonormalized().get_rotation_quaternion().angle_to(m.basis.orthonormalized().get_rotation_quaternion()))
	return -1.0


func test_filmriss_laesst_udo_ganz() -> void:
	var z := await _als_udo()
	for i in 30:
		lauf.pruefe(Aussehen.stelle(Filmriss.waehle_fundstueck()) in ["hals", "arme"], "Ein Filmriss nimmt Udo weder Perücke noch Brille") if i == 0 or not Aussehen.stelle(Filmriss.waehle_fundstueck()) in ["hals", "arme"] else null
	await Zonenlauf.weg(z, lauf)


func test_zone_4() -> void:
	var z := await Zonenlauf.neu(lauf, 4, func() -> void:
		Spiel.stand.kleidung.assign(UDO)
		Spiel.stand.merker["tarnung"] = "an"
		Spiel.stand.merker["durchsage"] = 1)
	var gesagt := []
	Ereignisse.sprechblase.connect(func(_w: Node3D, t: String, _d: float) -> void: gesagt.append(t))
	var f := Spiel.fistus
	f.global_position = Vector3(0, BuehnenPlan.BODEN + 0.02, -16)
	f.schutz_zeit = 99.0
	await Arena.warte(lauf, 2.5)
	lauf.pruefe(Texte.text("double.treffen_udo") in gesagt and not Texte.text("ingo.ansage") in gesagt, "Der echte Udo zählt zwei")
	lauf.pruefe(not Spiel.stand.merker.has("durchsage"), "Die Durchsage wirkt einmal nach")
	lauf.pruefe(await _bis(func() -> bool: return z.ingo.kampf_laeuft, 12.0), "Der Kampf beginnt wie immer")
	z.ingo.process_mode = Node.PROCESS_MODE_DISABLED
	var b: Benutzbar = z.find_child("Kopf7", true, false)
	await _stelle(BuehnenFunde.REGAL + Vector3(0.2, 0, 1.3), b.griffpunkt())
	lauf.pruefe(f.haende.ziel == b, "Am Regal: Nr. 7 zurückhängen: %s" % f.haende.ziel)
	await Arena.tippe(lauf, "benutzen")
	await Arena.warte(lauf, 1.2)
	lauf.pruefe(b.netz != null and b.netz.visible and not "peruecke" in Spiel.stand.kleidung and Tarnung.zustand() == "", "Sie hängt auf Kopf 7, niemand ist aufgeflogen")
	await Zonenlauf.weg(z, lauf)


## Nach dem Ende: Jeder der fünf sagt genau einen Satz, und in keiner Zone geht etwas kaputt
func test_freies_spiel() -> void:
	for n: int in FreiesSpiel.ANKUNFT:
		var z := await Zonenlauf.neu(lauf, n, func() -> void:
			Spiel._setze_stand(Spielstand.aus_daten(Speicher.lies_json("res://tests/stand_ende.json")))
			Spiel.stand.merker.fest = "danach"
			Spiel.stand.zone = n
			Spiel.stand.merker.tuer = FreiesSpiel.ANKUNFT[n].keys()[0]
			Spiel.stand.kleidung.assign(UDO)
			Spiel.koerper.neustart())
		await Arena.warte(lauf, 1.0)
		lauf.pruefe(Tarnung.gilt(), "Zone %d: Er bleibt Udo" % n)
		if n == 3:
			var r: Roadie = _roadies()[0]
			z.tarnung._befiehl(0, r)
			lauf.pruefe(r.macht_pause, "Roadies nehmen auch danach Befehle an")
			lauf.pruefe(z.find_child("Wandmikrofon", true, false).aktiv, "Das Mikrofon geht")
		if n == 4:
			await Arena.warte(lauf, 8.0)
			var gesagt := []
			Ereignisse.sprechblase.connect(func(_w: Node3D, t: String, _d: float) -> void: gesagt.append(t))
			for wer: String in Tarnung.TREFFEN:
				var g: Kaempfer = z.frei.feiernde[wer]
				var satz := Texte.text(Tarnung.TREFFEN[wer])
				for dreh in 12:
					var o := g.global_position + Vector3.FORWARD.rotated(Vector3.UP, TAU * dreh / 12.0) * 1.8
					await _stelle(NavigationServer3D.map_get_closest_point(z.get_world_3d().navigation_map, o), g.global_position + Vector3.UP * 1.4)
					if await _bis(func() -> bool: return satz in gesagt, 0.6):
						break
				await _bis(func() -> bool: return satz in gesagt, 8.0)
				lauf.pruefe(gesagt.count(satz) == 1, "%s sagt etwas zum Double: %d" % [wer, gesagt.count(satz)])
			await Arena.warte(lauf, 5.0)
			lauf.pruefe(Tarnung.TREFFEN.values().all(func(a: String) -> bool: return gesagt.count(Texte.text(a)) == 1), "Und jeder nur einmal")
		await Zonenlauf.weg(z, lauf)


## Ohne Verkleidung ist alles wie zuvor: Keine Regel ändert sich, kein Zufall wird verbraucht
func test_ohne_verkleidung() -> void:
	var z := await Zonenlauf.neu(lauf, 3)
	lauf.pruefe(Tarnung.zustand() == "" and not Tarnung.gilt(), "Kein Udo")
	await _stelle(Vector3(11.5, 0, 0.9))
	lauf.pruefe(z.flur_leute.all(func(r: Roadie) -> bool: return r.wuetend), "Im Flur greifen beide an")
	lauf.pruefe(z.flur_leute[0].hinweis(Spiel.fistus).is_empty() and not z.anzeige.hilfen.tarnung.visible, "Nichts zum Kommandieren, keine Anzeige")
	lauf.pruefe(not z.naechstes_ziel().get("ziel", null) is BackstageDouble.Fundstueck, "Der Testspieler sucht keine Perücke")
	await Zonenlauf.weg(z, lauf)


## Auswahl, Tarnanzeige und Sprechblasen liegen in keinem Format aufeinander und ragen nirgends heraus
func test_anzeigen() -> void:
	var z := await _als_udo()
	_ohne_holger(z)
	var a: Roadie = z.flur_leute[0]
	var vorher := lauf.root.size
	Spiel.hand = Sache.neu("flasche_braun")
	for g: Vector2i in [Vector2i(1920, 1080), Vector2i(1280, 720), Vector2i(1920, 1440), Vector2i(2560, 1080)]:
		lauf.root.size = g
		await _stelle(a.global_position + Vector3(-1.6, 0, 0), a.griffpunkt())
		z.tarnung.kommandiere(a)
		z.krawatte.sage(Texte.text("krawatte.double_warnt"), 1)
		a.sagt(Texte.alle("double.roadie_gruss")[0])
		await Arena.warte(lauf, 0.3)
		var h: Hilfen = z.anzeige.hilfen
		var wahl := Dreierwahl.offene()
		lauf.pruefe(wahl != null and h.tarnung.visible and h.tarnung.text == Texte.alle("anzeige.double")[4], "%s: Auswahl und Tarnanzeige stehen da" % g)
		if wahl == null:
			continue
		var bild := Rect2(Vector2.ZERO, z.anzeige.blasen.size)
		for c: Control in [wahl, h.tarnung]:
			var r := c.get_global_rect()
			lauf.pruefe(bild.encloses(r), "%s: %s ist ganz im Bild" % [g, c.name])
			for b: Rect2 in z.anzeige.blasen.belegt():
				lauf.pruefe(not r.intersects(b), "%s: Keine Blase liegt auf %s: %s %s" % [g, c.name, r, b])
			for b: Rect2 in h.belegt():
				lauf.pruefe(b.is_equal_approx(r) or not r.intersects(b), "%s: %s liegt auf nichts anderem: %s %s" % [g, c.name, r, b])
		wahl.queue_free()
		await Arena.warte(lauf, 0.1)
	lauf.root.size = vorher
	Spiel.hand = null
	# Bei 90 Prozent wackelt sie, nach dem Auffliegen steht sechs Sekunden da, was hilft
	z.tarnung.fliege_auf("treffer")
	await Arena.warte(lauf, 0.2)
	lauf.pruefe(z.anzeige.hilfen.tarnung.text == Texte.alle("anzeige.double")[5], "Aufgeflogen: Spiegel suchen")
	await Arena.warte(lauf, 6.2)
	lauf.pruefe(not z.anzeige.hilfen.tarnung.visible, "Danach ist die Zeile weg")
	await Zonenlauf.weg(z, lauf)
