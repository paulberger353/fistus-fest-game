class_name ClubFein
## Die kleinen Dinge im Club: Leisten, Schrauben, Kabel, Aufkleber, Gläser, Kronkorken, Klemmen am Gestänge, Beschläge an Boxen und Pult.
## Alles ohne Kollision und ohne Schatten. Zone 2 und Zone 4 teilen sich die Halle, die Bühnen stehen in BuehneFein.
## Gebaut wird vorab (quellen/club_netze.gd), im Spiel werden nur die Netze geladen und kachelweise hingestellt.

const LAGER := "club_fein"
## Ändert sich eine davon, muss neu gebacken werden
const QUELLEN := ["res://skripte/welt/kulisse.gd", "res://skripte/welt/feinbau.gd", "res://skripte/welt/netzlager.gd",
	"res://skripte/zonen/club_fein.gd", "res://skripte/zonen/buehne_fein.gd", "res://skripte/zonen/club_kulisse.gd"]
## Fertige Netze unter ihrem Namen in Kulisse, alle aus den Quellen oben
const NAMEN := ["club_", "clubfein_"]
const HOLZ := ClubKulisse.HOLZ
const DUNKELHOLZ := ClubKulisse.DUNKELHOLZ
const MESSING := ClubKulisse.MESSING
const STAHL := ClubKulisse.STAHL
const SCHWARZ := ClubKulisse.SCHWARZ
const TANZFLAECHE := Rect2(-6.2, -8.2, 12.4, 10.4)
const HINTER_DER_THEKE := Rect2(-14.9, -8.2, 4.4, 10.6)
const HOF := Rect2(15.5, -6.5, 13.0, 18.0)
const FEUER := Rect2(21.6, -1.0, 3.2, 3.2)


## Wo, Name, Sichtweite in Metern, Kachel in Metern, Bauplan. wo: halle, klub (nur Zone 2) oder fest (nur Zone 4)
static func stuecke() -> Array:
	return [
		["halle", "theke", 20.0, 5.5, _theke], ["halle", "waende", 24.0, 10.0, _waende], ["halle", "decke", 30.0, 13.0, _decke],
		["halle", "boden", 15.0, 8.0, _boden], ["halle", "krumen", 11.0, 7.5, _krumen], ["halle", "ecken", 16.0, 9.0, _ecken],
		["klub", "klos", 14.0, 10.0, _klos], ["klub", "hof", 20.0, 9.0, _hof], ["klub", "hofkrumen", 11.0, 7.5, _hofkrumen],
		["klub", "buehne", 24.0, 9.0, BuehneFein.klub], ["fest", "hauptbuehne", 26.0, 8.0, BuehneFein.haupt]]


## Muss vor allem anderen laufen, dann finden auch die alten Bauteile ihre fertigen Netze
static func lade() -> void:
	Netzlager.verteile(Netzlager.hole(LAGER, QUELLEN))


static func stelle_auf(wurzel: Node3D, wo: Array) -> void:
	var fertig: Dictionary = Netzlager.hole(LAGER, QUELLEN).get("kacheln", {})
	var oben := Node3D.new()
	oben.name = "Fein"
	wurzel.add_child(oben)
	for s: Array in stuecke():
		if not s[0] in wo:
			continue
		var k := Node3D.new()
		k.name = "Fein_" + s[1]
		oben.add_child(k)
		for t: Dictionary in fertig[s[1]] if fertig.has(s[1]) else baue(s):
			Kulisse.haenge_an(k, t, false, s[2])


static func baue(s: Array) -> Array:
	var k := Kulisse.new(hash(s[1]) % 1000)
	s[4].call(k)
	return Netzlager.kacheln(k.netze(), s[3])


## Verfeinerung für etwas, das umfallen oder fliegen kann: Sie hängt am Netz und geht mit
static func dazu(name_: String, weite := 18.0) -> Node3D:
	var n := Node3D.new()
	Kulisse.haenge_an(n, Kulisse.hole("clubfein_" + name_, hash(name_) % 1000, {"box": _box, "pong": _pong, "chilltisch": _chilltisch, "pult": BuehneFein.pult}[name_]), false, weite)
	return n


## Ständer für ein Schild: zwei Rohre mit Fußplatten, oben ein Querrohr dicht hinter der Tafel. breite und hoch messen das Schild
static func staender(wurzel: Node3D, ort: Vector3, breite: float, hoch: float, fuss: float) -> void:
	var k := Kulisse.new(4)
	k.belag = Kulisse.METALL
	for s: float in [-1.0, 1.0]:
		var x := s * (breite / 2.0 - 0.12)
		k.quader(Vector3(x, fuss, 0), Vector3(0.28, 0.018, 0.34), SCHWARZ, 0.006)
		k.rohr(Vector3(x, fuss, 0), Vector3(x, ort.y + hoch / 2.0 + 0.04, 0), 0.016, STAHL, 8)
		k.kugel(Vector3(x, ort.y + hoch / 2.0 + 0.045, 0), 0.02, STAHL, 7)
		k.rohr(Vector3(x, fuss + 0.3, 0), Vector3(x, fuss + 0.02, 0.15), 0.008, STAHL, 6)
		for y: float in [-0.3, 0.3]:
			k.quader(Vector3(x, ort.y + y * hoch - 0.02, 0.004), Vector3(0.05, 0.04, 0.04), SCHWARZ, 0.006)
	for y: float in [-0.3, 0.3]:
		k.rohr(Vector3(-breite / 2.0 + 0.12, ort.y + y * hoch, 0), Vector3(breite / 2.0 - 0.12, ort.y + y * hoch, 0), 0.01, STAHL, 6)
	var n := Node3D.new()
	n.position = Vector3(ort.x, 0, ort.z)
	wurzel.add_child(n)
	Kulisse.haenge_an(n, k.netze())


## Schild mit Tafel auf einem Ständer
static func standschild(bau: Bau, text: String, ort: Vector3, gross: float, ton: Color, grund: Color, fuss: float) -> void:
	var l := bau.schild(text, ort, 0, gross, ton, true)
	var mass := Bau.textmass(l)
	l.add_child(Schriftzug.tafel(mass, grund, "blech", hash(text)))
	staender(bau.zone, ort + Vector3(0, 0, -0.043), mass.x + 0.18, mass.y + 0.12, fuss)


# --- Hilfen --------------------------------------------------------------------

static func _r(k: Kulisse, a: float, b: float) -> float:
	return k.zufall.randf_range(a, b)


static func _hell(k: Kulisse, macht: Callable) -> void:
	k.stoff = "hell"
	macht.call()
	k.stoff = "matt"


## Kratzer in Holz oder Lack, in der Ebene z = 0
static func _kratzer(k: Kulisse, ort: Vector2, lang: float, z: float, ton: Color) -> void:
	k.feld(ort, Vector2(lang, _r(k, 0.003, 0.008)), z, ton, _r(k, -50, 50))


## Glas mit Bier und Schaum
static func bierglas(k: Kulisse, o: Vector3, voll := 0.7) -> void:
	k.aus(Kulisse.GLAS, func() -> void:
		k.drehteil(o, [[0.0, 0.03], [0.012, 0.032], [0.02, 0.029], [0.13, 0.037], [0.134, 0.037]], Color("#b8c4cc"), 10)
		k.drehteil(o + Vector3.UP * 0.015, [[0.0, 0.0305], [0.115 * voll, 0.0375]], Color("#d8962c"), 10))
	if voll > 0.4:
		k.drehteil(o + Vector3.UP * (0.015 + 0.115 * voll), [[0.0, 0.038], [0.018, 0.0385], [0.026, 0.03]], Color("#f0e6d0"), 10)


static func _bierdeckel(k: Kulisse, o: Vector3) -> void:
	var t: Color = Feinbau.eine(k, [Color("#d8cfb4"), Color("#c8b48a"), Color("#d8a0a0"), Color("#a8c0c8")])
	k.drehteil(o, [[0.0, 0.047], [0.003, 0.047]], t, 14)
	k.drehteil(o + Vector3.UP * 0.003, [[0.0, 0.034], [0.0006, 0.034]], Feinbau.eine(k, Feinbau.BUNT), 12)


static func _strohhalme(k: Kulisse, o: Vector3) -> void:
	k.drehteil(o, [[0.0, 0.04], [0.1, 0.046], [0.105, 0.046]], STAHL.lightened(0.2), 10)
	for i in 14:
		var w := k.zufall.randf() * TAU
		var d := Vector3(cos(w), 0, sin(w))
		k.rohr(o + d * 0.02 + Vector3.UP * 0.03, o + d * _r(k, 0.03, 0.06) + Vector3.UP * _r(k, 0.17, 0.21), 0.0035, Feinbau.eine(k, Feinbau.BUNT), 5)


