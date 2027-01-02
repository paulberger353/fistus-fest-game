class_name PlatzFein
## Die kleinen Dinge im Freien: Pflaster, Risse, Flicken, Leitungen, Lampen, Klingeln, Müll, Gras, Schindeln, dazu
## Beschläge für Häuser, Wagen, Laternen und Zäune aus strasse.glb. Alles ohne Kollision und ohne Schatten.
## Gebaut wird vorab (quellen/platz_netze.gd), im Spiel werden nur die Netze geladen und kachelweise hingestellt.

const LAGER := "platz_fein"
## Ändert sich eine davon, muss neu gebacken werden
const QUELLEN := ["res://skripte/welt/kulisse.gd", "res://skripte/welt/schriftzug.gd", "res://skripte/welt/feinbau.gd", "res://skripte/welt/netzlager.gd", "res://skripte/welt/strassenmoebel.gd",
	"res://skripte/zonen/platz_fein.gd", "res://skripte/zonen/platz_teile.gd", "res://skripte/zonen/platz_kulisse.gd", "res://skripte/zonen/platz_boden.gd", "res://skripte/zonen/platz_ebenen.gd"]
## Fertige Netze unter ihrem Namen in Kulisse, alle aus den Quellen oben
const NAMEN := ["platz_", "platzboden_", "ebene_", "fein_", "moebel_baum_", "moebel_teile_", "moebel_dixi", "moebel_lastenrad", "moebel_haltestelle", "moebel_container", "moebel_campingstuhl_", "moebel_tonne"]
## Teppich vor der Tür
const TEPPICH := Rect2(4.4, -16.0, 3.2, 8.4)
const WEGE: Array[Rect2] = [Rect2(19.9, -1.0, 8.8, 4.0), Rect2(24.9, 2.8, 3.8, 13.4), Rect2(24.9, -12.2, 3.8, 11.6)]
const PAVILLON := Rect2(25.3, -6.7, 5.4, 5.4)


## Name, Sichtweite in Metern, Kachel in Metern, Bauplan
static func stuecke() -> Array:
	return [
		["gehweg", 34.0, 11.4, _gehweg], ["fahrbahn", 34.0, 11.4, _fahrbahn], ["platz", 30.0, 10.0, _platz], ["krumen", 15.0, 8.0, _krumen],
		["club", 48.0, 13.5, _club], ["bunker", 60.0, 21.0, _bunker], ["mauern", 36.0, 12.0, _mauern], ["zettel", 20.0, 10.0, _zettel],
		["wiese", 24.0, 8.0, _wiese], ["park", 34.0, 12.0, _park], ["lieferhof", 32.0, 14.0, _lieferhof], ["dach", 22.0, 14.0, _dach], ["leitungen", 45.0, 20.0, _leitungen]]


## Muss vor allem anderen laufen, dann finden auch die alten Bauteile ihre fertigen Netze
static func lade() -> void:
	Netzlager.verteile(Netzlager.hole(LAGER, QUELLEN))


static func stelle_auf(wurzel: Node3D) -> void:
	var fertig: Dictionary = Netzlager.hole(LAGER, QUELLEN).get("kacheln", {})
	var oben := Node3D.new()
	oben.name = "Fein"
	wurzel.add_child(oben)
	for s: Array in stuecke():
		var k := Node3D.new()
		k.name = "Fein_" + s[0]
		oben.add_child(k)
		for t: Dictionary in fertig[s[0]] if fertig.has(s[0]) else baue(s):
			Kulisse.haenge_an(k, t, false, s[1])


static func baue(s: Array) -> Array:
	var k := Kulisse.new(hash(s[0]) % 1000)
	s[3].call(k)
	return Netzlager.kacheln(k.netze(), s[2])


## Dieselbe Verfeinerung an viele gleiche Requisiten. Je Feld von 14 m ein Zeichenaufruf und Stoff, sonst gälte die Sichtweite
## nur für die Mitte der ganzen Reihe. liste wie bei Bau.reihe
static func reihe(wurzel: Node, name_: String, liste: Array, weite := 30.0) -> void:
	var netze := Kulisse.hole("fein_" + name_, hash(name_) % 1000, PlatzTeile.baue.bind(name_))
	var felder := {}
	for l: Array in liste:
		var f := Vector2i(floori(l[0].x / 14.0), floori(l[0].z / 14.0))
		if not felder.has(f):
			felder[f] = []
		felder[f].append(l)
	for s: String in netze:
		for f: Vector2i in felder:
			var teil: Array = felder[f]
			var mm := MultiMesh.new()
			mm.transform_format = MultiMesh.TRANSFORM_3D
			mm.mesh = netze[s]
			mm.instance_count = teil.size()
			for i in teil.size():
				var gross: float = teil[i][2] if teil[i].size() > 2 else 1.0
				mm.set_instance_transform(i, Transform3D(Basis(Vector3.UP, deg_to_rad(teil[i][1])).scaled(Vector3.ONE * gross), teil[i][0]))
			var m := MultiMeshInstance3D.new()
			m.multimesh = mm
			m.material_override = Materialien.hole({"matt": "Kulisse", "hell": "Leuchten", "glas": "Glas"}[s])
			m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			m.visibility_range_end = weite
			wurzel.add_child(m)


## Verfeinerung an eine einzelne Requisite hängen
static func haenge_an(n: Node, name_: String, weite := 30.0) -> void:
	Kulisse.haenge_an(n, Kulisse.hole("fein_" + name_, hash(name_) % 1000, PlatzTeile.baue.bind(name_)), false, weite)


# --- Hilfen ------------------------------------------------------------------

## Baut auf einer Wand. ort und dreh wie in PlatzKulisse, vor: Abstand von der Grundfläche
static func _an_wand(k: Kulisse, ort: Vector3, dreh: float, vor: float, macht: Callable) -> void:
	k.stelle(ort, dreh)
	k.lage = k.lage.translated_local(Vector3(0, 0, vor))
	macht.call()
	k.stelle(Vector3.ZERO)


static func _r(k: Kulisse, a: float, b: float) -> float:
	return k.zufall.randf_range(a, b)


## Punkte auf einer Fläche, an denen nichts anderes liegt
static func _orte(k: Kulisse, f: Rect2, zahl: int, frei: Array[Rect2] = []) -> Array[Vector2]:
	var l: Array[Vector2] = []
	for i in zahl:
		var p := Vector2(_r(k, f.position.x, f.end.x), _r(k, f.position.y, f.end.y))
		if not frei.any(func(r: Rect2) -> bool: return r.has_point(p)):
			l.append(p)
	return l


## Körnung: helle und dunkle Splitter im Belag
static func _korn(k: Kulisse, f: Rect2, zahl: int, y: float, ton: Color, frei: Array[Rect2] = []) -> void:
	for p: Vector2 in _orte(k, f, zahl, frei):
		var r := _r(k, 0.012, 0.045)
		var w := k.zufall.randf() * TAU
		var t := k.schwanke(ton, 0.5)
		var o := Vector3(p.x, y, p.y)
		var e: Array[Vector3] = []
		for i in 4:
			e.append(o + Vector3(cos(w + TAU * i / 4.0), 0, sin(w + TAU * i / 4.0)) * r * _r(k, 0.6, 1.3))
		k.dreieck(e[0], e[1], e[2], t)
		k.dreieck(e[0], e[2], e[3], t)


## Feine Haarrisse im Boden
static func _risse(k: Kulisse, f: Rect2, zahl: int, y: float, lang := Vector2(0.8, 2.6), frei: Array[Rect2] = []) -> void:
	for p: Vector2 in _orte(k, f, zahl, frei):
		Feinbau.an(k, Feinbau.liegend(Vector3(p.x, y, p.y)), func() -> void:
			Feinbau.riss(k, Vector2.ZERO, k.zufall.randf() * TAU, _r(k, lang.x, lang.y), _r(k, 0.008, 0.02), 0.001))


# --- Straße -------------------------------------------------------------------

static func _gehweg(k: Kulisse) -> void:
	for s: Array in [[16.2, 18.38, 18.5, 1.0], [25.62, 28.0, 25.5, -1.0]]:
		var a: float = s[0]
		var e: float = s[1]
		# Zwei Streifen Kleinpflaster, dazwischen Platten
		Feinbau.pflaster(k, Rect2(-34, a, 68, 0.36), 0.0175, Color("#5a5560"), Vector2(0.17, 0.12), 0.012)
		Feinbau.pflaster(k, Rect2(-34, e - 0.36, 68, 0.36), 0.0175, Color("#5a5560"), Vector2(0.17, 0.12), 0.012)
		Feinbau.pflaster(k, Rect2(-34, a + 0.36, 68, e - a - 0.72), 0.0175, Color("#6a6670"), Vector2(0.5, 0.36), 0.014, [], 0.008)
		# Bordsteine, an der Einfahrt und am Überweg abgesenkt
		for b: Array in [[-34.0, -11.0, 0.075], [-11.0, -7.4, 0.055], [-7.4, 0.2, 0.075], [0.2, 4.6, 0.055], [4.6, 25.0, 0.075], [25.0, 28.8, 0.055], [28.8, 34.0, 0.075]]:
			Feinbau.bordstein(k, Vector3(b[0], 0, s[2]), Vector3(b[1], 0, s[2]), b[2], 0.25, Color("#85818a"), 0.95)
		# Rinnstein aus drei Reihen
		Feinbau.pflaster(k, Rect2(-34, s[2] + (0.13 if s[3] > 0.0 else -0.49), 68, 0.36), 0.0045, Color("#47444e"), Vector2(0.2, 0.12), 0.009)
		# Unkraut in den Fugen
		for i in 150:
			var z := e - 0.02 if s[3] < 0.0 else a + 0.03
			Feinbau.grasbueschel(k, Vector3(_r(k, -33.8, 33.8), 0.02, z + _r(k, -0.05, 0.05)), _r(k, 0.08, 0.24), Color("#5a7238"), 6)
		for i in 40:
			Feinbau.grasbueschel(k, Vector3(_r(k, -33.8, 33.8), 0.0, s[2] + s[3] * 0.15), _r(k, 0.05, 0.13), Color("#4f6434"), 5)
		Feinbau.streu(k, Rect2(-33, a + 0.1, 66, e - a - 0.2), 130, ["zettel", "laub", "papier", "laub", "dose", "flasche", "scherben"], 0.032)


