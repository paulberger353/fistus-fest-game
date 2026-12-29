extends RefCounted
## Jede Zone bekommt gleich viel: ein Großgerät, zwei Trupps Kleinvieh und einen Kater im Karton.

var lauf: SceneTree


func test_jede_zone_gleich_viel() -> void:
	for nummer in range(1, 5):
		var z := await Zonenlauf.neu(lauf, nummer)
		lauf.pruefe(lauf.get_nodes_in_group("grossgeraet").size() == 1, "Zone %d: ein Großgerät" % nummer)
		lauf.pruefe(lauf.get_nodes_in_group("kleinvieh").size() == 2, "Zone %d: zwei Trupps Kleinvieh" % nummer)
		lauf.pruefe(z.has_node("Kater"), "Zone %d: ein Kater" % nummer)
		for e: String in [Revier.PLAN[nummer].geraet[0], "kater_%d" % nummer]:
			lauf.pruefe(z.bau.riss.entdeckungen.any(func(d: Dictionary) -> bool: return d.name == "entdeckung." + e) and Texte.gibt_es("entdeckung." + e), "Zone %d: %s steht auf der Karte" % [nummer, e])
		await Zonenlauf.weg(z, lauf)


## Jedes Gerät: Tritt löst aus, haut um, zählt einmal, braucht danach Pause
func test_geraete() -> void:
	for art: String in Grossgeraet.ARTEN:
		var a := await Arena.neu(lauf, 1)
		var taten := []
		var c := func(t: String, _o: Vector3, _w: Node) -> void: taten.append(t)
		Ereignisse.schandtat.connect(c)
		var g := Grossgeraet.neu(art, Vector3(0, 0, -6))
		a.add_child(g)
		var k := a.gegner(Vector3(0, 0, -7.8), 200.0)
		k.set_physics_process(true)
		Spiel.koerper.leben = 50.0
		await Arena.warte(lauf, 0.1)
		lauf.pruefe(g._griff.aktiv, "%s wartet" % art)
		var t := Treffer.neu(Spiel.fistus, "tritt", 5.0)
		lauf.pruefe(g.nimm_treffer(t), "%s lässt sich treten" % art)
		lauf.pruefe(g.laeuft > 0.0 and not g._griff.aktiv, "%s läuft" % art)
		await Arena.warte(lauf, 0.7)
		lauf.pruefe(k.betaeubt_zeit > 0.0 and k.leben < 200.0, "%s haut um: %.1f" % [art, k.leben])
		lauf.pruefe(Spiel.koerper.leben > 60.0 if art == "popcorn" else true, "Popcorn macht satt: %.1f" % Spiel.koerper.leben)
		g.nimm_treffer(t)
		lauf.pruefe(taten.count(art) == 1, "%s zählt einmal: %s" % [art, taten])
		await Arena.warte(lauf, Werte.zahl("welt", "geraete." + art) + 0.2)
		lauf.pruefe(g.laeuft <= 0.0 and g.leer > 0.0 and not g._griff.aktiv, "%s holt Luft" % art)
		g.leer = 0.05
		await Arena.warte(lauf, 0.2)
		lauf.pruefe(g._griff.aktiv, "%s geht danach wieder" % art)
		Ereignisse.schandtat.disconnect(c)
		await Arena.weg(a, lauf)


## Hinter einer Wand fliegt niemand
func test_wand_haelt_ab() -> void:
	for art: String in Grossgeraet.ARTEN:
		var a := await Arena.neu(lauf, 1)
		var g := Grossgeraet.neu(art, Vector3(0, 0, -6))
		a.add_child(g)
		var k := a.gegner(Vector3(0, 0, -8.0), 200.0)
		var wand := StaticBody3D.new()
		var form := CollisionShape3D.new()
		form.shape = BoxShape3D.new()
		form.shape.size = Vector3(4, 3, 0.2)
		wand.collision_layer = Kaempfer.EBENE_WELT
		wand.position = Vector3(0, 1.5, -7.1)
		wand.add_child(form)
		a.add_child(wand)
		await Arena.warte(lauf, 0.1)
		g.nimm_treffer(Treffer.neu(Spiel.fistus, "tritt", 5.0))
		await Arena.warte(lauf, 0.7)
		lauf.pruefe(g.laeuft > 0.0 and k.leben == 200.0, "%s: die Wand hält ab" % art)
		await Arena.weg(a, lauf)