static func _trinkgeld(k: Kulisse, o: Vector3) -> void:
	k.aus(Kulisse.GLAS, func() -> void: k.drehteil(o, [[0.0, 0.05], [0.01, 0.055], [0.12, 0.055], [0.14, 0.045], [0.16, 0.05]], Color("#a8b8c0"), 12))
	for i in 16:
		var w := k.zufall.randf() * TAU
		var r := _r(k, 0.06, 0.13)
		k.drehteil(o + Vector3(cos(w) * r, 0.001, sin(w) * r), [[0.0, 0.011], [0.0025, 0.011]], Feinbau.eine(k, [MESSING, Color("#a8a8a0"), Color("#a86a3a")]), 9)


static func _teller(k: Kulisse, o: Vector3, was: Color) -> void:
	k.drehteil(o, [[0.0, 0.035], [0.008, 0.06], [0.03, 0.085], [0.034, 0.083], [0.012, 0.05]], Color("#c8c0b0"), 12)
	for i in 14:
		var w := k.zufall.randf() * TAU
		var r := sqrt(k.zufall.randf()) * 0.055
		k.kugel(o + Vector3(cos(w) * r, 0.022 + _r(k, 0, 0.012), sin(w) * r), 0.009, k.schwanke(was, 0.2), 5)


static func _spender(k: Kulisse, o: Vector3) -> void:
	k.quader(o, Vector3(0.12, 0.11, 0.16), Color("#3a3f4a"), 0.008)
	k.quader(o + Vector3(0, 0.03, 0), Vector3(0.122, 0.05, 0.12), Color("#e8e2d4"), 0.002)
	for i in 5:
		k.kasten(o + Vector3(0.065 + i * 0.002, 0.05, _r(k, -0.02, 0.02)), Vector3(0.002, 0.07, 0.1), Color("#f0eade"), Basis(Vector3.BACK, _r(k, -0.3, 0.0)))


## Steckdose mit Rahmen, zwei Löchern und einer Schraube
static func _dose(k: Kulisse, ort: Vector2, z: float) -> void:
	k.quader(Vector3(ort.x, ort.y - 0.045, z), Vector3(0.09, 0.09, 0.014), Color("#c8c4b8"), 0.005)
	k.vieleck(Feinbau._umriss(k, Vector2(0.03, 0.03), 10, 0.0), z + 0.0075, Color("#a8a498"))
	k.lage = k.lage.translated_local(Vector3(ort.x, ort.y, z + 0.008))
	for x: float in [-0.012, 0.012]:
		k.klecks(Vector2(x, 0), Vector2(0.004, 0.004), 0.001, SCHWARZ, 6)
	k.lage = k.lage.translated_local(-Vector3(ort.x, ort.y, z + 0.008))


## Nägel an beiden Enden jedes Bretts
static func naegel(k: Kulisse, f: Rect2, y: float, breit: float, lang: float, frei: Array[Rect2], ton := Color("#2c2220")) -> void:
	var z := f.position.y + breit / 2.0
	while z < f.end.y:
		var x := f.position.x + _r(k, 0.0, lang)
		while x < f.end.x:
			if not frei.any(func(r: Rect2) -> bool: return r.has_point(Vector2(x, z))):
				for dx: float in [-0.05, 0.05]:
					for dz: float in [-0.3, 0.3]:
						k.drehteil(Vector3(x + dx, y, z + dz * breit), [[0.0, 0.009], [0.0025, 0.006]], ton, 5)
			x += lang
		z += breit


# --- Theke -----------------------------------------------------------------------

static func _theke(k: Kulisse) -> void:
	# Vorderseite: Perlstab, Schrauben, Kratzer, Kaugummis unter der Kante, was man an Aufklebern so loswird
	k.stelle(Vector3(-10.65, 0, -3), 90)
	for i in 200:
		k.kugel(Vector3(-4.97 + i * 0.05, 1.0, 0.052), 0.014, MESSING.darkened(0.15), 5)
	for i in 10:
		var x := -4.5 + i
		# Gehrung und Zierleiste um jede Kassette
		BackstageWindfang.leistenrahmen(k, Vector2(x - 0.4, 0.23), Vector2(x + 0.4, 0.93), [[0.0, 0.045], [0.006, 0.062], [0.022, 0.066], [0.04, 0.05]], HOLZ.lightened(0.16))
		BackstageWindfang.leistenrahmen(k, Vector2(x - 0.25, 0.36), Vector2(x + 0.25, 0.78), [[0.0, 0.07], [0.006, 0.09], [0.02, 0.092], [0.03, 0.08]], MESSING.darkened(0.2))
		var platte := k.lage
		k.lage = platte.translated_local(Vector3(0, 0, 0.08))
		BackstageWindfang.polster(k, Vector2(x - 0.215, 0.395), Vector2(x + 0.215, 0.745), 4, 4, Color("#8a3340"), 0.022)
		k.lage = platte
		for j in 5:
			_kratzer(k, Vector2(x + _r(k, -0.38, 0.38), _r(k, 0.24, 0.35)), _r(k, 0.03, 0.12), 0.0715, HOLZ.lightened(0.35))
		if k.zufall.randf() < 0.6:
			Feinbau.aufkleber(k, Vector2(x + _r(k, -0.3, 0.3), _r(k, 0.25, 0.9)), _r(k, 0.06, 0.1), 0.094)
	for i in 11:
		var x := -5.0 + i
		k.drehteil(Vector3(x, 0.185, 0.26), [[0.0, 0.034], [0.03, 0.034]], MESSING.lightened(0.1), 10)
		Feinbau.schrauben(k, [Vector2(x, 0.14), Vector2(x, 0.26), Vector2(x, 0.62), Vector2(x, 0.94)], 0.096, 0.01, MESSING.darkened(0.2))
		for y: float in [0.36, 0.52, 0.72]:
			k.quader(Vector3(x, y, 0.098), Vector3(0.05, 0.012, 0.008), DUNKELHOLZ.lightened(0.18), 0.003)
	for i in 34:
		k.kugel(Vector3(_r(k, -4.9, 4.9), 1.09, _r(k, 0.02, 0.08)), 0.009, Feinbau.eine(k, [Color("#d88aa0"), Color("#a8c8a0"), Color("#d8d0c0")]), 5)
	# Oben drauf: Deckel, Barmatten, Halme, Nüsse, Zitronen, Trinkgeld, Karten
	k.stelle(Vector3(-11, 1.156, -3))
	for i in 30:
		var z := _r(k, -4.9, 4.9)
		_bierdeckel(k, Vector3(_r(k, 0.18, 0.4), 0.0005, z))
	for z: float in [-3.1, 0.2, 3.05]:
		k.quader(Vector3(0.36, 0, z), Vector3(0.14, 0.008, 0.62), SCHWARZ, 0.003)
		for i in 3:
			for j in 14:
				k.walze(Vector3(0.31 + i * 0.05, 0.008, z - 0.28 + j * 0.043), 0.012, 0.005, SCHWARZ.lightened(0.08), 6)
	for z: float in [-4.95, -0.15, 2.05, 4.75]:
		_strohhalme(k, Vector3(-0.36, 0, z))
		_spender(k, Vector3(-0.36, 0, z + 0.17))
	_teller(k, Vector3(0.14, 0, -0.2), Color("#c8904a"))
	_teller(k, Vector3(0.1, 0, 4.25), Color("#8a5a30"))
	_trinkgeld(k, Vector3(-0.1, 0, 0.98))
	_trinkgeld(k, Vector3(0.0, 0, -3.4))
	for z: float in [-3.75, 0.35, 2.9, 4.9]:
		bierglas(k, Vector3(_r(k, -0.1, 0.35), 0, z), _r(k, 0.1, 0.95))
	for z: float in [-2.95, 0.05, 3.9]:
		# Karte als Zelt gefaltet
		for s: float in [-1.0, 1.0]:
			k.kasten(Vector3(-0.12 + s * 0.028, 0.075, z), Vector3(0.003, 0.155, 0.11), Color("#2a2028"), Basis(Vector3.BACK, s * 0.36))
			for j in 5:
				k.kasten(Vector3(-0.12 + s * (0.0315 + (2 - j) * 0.0072), 0.075 + (j - 2) * 0.022, z), Vector3(0.0012, 0.006, 0.08 - (j % 2) * 0.02), Color("#e0c890"), Basis(Vector3.BACK, s * 0.36))
	for i in 9:
		# Zitronenscheiben auf dem Brett
		k.drehteil(Vector3(-0.3 + (i % 3) * 0.05, 0.016 + 0.004 * (i % 2), 3.3 + (i / 3) * 0.05), [[0.0, 0.026], [0.005, 0.026]], Color("#e0c83a"), 10)
	k.quader(Vector3(-0.25, 0, 3.35), Vector3(0.2, 0.014, 0.26), HOLZ.lightened(0.25), 0.004)
	# Kratzer und Ränder von Gläsern im Lack
	k.lage = Transform3D(Basis(Vector3.RIGHT, -PI / 2.0), Vector3(-11, 1.1565, -3))
	for i in 90:
		_kratzer(k, Vector2(_r(k, -0.45, 0.45), _r(k, -4.9, 4.9)), _r(k, 0.03, 0.2), 0.0004, Color("#b8834f") if i % 2 else Color("#6a3e22"))
	for i in 46:
		var m := Vector2(_r(k, -0.38, 0.4), _r(k, -4.9, 4.9))
		var p := []
		for j in 13:
			p.append(m + Vector2.from_angle(TAU * j / 14.0) * 0.034)
		for j in 12:
			k.feld((p[j] + p[j + 1]) / 2.0, Vector2(0.017, 0.004), 0.0007, Color("#704626"), rad_to_deg((p[j + 1] - p[j]).angle()))
	# Unter dem Tresen auf der Seite des Personals: Böden voller Gläser und Flaschen
	k.stelle(Vector3(-11.36, 0, -3), -90)
	for y: float in [0.12, 0.6]:
		k.quader(Vector3(0, y - 0.03, 0.13), Vector3(9.9, 0.03, 0.26), DUNKELHOLZ.lightened(0.08), 0.004)
		for i in 9:
			Feinbau.regalfuellung(k, Vector3(-4.9 + i * 1.1, y, 0.0), 1.02, 0.24, 0.4, ["glaeser", "flaschen", "glaeser", "kram", "dosen"])
	for i in 10:
		k.quader(Vector3(-4.95 + i * 1.1, 0, 0.13), Vector3(0.03, 1.0, 0.27), DUNKELHOLZ, 0.004)
	# Rückwand: Beschläge, Schlüssel, Preisschildchen an den Böden, Postkarten am Spiegel, Lichterkette mit Fassungen
	k.stelle(Vector3(-14.5, 0, -3), 90)
	for i in 9:
		BackstageWindfang.leistenrahmen(k, Vector2(-4.36 + i, 0.18), Vector2(-3.64 + i, 0.82), [[0.0, 0.145], [0.006, 0.16], [0.02, 0.162], [0.032, 0.148]], HOLZ.darkened(0.02))
		for y: float in [0.24, 0.76]:
			k.quader(Vector3(-4.41 + i, y - 0.03, 0.148), Vector3(0.03, 0.06, 0.008), MESSING.darkened(0.2), 0.002)
	for reihe in 2:
		for i in 42:
			if k.zufall.randf() < 0.75:
				k.feld(Vector2(-4.3 + i * 0.21, [1.583, 2.123][reihe]), Vector2(0.055, 0.026), 0.253, Feinbau.eine(k, [Color("#efe6d2"), Color("#e8d070"), Color("#e8a8a0")]), _r(k, -4, 4))
	for i in 17:
		var o := Vector2(_r(k, -4.2, 4.2), _r(k, 1.75, 2.65))
		k.feld(o, Vector2(0.12, 0.085), 0.02, Color("#e8e0cc"), _r(k, -12, 12))
		k.feld(o, Vector2(0.105, 0.07), 0.0212, Feinbau.eine(k, Feinbau.BUNT).darkened(0.1), 0)
	for i in 46:
		var x := -4.55 + i * 0.2
		k.walze(Vector3(x, 2.80 - 0.03 * sin(i * 0.9), 0.33), 0.009, 0.022, SCHWARZ, 6)
		_hell(k, func() -> void: k.kugel(Vector3(x, 2.785 - 0.03 * sin(i * 0.9), 0.33), 0.013, ClubKulisse.WARM[i % 3], 6))
	# Oben auf dem Regal steht, was seit Jahren keiner trinkt
	Feinbau.regalfuellung(k, Vector3(-4.6, 3.02, 0.02), 9.2, 0.26, 0.34, ["flaschen", "kram", "kartons", "dosen"])
	# Boden hinter der Theke: Gummimatte mit Löchern, Eimer
	k.stelle(Vector3(-12.6, 0, -3))
	for i in 5:
		k.quader(Vector3(0, 0.006, -3.6 + i * 1.8), Vector3(0.9, 0.012, 1.7), Color("#1c1a20"), 0.004)
		for a in 7:
			for b in 13:
				k.walze(Vector3(-0.39 + a * 0.13, 0.0125, -4.38 + i * 1.8 + b * 0.13), 0.03, 0.001, Color("#3a2c28"), 6)
	k.drehteil(Vector3(-0.7, 0.0, 4.3), [[0.0, 0.11], [0.26, 0.14], [0.27, 0.15], [0.262, 0.13]], Color("#3a6a8a"), 12)


