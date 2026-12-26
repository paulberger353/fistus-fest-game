extends RefCounted
## Was die Prüfung von 0.2.6 vermisst hat: Klänge, Bühne, Bierpong, Theke, Friedliche, Kampfplätze.

var lauf: SceneTree

## Raum -> Stelle, an der nichts herumsteht
const RAEUME := {"Halle": Vector3(4.0, 0, 6.6), "Tanzfläche": Vector3(0, 0, -3), "Chill-Ecke": Vector3(12, 0, 9), "Klos": Vector3(3, 0, 15), "Kühlraum": Vector3(-20.6, 0, -5),
	"Leergutgang": Vector3(-17, 0, 2), "Spielecke": Vector3(-3, 0, 14.2), "Gasse": Vector3(14.6, 0, 15.6), "Feuertonne": Vector3(22, 0, 1), "Empore": Vector3(-13.4, 3.7, -6.6)}
const KLINGT := {"Halle": "holz", "Tanzfläche": "leuchtboden", "Chill-Ecke": "teppich", "Klos": "nass", "Kühlraum": "fliesen", "Leergutgang": "beton", "Spielecke": "teppich",
	"Gasse": "asphalt", "Feuertonne": "kies", "Empore": "metall"}


func _treffer(schaden: float) -> Treffer:
	return Treffer.neu(Spiel.fistus, "faust", schaden)


func _stelle(ort: Vector3) -> void:
	Spiel.fistus.velocity = Vector3.ZERO
	Spiel.fistus.global_position = ort


## Hört mit, was wer sagt, bis die Zone weg ist
func _hoere(z: Zone, wer: Callable) -> Array:
	var gesagt := []
	Ereignisse.sprechblase.connect(func(w: Node3D, text: String, _d: float) -> void:
		if is_instance_valid(z) and w == wer.call():
			gesagt.append(text))
	return gesagt


## Jeder Raum klingt anders, und jeder Klang ist auch da
func test_boden_klingt() -> void:
	for nummer: int in [2, 4]:
		var z := await Zonenlauf.neu(lauf, nummer)
		for n: String in RAEUME:
			var klang: String = z.schritt_bei(RAEUME[n])
			lauf.pruefe(klang == "schritt_" + KLINGT[n], "Zone %d, %s klingt nach %s: %s" % [nummer, n, KLINGT[n], klang])
			lauf.pruefe(Ton.gibt_es(klang), "%s gibt es" % klang)
		lauf.pruefe(z.schritt_bei(Vector3(-4, 3.7, 10.7)) == "schritt_teppich" and z.schritt_bei(Vector3(16, 1.8, 5)) == "schritt_metall", "Oben liegt ein Teppich, die Außentreppe ist aus Stahl")
		await Zonenlauf.weg(z, lauf)