static func _fahrbahn(k: Kulisse) -> void:
	var f := Rect2(-33.8, 19.05, 67.6, 5.9)
	_korn(k, f, 4200, 0.0072, Color("#4a4854"))
	_risse(k, f, 46, 0.0078, Vector2(1.0, 3.4))
	for p: Array in [[-15.8, 23.4, 2.4, 1.0, 3.0], [-23.0, 21.2, 1.6, 1.1, -5.0], [-9.4, 23.0, 1.3, 1.9, 2.0], [-2.0, 21.2, 2.2, 0.9, 0.0], [12.6, 21.0, 1.9, 1.2, 6.0], [17.6, 21.4, 1.2, 0.8, -8.0], [23.4, 20.2, 2.6, 0.8, 1.0], [28.2, 23.2, 1.4, 1.6, 4.0], [-29.4, 22.6, 1.8, 0.9, 10.0]]:
		Feinbau.flicken(k, Vector3(p[0], 0.008, p[1]), Vector2(p[2], p[3]), p[4], Color("#201f27"))
	# Aufgeschnittener Streifen für die Leitung zur Baugrube
	Feinbau.flicken(k, Vector3(12.8, 0.0079, 22.75), Vector2(5.6, 0.5), 0.0, Color("#1c1b22"))
	for x: float in [-27.0, -17.6, -8.0, 5.4, 15.6, 26.4]:
		Feinbau.gully(k, Vector3(x, 0.012, 18.98), 0.0, Vector2(0.62, 0.42))
		Feinbau.gully(k, Vector3(x + 3.0, 0.012, 25.02), 0.0, Vector2(0.62, 0.42))
	for g: Vector3 in [Vector3(-6, 0.012, 20.2), Vector3(13, 0.012, 23.6), Vector3(-24, 0.012, 23.0), Vector3(26.2, 0.012, 21.6)]:
		Feinbau.kanaldeckel(k, g)
	# Abgefahrene Kanten am Überweg und an der Mittellinie
	for i in 7:
		for j in 9:
			k.matte(Vector3(_r(k, 0.5, 4.3), 0.0084, 19.15 + i * 0.95 + _r(k, -0.24, 0.24)), Vector2(_r(k, 0.05, 0.3), _r(k, 0.02, 0.07)), Color("#33313b"), _r(k, -30, 30))
	for i in 23:
		for j in 5:
			k.matte(Vector3(-44 + i * 4.0 + _r(k, -0.95, 0.95), 0.0082, 22.0 + _r(k, -0.08, 0.08)), Vector2(_r(k, 0.04, 0.22), _r(k, 0.015, 0.05)), Color("#33313b"), _r(k, -20, 20))
	Feinbau.streu(k, Rect2(-33, 18.7, 66, 0.7), 120, ["laub", "laub", "zettel", "dose", "papier", "kiesel"], 0.012)
	Feinbau.streu(k, Rect2(-33, 24.6, 66, 0.7), 120, ["laub", "laub", "zettel", "flasche", "papier", "kiesel"], 0.012)
	Feinbau.streu(k, f, 90, ["zettel", "laub", "dose", "scherben", "konfetti"], 0.01)


# --- Vorplatz ------------------------------------------------------------------

static func _platz(k: Kulisse) -> void:
	var f := Rect2(-11.6, -15.2, 31.0, 30.6)
	var frei: Array[Rect2] = [TEPPICH]
	for p: Array in PlatzKulisse.PFUETZEN:
		frei.append(Rect2(p[0] - Vector2.ONE * p[1].x, Vector2.ONE * p[1].x * 2.0))
	_korn(k, f, 5200, 0.0088, Color("#5c5a66"), frei)
	_risse(k, f, 70, 0.0089, Vector2(0.8, 3.0), frei)
	for p: Array in [[-1.5, 3.2, 2.6, 1.7, 8.0], [4.2, -4.0, 1.8, 2.6, -14.0], [-10.4, -1.9, 1.6, 1.0, 24.0], [11.4, -12.2, 2.4, 1.3, 4.0], [-3.4, 10.6, 3.2, 1.6, -6.0], [-6.0, -9.0, 1.5, 1.0, 12.0], [15.6, 1.6, 1.9, 1.1, -9.0], [6.2, 7.4, 1.0, 2.2, 3.0], [-1.0, -12.6, 1.2, 0.9, -20.0], [17.4, 13.6, 1.4, 1.8, 6.0]]:
		Feinbau.flicken(k, Vector3(p[0], 0.0098, p[1]), Vector2(p[2], p[3]), -p[4], Color("#2b2932"))
	for g: Vector3 in [Vector3(2.4, 0.013, -8.7), Vector3(-8.4, 0.013, 3.6), Vector3(11.8, 0.013, 1.4), Vector3(-15.6, 0.013, -11.9), Vector3(-1.2, 0.013, 14.4)]:
		Feinbau.gully(k, g, 0.0, Vector2(0.78, 0.56))
	Feinbau.kanaldeckel(k, Vector3(-2.6, 0.012, -3.6), 0.46)
	Feinbau.kanaldeckel(k, Vector3(13.2, 0.012, -4.6), 0.4)
	for p: Array in PlatzKulisse.PFUETZEN:
		Feinbau.pfuetzenrand(k, Vector3(p[0].x, 0.0, p[0].y), p[1], p[2])
	# Traufstreifen am Club und Bordstein an den Mauern
	Feinbau.pflaster(k, Rect2(-11.8, -15.82, 15.6, 0.62), 0.0105, Color("#5c5862"), Vector2(0.2, 0.155), 0.018)
	Feinbau.pflaster(k, Rect2(8.4, -15.82, 11.3, 0.62), 0.0105, Color("#5c5862"), Vector2(0.2, 0.155), 0.018)
	Feinbau.bordstein(k, Vector3(-11.8, 0, -15.14), Vector3(3.8, 0, -15.14), 0.034, 0.1, Color("#77737c"), 0.7)
	Feinbau.bordstein(k, Vector3(8.4, 0, -15.14), Vector3(19.7, 0, -15.14), 0.034, 0.1, Color("#77737c"), 0.7)
	Feinbau.pflaster(k, Rect2(19.1, -14.8, 0.62, 14.0), 0.0105, Color("#5c5862"), Vector2(0.155, 0.2), 0.018)
	Feinbau.pflaster(k, Rect2(19.1, 3.0, 0.62, 12.6), 0.0105, Color("#5c5862"), Vector2(0.155, 0.2), 0.018)
	Feinbau.pflaster(k, Rect2(5.2, 15.05, 13.8, 0.62), 0.0105, Color("#5c5862"), Vector2(0.2, 0.155), 0.018)
	# Goldene Pfosten sind aus: Rand des Teppichs mit Fransen, Falten und Brandlöchern
	for s: float in [4.6, 7.4]:
		k.matte(Vector3(s + (0.07 if s < 6.0 else -0.07), 0.0125, -11.9), Vector2(0.09, 7.7), Color("#c8963a"))
		k.matte(Vector3(s + (0.2 if s < 6.0 else -0.2), 0.0125, -11.9), Vector2(0.03, 7.7), Color("#c8963a"))
	for i in 70:
		k.matte(Vector3(4.62 + i * 0.04, 0.0122, -7.95 + _r(k, -0.02, 0.02)), Vector2(0.018, 0.13), k.schwanke(Color("#c8963a"), 0.2), _r(k, -14, 14))
	for i in 9:
		Feinbau.an(k, Feinbau.liegend(Vector3(_r(k, 4.9, 7.1), 0.0125, _r(k, -15, -8.4))), func() -> void:
			k.klecks(Vector2.ZERO, Vector2.ONE * _r(k, 0.02, 0.07), 0.001, Color("#2a1014"), 7))
	for i in 26:
		Feinbau.an(k, Feinbau.liegend(Vector3(_r(k, 5.0, 7.0), 0.0123, _r(k, -15.4, -8.4))), func() -> void:
			k.klecks(Vector2.ZERO, Vector2(_r(k, 0.1, 0.4), _r(k, 0.05, 0.2)), 0.0004, k.schwanke(Color("#6a141c"), 0.2), 9))
	# Stellplätze: Nummern, abgeplatzte Linien, Anschlagsteine
	for x: float in [7.2, 10.9, 13.2, 16.9]:
		for i in 26:
			k.matte(Vector3(x + 0.06 + _r(k, -0.05, 0.05), 0.0095, _r(k, 2.9, 9.3)), Vector2(_r(k, 0.03, 0.08), _r(k, 0.04, 0.26)), Color("#3d3b44"), _r(k, -8, 8))
	for x: float in [9.0, 15.0]:
		k.quader(Vector3(x, 0, 2.62), Vector3(1.6, 0.1, 0.16), Color("#8a868e"), 0.03)
		for s in 5:
			k.quader(Vector3(x - 0.64 + s * 0.32, 0.004, 2.62), Vector3(0.14, 0.1, 0.165), Color("#c8a03a"), 0.03)


