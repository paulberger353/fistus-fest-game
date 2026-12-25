extends RefCounted
## Was die Krawatte sagt und wie sie sich aufrichtet (Pflichtenheft, Kapitel 13 und 22)

var lauf: SceneTree


func _alle(art: String, bis: int) -> Array:
	var l := []
	for s in range(1, bis + 1):
		l.append_array(Texte.alle("krawatte.%s_%d" % [art, s]))
	return l


## Stumme Uhr: rechnet die Krawatte vor, ohne auf echte Bilder zu warten
func _vor(k: Krawatte, sekunden: float) -> void:
	for i in ceili(sekunden * 10.0):
		k._process(0.1)


## L-KRAW-01: 100 Schandtaten im Abstand von 15 s geben zu 20 % ein Lob, jeder Hinweis kommt nur einmal
func test_lob_und_hinweise() -> void:
	var a := await Arena.neu(lauf)
	var k := a.krawatte
	Spiel.koerper.steht_still = true
	var saetze := []
	var hoere := func(t: String, _d: float) -> void: saetze.append(t)
	Ereignisse.krawatte.connect(hoere)
	var lob := 0
	for runde in 4:
		saetze.clear()
		for i in 100:
			Ereignisse.schandtat.emit("zerstoeren", Vector3.ZERO, null)
			_vor(k, 15.0)
		var hier := saetze.filter(func(t: String) -> bool: return t in _alle("lob", 4)).size()
		lob += hier
	lauf.pruefe(absf(lob / 4.0 - 20.0) <= 8.0, "Auf 100 Schandtaten folgen %.1f Mal Lob" % (lob / 4.0))
	saetze.clear()
	for abschnitt: String in Texte._abschnitte.keys().filter(func(n: String) -> bool: return n.begins_with("hinweis.")):
		var n: String = abschnitt.trim_prefix("hinweis.")
		for i in 3:
			k.hinweis(n)
			_vor(k, 12.0)
		var satz := Texte.text(abschnitt)
		lauf.pruefe(saetze.count(satz) == 1, "Hinweis %s kommt %d Mal" % [n, saetze.count(satz)])
	Ereignisse.krawatte.disconnect(hoere)
	await Arena.weg(a, lauf)


## L-KRAW-02: Jede Stufe benutzt nur ihre Sätze und die darunter, in Stufe 4 auch GROSSE
func test_stufen() -> void:
	var a := await Arena.neu(lauf)
	var k := a.krawatte
	Spiel.koerper.steht_still = true
	var saetze := []
	var hoere := func(t: String, _d: float) -> void: saetze.append(t)
	Ereignisse.krawatte.connect(hoere)
	for s in range(1, 5):
		Spiel.stand.dauerhaft.wahnsinn = 0.0 if s == 1 else Werte.zahl("fistus", "wahnsinn.stufe_%d" % s)
		saetze.clear()
		for i in 200:
			k._schwatze("lob" if i % 2 == 0 else "hetze")
			_vor(k, 13.0)
		var erlaubt := _alle("lob", s) + _alle("hetze", s)
		var fremd := saetze.filter(func(t: String) -> bool: return not t in erlaubt)
		lauf.pruefe(fremd.is_empty() and saetze.size() >= 195, "Stufe %d: %d Sätze, fremde: %s" % [s, saetze.size(), fremd])
		var gross := saetze.filter(func(t: String) -> bool: return t == t.to_upper() and t.length() > 6).size()
		lauf.pruefe((gross > 0) == (s == 4), "Stufe %d: %d Sätze in Großbuchstaben" % [s, gross])
	Ereignisse.krawatte.disconnect(hoere)
	await Arena.weg(a, lauf)