## L-CLUB-15: Fliegt etwas auf die Bühne, meldet sich Detlef, aber nicht bei jeder Flasche
func test_wurf_auf_die_buehne() -> void:
	var z := await Zonenlauf.neu(lauf, 2)
	Spiel.fistus.schutz_zeit = 999.0
	z._durchsage = 999.0
	var gesagt := _hoere(z, func() -> Node3D: return z.ingo)
	var satz := Texte.text("ingo.beworfen")
	# In die andere Richtung stört es ihn nicht
	_stelle(Vector3(0, 0.03, 6.5))
	Spiel.fistus.schaue_an(Vector3(0, 1.0, 12))
	Spiel.hand = Sache.neu("flasche_braun")
	Spiel.fistus.haende.wirf()
	await Arena.warte(lauf, 3.0)
	lauf.pruefe(not satz in gesagt, "Ein Wurf an die Wand lässt ihn kalt")
	_stelle(Vector3(0, 0.03, -9.5))
	Spiel.fistus.schaue_an(Vector3(0, 2.4, -16))
	for i in 3:
		Spiel.hand = Sache.neu("flasche_braun")
		Spiel.fistus.haende.wirf()
		await Arena.warte(lauf, 3.0)
	lauf.pruefe(gesagt.count(satz) == 1, "Drei Flaschen, ein Kommentar: %s" % [gesagt])
	await Arena.warte(lauf, Werte.zahl("zonen", "zone2.beworfen_pause") - 8.0)
	# Von der Empore aus zählt es genauso
	_stelle(Vector3(-13.3, ClubAnbauten.OBEN + 0.03, -9.4))
	Spiel.fistus.schaue_an(Vector3(-2, 3.2, -13.5))
	Spiel.hand = Sache.neu("flasche_braun")
	Spiel.fistus.haende.wirf()
	await Arena.warte(lauf, 3.0)
	lauf.pruefe(gesagt.count(satz) == 2, "Auch von der Empore: %d" % gesagt.count(satz))
	# Im Kampf hat er andere Sorgen
	z.funde._beworfen_pause = 0.0
	z.broesel.kampf_laeuft = true
	z.wurf_landet(Vector3(0, 1.2, -16))
	await Arena.warte(lauf, 1.0)
	z.broesel.kampf_laeuft = false
	lauf.pruefe(gesagt.count(satz) == 2, "Im Kampf gegen Albrecht schweigt er")
	await Zonenlauf.weg(z, lauf)


func _winkel_zu_fistus(g: Node3D) -> float:
	var weg := Spiel.fistus.global_position - g.global_position
	weg.y = 0
	return rad_to_deg((-g.global_basis.z).angle_to(weg.normalized()))


## L-CLUB-10: Einladung, fünf Sekunden trinken, 40 Pegel, und alle vier starren ihn fassungslos an
func test_bierpong() -> void:
	var z := await Zonenlauf.neu(lauf, 2)
	Spiel.fistus.schutz_zeit = 999.0
	var gesagt := _hoere(z, func() -> Node3D: return z.spieler[0])
	_stelle(Vector3(-7.6, 0.03, -1.4))
	Spiel.fistus.schaue_an(z.bierpong.global_position)
	await Arena.warte(lauf, 0.5)
	lauf.pruefe(gesagt.any(func(s: String) -> bool: return s in Texte.alle("bierpong.einladung")), "Unter drei Metern laden sie ihn ein")
	lauf.pruefe(z.spieler.size() == 4, "Vier Spieler")
	Spiel.koerper.pegel = 20.0
	z.bierpong.benutze(Spiel.fistus)
	await Arena.warte(lauf, 1.5)
	for i in 3:
		for g: Gast in z.spieler:
			lauf.pruefe(_winkel_zu_fistus(g) < 12.0 and g.figur.mimik._befehl == "fassungslos" and g.figur.mimik._befehl_rest > 0.0, "Nach %.1f s schaut %s ihn fassungslos an: %.0f Grad" % [1.5 + i * 1.5, g.kennung, _winkel_zu_fistus(g)])
		await Arena.warte(lauf, 1.5)
	lauf.pruefe(not z.bierpong.aktiv, "Nach fünf Sekunden sind alle Becher leer")
	await Arena.warte(lauf, 4.0)
	lauf.pruefe(absf(Spiel.koerper.pegel - 60.0) < 3.0, "40 Pegel dazu: %.0f" % Spiel.koerper.pegel)
	lauf.pruefe(z.spieler.all(func(g: Gast) -> bool: return g.starrt <= 0.0 and _winkel_zu_fistus(g) > 12.0), "Danach stehen sie wieder um ihren Tisch")
	await Zonenlauf.weg(z, lauf)


