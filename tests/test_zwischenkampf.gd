extends RefCounted
## Drei Gäste treten Fistus in den Weg, L-ZONE-16

var lauf: SceneTree


func _neu(nummer: int, vorher := Callable()) -> Zone:
	Zwischenkampf.an = true
	var z := await Zonenlauf.neu(lauf, nummer, vorher)
	Spiel.koerper.leben = 100.0
	return z


func _weg(z: Zone) -> void:
	Zwischenkampf.an = false
	await Zonenlauf.weg(z, lauf)


## Auf dem Vorplatz, der Hinterhof liegt hinter ihm
func _vorplatz() -> Zone:
	var z := await _neu(1)
	z.lage = z.Lage.VORPLATZ
	Spiel.fistus.gehalten = false
	Spiel.fistus.global_position = Vector3(-7, 0.02, -2)
	await Arena.warte(lauf, 0.1)
	return z


func _bis(lage: Zwischenkampf.Lage, k: Zwischenkampf, sekunden: float) -> float:
	var zeit := 0.0
	while k.lage != lage and zeit < sekunden:
		await lauf.physics_frame
		zeit += 1.0 / 60.0
	return zeit


func _schlag(g: Zwischengegner, schaden: float, was := "leicht") -> void:
	if is_instance_valid(g):
		var t := Treffer.neu(Spiel.fistus, was, schaden)
		g.nimm_treffer(t.ziele(g))


## Leben 250, 350 und 650. Je Treffer 50 bis 65 % vom Türsteher oder von Albrecht
func test_staerke() -> void:
	for p: Array in [["vorplatz", 250.0, "kante_schwinger", "strich_tritt"], ["club_1", 350.0, "broesel_griff", "broesel_faust"], ["club_2", 650.0, "broesel_griff", "broesel_faust"]]:
		lauf.pruefe(Werte.zahl("zwischenkampf", p[0] + ".leben") == p[1], "%s hat %d Leben" % [p[0], p[1]])
		for a: Array in [["schwer", p[2]], ["leicht", p[3]]]:
			var teil := Werte.zahl("zwischenkampf", "%s.%s" % [p[0], a[0]]) / Werte.zahl("bosse", a[1] + ".schaden")
			lauf.pruefe(teil >= 0.5 and teil <= 0.65, "%s %s: %d %% von %s" % [p[0], a[0], roundi(teil * 100.0), a[1]])


## Vier Kampfarten: Jede kämpft anders, trifft einen, der nur dasteht, und lässt sich besiegen
func test_kampfarten() -> void:
	var wege := {}
	for art: String in Zwischengegner.ARTEN:
		var a := await Arena.neu(lauf)
		Spiel.koerper.steht_still = true
		var gast := Gast.neu("meckerer")
		gast.position = Vector3(0, 0, -3)
		a.add_child(gast)
		await lauf.physics_frame
		var modell := gast.modell
		var g := Zwischengegner.aus(gast, "club_1", art)
		a.add_child(g)
		gast.queue_free()
		await lauf.physics_frame
		lauf.pruefe(g.figur != null and g.figur.get_parent() == g and g.modell == modell and not g.name_text.is_empty(), "%s trägt den Körper des Gastes und heißt %s" % [art, g.name_text])
		g.beginne_kampf()
		g.wartet = false
		var arten := {}
		var getroffen := {}
		var merke := func(t: Treffer, wer: Node3D) -> void:
			if wer == Spiel.fistus:
				getroffen[t.angriff] = t.schaden
		Ereignisse.treffer.connect(merke)
		var weit := 0.0
		for i in 60 * 22:
			Spiel.koerper.leben = 100.0
			await lauf.physics_frame
			arten[g.zuletzt] = true
			weit = maxf(weit, g.abstand(Spiel.fistus))
		Ereignisse.treffer.disconnect(merke)
		arten.erase("")
		wege[art] = arten.keys()
		lauf.pruefe(arten.size() >= 2 and getroffen.size() >= 2, "%s: Angriffe %s, getroffen %s, weit %.1f" % [art, arten.keys(), getroffen, weit])
		lauf.pruefe(not Spiel.fistus.gehalten or g.haelt_fest(), "%s lässt wieder los" % art)
		_schlag(g, 999.0)
		await Arena.warte(lauf, 0.3)
		lauf.pruefe(g.liegt and not g.tot and not Spiel.fistus.gehalten, "%s liegt, tot ist er nicht" % art)
		await Arena.weg(a, lauf)
	var alle := {}
	for art: String in wege:
		alle[str(wege[art])] = true
	lauf.pruefe(alle.size() == 4, "Vier verschiedene: %s" % [wege])