# --- Wände -----------------------------------------------------------------------

static func _waende(k: Kulisse) -> void:
	for w: Array in [
		[ClubKulisse.links, [Vector2(-11.8, -5.5), Vector2(-3.7, -1.75), Vector2(9.95, 11.8)]], [ClubKulisse.rechts, [Vector2(-11.8, -1.1), Vector2(1.1, 11.8)]],
		[ClubKulisse.hinten, [Vector2(-14.8, -4.9), Vector2(-3.1, 1.8), Vector2(8.2, 10.9), Vector2(13.1, 14.8)]], [ClubKulisse.vorn, [Vector2(-14.8, -8.15), Vector2(8.15, 10.0), Vector2(12.0, 14.8)]]]:
		for f: Vector2 in w[1]:
			w[0].call(k)
			_wandstueck(k, f.x, f.y)


static func _wandstueck(k: Kulisse, a: float, e: float) -> void:
	var war := k.lage
	k.lage = war.translated_local(Vector3(0, 0, 0.066))
	Feinbau.sockelleiste(k, a, e, 0.15, 0.022, DUNKELHOLZ.lightened(0.04), 1.4)
	k.lage = war
	# Zwei Schrauben je Brett, der Handlauf hat Dübel und eine Rille
	var x := a
	while x < e - 0.1:
		var b := minf(0.32, e - x)
		Feinbau.schrauben(k, [Vector2(x + b / 2.0, 0.24), Vector2(x + b / 2.0, 1.08)], 0.041, 0.009, MESSING.darkened(0.45))
		if k.zufall.randf() < 0.55:
			_kratzer(k, Vector2(x + _r(k, 0.05, b - 0.05), _r(k, 0.3, 1.0)), _r(k, 0.04, 0.16), 0.0445, HOLZ.lightened(0.3))
		if k.zufall.randf() < 0.2:
			k.klecks(Vector2(x + b / 2.0, _r(k, 0.35, 0.95)), Vector2(0.018, 0.026), 0.0442, HOLZ.darkened(0.5), 7)
		x += b
	k.quader(Vector3((a + e) / 2.0, 1.218, 0.05), Vector3(e - a, 0.018, 0.075), HOLZ.lightened(0.22), 0.006)
	k.quader(Vector3((a + e) / 2.0, 1.12, 0.098), Vector3(e - a, 0.012, 0.012), DUNKELHOLZ, 0.004)
	# Leerrohr auf Kopfhöhe der Riesen, davon gehen Kabel zu Dosen und Lampen ab
	Feinbau.rohrleitung(k, [Vector3(a + 0.1, 3.12, 0.085), Vector3(e - 0.1, 3.12, 0.085)], 0.018, STAHL.darkened(0.25), 0.9)
	var n := maxi(1, roundi((e - a) / 3.2))
	for i in n:
		var m := lerpf(a, e, (i + 0.5) / n) + _r(k, -0.3, 0.3)
		Feinbau.kabel(k, [Vector3(m, 3.1, 0.08), Vector3(m, 1.95, 0.075), Vector3(m, 1.35, 0.08)], 0.007, Color("#1a171e"), 0.0)
		_dose(k, Vector2(m, 1.38), 0.075)
		if i % 2 == 0:
			Feinbau.an(k, Transform3D(Basis.IDENTITY, Vector3(m, 2.86, 0.06)), func() -> void: Feinbau.wandlampe(k, Vector2.ZERO, Feinbau.eine(k, ClubKulisse.WARM), true, 0.8))
		# Was sich an Ziegeln festklebt: Plakatreste, Aufkleber, Filzstift, Risse, Kreide
		for j in 5:
			Feinbau.aufkleber(k, Vector2(m + _r(k, -1.5, 1.5), _r(k, 1.35, 1.9)), _r(k, 0.06, 0.13), 0.048)
		for j in 2:
			Feinbau.aufkleber(k, Vector2(m + _r(k, -1.5, 1.5), _r(k, 0.45, 1.0)), _r(k, 0.05, 0.1), 0.0455)
		Feinbau.plakatrest(k, Vector2(m + _r(k, 0.5, 1.1), _r(k, 1.75, 2.5)), Vector2(_r(k, 0.35, 0.6), _r(k, 0.4, 0.7)), 0.044)
		Feinbau.riss(k, Vector2(m + _r(k, -1.2, 1.2), _r(k, 2.4, 3.0)), _r(k, -1.8, -1.2), _r(k, 0.4, 0.9), 0.014, 0.046)
		if k.zufall.randf() < 0.5:
			Feinbau.kritzel(k, Vector2(m - 0.8, _r(k, 1.5, 1.8)), 0.4, Feinbau.eine(k, [Color("#d8d0c0"), Color("#3a6aa0"), Color("#b0302f")]), 0.047)
		# Strichliste
		for g in 2:
			var o := Vector2(m + 0.35 + g * 0.16, 1.5)
			for s in 4:
				k.feld(o + Vector2(s * 0.022, _r(k, -0.004, 0.004)), Vector2(0.006, 0.085), 0.0475, Color("#d8d4c8"), _r(k, -7, 7))
			k.feld(o + Vector2(0.033, 0), Vector2(0.006, 0.11), 0.048, Color("#d8d4c8"), 58)
	# Unter dem Rohr oben noch ein Bündel zu den Scheinwerfern
	for i in 3:
		Feinbau.kabel(k, [Vector3(a + 0.1, 3.24 + i * 0.026, 0.09), Vector3((a + e) / 2.0, 3.24 + i * 0.026, 0.09), Vector3(e - 0.1, 3.24 + i * 0.026, 0.09)], 0.009, [Color("#1a171e"), Color("#7a2f2a"), Color("#2a4060")][i], 0.02, i == 0)


