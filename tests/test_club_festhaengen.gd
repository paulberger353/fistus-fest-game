extends RefCounted
## Man hängt im Club in keinem Schritt fest: trödeln, alle umhauen, verlieren, von jedem Raum und jeder Höhe aus.

var lauf: SceneTree

const Y := ClubAnbauten.OBEN + 0.03
const ORTE := {"Empore West": Vector3(-13.4, Y, -6.6), "Empore Süd": Vector3(6.0, Y, 10.2), "Absatz außen": Vector3(16.2, Y, 9.6), "Kühlraum": Vector3(-20.6, 0.03, -5.0), "Leergut": Vector3(-17.0, 0.03, 2.0),
	"Spielecke": Vector3(-3.0, 0.03, 14.2), "Klos": Vector3(3.0, 0.03, 15.0), "Gasse": Vector3(14.6, 0.03, 15.6), "Raucherhof": Vector3(26.0, 0.03, 8.6)}


## Führt von hier ein Weg zur Zielmarke? Sie schwebt über Köpfen und Türen, gezählt wird der Boden darunter.
func _kommt_hin(z: Zone, von: Vector3, nach: Vector3) -> bool:
	var weg := NavigationServer3D.map_get_path(z.get_world_3d().navigation_map, von, Vector3(nach.x, von.y if nach.y > 3.0 else 0.0, nach.z), true)
	return not weg.is_empty() and Vector2(weg[-1].x - nach.x, weg[-1].z - nach.z).length() < 1.8


func _stelle(ort: Vector3) -> void:
	Spiel.fistus.velocity = Vector3.ZERO
	Spiel.fistus.global_position = ort


func _pruefe_ziel(z: Zone, name_: String, wann: String) -> void:
	var ziel: Vector3 = z.wegziel()
	lauf.pruefe(ziel.is_finite() and not z.aufgabe().is_empty(), "%s, %s: Ziel und Aufgabe stehen da" % [wann, name_])
	lauf.pruefe(_kommt_hin(z, Spiel.fistus.global_position, ziel), "%s, %s: Weg von %s zu %s" % [wann, name_, Spiel.fistus.global_position.snappedf(0.1), ziel.snappedf(0.1)])


## Er lungert überall eine Weile herum. Es geht immer weiter, und er steckt nirgends fest.
func test_troedeln() -> void:
	var z := await Zonenlauf.neu(lauf, 2)
	Spiel.fistus.schutz_zeit = 999.0
	for n: String in ORTE:
		_stelle(ORTE[n])
		await Arena.warte(lauf, 12.0)
		lauf.pruefe(Spiel.fistus.global_position.distance_to(ORTE[n]) < 6.0 and Spiel.fistus.global_position.y > -0.2, "%s: Er steht noch da: %s" % [n, Spiel.fistus.global_position])
		_pruefe_ziel(z, n, "Trödeln")
	lauf.pruefe(lauf.root.find_children("*", "Zone", false, false).size() == 1, "Es läuft nur diese eine Zone")
	await Zonenlauf.weg(z, lauf)


## Alle liegen. Trotzdem gibt es genug zu tun, und die Prügelei wird fällig.
func test_alle_umhauen() -> void:
	var z := await Zonenlauf.neu(lauf, 2)
	for k: Kaempfer in lauf.get_nodes_in_group("figuren"):
		if k != z.broesel and not k.liegt and not k.unverwundbar:
			k.leben = 1.0
			k.nimm_treffer(Treffer.neu(Spiel.fistus, "faust", 50).ziele(k))
	# Sonst holt ihn die Security, und das Spiel lädt mitten im Test neu
	Spiel.fistus.schutz_zeit = 999.0
	await Arena.warte(lauf, 1.0)
	for n: String in ORTE:
		_stelle(ORTE[n])
		await Arena.warte(lauf, 0.3)
		_pruefe_ziel(z, n, "Alle liegen")
	# Es fehlen Arten: Mindestens zwei Vorschläge gehen auch jetzt
	Spiel.stand.dauerhaft.club_arten = ["ko", "zerstoeren", "klauen"]
	lauf.pruefe(z.vorschlaege().size() >= 2, "Ohne einen einzigen Stehenden bleiben %d Vorschläge" % z.vorschlaege().size())
	# Nach einer Weile kommen neue Gäste
	await Arena.warte(lauf, 40.0)
	lauf.pruefe(z.zaehle_gaeste() > 3 and z.wachen.any(func(s: Variant) -> bool: return is_instance_valid(s) and not s.liegt), "Es kommt Nachschub")
	lauf.pruefe(lauf.root.find_children("*", "Zone", false, false).size() == 1, "Es läuft nur diese eine Zone")
	await Zonenlauf.weg(z, lauf)


