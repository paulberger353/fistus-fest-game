extends RefCounted
## Bedienhilfen am Ding: Taste mit Handlung und Name, Schimmer, Wegweiser, Rückmeldung.

var lauf: SceneTree


func test_tafel_am_ding() -> void:
	var z := await Zonenlauf.neu(lauf, 2)
	var f := Spiel.fistus
	var h: Hilfen = z.anzeige.hilfen
	f.global_position = Vector3(10.6, 0, 7.7)
	f.schaue_an(Vector3(11.6, 0.55, 7.95))
	await Arena.warte(lauf, 0.5)
	lauf.pruefe(f.haende.ziel != null and h._tafel.visible, "Am Chilltisch steht eine Taste")
	lauf.pruefe(h._tafel._wort == f.haende.wort and not h._tafel._name.is_empty(), "Mit Handlung und Name: %s, %s" % [h._tafel._wort, h._tafel._name])
	lauf.pruefe(h.get_global_rect().encloses(h._tafel.get_global_rect()), "Ganz im Bild")
	var leuchtet: Hervorhebung = z.get_node("Hervorhebung")
	lauf.pruefe(Hervorhebung.netze(f.haende.ziel).all(func(m: MeshInstance3D) -> bool: return leuchtet.an.has(m)), "Das angesehene Ding leuchtet")
	await Zonenlauf.weg(z, lauf)


## Jedes Ding, das man in die Hand nehmen kann, hat einen Namen
func test_namen() -> void:
	var ohne := []
	for art: String in Sache.ARTEN:
		if Dingname.von_sache(Sache.neu(art)).is_empty() or Dingname.von_substanz(Sache.ARTEN[art].substanz).is_empty():
			ohne.append(art)
	lauf.pruefe(ohne.is_empty(), "Ohne Namen: %s" % [ohne])


func test_marken() -> void:
	var z := await Zonenlauf.neu(lauf, 1)
	lauf.pruefe(z.wegziel().is_finite(), "Die Aufgabe hat eine Marke")
	await Zonenlauf.weg(z, lauf)
	z = await Zonenlauf.neu(lauf, 2)
	lauf.pruefe(z.wegziel().is_finite(), "Auch beim Krawall gibt es eine Marke")
	await Zonenlauf.weg(z, lauf)


const BILDER := [Vector2i(1920, 1080), Vector2i(1280, 1024), Vector2i(1920, 1200), Vector2i(1024, 768), Vector2i(2560, 1080), Vector2i(3840, 1080)]
const LANG := "Das hier ist ein ziemlich langer Satz, an dem man sieht, ob sich die Blasen überdecken. Nummer %d."


## Vier reden durcheinander, dazu Fistus und die Krawatte: Alles liegt ganz im Bild, nichts liegt aufeinander.
func test_nichts_ueberdeckt_sich() -> void:
	var z := await Zonenlauf.neu(lauf, 2)
	var f := Spiel.fistus
	var vorher := lauf.root.size
	var b: Sprechblasen = z.anzeige.blasen
	var wer := _stelle_auf(f)
	Spiel.koerper.drang = 70.0
	for alle: bool in [false, true]:
		Einstellungen.werte.steuerung_zeigen = alle
		for g: Vector2i in BILDER:
			lauf.root.size = g
			b.leere()
			for i in wer.size():
				wer[i].sagt(LANG % i)
			f.sagt("Ich bin der König vom Schuppen hier, und ihr seid mein Volk.")
			Ereignisse.krawatte.emit("Der da vorne hat ein Bier. Du hast keins. Findest du das gerecht?", 4.0)
			await Arena.warte(lauf, 0.6)
			var name_ := "%d × %d%s" % [g.x, g.y, ", alle Tasten" if alle else ""]
			var bild := Rect2(Vector2.ZERO, b.size)
			var blasen := b.belegt()
			var fest: Array[Rect2] = z.anzeige.hilfen.belegt()
			lauf.pruefe(blasen.size() >= 4, name_ + ": Es reden mehrere, %d Blasen" % blasen.size())
			for r in blasen + fest:
				lauf.pruefe(bild.encloses(r), "%s: %s liegt ganz im Bild %s" % [name_, r, bild.size])
			for i in blasen.size():
				for j in i:
					lauf.pruefe(not blasen[i].intersects(blasen[j]), "%s: Blasen %s und %s" % [name_, blasen[i], blasen[j]])
				for r in fest:
					lauf.pruefe(not blasen[i].intersects(r), "%s: Blase %s auf Anzeige %s" % [name_, blasen[i], r])
			for p: Rect2 in z.anzeige.hilfen._wegweiser._pfeile:
				lauf.pruefe(not (blasen + fest).any(func(r: Rect2) -> bool: return r.intersects(p)), "%s: Pfeil %s liegt frei" % [name_, p])
	Einstellungen.werte = Einstellungen.STANDARD.duplicate()
	lauf.root.size = vorher
	await Zonenlauf.weg(z, lauf)