# --- Decke -----------------------------------------------------------------------

## Klemme an einem Traversenrohr: Schelle, Flügelschraube, Haken
static func klemme(k: Kulisse, o: Vector3) -> void:
	k.quader(o + Vector3(0, -0.03, 0), Vector3(0.05, 0.06, 0.07), SCHWARZ.lightened(0.1), 0.01)
	k.rohr(o + Vector3(0.02, 0, 0), o + Vector3(0.075, 0, 0), 0.007, STAHL, 6)
	k.quader(o + Vector3(0.08, -0.018, 0), Vector3(0.008, 0.036, 0.014), STAHL.lightened(0.1), 0.003)
	k.drehteil(o + Vector3(0, -0.055, 0), [[0.0, 0.013], [0.025, 0.013]], STAHL, 6)


## Traverse aufrüsten: Verbinder mit Bolzen, Klemmen, Kabel mit Bindern, ein Fangseil
static func gestaenge(k: Kulisse, a: Vector3, b: Vector3, mass: float) -> void:
	var d := (b - a).normalized()
	var quer := d.cross(Vector3.UP if absf(d.y) < 0.9 else Vector3.RIGHT).normalized()
	var hoch := d.cross(quer)
	var n := maxi(1, roundi(a.distance_to(b) / 2.4))
	for i in range(1, n):
		var m := a.lerp(b, float(i) / n)
		for u: float in [-0.5, 0.5]:
			for v: float in [-0.5, 0.5]:
				var o := m + quer * mass * u + hoch * mass * v
				k.rohr(o - d * 0.05, o + d * 0.05, 0.031, STAHL.lightened(0.12), 8)
				k.rohr(o - quer * 0.045, o + quer * 0.045, 0.008, SCHWARZ, 6)
	n = maxi(2, roundi(a.distance_to(b) / 1.3))
	for i in n:
		klemme(k, a.lerp(b, (i + 0.5) / n) + quer * mass * (0.5 if i % 2 else -0.5) + Vector3.DOWN * mass * 0.5)
	for i in 3:
		var ab := quer * (i - 1) * 0.03 + Vector3.UP * (mass * 0.5 + 0.03)
		var vor := a + ab
		for j in range(1, n * 2 + 1):
			var p := a.lerp(b, j / (n * 2.0)) + ab + Vector3(0, _r(k, -0.012, 0.008), 0) + quer * _r(k, -0.012, 0.012)
			k.rohr(vor, p, 0.009, [SCHWARZ, Color("#7a2f2a"), Color("#2a4060")][i], 5)
			vor = p
	for j in n * 2:
		k.kasten(a.lerp(b, (j + 0.5) / (n * 2.0)) + Vector3.UP * (mass * 0.5 + 0.028), Vector3(0.1, 0.03, 0.1), Color("#c8c4b8") if j % 3 == 0 else SCHWARZ)


## Torblenden, Kühlrippen, Fangseil und Stecker an einem Scheinwerfer aus Kulisse.scheinwerfer
static func strahlerzubehoer(k: Kulisse, ort: Vector3, ziel: Vector3, gross: float) -> void:
	var war := k.lage
	var d := (ziel - ort).normalized()
	k.lage = war * Transform3D(Basis.looking_at(-d, Vector3.UP if absf(d.y) < 0.95 else Vector3.RIGHT), ort) * Transform3D(Basis(Vector3.RIGHT, PI / 2.0), Vector3.ZERO)
	for i in 4:
		var w := i * PI / 2.0
		var hin := Vector3(cos(w), 0, sin(w))
		k.kasten((hin * 0.19 + Vector3(0, 0.2, 0)) * gross, Vector3(0.008, 0.15, 0.2) * gross, SCHWARZ.lightened(0.06), Basis(Vector3.UP, -w) * Basis(Vector3.BACK, -0.45))
	for i in 5:
		k.drehteil(Vector3(0, -0.13 + i * 0.045, 0) * gross, [[0.0, 0.128 * gross], [0.012 * gross, 0.128 * gross]], Color("#26232e"), 10)
	for s: float in [-1.0, 1.0]:
		k.kasten(Vector3(0.19 * s, 0.0, 0) * gross, Vector3(0.03, 0.05, 0.05) * gross, SCHWARZ)
	k.lage = war
	var oben := ort + Vector3(0.12, 0.42 * gross, 0.05)
	Feinbau.kabel(k, [ort + Vector3(0.02, 0.05, 0.02), oben], 0.007, SCHWARZ, 0.03, false)
	k.rohr(ort + Vector3(-0.05, 0.1, 0), oben + Vector3(-0.17, 0, 0), 0.003, STAHL.lightened(0.2), 4)


static func _decke(k: Kulisse) -> void:
	k.stelle(Vector3.ZERO)
	var e := [Vector3(-6.3, 5.95, -8.3), Vector3(6.3, 5.95, -8.3), Vector3(6.3, 5.95, 2.3), Vector3(-6.3, 5.95, 2.3)]
	for i in 4:
		gestaenge(k, e[i], e[(i + 1) % 4], 0.3)
		k.quader(e[i] + Vector3(0, -0.2, 0), Vector3(0.4, 0.4, 0.4), STAHL.darkened(0.2), 0.02)
		for j in 4:
			Feinbau.an(k, Feinbau.dreh_y(j * 90.0, e[i]), func() -> void: Feinbau.schrauben(k, Feinbau.ecken(Vector2.ZERO, Vector2(0.4, 0.4), 0.05), 0.2, 0.014, STAHL.lightened(0.15)))
		k.quader(e[i] + Vector3(0, 0.98, 0), Vector3(0.24, 0.02, 0.24), STAHL, 0.004)
	gestaenge(k, Vector3(-6.3, 5.95, -3), Vector3(6.3, 5.95, -3), 0.3)
	for s: Array in ClubKulisse.LEUCHTEN_OBEN:
		strahlerzubehoer(k, s[0], s[1], 1.25)
	# Lüftungsrohre: Flansche mit Schrauben, Spannbänder, Gitter an den Auslässen, Staub
	for x: float in [-9.2, 9.2]:
		for i in 12:
			var z := -11.0 + i * 2.0
			for w in 10:
				var r := Vector3(cos(TAU * w / 10.0), sin(TAU * w / 10.0), 0) * 0.32
				k.rohr(Vector3(x, 6.05, z - 0.02) + r, Vector3(x, 6.05, z + 0.12) + r, 0.012, STAHL.darkened(0.3), 6)
			k.rohr(Vector3(x - 0.3, 6.1, z + 1.0), Vector3(x - 0.3, 6.9, z + 1.0), 0.008, STAHL, 5)
			k.rohr(Vector3(x + 0.3, 6.1, z + 1.0), Vector3(x + 0.3, 6.9, z + 1.0), 0.008, STAHL, 5)
			k.drehteil(Vector3(x, 6.05, z + 0.98), [[0.0, 0.31], [0.04, 0.31]], STAHL.darkened(0.05), 14, Basis(Vector3.RIGHT, PI / 2.0))
		for i in 5:
			var o := Vector3(x, 5.655, -8.0 + i * 4.0)
			for j in 9:
				k.kasten(o + Vector3(0, 0, -0.2 + j * 0.05), Vector3(0.3, 0.018, 0.006), STAHL.darkened(0.1), Basis(Vector3.RIGHT, 0.6))
			for f in 4:
				# Fähnchen im Luftzug
				k.kasten(o + Vector3(-0.12 + f * 0.08, -0.1, 0.05), Vector3(0.012, 0.2, 0.002), Feinbau.eine(k, Feinbau.BUNT), Basis(Vector3.RIGHT, _r(k, -0.7, -0.2)))
	# Sprinklerleitung mit Köpfen, Rauchmelder, Träger mit Nietenplatten
	for x: float in [-3.4, 3.4, 12.4]:
		Feinbau.rohrleitung(k, [Vector3(x, 6.3, -11.6), Vector3(x, 6.3, 11.6)], 0.028, Color("#8a2f2a"), 2.0)
		for i in 8:
			k.drehteil(Vector3(x, 6.18, -10.0 + i * 2.8), [[0.0, 0.03], [0.006, 0.03], [0.02, 0.008], [0.1, 0.014]], MESSING, 8)
	for i in 6:
		for x: float in [-13.0, -7.0, -1.0, 5.0, 11.0]:
			for s: float in [-1.0, 1.0]:
				k.kasten(Vector3(x, 6.7, -10 + i * 4 + s * 0.155), Vector3(0.5, 0.26, 0.012), STAHL.darkened(0.3))
				for nx: float in [-0.18, -0.06, 0.06, 0.18]:
					for ny: float in [-0.08, 0.08]:
						k.kasten(Vector3(x + nx, 6.7 + ny, -10 + i * 4 + s * 0.165), Vector3(0.026, 0.026, 0.014), STAHL)
	for o: Vector3 in [Vector3(-11.5, 6.42, 5), Vector3(7.5, 6.42, 5.0), Vector3(0, 6.42, 8.0)]:
		k.drehteil(o, [[0.0, 0.05], [0.03, 0.09], [0.06, 0.09]], Color("#d8d4c8"), 12)
		_hell(k, func() -> void: k.kugel(o + Vector3(0.05, 0.005, 0), 0.008, Color("#ff4030"), 5))
	# Motor und Aufhängung der Discokugel
	for i in 6:
		var w := TAU * i / 6.0
		k.kasten(Vector3(cos(w) * 0.17, 5.83, -3 + sin(w) * 0.17), Vector3(0.03, 0.16, 0.03), STAHL.darkened(0.2))
	k.drehteil(Vector3(0, 5.66, -3), [[0.0, 0.05], [0.03, 0.09], [0.07, 0.09]], MESSING, 12)
	# An den Hängelampen: Kabelring, Schraubdeckel, Fassung
	for o: Vector3 in ClubKulisse.HAENGELAMPEN:
		k.drehteil(Vector3(o.x, 6.42, o.z), [[0.0, 0.03], [0.05, 0.07]], MESSING, 10)