## Die Prügelei ist fällig, er steht aber irgendwo: Sie wartet auf ihn und fängt an, sobald er die Tanzfläche betritt.
func test_pruegelei_wartet() -> void:
	var z := await Zonenlauf.neu(lauf, 2, func() -> void: Spiel.stand.dauerhaft.pruegelei_ausgeloest = true)
	for n: String in ORTE:
		_stelle(ORTE[n])
		await Arena.warte(lauf, 1.0)
		lauf.pruefe(not z.pruegelei.laeuft, "%s: Sie fängt nicht ohne ihn an" % n)
		_pruefe_ziel(z, n, "Prügelei fällig")
	_stelle(Vector3(0, 0.03, -3))
	await Arena.warte(lauf, 0.5)
	lauf.pruefe(z.pruegelei.laeuft, "Auf der Tanzfläche geht es los")
	lauf.pruefe(lauf.root.find_children("*", "Zone", false, false).size() == 1, "Es läuft nur diese eine Zone")
	await Zonenlauf.weg(z, lauf)


## Er rennt im Kampf gegen Albrecht weg. Der kommt überall hinterher.
func test_albrecht_kommt_nach() -> void:
	var z := await Zonenlauf.neu(lauf, 2, func() -> void: Spiel.stand.merker["pruegelei_gewonnen"] = true)
	z.starte_boss("broesel", 1)
	for n: String in ORTE:
		_stelle(ORTE[n])
		var kommt := false
		for i in 60 * 30:
			await lauf.physics_frame
			Spiel.koerper.leben = 100.0
			if z.broesel.abstand(Spiel.fistus) < 2.4 and absf(z.broesel.global_position.y - Spiel.fistus.global_position.y) < 1.0:
				kommt = true
				break
		lauf.pruefe(kommt, "%s: Albrecht kommt an, steht bei %s, Fistus bei %s" % [n, z.broesel.global_position.snappedf(0.1), Spiel.fistus.global_position.snappedf(0.1)])
		if not kommt:
			z.broesel.global_position = Vector3(11, 0.03, -9)
		_pruefe_ziel(z, n, "Kampf")
	lauf.pruefe(lauf.root.find_children("*", "Zone", false, false).size() == 1, "Es läuft nur diese eine Zone")
	await Zonenlauf.weg(z, lauf)


## Verliert er irgendwo, geht es an der gespeicherten Stelle weiter und nicht dort, wo er lag.
func test_verlieren() -> void:
	for fall: Array in [["", "Empore Süd"], ["pruegelei", ""], ["broesel", "Kühlraum"], ["broesel", "Raucherhof"]]:
		var z := await Zonenlauf.neu(lauf, 2, func() -> void:
			Spiel.stand.merker.speicher = fall[0]
			if fall[0] == "pruegelei":
				Spiel.stand.dauerhaft.pruegelei_ausgeloest = true
			if fall[0] == "broesel":
				Spiel.stand.merker["pruegelei_gewonnen"] = true)
		if not fall[1].is_empty():
			_stelle(ORTE[fall[1]])
			await Arena.warte(lauf, 0.3)
		lauf.pruefe(lauf.root.find_children("*", "Zone", false, false).size() == 1, "Es läuft nur diese eine Zone")
		await Zonenlauf.weg(z, lauf)
		var w := await Zonenlauf.neu(lauf, 2, func() -> void:
			Spiel.stand.merker.speicher = fall[0]
			if fall[0] == "pruegelei":
				Spiel.stand.dauerhaft.pruegelei_ausgeloest = true
			if fall[0] == "broesel":
				Spiel.stand.merker["pruegelei_gewonnen"] = true)
		await Arena.warte(lauf, 0.5)
		lauf.pruefe(Spiel.fistus.global_position.y < 0.3 and absf(Spiel.fistus.global_position.x) < 15.0, "Nach der Niederlage steht er wieder in der Halle")
		_pruefe_ziel(w, "Halle", "Neustart " + fall[0])
		await Zonenlauf.weg(w, lauf)


