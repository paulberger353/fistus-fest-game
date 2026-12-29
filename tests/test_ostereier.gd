extends RefCounted
## Extras ohne Einfluss auf den Fortschritt: Maurice, Stillstehen, Punktlandung, loses Stück am Schild, Winge

var lauf: SceneTree
var _taten: Array = []


func _hoere(art: String, _ort: Vector3, _opfer: Node) -> void:
	_taten.append(art)


func _neu(nummer: int) -> Zone:
	_taten.clear()
	Ereignisse.schandtat.connect(_hoere)
	return await Zonenlauf.neu(lauf, nummer)


func _weg(z: Zone) -> void:
	Ereignisse.schandtat.disconnect(_hoere)
	await Zonenlauf.weg(z, lauf)


func test_maurice() -> void:
	var z := await _neu(2)
	lauf.pruefe(z.ostereier.maurice == null, "Bei 50 % ist Maurice nicht da")
	Spiel.koerper.pegel = 65.0
	await Arena.warte(lauf, 0.1)
	var m: Maurice = z.ostereier.maurice
	lauf.pruefe(m != null and m.kennung == "maurice", "Ab 60 % ist er da")
	var ort := m.global_position
	await Arena.warte(lauf, 3.0)
	lauf.pruefe(m.global_position.distance_to(ort) > 1.5, "Er läuft herum: %.1f m" % m.global_position.distance_to(ort))
	# Sein Name erscheint nur beim Hinsehen
	var f := Spiel.fistus
	m.steht_fest = true
	m._gafft = 60.0
	f.global_position = m.global_position + Vector3(0, 0, 3.0)
	await Arena.warte(lauf, 0.1)
	f.schaue_an(m.mitte())
	await Arena.warte(lauf, 0.3)
	lauf.pruefe(m.figur.schild.visible, "Hingeschaut: sein Name steht da")
	f.schaue_an(m.mitte() + Vector3(8, 0, 0))
	await Arena.warte(lauf, 0.3)
	lauf.pruefe(not m.figur.schild.visible, "Weggeschaut: kein Name")
	var arten: int = Spiel.stand.dauerhaft.club_arten.size()
	var punkte := Spiel.stand.punkte
	m.nimm_treffer(Treffer.neu(f, "leicht", 5.0))
	await lauf.physics_frame
	lauf.pruefe("maurice" in _taten and Spiel.stand.punkte - punkte == int(Werte.zahl("punkte", "punkte.maurice")), "Der erste Treffer gibt Punkte")
	lauf.pruefe(Ton.ist_lauter(), "Die Musik wird lauter")
	lauf.pruefe(Spiel.stand.dauerhaft.club_arten.size() == arten, "Er zählt nicht als Schandtat für die Prügelei")
	m.nimm_treffer(Treffer.neu(f, "leicht", 5.0))
	lauf.pruefe(_taten.count("maurice") == 1, "Nur der erste Treffer zählt")
	await Arena.warte(lauf, 0.5)
	m.nimm_treffer(Treffer.neu(f, "schwer", 100.0))
	await Arena.warte(lauf, 0.3)
	lauf.pruefe(m.liegt and _taten.count("maurice_liegt") == 1, "K. o. gibt noch einmal Punkte")
	Ton._lauter = 0.001
	Ton._process(0.1)
	lauf.pruefe(not Ton.ist_lauter(), "Danach ist die Musik wieder normal")
	await _weg(z)


func test_stillstehen() -> void:
	var z := await _neu(2)
	Spiel.koerper.pegel = 40.0
	var f := Spiel.fistus
	f.global_position = Vector3(0, 0.02, 0)
	var g := Gast.neu("aengstlich")
	g.position = Vector3(3, 0, 1)
	g.steht_fest = true
	g.rotation.y = 0.0
	z.add_child(g)
	await Arena.warte(lauf, 7.0)
	lauf.pruefe(not "ei_stille" in _taten, "Nach 7 s ist noch nichts")
	await Arena.warte(lauf, 2.5)
	lauf.pruefe(_taten.count("ei_stille") == 1, "Nach 8 s starren alle: %s" % [_taten])
	await Arena.warte(lauf, 1.0)
	lauf.pruefe(g.starrt > 0.0 and absf(g.winkel_zu(f.global_position)) < 0.3, "Der Gast daneben schaut her")
	lauf.pruefe(z.menge == null or Vector2(z.menge.blick.x, z.menge.blick.z).length() < 1.0, "Die Menge schaut her")
	await Arena.warte(lauf, 9.0)
	lauf.pruefe(_taten.count("ei_stille") == 1, "Das gibt es nur einmal")
	await _weg(z)