# --- Boden -----------------------------------------------------------------------

static func _boden(k: Kulisse) -> void:
	k.stelle(Vector3.ZERO)
	var frei: Array[Rect2] = [TANZFLAECHE, Rect2(-15, -7.7, 0.6, 9.2), Rect2(-11.4, -8.1, 0.8, 10.2)]
	naegel(k, Rect2(-14.8, -11.8, 29.6, 23.6), 0.008, 0.3, 1.4, frei)
	# Astlöcher, Splitter, Kratzer von Stühlen und Kisten
	k.lage = Transform3D(Basis(Vector3.RIGHT, -PI / 2.0), Vector3(0, 0.0095, 0))
	for i in 420:
		var p := Vector2(_r(k, -14.5, 14.5), _r(k, -11.5, 11.5))
		if TANZFLAECHE.has_point(Vector2(p.x, -p.y)):
			continue
		match i % 4:
			0: k.klecks(p, Vector2(0.03, 0.014), 0.0, Color("#3a2418"), 7)
			1, 2: k.feld(p, Vector2(_r(k, 0.1, 0.5), 0.006), 0.0002, Color("#8a6448"), _r(k, -30, 30))
			3: k.vieleck(PackedVector2Array([p, p + Vector2(_r(k, 0.08, 0.25), 0.008), p + Vector2(0.02, 0.02)]), 0.0004, Color("#94704f"))
	for i in 24:
		var p := Vector2(_r(k, -13, 13), _r(k, -11, -3))
		Feinbau.riss(k, p, _r(k, -0.2, 0.2), _r(k, 0.4, 1.1), 0.01, 0.0005, Color("#2a1a14"))
	k.stelle(Vector3.ZERO)
	# Rand der Tanzfläche: Schrauben und Riffelung
	for s: float in [-1.0, 1.0]:
		for i in 42:
			k.walze(Vector3(s * 6.13, 0.034, -8.0 + i * 0.245), 0.012, 0.004, STAHL.lightened(0.2), 6)
			k.kasten(Vector3(s * 6.02, 0.036, -8.0 + i * 0.245), Vector3(0.05, 0.004, 0.012), STAHL.lightened(0.12), Basis(Vector3.UP, 0.7 if i % 2 else -0.7))
		for i in 48:
			k.walze(Vector3(-5.9 + i * 0.25, 0.034, -3 + s * 5.13), 0.012, 0.004, STAHL.lightened(0.2), 6)
			k.kasten(Vector3(-5.9 + i * 0.25, 0.036, -3 + s * 5.02), Vector3(0.05, 0.004, 0.012), STAHL.lightened(0.12), Basis(Vector3.UP, 0.7 if i % 2 else -0.7))


## Was in einer Nacht herunterfällt. Nur zu sehen, wenn man nah genug ist, um hineinzutreten.
static func _krumen(k: Kulisse) -> void:
	k.stelle(Vector3.ZERO)
	var frei: Array[Rect2] = [TANZFLAECHE, HINTER_DER_THEKE, Rect2(10.2, 6.5, 4.0, 4.0)]
	Feinbau.streu(k, Rect2(-14.4, -11.4, 28.8, 22.8), 330, ["kippe", "korken", "papier", "konfetti", "korken", "kippe", "scherben", "zettel"], 0.0115, frei)
	Feinbau.streu(k, Rect2(-10.4, -8.0, 1.5, 9.8), 70, ["korken", "kippe", "korken", "zettel", "becher"], 0.0115)
	Feinbau.streu(k, Rect2(-11.6, -11.4, 3.4, 2.8), 46, ["korken", "becher", "kippe", "korken", "dose"], 0.0115, [Rect2(-11.3, -11.0, 1.0, 1.1)] as Array[Rect2])
	for i in 60:
		# Konfetti auf der Tanzfläche liegt flach
		var o := Vector3(_r(k, -5.8, 5.8), 0.0245, _r(k, -7.8, 1.8))
		k.matte(o, Vector2(0.03, 0.02), Feinbau.eine(k, Feinbau.BUNT), _r(k, 0, 180))


# --- Garderobe, Fass, Sofaecke ------------------------------------------------------

static func _ecken(k: Kulisse) -> void:
	_garderobe(k)
	_fassecke(k)
	_sofaecke(k)
	# Podest: Riffelblech-Kante, Schrauben, Sperrholzfugen
	for i in 4:
		k.stelle(Vector3(9.2, 0, -2), i * 90.0)
		k.quader(Vector3(0, 0.40, 0.81), Vector3(1.64, 0.055, 0.025), STAHL, 0.006)
		Feinbau.schrauben(k, [Vector2(-0.7, 0.427), Vector2(-0.25, 0.427), Vector2(0.25, 0.427), Vector2(0.7, 0.427)], 0.823, 0.012, STAHL.lightened(0.2))
		Feinbau.sockelleiste(k, -0.8, 0.8, 0.07, 0.02, DUNKELHOLZ, 0.8)
		for j in 2:
			Feinbau.aufkleber(k, Vector2(_r(k, -0.6, 0.6), _r(k, 0.1, 0.28)), 0.08, 0.803)


static func _garderobe(k: Kulisse) -> void:
	var o := Vector3(-13.4, 0, 8.7)
	k.stelle(o)
	k.quader(Vector3(0, 1.0, 0), Vector3(0.62, 0.045, 2.74), Color("#8f5a34"), 0.015)
	k.quader(Vector3(0.31, 1.004, 0), Vector3(0.02, 0.036, 2.72), MESSING, 0.005)
	for s: Array in [[0.25, 90.0, 2.6], [0.25, -90.0, 2.6], [1.3, 0.0, 0.5], [1.3, 180.0, 0.5]]:
		k.stelle(o, s[1])
		k.lage = k.lage.translated_local(Vector3(0, 0, s[0]))
		Feinbau.sockelleiste(k, -s[2] / 2.0, s[2] / 2.0, 0.13, 0.03, DUNKELHOLZ, 1.3)
		var n := maxi(1, roundi(s[2] / 0.65))
		for i in n:
			var x: float = -s[2] / 2.0 + (i + 0.5) * s[2] / n
			var b: float = s[2] / n - 0.08
			k.quader(Vector3(x, 0.16, 0.006), Vector3(b, 0.8, 0.012), HOLZ, 0.004)
			BackstageWindfang.leistenrahmen(k, Vector2(x - b / 2.0 + 0.03, 0.2), Vector2(x + b / 2.0 - 0.03, 0.92), [[0.0, 0.012], [0.008, 0.03], [0.022, 0.032], [0.04, 0.014]], HOLZ.lightened(0.14))
			Feinbau.schrauben(k, Feinbau.ecken(Vector2(x, 0.56), Vector2(b, 0.8), 0.016), 0.013, 0.007, MESSING.darkened(0.2))
			if k.zufall.randf() < 0.7:
				Feinbau.aufkleber(k, Vector2(x + _r(k, -0.1, 0.1), _r(k, 0.4, 0.75)), 0.1, 0.014)
	# Klingel, Markenbrett, Stempelkissen, Trinkgeld, liegen gelassene Handschuhe
	k.stelle(o + Vector3(0, 1.046, 0))
	k.drehteil(Vector3(0.12, 0, -0.9), [[0.0, 0.055], [0.012, 0.055], [0.014, 0.045], [0.04, 0.035], [0.052, 0.012], [0.062, 0.01], [0.066, 0.004]], MESSING, 14)
	_trinkgeld(k, Vector3(0.05, 0, 0.3))
	k.quader(Vector3(-0.12, 0, -0.3), Vector3(0.3, 0.02, 0.5), DUNKELHOLZ, 0.004)
	for a in 4:
		for b in 7:
			if k.zufall.randf() < 0.75:
				k.drehteil(Vector3(-0.22 + a * 0.065, 0.02, -0.5 + b * 0.066), [[0.0, 0.022], [0.004, 0.022]], Feinbau.eine(k, [MESSING, Color("#c8503a"), Color("#4a78a8")]), 10)
	k.quader(Vector3(0.0, 0, 0.75), Vector3(0.12, 0.018, 0.09), SCHWARZ, 0.004)
	k.drehteil(Vector3(0.13, 0, 0.78), [[0.0, 0.02], [0.02, 0.02], [0.03, 0.009], [0.08, 0.015], [0.09, 0.012]], HOLZ.lightened(0.2), 10)
	for i in 5:
		k.quader(Vector3(-0.1 + i * 0.008, i * 0.004, 1.05 + i * 0.006), Vector3(0.15, 0.004, 0.21), k.schwanke(Color("#d8cfb4"), 0.1), 0.0, _r(k, -8, 8))
	# Hakenleiste: Nummern, Haken, Bügel
	ClubKulisse.links(k, 0.04)
	for i in 8:
		var x := -10.1 + i * 0.31
		k.quader(Vector3(x, 1.975, 0.115), Vector3(0.07, 0.06, 0.006), MESSING, 0.002)
		k.feld(Vector2(x, 2.005), Vector2(0.04, 0.03), 0.119, DUNKELHOLZ)
		k.rohr(Vector3(x + 0.08, 2.0, 0.11), Vector3(x + 0.08, 1.96, 0.18), 0.006, MESSING, 6)
		k.rohr(Vector3(x + 0.08, 1.96, 0.18), Vector3(x + 0.08, 2.0, 0.2), 0.006, MESSING, 6)
	for i in 5:
		# Schals und Mützen auf dem Brett darüber
		k.kugel(Vector3(-10.0 + i * 0.5, 2.11, 0.12), 0.09, Feinbau.eine(k, Feinbau.BUNT).darkened(0.15), 8)
	k.quader(Vector3(-9.0, 2.07, 0.13), Vector3(2.6, 0.025, 0.24), HOLZ.lightened(0.08), 0.005)


