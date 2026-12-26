extends RefCounted
## Der Raum der Zone 4: Kanten, Rundwege, Kampfplatz, und dass man nirgends festhängt (L-BUEHNE-01, L-ZONE-14)

const B := 1.02
const O := 4.82
const U := -1.58

var lauf: SceneTree


func _bis(frage: Callable, sekunden: float) -> bool:
	for i in int(sekunden * 60.0):
		if frage.call():
			return true
		await lauf.physics_frame
	return frage.call()


## Läuft mit 6 m/s stur in eine Richtung und merkt sich den tiefsten Punkt
func _renne(von: Vector3, hin: Vector3, bilder: int) -> float:
	var f := Spiel.fistus
	f.global_position = von
	var tief := von.y
	for i in bilder:
		await lauf.physics_frame
		f.velocity = hin * 6.0 + Vector3(0, -1, 0)
		f.move_and_slide()
		tief = minf(tief, f.global_position.y)
	return tief


## L-BUEHNE-01: Hundertmal gegen jede Kante, nie steht er tiefer als vorher und nie außerhalb.
func test_kanten() -> void:
	var z := await Zonenlauf.neu(lauf, 4)
	z.ingo.set_physics_process(false)
	Spiel.fistus.schutz_zeit = 9999.0
	var zufall := RandomNumberGenerator.new()
	zufall.seed = 5
	# Name, von, bis, Richtung zur Kante, erlaubter Bereich, Höhe
	var loch := Rect2(BuehnenPlan.AB.x + 0.05, BuehnenPlan.AB_BIS + 0.05, BuehnenPlan.AB.y - BuehnenPlan.AB.x - 0.1, BuehnenPlan.AB_VON - BuehnenPlan.AB_BIS - 0.1)
	var kanten := [
		["Vorderkante", Vector3(-6, B, -13.3), Vector3(6, B, -13.3), Vector3.BACK, Rect2(-8, -24, 16, 12), B],
		["Brücke zum Saal", Vector3(-12, O, -12.9), Vector3(12, O, -12.9), Vector3.BACK, Rect2(-13, -14.5, 26, 2.3), O],
		["Brücke zur Bühne", Vector3(-11, O, -13.0), Vector3(11, O, -13.0), Vector3.FORWARD, Rect2(-13, -14.5, 26, 2.3), O],
		["Loch im Osten", Vector3(9.3, B, -17.5), Vector3(9.3, B, -14.3), Vector3.RIGHT, Rect2(8, -22, 5, 10), B],
		["Loch im Westen", Vector3(-9.3, B, -17.5), Vector3(-9.3, B, -14.3), Vector3.LEFT, Rect2(-13, -22, 5, 10), B],
		["Loch von hinten", Vector3(10.2, B, -18.7), Vector3(11.1, B, -18.7), Vector3.BACK, Rect2(8, -22, 5, 10), B]]
	for k: Array in kanten:
		var gefallen := 0
		var draussen := 0
		for n in 100:
			var von: Vector3 = k[1].lerp(k[2], zufall.randf())
			var hin: Vector3 = k[3].rotated(Vector3.UP, zufall.randf_range(-0.6, 0.6))
			if n % 4 == 0:
				Spiel.fistus.stosse(hin * 9.0)
			if await _renne(von, hin, 14) < k[5] - 0.3:
				gefallen += 1
			var o := Spiel.fistus.global_position
			if not k[4].grow(0.05).has_point(Vector2(o.x, o.z)) or k[5] == B and loch.has_point(Vector2(absf(o.x), o.z)):
				draussen += 1
		lauf.pruefe(gefallen == 0 and draussen == 0, "%s: von 100 fallen %d, stehen draußen %d" % [k[0], gefallen, draussen])
	await Zonenlauf.weg(z, lauf)


## Geht zu Fuß von Punkt zu Punkt, so wie das Wegenetz ihn führt
func _wandere(ziel: Vector3) -> bool:
	var f := Spiel.fistus
	var karte := f.get_world_3d().navigation_map
	for i in 1500:
		if f.global_position.distance_to(ziel) < 0.7:
			return true
		var weg := NavigationServer3D.map_get_path(karte, f.global_position, ziel, true)
		var punkt := ziel
		for p in weg:
			if Vector2(p.x - f.global_position.x, p.z - f.global_position.z).length() > 0.3:
				punkt = p
				break
		var hin := (punkt - f.global_position).slide(Vector3.UP).normalized()
		for n in 3:
			await lauf.physics_frame
			f.velocity = hin * 4.0 + Vector3(0, -4, 0)
			f.move_and_slide()
	return false