func test_punktlandung() -> void:
	var z := await _neu(2)
	var k := Spiel.koerper
	k.pegel = 75.0
	k._kommt = 40.0
	k._kommt_tempo = 40.0
	k.steht_still = true
	await Arena.warte(lauf, 2.0)
	lauf.pruefe(not "ei_punktlandung" in _taten, "Zu viel getrunken zählt nicht")
	k.pegel = 92.0
	k._kommt = 8.0
	k._kommt_tempo = 8.0
	await Arena.warte(lauf, 2.0)
	lauf.pruefe(_taten.count("ei_punktlandung") == 1, "Genau 100 % ist eine Punktlandung")
	await _weg(z)


func test_schild_abwerfen() -> void:
	var z := await _neu(1)
	var lose: Baumelt = z.find_children("*", "", true, false).filter(func(n: Node) -> bool: return n is Baumelt)[0]
	var ziel := lose.global_position + Vector3(0, -1.6, 0)
	lauf.pruefe(not lose.nimm_treffer(Treffer.neu(null, "wurf", 5.0)) and not lose.gefallen, "Nur Fistus kann es abwerfen")
	# Eine echte Flasche vom Teppich aus, mit Tempo und Bogen wie beim Werfen
	var f := Spiel.fistus
	f.global_position = Vector3(5, 0.02, -7.5)
	await Arena.warte(lauf, 0.2)
	f.schaue_an(ziel)
	var flug := Geschoss.neu(Treffer.neu(f, "wurf", 5.0), null, f.augen() + f.blick() * 0.4, f.blick() * Werte.zahl("kampf", "wurf.tempo") + Vector3.UP * 1.2)
	z.add_child(flug)
	await Arena.warte(lauf, 0.9)
	lauf.pruefe(lose.gefallen, "Eine geworfene Flasche löst es")
	await Arena.warte(lauf, 2.2)
	lauf.pruefe(lose._teil.global_position.y < 0.4, "Es liegt am Boden: %.2f m" % lose._teil.global_position.y)
	lauf.pruefe(_taten.count("ei_schild") == 1 and not lose.nimm_treffer(Treffer.neu(f, "wurf", 5.0)), "Das gibt es nur einmal")
	lauf.pruefe(Baumelt.KENNUNG in Spiel.stand.zerstoert, "Der Spielstand merkt es sich")
	await _weg(z)


func test_winge() -> void:
	var z := await _neu(1)
	var w: Winge = z.find_children("*", "", true, false).filter(func(n: Node) -> bool: return n is Winge)[0]
	var koerper := w.find_children("*", "CollisionObject3D", true, false)
	lauf.pruefe(w.figur != null and not w.is_in_group("figuren") and koerper.size() == 1 and koerper[0] is Einstecker and koerper[0].collision_layer == Einstecker.EBENE, "Winge kämpft nicht und steht niemandem im Weg, einstecken kann er")
	for t in Texte.alle("winge"):
		lauf.pruefe("alleweil!" in t.to_lower(), "Winge: " + t)
	var saetze := []
	var hoere := func(wer: Node, t: String, _d: float) -> void:
		if wer == w:
			saetze.append(t)
	Ereignisse.sprechblase.connect(hoere)
	Spiel.fistus.global_position = Vector3(14, 0.02, -5)
	var vorher := w.am_grill
	await Arena.warte(lauf, Winge.GRILLT + 0.5)
	lauf.pruefe(vorher and not w.am_grill, "Nach dem Grillen dreht er sich zur Klappe")
	Ereignisse.sprechblase.disconnect(hoere)
	lauf.pruefe(not saetze.is_empty() and saetze.all(func(t: String) -> bool: return t in Texte.alle("winge")), "In der Nähe ruft er: %s" % [saetze])
	await _weg(z)


