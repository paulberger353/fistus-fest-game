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