## Aus dem Klammergriff kommt man frei, dann tut er nicht weh
func test_losreissen() -> void:
	var a := await Arena.neu(lauf)
	Spiel.koerper.steht_still = true
	var gast := Gast.neu("meckerer")
	gast.position = Vector3(0, 0, -1.2)
	a.add_child(gast)
	await lauf.physics_frame
	var g := Zwischengegner.aus(gast, "vorplatz", "klammerer")
	a.add_child(g)
	gast.free()
	g.schaue_zu(Spiel.fistus.global_position, 9.0)
	g.kampf_laeuft = true
	g.wartet = false
	g.triff("klammern")
	await lauf.physics_frame
	lauf.pruefe(g.haelt_fest() and Spiel.fistus.gehalten, "Er hält ihn")
	for i in 5:
		await Arena.tippe(lauf, "ausweichen")
	lauf.pruefe(not g.haelt_fest() and not Spiel.fistus.gehalten and Spiel.koerper.leben == 100.0, "Viermal gedrückt: frei und heil, Leben %.0f" % Spiel.koerper.leben)
	await Arena.weg(a, lauf)


## Nur Gäste ohne Namen, Aufgabe und Ruf, wach und noch nie besiegt
func test_auswahl() -> void:
	var z := await _vorplatz()
	Zwischenkampf.an = false
	var k: Zwischenkampf = z.zwischen
	var gute := 0
	for f: Node in lauf.get_nodes_in_group("figuren"):
		Spiel.fistus.global_position = f.global_position + Vector3(4, 0, 0) if f != Spiel.fistus else Vector3.ZERO
		if not k.kommt_infrage(f):
			continue
		gute += 1
		var g := f as Gast
		lauf.pruefe(g.get_script() == Gast and g.kennung.is_empty() and not g.has_meta("schlange") and not g is Hawaiigast, "Passt: %s" % g.modell)
	lauf.pruefe(gute >= 4, "Es gibt genug: %d" % gute)
	for falsch: String in ["kennung", "ruf", "liegt", "wuetend", "statist", "besiegt"]:
		var g := Gast.neu("meckerer")
		g.position = Vector3(3, 0, 4)
		z.add_child(g)
		Spiel.fistus.global_position = Vector3(0, 0.02, 4)
		lauf.pruefe(k.kommt_infrage(g), "Davor passt er")
		match falsch:
			"kennung": g.kennung = "harry"
			"ruf": g.set_meta("ruf", true)
			"liegt": g.liegt = true
			"wuetend": g.wuetend = true
			"statist": g.statist = true
			"besiegt": Zwischenkampf.besiegte().append({"kennung": "x", "modell": g.modell, "art": ""})
		lauf.pruefe(not k.kommt_infrage(g), "%s: nie" % falsch)
		g.free()
	await _weg(z)