## Rund um das Bierfass: Zapfhahn mit Pumpe, Schlauch, Eiswanne, Becherturm, Kreidestriche an der Wand
static func _fassecke(k: Kulisse) -> void:
	var f := ClubRaum.FASS
	k.stelle(f)
	for y: float in [0.09, 0.3, 0.5]:
		k.drehteil(Vector3(0, y, 0), [[0.0, 0.203], [0.008, 0.212], [0.022, 0.212], [0.03, 0.203]], STAHL.lightened(0.12), 18)
	for i in 4:
		var w := TAU * (i + 0.5) / 4.0
		k.kasten(Vector3(cos(w) * 0.17, 0.61, sin(w) * 0.17), Vector3(0.09, 0.02, 0.03), STAHL, Basis(Vector3.UP, -w + PI / 2.0))
	k.drehteil(Vector3(0, 0.6, 0), [[0.0, 0.05], [0.03, 0.05], [0.035, 0.03], [0.16, 0.03], [0.165, 0.036], [0.19, 0.036]], MESSING, 12)
	k.rohr(Vector3(0, 0.72, 0), Vector3(0.13, 0.76, 0.03), 0.012, STAHL.lightened(0.2), 8)
	k.quader(Vector3(0.14, 0.75, 0.034), Vector3(0.02, 0.09, 0.025), Color("#b8262a"), 0.005)
	k.rohr(Vector3(0.13, 0.76, 0.03), Vector3(0.15, 0.7, 0.036), 0.009, STAHL.lightened(0.2), 8)
	k.rohr(Vector3(0, 0.79, 0), Vector3(0, 0.95, 0), 0.008, STAHL, 6)
	k.kasten(Vector3(0, 0.955, 0), Vector3(0.14, 0.022, 0.026), DUNKELHOLZ)
	Feinbau.aufkleber(k, Vector2(0.0, 0.4), 0.13, 0.214, -8.0)
	Feinbau.kabel(k, [Vector3(-0.04, 0.68, 0.02), Vector3(-0.3, 0.3, 0.12), Vector3(-0.36, 0.03, 0.3)], 0.011, Color("#8a8f98"), 0.08, false)
	# Zinkwanne mit Eis, Flaschenhälse schauen heraus
	k.stelle(f + Vector3(-0.62, 0, 0.32))
	k.drehteil(Vector3.ZERO, [[0.0, 0.2], [0.24, 0.27], [0.255, 0.285], [0.265, 0.28], [0.25, 0.262], [0.21, 0.25]], STAHL.lightened(0.15), 16)
	for i in 26:
		var w := k.zufall.randf() * TAU
		var r := sqrt(k.zufall.randf()) * 0.22
		k.kasten(Vector3(cos(w) * r, 0.215 + _r(k, 0, 0.03), sin(w) * r), Vector3.ONE * 0.045, Color("#b8d4e0"), Basis.from_euler(Vector3(_r(k, 0, 3), _r(k, 0, 3), 0)))
	for i in 7:
		var w := TAU * i / 7.0
		Feinbau.an(k, Transform3D(Basis(Vector3(sin(w), 0, -cos(w)), 0.25), Vector3(cos(w) * 0.14, 0.1, sin(w) * 0.14)), func() -> void: Feinbau.flasche(k, Vector3.ZERO, Feinbau.GLASTOENE[i % 4]))
	# Türme aus Bechern und eine Pyramide, an der keiner mehr baut
	k.stelle(Vector3(-11.75, 0, -11.35))
	for r in 4:
		for i in 4 - r:
			k.becher(Vector3(-0.15 + i * 0.1 + r * 0.05, 0.875 + r * 0.115, 0.0), Color("#c4262c"))
	k.stelle(ClubRaum.FASSTISCH)
	for i in 9:
		k.drehteil(Vector3(-0.62 + (i % 2) * 0.002, ClubRaum.TISCHHOCH + 0.002 + i * 0.016, 0.02), [[0.0, 0.03], [0.1, 0.043], [0.104, 0.045]], Color("#c4262c").darkened(0.05 * (i % 2)), 12)
	for x: float in [-0.52, 0.52]:
		for z: float in [-0.3, 0.3]:
			k.walze(Vector3(x, ClubRaum.TISCHHOCH + 0.001, z * 0.9), 0.011, 0.003, STAHL, 7)
	for i in 5:
		_bierdeckel(k, Vector3(_r(k, -0.55, 0.6), ClubRaum.TISCHHOCH + 0.002, [-0.36, 0.36][i % 2] + _r(k, -0.03, 0.03)))
	# Wer wie oft oben war
	ClubKulisse.vorn(k, 0.049)
	k.quader(Vector3(-9.3, 1.42, 0.012), Vector3(0.9, 0.62, 0.02), SCHWARZ, 0.004)
	BackstageWindfang.leistenrahmen(k, Vector2(-9.78, 1.39), Vector2(-8.82, 2.07), [[0.0, 0.01], [0.004, 0.04], [0.03, 0.044], [0.045, 0.022]], HOLZ.lightened(0.18))
	for zeile in 4:
		k.feld(Vector2(-9.62, 1.93 - zeile * 0.14), Vector2(0.16, 0.012), 0.0235, Color("#d8d4c8"), _r(k, -3, 3))
		k.feld(Vector2(-9.63, 1.905 - zeile * 0.14), Vector2(0.11, 0.01), 0.0235, Color("#b8b4a8"), _r(k, -3, 3))
		for g: int in [3, 1, 4, 2][zeile]:
			for s in 5:
				var x := -9.46 + g * 0.14 + s * 0.02
				k.feld(Vector2(x if s < 4 else x - 0.05, 1.92 - zeile * 0.14), Vector2(0.007, 0.08 if s < 4 else 0.11), 0.024, Color("#e8e4d8"), _r(k, -6, 6) if s < 4 else 55.0)
	k.quader(Vector3(-9.0, 1.385, 0.05), Vector3(0.06, 0.012, 0.012), Color("#e8e4d8"), 0.003)