## L-CLUB-04: Auf die Bühne kommt er nicht, egal ob er läuft, ausweicht oder von der Empore anläuft
func test_buehne_unerreichbar() -> void:
	var z := await Zonenlauf.neu(lauf, 2)
	Spiel.fistus.schutz_zeit = 999.0
	var unten := [-9.0, -7.8, -5.0, 0.0, 5.0, 7.8, 9.0]
	for i in unten.size() + 1:
		var oben: bool = i == unten.size()
		var x: float = -12.9 if oben else unten[i]
		_stelle(Vector3(x, ClubAnbauten.OBEN + 0.03 if oben else 0.03, -9.6))
		Spiel.fistus.schaue_an(Vector3(0 if oben else x, 1.6, -30))
		Input.action_press("vor")
		for k in 5:
			await Arena.warte(lauf, 0.35)
			Input.action_press("ausweichen")
			await Arena.warte(lauf, 0.1)
			Input.action_release("ausweichen")
		Input.action_release("vor")
		var o := Spiel.fistus.global_position
		lauf.pruefe(o.z > -12.0 and not ClubAnbauten.in_flaeche(o, ClubAnbauten.BUEHNE), "%s bei x = %.1f: Er bleibt vor der Bühne, %s" % ["Oben" if oben else "Unten", x, o.snappedf(0.1)])
	await Zonenlauf.weg(z, lauf)


## L-CLUB-03: Greta im Club und Bernd auf dem Vorplatz lassen ihn drei Minuten in Ruhe, solange er nichts tut
func test_friedlich() -> void:
	for fall: Array in [[2, "runa"], [1, "malte"]]:
		var z := await Zonenlauf.neu(lauf, fall[0])
		var wer: Gegner = null
		for k: Kaempfer in lauf.get_nodes_in_group("figuren"):
			if k.kennung == fall[1]:
				wer = k
		lauf.pruefe(wer != null, "%s ist da" % fall[1])
		if wer == null:
			continue
		var vorn: Vector3 = wer.global_position - wer.global_basis.z * 1.8
		_stelle(Vector3(vorn.x, 0.03, vorn.z))
		var griff_an := []
		Ereignisse.treffer.connect(func(t: Treffer, ziel: Node) -> void:
			if ziel == Spiel.fistus and is_instance_valid(wer) and t.taeter == wer:
				griff_an.append(t.angriff))
		var wurde := false
		for i in 180:
			await Arena.warte(lauf, 1.0)
			wurde = wurde or wer.wuetend or not wer.angriff.is_empty()
		lauf.pruefe(not wurde and griff_an.is_empty(), "%s bleibt drei Minuten friedlich" % fall[1])
		lauf.pruefe(is_instance_valid(wer) and wer.abstand(Spiel.fistus) < 8.0, "und Fistus stand die ganze Zeit dabei: %.1f m" % wer.abstand(Spiel.fistus))
		await Zonenlauf.weg(z, lauf)


func _an_die_theke(z: Zone) -> void:
	for k: Kaempfer in lauf.get_nodes_in_group("figuren"):
		if k is Gegner:
			k.beruhige_dich()
	z.ralle._erwischt_pause = 0.0
	z.ralle.umgedreht = false
	z.ralle._wechsel = 99.0
	z._an_der_theke()