## Beide Rundwege zu Fuß: über die Brücke hin, unter der Bühne zurück
func test_rundwege() -> void:
	var z := await Zonenlauf.neu(lauf, 4)
	z.ingo.set_physics_process(false)
	Spiel.fistus.schutz_zeit = 9999.0
	z.ingo.global_position = Vector3(-6.5, B, -20.5)
	for s: Array in [["Brücke Ost", Vector3(11, O, -13)], ["Brücke Mitte", Vector3(0, O, -13)], ["Brücke West", Vector3(-11, O, -13)], ["Seitenbühne West", Vector3(-9, B, -20)],
			["Unterbühne West", Vector3(-6, U, -18.5)], ["Unterbühne Mitte", Vector3(0, U, -18.5)], ["Unterbühne Ost", Vector3(6, U, -18.5)], ["Seitenbühne Ost", Vector3(9, B, -20)],
			["Hauptbühne", Vector3(0, B, -17)], ["durchs Westportal", Vector3(-9, B, -18)]]:
		lauf.pruefe(await _wandere(s[1]), "Zu Fuß: %s, er steht bei %s" % [s[0], Spiel.fistus.global_position.snappedf(0.1)])
	await Zonenlauf.weg(z, lauf)


## Der Kampfplatz ist leer, und zu beiden Portalen führt ein Weg.
func test_kampfplatz() -> void:
	var z := await Zonenlauf.neu(lauf, 4)
	Spiel.fistus.global_position = Vector3(9, B, -21)
	z.ingo.global_position = Vector3(-9, B, -20)
	await lauf.physics_frame
	await lauf.physics_frame
	var raum := z.get_world_3d().direct_space_state
	var r := BuehnenPlan.KAMPF
	lauf.pruefe(r.size.x >= 8.0 and r.size.y >= 8.0, "8 × 8 m")
	var belegt := []
	var x := r.position.x
	while x <= r.end.x:
		var t := r.position.y
		while t <= r.end.y:
			if not raum.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(x, 3.4, t), Vector3(x, 1.05, t))).is_empty():
				belegt.append(Vector2(x, t))
			t += 0.25
		x += 0.25
	lauf.pruefe(belegt.is_empty(), "Nichts steht darauf: %s" % [belegt.slice(0, 6)])
	var karte := z.get_world_3d().navigation_map
	for s: float in [-9.0, 9.0]:
		var weg := NavigationServer3D.map_get_path(karte, Vector3(0, B, -16), Vector3(s, B, -19.5), true)
		lauf.pruefe(weg.size() > 0 and weg[-1].distance_to(Vector3(s, B, -19.5)) < 0.8, "Ausgang bei %.0f" % s)
	await Zonenlauf.weg(z, lauf)


## Fistus drückt sich: Udo bleibt auf der Bühne, heilt nicht, leert das Pult nicht und trifft nicht durch den Boden.
func test_abseits() -> void:
	for wo: Array in [["Brücke", Vector3(3, O, -13), true], ["Unterbühne", Vector3(0, U, -18), false], ["Seitenbühne Ost", Vector3(9.2, B, -14), false], ["Seitenbühne West", Vector3(-9.2, B, -14), false]]:
		var z := await Zonenlauf.neu(lauf, 4)
		z.starte_boss("ingo", 1)
		var i: Ingo = z.ingo
		_hau(i, 901.0)
		await Arena.warte(lauf, 1.2)
		var f := Spiel.fistus
		f.schutz_zeit = 0.0
		f.global_position = wo[1]
		var leben := i.leben
		var pult: int = z.pult.rest()
		var platten := {}
		var geworfen := 0
		var fort := false
		var staub := 0
		for n in 40 * 60:
			await lauf.physics_frame
			Spiel.koerper.leben = 100.0 if wo[2] else Spiel.koerper.leben
			fort = fort or not BuehnenPlan.auf_der_buehne(i.global_position)
			if n % 60 == 0 and z.has_node("Staub"):
				staub += 1
			for p in z.find_children("*", "Platte", false, false):
				if not platten.has(p.get_instance_id()):
					platten[p.get_instance_id()] = true
					geworfen += 1
		lauf.pruefe(not fort, "%s: Udo bleibt auf der Hauptbühne: %s" % [wo[0], i.global_position.snappedf(0.1)])
		lauf.pruefe(i.leben == leben and z.pult.rest() == pult and i.kampf_laeuft, "%s: Sein Leben und sein Vorrat bleiben, wie sie sind" % wo[0])
		lauf.pruefe((staub > 0) == (wo[0] == "Unterbühne"), "%s: Staub rieselt %d-mal" % [wo[0], staub])
		if wo[2]:
			lauf.pruefe(geworfen >= 5, "%s: Er sieht ihn und wirft: %d" % [wo[0], geworfen])
		else:
			lauf.pruefe(Spiel.koerper.leben == 100.0, "%s: Hier trifft ihn nichts" % wo[0])
		f.global_position = Vector3(5, B, -17.5)
		f.schutz_zeit = 999.0
		lauf.pruefe(await _bis(func() -> bool: return i.abstand(f) < 2.5 or not i.angriff.is_empty(), 6.0), "%s: Zurück auf der Bühne geht es weiter" % wo[0])
		await Zonenlauf.weg(z, lauf)


