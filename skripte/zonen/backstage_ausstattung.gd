class_name BackstageAusstattung
extends RefCounted
## Hängt Aussehen und Licht ins Backstage: je Raum ein Netz, eigene Farben, höchstens ein Schatten.


static func stelle_auf(z: Zone, tueren: Dictionary) -> void:
	var sicht := BackstageSicht.neu(tueren)
	for r: Array in [
		["flur", BackstageFlure.flur], ["kreuzung", BackstageFlure.kreuzung], ["flur_ost", BackstageFlure.flur_ost],
		["kostuem", BackstageFlure.kostuem], ["gang_west", BackstageFlure.gang_west], ["gang_nord", BackstageFlure.gang_nord],
		["gang_treppe", BackstageFlure.gang_treppe], ["kabelboden", BackstageFlure.kabelboden], ["leitlinien", BackstageFlure.leitlinien],
		["vip", BackstageZimmer.vip], ["kueche", BackstageZimmer.kueche], ["raucher", BackstageZimmer.raucher],
		["instrumente", BackstageZimmer.instrumente], ["klo", BackstageZimmer.klo], ["garderobe", BackstageZimmer.garderobe],
		["lager", BackstageLager.lager], ["laufsteg", BackstageLager.laufsteg], ["rampe", BackstageLager.rampe],
		["portraet", BackstageRaum.portraet], ["sofa", BackstageRaum.sofa],
	]:
		BackstageRaum.baue(sicht.halter(z, r[0]), "backstage_" + r[0], hash(r[0]) % 997, r[1], r[0] in ["kreuzung", "sofa", "laufsteg"])
	for r: Array in BackstageFein.raeume():
		BackstageRaum.baue(sicht.halter(z, r[0]), "backstage_fein_" + r[0], hash(r[0]) % 991, r[1], false)
	BackstageMehr.stelle_auf(z, sicht)
	_schilder(sicht, z)
	for n: String in tueren:
		_tuerblatt(n, tueren[n])
	_verdecke(z)
	_licht(z)
	sicht.merke_lichter(z)
	z.add_child(sicht)


## Schilder über den Türen und die Lastentafel, jedes liegt auf seinem Blech oder auf der Wand
static func _schilder(sicht: BackstageSicht, z: Zone) -> void:
	var k := Kulisse.new(1)
	var kreuzung := Texte.alle("wand.kreuzung")
	for s: Array in [
		["kreuzung", "s", Vector3(-16.0, 2.59, 0.06), kreuzung[3], 0.15, BackstageFlure.ROSA], ["kreuzung", "w", Vector3(-3.2, 2.59, 0.06), kreuzung[4], 0.15, BackstageRaum.GELB],
		["kreuzung", "n", Vector3(13.5, 2.59, 0.06), kreuzung[5], 0.15, BackstageRaum.PAPIER], ["kreuzung", "n", Vector3(18.5, 2.59, 0.06), kreuzung[6], 0.14, BackstageRaum.PAPIER],
		["lager", "o", Vector3(-2.7, 3.5, 0.015), Texte.alle("wand.lager")[1], 0.17, BackstageRaum.GELB]]:
		BackstageRaum.seite(k, s[0], s[1])
		var l := Bau.beschriftung(s[3], s[4], s[5], false, "titel", 0.0)
		l.width = 3.0 / l.pixel_size
		l.transform = k.lage.translated_local(s[2])
		sicht.halter(z, s[0]).add_child(l)


static func netz(z: Node, name_: String, ort: Vector3, macht: Callable, dreh := 0.0, schatten := false) -> Node3D:
	var n := Node3D.new()
	n.position = ort
	n.rotation_degrees.y = dreh
	BackstageRaum.baue(n, "backstage_" + name_, hash(name_) % 997, macht, schatten)
	z.add_child(n)
	return n


static func _tuerblatt(name_: String, t: Tuer) -> void:
	var art := ""
	for d: Dictionary in BackstagePlan.TUEREN:
		if d.name == name_:
			art = d.blatt
	BackstageRaum.baue(t.get_child(0), "backstage_blatt_%s_%.1f" % [art, t.breite], 37, BackstageFlure.tuer.bind(art, t.breite, t.hoehe), false)
	# Auch die geschlossene Tür verdeckt, was dahinter liegt
	var k := BoxOccluder3D.new()
	k.size = Vector3(t.breite - 0.06, t.hoehe - 0.06, 0.04)
	var v := OccluderInstance3D.new()
	v.occluder = k
	v.position = Vector3(t.breite / 2.0, t.hoehe / 2.0, 0)
	t.get_child(0).add_child(v)