func _stelle_auf(f: Fistus) -> Array:
	f.global_position = Vector3(0, 0, 1)
	f.schaue_an(Vector3(0, 1.6, -6))
	var alle := lauf.get_nodes_in_group("figuren").filter(func(k: Kaempfer) -> bool: return k is Gegner)
	for i in 4:
		alle[i].gesteuert = true
		alle[i].global_position = f.global_position + [f.vorn() * 1.6 - f.global_basis.x * 0.4, f.vorn() * 2.2 + f.global_basis.x * 0.6, -f.vorn() * 1.5, f.global_basis.x * 2.0][i]
	return alle.slice(0, 4)


## Wer dicht vor ihm steht und groß ist, dessen Kopf liegt über dem Bild. Die Blase bleibt trotzdem bei ihm.
func test_blase_bleibt_beim_sprecher() -> void:
	var z := await Zonenlauf.neu(lauf, 2)
	var f := Spiel.fistus
	var g: Gegner = _stelle_auf(f)[0]
	var b: Sprechblasen = z.anzeige.blasen
	var vorher := lauf.root.size
	lauf.root.size = Vector2i(1920, 1080)
	for fall: Array in [[0.7, 0.0], [0.9, -35.0], [1.5, 20.0]]:
		b.leere()
		g.global_position = f.global_position + f.vorn() * fall[0]
		f.neigung = deg_to_rad(fall[1])
		g.sagt("Na?")
		await Arena.warte(lauf, 0.5)
		var r: Rect2 = b._fremde[0].feld.get_rect()
		lauf.pruefe(absf(r.get_center().x - b.size.x / 2.0) < 330.0, "%.1f m, Blick %d Grad: Blase bei %s, Kopf %s, im Weg %s" % [fall[0], fall[1], r, f.kamera.global_basis.inverse() * (g.kopf() - f.kamera.global_position), b.sperren.filter(func(s: Rect2) -> bool: return s.position.y < 80.0)])
	lauf.root.size = vorher
	await Zonenlauf.weg(z, lauf)


## Der Zipfel zeigt immer nach außen und ist nie nur ein Strich, egal wo der Sprecher steht
func test_zipfel_hat_flaeche() -> void:
	var r := Rect2(400, 300, 260, 70)
	var duenn := 0
	var innen := 0
	var da := 0
	for x in range(-400, 1500, 7):
		for y in range(-300, 1100, 3):
			var z := Sprechblasen.zipfel(r, Vector2(x, y))
			if z.is_empty():
				continue
			da += 1
			duenn += int(absf(z[2].cross(z[1])) < 15.0)
			innen += int(r.grow(-1.0).has_point(z[0] + z[1]))
	lauf.pruefe(duenn == 0 and innen == 0, "%d Striche, %d zeigen nach innen" % [duenn, innen])
	lauf.pruefe(da > 120000, "Fast überall gibt es einen: %d von 126.900" % da)
	for p: Vector2 in [Vector2(-300, 298), Vector2(1400, 372), Vector2(530, 100), Vector2(530, 900)]:
		lauf.pruefe(not Sprechblasen.zipfel(r, p).is_empty(), "Zipfel nach %s" % p)