## Was erst aus der Nähe zählt: Kippen, Korken, Scherben, Zettel
static func _krumen(k: Kulisse) -> void:
	var klein := ["kippe", "kippe", "kippe", "korken", "korken", "scherben", "papier", "zettel", "kiesel", "laub"]
	var frei: Array[Rect2] = [TEPPICH]
	Feinbau.streu(k, Rect2(-11.6, -15.3, 15.6, 7.0), 420, klein, 0.012, frei)
	Feinbau.streu(k, Rect2(7.8, -15.2, 11.6, 12.0), 460, klein, 0.012, frei)
	Feinbau.streu(k, Rect2(-11.6, -8.0, 19.0, 11.0), 420, klein, 0.012, frei)
	Feinbau.streu(k, Rect2(-11.6, 3.0, 31.0, 12.4), 520, klein, 0.012)
	Feinbau.streu(k, Rect2(-19.6, -15.4, 7.2, 11.0), 330, klein, 0.012)
	Feinbau.streu(k, Rect2(-19.6, -2.0, 7.6, 17.4), 240, klein, 0.012)
	Feinbau.streu(k, Rect2(-33.6, -1.0, 13.4, 16.6), 380, klein, 0.012)
	Feinbau.streu(k, Rect2(-33, 16.3, 66, 2.0), 260, klein, 0.032)
	Feinbau.streu(k, Rect2(-33, 25.7, 66, 2.2), 260, klein, 0.032)
	Feinbau.streu(k, Rect2(-25.7, -3.6, 5.4, 5.3), 90, klein, PlatzEbenen.DACH + 0.012)
	Feinbau.streu(k, Rect2(25.7, -6.3, 4.6, 4.6), 70, ["kippe", "korken", "konfetti", "zettel", "laub"], PlatzEbenen.PAVILLON + 0.01)
	for w: Rect2 in WEGE:
		Feinbau.streu(k, w.grow(-0.2), 130, ["kiesel", "kiesel", "kippe", "laub", "korken"], 0.01, [PAVILLON])
	# Zigaretten rund um die Aschenbecher
	for o: Vector3 in [Vector3(9.2, 0.012, -14.6), Vector3(12.9, 0.012, -5.2), Vector3(-9, 0.012, -0.5), Vector3(15.4, 0.012, -3.4)]:
		for i in 34:
			Feinbau.kippe(k, o + Vector3(k.zufall.randfn(0.0, 0.4), 0, k.zufall.randfn(0.0, 0.4)))
	for o: Vector3 in [Vector3(1.9, 0, -14.3), Vector3(10.9, 0, -13.9), Vector3(-11.3, 0, -14.9), Vector3(18.8, 0, -13.8), Vector3(18.7, 0, 14.4), Vector3(5.7, 0, 14.9), Vector3(-1.2, 0, 12.5), Vector3(-19.2, 0, 1.2), Vector3(-31.0, 0, 26.3), Vector3(5.2, 0, 27.3), Vector3(20.2, 0, 27.4)]:
		Feinbau.flaschen(k, o, 7, 0.4)
		Feinbau.scherben(k, o + Vector3(0.3, 0.012, 0.3), 0.35, 14)
	for p: Array in [[-10.9, -13.6, 40.0], [18.6, -2.6, 200.0], [-8.2, 14.9, 110.0], [18.2, 5.6, 80.0], [-22.4, 11.8, 30.0], [31.8, 26.6, 170.0]]:
		Feinbau.pizzakarton(k, Vector3(p[0], 0.018, p[1]), p[2])
	for p: Array in [[19.0, -14.6, 0.34], [18.4, -14.9, 0.28], [19.2, 3.6, 0.32], [19.1, 4.3, 0.26], [-19.3, 15.2, 0.34], [-11.4, -14.2, 0.3], [-33.3, 15.2, 0.36], [33.2, 26.9, 0.36], [32.6, 27.4, 0.3], [-33.0, 27.3, 0.34], [18.9, 15.0, 0.3]]:
		Feinbau.muellsack(k, Vector3(p[0], 0.0, p[1]), p[2])
	for p: Array in [[19.1, -13.7, 0.4, 0.3], [-11.3, -12.9, 0.45, 0.35], [19.2, 13.0, 0.5, 0.32], [33.3, 26.0, 0.5, 0.4]]:
		Feinbau.karton(k, Vector3(p[0], 0, p[1]), Vector3(p[2], p[3], p[2] * 0.8), _r(k, 0, 90), true)


# --- Club ----------------------------------------------------------------------

static func _club(k: Kulisse) -> void:
	var putz := Clubhaus.PUTZ
	_an_wand(k, Vector3(0, 0, Clubhaus.WAND), 0.0, 0.0, func() -> void:
		# Putz blättert in Schollen: dunkler Bruch, darauf die Platte mit heller Kante
		for i in 150:
			var p := Vector2(_r(k, -11.4, 19.4), _r(k, 1.2, 7.6))
			if p.x > 2.6 and p.x < 9.0 and p.y < 7.6:
				continue
			var g := Vector2(_r(k, 0.16, 0.62), _r(k, 0.12, 0.44))
			var t := putz.lerp(Clubhaus.PUTZ_HELL, k.zufall.randf()).darkened(_r(k, 0.0, 0.16))
			k.klecks(p + Vector2(0.012, -0.018), g * 1.03, 0.009, putz.darkened(0.42), 9)
			k.klecks(p, g, 0.0105 + i * 0.00002, t, 9)
		for i in 26:
			Feinbau.riss(k, Vector2(_r(k, -11, 19), _r(k, 2.0, 7.6)), _r(k, -2.2, -0.9), _r(k, 0.6, 2.4), _r(k, 0.008, 0.02), 0.016)
		# Kabelkanal mit Abzweigdosen über die ganze Front, unterbrochen am Vordach
		for s: Array in [[-11.6, 3.0], [9.0, 19.6]]:
			for i in 3:
				var h := 4.36 + i * 0.05
				var punkte := []
				var x: float = s[0]
				while x < s[1]:
					punkte.append(Vector3(x, h + _r(k, -0.012, 0.012), 0.045))
					x += 1.15
				Feinbau.kabel(k, punkte, 0.013, [Color("#1c1a22"), Color("#3a3640"), Color("#5a2a2a")][i], 0.02)
			var d: float = s[0] + 1.7
			while d < s[1]:
				k.quader(Vector3(d, 4.28, 0.05), Vector3(0.2, 0.26, 0.1), Color("#6a6e76"), 0.012)
				Feinbau.schrauben(k, Feinbau.ecken(Vector2(d, 4.41), Vector2(0.2, 0.26), 0.03), 0.1, 0.009)
				d += 3.45
		# Lampen mit Korb, Lüftungen, Klingeln, Briefkästen, Kästen
		for x: float in [-10.9, -5.6, 1.4, 9.4, 15.6, 18.9]:
			Feinbau.wandlampe(k, Vector2(x, 3.35), Color("#ffb868"), x != 1.4 and x != 15.6, 1.25)
			for i in 4:
				k.schliere(Vector2(x + _r(k, -0.1, 0.1), 3.2), 0.03, _r(k, 0.3, 1.1), 0.013, Color("#3a2c40"))
		for p: Array in [[-7.4, 3.1, 0.6, 0.4], [-0.4, 3.0, 0.5, 0.5], [11.0, 3.85, 0.7, 0.35], [17.6, 3.5, 0.6, 0.45], [2.1, 4.9, 0.6, 0.35], [-9.9, 6.9, 0.8, 0.4], [12.2, 6.6, 0.8, 0.45]]:
			Feinbau.lueftung(k, Vector2(p[0], p[1]), Vector2(p[2], p[3]))
		Feinbau.klingelschild(k, Vector2(8.62, 1.5), 6, 2)
		Feinbau.briefkaesten(k, Vector2(-0.35, 1.12), 3, 2)
		Feinbau.schaltkasten(k, Vector2(16.9, 1.35), Vector2(0.6, 0.8))
		Feinbau.kamera(k, Vector2(3.0, 4.05), 35.0)
		Feinbau.kamera(k, Vector2(-11.2, 4.0), 50.0)
		# Schläuche der Klimageräte und Leitung für den Tank
		Feinbau.rohrleitung(k, [Vector3(-9.0, 3.8, 0.09), Vector3(-8.7, 3.8, 0.09), Vector3(-8.7, 7.6, 0.09)], 0.035, Color("#8a8580"))
		Feinbau.rohrleitung(k, [Vector3(12.5, 3.8, 0.09), Vector3(13.0, 3.8, 0.09), Vector3(13.0, 7.6, 0.09)], 0.035, Color("#8a8580"))
		Feinbau.rohrleitung(k, [Vector3(17.9, 0.95, 0.12), Vector3(17.9, 5.0, 0.12), Vector3(19.1, 5.0, 0.12), Vector3(19.1, 7.7, 0.12)], 0.05, Color("#7a4a34"))
		Feinbau.rohrleitung(k, [Vector3(-11.5, 1.0, 0.1), Vector3(-10.0, 1.0, 0.1), Vector3(-10.0, 1.35, 0.1), Vector3(-3.4, 1.35, 0.1), Vector3(-3.4, 0.9, 0.1)], 0.03, Color("#6a5a4a"))
		Feinbau.regenrinne(k, Vector3(-20, 7.62, 0.14), 40.0, Color("#6a4030"), 0.1)
		# Fensterbänke, Tropfkanten und Blumentöpfe an den alten Fenstern
		for x: float in [-11.2, -8.0, -4.9, 14.9, 18.2]:
			for i in 7:
				k.quader(Vector3(x - 0.72 + i * 0.24, 4.52, 0.27), Vector3(0.226, 0.045, 0.2), k.schwanke(Color("#7a727a"), 0.14), 0.01)
			for i in 3:
				k.quader(Vector3(x - 0.56 + i * 0.56, 6.34, 0.09), Vector3(0.54, 0.2, 0.16), k.schwanke(Color("#6a626c"), 0.14), 0.02)
			for s: float in [-1.0, 1.0]:
				k.quader(Vector3(x + s * 0.62, 4.3, 0.08), Vector3(0.12, 0.2, 0.18), Color("#4a4650"), 0.03)
				for j in 4:
					Feinbau.schraube(k, Vector2(x + s * 0.675, 4.85 + j * 0.36), 0.13, 0.013, Feinbau.ROST)
		for p: Array in [[-7.6, 4.565], [-4.5, 4.565], [14.6, 4.565]]:
			k.pflanze(Vector3(p[0], p[1], 0.27), 0.42)
		k.dose(Vector3(-5.2, 4.565, 0.28), Color("#33507a"))
		Feinbau.flasche(k, Vector3(-8.4, 4.565, 0.28), Color("#3f6a34"))
		Feinbau.flasche(k, Vector3(18.5, 4.565, 0.28), Color("#5a3820")))
	# Gehäuse um den Pfeil über der Tür
	k.quader(Vector3(6, 3.3, -15.585), Vector3(0.66, 0.6, 0.07), Color("#221a28"), 0.012)
	for s: float in [-1.0, 1.0]:
		k.quader(Vector3(6 + s * 0.35, 3.27, -15.57), Vector3(0.05, 0.66, 0.12), Feinbau.EISEN, 0.01)
		k.quader(Vector3(6, 3.6 + s * 0.32 - 0.02, -15.57), Vector3(0.74, 0.04, 0.12), Feinbau.EISEN, 0.01)
	# Sockel: Fugen, Abdeckleiste, Schrauben an den Stahlträgern
	_an_wand(k, Vector3(0, 0, Clubhaus.WAND), 0.0, 0.125, func() -> void:
		for s: Array in [[-11.6, 2.9], [8.7, 19.6]]:
			var x: float = s[0]
			while x < s[1]:
				k.quader(Vector3(x + 0.31, 0.97, -0.03), Vector3(0.6, 0.07, 0.19), k.schwanke(Color("#57505e"), 0.14), 0.014)
				if k.zufall.randf() < 0.4:
					Feinbau.grasbueschel(k, Vector3(x + _r(k, 0.0, 0.6), 1.03, 0.0), _r(k, 0.08, 0.2), Clubhaus.MOOS, 5)
				x += 0.62
			for i in 24:
				Feinbau.aufkleber(k, Vector2(_r(k, s[0] + 0.2, s[1] - 0.2), _r(k, 0.5, 0.9)), _r(k, 0.08, 0.15), 0.012 + i * 0.0001)
			for i in 10:
				Feinbau.riss(k, Vector2(_r(k, s[0], s[1]), 0.92), _r(k, -2.0, -1.1), 0.7, 0.012, 0.01))
	_an_wand(k, Vector3(0, 0, Clubhaus.WAND), 0.0, 0.262, func() -> void:
		for x: float in [4.8, 7.2]:
			for i in 7:
				for s: float in [-0.055, 0.055]:
					Feinbau.schraube(k, Vector2(x + s, 0.3 + i * 0.44), 0.0, 0.018, Color("#a5735a"))
			for i in 9:
				Feinbau.aufkleber(k, Vector2(x + _r(k, -0.05, 0.05), _r(k, 0.8, 2.3)), 0.09, 0.004 + i * 0.0006)
			for i in 6:
				k.klecks(Vector2(x + _r(k, -0.06, 0.06), _r(k, 0.1, 3.0)), Vector2(0.04, _r(k, 0.03, 0.12)), 0.0026, Color("#8a5438"), 7))
	# Bretter neben der Tür: Maserung, Nägel, Zettel, Flugblätter
	_an_wand(k, Vector3(0, 0, Clubhaus.WAND), 0.0, 0.133, func() -> void:
		for s: Array in [[3.05, 4.65], [7.35, 8.5]]:
			for i in 90:
				k.feld(Vector2(_r(k, s[0], s[1]), _r(k, 0.2, 2.6)), Vector2(0.007, _r(k, 0.15, 0.7)), 0.0012, Clubhaus.HOLZ_DUNKEL.darkened(0.2), _r(k, -1, 1))
			for i in 14:
				Feinbau.schraube(k, Vector2(_r(k, s[0] + 0.05, s[1] - 0.05), [0.5, 1.5, 2.7][i % 3] + _r(k, -0.03, 0.03)), 0.0, 0.011, Feinbau.ROST)
		for p: Array in [[3.4, 1.7], [3.95, 1.35], [4.35, 1.95], [7.6, 2.0]]:
			Feinbau.plakatrest(k, Vector2(p[0], p[1]), Vector2(0.42, 0.56), 0.004)
		for i in 12:
			Feinbau.aufkleber(k, Vector2(_r(k, 3.1, 4.6), _r(k, 0.7, 2.3)), 0.11, 0.024 + i * 0.0004))


