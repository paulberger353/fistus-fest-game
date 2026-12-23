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
	lauf.pruefe(w.figur != null and not w.is_in_group("figuren") and w.find_children("*", "CollisionObject3D", true, false).is_empty(), "Winge steht nur zum Anschauen da")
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
	lauf.pruefe(Sprecher.fuer(r) == "raucher", "Er hat eine eigene Stimme")
	lauf.pruefe(r.raucht(), "Er hält einen Joint")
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