func _hau(k: Kaempfer, schaden: float) -> void:
	k.wechsel_zeit = 0.0
	k.nimm_treffer(Treffer.neu(Spiel.fistus, "faust", schaden))


## Wo Fistus auch steckt: Der Trip findet auf der Hauptbühne statt, mit Bier in Reichweite und zuen Portalen.
func test_trip_von_ueberall() -> void:
	for wo: Vector3 in [Vector3(3, O, -13), Vector3(0, U, -18), Vector3(-9.2, B, -14)]:
		var z := await Zonenlauf.neu(lauf, 4)
		Spiel.stand.dauerhaft.angriffe.append("raserei")
		Spiel.fistus.schutz_zeit = 999.0
		z.starte_boss("ingo", 2)
		await Arena.warte(lauf, 0.2)
		Spiel.fistus.global_position = wo
		_hau(z.ingo, 5000.0)
		await _bis(func() -> bool: return Spiel.szene is Uebergang, 1.0)
		Spiel.szene.ende()
		lauf.pruefe(await _bis(func() -> bool: return z.trip.teil == Trip.Teil.KAMPF, 3.0), "Der Trip beginnt")
		var f := Spiel.fistus
		lauf.pruefe(BuehnenPlan.auf_der_buehne(f.global_position), "Von %s auf die Hauptbühne: %s" % [wo, f.global_position])
		lauf.pruefe(_bier_nah(z) < 9.0, "Mit Bier auf derselben Ebene, %.1f m" % _bier_nah(z))
		for s: float in [-1.0, 1.0]:
			await _renne(Vector3(s * 6.0, B, -19.5), Vector3(s, 0, 0), 60)
			lauf.pruefe(BuehnenPlan.auf_der_buehne(f.global_position), "Durchs Portal kommt er jetzt nicht: %s" % f.global_position)
		await Zonenlauf.weg(z, lauf)


## Weg zum nächsten Bier auf der Hauptbühne
func _bier_nah(z: Zone) -> float:
	var weit := INF
	for n in lauf.get_nodes_in_group("benutzbar"):
		if n is Vorrat.Stueck and n.sache.art == "flasche_braun" and BuehnenPlan.auf_der_buehne(n.global_position):
			weit = minf(weit, n.global_position.distance_to(Spiel.fistus.global_position))
	return weit


## Wer trödelt, wird nach 20 s angesagt. Das Bier liegt ums Eck. Niederlagen prüft test_buehne_festhaengen.
func test_troedeln() -> void:
	var z := await Zonenlauf.neu(lauf, 4)
	lauf.pruefe(absf(z.start.y - 1.02) < 0.05 and _bier_nah(z) < 4.5, "Er beginnt auf der Höhe der Hauptbühne, Bier nach %.1f m" % _bier_nah(z))
	await Arena.warte(lauf, 15.0)
	lauf.pruefe(not z.ingo.kampf_laeuft, "Nach 15 s wartet Udo noch")
	lauf.pruefe(z.wegziel().is_finite(), "Und die Marke zeigt auf ihn")
	lauf.pruefe(await _bis(func() -> bool: return z.ingo.kampf_laeuft, 9.0), "Dann fängt er ohne ihn an")
	lauf.pruefe(Spiel.koerper.leben == 100.0, "Niemand tut ihm etwas")
	await Zonenlauf.weg(z, lauf)