## Schalungsbeton oben: Ankerlöcher, Fugenbrauen, Tropfnasen, Kabelbündel, Vogelabwehr
static func _bunker(k: Kulisse) -> void:
	_an_wand(k, Vector3(0, 0, Clubhaus.VORN + 0.135), 0.0, 0.0, func() -> void:
		for i in 33:
			for j in 6:
				var p := Vector2(-19.8 + i * 1.24, 8.7 + j * 0.64)
				k.klecks(p, Vector2(0.055, 0.055), 0.001, Color("#8a848c"), 8)
				k.klecks(p, Vector2(0.036, 0.036), 0.002, Color("#1c1820"), 8)
				if k.zufall.randf() < 0.35:
					k.schliere(p, 0.022, _r(k, 0.2, 0.6), 0.0015, Color("#4a3c44"))
		# Maserung der Schalbretter
		for i in 520:
			k.feld(Vector2(_r(k, -20.2, 20.2), _r(k, 8.4, 12.5)), Vector2(_r(k, 0.3, 1.5), _r(k, 0.008, 0.02)), 0.0006, k.schwanke(Color("#5a545e"), 0.35), _r(k, -0.8, 0.8))
		for i in 60:
			k.klecks(Vector2(_r(k, -20, 20), _r(k, 8.5, 12.4)), Vector2(_r(k, 0.04, 0.2), _r(k, 0.03, 0.12)), 0.0024, k.schwanke(Color("#827c86"), 0.2), 7)
		for i in 16:
			Feinbau.riss(k, Vector2(_r(k, -19, 19), _r(k, 9.5, 12.4)), _r(k, -2.4, -0.7), _r(k, 0.7, 2.0), 0.02, 0.004)
		Feinbau.kabel(k, range(28).map(func(i: int) -> Vector3: return Vector3(-20.0 + i * 1.48, 8.62 + sin(i * 1.7) * 0.05, 0.07)), 0.028, Color("#1c1a22"), 0.05)
		Feinbau.kabel(k, range(28).map(func(i: int) -> Vector3: return Vector3(-20.0 + i * 1.48, 8.52 + sin(i * 2.3) * 0.04, 0.07)), 0.02, Color("#3a343e"), 0.07)
		for x: float in [-11.0, -6.0, 1.0, 13.4]:
			Feinbau.strahler(k, Vector3(x, 8.52, 0.34), Vector3(0, -0.7, 0.5), Color("#ffb878"), 1.5)
			k.rohr(Vector3(x, 8.62, 0.02), Vector3(x, 8.56, 0.3), 0.025, Feinbau.EISEN, 6)
		for x: float in [-15.4, 6.2]:
			Feinbau.klimageraet(k, Vector2(x, 9.9), Color("#9a968e"), 1.2))
	# Stacheldraht und Taubenspieße auf der Dachkante
	for i in 130:
		var x := -20.0 + i * 0.31
		k.rohr(Vector3(x, Clubhaus.DACH + 0.3, Clubhaus.VORN + 0.1), Vector3(x + _r(k, -0.08, 0.08), Clubhaus.DACH + _r(k, 0.6, 0.72), Clubhaus.VORN + _r(k, 0.1, 0.24)), 0.007, Feinbau.STAHL, 3)
	# Tropfnasen unter dem Überstand und Abdeckungen der Konsolen
	for i in 14:
		var x := -19.3 + i * 2.97
		for s: float in [-0.12, 0.12]:
			Feinbau.an(k, Transform3D(Basis(Vector3.RIGHT, 0.45), Vector3(x, 7.95, -15.24)), func() -> void: Feinbau.schraube(k, Vector2(s, 0.0), 0.0, 0.03, Feinbau.ROST))


# --- Mauern ---------------------------------------------------------------------