func test_dauerraucher() -> void:
	var z := await _neu(2)
	var r := z.raucher as Raucher
	lauf.pruefe(r != null and r.kennung == "raucher", "Er steht im Club")
	lauf.pruefe(r.name_text == "Harry", "Er heißt Harry")
	var schild := r.find_children("*", "Label3D", true, false).filter(func(l: Label3D) -> bool: return l.text == "Harry" and l.is_in_group("namen"))
	lauf.pruefe(schild.size() == 1, "Sein Name steht auf dem Schild")
	lauf.pruefe(Sprecher.fuer(r) == "raucher", "Er hat eine eigene Stimme")
	lauf.pruefe(r.raucht() and r.figur.sache_in_hand("Left") != null, "Er hält einen Joint, mit links führt er ihn zum Mund")
	var ort := r.global_position
	var qualm := false
	for i in 90:
		await Arena.warte(lauf, 0.1)
		qualm = qualm or r._qualm.emitting
		if qualm:
			break
	lauf.pruefe(qualm, "Er zieht und bläst Rauch aus")
	lauf.pruefe(r.global_position.distance_to(ort) < 0.5, "Er bleibt an seinem Platz")
	lauf.pruefe(not r.kaempft, "Er kämpft nicht")
	r.sache = null
	r._bis_zum_zug = 0.1
	r._qualm.emitting = false
	await Arena.warte(lauf, 2.5)
	lauf.pruefe(not r._qualm.emitting, "Ohne Joint kein Rauch")
	r.nimm_treffer(Treffer.neu(Spiel.fistus, "schwer", 500.0))
	await Arena.warte(lauf, 0.3)
	lauf.pruefe(r.liegt, "Er lässt sich umhauen wie jeder Gast")
	await _weg(z)


## Von selbst sagt er nur seine acht Sätze, alles andere nur als Antwort
func test_harry_redet() -> void:
	var z := await _neu(2)
	var r := z.raucher as Raucher
	var saetze: Array[String] = []
	var hoere := func(wer: Node, text: String, _dauer: float) -> void:
		if wer == r:
			saetze.append(text)
	Ereignisse.sprechblase.connect(hoere)
	var eigene := Texte.alle("harry")
	lauf.pruefe(eigene.size() == 8 and Texte.alle("harry.joint_weg").size() == 1 and Texte.alle("harry.getroffen").size() == 1, "Er hat zehn eigene Sätze")
	Spiel.fistus.global_position = r.global_position + Vector3(-1.4, 0.02, -1.4)
	r.redet_von = 0.5
	r.redet_bis = 1.0
	r._redepause = 0.1
	for i in 120:
		r._bis_zum_einnicken = 30.0
		await Arena.warte(lauf, 0.1)
		if saetze.size() >= 10:
			break
	lauf.pruefe(saetze.size() >= 8 and saetze.all(func(t: String) -> bool: return t in eigene), "In der Nähe redet er von selbst, nur eigene Sätze: %s" % [saetze])
	r.redet_von = 900.0
	r.redet_bis = 900.0
	r._redepause = 900.0

	saetze.clear()
	Spiel.fistus.anquatschen.mache_an(r)
	lauf.pruefe(saetze.size() == 1 and saetze[0] in Texte.alle("gast.anmachen"), "Auf eine Anmache antwortet er wie die anderen: %s" % [saetze])
	saetze.clear()
	Spiel.fistus.anquatschen.bettle(r, Texte.alle("fistus.schnorren")[0])
	lauf.pruefe(saetze.size() == 1 and saetze[0] in Texte.alle("gast.schnorren_nein") + Texte.alle("gast.schnorren_ja"), "Aufs Schnorren auch: %s" % [saetze])
	saetze.clear()
	Spiel.fistus.anquatschen.spiele_vor(r)
	lauf.pruefe(saetze.size() == 1 and saetze[0] in Texte.alle("gast.lied") + Texte.alle("gast.lied_kennt"), "Aufs Lied auch: %s" % [saetze])
	saetze.clear()
	r.angepinkelt()
	lauf.pruefe(saetze.size() == 1 and saetze[0] in Texte.alle("gast.angepinkelt"), "Aufs Anpinkeln auch: %s" % [saetze])

	r.tut = Gast.Tut.ALLTAG
	for i in 6:
		saetze.clear()
		r.sache = Sache.neu("joint")
		r.beklaut("joint")
		lauf.pruefe(saetze == [Texte.alle("harry.joint_weg")[0]], "Joint weg, Satz 9: %s" % [saetze])
	for i in 6:
		saetze.clear()
		r._aua = 0.0
		r.leben = r.leben_max
		r.nimm_treffer(Treffer.neu(Spiel.fistus, "leicht", 1.0))
		lauf.pruefe(saetze == [Texte.alle("harry.getroffen")[0]], "Getroffen, Satz 10: %s" % [saetze])
	Ereignisse.sprechblase.disconnect(hoere)
	await _weg(z)