## Keine Taste steht zweimal da, und beim Tragen nur, was dann geht
func test_tasten_einmal() -> void:
	var z := await Zonenlauf.neu(lauf, 2)
	var f := Spiel.fistus
	var g: Gegner = _stelle_auf(f)[0]
	var h: Hilfen = z.anzeige.hilfen
	Spiel.stand.dauerhaft.angriffe = ["packen", "raserei"]
	Spiel.koerper.wut = 100.0
	Spiel.koerper.drang = 70.0
	g.werde_wuetend()
	for hand: Variant in [null, "flasche_gruen"]:
		Spiel.hand = Sache.neu(hand) if hand else null
		await Arena.warte(lauf, 0.2)
		var t := _tasten(h)
		lauf.pruefe(Spiel.kampf.laeuft() and t.size() > 8, "Im Kampf stehen Tasten da: %s" % [t])
		for n: String in t:
			lauf.pruefe(t.count(n) == 1, "%s steht %d-mal da" % [n, t.count(n)])
	Spiel.hand = null
	f.angriffe.gepackter = g
	h.zeige(f)
	var traegt := _tasten(h)
	for a: String in ["pinkeln", "benutzen", "konsumieren"]:
		lauf.pruefe(not Hilfen._taste(a) in traegt, "Beim Tragen steht %s nicht da" % a)
	for a: String in ["schlagen", "werfen", "packen"]:
		lauf.pruefe(traegt.count(Hilfen._taste(a)) == 1, "Beim Tragen steht %s einmal da" % a)
	var worte := h._hand._zeilen.map(func(e: Array) -> String: return e[1])
	lauf.pruefe(Texte.text("steuerung.schwingen") in worte and Texte.text("steuerung.loslassen") in worte, "Schwingen und Loslassen: %s" % [worte])
	f.angriffe.gepackter = null
	f.gehalten = true
	h.zeige(f)
	lauf.pruefe(_tasten(h) == [Texte.text("steuerung.maus"), "F1"], "In den Händen der Security nur Umsehen: %s" % [_tasten(h)])
	f.gehalten = false
	await Zonenlauf.weg(z, lauf)


func _tasten(h: Hilfen) -> Array:
	var liste := []
	for l: Hilfen.Tastenliste in [h._ziel, h._hand, h._uebersicht]:
		for e: Array in l._zeilen:
			liste.append_array(e[0])
	return liste


## L-DARST-05: Das Porträt ist 252 Pixel breit, Leber und Glas stehen daneben. Der Ring zeigt den Wahnsinn in vier Stufen.
func test_portraet_und_ring() -> void:
	var z := await Zonenlauf.neu(lauf, 2, func() -> void: Spiel.stand.dauerhaft.wahnsinn = 53.0)
	var s: Statusanzeige = z.anzeige.hilfen._status
	lauf.pruefe(s._bild.size == Vector2(252, 252), "Porträt %s" % s._bild.size)
	var r := 126.0 + 22.0
	var leber := Array(Statusanzeige.LEBER).map(func(p: Vector2) -> Vector2: return Statusanzeige.LEBER_ORT + p * Vector2(146, 104))
	lauf.pruefe(leber.all(func(p: Vector2) -> bool: return p.distance_to(Statusanzeige.MITTE) > r), "Die Leber liegt neben dem Ring")
	lauf.pruefe((Statusanzeige.GLAS_FUSS + Vector2(-52, -60)).distance_to(Statusanzeige.MITTE) > r, "Das Glas auch")
	lauf.pruefe(is_equal_approx(Statusanzeige.fuellung(1, 53.0), 1.0) and Statusanzeige.fuellung(2, 53.0) > 0.9 and Statusanzeige.fuellung(2, 53.0) < 1.0 and Statusanzeige.fuellung(3, 53.0) == 0.0, "Stufe 1 voll, Stufe 2 fast, Stufe 3 leer")
	Spiel.stand.dauerhaft.angriffe = ["flasche", "kopfnuss", "packen", "raserei"]
	Spiel.koerper.erhoehe_wahnsinn(5.0)
	await Arena.warte(lauf, 0.3)
	lauf.pruefe(s._aufstieg > 0.0 and s._neue_stufe == 3 and s._bild.scale.x > 1.0, "Der Aufstieg ist zu sehen: %.2f, Stufe %d" % [s._aufstieg, s._neue_stufe])
	await Arena.warte(lauf, 3.0)
	lauf.pruefe(s._aufstieg == 0.0 and Statusanzeige.fuellung(3, s._wahn) > 0.0, "Danach füllt sich der dritte Bogen")
	await Zonenlauf.weg(z, lauf)