static func _mauern(k: Kulisse) -> void:
	# Ostmauer zum Platz, x läuft mit z
	_an_wand(k, Vector3(19.85, 0, 0), -90, 0.045, func() -> void:
		Feinbau.regenrinne(k, Vector3(-15.8, 6.82, 0.12), 31.6)
		Feinbau.fallrohr(k, 15.3, 6.8)
		Feinbau.wandlampe(k, Vector2(-12.6, 3.1), Color("#ffc070"), true, 1.2)
		Feinbau.wandlampe(k, Vector2(3.35, 2.9), Color("#ffc070"), true, 1.2)
		Feinbau.wandlampe(k, Vector2(12.4, 3.4), Color("#ffc070"), true, 1.2)
		Feinbau.klingelschild(k, Vector2(12.6, 1.55), 5, 2)
		Feinbau.briefkaesten(k, Vector2(14.3, 1.05), 3, 2)
		Feinbau.lueftung(k, Vector2(-14.8, 0.95), Vector2(0.7, 0.4))
		Feinbau.lueftung(k, Vector2(11.9, 0.75), Vector2(0.6, 0.4))
		Feinbau.lueftung(k, Vector2(-8.4, 3.7), Vector2(0.8, 0.4))
		Feinbau.klimageraet(k, Vector2(6.9, 5.0))
		Feinbau.klimageraet(k, Vector2(-12.0, 4.2))
		Feinbau.schaltkasten(k, Vector2(-1.45, 1.4), Vector2(0.5, 0.7))
		Feinbau.kabel(k, [Vector3(3.0, 3.86, 0.03), Vector3(5.0, 3.9, 0.03), Vector3(7.2, 3.8, 0.03), Vector3(9.6, 3.9, 0.03), Vector3(12.0, 3.85, 0.03), Vector3(14.4, 3.9, 0.03)], 0.016)
		Feinbau.kabel(k, [Vector3(-13.6, 3.5, 0.03), Vector3(-11.0, 3.6, 0.03), Vector3(-8.0, 3.55, 0.03), Vector3(-4.8, 3.6, 0.03), Vector3(-1.4, 3.7, 0.03), Vector3(-1.4, 2.0, 0.03)], 0.016, Color("#3a3640"))
		Feinbau.rohrleitung(k, [Vector3(3.6, 0.35, 0.08), Vector3(3.6, 3.7, 0.08), Vector3(3.1, 3.95, 0.08), Vector3(-0.6, 3.95, 0.08), Vector3(-0.6, 6.7, 0.08)], 0.035, Color("#7a4a34")))
	# Westmauer zum Platz, x läuft gegen z
	_an_wand(k, Vector3(-19.85, 0, 0), 90, 0.045, func() -> void:
		Feinbau.regenrinne(k, Vector3(-15.8, 4.82, 0.12), 14.2)
		Feinbau.wandlampe(k, Vector2(-7.7, 3.6), Color("#a8ffc8"), true, 1.2)
		Feinbau.wandlampe(k, Vector2(-13.6, 3.4), Color("#ffc070"), true, 1.2)
		Feinbau.lueftung(k, Vector2(-6.2, 0.85), Vector2(0.6, 0.4))
		Feinbau.schaltkasten(k, Vector2(-15.0, 1.4), Vector2(0.45, 0.65))
		Feinbau.kabel(k, [Vector3(-15.0, 1.8, 0.03), Vector3(-15.0, 4.3, 0.03), Vector3(-12.0, 4.25, 0.03), Vector3(-9.0, 4.3, 0.03), Vector3(-6.0, 4.25, 0.03), Vector3(-3.0, 4.35, 0.03)], 0.016)
		Feinbau.fallrohr(k, -1.9, 4.8))
	# Hinterhof: drei Seiten, eng und voller Leitungen
	_an_wand(k, Vector3(-19.85, 0, 0), 90, 0.045, func() -> void:
		Feinbau.regenrinne(k, Vector3(4.2, 4.82, 0.12), 11.5)
		Feinbau.wandlampe(k, Vector2(7.0, 3.1), Color("#ffb060"), true, 1.2)
		Feinbau.schaltkasten(k, Vector2(11.4, 1.5), Vector2(0.55, 0.75))
		Feinbau.lueftung(k, Vector2(10.4, 3.6), Vector2(0.8, 0.45))
		Feinbau.rohrleitung(k, [Vector3(4.6, 0.3, 0.07), Vector3(4.6, 4.2, 0.07), Vector3(11.4, 4.2, 0.07), Vector3(11.4, 1.95, 0.07)], 0.03, Color("#7a4a34"))
		Feinbau.kabel(k, [Vector3(4.5, 3.4, 0.03), Vector3(6.6, 3.45, 0.03), Vector3(9.4, 3.4, 0.03), Vector3(12.6, 3.5, 0.03), Vector3(15.4, 3.4, 0.03)], 0.016))
	_an_wand(k, Vector3(-12.15, 0, 0), -90, 0.045, func() -> void:
		Feinbau.wandlampe(k, Vector2(-9.0, 2.5), Color("#ffb060"), true, 1.1)
		Feinbau.lueftung(k, Vector2(-13.6, 0.9), Vector2(0.6, 0.4))
		Feinbau.kabel(k, [Vector3(-15.4, 2.7, 0.03), Vector3(-13.0, 2.66, 0.03), Vector3(-10.4, 2.72, 0.03), Vector3(-7.4, 2.68, 0.03)], 0.014)
		Feinbau.rohrleitung(k, [Vector3(-7.0, 0.3, 0.07), Vector3(-7.0, 2.8, 0.07)], 0.04, Color("#6a5a4a")))
	_an_wand(k, Vector3(-16, 0, -4.15), 180, 0.045, func() -> void:
		Feinbau.regenrinne(k, Vector3(-3.8, 4.82, 0.12), 7.6)
		Feinbau.fallrohr(k, -3.3, 4.8)
		Feinbau.wandlampe(k, Vector2(0.2, 3.3), Color("#ffb060"), true, 1.2)
		Feinbau.klimageraet(k, Vector2(-1.6, 2.9))
		Feinbau.schaltkasten(k, Vector2(1.6, 1.5), Vector2(0.5, 0.7))
		Feinbau.fenster(k, Vector2(2.6, 3.4), Vector2(0.9, 1.1), "kaputt")
		Feinbau.kabel(k, [Vector3(1.6, 1.9, 0.03), Vector3(1.6, 4.4, 0.03), Vector3(-1.0, 4.35, 0.03), Vector3(-3.6, 4.4, 0.03)], 0.016))
	_an_wand(k, Vector3(-11.85, 0, 0), 90, 0.045, func() -> void:
		Feinbau.wandlampe(k, Vector2(7.0, 2.4), Color("#ffc070"), true, 1.1)
		Feinbau.lueftung(k, Vector2(14.6, 0.95), Vector2(0.6, 0.4))
		Feinbau.kabel(k, [Vector3(6.4, 2.72, 0.03), Vector3(9.0, 2.66, 0.03), Vector3(11.6, 2.72, 0.03), Vector3(15.4, 2.66, 0.03)], 0.014))
	_an_wand(k, Vector3(-16, 0, -3.85), 0, 0.045, func() -> void:
		Feinbau.regenrinne(k, Vector3(-3.8, 4.82, 0.12), 7.9)
		Feinbau.fallrohr(k, 3.8, 4.8)
		Feinbau.lueftung(k, Vector2(1.0, 3.3), Vector2(0.7, 0.4))
		Feinbau.kabel(k, [Vector3(-2.8, 4.45, 0.03), Vector3(-0.4, 4.4, 0.03), Vector3(2.0, 4.45, 0.03), Vector3(3.6, 4.4, 0.03)], 0.016))
	# Parkseite der Ostmauer
	_an_wand(k, Vector3(20.15, 0, 0), 90, 0.045, func() -> void:
		Feinbau.regenrinne(k, Vector3(-15.8, 6.82, 0.12), 31.6)
		for x: float in [-14.6, -4.0, 5.6, 14.4]:
			Feinbau.fallrohr(k, x, 6.8)
		Feinbau.klimageraet(k, Vector2(-9.4, 3.9))
		Feinbau.klimageraet(k, Vector2(11.2, 4.4))
		for x: float in [-10.4, -3.2, 2.4, 11.8]:
			Feinbau.wandlampe(k, Vector2(x, 3.0), Color("#ffc070"), true, 1.2)
		for x: float in [-13.4, -5.2, 3.4, 12.8]:
			Feinbau.lueftung(k, Vector2(x, 0.9), Vector2(0.6, 0.4))
		Feinbau.kabel(k, range(12).map(func(i: int) -> Vector3: return Vector3(-15.0 + i * 1.2, 3.8 + sin(i * 2.0) * 0.05, 0.03)), 0.016)
		Feinbau.kabel(k, range(12).map(func(i: int) -> Vector3: return Vector3(1.6 + i * 1.2, 3.8 + sin(i * 2.0) * 0.05, 0.03)), 0.016))
	_an_wand(k, Vector3(31, 0, -15.85), 0, 0.045, func() -> void:
		Feinbau.regenrinne(k, Vector3(-10.9, 6.82, 0.12), 14.0)
		for x: float in [-10.2, -2.0, 2.6]:
			Feinbau.fallrohr(k, x, 6.8)
		Feinbau.klimageraet(k, Vector2(-5.9, 3.7))
		for x: float in [-6.0, 1.4]:
			Feinbau.wandlampe(k, Vector2(x, 3.3), Color("#ffc070"), true, 1.2)
		Feinbau.kabel(k, range(9).map(func(i: int) -> Vector3: return Vector3(-10.0 + i * 1.5, 3.62 + sin(i * 2.0) * 0.05, 0.03)), 0.016))
	# Lieferhof: Außenseite der Westmauer und Nordwand
	_an_wand(k, Vector3(-20.15, 0, 0), -90, 0.045, func() -> void:
		Feinbau.regenrinne(k, Vector3(1.6, 4.82, 0.12), 14.0, Color("#6a6e76"))
		Feinbau.fallrohr(k, 7.6, 4.8, Color("#6a6e76"))
		Feinbau.wandlampe(k, Vector2(7.0, 3.3), Color("#d8ecff"), true, 1.3)
		Feinbau.wandlampe(k, Vector2(14.0, 3.3), Color("#d8ecff"), true, 1.3)
		Feinbau.schaltkasten(k, Vector2(6.2, 1.5), Vector2(0.7, 0.9))
		Feinbau.lueftung(k, Vector2(4.0, 3.6), Vector2(1.0, 0.5))
		Feinbau.klimageraet(k, Vector2(5.4, 3.6))
		Feinbau.kabel(k, [Vector3(6.2, 1.95, 0.03), Vector3(6.2, 4.4, 0.03), Vector3(9.0, 4.3, 0.03), Vector3(12.0, 4.4, 0.03), Vector3(15.4, 4.3, 0.03)], 0.018))
	_an_wand(k, Vector3(-32, 0, -3.85), 0, 0.045, func() -> void:
		Feinbau.regenrinne(k, Vector3(-1.9, 5.82, 0.12), 13.6, Color("#6a6e76"))
		Feinbau.wandlampe(k, Vector2(2.9, 3.6), Color("#d8ecff"), true, 1.3)
		Feinbau.schaltkasten(k, Vector2(2.4, 2.55), Vector2(0.5, 0.7))
		Feinbau.klimageraet(k, Vector2(6.6, 4.5))
		Feinbau.klimageraet(k, Vector2(9.6, 4.6))
		Feinbau.lueftung(k, Vector2(11.0, 4.4), Vector2(0.9, 0.5))
		Feinbau.kabel(k, [Vector3(2.4, 2.95, 0.03), Vector3(2.4, 5.4, 0.03), Vector3(5.0, 5.35, 0.03), Vector3(8.0, 5.4, 0.03), Vector3(11.6, 5.3, 0.03)], 0.018))
	# Südmauer am Parkplatz, beide Seiten
	for s: Array in [[Vector3(12.5, 0, 15.85), 180.0], [Vector3(12.5, 0, 16.15), 0.0]]:
		_an_wand(k, s[0], s[1], 0.045, func() -> void:
			for x: float in [-6.6, 6.6]:
				Feinbau.wandlampe(k, Vector2(x, 1.7), Color("#ffc070"), true, 1.0)
			Feinbau.kabel(k, range(11).map(func(i: int) -> Vector3: return Vector3(-7.0 + i * 1.4, 1.98 + sin(i * 2.0) * 0.03, 0.03)), 0.014)
			Feinbau.rohrleitung(k, [Vector3(-4.2, 0.2, 0.06), Vector3(-4.2, 1.9, 0.06)], 0.03, Color("#7a4a34"))
			Feinbau.lueftung(k, Vector2(4.7, 0.8), Vector2(0.5, 0.35)))
	# Risse in allen Mauern
	for w: Array in [[Vector3(19.85, 0, 0), -90.0, -15.0, -1.4, 6.4], [Vector3(19.85, 0, 0), -90.0, 3.2, 15.0, 6.4], [Vector3(-19.85, 0, 0), 90.0, -15.0, -13.2, 4.6], [Vector3(-19.85, 0, 0), 90.0, 4.6, 15.4, 4.6], [Vector3(20.15, 0, 0), 90.0, -15.0, -3.2, 6.4], [Vector3(20.15, 0, 0), 90.0, 1.4, 15.0, 6.4], [Vector3(-32, 0, -3.85), 0.0, 2.0, 11.6, 5.6], [Vector3(-20.15, 0, 0), -90.0, 2.0, 8.0, 4.6]]:
		_an_wand(k, w[0], w[1], 0.058, func() -> void:
			for i in int((w[3] - w[2]) * 1.1):
				Feinbau.riss(k, Vector2(_r(k, w[2], w[3]), _r(k, 1.6, w[4])), _r(k, -2.4, -0.7), _r(k, 0.6, 1.8), _r(k, 0.01, 0.022), 0.002)
			# Mörtelbrocken und Unkraut am Fuß
			for i in int((w[3] - w[2]) * 3.0):
				var x := _r(k, w[2], w[3])
				if i % 3 == 0:
					Feinbau.grasbueschel(k, Vector3(x, 0.0, _r(k, 0.06, 0.2)), _r(k, 0.12, 0.34), Color("#5a7238"), 8)
				else:
					Feinbau.kiesel(k, Vector3(x, 0.0, _r(k, 0.08, 0.5)), _r(k, 0.02, 0.07), [Color("#7a4638"), Color("#8a7868")][i % 2]))