## Alle 20 bis 40 Sekunden sackt er im Stehen zusammen, schreckt hoch und redet weiter
func test_harry_nickt_ein() -> void:
	var z := await _neu(2)
	var r := z.raucher as Raucher
	Spiel.fistus.global_position = r.global_position + Vector3(-1.4, 0.02, -1.4)
	var ort := r.global_position
	var kopf := func() -> float: return (r.figur.skelett.global_transform * r.figur.skelett.get_bone_global_pose(r.figur.skelett.find_bone("Head")).origin).y - r.global_position.y
	var hoch: float = kopf.call()
	var nach := []
	var hoere := func(wer: Node, text: String, _dauer: float) -> void:
		if wer == r:
			nach.append([r.nickt(), text])
	Ereignisse.sprechblase.connect(hoere)
	var zeit := 0.0
	var beginn: Array[float] = []
	var tief := 9.0
	var wach := 0.0
	var vorher := false
	# Drei Pausen von höchstens 41 s
	while zeit < 123.0 and beginn.size() < 3:
		await Arena.warte(lauf, 0.1)
		zeit += 0.1
		if r.nickt() and not vorher:
			beginn.append(zeit)
			nach.clear()
		vorher = r.nickt()
		if r.nickt():
			tief = minf(tief, kopf.call())
			if r._nickt < 0.9:
				wach = maxf(wach, kopf.call())
	lauf.pruefe(beginn.size() == 3, "Er nickt immer wieder ein: %s" % [beginn])
	for i in beginn.size():
		var pause := beginn[i] - (beginn[i - 1] if i > 0 else 0.0)
		lauf.pruefe(pause > 19.0 and pause < 41.0, "Pause bis zum Einnicken: %.1f s" % pause)
	lauf.pruefe(tief < hoch - 0.35, "Er sackt zusammen: Kopf von %.2f auf %.2f m" % [hoch, tief])
	lauf.pruefe(wach > hoch - 0.12, "Er schreckt wieder hoch: %.2f m" % wach)
	for i in 60:
		if not nach.is_empty():
			break
		await Arena.warte(lauf, 0.1)
	lauf.pruefe(not nach.is_empty() and nach[0][1] in Texte.alle("harry"), "Danach redet er weiter: %s" % [nach])
	while r.nickt():
		await Arena.warte(lauf, 0.1)
	r._bis_zum_einnicken = 0.0
	await Arena.warte(lauf, 3.1)
	var unten: float = kopf.call()
	r.beklaut("joint")
	var oben := 0.0
	for i in 8:
		await Arena.warte(lauf, 0.1)
		oben = maxf(oben, kopf.call())
	lauf.pruefe(unten < hoch - 0.3 and oben > hoch - 0.12 and not r.nickt(), "Wer ihn im Schlaf beklaut, weckt ihn: %.2f auf %.2f m, sonst %.2f" % [unten, oben, hoch])
	lauf.pruefe(r.global_position.distance_to(ort) < 0.5 and not r.liegt, "Er bleibt dabei an seinem Platz stehen")
	Ereignisse.sprechblase.disconnect(hoere)
	await _weg(z)