## Vorplatz: Erst der Gast, danach Prüfung, Aufhetzen und Türsteher
func test_vorplatz_zuerst() -> void:
	var z := await _vorplatz()
	var k: Zwischenkampf = z.zwischen
	Spiel.stand.kleidung.append("hawaiihemd")
	z._stelle_dich_an()
	lauf.pruefe(z.lage == z.Lage.VORPLATZ and z.pruefung == null, "Hemd: Die Prüfung wartet")
	z.kante.nimm_treffer(Treffer.neu(Spiel.fistus, "leicht", 5.0))
	lauf.pruefe(z.lage == z.Lage.VORPLATZ and z.kante.leben == z.kante.leben_max, "Kampf: Die Türsteher warten")
	for i in 4:
		z.schlange._seit = 99.0
		z.schlange.provoziere(z.schlange.gaeste()[0])
	lauf.pruefe(z.schlange.provokationen == 0, "Aufhetzen: Die Schlange wartet")
	var zeit := await _bis(Zwischenkampf.Lage.KAMPF, k, 40.0)
	lauf.pruefe(k.lage == Zwischenkampf.Lage.KAMPF, "Nach %.1f s wird gekämpft, Lage %d, Gegner %s, Fistus %s, Kampf %s" % [zeit, k.lage, k.gegner.global_position if k.gegner else Vector3.INF, Spiel.fistus.global_position, Spiel.kampf.ruhe])
	lauf.pruefe(z.anzeige._boss_feld.visible and z.anzeige._boss_name.text == k.gegner.name_text and z.anzeige._boss_feld.size.x < 500.0, "Kleiner Balken mit Namen: %s" % z.anzeige._boss_name.text)
	lauf.pruefe(k.gegner.leben == 250.0 and z.naechstes_ziel().get("ziel") == k.gegner and z.gegner_name() == "zwischen", "Er ist das nächste Ziel")
	lauf.pruefe(k._kreis.size() >= 2, "%d feuern an" % k._kreis.size())
	z._setze_gruende()
	lauf.pruefe(not z.anstellen.aktiv and z.anstellen.grund == Texte.text("gesperrt.anstellen_zwischen"), "Anstellen nennt den Grund")
	Spiel.kampf.ruhe = 0.0
	var g := k.gegner
	_schlag(g, 999.0)
	await Arena.warte(lauf, 0.3)
	lauf.pruefe(g.liegt and Zwischenkampf.war("vorplatz") and k.lage == Zwischenkampf.Lage.RUHE and Spiel.kampf.buehne == null, "Besiegt")
	lauf.pruefe(not z.anzeige._boss_feld.visible, "Der Balken ist weg")
	z.schlange._seit = 99.0
	z.schlange.provoziere(z.schlange.gaeste()[0])
	lauf.pruefe(z.schlange.provokationen == 1, "Aufhetzen zählt wieder")
	Spiel.koerper.leben = 100.0
	z.kante.nimm_treffer(Treffer.neu(Spiel.fistus, "leicht", 5.0))
	lauf.pruefe(z.lage == z.Lage.KAMPF, "Und die Türsteher kämpfen")
	await Arena.warte(lauf, 1.0)
	lauf.pruefe(k.lage == Zwischenkampf.Lage.RUHE, "Neben ihnen kommt keiner")
	await _weg(z)