## Papier an den Wänden
static func _zettel(k: Kulisse) -> void:
	for w: Array in [
			[Vector3(0, 0, Clubhaus.WAND), 0.0, 0.034, [[-11.0, 1.75], [-8.4, 1.5], [-6.6, 1.9], [-5.6, 1.7], [-4.6, 2.0], [-2.0, 2.75], [0.6, 2.0], [1.4, 1.6], [1.9, 3.1], [11.9, 2.4], [15.3, 1.8], [19.2, 1.7]]],
			[Vector3(19.85, 0, 0), -90.0, 0.058, [[-15.0, 2.0], [-12.9, 1.7], [-2.0, 1.95], [4.6, 2.5], [5.6, 1.5], [15.0, 2.6], [13.4, 2.0]]],
			[Vector3(-19.85, 0, 0), 90.0, 0.058, [[-7.9, 1.8], [-6.5, 1.7], [-5.4, 1.9], [-3.8, 1.6], [2.0, 1.6], [-13.4, 1.8], [-14.1, 1.5], [5.4, 1.6], [7.3, 1.75], [10.0, 1.8], [12.6, 1.7]]],
			[Vector3(-11.85, 0, 0), 90.0, 0.058, [[7.6, 1.5], [10.4, 1.6], [11.1, 1.4], [13.9, 1.6]]],
			[Vector3(-12.15, 0, 0), -90.0, 0.058, [[-8.0, 1.6], [-10.6, 1.5], [-11.4, 1.7], [-14.6, 1.6]]],
			[Vector3(-16, 0, -4.15), 180.0, 0.058, [[0.6, 1.8], [-0.4, 1.6], [-2.4, 1.7]]],
			[Vector3(-20.15, 0, 0), -90.0, 0.058, [[3.0, 1.7], [4.6, 1.6], [7.2, 1.8], [13.6, 1.7]]],
			[Vector3(12.5, 0, 16.15), 0.0, 0.058, [[-6.0, 1.2], [-3.0, 1.1], [-0.6, 1.2], [2.0, 1.15], [3.4, 1.2], [6.0, 1.1]]],
			[Vector3(20.15, 0, 0), 90.0, 0.058, [[-13.8, 1.7], [-9.0, 1.6], [-6.2, 1.8], [2.6, 1.7], [4.4, 1.6], [8.8, 1.8], [10.0, 1.6]]]]:
		_an_wand(k, w[0], w[1], w[2], func() -> void:
			for p: Array in w[3]:
				Feinbau.plakatrest(k, Vector2(p[0], p[1]), Vector2(_r(k, 0.5, 0.85), _r(k, 0.7, 1.1)))
				for i in 5:
					Feinbau.aufkleber(k, Vector2(p[0] + _r(k, -0.7, 0.7), p[1] + _r(k, -0.7, 0.6)), _r(k, 0.07, 0.15), 0.02 + i * 0.001)
				if k.zufall.randf() < 0.45:
					Feinbau.kritzel(k, Vector2(p[0] + _r(k, -0.3, 0.3), p[1] - 0.75), _r(k, 0.7, 1.4), Feinbau.eine(k, [Color("#46d8c8"), Color("#ff6ac0"), Color("#e8c24a"), Color("#8ab0ff"), Color("#f0e8dc")]), 0.028))


# --- Park -----------------------------------------------------------------------

static func _wiese(k: Kulisse) -> void:
	var frei: Array[Rect2] = [PAVILLON, Rect2(25.3, -14.4, 3.4, 2.0)]
	frei.append_array(WEGE)
	for p: Vector2 in _orte(k, Rect2(20.35, -15.6, 13.4, 31.2), 2900, frei):
		# In Horsten: Wo eine Welle hoch ist, steht das Gras dichter
		var dicht := 0.5 + 0.5 * sin(p.x * 1.7 + p.y * 0.6) * cos(p.y * 1.3 - p.x * 0.4)
		if k.zufall.randf() < 0.3 + 0.7 * dicht:
			Feinbau.grasbueschel(k, Vector3(p.x, 0.0, p.y), _r(k, 0.09, 0.2) + 0.14 * dicht, Color("#4f7a3e").lerp(Color("#7a8a3c"), k.zufall.randf() * 0.5), 5)
	# Klee, Löwenzahn, Pilze
	for p: Vector2 in _orte(k, Rect2(20.6, -15.2, 13.0, 30.4), 420, frei):
		var o := Vector3(p.x, 0.012, p.y)
		if k.zufall.randf() < 0.7:
			for i in 3:
				Feinbau.laubblatt(k, o + Vector3(cos(i * 2.1), 0.3, sin(i * 2.1)) * 0.04, 0.08, k.schwanke(Color("#4a8a44"), 0.2))
		else:
			k.rohr(o, o + Vector3(0, 0.16, 0), 0.006, Color("#5a8a40"), 3)
			for i in 8:
				var v := Vector3(cos(TAU * i / 8.0), 0.35, sin(TAU * i / 8.0)) * 0.035
				Feinbau.blatt(k, o + Vector3(0, 0.155, 0), o + Vector3(0, 0.16, 0) + v, o + Vector3(0, 0.16, 0) + v.rotated(Vector3.UP, 0.6), Vector3.UP, k.schwanke(Color("#f0c83a"), 0.15), true)
	for o: Vector3 in [Vector3(21.9, 0, 4.0), Vector3(30.6, 0, -12.2), Vector3(31.9, 0, 13.4), Vector3(23.0, 0, -5.8), Vector3(22.0, 0, 12.8)]:
		for i in 6:
			var p := o + Vector3(_r(k, -0.35, 0.35), 0, _r(k, -0.35, 0.35))
			var h := _r(k, 0.05, 0.12)
			k.drehteil(p, [[0.0, 0.014], [h, 0.011]], Color("#d8ccb0"), 6)
			k.drehteil(p + Vector3.UP * h, [[0.0, 0.045], [0.02, 0.04], [0.036, 0.016]], Color("#a8502e") if i % 2 else Color("#b88a50"), 8)
	Feinbau.streu(k, Rect2(20.5, -15.4, 13.2, 31.0), 800, ["laub"], 0.02, frei)