## Vier Dinge zum Finden: Applaus vom Band, Konfetti, Perücken, Stulle (L-WELT-03)
func test_funde() -> void:
	var z := await Zonenlauf.neu(lauf, 4)
	var f := Spiel.fistus
	f.schutz_zeit = 999.0
	lauf.pruefe(not z.get_node("Jubelband").aktiv and not z.get_node("Jubelband").grund.is_empty(), "Vor dem Kampf bleibt das Band liegen und nennt den Grund")
	z.starte_boss("ingo", 1)
	await Arena.warte(lauf, 0.3)
	lauf.pruefe(z.get_node("Jubelband").aktiv, "Im Kampf geht es")
	var taten: Array[String] = []
	var tat := func(art: String, _o: Vector3, _w: Variant) -> void: taten.append(art)
	Ereignisse.schandtat.connect(tat)
	f.global_position = Vector3(-3, U, -19.6)
	await lauf.physics_frame
	z.get_node("Jubelband").benutze(f)
	lauf.pruefe(await _bis(func() -> bool: return z.ingo.verbeugt_zeit > 0.0, 2.0), "Beim Applaus verbeugt sich Udo")
	lauf.pruefe(z.ingo.offen_zeit >= 7.0 and not z.get_node("Jubelband").aktiv, "Er ist offen, und das Band ist durch: %.1f s" % z.ingo.offen_zeit)
	z.ingo.global_position = Vector3(0, B, -17)
	var weg := 0.0
	for p in [[Vector3(-10.65, U, -18.5)], [Vector3(-9, B, -18.8)], [Vector3(-2, B, -17.5)]]:
		var ab := f.global_position
		lauf.pruefe(await _wandere(p[0]), "Der Weg hinauf bis %s" % p[0])
		weg += ab.distance_to(p[0])
	lauf.pruefe(weg / Werte.zahl("fistus", "bewegung.rennen") < Werte.zahl("bosse", "ingo.verbeugen") - 1.5, "%.0f m schafft er rennend, solange Udo sich verbeugt" % weg)
	z.ingo.set_physics_process(false)
	f.global_position = Vector3(0, O, -13)
	z.get_node("Kanone").benutze(f)
	await _bis(func() -> bool: return "konfetti" in taten, 2.0)
	lauf.pruefe(taten == ["konfetti"] and not z.get_node("Kanone").aktiv, "Die Kanone zündet einmal: %s" % [taten])
	f.global_position = Vector3(-12.0, O, -13.1)
	Spiel.koerper.leben = 50.0
	z.get_node("Stulle").benutze(f)
	await _bis(func() -> bool: return not z.get_node("Stulle").aktiv, 3.0)
	lauf.pruefe(absf(Spiel.koerper.leben - 60.0) < 1.0, "Die Stulle gibt 10 Leben: %.1f" % Spiel.koerper.leben)
	var regal: Zerstoerbar = z.find_child("Peruecken", true, false)
	regal.pinkel_an(5.0)
	lauf.pruefe(regal.kaputt and taten == ["konfetti", "peruecken"], "Das Regal fällt, auch angepinkelt: %s" % [taten])
	Ereignisse.schandtat.disconnect(tat)
	await Zonenlauf.weg(z, lauf)


## Von unten und oben zeigt die Marke auf die nächste Treppe, sonst auf Udo. Jede Ebene klingt anders.
func test_marke_und_schritte() -> void:
	var z := await Zonenlauf.neu(lauf, 4)
	for s: float in [-1.0, 1.0]:
		Spiel.fistus.global_position = Vector3(s * 3.0, U, -18)
		lauf.pruefe(z.wegziel().distance_to(Vector3(s * 10.65, 2.2, -14)) < 0.5, "Aus dem Keller hinauf: %s" % z.wegziel())
		Spiel.fistus.global_position = Vector3(s * 3.0, O, -13)
		lauf.pruefe(absf(z.wegziel().x - s * 12.175) < 0.1 and z.wegziel().y < O + 0.5, "Von der Brücke hinunter: %s" % z.wegziel())
	Spiel.fistus.global_position = Vector3(3, 1.9, -18)
	lauf.pruefe(z.wegziel().distance_to(z.ingo.kopf()) < 1.0, "Auf der Bühne immer Udo")
	var klang := {}
	for o: Vector3 in [Vector3(0, O, -13), Vector3(0, U, -18), Vector3(0, B, -18), Vector3(9, B, -20), Vector3(-9, B, -20)]:
		klang[z.schritt_bei(o)] = true
	lauf.pruefe(klang.size() == 5, "Fünf Böden, fünf Klänge: %s" % [klang.keys()])
	await Zonenlauf.weg(z, lauf)


## Im Durchgang zur Lichtbrücke schweben keine Steine
func test_durchgang_frei() -> void:
	var z := await Zonenlauf.neu(lauf, 4)
	var geprueft := 0
	for seite: String in ["Buehne_ost", "Buehne_west"]:
		for m: MeshInstance3D in z.get_node(seite).find_children("*", "MeshInstance3D", true, false) + ([z.get_node(seite)] if z.get_node(seite) is MeshInstance3D else []):
			for ecke in m.mesh.get_faces():
				var p := m.global_transform * ecke
				geprueft += 1
				if absf(p.x) > 7.8 and absf(p.x) < 8.4 and p.z > -13.55 and p.z < -12.45 and p.y > 5.0 and p.y < 6.9:
					lauf.pruefe(false, "%s: Ecke im Durchgang %s" % [seite, p])
	lauf.pruefe(geprueft > 10000, "%d Ecken geprüft" % geprueft)
	await Zonenlauf.weg(z, lauf)