## Verlieren: keine Szene, kein Neustart, nach 3 s halbes Leben am selben Ort, gleicher Pegel, der andere stichelt
func test_verlieren() -> void:
	var z := await _vorplatz()
	var k: Zwischenkampf = z.zwischen
	k.fordere()
	await _bis(Zwischenkampf.Lage.KAMPF, k, 40.0)
	var f := Spiel.fistus
	var verloren := []
	var merke := func() -> void: verloren.append(1)
	Ereignisse.fistus_verliert.connect(merke)
	k.gegner.halte_ein()
	k.gegner.leben = 100.0
	Spiel.koerper.pegel = 43.0
	var ort := f.global_position
	Spiel.koerper.nimm_schaden(500.0)
	await Arena.warte(lauf, 0.1)
	lauf.pruefe(k.lage == Zwischenkampf.Lage.LIEGT and f.boden_zeit > 2.5 and verloren.is_empty() and Spiel.szene == null, "Er liegt, keine Niederlage")
	await Arena.warte(lauf, 2.7)
	lauf.pruefe(f.boden_zeit > 0.0, "Nach 2,8 s liegt er noch")
	await Arena.warte(lauf, 0.4)
	lauf.pruefe(f.boden_zeit <= 0.0 and is_equal_approx(Spiel.koerper.leben, 50.0), "Danach steht er mit halbem Leben: %.0f" % Spiel.koerper.leben)
	lauf.pruefe(absf(Spiel.koerper.pegel - 43.0) < 0.5 and f.global_position.distance_to(ort) < 1.0 and Spiel.zone == z, "Gleicher Pegel, gleicher Ort")
	lauf.pruefe(not z.anzeige._boss_feld.visible and k.gegner.leben == 250.0, "Balken weg, sein Leben wieder voll")
	var gesagt := []
	var hoere := func(wer: Node3D, t: String, _d: float) -> void:
		if wer == k.gegner:
			gesagt.append(t)
	Ereignisse.sprechblase.connect(hoere)
	await Arena.warte(lauf, 12.0)
	Ereignisse.sprechblase.disconnect(hoere)
	lauf.pruefe(k.lage == Zwischenkampf.Lage.STICHELT and gesagt.size() >= 1, "Er stichelt: %s" % [gesagt])
	lauf.pruefe(k._naechstes_benutzbare(k.gegner.global_position) >= 2.5, "Bier, Essen und Türen bleiben frei: %.1f m" % k._naechstes_benutzbare(k.gegner.global_position))
	Spiel.hand = Sache.neu("dose")
	await Arena.tippe(lauf, "konsumieren")
	await Arena.warte(lauf, 3.0)
	lauf.pruefe(k.lage == Zwischenkampf.Lage.STICHELT and Spiel.koerper.pegel > 43.0, "Trinken geht in Ruhe")
	lauf.pruefe(z._erst_der_gast(), "Die Prüfung wartet weiter")
	f.global_position = k.gegner.global_position + Vector3(1.6, 0, 0)
	await Arena.warte(lauf, 0.2)
	lauf.pruefe(k.lage == Zwischenkampf.Lage.KAMPF and k.gegner.leben == 250.0, "Näher als 2 m: Es geht wieder los")
	# Noch einmal verlieren, dann mit einem Schlag aus der Ferne neu anfangen
	Spiel.koerper.nimm_schaden(500.0)
	await _bis(Zwischenkampf.Lage.STICHELT, k, 6.0)
	await Arena.warte(lauf, 3.0)
	_schlag(k.gegner, 10.0)
	await Arena.warte(lauf, 0.1)
	lauf.pruefe(k.lage == Zwischenkampf.Lage.KAMPF and k.gegner.leben == 250.0, "Ein Treffer fordert ihn auch heraus, Leben %.0f" % k.gegner.leben)
	lauf.pruefe(k.verloren == 2 and verloren.is_empty(), "Zweimal verloren, nie neu gestartet")
	# Und noch einmal, diesmal haut ihn ein anderer um, während der hier nur stichelt
	Spiel.koerper.nimm_schaden(500.0)
	await _bis(Zwischenkampf.Lage.STICHELT, k, 6.0)
	await Arena.warte(lauf, 3.0)
	Spiel.koerper.nimm_schaden(500.0)
	await Arena.warte(lauf, 0.1)
	lauf.pruefe(k.lage == Zwischenkampf.Lage.LIEGT and verloren.is_empty() and Spiel.szene == null and not lauf.paused, "Auch beim Sticheln kein Neustart: Lage %d" % k.lage)
	await _bis(Zwischenkampf.Lage.STICHELT, k, 6.0)
	lauf.pruefe(k.lage == Zwischenkampf.Lage.STICHELT and is_equal_approx(Spiel.koerper.leben, 50.0) and Spiel.zone == z, "Danach stichelt er weiter: Lage %d" % k.lage)
	Ereignisse.fistus_verliert.disconnect(merke)
	await _weg(z)