static func _park(k: Kulisse) -> void:
	# Wegkanten aus Feldsteinen, Kies in drei Größen
	for s: Array in [[Vector3(20.2, 0, -1.0), Vector3(24.8, 0, -1.0)], [Vector3(20.2, 0, 3.0), Vector3(24.8, 0, 3.0)], [Vector3(24.85, 0, 3.1), Vector3(24.85, 0, 15.9)], [Vector3(28.75, 0, 3.1), Vector3(28.75, 0, 15.9)], [Vector3(24.85, 0, -12.2), Vector3(24.85, 0, -1.2)], [Vector3(28.75, 0, -12.2), Vector3(28.75, 0, -6.8)], [Vector3(28.75, 0, -1.2), Vector3(28.75, 0, 2.9)]]:
		var n := roundi(s[0].distance_to(s[1]) / 0.21)
		for i in n:
			if k.zufall.randf() < 0.93:
				var o: Vector3 = s[0].lerp(s[1], (i + 0.5) / n) + Vector3(_r(k, -0.025, 0.025), -0.01, _r(k, -0.025, 0.025))
				k.drehteil(o, [[0.0, 0.105], [0.05, _r(k, 0.09, 0.11)], [_r(k, 0.08, 0.12), 0.05]], k.schwanke(Color("#7d7a80"), 0.22), 6, Basis(Vector3.UP, k.zufall.randf() * TAU))
	for w: Rect2 in WEGE:
		for p: Vector2 in _orte(k, w.grow(-0.12), int(w.get_area() * 26.0), [PAVILLON]):
			Feinbau.kiesel(k, Vector3(p.x, 0.007, p.y), _r(k, 0.012, 0.04), Color("#a89a76"))
	# Schindeln auf dem Pavillon, je Seite in Reihen, eine Bahn fehlt weiterhin
	k.belag = Kulisse.HOLZ
	var mitte := Vector3(28, 0, -4)
	var ab := PlatzEbenen.PAVILLON + 2.6
	var hoch := 1.4
	for i in 4:
		var b := Basis(Vector3.UP, i * PI / 2.0)
		var reihen := 15
		for r in reihen:
			var v := float(r) / reihen
			var halb := 2.98 * (1.0 - v)
			var n := maxi(1, roundi(halb * 2.0 / 0.27))
			for j in n:
				var u := -halb + halb * 2.0 * (j + 0.5) / n
				if i == 1 and u > 0.05 * halb and u < 0.36 * halb:
					continue
				if k.zufall.randf() < 0.025:
					continue
				var g := Vector3(halb * 2.0 / n - 0.012, 0.022, 0.36)
				var o := b * Vector3(u, 0, 2.98 * (1.0 - v) + 0.02) + Vector3.UP * (ab + hoch * v + 0.018)
				var neig := Basis(Vector3.RIGHT, atan2(hoch, 2.98) + _r(k, -0.03, 0.03))
				Feinbau.an(k, Transform3D(b * neig, mitte + o), func() -> void:
					k.quader(Vector3(0, 0, -0.17), g, k.schwanke(Color("#3f7a5e").lerp(Color("#5a6a4a"), k.zufall.randf() * 0.5), 0.18), 0.0, _r(k, -1.5, 1.5)))
		# Gratziegel
		for r in 13:
			var v := (r + 0.5) / 13.0
			var o := b * Vector3(2.98 * (1.0 - v), 0, 2.98 * (1.0 - v)) + Vector3.UP * (ab + hoch * v + 0.05)
			Feinbau.an(k, Transform3D(b * Basis(Vector3.UP, PI / 4.0) * Basis(Vector3.RIGHT, atan2(hoch, 2.98 * sqrt(2.0))), mitte + o), func() -> void:
				k.quader(Vector3.ZERO, Vector3(0.17, 0.05, 0.36), k.schwanke(Color("#2f5a48"), 0.15), 0.015))
	k.belag = -1
	# Balken, Streben, Beschläge, Nägel an Pfosten und Geländer
	var weiss := Color("#ded6c2")
	for x: float in [-2.35, 2.35]:
		for z: float in [-2.35, 2.35]:
			var o := mitte + Vector3(x, PlatzEbenen.PAVILLON, z)
			k.quader(o, Vector3(0.24, 0.14, 0.24), weiss.darkened(0.08), 0.02)
			k.quader(o + Vector3(0, 0.98, 0), Vector3(0.21, 0.05, 0.21), weiss.darkened(0.05), 0.01)
			k.quader(o + Vector3(0, 2.18, 0), Vector3(0.23, 0.05, 0.23), weiss.darkened(0.05), 0.01)
			for s: Vector3 in [Vector3(-signf(x), 0, 0), Vector3(0, 0, -signf(z))]:
				k.rohr(o + Vector3(0, 1.85, 0) + s * 0.06, o + Vector3(0, 2.42, 0) + s * 0.62, 0.032, weiss.darkened(0.06), 4)
				k.rohr(o + Vector3(0, 2.16, 0) + s * 0.28, o + Vector3(0, 2.42, 0) + s * 0.3, 0.022, weiss.darkened(0.1), 4)
			for w in 4:
				Feinbau.an(k, Transform3D(Basis(Vector3.UP, w * PI / 2.0), o), func() -> void:
					for y: float in [0.06, 1.0, 2.2]:
						for s: float in [-0.05, 0.05]:
							Feinbau.schraube(k, Vector2(s, y), 0.122 if y < 0.1 else 0.107, 0.009)
					for i in 5:
						k.feld(Vector2(_r(k, -0.06, 0.06), _r(k, 0.3, 2.0)), Vector2(_r(k, 0.01, 0.03), _r(k, 0.05, 0.22)), 0.0865, Color("#9a8a72")))
	# Stufen: Bretter, Nägel, abgetretene Kanten
	for s: float in [-1.0, 1.0]:
		for i in 3:
			var z := -4.0 + s * (3.9 - i * 0.46 - 0.23)
			var y := 0.2 * (i + 1) - 0.004
			for b in 3:
				var q := z - 0.16 + b * 0.16
				k.quader(Vector3(28, y, q), Vector3(2.26, 0.03, 0.15), k.schwanke(Color("#8a6040"), 0.16), 0.008)
				for x: float in [-1.04, -0.35, 0.35, 1.04]:
					k.drehteil(Vector3(28 + x, y + 0.03, q), [[0.0, 0.011], [0.004, 0.008]], Feinbau.EISEN, 6)
				for m in 4:
					k.matte(Vector3(28 + _r(k, -0.9, 0.9), y + 0.0312, q + _r(k, -0.05, 0.05)), Vector2(_r(k, 0.2, 0.6), 0.006), Color("#5a3a26"))
			Feinbau.an(k, Transform3D(Basis(Vector3.UP, 0.0 if s > 0.0 else PI), Vector3(28, 0, z + s * 0.24)), func() -> void:
				for x: float in [-1.04, 1.04]:
					Feinbau.schraube(k, Vector2(x, y - 0.1), 0.004, 0.014, Feinbau.ROST)
				k.feld(Vector2(0, y - 0.01), Vector2(2.2, 0.012), 0.003, Color("#3a2618")))
	# Lampe mit Kabel unter dem Dach
	k.rohr(mitte + Vector3(0, 4.5, 0), mitte + Vector3(0, 2.95, 0), 0.01, Feinbau.EISEN, 5)
	k.drehteil(mitte + Vector3(0, 2.8, 0), [[0.0, 0.2], [0.05, 0.17], [0.12, 0.05], [0.18, 0.03]], Color("#3f5a4a"), 10)
	k.stoff = "hell"
	k.drehteil(mitte + Vector3(0, 2.7, 0), [[0.0, 0.03], [0.04, 0.06], [0.1, 0.05]], Color("#ffd890"), 8)
	k.stoff = "matt"


# --- Lieferhof und Dach -----------------------------------------------------------