func test_kleinvieh() -> void:
	for art: String in ["taube", "ratte"]:
		var a := await Arena.neu(lauf, 1)
		var v := Kleinvieh.neu(art, Vector3(0, 0, -8), 5)
		a.add_child(v)
		await Arena.warte(lauf, 0.5)
		lauf.pruefe(v.weg == 0.0, "%s: bleibt, solange er weit weg ist" % art)
		Spiel.fistus.global_position = Vector3(0, 0.02, -6.5)
		await Arena.warte(lauf, 0.3)
		lauf.pruefe(v.weg > 0.0, "%s: haut ab" % art)
		await Arena.warte(lauf, 3.5)
		lauf.pruefe(v._tiere.all(func(t: Node3D) -> bool: return not t.visible), "%s: alle weg" % art)
		Spiel.fistus.global_position = Vector3(0, 0.02, 6)
		v.weg = Werte.zahl("welt", "kleinvieh.weg")
		await Arena.warte(lauf, 0.2)
		lauf.pruefe(v._tiere.all(func(t: Node3D) -> bool: return t.visible), "%s: wieder da" % art)
		await Arena.weg(a, lauf)


## Viermal ein neuer Karton, danach gibt es nichts mehr doppelt
func test_kater() -> void:
	var a := await Arena.neu(lauf, 1)
	var taten := []
	var c := func(t: String, _o: Vector3, _w: Node) -> void: taten.append(t)
	Ereignisse.schandtat.connect(c)
	Spiel.koerper.leben = 40.0
	for n in [1, 1, 2, 3, 4]:
		var k := Kater.in_zone(n, Vector3(0, 0, -1.2))
		a.add_child(k)
		k.benutze(Spiel.fistus)
		await Arena.warte(lauf, 1.3)
		k.queue_free()
	var satt := Kater.in_zone(1, Vector3(0, 0, -1.2))
	a.add_child(satt)
	var vorher := Spiel.koerper.leben
	for i in 3:
		satt.benutze(Spiel.fistus)
		await Arena.warte(lauf, 1.3)
	lauf.pruefe(absf(Spiel.koerper.leben - vorher - 5.0) < 1.0, "Dreimal hintereinander heilt nur einmal: %.1f" % (Spiel.koerper.leben - vorher))
	Spiel.koerper.leben = vorher
	lauf.pruefe(taten == ["kater", "kater", "kater", "kater"], "Jeder Kater zählt einmal: %s" % [taten])
	lauf.pruefe(absf(Spiel.koerper.leben - 65.0) < 1.0, "Streicheln tut gut: %.1f" % Spiel.koerper.leben)
	lauf.pruefe(Spiel.stand.dauerhaft.kater.size() == 4, "Alle vier gemerkt")
	Ereignisse.schandtat.disconnect(c)
	await Arena.weg(a, lauf)


## Wer nach dem Streicheln verliert, hat die Punkte nicht mehr und bekommt sie noch einmal
func test_kater_nach_niederlage() -> void:
	var a := await Arena.neu(lauf, 1)
	Spiel.stand.dauerhaft.kater = [4]
	Spiel.speichere()
	Spiel.stand.dauerhaft.kater.append(1)
	lauf.pruefe(Spiel.laeuft(), "Zwischendurch sichert das Spiel von selbst")
	Spiel._sichere_dauerhaft()
	# Nur der Stand, ohne die Zone wirklich zu laden
	Spiel.laedt = true
	lauf.pruefe(Spiel.lade_stand(), "Der Stand lässt sich laden")
	Spiel.laedt = false
	lauf.pruefe(Spiel.stand.dauerhaft.kater.map(func(n: Variant) -> int: return int(n)) == [4], "Nur der gespeicherte Kater zählt noch: %s" % [Spiel.stand.dauerhaft.kater])
	await Arena.weg(a, lauf)