## In der Pause sind Hände und Anzeige weg, dafür stehen Ziel, Punkte und Angriffe da
func test_pause_zeigt_stand() -> void:
	var z := await Zonenlauf.neu(lauf, 2, func() -> void:
		Spiel.stand.punkte = 4711
		Spiel.stand.dauerhaft.angriffe = ["flasche"])
	Spiel.pausiere()
	lauf.pruefe(not z.anzeige.visible and not Spiel.fistus.figur.visible, "Hände und Anzeige sind weg")
	var worte := Spiel.pause.find_children("*", "Label", true, false).map(func(l: Label) -> String: return l.text)
	lauf.pruefe("4711" in worte and Texte.text("angriff.flasche") in worte and not Texte.text("angriff.packen") in worte, "Punkte und gelernte Angriffe")
	lauf.pruefe(worte.has(Aufgabenzettel.teile(z.aufgabe())[0]), "Das Ziel")
	Spiel.pause.schliesse()
	lauf.pruefe(z.anzeige.visible and Spiel.fistus.figur.visible, "Danach ist alles wieder da")
	await Zonenlauf.weg(z, lauf)


## Das Fenster ragt nie über den Monitor hinaus
func test_fenster_passt() -> void:
	lauf.pruefe(Einstellungen.passe_ins(Vector2i(1920, 1080), Vector2i(1920, 1000)) == Vector2i(1777, 1000), "Kleiner im selben Verhältnis: %s" % Einstellungen.passe_ins(Vector2i(1920, 1080), Vector2i(1920, 1000)))
	lauf.pruefe(Einstellungen.passe_ins(Vector2i(1280, 720), Vector2i(1920, 1000)) == Vector2i(1280, 720), "Kleine bleiben")


## Im Trip schreien Krawatte, Blondie und der Riesenkopf zugleich. Auch dann liegt nichts aufeinander.
func test_trip_blasen() -> void:
	var z := await Zonenlauf.neu(lauf, 4)
	Spiel.fistus.schutz_zeit = 999.0
	var vorher := lauf.root.size
	var b: Sprechblasen = z.anzeige.blasen
	var riese := Riesenkopf.new()
	z.add_child(riese)
	z.starte_boss("ingo", 1)
	z.ingo.set_physics_process(false)
	# Erst die Begrüßung der Zone ausreden lassen
	await Arena.warte(lauf, 6.0)
	for g: Vector2i in BILDER:
		lauf.root.size = g
		for n in 6:
			b.leere()
			var teile := Texte.dialog(Texte.text("trip.%d" % (n + 1)))
			Ereignisse.blondie.emit(teile[0].text, 4.0)
			Ereignisse.krawatte_schreit.emit(teile[1].text, 4.0)
			Ereignisse.sprechblase.emit(riese, Texte.alle("ingo.riesenkopf")[n % 5], 4.0)
			Ereignisse.krawatte.emit("Das hier darf jetzt nicht dazwischenreden.", 4.0)
			await Arena.warte(lauf, 0.4)
			var name_ := "%d × %d, Paar %d" % [g.x, g.y, n + 1]
			var bild := Rect2(Vector2.ZERO, b.size)
			var blasen := b.belegt()
			lauf.pruefe(blasen.size() == 3, name_ + ": Drei Blasen, %d" % blasen.size())
			for i in blasen.size():
				lauf.pruefe(bild.encloses(blasen[i]), "%s: %s ganz im Bild %s" % [name_, blasen[i], bild.size])
				for j in i:
					lauf.pruefe(not blasen[i].intersects(blasen[j]), "%s: Blasen %s und %s" % [name_, blasen[i], blasen[j]])
				for r: Rect2 in z.anzeige.hilfen.belegt():
					lauf.pruefe(not blasen[i].intersects(r), "%s: Blase %s auf Anzeige %s" % [name_, blasen[i], r])
			for t: Control in [b.im_trip.blondie, b.im_trip.krawatte]:
				var l: Label = t.get_child(0)
				lauf.pruefe(l.get_line_count() <= 2, "%s: Höchstens zwei Zeilen: %s" % [name_, l.text])
	lauf.root.size = vorher
	await Zonenlauf.weg(z, lauf)