static func _sofaecke(k: Kulisse) -> void:
	# Teppichfransen mit Knoten, Brandlöcher, Muster aus Rauten
	k.stelle(Vector3(12.2, 0.0, 8.5))
	for i in 60:
		for s: float in [-1.0, 1.0]:
			var x := -1.77 + i * 0.06
			k.rohr(Vector3(x, 0.017, s * 1.8), Vector3(x + _r(k, -0.012, 0.012), 0.012, s * _r(k, 1.93, 1.99)), 0.006, Color("#d8c8a0"), 4)
			k.kugel(Vector3(x, 0.02, s * 1.82), 0.011, Color("#c8b48a"), 5)
	for i in 13:
		for s: float in [-1.0, 1.0]:
			k.matte(Vector3(-1.44 + i * 0.24, 0.0208, s * 1.26), Vector2(0.13, 0.13), Color("#c89a4a") if i % 2 else Color("#2f5a5c"), 45)
			k.matte(Vector3(s * 1.26, 0.0212, -1.44 + i * 0.24), Vector2(0.13, 0.13), Color("#2f5a5c") if i % 2 else Color("#c89a4a"), 45)
	for i in 9:
		k.matte(Vector3(_r(k, -1.4, 1.4), 0.0222, _r(k, -1.4, 1.4)), Vector2(0.03, 0.026), Color("#1c1214"), _r(k, 0, 90))
	Feinbau.streu(k, Rect2(-1.6, -1.6, 3.2, 3.2), 26, ["korken", "kippe", "papier", "konfetti"], 0.022, [Rect2(-0.9, -0.8, 1.0, 1.5)] as Array[Rect2])
	# Bücherregal: Rücken mit Titelstreifen, hier und da fehlt einer
	k.stelle(Vector3(14.6, 0, 5.5), -90)
	for y: float in [0.04, 0.49]:
		var x := -0.6
		while x < 0.46:
			k.quader(Vector3(x, y + 0.06, 0.132), Vector3(0.028, 0.02, 0.003), Color("#e0c890"), 0.0)
			k.quader(Vector3(x, y + 0.17, 0.132), Vector3(0.028, 0.012, 0.003), Color("#e0c890"), 0.0)
			x += _r(k, 0.045, 0.08)
	for y: float in [0.0, 0.45, 0.9, 1.35]:
		Feinbau.schrauben(k, [Vector2(-0.65, y + 0.02), Vector2(0.65, y + 0.02)], 0.172, 0.009, MESSING)


# --- Klos --------------------------------------------------------------------------

static func _klos(k: Kulisse) -> void:
	for w: Array in [[Vector3(-0.85, 0, 16), 90.0, -3.8, 3.9], [Vector3(8.85, 0, 16), -90.0, 1.6, 3.8], [Vector3(8.85, 0, 16), -90.0, -3.9, -0.1], [Vector3(4, 0, 19.85), 180.0, -4.8, 4.8]]:
		k.stelle(w[0], w[1])
		var breit: float = w[3] - w[2]
		# Kehlsockel, Silikonfuge, gesprungene und neu gesetzte Fliesen, Bohrlöcher
		k.quader(Vector3((w[2] + w[3]) / 2.0, 0, 0.03), Vector3(breit, 0.09, 0.05), Color("#5d7a7a"), 0.012)
		for i in roundi(breit * 3.0):
			var p := Vector2(_r(k, w[2] + 0.2, w[3] - 0.2), _r(k, 0.2, 1.7))
			match i % 6:
				0: Feinbau.riss(k, p, _r(k, 0, TAU), _r(k, 0.12, 0.3), 0.006, 0.034, Color("#3a4a4a"))
				1, 2: Feinbau.aufkleber(k, p, _r(k, 0.05, 0.1), 0.034)
				3: k.klecks(p, Vector2(0.008, 0.008), 0.034, SCHWARZ, 6)
				4: Feinbau.kritzel(k, p, 0.18, Feinbau.eine(k, [Color("#2a2a34"), Color("#b0302f"), Color("#2f5aa0")]), 0.035)
				5: k.schliere(p, 0.012, _r(k, 0.1, 0.3), 0.034, Color("#8a7a4a"))
		for i in roundi(breit / 0.8):
			var x: float = w[2] + 0.3 + i * 0.8
			for y: Array in [[2.75, 0.1, 0.056], [2.58, 0.07, 0.034]]:
				k.quader(Vector3(x, y[0] - y[2] - 0.004, y[1] - 0.02), Vector3(0.03, y[2] * 2.0 + 0.012, 0.05), STAHL.lightened(0.1), 0.004)
	# Pissoirs: Schrauben, Geruchsverschluss, Trennwände mit Winkeln, Duftstein
	k.stelle(Vector3(-0.85, 0, 16), 90)
	for i in 3:
		var x := 2.0 - i * 1.3
		k.drehteil(Vector3(x, 1.31, 0.1), [[0.0, 0.026], [0.03, 0.026]], STAHL.lightened(0.25), 10)
		k.rohr(Vector3(x, 0.5, 0.2), Vector3(x, 0.34, 0.2), 0.024, STAHL.lightened(0.2), 9)
		k.rohr(Vector3(x, 0.34, 0.2), Vector3(x, 0.34, 0.03), 0.024, STAHL.lightened(0.2), 9)
		k.drehteil(Vector3(x, 0.4, 0.2), [[0.0, 0.036], [0.06, 0.036]], STAHL.lightened(0.25), 10)
		Feinbau.schrauben(k, [Vector2(x - 0.16, 1.1), Vector2(x + 0.16, 1.1)], 0.375, 0.012, STAHL.lightened(0.3))
	# Kabinen: Bänder, Riegel, Schrauben, Klobürste, Papierhalter
	k.stelle(Vector3.ZERO)
	for i in 3:
		var x := 2.5 + i * 1.8
		for y: float in [0.4, 1.7]:
			k.rohr(Vector3(x + 0.05, y, 18.17), Vector3(x + 0.05, y + 0.12, 18.17), 0.014, STAHL.lightened(0.2), 8)
			k.quader(Vector3(x + 0.1, y + 0.02, 18.18), Vector3(0.1, 0.08, 0.012), STAHL.lightened(0.2), 0.002)
		k.drehteil(Vector3(x + 1.35, 0.0, 19.55), [[0.0, 0.055], [0.1, 0.06], [0.11, 0.05]], Color("#d8d4c8"), 12)
		k.rohr(Vector3(x + 1.35, 0.05, 19.55), Vector3(x + 1.36, 0.42, 19.53), 0.009, Color("#d8d4c8"), 7)
		k.kugel(Vector3(x + 1.36, 0.43, 19.53), 0.016, Color("#d8d4c8"), 7)
	# Waschtisch: Armaturen, Ablaufring, Seife, Zahnputzglas, Rohrschellen, Spritzer am Spiegel
	k.stelle(Vector3(8.82, 0, 14.5), -90)
	for x: float in [-0.45, 0.45]:
		for s: float in [-0.07, 0.07]:
			k.drehteil(Vector3(x + s, 0.905, 0.09), [[0.0, 0.016], [0.03, 0.016], [0.034, 0.026], [0.046, 0.026]], STAHL.lightened(0.35), 8)
		k.drehteil(Vector3(x, 0.903, 0.27), [[0.0, 0.03], [0.004, 0.026]], SCHWARZ, 10)
		k.drehteil(Vector3(x, 0.44, 0.17), [[0.0, 0.042], [0.05, 0.042]], STAHL.lightened(0.25), 10)
	k.quader(Vector3(0, 0.9, 0.14), Vector3(0.09, 0.025, 0.055), Color("#d88aa0"), 0.01, 14)
	for i in 6:
		var o := Vector2(-0.65 + i * 0.26, 2.13 if i % 2 else 1.17)
		k.walze(Vector3(o.x, o.y, 0.055), 0.01, 0.006, STAHL, 6)
	k.stelle(Vector3.ZERO)
	# Abfluss im Boden, Kreppstreifen, nasse Zettel
	k.quader(Vector3(4.6, 0.008, 15.6), Vector3(0.22, 0.008, 0.22), STAHL, 0.002)
	for i in 6:
		k.kasten(Vector3(4.52 + i * 0.032, 0.0175, 15.6), Vector3(0.012, 0.002, 0.17), SCHWARZ)
	Feinbau.streu(k, Rect2(-0.4, 12.5, 8.8, 5.4), 70, ["papier", "kippe", "zettel", "korken", "papier"], 0.0125)
	Feinbau.streu(k, Rect2(2.7, 18.3, 5.2, 0.7), 20, ["papier", "kippe", "zettel"], 0.0125)


# --- Raucherhof ---------------------------------------------------------------------