static func _lieferhof(k: Kulisse) -> void:
	var f := Rect2(-33.8, -1.1, 13.4, 16.8)
	_korn(k, f, 2600, 0.0086, Color("#5f5c5a"))
	_risse(k, f, 44, 0.0088, Vector2(0.8, 3.0))
	for p: Array in [[-25.0, 7.0, 2.0, 1.4, 5.0], [-29.6, 9.6, 1.4, 1.1, -10.0], [-23.4, 3.0, 1.6, 0.9, 0.0], [-28.0, 14.2, 2.2, 1.0, 4.0]]:
		Feinbau.flicken(k, Vector3(p[0], 0.0098, p[1]), Vector2(p[2], p[3]), p[4], Color("#302e30"))
	Feinbau.gully(k, Vector3(-27, 0.012, 4.6), 0.0, Vector2(0.8, 0.6))
	Feinbau.gully(k, Vector3(-22.4, 0.012, 9.4), 90.0, Vector2(0.8, 0.6))
	Feinbau.kanaldeckel(k, Vector3(-30.2, 0.012, 7.2))
	# Nägel und lose Bretter bei den Paletten
	for p: Array in [[-31.9, 12.4, 20.0], [-30.4, 12.9, 95.0], [-21.4, 7.0, 60.0], [-22.0, 13.0, 10.0]]:
		Feinbau.an(k, Feinbau.liegend(Vector3(p[0], 0.03, p[1]), p[2]), func() -> void: Feinbau.brett(k, 1.1, 0.13, Color("#8a6a48")))
	# Rolltor der Garage: Lamellen, Schloss, Schilderrahmen, Anfahrschutz
	_an_wand(k, Vector3(-23, 0, 2.0), 0.0, 0.03, func() -> void:
		for i in 28:
			k.quader(Vector3(0, 0.06 + i * 0.0925, 0.0), Vector3(3.18, 0.02, 0.012), Color("#54585f") if i % 2 else Color("#7c8088"))
		k.quader(Vector3(0, 0.02, 0.01), Vector3(3.2, 0.09, 0.05), Color("#3a3c44"), 0.01)
		k.quader(Vector3(0.0, 0.5, 0.01), Vector3(0.24, 0.12, 0.04), Feinbau.STAHL, 0.01)
		k.quader(Vector3(0.0, 0.42, 0.035), Vector3(0.09, 0.09, 0.035), Color("#c8a040"), 0.012)
		for s: float in [-1.7, 1.7]:
			for i in 7:
				Feinbau.schraube(k, Vector2(s, 0.25 + i * 0.38), 0.06, 0.016)
			k.quader(Vector3(s * 1.22, 0, 0.16), Vector3(0.14, 0.9, 0.14), Color("#c8a03a"), 0.02)
			for i in 3:
				k.quader(Vector3(s * 1.22, 0.12 + i * 0.27, 0.16), Vector3(0.145, 0.12, 0.145), Color("#1e1c22"), 0.02)
		for i in 9:
			k.klecks(Vector2(_r(k, -1.5, 1.5), _r(k, 0.2, 2.4)), Vector2(_r(k, 0.03, 0.12), _r(k, 0.02, 0.06)), 0.0145, Feinbau.ROST.darkened(0.2), 7))
	_an_wand(k, Vector3(-23, 0, 2.0), 0.0, 0.0, func() -> void:
		Feinbau.fallrohr(k, 2.8, 3.3, Color("#6a6e76"))
		Feinbau.wandlampe(k, Vector2(-2.3, 2.95), Color("#d8ecff"), true, 1.1)
		Feinbau.schaltkasten(k, Vector2(2.3, 1.75), Vector2(0.4, 0.55))
		Feinbau.plakatrest(k, Vector2(-2.35, 1.4), Vector2(0.6, 0.8))
		Feinbau.riss(k, Vector2(2.1, 3.1), -1.8, 1.2, 0.014))
	_an_wand(k, Vector3(-26.0, 0, -1), -90, 0.0, func() -> void:
		Feinbau.regenrinne(k, Vector3(-0.2, 3.2, 0.1), 3.1, Color("#6a6e76"))
		Feinbau.lueftung(k, Vector2(0.4, 2.7), Vector2(0.7, 0.4))
		Feinbau.klimageraet(k, Vector2(1.9, 2.2))
		Feinbau.riss(k, Vector2(1.2, 3.0), -1.4, 1.5, 0.014))
	# Rampe: Stahlkante mit Schrauben, Kettenhaken, Kratzer, Rohre an der Stirn
	_an_wand(k, Vector3(0, 0, -1.2), 0.0, 0.008, func() -> void:
		k.quader(Vector3(-29.9, PlatzEbenen.RAMPE - 0.02, 0.0), Vector3(7.7, 0.03, 0.03), Feinbau.STAHL)
		for i in 26:
			Feinbau.schraube(k, Vector2(-32.0 + i * 0.235, PlatzEbenen.RAMPE - 0.19), 0.0, 0.012)
		Feinbau.rohrleitung(k, [Vector3(-32.0, 0.3, 0.06), Vector3(-26.2, 0.3, 0.06)], 0.035, Color("#7a4a34"))
		for i in 12:
			Feinbau.riss(k, Vector2(_r(k, -32, -26.2), _r(k, 0.6, 1.0)), _r(k, -2.4, -0.7), 0.6, 0.01, 0.0)
		for i in 26:
			k.feld(Vector2(_r(k, -32, -26.2), _r(k, 0.4, 0.95)), Vector2(_r(k, 0.1, 0.5), 0.012), 0.001, Color("#3a3634"), _r(k, -12, 12)))
	Feinbau.roehrenlampe(k, Vector3(-31.6, 4.38, -3.7), 1.3)
	# Regal neben der Garage, gefüllt mit Leergut
	Feinbau.an(k, Feinbau.dreh_y(-90, Vector3(-20.24, 0, 2.55)), func() -> void:
		for x: float in [0.03, 1.27]:
			for z: float in [0.04, 0.32]:
				k.quader(Vector3(x, 0, z), Vector3(0.04, 1.9, 0.04), Color("#5a6070"))
		for b in 4:
			k.quader(Vector3(0.65, 0.1 + b * 0.48, 0.18), Vector3(1.3, 0.03, 0.34), Color("#7a8090"), 0.004)
			Feinbau.regalfuellung(k, Vector3(0.05, 0.13 + b * 0.48, 0.02), 1.2, 0.32, 0.42, ["flaschen", "flaschen", "dosen", "kram"]))
	Feinbau.streu(k, f, 120, ["laub", "zettel", "papier", "dose", "flasche", "scherben"], 0.012)


static func _dach(k: Kulisse) -> void:
	var d := PlatzEbenen.DACH
	for p: Vector2 in _orte(k, Rect2(-25.85, -3.85, 5.7, 5.7), 900):
		Feinbau.kiesel(k, Vector3(p.x, d + 0.004, p.y), _r(k, 0.012, 0.034), Color("#8a857c"))
	# Blechkante mit Schrauben, Lüfter, Antenne, Kabel, Wäscheleine
	for i in 24:
		for z: float in [1.95]:
			k.drehteil(Vector3(-25.8 + i * 0.25, d + 0.12, z), [[0.0, 0.014], [0.009, 0.011]], Feinbau.STAHL, 6)
	k.quader(Vector3(-22.4, d, -3.3), Vector3(0.6, 0.35, 0.6), Color("#7c8088"), 0.03)
	k.drehteil(Vector3(-22.4, d + 0.35, -3.3), [[0.0, 0.2], [0.18, 0.2], [0.2, 0.3], [0.34, 0.24], [0.4, 0.05]], Color("#9aa0a8"), 12)
	for i in 12:
		var v := Vector3(cos(TAU * i / 12.0), 0, sin(TAU * i / 12.0))
		k.quader(Vector3(-22.4, d + 0.36, -3.3) + v * 0.205, Vector3(0.02, 0.17, 0.05), Color("#5a5e66"), 0.0, rad_to_deg(-TAU * i / 12.0))
	Feinbau.rohrleitung(k, [Vector3(-22.1, d + 0.1, -3.3), Vector3(-20.6, d + 0.1, -3.3), Vector3(-20.6, d + 0.1, -2.2)], 0.04, Color("#8a8580"))
	Feinbau.kabel(k, [Vector3(-22.7, d + 0.02, -3.2), Vector3(-23.6, d + 0.02, -2.6), Vector3(-24.0, d + 0.02, -1.4), Vector3(-23.9, d + 0.02, -0.2)], 0.012, Color("#c85a2a"), 0.0)
	# Vor dem Zelt: Schlappen, Kissen, Kiste als Tisch mit Kerze
	k.quader(Vector3(-23.6, d, -0.5), Vector3(0.42, 0.3, 0.32), Color("#8a6238"), 0.01, 12.0)
	for i in 3:
		k.quader(Vector3(-23.6, d + 0.04 + i * 0.09, -0.5), Vector3(0.43, 0.02, 0.33), Color("#5a3e24"), 0.0, 12.0)
	Feinbau.flasche(k, Vector3(-23.68, d + 0.3, -0.45), Color("#3f6a34"))
	k.drehteil(Vector3(-23.5, d + 0.3, -0.55), [[0.0, 0.03], [0.07, 0.028]], Color("#d8d0b8"), 7)
	k.stoff = "hell"
	k.drehteil(Vector3(-23.5, d + 0.375, -0.55), [[0.0, 0.006], [0.015, 0.012], [0.04, 0.002]], Color("#ffc050"), 5)
	k.stoff = "matt"
	for s: float in [0.0, 0.14]:
		k.quader(Vector3(-24.0 + s, d + 0.01, 0.35), Vector3(0.09, 0.02, 0.25), Color("#3a7aa8"), 0.008, 10.0 + s * 60.0)
		k.rohr(Vector3(-24.04 + s, d + 0.03, 0.32), Vector3(-23.96 + s, d + 0.03, 0.3), 0.012, Color("#d8d0bc"), 5)
	Feinbau.flaschen(k, Vector3(-25.2, d, -2.2), 9, 0.4)
	# Nieten am Zelt und Flicken
	Feinbau.an(k, Transform3D(Basis.IDENTITY, Vector3(-24.9, d, -0.9)), func() -> void:
		for s: float in [-1.0, 1.0]:
			for z: float in [-0.95, 0.0, 0.95]:
				k.rohr(Vector3(s * 0.8, 0.05, z), Vector3(s * 1.02, 0.01, z), 0.006, Color("#d8d0bc"), 4)
				k.rohr(Vector3(s * 1.0, 0.1, z), Vector3(s * 1.04, 0.0, z), 0.01, Feinbau.STAHL, 4))
	for i in 5:
		Feinbau.grasbueschel(k, Vector3(_r(k, -25.7, -20.4), d, _r(k, -3.7, 1.7)), _r(k, 0.15, 0.3), Color("#6a7a3a"), 8)


## Kabel zwischen Dächern und Masten mit Isolatoren, Schuhe über der Straße
static func _leitungen(k: Kulisse) -> void:
	for l: Array in [[Vector3(-24, 4.7, 17.6), Vector3(-1.5, 4.7, 26.4), 1.0], [Vector3(-1.5, 4.7, 26.4), Vector3(20.6, 4.7, 17.6), 1.0], [Vector3(20.6, 4.7, 17.6), Vector3(29.5, 4.7, 26.4), 0.5], [Vector3(-29, 4.7, 26.4), Vector3(-24, 4.7, 17.6), 0.5]]:
		for i in 2:
			var a: Vector3 = l[0] + Vector3(0, i * 0.18, 0)
			var b: Vector3 = l[1] + Vector3(0, i * 0.18, 0)
			Feinbau.kabel(k, [a, b], 0.016, Color("#15131a"), l[2] * 0.22, false)
			for p: Vector3 in [a, b]:
				k.drehteil(p + Vector3(0, -0.05, 0), [[0.0, 0.03], [0.02, 0.05], [0.04, 0.03], [0.06, 0.05], [0.09, 0.02]], Color("#c8c4b8"), 8)
	# Turnschuhe
	var o := Vector3(9.6, 3.95, 22.0)
	for s: float in [-0.09, 0.1]:
		k.rohr(o + Vector3(0, 0.02, 0), o + Vector3(s, -0.5 - absf(s), 0), 0.005, Color("#d8d4c8"), 3)
		k.quader(o + Vector3(s, -0.74, 0), Vector3(0.09, 0.04, 0.27), Color("#e8e4d8"), 0.015, s * 200.0)
		k.quader(o + Vector3(s, -0.7, -0.04), Vector3(0.085, 0.11, 0.18), Color("#c23a3a"), 0.02, s * 200.0)