## L-CLUB-07: Er haut selbst mit dem Lappen zu, umgedreht merkt er nichts, und liegt er, gehört die Theke Fistus
func test_spitzer() -> void:
	var z := await Zonenlauf.neu(lauf, 2)
	var r: Ralle = z.ralle
	Spiel.fistus.schutz_zeit = 0.0
	_stelle(Vector3(-9.8, 0.03, -2.6))
	r._wechsel = 99.0
	r.umgedreht = true
	z._an_der_theke()
	lauf.pruefe(not r.wuetend, "Umgedreht merkt er nichts")
	_an_die_theke(z)
	lauf.pruefe(r.wuetend, "Erwischt")
	# Nur er, die aufgehetzten Gäste bleiben draußen
	for k: Kaempfer in lauf.get_nodes_in_group("figuren"):
		if k is Gast and k != r:
			(k as Gast).beruhige_dich()
	var lappen := []
	Ereignisse.treffer.connect(func(t: Treffer, ziel: Node) -> void:
		if is_instance_valid(r) and ziel == Spiel.fistus and t.taeter == r:
			lappen.append(t.angriff))
	for i in 25:
		await Arena.warte(lauf, 1.0)
		Spiel.koerper.leben = 100.0
		if not lappen.is_empty():
			break
	lauf.pruefe("ralle_lappen" in lappen, "Er kommt herum und haut selbst mit dem Lappen zu: %s" % [lappen])
	r.nimm_treffer(_treffer(9999.0).ziele(r))
	await Arena.warte(lauf, 1.0)
	lauf.pruefe(r.liegt, "Dann liegt er")
	for i in 3:
		_an_die_theke(z)
		await Arena.warte(lauf, 0.3)
	var boese := lauf.get_nodes_in_group("figuren").filter(func(k: Kaempfer) -> bool: return k is Gast and k.wuetend)
	lauf.pruefe(boese.is_empty(), "Liegt er, stört sich keiner mehr am Zapfhahn: %d" % boese.size())
	_stelle(Vector3(-12.6, 0.03, -4))
	await Arena.warte(lauf, 2.0)
	lauf.pruefe(not r.wuetend and lauf.get_nodes_in_group("figuren").filter(func(k: Kaempfer) -> bool: return k is Gast and k.wuetend).is_empty(), "Auch hinter der Theke nicht")
	lauf.pruefe(not z.theke.stuecke().is_empty() and z.zapfhahn.aktiv, "Und es gibt noch etwas zu holen")
	await Zonenlauf.weg(z, lauf)


## L-CLUB-08: Spitzer, Greta und Vivi haben nichts miteinander zu tun, und keiner versperrt den Weg hinter die Theke
func test_unabhaengig() -> void:
	for wen: String in ["ralle", "runa", "vivi", "konstantin"]:
		var z := await Zonenlauf.neu(lauf, 2)
		Spiel.fistus.schutz_zeit = 999.0
		var alle := {"ralle": z.ralle, "runa": z.runa, "vivi": z.vivi, "konstantin": z.konstantin}
		var opfer: Gast = alle[wen]
		var vorn: Vector3 = opfer.global_position - opfer.global_basis.z * 1.1
		_stelle(Vector3(vorn.x, 0.03, vorn.z))
		opfer.nimm_treffer(_treffer(5.0).ziele(opfer))
		await Arena.warte(lauf, 1.5)
		for n: String in alle:
			if n != wen:
				lauf.pruefe(is_instance_valid(alle[n]) and not alle[n].wuetend and not alle[n].liegt, "%s getroffen: %s lässt das kalt" % [wen, n])
		opfer.nimm_treffer(_treffer(9999.0).ziele(opfer))
		await Arena.warte(lauf, 0.6)
		lauf.pruefe(opfer.liegt or not is_instance_valid(opfer), "%s lässt sich allein besiegen" % wen)
		await Zonenlauf.weg(z, lauf)
	# Zu Fuß von der Halle hinter die Theke, während Greta daneben klebt
	var y := await Zonenlauf.neu(lauf, 2)
	Spiel.fistus.schutz_zeit = 999.0
	_stelle(Vector3(-7.4, 0.03, -9.4))
	Input.action_press("vor")
	for i in 60 * 12:
		var o := Spiel.fistus.global_position
		if o.x < -12.2 and o.z > -6.0:
			break
		var weg := NavigationServer3D.map_get_path(y.get_world_3d().navigation_map, o, Vector3(-12.6, 0, -5), true)
		if weg.size() > 1:
			Spiel.fistus.schaue_an(Vector3(weg[1].x, o.y + 1.6, weg[1].z))
		await lauf.physics_frame
	Input.action_release("vor")
	lauf.pruefe(Spiel.fistus.global_position.x < -12.0 and Spiel.fistus.global_position.z > -7.0, "Der Weg hinter die Theke ist frei: %s" % Spiel.fistus.global_position.snappedf(0.1))
	await Zonenlauf.weg(y, lauf)