func _bis(frage: Callable, sekunden: float) -> bool:
	for i in int(sekunden * 60.0):
		if frage.call():
			return true
		await lauf.physics_frame
	return frage.call()


## Eine echte Niederlage in jedem Abschnitt: umfallen, Klo-Szene, Laden. Danach steht er da, wo es weitergeht.
func test_echte_niederlage() -> void:
	for fall: Array in [["", "Raucherhof", ""], ["", "Empore Süd", ""], ["pruegelei", "", "pruegelei"], ["broesel", "Kühlraum", "broesel"]]:
		var z := await Zonenlauf.neu(lauf, 2, func() -> void: Spiel.stand.merker["pruegelei_gewonnen"] = fall[0] == "broesel")
		# Wie beim Betreten der Zone
		Spiel.speichere()
		match fall[0]:
			"pruegelei":
				_stelle(Vector3(0, 0.03, -3))
				z.beginne_pruegelei()
				await Zonenlauf.einmarsch_vorbei(lauf)
				await Arena.warte(lauf, 3.0)
			"broesel":
				z.starte_boss("broesel", 1)
				await Arena.warte(lauf, 0.5)
		if not fall[1].is_empty():
			_stelle(ORTE[fall[1]])
			await Arena.warte(lauf, 0.3)
		var name_ := "%s %s" % [fall[0], fall[1]]
		lauf.pruefe(z.gegner_name() == fall[2], "%s: Gegner ist „%s\"" % [name_, z.gegner_name()])
		var vorher: int = Spiel.stand.dauerhaft.niederlagen.get(fall[2], 0)
		Spiel.fistus.schutz_zeit = 0.0
		Spiel.koerper.nimm_schaden(9999.0, false)
		lauf.pruefe(await _bis(func() -> bool: return Spiel.szene is Niederlage, 8.0), "%s: verloren" % name_)
		lauf.pruefe(await _bis(func() -> bool: return Spiel.laedt, 14.0), "%s: Danach wird geladen" % name_)
		z.queue_free()
		await _bis(func() -> bool: return not Spiel.laedt and Spiel.zone != null and Spiel.zone != z and Spiel.fistus != null, 60.0)
		var neu := Spiel.zone
		await Zonenlauf.szene_vorbei(lauf)
		await Arena.warte(lauf, 0.3)
		lauf.pruefe(neu != null and neu.nummer == 2 and Spiel.koerper.leben == 100.0, "%s: Der Club ist wieder da, mit vollem Leben" % name_)
		if neu == null:
			continue
		var o := Spiel.fistus.global_position
		lauf.pruefe(o.y < 0.3 and ClubAnbauten.in_flaeche(o, Rect2(-15, -12, 30, 24)), "%s: Er steht in der Halle, %s" % [name_, o.snappedf(0.1)])
		if not fall[2].is_empty():
			lauf.pruefe(Spiel.stand.dauerhaft.niederlagen.get(fall[2], 0) == vorher + 1, "%s: Die Niederlage zählt" % name_)
			lauf.pruefe(Spiel.stand.merker.speicher == fall[0], "%s: Weiter am Zwischenspeicher" % name_)
		_pruefe_ziel(neu, name_, "Nach der Niederlage")
		if fall[0] == "pruegelei":
			_stelle(Vector3(0, 0.03, -3))
			await Arena.warte(lauf, 0.5)
			await Zonenlauf.einmarsch_vorbei(lauf)
			lauf.pruefe(neu.pruegelei.laeuft, "Betritt er die Tanzfläche, geht die Prügelei von vorn los")
		await Zonenlauf.weg(neu, lauf)