## Besiegte überleben Speichern, Laden und einen Neustart. Alte Stände ohne die Liste bleiben ladbar.
func test_speichern() -> void:
	var z := await _vorplatz()
	Zwischenkampf.besiegte().append({"kennung": "vorplatz", "modell": "gast_05", "art": "treter"})
	Spiel.speichere()
	var daten: Dictionary = JSON.parse_string(JSON.stringify(Spiel._gespeichert))
	var neuer := Spielstand.aus_daten(daten)
	Spiel._setze_stand(neuer)
	lauf.pruefe(Zwischenkampf.war("vorplatz") and Zwischenkampf.besiegte()[0].art == "treter", "Geladen: %s" % [Zwischenkampf.besiegte()])
	lauf.pruefe(not z.zwischen.steht_aus(["vorplatz"]), "Er kommt nicht noch einmal")
	await Arena.warte(lauf, 8.0)
	lauf.pruefe(z.zwischen.lage == Zwischenkampf.Lage.RUHE, "Auch nicht nach einer Weile")
	daten.merker.erase("zwischen")
	Spiel._setze_stand(Spielstand.aus_daten(daten))
	lauf.pruefe(not Zwischenkampf.war("vorplatz") and z.zwischen.steht_aus(["vorplatz"]), "Alter Stand: Er steht noch aus")
	await _weg(z)


## Club: Der erste vor der Prügelei auf der Tanzfläche, der zweite danach, Albrecht wartet auf beide
func test_club_reihenfolge() -> void:
	var z := await _neu(2)
	var k: Zwischenkampf = z.zwischen
	var f := Spiel.fistus
	f.global_position = Vector3(0, 0.02, 3.5)
	lauf.pruefe(z.zwischenkampf_faellig(false) == "", "In den ersten zwei Minuten kommt keiner")
	z._zeit = 121.0
	lauf.pruefe(z.zwischenkampf_faellig(false) == "", "Neben der Tanzfläche auch nicht")
	f.global_position = Vector3(0, 0.02, -2)
	await _bis(Zwischenkampf.Lage.KAMPF, k, 40.0)
	lauf.pruefe(k.kennung == "club_1" and k.gegner.leben == 350.0, "Dann der erste: %s" % k.kennung)
	Spiel.stand.dauerhaft.pruegelei_ausgeloest = true
	await Arena.warte(lauf, 1.0)
	lauf.pruefe(not z.pruegelei.laeuft, "Die Prügelei wartet solange")
	_schlag(k.gegner, 9999.0)
	for i in 60 * 55:
		Spiel.koerper.leben = 100.0
		f.global_position = Vector3(0, 0.02, -2)
		await lauf.physics_frame
	lauf.pruefe(not z.pruegelei.laeuft and k.lage == Zwischenkampf.Lage.RUHE, "55 s später ist noch Ruhe")
	for i in 60 * 14:
		await lauf.physics_frame
		f.global_position = Vector3(0, 0.02, -2)
		if z.pruegelei.laeuft or Spiel.szene:
			break
	lauf.pruefe(z.pruegelei.laeuft, "Nach 60 s kommt die Prügelei, frei seit %.1f s, Fistus %s" % [Spiel.kampf._buehne_frei, f.global_position])
	await _weg(z)
	# Albrecht
	z = await _neu(2, func() -> void:
		Spiel.stand.merker["pruegelei_gewonnen"] = true
		Zwischenkampf.gilt_als_besiegt(["club_1"]))
	k = z.zwischen
	z._sprich_broesel_an()
	lauf.pruefe(not z.broesel.kampf_laeuft, "Albrecht stellt sich noch nicht")
	Spiel.fistus.global_position = Vector3(-1.5, 0.02, 4.0)
	await _bis(Zwischenkampf.Lage.KAMPF, k, 40.0)
	lauf.pruefe(k.kennung == "club_2" and k.gegner.leben == 650.0, "Der zweite nach der Prügelei")
	z._sprich_broesel_an()
	lauf.pruefe(not z.broesel.kampf_laeuft, "Solange der kämpft, auch nicht")
	_schlag(k.gegner, 9999.0)
	await Arena.warte(lauf, 0.2)
	Spiel.koerper.leben = 100.0
	z._sprich_broesel_an()
	lauf.pruefe(z.broesel.kampf_laeuft, "Danach schon")
	await _weg(z)
	# Kommt die Prügelei früher, rücken beide dahinter
	z = await _neu(2, func() -> void: Spiel.stand.merker["pruegelei_gewonnen"] = true)
	Spiel.kampf.raeume_buehne()
	Spiel.fistus.global_position = Vector3(-1.5, 0.02, 4.0)
	await Arena.warte(lauf, 50.0)
	lauf.pruefe(z.zwischen.lage == Zwischenkampf.Lage.RUHE, "Nach der Prügelei erst Ruhe")
	var zeit := await _bis(Zwischenkampf.Lage.KAMPF, z.zwischen, 40.0)
	lauf.pruefe(z.zwischen.kennung == "club_1", "Dann der erste, nach %.0f s" % (50.0 + zeit))
	await _weg(z)
	# Alter Stand direkt vor Albrecht
	z = await _neu(2, func() -> void:
		Spiel.stand.merker["pruegelei_gewonnen"] = true
		Spiel.stand.merker["speicher"] = "broesel")
	lauf.pruefe(not z.zwischen.steht_aus(["club_1", "club_2"]), "Wer schon vor Albrecht stand, muss nicht zurück")
	await _weg(z)