## Wände verdecken, was dahinter liegt. Sonst zeichnet die Karte alle Räume auf einmal.
static func _verdecke(z: Zone) -> void:
	for w: Dictionary in BackstagePlan.waende():
		var stuecke := []
		var x: float = w.a
		var liste: Array = w.oeffnungen.duplicate()
		liste.sort_custom(func(p: Array, q: Array) -> bool: return p[0] < q[0])
		for o: Array in liste:
			stuecke.append([x, o[0] - o[1] / 2.0, w.ab])
			stuecke.append([o[0] - o[1] / 2.0, o[0] + o[1] / 2.0, w.ab + o[2]])
			x = o[0] + o[1] / 2.0
		stuecke.append([x, w.e, w.ab])
		for s: Array in stuecke:
			if s[1] - s[0] < 0.3 or w.hoch - s[2] < 0.3:
				continue
			var k := BoxOccluder3D.new()
			# Dünner als die Wand, sonst verschwindet, was an ihr hängt
			k.size = Vector3(s[1] - s[0], w.hoch - s[2], 0.1) if w.laengs else Vector3(0.1, w.hoch - s[2], s[1] - s[0])
			var v := OccluderInstance3D.new()
			v.occluder = k
			var m: float = (s[0] + s[1]) / 2.0
			var y: float = (w.hoch + s[2]) / 2.0
			v.position = Vector3(m, y, w.linie) if w.laengs else Vector3(w.linie, y, m)
			z.add_child(v)