static func _hof(k: Kulisse) -> void:
	# Nord-, Süd- und Ostmauer: Lampen, Kabel, Regenrohr, Klimagerät, Aufkleber, Unkraut am Fuß
	for w: Array in [[Vector3(22, 0, -6.8), 0.0, -6.7, 6.7], [Vector3(23.5, 0, 11.8), 180.0, -5.2, 5.2], [Vector3(28.8, 0, 2.5), -90.0, -9.2, 9.2]]:
		k.stelle(w[0], w[1])
		var n := roundi((w[3] - w[2]) / 3.4)
		Feinbau.kabel(k, range(n + 1).map(func(i: int) -> Vector3: return Vector3(lerpf(w[2], w[3], float(i) / n), 2.86, 0.02)), 0.011, SCHWARZ, 0.06)
		for i in n:
			var x: float = lerpf(w[2], w[3], (i + 0.5) / n)
			Feinbau.wandlampe(k, Vector2(x, 2.55), Color("#ffb060"), i % 3 != 2, 0.9)
			for j in 5:
				Feinbau.aufkleber(k, Vector2(x + _r(k, -1.5, 1.5), _r(k, 0.5, 2.1)), _r(k, 0.06, 0.13), 0.012)
			Feinbau.riss(k, Vector2(x + _r(k, -1.4, 1.4), _r(k, 0.6, 2.4)), _r(k, 0, TAU), _r(k, 0.4, 0.9), 0.016, 0.008)
			Feinbau.kritzel(k, Vector2(x + _r(k, -1, 1), _r(k, 0.8, 1.3)), 0.45, Feinbau.eine(k, Feinbau.BUNT), 0.009)
			for j in 5:
				Feinbau.grasbueschel(k, Vector3(x + _r(k, -1.6, 1.6), 0.0, _r(k, 0.03, 0.12)), _r(k, 0.08, 0.26), Color("#4f6a38"), 7)
	k.stelle(Vector3(28.8, 0, 2.5), -90)
	Feinbau.fallrohr(k, -8.7, 3.0)
	Feinbau.fallrohr(k, 7.4, 3.0)
	Feinbau.klimageraet(k, Vector2(-5.6, 2.0))
	Feinbau.schaltkasten(k, Vector2(3.4, 1.0))
	k.stelle(Vector3(22, 0, -6.8))
	Feinbau.lueftung(k, Vector2(2.2, 2.35))
	Feinbau.briefkaesten(k, Vector2(5.9, 1.2), 2, 2)
	# Asphalt: Flicken, Gully, Deckel, Risse mit Gras
	k.stelle(Vector3.ZERO)
	for p: Array in [[Vector3(17.6, 0.012, 8.0), Vector2(1.6, 1.1), 12.0], [Vector3(26.6, 0.012, 5.6), Vector2(1.2, 1.5), -20.0], [Vector3(19.4, 0.012, -4.8), Vector2(1.3, 0.9), 34.0]]:
		Feinbau.flicken(k, p[0], p[1], p[2])
	Feinbau.gully(k, Vector3(19.5, 0.012, 6.6), 12.0)
	Feinbau.kanaldeckel(k, Vector3(26.0, 0.012, -4.2))
	k.lage = Transform3D(Basis(Vector3.RIGHT, -PI / 2.0), Vector3(0, 0.0165, 0))
	for i in 22:
		var p := Vector2(_r(k, 16, 28), _r(k, -11, 6))
		if not FEUER.grow(1.0).has_point(Vector2(p.x, -p.y)):
			Feinbau.riss(k, p, _r(k, 0, TAU), _r(k, 0.7, 1.8), 0.022, 0.0)
	k.stelle(Vector3.ZERO)


static func _hofkrumen(k: Kulisse) -> void:
	k.stelle(Vector3.ZERO)
	Feinbau.streu(k, HOF, 420, ["kippe", "kippe", "korken", "kiesel", "papier", "laub", "kippe", "gras", "zettel", "scherben"], 0.017, [FEUER] as Array[Rect2])
	for i in 60:
		var w := k.zufall.randf() * TAU
		var r := _r(k, 1.0, 2.2)
		Feinbau.kiesel(k, Vector3(23.2 + cos(w) * r, 0.02, 0.6 + sin(w) * r), _r(k, 0.015, 0.045))


# --- Bewegliches ----------------------------------------------------------------------

## Lautsprecher box_kurz: Gitter, Kantenschutz, Griffe, Typenschild
static func _box(k: Kulisse) -> void:
	k.belag = Kulisse.METALL
	for x: float in [-0.31, 0.31]:
		for z: float in [-0.28, 0.28]:
			k.quader(Vector3(x, 0.0, z), Vector3(0.024, 1.2, 0.024), STAHL.darkened(0.15), 0.006)
			for y: float in [0.0, 1.13]:
				k.quader(Vector3(x * 0.99, y, z * 0.99), Vector3(0.075, 0.075, 0.075), STAHL.lightened(0.15), 0.012)
	for m: float in [0.32, 0.88]:
		var war := k.lage
		k.lage = war * Transform3D(Basis(Vector3.RIGHT, PI / 2.0), Vector3(0, m, 0.31))
		for r: float in [0.05, 0.095, 0.14, 0.185]:
			for i in 20:
				var a := Vector3(cos(TAU * i / 20.0), 0, sin(TAU * i / 20.0)) * r
				var b := Vector3(cos(TAU * (i + 1) / 20.0), 0, sin(TAU * (i + 1) / 20.0)) * r
				k.rohr(a + Vector3.UP * 0.022, b + Vector3.UP * 0.022, 0.0035, Color("#3a3844"), 4)
		for i in 6:
			var a := Vector3(cos(TAU * i / 6.0), 0, sin(TAU * i / 6.0))
			k.rohr(a * 0.02 + Vector3.UP * 0.024, a * 0.215 + Vector3.UP * 0.012, 0.004, Color("#3a3844"), 4)
			k.walze(a * 0.212, 0.01, 0.014, STAHL.lightened(0.2), 6)
		k.lage = war
	for s: float in [-1.0, 1.0]:
		k.stelle(Vector3(s * 0.31, 0, 0), s * 90.0)
		k.quader(Vector3(0, 0.62, 0.0), Vector3(0.2, 0.11, 0.012), SCHWARZ, 0.006)
		k.rohr(Vector3(-0.07, 0.675, 0.028), Vector3(0.07, 0.675, 0.028), 0.011, STAHL, 8)
		Feinbau.schrauben(k, Feinbau.ecken(Vector2(0, 0.675), Vector2(0.2, 0.11), 0.014), 0.007, 0.006)
		Feinbau.aufkleber(k, Vector2(_r(k, -0.1, 0.1), 0.95), 0.11, 0.003)
		Feinbau.aufkleber(k, Vector2(_r(k, -0.1, 0.1), 0.3), 0.09, 0.003)
	k.stelle(Vector3.ZERO, 180)
	k.quader(Vector3(0, 0.3, 0.28), Vector3(0.2, 0.14, 0.012), STAHL.darkened(0.3), 0.004)
	for i in 3:
		k.drehteil(Vector3(-0.06 + i * 0.06, 0.37, 0.29), [[0.0, 0.014], [0.02, 0.012]], SCHWARZ, 9, Basis(Vector3.RIGHT, PI / 2.0))
	k.stelle(Vector3.ZERO)
	k.quader(Vector3(0, 0.585, 0.283), Vector3(0.14, 0.035, 0.006), MESSING, 0.002)
	k.belag = -1


## Tisch für das Bechertreffen: Netz mit Maschen, Kantenband, Ball, Pfützen unter den Bechern
static func _pong(k: Kulisse) -> void:
	k.stelle(Vector3.ZERO)
	for s: float in [-1.0, 1.0]:
		k.quader(Vector3(s * 0.452, 0.735, 0), Vector3(0.012, 0.045, 2.4), STAHL, 0.003)
		k.quader(Vector3(0, 0.735, s * 1.202), Vector3(0.9, 0.045, 0.012), STAHL, 0.003)
		for x: float in [-1.0, 1.0]:
			k.quader(Vector3(x * 0.44, 0.728, s * 1.19), Vector3(0.05, 0.056, 0.05), SCHWARZ, 0.012)
		for i in 5:
			_bierdeckel(k, Vector3(_r(k, -0.4, 0.4), 0.7815, s * _r(k, 0.3, 0.7)))
	k.kugel(Vector3(0.12, 0.8, 0.22), 0.02, Color("#f0ece0"), 10)
	k.kugel(Vector3(-0.28, 0.8, -0.35), 0.02, Color("#e8903a"), 10)
	for i in 10:
		k.drehteil(Vector3(_r(k, -0.38, 0.38), 0.7808, _r(k, -1.0, 1.0)), [[0.0, _r(k, 0.02, 0.05)], [0.0008, 0.015]], Color("#c89a4a"), 9)


## Palettentisch: Schraubenköpfe, Drehpapier, Feuerzeug, Karten, Kronkorken
static func _chilltisch(k: Kulisse) -> void:
	k.stelle(Vector3(0, 0.501, 0))
	for i in 5:
		for s: float in [-1.0, 1.0]:
			k.walze(Vector3(-0.32 + i * 0.16, 0.0, s * 0.58), 0.009, 0.003, STAHL, 6)
	k.quader(Vector3(0.28, 0.001, 0.12), Vector3(0.022, 0.013, 0.07), Color("#e0a030"), 0.004, 34)
	k.quader(Vector3(-0.3, 0.001, 0.2), Vector3(0.035, 0.008, 0.08), Color("#3a6a4a"), 0.002, -20)
	for i in 7:
		k.quader(Vector3(0.05 + i * 0.022, 0.001 + i * 0.0006, 0.27 + (i % 3) * 0.012), Vector3(0.055, 0.0008, 0.085), Color("#efe8d8") if i % 2 else Color("#b0302f"), 0.0, -30 + i * 13)
	for i in 6:
		Feinbau.kronkorken(k, Vector3(_r(k, -0.33, 0.33), 0.001, _r(k, -0.05, 0.3)))
	for i in 4:
		Feinbau.kippe(k, Vector3(_r(k, -0.33, 0.33), 0.004, _r(k, -0.1, 0.55)))