## Überdosis und Kotzen: Der andere wartet ab und behält sein Leben
func test_stoerung() -> void:
	var z := await _vorplatz()
	var k: Zwischenkampf = z.zwischen
	k.fordere()
	await _bis(Zwischenkampf.Lage.KAMPF, k, 40.0)
	k.gegner.leben = 120.0
	# Der Testlauf hält den Pegel sonst an, hier soll er überschäumen, ohne dass der Filmriss kommt
	Spiel.koerper.steht_still = false
	Spiel.koerper.schaeumt = true
	Spiel.koerper.angehalten = true
	Spiel.koerper.pegel = 101.0
	await Arena.warte(lauf, 0.1)
	# Was schon fliegt, landet noch
	await Arena.warte(lauf, 1.0)
	var leben := Spiel.koerper.leben
	for i in 60 * 5:
		await lauf.physics_frame
	lauf.pruefe(k.gegner.wartet and Spiel.koerper.leben >= leben - 0.01, "Bei der Überdosis haut keiner zu: wartet %s, %.1f von %.1f" % [k.gegner.wartet, Spiel.koerper.leben, leben])
	Spiel.koerper.pegel = 40.0
	Spiel.koerper.schaeumt = false
	Spiel.koerper.angehalten = false
	await Arena.warte(lauf, 0.2)
	lauf.pruefe(k.lage == Zwischenkampf.Lage.KAMPF and not k.gegner.wartet and k.gegner.leben == 120.0, "Danach geht es weiter: Lage %d, wartet %s, Leben %.0f, gestört %s" % [k.lage, k.gegner.wartet, k.gegner.leben, k._gestoert()])
	await _weg(z)