## Neben der Hand, der Krawatte und den Blasen bleibt jede Meldung ganz lesbar, auch die längste und auch im Kampf.
func test_meldungen_lesbar() -> void:
	var z := await Zonenlauf.neu(lauf, 2)
	var f := Spiel.fistus
	var vorher := lauf.root.size
	var r: Rueckmeldung = z.anzeige.hilfen.rueckmeldung
	var b: Sprechblasen = z.anzeige.blasen
	var wer := _stelle_auf(f)
	var lang := ""
	for n: String in _alle_entdeckungen():
		var t := Texte.text("anzeige.entdeckt") % [4, 4, Texte.text(n)]
		lang = t if t.length() > lang.length() else lang
	lauf.pruefe(lang.length() > 25, "Die längste Entdeckung: %s" % lang)
	for g: Vector2i in BILDER:
		lauf.root.size = g
		b.leere()
		r._meldungen.clear()
		wer[0].sagt(LANG % 1)
		f.sagt("Ich bin der König vom Schuppen hier, und ihr seid mein Volk.")
		Ereignisse.krawatte.emit("Der da vorne hat ein Bier. Du hast keins. Findest du das gerecht?", 4.0)
		for t: String in [lang, "+6 % Pegel", "+ Bier"]:
			r.melde(t)
		await Arena.warte(lauf, 0.4)
		var name_ := "%d × %d" % [g.x, g.y]
		var felder := r.belegt()
		var andere: Array[Rect2] = z.anzeige.hilfen.belegt().filter(func(a: Rect2) -> bool: return not a in felder)
		if z.anzeige._boss_feld.visible:
			andere.append(z.anzeige._boss_feld.get_rect())
		lauf.pruefe(felder.size() == 3 and andere.size() >= 4, "%s: Drei Meldungen zwischen %d Anzeigen" % [name_, andere.size()])
		# Hier ragen in der Ichsicht die Krawatte und die Hände ins Bild
		var haende := Rect2(b.size.x / 2.0 - 330.0, b.size.y - 480.0, 660.0, 480.0)
		for i in felder.size():
			lauf.pruefe(Rect2(Vector2.ZERO, b.size).encloses(felder[i]), "%s: Meldung %s liegt ganz im Bild" % [name_, felder[i]])
			lauf.pruefe(not felder[i].intersects(haende), "%s: Meldung %s liegt neben Hand und Krawatte" % [name_, felder[i]])
			for a in andere + b.belegt() + felder.slice(0, i):
				lauf.pruefe(not felder[i].intersects(a), "%s: Meldung %s auf %s" % [name_, felder[i], a])
	lauf.root.size = vorher
	await Zonenlauf.weg(z, lauf)


func _alle_entdeckungen() -> Array:
	return Texte._abschnitte.keys().filter(func(k: String) -> bool: return k.begins_with("entdeckung.") and k.count(".") == 1)