## L-GAST-04: Vivi filmt und kommentiert, was näher als zehn Meter passiert
func test_vivis_umkreis() -> void:
	var z := await Zonenlauf.neu(lauf, 2)
	Spiel.fistus.schutz_zeit = 999.0
	var gesagt := _hoere(z, func() -> Node3D: return z.vivi)
	for fall: Array in [[6.0, true], [9.0, true], [11.0, false]]:
		gesagt.clear()
		z.vivi._satzpause = 0.0
		Ereignisse.schandtat.emit("zerstoeren", z.vivi.handy.global_position + Vector3(-fall[0], 0, 0), null)
		await Arena.warte(lauf, 0.2)
		lauf.pruefe(gesagt.is_empty() != fall[1], "%.0f m entfernt: %s" % [fall[0], gesagt])
		await Arena.warte(lauf, 5.0)
	await Zonenlauf.weg(z, lauf)


## Fest im Weg? Umtretbares zählt nicht, und um die Feuertonne wird gekämpft. Gemessen von Kniehöhe bis Kopfhöhe.
func _im_weg(z: Zone, r: Rect2) -> Array:
	var form := BoxShape3D.new()
	form.size = Vector3(r.size.x - 0.04, 1.4, r.size.y - 0.04)
	var f := PhysicsShapeQueryParameters3D.new()
	f.shape = form
	f.collision_mask = Kaempfer.EBENE_WELT
	f.transform.origin = Vector3(r.get_center().x, 1.1, r.get_center().y)
	return z.get_world_3d().direct_space_state.intersect_shape(f, 64).map(func(t: Dictionary) -> Node3D: return t.collider).filter(func(n: Node3D) -> bool:
		return not n is Zerstoerbar and Vector2(n.global_position.x - ClubUmbau.FEUER.x, n.global_position.z - ClubUmbau.FEUER.z).length() > 0.5)


## Drei Kampfplätze, mindestens 8 × 8 m frei, jeder mit zwei Ausgängen an verschiedenen Stellen
func test_kampfplaetze() -> void:
	var z := await Zonenlauf.neu(lauf, 2)
	Spiel.fistus.schutz_zeit = 999.0
	var karte := z.get_world_3d().navigation_map
	var hinaus := [[Vector3(-8.2, 0, 3.2), Vector3(9.5, 0, 3.4)], [Vector3(0, 0, -3), Vector3(11.5, 0, 0.5)], [Vector3(13.4, 0, 0), Vector3(16.6, 0, 13.5)]]
	lauf.pruefe(ClubAnbauten.KAMPFPLAETZE.size() == 3, "Drei Kampfplätze")
	for i in ClubAnbauten.KAMPFPLAETZE.size():
		var r: Rect2 = ClubAnbauten.KAMPFPLAETZE[i]
		lauf.pruefe(r.size.x >= 8.0 and r.size.y >= 8.0, "Platz %d ist %s groß" % [i, r.size])
		lauf.pruefe(_im_weg(z, r).is_empty(), "Platz %d ist frei: %s" % [i, _im_weg(z, r).map(func(n: Node3D) -> Vector3: return n.global_position.snappedf(0.1))])
		var mitte := Vector3(r.get_center().x, 0, r.get_center().y)
		if i == 2:
			mitte += Vector3(-2, 0, 0)
		var raus := []
		for ziel: Vector3 in hinaus[i]:
			var weg := NavigationServer3D.map_get_path(karte, mitte, ziel, true)
			lauf.pruefe(not weg.is_empty() and Vector2(weg[-1].x - ziel.x, weg[-1].z - ziel.z).length() < 0.6, "Platz %d: Ein Weg führt nach %s" % [i, ziel])
			for k in range(1, weg.size()):
				if r.has_point(Vector2(weg[k - 1].x, weg[k - 1].z)) and not r.has_point(Vector2(weg[k].x, weg[k].z)):
					raus.append(weg[k])
		lauf.pruefe(raus.size() == 2 and raus[0].distance_to(raus[1]) > 3.0, "Platz %d: zwei Ausgänge, %s" % [i, raus])
	await Zonenlauf.weg(z, lauf)