## L-KRAW-03: Eifersucht erst nach der Messer-Szene, dann jeder vierte Satz und immer beim ersten Stich
func test_eifersucht() -> void:
	var a := await Arena.neu(lauf)
	var k := a.krawatte
	Spiel.koerper.steht_still = true
	var saetze := []
	var hoere := func(t: String, _d: float) -> void: saetze.append(t in Texte.alle("krawatte.eifersucht"))
	Ereignisse.krawatte.connect(hoere)
	for i in 60:
		k._schwatze("hetze")
		_vor(k, 13.0)
	lauf.pruefe(saetze.size() == 60 and not true in saetze, "Vor dem Messer keine Eifersucht")
	Spiel.stand.dauerhaft.messer = true
	saetze.clear()
	for i in 80:
		k._schwatze("hetze")
		_vor(k, 13.0)
	var richtig := saetze.size() == 80
	for i in saetze.size():
		richtig = richtig and saetze[i] == (i % 4 == 3)
	lauf.pruefe(richtig, "Danach ist jeder vierte Satz Eifersucht, %d von %d" % [saetze.count(true), saetze.size()])
	saetze.clear()
	var p := a.puppe(Vector3(0, 0, -1), 500.0)
	for i in 3:
		Ereignisse.treffer.emit(Treffer.neu(Spiel.fistus, "messer", 10.0), p)
		_vor(k, 10.0)
	lauf.pruefe(saetze == [true], "Beim ersten Stich ist sie eifersüchtig, danach nicht mehr: %s" % [saetze])
	Ereignisse.krawatte.disconnect(hoere)
	await Arena.weg(a, lauf)


## L-KRAW-01: Reihenfolge, „LAUF!" sofort, ist der Anlass vorbei, verfällt der Hinweis und kommt beim nächsten Mal
func test_reihenfolge() -> void:
	var a := await Arena.neu(lauf)
	var k := a.krawatte
	Spiel.koerper.steht_still = true
	var saetze := []
	var hoere := func(t: String, _d: float) -> void: saetze.append(t)
	Ereignisse.krawatte.connect(hoere)
	k.sage("Lob", 3)
	k.sage("Eifersucht", 2)
	k.hinweis("pult")
	_vor(k, 0.1)
	lauf.pruefe(saetze == [Texte.text("hinweis.pult")], "Der Hinweis geht vor: %s" % [saetze])
	k.sage(Texte.text("krawatte.lauf"), 0, true)
	_vor(k, 0.1)
	lauf.pruefe(saetze[-1] == Texte.text("krawatte.lauf"), "LAUF! ersetzt den laufenden Satz")
	_vor(k, 3.0)
	lauf.pruefe(saetze[-1] == "Eifersucht", "Dann Eifersucht vor Lob: %s" % [saetze])
	k._wartend.clear()
	k.hinweis("turm")
	k.hinweis("turm")
	k._redet = 3.0
	_vor(k, 4.0)
	lauf.pruefe(not Texte.text("hinweis.turm") in saetze and k.darf("turm"), "Vorbei gelaufen: Der Hinweis verfällt")
	k.hinweis("turm")
	_vor(k, 0.2)
	lauf.pruefe(saetze[-1] == Texte.text("hinweis.turm"), "Beim nächsten Mal kommt er")
	Ereignisse.krawatte.disconnect(hoere)
	await Arena.weg(a, lauf)