## Die Raute der Aufgabe steht über dem Namen der Figur und nie auf Text, egal wie nah und aus welcher Höhe.
func test_marken_nie_auf_text() -> void:
	for nr: int in [1, 3, 4]:
		var z := await Zonenlauf.neu(lauf, nr)
		var f := Spiel.fistus
		var w: Wegweiser = z.anzeige.hilfen._wegweiser
		var wer: Kaempfer = {1: z.get("kante"), 3: z.get("holger"), 4: z.get("ingo")}[nr]
		wer.process_mode = Node.PROCESS_MODE_DISABLED
		var schild: Label3D = wer.figur.schild
		lauf.pruefe(schild != null and not schild.text.is_empty(), "Zone %d: %s trägt einen Namen" % [nr, wer.name_text])
		await Arena.warte(lauf, 0.3)
		f.process_mode = Node.PROCESS_MODE_DISABLED
		z.anzeige.process_mode = Node.PROCESS_MODE_DISABLED
		var k := lauf.root.get_camera_3d()
		var gesehen := 0
		for weit: float in [2.4, 3.5, 5.0, 6.5]:
			for hoch: float in [0.0, 1.2]:
				k.look_at_from_position(wer.global_position + Vector3(0.3, 1.6 + hoch, weit), wer.kopf())
				schild.visible = true
				# Der schlimmste Fall: Marke und rotes Zeichen genau auf dem Namen
				w._zeichen = [{"art": "aufgabe", "ort": schild.global_position}, {"art": "gegner", "ort": schild.global_position, "wer": wer}]
				w.queue_redraw()
				for i in 2:
					await lauf.process_frame
				var namen := w.schilder(k)
				var name_ := "Zone %d, %.1f m, %.1f m hoch" % [nr, weit, hoch]
				lauf.pruefe(not namen.is_empty(), name_ + ": Der Name ist im Bild")
				for i in w._marken.size():
					var m: Dictionary = w._marken[i]
					gesehen += 1
					for n in namen + w.sperren:
						lauf.pruefe(not n.intersects(m.feld), "%s: %s %s auf Text %s" % [name_, m.art, m.feld, n])
					for j in i:
						lauf.pruefe(not w._marken[j].feld.intersects(m.feld), "%s: Marken aufeinander" % name_)
				if w._marken.size() == 2 and namen[0].position.y > 180.0:
					lauf.pruefe(w._marken[-1].art == "aufgabe" and w._marken[-1].feld.end.y <= w._marken[0].feld.position.y, name_ + ": Die Raute steht über dem roten Zeichen")
				for p in w._pfeile:
					lauf.pruefe(not (namen + w.sperren).any(func(r: Rect2) -> bool: return r.intersects(p)), name_ + ": Der Pfeil liegt frei")
		lauf.pruefe(gesehen >= 8, "Zone %d: %d Marken geprüft" % [nr, gesehen])
		f.process_mode = Node.PROCESS_MODE_INHERIT
		z.anzeige.process_mode = Node.PROCESS_MODE_INHERIT
		await Zonenlauf.weg(z, lauf)


## „Packen" steht nur da, wenn es auch geht: nicht bei Udo und nicht bei Unverwundbaren
func test_packen_nur_wenn_es_geht() -> void:
	var z := await Zonenlauf.neu(lauf, 4)
	var f := Spiel.fistus
	var h: Hilfen = z.anzeige.hilfen
	Einstellungen.werte.steuerung_zeigen = false
	f.schutz_zeit = 999.0
	z.ingo.set_physics_process(false)
	z.ingo.global_position = Vector3(0, 1, -17)
	f.global_position = Vector3(1.3, 1.02, -17)
	f.schaue_an(z.ingo.global_position + Vector3.UP * 1.1)
	await Arena.warte(lauf, 0.4)
	lauf.pruefe(Spiel.kann("packen") and h._im_visier(f) == z.ingo, "Udo steht direkt vor ihm")
	lauf.pruefe(h._ziel._zeilen.is_empty(), "Bei ihm steht kein Packen")
	var g := Gast.neu("meckerer")
	z.add_child(g)
	g.set_physics_process(false)
	z.ingo.global_position = Vector3(-6, 1, -20)
	g.global_position = Vector3(0, 1, -17)
	await Arena.warte(lauf, 0.4)
	lauf.pruefe(h._im_visier(f) == g and not h._ziel._zeilen.is_empty(), "Bei einem Gast schon")
	g.unverwundbar = true
	await Arena.warte(lauf, 0.2)
	lauf.pruefe(h._ziel._zeilen.is_empty(), "Unverwundbare kann er nicht packen")
	await Zonenlauf.weg(z, lauf)