## Landet ein Gegner auf der Bühne, wo Fistus nicht hinkommt, holt ihn das Spiel nach fünf Sekunden herunter.
func test_niemand_bleibt_auf_der_buehne() -> void:
	var z := await Zonenlauf.neu(lauf, 2, func() -> void: Spiel.stand.merker["tuersteher_besiegt"] = true)
	Spiel.fistus.schutz_zeit = 9999.0
	_stelle(Vector3(0, 0.03, -3))
	z.beginne_pruegelei()
	await Zonenlauf.einmarsch_vorbei(lauf)
	await _bis(func() -> bool: return z.pruegelei._gegner.size() == 3, 5.0)
	var g: Array = z.pruegelei._gegner.duplicate()
	for i in g.size():
		g[i].global_position = [Vector3(0, 1.15, -15), Vector3(-6, 1.15, -12.4), Vector3(6, 0.05, -11.75)][i]
	await Arena.warte(lauf, 7.5)
	lauf.pruefe(g.all(func(s: Security) -> bool: return s.global_position.z > -11.6), "Alle drei sind wieder unten: %s" % [g.map(func(s: Security) -> Vector3: return s.global_position.snappedf(0.1))])
	await Zonenlauf.weg(z, lauf)
	z = await Zonenlauf.neu(lauf, 2)
	Spiel.fistus.schutz_zeit = 9999.0
	z.starte_boss("broesel", 1)
	await Arena.warte(lauf, 0.5)
	z.broesel.global_position = Vector3(3, 1.15, -15)
	await Arena.warte(lauf, 7.5)
	lauf.pruefe(z.broesel.global_position.z > -11.6 and z.broesel.kampf_laeuft, "Albrecht auch: %s" % z.broesel.global_position.snappedf(0.1))
	await Zonenlauf.weg(z, lauf)


## Das Duo fällt aus der Welt oder ist ganz weg: Die Prügelei bleibt gewinnbar.
func test_duo_verschwindet() -> void:
	var z := await Zonenlauf.neu(lauf, 2, func() -> void: Spiel.stand.dauerhaft.messer = true)
	Spiel.fistus.schutz_zeit = 9999.0
	_stelle(Vector3(0, 0.03, -3))
	z.beginne_pruegelei()
	await Zonenlauf.einmarsch_vorbei(lauf)
	await _bis(func() -> bool: return z.pruegelei.huckepack != null, 5.0)
	z.pruegelei.huckepack.global_position = Vector3(0, -30, 0)
	await Arena.warte(lauf, 0.5)
	var h: Huckepack = z.pruegelei.huckepack
	lauf.pruefe(z.pruegelei.laeuft and h.global_position.y > -0.5 and h.global_position.y < 0.5, "Aus der Welt gefallen, wieder da: %s" % h.global_position.snappedf(0.1))
	h.queue_free()
	await Arena.warte(lauf, 0.5)
	lauf.pruefe(not z.pruegelei.laeuft and Spiel.stand.merker.pruegelei_gewonnen, "Ganz weg: Die Prügelei ist gewonnen")
	_pruefe_ziel(z, "Halle", "Nach dem Duo")
	await Zonenlauf.weg(z, lauf)
	# Ohne Messer kommt erst die Szene, dann der Sieg
	z = await Zonenlauf.neu(lauf, 2)
	Spiel.fistus.schutz_zeit = 9999.0
	_stelle(Vector3(0, 0.03, -3))
	z.beginne_pruegelei()
	await Zonenlauf.einmarsch_vorbei(lauf)
	await _bis(func() -> bool: return z.pruegelei.huckepack != null, 5.0)
	z.pruegelei.huckepack.queue_free()
	lauf.pruefe(await _bis(func() -> bool: return Spiel.szene is Messerszene, 5.0), "Ohne Messer kommt erst die Messer-Szene")
	await Zonenlauf.szene_vorbei(lauf)
	await Arena.warte(lauf, 0.5)
	lauf.pruefe(Spiel.stand.dauerhaft.messer and not z.pruegelei.laeuft, "Danach ist die Prügelei gewonnen, und er hat das Messer")
	await Zonenlauf.weg(z, lauf)