## Über einen Bierkasten führt kein Weg, keiner tritt davor auf der Stelle. Dort hingen Gegner im zweiten Kampf im Club fest.
func test_um_den_bierkasten() -> void:
	var z := await _neu(2)
	Zwischenkampf.gilt_als_besiegt(["club_1", "club_2"])
	Spiel.fistus.global_position = Vector3(-6, 0.05, 3)
	var gast := Gast.neu("", Vector3(7, 0.05, -3))
	z.add_child(gast)
	await lauf.physics_frame
	var g := Zwischengegner.aus(gast, "club_2", "treter")
	gast.queue_free()
	z.add_child(g)
	# Start und Ziel, dazwischen der Kasten bei 7,6/-6,2
	for w: Array in [[Vector3(6.4, 0, -4.5), Vector3(10.7, 0, -8.4)], [Vector3(6.4, 0, -5.0), Vector3(8.6, 0, -6.3)], [Vector3(9.0, 0, -8.0), Vector3(5.4, 0, -1.9)], [Vector3(8.0, 0, -6.1), Vector3(5.1, 0, -3.7)], [Vector3(9.4, 0, -4.2), Vector3(6.6, 0, -7.4)]]:
		for hin: Array in [w, [w[1], w[0]]]:
			g.global_position = NavigationServer3D.map_get_closest_point(z.get_world_3d().navigation_map, hin[0])
			g.geh(Vector3.INF)
			await lauf.physics_frame
			g.geh(NavigationServer3D.map_get_closest_point(z.get_world_3d().navigation_map, hin[1]), 4.0)
			var bilder := 0
			while g._geh_tempo > 0.0 and bilder < 300:
				await lauf.physics_frame
				bilder += 1
			lauf.pruefe(bilder < 300, "Von %s nach %s kommt er an, steht bei %s" % [hin[0], hin[1], g.global_position])
	await _weg(z)


# --- Zufallsstarts ---------------------------------------------------------

func test_zufall_vorplatz() -> void:
	await _zufall("vorplatz")


func test_zufall_club_1() -> void:
	await _zufall("club_1")


func test_zufall_club_2() -> void:
	await _zufall("club_2")


## So viele Starts je Kampf. Mit STARTS=100 und AB=25 lässt sich die lange Reihe in Stücken prüfen, der Club rechnet langsam.
func _starts() -> Array:
	var ab := int(OS.get_environment("AB"))
	return range(ab, ab + (int(OS.get_environment("STARTS")) if OS.has_environment("STARTS") else 20))