## L-KRAW-04: Zwölf Glieder richten sich in 0,4 s auf, je Stufe größer, ab Stufe 3 mit offenen Augen, im Kampf nur die Spitze
func test_kette() -> void:
	var a := await Arena.neu(lauf)
	Spiel.koerper.steht_still = true
	var kette: Krawattenkette = Spiel.fistus.kamera.find_children("*", "Krawattenkette", false, false)[0]
	lauf.pruefe(kette._glieder.size() == 12 and kette.auf == 0.0, "Zwölf Glieder, erst liegen sie auf dem Hemd")
	var breit := 0.0
	for s in range(1, 5):
		Spiel.stand.dauerhaft.wahnsinn = 0.0 if s == 1 else Werte.zahl("fistus", "wahnsinn.stufe_%d" % s)
		Ereignisse.krawatte.emit("Test", 1.0)
		await Arena.warte(lauf, 0.2)
		lauf.pruefe(kette.auf > 0.3 and kette.auf < 0.7, "Nach 0,2 s ist sie halb oben, %.2f" % kette.auf)
		await Arena.warte(lauf, 0.3)
		lauf.pruefe(kette.visible and is_equal_approx(kette.auf, 1.0), "Nach 0,4 s steht sie")
		var jetzt := kette._kopf.scale.x
		lauf.pruefe(jetzt > breit * 1.05, "Stufe %d ist größer als die davor" % s)
		breit = jetzt
		lauf.pruefe((kette._augen != null) == (s >= 2), "Stufe %d: Augen %s" % [s, Krawattenkette.AUGEN[s - 1]])
		var k := Spiel.fistus.kamera
		var spitze := k.unproject_position(kette._kopf.global_transform * Vector3(0, 1.15, 0)).y / k.get_viewport().get_visible_rect().size.y
		lauf.pruefe(spitze > 0.55 and spitze < 0.65, "Die Spitze steht bei %.2f der Bildhöhe" % spitze)
		await Arena.warte(lauf, 1.2)
		lauf.pruefe(kette.auf == 0.0, "Danach liegt sie wieder")
	for m: MeshInstance3D in kette.find_children("*", "MeshInstance3D", true, false):
		lauf.pruefe(m.layers == Aussehen.EBENE_ICH, "Nur die Ich-Kamera sieht sie")
	Spiel.kampf.ruhe = 0.0
	Ereignisse.krawatte.emit("Test", 2.0)
	await Arena.warte(lauf, 1.0)
	lauf.pruefe(is_equal_approx(kette._hoch, Krawattenkette.HOCH_KAMPF), "Im Kampf schaut nur die Spitze hervor")
	await Arena.weg(a, lauf)


## L-KRAW-01: Ihre Blase ist rot, steht ganz im Bild und lässt die Mitte mit dem Zielpunkt frei
func test_blase() -> void:
	var a := await Arena.neu(lauf)
	Spiel.koerper.steht_still = true
	Ereignisse.krawatte.emit(Texte.text("krawatte.hallo"), 2.0)
	await Arena.warte(lauf, 0.2)
	var b: PanelContainer = a.anzeige.blasen._krawatte
	var ganz: Rect2 = a.anzeige.blasen.get_viewport_rect()
	lauf.pruefe(b.visible and ganz.encloses(b.get_rect()), "Blase %s liegt im Bild %s" % [b.get_rect(), ganz])
	var frei := Rect2(ganz.get_center() - Vector2(60, 60), Vector2(120, 120))
	lauf.pruefe(not b.get_rect().intersects(frei) and b.get_rect().end.x < ganz.get_center().x, "Sie steht links von der Mitte: %s" % b.get_rect())
	var kopf: Vector2 = Spiel.fistus.kamera.unproject_position(Spiel.fistus.kamera.find_children("*", "Krawattenkette", true, false)[0]._kopf.global_position)
	await Arena.warte(lauf, 0.8)
	kopf = Spiel.fistus.kamera.unproject_position(Spiel.fistus.kamera.find_children("*", "Krawattenkette", true, false)[0]._kopf.global_position)
	lauf.pruefe(not frei.grow(20.0).has_point(kopf), "Auch ihr Kopf steht neben der Mitte: %s" % kopf)
	# Vor einem Gast bleibt die Mitte frei, auch wenn dort Tasten stehen
	var g := Gast.neu("meckerer")
	g.steht_fest = true
	g.position = Spiel.fistus.position + Spiel.fistus.vorn() * 1.4
	a.add_child(g)
	await Arena.warte(lauf, 0.4)
	lauf.pruefe(not a.anzeige.hilfen.belegt().any(func(r: Rect2) -> bool: return r.intersects(b.get_rect())), "Ihre Blase liegt auf keiner Taste")
	lauf.pruefe((b.get_theme_stylebox("panel") as StyleBoxFlat).bg_color.is_equal_approx(Flaechen.ROT), "Sie ist rot")
	await Arena.weg(a, lauf)