static func _licht(z: Zone) -> void:
	var bau := z.bau
	# Flur: drei kalte Inseln, die mittlere flackert
	for x: float in [1.5, 5.5, 9.5]:
		var r := Kulisse.haenge_an(z, Kulisse.hole("backstage_roehre", 1, BackstageRaum.roehre))[0]
		r.position = Vector3(x, 2.98, 0)
		var l := bau.licht(Vector3(x, 2.6, 0), Color("#cdf4dc"), 1.5, 3.9)
		if x == 5.5:
			z.add_child(Flackern.neu(r, 1.25, 0.35, Vector2(4.0, 9.0), l))
	bau.licht(Vector3(4.1, 1.4, -1.75), Color("#6aa8ff"), 1.0, 2.6)
	# Kreuzung: ein warmer Kegel in der Mitte, der Kopf leuchtet dazu
	bau.strahler(Vector3(16, 5.0, 0.2), Vector3(16, 0, 0), Color("#ffc27a"), 9.0, 44.0, 9.0, true)
	bau.licht(Vector3(16, 3.6, 2.2), Color("#d070ff"), 1.4, 4.6)
	bau.licht(Vector3(20.0, 1.9, -3.4), Color("#ffb060"), 0.8, 2.8)
	bau.licht(Vector3(12.2, 2.8, 3.4), Color("#e8a060"), 0.7, 3.4)
	# Flur Ost: Rot, an seinem Ende dringt das Lager durch
	bau.licht(Vector3(23.0, 2.6, 0), Color("#ff5040"), 1.5, 4.2)
	bau.licht(Vector3(27.0, 2.6, 0), Color("#ff4038"), 1.3, 4.0)
	# VIP: Rosa und Violett
	bau.licht(Vector3(7.7, 2.5, -5.4), Color("#ff86a4"), 2.2, 5.6)
	bau.licht(Vector3(3.6, 2.7, -7.6), Color("#ff4fae"), 1.5, 4.4)
	bau.licht(Vector3(9.6, 2.3, -8.4), Color("#b060ff"), 1.4, 4.2)
	bau.licht(Vector3(3.0, 2.2, -4.6), Color("#ffb060"), 0.9, 3.2)
	# Eingang: warm unter dem Vordach, rosa im Windfang
	bau.licht(Vector3(6.5, 2.2, -0.95), Color("#ffd49a"), 1.1, 2.4)
	bau.licht(Vector3(6.5, 2.15, -2.2), Color("#ff9ac0"), 1.2, 2.2)
	# Küche: warmes Gelb über der Insel, rote Lampen am Buffet
	bau.strahler(Vector3(5.7, 3.0, 4.9), Vector3(5.7, 0, 4.9), Color("#ffd890"), 5.0, 62.0, 6.0, true)
	bau.licht(Vector3(5.7, 1.9, 5.8), Color("#ffd890"), 1.1, 5.2)
	bau.licht(Vector3(6.2, 1.5, 2.5), Color("#ff5a30"), 0.9, 2.4)
	bau.licht(Vector3(9.0, 1.5, 2.5), Color("#ff5a30"), 0.9, 2.4)
	bau.licht(Vector3(6.3, 1.7, 8.3), Color("#ffe8b0"), 0.8, 3.0)
	# Raucherkammer: Funzel und Mond
	bau.licht(Vector3(15.0, 1.95, -6.9), Color("#ffa040"), 1.0, 3.2)
	bau.strahler(Vector3(13.4, 2.85, -7.6), Vector3(13.2, 0, -7.7), Color("#7aa8e8"), 3.4, 42.0, 4.5)
	# Instrumentenkammer: nur ein Streifen
	bau.strahler(Vector3(18.5, 2.4, -5.3), Vector3(18.5, 0.6, -9.6), Color("#ffb070"), 4.2, 32.0, 6.0)
	bau.licht(Vector3(18.5, 1.9, -8.6), Color("#c88a5a"), 0.8, 4.2)
	# Garderobe: Birnen am Spiegel, Discokugel
	bau.licht(Vector3(12.0, 1.9, 10.5), Color("#ffdc90"), 1.6, 4.6)
	bau.strahler(Vector3(16, 3.6, 8.0), Vector3(16, 0.5, 10.2), Color("#ffd2a8"), 5.0, 56.0, 7.0, true)
	bau.licht(Vector3(16, 2.6, 13.4), Color("#ff8fd0"), 1.4, 4.6)
	bau.licht(Vector3(19.0, 2.6, 7.0), Color("#b890ff"), 0.9, 4.0)
	# Kostümgang: eine rote Notleuchte
	bau.licht(Vector3(25, 2.4, 6.6), Color("#ff3a34"), 1.7, 5.0)
	# Klo: kalt, über dem Thron ein Strahler
	bau.licht(Vector3(24.4, 2.4, 3.6), Color("#c8f0ff"), 1.0, 4.4)
	bau.strahler(Vector3(26.4, 2.7, 2.5), Vector3(27.3, 0.4, 2.5), Color("#ffe0a0"), 5.0, 34.0, 4.5)
	# Technikgang: blaue Punkte, durch die Türspalte fällt das Licht der Räume
	for p: Vector3 in [Vector3(1.0, 2.1, -4.5), Vector3(1.4, 2.1, -9.4), Vector3(7, 2.1, -11.2), Vector3(12.8, 2.1, -11.2), Vector3(18.4, 2.1, -11.2), Vector3(24.4, 2.9, -11.2), Vector3(28.8, 4.4, -11.2)]:
		bau.licht(p, Color("#4a90ff"), 0.9, 3.8)
	bau.licht(Vector3(30.2, 4.6, -9.1), Color("#ffb060"), 0.9, 2.6)
	# Lager: Lichtkegel in der Mitte, Neon am Rand, Violett von der Bühne
	bau.strahler(Vector3(35.4, 5.3, -0.8), Vector3(35.4, 0, -0.8), Color("#ffdc98"), 11.0, 48.0, 9.0, true)
	bau.licht(Vector3(32.2, 3.9, 5.4), Color("#ffe8b0"), 1.5, 5.6)
	bau.licht(Vector3(38.2, 3.9, 5.4), Color("#ffe8b0"), 1.5, 5.6)
	bau.licht(Vector3(35.0, 3.9, -5.4), Color("#ffe2a0"), 1.2, 5.6)
	bau.licht(Vector3(39.6, 2.6, 2.5), Color("#c890e0"), 1.0, 5.0)
	bau.licht(Vector3(31.0, 2.0, 0.4), Color("#ff9a60"), 0.7, 3.4)
	bau.licht(Vector3(38, 2.6, -9.2), Color("#ff9a50"), 1.2, 3.4)