## Viele Starts: irgendwo in der Zone, jedes Mal andere Gäste, mal verliert er, mal schäumt er, mal will er weiter.
## Nie zugleich mit Boss, Prügelei, Prüfung oder Szene, und immer bis zum Sieg.
func _zufall(kennung: String) -> void:
	var z: Zone
	var modelle := {}
	var arten := {}
	var zusammen := 0
	var haengt := 0
	var schlecht := 0
	var laengste := 0.0
	var leute := 0
	var starts := _starts()
	for i: int in starts:
		if i % 20 == 0 or i == starts[0]:
			if z:
				await _weg(z)
			if kennung == "vorplatz":
				z = await _vorplatz()
			else:
				z = await _neu(2)
		var k: Zwischenkampf = z.zwischen
		Spiel.zufall.seed = 1000 + i
		Spiel.stand.merker["zwischen"] = []
		Spiel.stand.merker["pruegelei_gewonnen"] = kennung == "club_2"
		if kennung == "club_2":
			Zwischenkampf.gilt_als_besiegt(["club_1"])
		elif kennung == "club_1":
			z._zeit = 200.0
		Spiel.kampf._buehne_frei = 999.0
		Spiel.kampf.ruhe = 999.0
		Spiel.koerper.leben = 100.0
		Spiel.koerper.pegel = 50.0
		var f := Spiel.fistus
		var feld := {"vorplatz": Rect2(-13, -8, 28, 12), "club_1": Rect2(-5.5, -7.5, 11, 9), "club_2": Rect2(-11, -8, 21, 15)}[kennung] as Rect2
		var o := Vector3(Spiel.zufall.randf_range(feld.position.x, feld.end.x), 0, Spiel.zufall.randf_range(feld.position.y, feld.end.y))
		f.global_position = NavigationServer3D.map_get_closest_point(z.get_world_3d().navigation_map, o) + Vector3.UP * 0.05
		f.rotation.y = Spiel.zufall.randf() * TAU
		f.velocity = Vector3.ZERO
		k.fordere()
		var verliert := Spiel.zufall.randf() < 0.25
		var schaeumt := Spiel.zufall.randf() < 0.1
		var zeit := 0.0
		var schlag := 0.0
		var g: Zwischengegner = null
		while not Zwischenkampf.war(kennung) and zeit < 90.0:
			await lauf.physics_frame
			zeit += 1.0 / 60.0
			schlag -= 1.0 / 60.0
			if k.laeuft():
				g = k.gegner
				var fremd: bool = Spiel.szene != null or (z.lage in [z.Lage.PRUEFUNG, z.Lage.KAMPF] or z.kante.kampf_laeuft if kennung == "vorplatz" else z.broesel.kampf_laeuft or z.pruegelei.laeuft)
				zusammen += int(fremd)
				if k._kreis.size() > 0 and k._uhr < 0.02:
					leute += k._kreis.size()
					schlecht += k._kreis.filter(func(d: Dictionary) -> bool: return not k._ist_frei(d.ort)).size()
			# Er will ständig weiter
			if Engine.get_physics_frames() % 30 == 0:
				if kennung == "vorplatz":
					z._stelle_dich_an() if i % 2 else z.kante.nimm_treffer(Treffer.neu(f, "leicht", 1.0))
				elif kennung == "club_2":
					z._sprich_broesel_an()
			if k.lage == Zwischenkampf.Lage.KAMPF:
				if verliert:
					verliert = false
					Spiel.koerper.nimm_schaden(999.0)
				elif schaeumt and k._uhr > 1.0 and k._uhr < 3.0:
					Spiel.koerper.schaeumt = true
				else:
					Spiel.koerper.schaeumt = false
					Spiel.koerper.leben = maxf(Spiel.koerper.leben, 40.0)
					# Er trifft nur, wer in Reichweite steht
					if schlag <= 0.0 and g and g.abstand(f) < 2.3:
						schlag = 0.45
						_schlag(g, 30.0)
			elif k.lage == Zwischenkampf.Lage.STICHELT and k._uhr > 2.0:
				# Er geht zurück zu ihm
				var weg := (g.global_position - f.global_position).slide(Vector3.UP)
				if k._uhr > 13.0:
					f.global_position = NavigationServer3D.map_get_closest_point(z.get_world_3d().navigation_map, g.global_position - weg.normalized() * 1.5) + Vector3.UP * 0.05
		laengste = maxf(laengste, zeit)
		if zeit >= 90.0:
			haengt += 1
			lauf.pruefe(false, "Start %d hängt: Lage %d, %s mit Leben %.0f, Fistus %s, %s" % [i, k.lage, g.kampfart if is_instance_valid(g) else "", g.leben if is_instance_valid(g) else 0.0, f.global_position, g.global_position if is_instance_valid(g) else Vector3.INF])
			if is_instance_valid(g):
				g.queue_free()
			k._ende()
		else:
			var d: Dictionary = Zwischenkampf.besiegte()[-1]
			modelle[d.modell] = true
			arten[d.art] = true
		if is_instance_valid(g):
			g.queue_free()
		f.boden_zeit = 0.0
		await lauf.physics_frame
	lauf.pruefe(zusammen == 0, "Keine verbotene Überschneidung: %d Bilder" % zusammen)
	lauf.pruefe(haengt == 0, "Kein Festhängen: %d, längster Durchgang %.0f s" % [haengt, laengste])
	lauf.pruefe(schlecht == 0 and leute > starts.size(), "Keiner der %d Zuschauer steht im Möbel: %d" % [leute, schlecht])
	lauf.pruefe(modelle.size() >= 8 and arten.size() == 4, "%d verschiedene Gäste, %d Kampfarten" % [modelle.size(), arten.size()])
	print("ZUFALL %s: längster %.0f s, %d Gesichter, %d Zuschauer" % [kennung, laengste, modelle.size(), leute])
	await _weg(z)
