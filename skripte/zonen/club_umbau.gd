class_name ClubUmbau
## Aussehen der Anbauten rund um die Halle, ein Satz Netze je Anbau. Keine Kollision, die steht in ClubAnbauten.

const HOLZ := ClubKulisse.HOLZ
const DUNKELHOLZ := ClubKulisse.DUNKELHOLZ
const MESSING := ClubKulisse.MESSING
const STAHL := ClubKulisse.STAHL
const SCHWARZ := ClubKulisse.SCHWARZ
const WARM := ClubKulisse.WARM
const BUNT := ClubKulisse.BUNT
const BLECH := Color("#93a8b2")
const ZIEGEL := Color("#9a5a44")
const OBEN := ClubAnbauten.OBEN
const KASTENFARBEN: Array[Color] = [Color("#a8402f"), Color("#2f5a8a"), Color("#3f7a4a"), Color("#c8902f")]


## Feuertonne mitten im Raucherhof
const FEUER := Vector3(23.2, 0, 0.6)
const ZELT := Vector3(24.5, 0, -6.2)
const SCHIRME: Array[Vector3] = [Vector3(21.4, 0, 9.35), Vector3(25.0, 0, 9.35)]
const GRILL := Vector3(23.2, 0, 10.7)
const STEHLAMPE := Vector3(28.3, 0, 1.9)


## alles: jeder Raum und die Straße dahinter, sonst nur die Empore
static func stelle_auf(a: ClubAnbauten, alles: bool) -> void:
	_haenge(a, "empore", "empore", _empore)
	_haenge(a, "empore", "empore_moebel", _empore_moebel, 22.0)
	a.lichtpult.mit(Einrichtung.hole("lichtpult", 7, _lichtpult))
	a.lichtpult.mit(RaumFein.dazu("lichtpult"))
	RaumFein.haenge(a.knoten.empore, "empore")
	if not alles:
		return
	stelle_raeume(a, ["kuehl", "leergut", "spiel", "gasse", "hof", "vorplatz"])


static func stelle_raeume(a: ClubAnbauten, raeume: Array) -> void:
	for t: Array in [["kuehl", "kuehl", _kuehl], ["leergut", "leergut", _leergut], ["spiel", "spiel", _spiel], ["gasse", "gasse", _gasse], ["hof", "hof", _hof], ["hof", "hofhaus", _hofhaus],
			["hof", "hof_moebel", _hof_moebel], ["hof", "hof_leben", _hof_leben], ["hof", "strasse", _strasse], ["gasse", "gassenmitte", _gassenmitte], ["vorplatz", "vorplatz", _vorplatz]]:
		if t[0] in raeume:
			_haenge(a, "hofhaus" if t[1] == "hofhaus" else t[0], t[1], t[2], 22.0 if t[1] in ["hof_moebel", "hof_leben"] else 0.0)
	for r: String in raeume:
		if a.knoten.has(r):
			RaumFein.haenge(a.knoten[r], r)
	if a.sperrmuell:
		a.sperrmuell.mit(RaumFein.dazu("sperrmuell"))
		a.sperrmuell.mit(Einrichtung.hole("sperrmuell", 8, _sperrmuell))
	if a.merch:
		a.merch.mit(RaumFein.dazu("merch"))
		a.merch.mit(Einrichtung.hole("merch", 6, _merch))
	if a.kicker:
		a.kicker.mit(RaumFein.dazu("kicker"))
		a.kicker.mit(Einrichtung.hole("kicker", 3, _kicker))
	if a.automat:
		a.automat.mit(RaumFein.dazu("automat"))
		a.automat.mit(Einrichtung.hole("automat", 4, _automat))


static func _haenge(a: ClubAnbauten, wo: String, name_: String, macht: Callable, weite := 0.0) -> void:
	if not a.knoten.has(wo):
		a._in(wo, func() -> void: pass)
	Kulisse.haenge_an(a.knoten[wo], Kulisse.hole("umbau_" + name_, hash(name_) % 1000, macht), false, weite)


# --- Werkzeug -----------------------------------------------------------------

## Kantholz oder Flachstahl von a nach b, g ist der Querschnitt
static func balken(k: Kulisse, a: Vector3, b: Vector3, g: Vector2, ton: Color) -> void:
	var weg := b - a
	var war := k.lage
	k.lage = war * Transform3D(Basis.looking_at(weg, Vector3.UP if absf(weg.normalized().y) < 0.98 else Vector3.RIGHT), a)
	k.quader(Vector3(0, -g.y / 2.0, -weg.length() / 2.0), Vector3(g.x, g.y, weg.length()), ton)
	k.lage = war


## Geländer aus Flachstahl mit Handlauf, a und b liegen auf dem Boden, auch schräg
static func gelaender(k: Kulisse, a: Vector3, b: Vector3, lauf := HOLZ) -> void:
	var stahl := Color("#2f2c36")
	var hoch := Vector3.UP
	balken(k, a + hoch * 1.05, b + hoch * 1.05, Vector2(0.09, 0.05), lauf.lightened(0.08))
	balken(k, a + hoch * 0.96, b + hoch * 0.96, Vector2(0.03, 0.04), stahl)
	balken(k, a + hoch * 0.12, b + hoch * 0.12, Vector2(0.03, 0.04), stahl)
	var n := maxi(1, roundi(a.distance_to(b) / 0.17))
	var quer := (b - a).normalized()
	for i in n + 1:
		var p := a.lerp(b, float(i) / n)
		if i % 11 == 0 or i == n:
			k.quader(p, Vector3(0.06, 1.05, 0.06), stahl.lightened(0.06))
		else:
			k.quader(p + hoch * 0.13, Vector3(0.022, 0.83, 0.022), stahl)
	# Jemand hat sich mal dagegen gelehnt
	if n > 30:
		var p := a.lerp(b, 0.63)
		balken(k, p + hoch * 0.2, p + hoch * 0.8 + quer * 0.16, Vector2(0.024, 0.024), stahl)


static func stufen(k: Kulisse, unten: Vector3, oben: Vector3, breite: float, ton: Color, gitter: bool) -> void:
	var weg := oben - unten
	var n := roundi(weg.y / 0.168)
	var flach := Vector3(weg.x, 0, weg.z)
	var tief := flach.length() / n
	var dreh := rad_to_deg(atan2(flach.x, flach.z))
	for i in n:
		var p := unten + flach * (i + 0.5) / n + Vector3.UP * weg.y * (i + 0.72) / n
		if gitter:
			for j in 4:
				k.quader(p - Vector3.UP * 0.03 + flach.normalized() * (j - 1.5) * tief * 0.25, Vector3(breite, 0.03, tief * 0.13), k.schwanke(ton, 0.08), 0.0, dreh)
			k.quader(p - Vector3.UP * 0.035 - flach.normalized() * tief * 0.5, Vector3(breite, 0.045, 0.03), ton.lightened(0.18), 0.0, dreh)
		else:
			k.quader(p - Vector3.UP * 0.05, Vector3(breite, 0.05, tief + 0.05), k.schwanke(ton, 0.1), 0.01, dreh)
			k.quader(p - Vector3.UP * 0.012 - flach.normalized() * tief * 0.5, Vector3(breite, 0.016, 0.035), MESSING, 0.0, dreh)
			k.quader(p - Vector3.UP * weg.y / n - flach.normalized() * tief * -0.45, Vector3(breite, weg.y / n - 0.05, 0.02), ton.darkened(0.35), 0.0, dreh)
	var seite := flach.normalized().cross(Vector3.UP) * (breite / 2.0 + 0.03)
	for s: float in [-1.0, 1.0]:
		balken(k, unten + seite * s + Vector3.DOWN * 0.05, oben + seite * s + Vector3.DOWN * 0.08, Vector2(0.05, 0.26), ton.darkened(0.25))


## Backsteinwand an der Hofseite einer Mauer: lage steht schon, a und e in x
static func _hofmauer(k: Kulisse, a: float, e: float, scherben := true, hoch := 3.1) -> void:
	k.mauer(Vector2(a, 0.0), Vector2(e, hoch), ZIEGEL, Vector2(0.62, 0.2), 0.97)
	k.quader(Vector3((a + e) / 2.0, hoch, -0.12), Vector3(e - a, 0.12, 0.46), Color("#7a7678"), 0.03)
	if scherben:
		for i in int((e - a) * 2.6):
			var x := k.zufall.randf_range(a, e)
			k.dreieck(Vector3(x - 0.04, hoch + 0.1, -0.1), Vector3(x + k.zufall.randf_range(-0.03, 0.03), hoch + k.zufall.randf_range(0.18, 0.3), -0.1), Vector3(x + 0.04, hoch + 0.1, -0.1), Color("#5a8a5a").lerp(Color("#8a5a2a"), k.zufall.randf()))


static func _birne(k: Kulisse, o: Vector3, decke: float, ton := Color("#ffd08a")) -> void:
	k.rohr(o, Vector3(o.x, decke, o.z), 0.009, SCHWARZ, 4)
	k.drehteil(o + Vector3.DOWN * 0.03, [[0.0, 0.03], [0.05, 0.03]], SCHWARZ, 6)
	k.stoff = "hell"
	k.drehteil(o + Vector3.DOWN * 0.14, [[0.0, 0.03], [0.05, 0.055], [0.11, 0.025]], ton, 7)
	k.stoff = "matt"


static func _roehre(k: Kulisse, o: Vector3, laengs_x: bool, ton: Color) -> void:
	k.quader(o, Vector3(1.3, 0.05, 0.14) if laengs_x else Vector3(0.14, 0.05, 1.3), STAHL.lightened(0.1))
	k.stoff = "hell"
	k.quader(o + Vector3.DOWN * 0.045, Vector3(1.2, 0.045, 0.05) if laengs_x else Vector3(0.05, 0.045, 1.2), ton)
	k.stoff = "matt"


## Zettel mit Schriftzeilen in der Wandebene
static func _zettel(k: Kulisse, o: Vector2, g: Vector2, dreh := 0.0, ton := Color("#e6dfcc")) -> void:
	k.feld(o, g, 0.012, ton, dreh)
	for i in 5:
		k.feld(o + Vector2(k.zufall.randf_range(-0.04, 0.0) * g.x, (0.32 - i * 0.15) * g.y), Vector2(g.x * k.zufall.randf_range(0.5, 0.8), g.y * 0.045), 0.016, Color("#3a3640"), dreh)


# --- Empore -------------------------------------------------------------------

static func _empore(k: Kulisse) -> void:
	k.stelle(Vector3.ZERO)
	# Boden aus Riffelblech, abgelaufen und stumpf, mit ein paar geflickten Platten
	k.aus(Kulisse.STANDARD, func() -> void:
		for r: Rect2 in [ClubAnbauten.WEST, ClubAnbauten.SUED, ClubAnbauten.ABSATZ]:
			k.fliesen(r.grow(-0.02), OBEN + 0.006, Color("#5d5258"), 0.98, Color("#50474e"), 0.0))
	for i in 9:
		k.matte(Vector3(k.zufall.randf_range(-13, 13), OBEN + 0.009, k.zufall.randf_range(9.6, 11.2)), Vector2(0.9, 0.7), Color("#6d5a50"), k.zufall.randf_range(-4, 4))
	k.muell(Rect2(-12, 9.2, 26, 2.5), 70, OBEN + 0.012, [Rect2(-6.4, 9.6, 4.6, 2.4)] as Array[Rect2])
	k.muell(Rect2(-14.6, -8.4, 2.2, 16), 40, OBEN + 0.012)
	# Unterseite: Bohlen und Balken, darin kleine warme Leuchten
	for r: Rect2 in [ClubAnbauten.WEST, ClubAnbauten.SUED, ClubAnbauten.ABSATZ]:
		k.viereck(Vector3(r.position.x, OBEN - 0.215, r.position.y), Vector3(r.end.x, OBEN - 0.215, r.position.y), Vector3(r.end.x, OBEN - 0.215, r.end.y), Vector3(r.position.x, OBEN - 0.215, r.end.y), DUNKELHOLZ)
	for i in 16:
		k.quader(Vector3(-13.9 + i * 1.9, OBEN - 0.38, 10.35), Vector3(0.14, 0.17, 2.95), DUNKELHOLZ.lightened(0.05))
	for i in 10:
		k.quader(Vector3(-13.65, OBEN - 0.38, -9.4 + i * 1.95), Vector3(2.7, 0.17, 0.14), DUNKELHOLZ.lightened(0.05))
	k.quader(Vector3(0, OBEN - 0.44, 8.98), Vector3(29.6, 0.24, 0.16), HOLZ.darkened(0.15))
	k.quader(Vector3(-12.36, OBEN - 0.44, -0.6), Vector3(0.16, 0.24, 18.7), HOLZ.darkened(0.15))
	k.stoff = "hell"
	for x: float in [-9.0, -4.4, 1.3, 7.0, 12.3]:
		k.drehteil(Vector3(x, OBEN - 0.31, 10.4), [[0.0, 0.05], [0.04, 0.1], [0.09, 0.1]], Color("#ffcf90"), 8)
	k.stoff = "matt"
	# Stirnbretter mit Leuchtleiste, dahinter hängen die Lichterketten am Geländer
	var kanten := [[Vector3(-12.2, 0, -10), Vector3(-12.2, 0, 8.8)], [Vector3(-12.2, 0, 8.8), Vector3(-7.6, 0, 8.8)], [Vector3(-7.6, 0, 8.8), Vector3(-7.6, 0, 7.2)], [Vector3(-7.6, 0, 7.2), Vector3(-6.0, 0, 7.2)],
		[Vector3(-6.0, 0, 8.8), Vector3(15, 0, 8.8)], [Vector3(-15, 0, -10), Vector3(-12.2, 0, -10)]]
	for g: Array in kanten:
		balken(k, g[0] + Vector3.UP * (OBEN - 0.13), g[1] + Vector3.UP * (OBEN - 0.13), Vector2(0.07, 0.34), HOLZ)
		k.stoff = "hell"
		balken(k, g[0] + Vector3.UP * (OBEN - 0.32), g[1] + Vector3.UP * (OBEN - 0.32), Vector2(0.09, 0.025), Color("#ff9a4a"))
		k.stoff = "matt"
	for g: Array in ClubAnbauten.kanten_empore():
		gelaender(k, g[0], g[1])
	for c: Array in [[-10.0, -5.5], [-3.4, 1.4], [1.4, 6.2]]:
		k.lichterkette(Vector3(-12.14, OBEN + 0.98, c[0]), Vector3(-12.14, OBEN + 0.98, c[1]), 0.28, WARM, 0.36)
	for i in 4:
		k.lichterkette(Vector3(-5.6 + i * 5.1, OBEN + 0.98, 8.74), Vector3(-0.5 + i * 5.1, OBEN + 0.98, 8.74), 0.28, WARM if i % 2 == 0 else BUNT, 0.36)
	stufen(k, Vector3(0.5, 0, 8), Vector3(-6, OBEN, 8), 1.5, HOLZ.lightened(0.05), false)
	_verschlag(k)
	for o in ClubAnbauten.stuetzen():
		_stuetze(k, o)
	# Über der Theke tragen Konsolen von der Wand, an Galgen hängen Lampen und Gläser
	for z: float in [-7.2, -3.0, 1.2]:
		balken(k, Vector3(-14.8, 2.72, z + 0.8), Vector3(-13.2, OBEN - 0.35, z + 0.8), Vector2(0.12, 0.14), HOLZ.darkened(0.1))
	for z: float in [-7.9, -3, 1.9]:
		balken(k, Vector3(-12.2, OBEN - 0.24, z), Vector3(-10.6, OBEN - 0.24, z), Vector2(0.07, 0.1), Color("#2f2c36"))
		balken(k, Vector3(-12.2, OBEN - 0.6, z), Vector3(-11.4, OBEN - 0.26, z), Vector2(0.04, 0.05), Color("#2f2c36"))
	balken(k, Vector3(-11, OBEN - 0.17, -8.1), Vector3(-11, OBEN - 0.17, 2.1), Vector2(0.06, 0.06), Color("#2f2c36"))


## Aus den Stufen wächst ein Bretterverschlag, hinten eine Tür für den Besen
static func _verschlag(k: Kulisse) -> void:
	for s: float in [-1.0, 1.0]:
		var x := 0.2
		while x > -3.9:
			var h := (0.5 - x) * OBEN / 6.5 - 0.22
			if h > 0.05:
				k.quader(Vector3(x, 0, 8.0 + s * 0.74), Vector3(0.2, h, 0.04), k.schwanke(HOLZ.darkened(0.12), 0.14), 0.006)
			x -= 0.21
	for i in 7:
		k.quader(Vector3(-3.98, 0, 7.36 + i * 0.213), Vector3(0.04, 2.22, 0.2), k.schwanke(HOLZ.darkened(0.2), 0.12), 0.006)
	k.stelle(Vector3(-4.01, 0, 8), -90)
	k.quader(Vector3(0, 0.03, 0.03), Vector3(0.72, 1.86, 0.05), Color("#4a5a4c"), 0.015)
	k.quader(Vector3(0.26, 0.95, 0.07), Vector3(0.05, 0.14, 0.05), MESSING, 0.01)
	_zettel(k, Vector2(-0.05, 1.45), Vector2(0.3, 0.38), 4)
	# Besen und Wischeimer lehnen daneben, Plakate an der Hallenseite
	k.stelle(Vector3.ZERO)
	k.rohr(Vector3(-4.25, 0, 8.55), Vector3(-4.08, 1.5, 8.65), 0.015, Color("#a8804a"), 5)
	k.quader(Vector3(-4.27, 0, 8.55), Vector3(0.1, 0.12, 0.34), Color("#8a3a2a"), 0.01)
	k.stelle(Vector3(0, 0, 7.23), 180)
	k.plakat(Vector2(1.9, 0.62), Vector2(0.5, 0.7), Color("#2f8a8c"), Color("#f0e0c0"), 3, 3)
	k.plakat(Vector2(2.65, 0.85), Vector2(0.62, 0.86), Color("#c23a4a"), Color("#f0d080"), 1, -4)
	k.plakat(Vector2(3.4, 0.95), Vector2(0.6, 0.84), Color("#d8d0b8"), Color("#3a2a5a"), 5, 2)
	k.stelle(Vector3.ZERO)


## Gusseiserne Stütze, an jeder hängt etwas anderes
static func _stuetze(k: Kulisse, o: Vector2) -> void:
	var p := Vector3(o.x, 0, o.y)
	var eisen := Color("#3f3a48")
	k.drehteil(p, [[0.0, 0.17], [0.08, 0.17], [0.12, 0.12], [0.3, 0.1], [0.34, 0.125], [0.38, 0.1], [2.95, 0.085], [3.0, 0.12], [3.06, 0.1], [3.2, 0.16], [3.3, 0.17]], eisen, 10)
	var art := absi(hash(o)) % 4
	k.stelle(p, fposmod(o.x * 37.0, 4.0) * 90.0)
	match art:
		0:
			k.plakat(Vector2(0, 1.62), Vector2(0.4, 0.56), Color("#c23a4a"), Color("#f0e0c0"), absi(int(o.x)) % 6, 3)
		1:
			# Aschenbecher aus einer Konserve
			k.drehteil(Vector3(0, 1.0, 0.17), [[0.0, 0.055], [0.12, 0.06], [0.12, 0.05], [0.09, 0.05]], Color("#a8b0b8"), 8)
			k.quader(Vector3(0, 1.05, 0.1), Vector3(0.2, 0.03, 0.03), eisen)
			for i in 5:
				k.rohr(Vector3(0.02 * i - 0.04, 1.1, 0.17), Vector3(0.03 * i - 0.06, 1.16, 0.19), 0.006, Color("#e8dcc8"), 4)
		2:
			k.quader(Vector3(0, 1.78, 0.12), Vector3(0.03, 0.03, 0.12), MESSING)
			ClubKulisse._jacke(k, Vector3(0, 1.78, 0.14), Color("#3a4a6a"))
		_:
			_zettel(k, Vector2(0, 1.5), Vector2(0.24, 0.32), -6)
			k.feld(Vector2(0.02, 1.2), Vector2(0.16, 0.1), 0.12, Color("#e0a83a"), 12)
	k.stelle(Vector3.ZERO)


## Was oben steht und liegt: Regie, Bank, Lümmelecke mit Mietvertrag, Kisten
static func _empore_moebel(k: Kulisse) -> void:
	var y := OBEN
	# Regieplatz: Hocker, Kabel, Kündigung am Geländer, Spickzettel an der Wand
	k.stelle(Vector3(-13.6, y, -8.1))
	k.drehteil(Vector3(0.3, 0, 0), [[0.0, 0.2], [0.03, 0.2], [0.05, 0.03], [0.6, 0.03], [0.62, 0.19], [0.68, 0.19]], SCHWARZ.lightened(0.1), 9)
	for i in 5:
		k.kabel(Vector3(-0.6 + i * 0.3, 0.015, -0.9), Vector3(-1.1 + i * 0.12, 0.015, 1.4 + i * 0.3), 0.0, [SCHWARZ, Color("#8a3a2a"), Color("#2f4a7a")][i % 3], 0.014)
	k.stelle(Vector3(-14.84, y, -8.6), 90)
	for i in 6:
		_zettel(k, Vector2(-0.8 + (i % 3) * 0.42, 1.9 - (i / 3) * 0.42), Vector2(0.24, 0.32), k.zufall.randf_range(-8, 8), Color("#e6dfcc") if i != 4 else Color("#f0c84a"))
	k.rahmen(Vector2(0.75, 1.75), Vector2(0.42, 0.55), MESSING, Color("#3a5a6a"), 5)
	# Bank an der Westwand, davor zwei runde Tische
	k.stelle(Vector3(-14.55, y, -3.6), 90)
	k.quader(Vector3(0, 0.1, 0), Vector3(4.6, 0.34, 0.5), DUNKELHOLZ.lightened(0.06), 0.02)
	for i in 6:
		k.quader(Vector3(-1.92 + i * 0.768, 0.42, 0.02), Vector3(0.75, 0.12, 0.52), k.schwanke(Color("#8a2f3c"), 0.12), 0.04)
		k.quader(Vector3(-1.92 + i * 0.768, 0.54, -0.2), Vector3(0.75, 0.55, 0.12), k.schwanke(Color("#8a2f3c"), 0.12), 0.05)
	k.stelle(Vector3.ZERO)
	for z: float in [2.4, 5.6]:
		k.drehteil(Vector3(-14.3, y, z), [[0.0, 0.2], [0.03, 0.2], [0.05, 0.04], [0.72, 0.04], [0.74, 0.34], [0.78, 0.34]], DUNKELHOLZ.lightened(0.05), 10)
		k.gelage(Vector3(-14.3, y + 0.78, z), Vector2(0.45, 0.45), 6)
	# Seilzug zur Bar: Galgen mit Rolle, Seil und Eimer
	k.quader(Vector3(-12.45, y, -4), Vector3(0.09, 2.2, 0.09), HOLZ)
	balken(k, Vector3(-12.45, y + 2.15, -4), Vector3(-11.35, y + 2.15, -4), Vector2(0.08, 0.1), HOLZ)
	balken(k, Vector3(-12.45, y + 1.6, -4), Vector3(-11.9, y + 2.1, -4), Vector2(0.05, 0.06), HOLZ)
	k.stelle(Vector3(-11.45, y + 2.0, -4.03))
	k.drehteil(Vector3(0, 0, 0), [[0.0, 0.03], [0.01, 0.1], [0.05, 0.1], [0.06, 0.03]], STAHL, 10, Basis(Vector3.RIGHT, PI / 2.0))
	k.stelle(Vector3.ZERO)
	k.rohr(Vector3(-11.55, y + 2.0, -4), Vector3(-12.3, y + 1.15, -4), 0.012, Color("#c8b48a"), 4)
	# Lümmelecke: Perser, Stehlampen, Kiste als Nachttisch, Topfpflanze, Wäscheleine
	k.stelle(Vector3(-4, y, 10.7))
	for r: Array in [[4.6, 2.3, Color("#5a2230"), 0.013], [4.3, 2.05, Color("#c89a4a"), 0.0145], [4.1, 1.85, Color("#3a4a6a"), 0.016], [2.8, 1.1, Color("#8a3a44"), 0.0175]]:
		k.matte(Vector3(0, r[3], 0), Vector2(r[0], r[1]), r[2])
	for p: Array in [[Vector3(-1.75, 0, 0.75), Color("#c8803a")], [Vector3(1.9, 0, -0.1), Color("#3a6a7a")], [Vector3(1.75, 0, 0.55), Color("#a83a5a")]]:
		k.drehteil(p[0], [[0.0, 0.26], [0.09, 0.34], [0.18, 0.26]], p[1], 8)
	k.quader(Vector3(1.45, 0, 0.95), Vector3(0.45, 0.42, 0.36), Color("#8a5a34"), 0.02)
	k.becher(Vector3(1.38, 0.42, 0.95), Color("#c8d4d6"))
	k.rohr(Vector3(1.36, 0.46, 0.95), Vector3(1.42, 0.62, 0.99), 0.008, Color("#3a8ac0"), 4)
	k.quader(Vector3(1.55, 0.42, 0.92), Vector3(0.14, 0.11, 0.07), Color("#22202a"), 0.01)
	k.stoff = "hell"
	k.quader(Vector3(1.55, 0.45, 0.88), Vector3(0.11, 0.05, 0.005), Color("#ff4a3a"))
	k.stoff = "matt"
	k.pflanze(Vector3(2.35, 0, 0.95), 0.8)
	for x: float in [-2.9, 3.0]:
		k.drehteil(Vector3(x, 0, 0.9), [[0.0, 0.17], [0.03, 0.17], [0.05, 0.018], [1.5, 0.018]], MESSING.darkened(0.2), 9)
		k.stoff = "hell"
		k.drehteil(Vector3(x, 1.46, 0.9), [[0.0, 0.24], [0.3, 0.14]], Color("#ffb868"), 10)
		k.stoff = "matt"
	k.kabel(Vector3(-2.9, 2.3, 1.05), Vector3(3.0, 2.3, 1.05), 0.12, Color("#d8d0c0"), 0.008)
	for i in 5:
		var x := -2.2 + i * 1.05
		if i % 2 == 0:
			k.quader(Vector3(x, 1.72, 1.04), Vector3(0.38, 0.5, 0.02), k.schwanke([Color("#d8c8b0"), Color("#4a6a8a"), Color("#a84a3a")][i / 2], 0.1), 0.01, k.zufall.randf_range(-6, 6))
		else:
			for s: float in [-0.07, 0.07]:
				k.quader(Vector3(x + s, 1.95, 1.04), Vector3(0.08, 0.28, 0.02), Color("#c8c8c0"), 0.01)
	k.stelle(Vector3(-4, y, 11.8), 180)
	_zettel(k, Vector2(0.9, 1.35), Vector2(0.3, 0.42), 3)
	k.plakat(Vector2(-0.2, 1.55), Vector2(0.7, 0.96), Color("#6a4aa0"), Color("#f0d080"), 4, -4)
	k.plakat(Vector2(-1.6, 1.5), Vector2(0.6, 0.84), Color("#2f8a8c"), Color("#f0e0c0"), 2, 5)
	# Weiter östlich: Kisten der Lichttechnik, Barhocker, gestapelte Stühle, Schild zum Notausgang
	k.stelle(Vector3.ZERO)
	ClubKulisse._flightcase(k, Vector3(3.6, y, 11.4), Vector3(1.2, 0.8, 0.7))
	ClubKulisse._flightcase(k, Vector3(3.5, y + 0.8, 11.45), Vector3(0.8, 0.5, 0.55), 9, Color("#3a4a5a"))
	k.gelage(Vector3(4.0, y + 0.8, 11.3), Vector2(0.3, 0.4), 4)
	for i in 3:
		k.stelle(Vector3(11.2, y + i * 0.12, 11.5 - i * 0.04), 180)
		k.quader(Vector3(0, 0.44, 0), Vector3(0.42, 0.04, 0.42), Color("#a8503a"), 0.02)
		k.quader(Vector3(0, 0.5, -0.2), Vector3(0.42, 0.42, 0.04), Color("#a8503a"), 0.02)
		if i == 0:
			for s: float in [-1.0, 1.0]:
				for t: float in [-1.0, 1.0]:
					k.rohr(Vector3(s * 0.18, 0, t * 0.18), Vector3(s * 0.18, 0.44, t * 0.18), 0.014, STAHL, 5)
	k.stelle(Vector3.ZERO)
	for x: float in [7.1, 8.9]:
		k.drehteil(Vector3(x, y, 11.0), [[0.0, 0.18], [0.03, 0.18], [0.05, 0.03], [0.68, 0.03], [0.7, 0.18], [0.77, 0.18]], Color("#8a2f34"), 9)
	k.stelle(Vector3(14.84, y, 10), -90)
	k.quader(Vector3(0, 2.32, 0.05), Vector3(0.62, 0.24, 0.08), STAHL)
	k.stoff = "hell"
	k.feld(Vector2(0, 2.44), Vector2(0.56, 0.18), 0.1, Color("#3fd07a"))
	k.stoff = "matt"
	k.feld(Vector2(0.1, 2.44), Vector2(0.2, 0.05), 0.103, Color("#eafff0"))
	k.feld(Vector2(-0.12, 2.44), Vector2(0.07, 0.13), 0.103, Color("#eafff0"), 12)


# --- Kühlraum -------------------------------------------------------------------

static func _paneele(k: Kulisse, a: float, e: float, hoch: float, loecher := []) -> void:
	var x := a
	while x < e - 0.05:
		var b := minf(1.0, e - x)
		var frei := loecher.filter(func(l: Array) -> bool: return x + b > l[0] - l[1] / 2.0 and x < l[0] + l[1] / 2.0)
		if frei.is_empty():
			k.quader(Vector3(x + b / 2.0, 0.0, 0.02), Vector3(b - 0.03, hoch, 0.05), k.schwanke(BLECH, 0.06), 0.012)
			k.quader(Vector3(x, 0.0, 0.05), Vector3(0.05, hoch, 0.03), BLECH.lightened(0.12))
		else:
			var l: Array = frei[0]
			for s: Array in [[x, l[0] - l[1] / 2.0], [l[0] + l[1] / 2.0, x + b]]:
				if s[1] - s[0] > 0.05:
					k.quader(Vector3((s[0] + s[1]) / 2.0, 0.0, 0.02), Vector3(s[1] - s[0], hoch, 0.05), BLECH, 0.01)
			k.quader(Vector3(x + b / 2.0, l[2], 0.02), Vector3(b - 0.03, hoch - l[2], 0.05), BLECH, 0.01)
		x += b


static func _fass(k: Kulisse, o: Vector3, ton := Color("#8a93a0")) -> void:
	k.drehteil(o, [[0.0, 0.24], [0.05, 0.27], [0.18, 0.27], [0.2, 0.295], [0.24, 0.27], [0.4, 0.27], [0.42, 0.295], [0.46, 0.27], [0.62, 0.27], [0.67, 0.24]], k.schwanke(ton, 0.08), 10)
	k.drehteil(o + Vector3.UP * 0.67, [[0.0, 0.06], [0.05, 0.05]], ton.darkened(0.4), 7)


static func _kuehl(k: Kulisse) -> void:
	k.stelle(Vector3.ZERO)
	k.aus(Kulisse.LEDER, func() -> void: k.fliesen(Rect2(-22.85, -10.85, 7.7, 7.7), 0.006, Color("#6d8088"), 0.5, Color("#5d7078"), 0.02))
	for p: Vector3 in [Vector3(-20.5, 0.012, -8.4), Vector3(-17.3, 0.012, -9.2), Vector3(-17.6, 0.012, -4.6)]:
		k.lache(p, k.zufall.randf_range(0.4, 0.8), Color("#8fb4c0"), 11)
	k.lache(Vector3(-20.6, 0.013, -3.9), 0.5, Color("#6a2a2c"), 10)
	k.stelle(Vector3(-22.85, 0, -7), 90)
	_paneele(k, -3.85, 3.85, 2.9)
	k.stelle(Vector3(-15.15, 0, -7), -90)
	_paneele(k, -3.85, 3.85, 2.9, [[-2.0, 1.6, 2.2]])
	k.stelle(Vector3(-19, 0, -10.85))
	_paneele(k, -3.85, 3.85, 2.9)
	# Kältemaschine mit Reif und Eiszapfen
	k.quader(Vector3(0.2, 2.1, 0.32), Vector3(1.9, 0.62, 0.6), Color("#c4d0d6"), 0.03)
	for i in 2:
		k.drehteil(Vector3(-0.28 + i * 0.96, 2.41, 0.6), [[0.0, 0.26], [0.03, 0.26]], Color("#2c343c"), 12, Basis(Vector3.RIGHT, PI / 2.0))
		for j in 4:
			k.feld(Vector2(-0.28 + i * 0.96, 2.41), Vector2(0.46, 0.05), 0.64, Color("#7a8a94"), j * 45.0)
	for i in 14:
		k.drehteil(Vector3(-0.68 + i * 0.135, 2.1 - k.zufall.randf_range(0.08, 0.34), 0.45 + (i % 2) * 0.08), [[0.0, 0.004], [0.36, 0.022]], Color("#d8f0fa"), 5)
	_zettel(k, Vector2(-1.9, 1.7), Vector2(0.34, 0.44), 3)
	k.stelle(Vector3(-19, 0, -3.15), 180)
	_paneele(k, -3.85, 3.85, 2.9, [[-2.0, 1.2, 2.2]])
	_zettel(k, Vector2(-0.7, 1.6), Vector2(0.5, 0.36), -3, Color("#f0c84a"))
	k.stelle(Vector3.ZERO)
	# Fassreihe an der Westwand in zwei Lagen, eins ist angestochen und tropft
	for i in 8:
		_fass(k, Vector3(-22.45, 0, -8.55 + i * 0.66))
	for i in 7:
		_fass(k, Vector3(-22.48, 0.72, -8.2 + i * 0.66), Color("#7a8a98") if i != 3 else Color("#a88a4a"))
	k.rohr(Vector3(-22.16, 0.95, -6.25), Vector3(-22.05, 0.9, -6.25), 0.02, MESSING, 6)
	k.lache(Vector3(-21.8, 0.014, -6.2), 0.36, Color("#b88a3a"), 9)
	# Regal: Käse, Gurken, Eier, Grillfleisch, ein vergessener Schuh
	for x: float in [-19.55, -18.85]:
		for z: float in [-8.35, -6.6, -4.85]:
			k.quader(Vector3(x, 0, z), Vector3(0.05, 2.15, 0.05), STAHL.lightened(0.2))
	for y: float in [0.25, 0.85, 1.45, 2.05]:
		k.quader(Vector3(-19.2, y, -6.6), Vector3(0.76, 0.04, 3.6), STAHL.lightened(0.12))
		var z := -8.15
		while z < -5.0:
			var art := k.zufall.randi() % 5
			var o := Vector3(-19.2 + k.zufall.randf_range(-0.08, 0.08), y + 0.04, z)
			match art:
				0: k.drehteil(o, [[0.0, 0.17], [0.03, 0.18], [0.12, 0.18], [0.15, 0.17]], k.schwanke(Color("#d8a83a"), 0.12), 10)
				1:
					for i in 3:
						k.drehteil(o + Vector3(-0.2 + i * 0.2, 0, 0), [[0.0, 0.07], [0.2, 0.075], [0.22, 0.05], [0.26, 0.055]], [Color("#5a7a3a"), Color("#8a4a5a"), Color("#a88a3a")][i], 8)
				2: k.quader(o, Vector3(0.55, 0.3, 0.38), k.schwanke(Color("#a88254"), 0.1), 0.01, k.zufall.randf_range(-5, 5))
				3:
					k.quader(o, Vector3(0.5, 0.05, 0.36), Color("#d8dce0"), 0.01)
					for i in 6:
						k.quader(o + Vector3(-0.16 + (i % 3) * 0.16, 0.05, -0.08 + (i / 3) * 0.16), Vector3(0.13, 0.03, 0.12), k.schwanke(Color("#b04a44"), 0.14), 0.01)
				_: k.quader(o, Vector3(0.5, 0.18, 0.34), k.schwanke(Color("#5a7a9a"), 0.1), 0.02)
			z += 0.48
	k.quader(Vector3(-19.1, 2.09, -5.2), Vector3(0.14, 0.09, 0.32), Color("#7a3a2a"), 0.03, 24)
	# Würste und Schinken an der Stange
	k.rohr(Vector3(-17.3, 2.72, -10.6), Vector3(-17.3, 2.72, -5.0), 0.025, STAHL.lightened(0.2), 6)
	for i in 11:
		var z := -8.0 + i * 0.27
		k.rohr(Vector3(-17.3, 2.72, z), Vector3(-17.3, 2.5, z), 0.006, Color("#c8b48a"), 3)
		if i % 4 == 1:
			k.drehteil(Vector3(-17.3, 2.0, z), [[0.0, 0.05], [0.12, 0.14], [0.3, 0.12], [0.5, 0.04]], k.schwanke(Color("#a85a44"), 0.1), 9)
		else:
			k.drehteil(Vector3(-17.3, 2.12, z), [[0.0, 0.015], [0.03, 0.035], [0.36, 0.035], [0.4, 0.015]], k.schwanke(Color("#8a3a30"), 0.16), 6)
	# Kisten neben der Tür, Paletten hinten in der Ecke
	for i in 9:
		ClubKulisse._kasten(k, Vector3(-15.75 + ((i / 3) % 2) * 0.02, (i % 3) * 0.29, -6.6 + (i / 3) * 0.62), KASTENFARBEN[(i * 5 + i / 3) % 4])
	for i in 6:
		ClubKulisse._kasten(k, Vector3(-16.18, (i % 3) * 0.29, -6.3 + (i / 3) * 0.7), KASTENFARBEN[(i * 3) % 4])
	for y: float in [0.0, 0.14]:
		for i in 5:
			k.quader(Vector3(-21.4, y + 0.08, -10.7 + i * 0.16), Vector3(1.9, 0.025, 0.12), k.schwanke(Color("#a87a4a"), 0.12))
	for i in 5:
		k.quader(Vector3(-22.0 + (i % 3) * 0.6, 0.26 + (i / 3) * 0.32, -10.4), Vector3(0.52, 0.3, 0.5), k.schwanke(Color("#b08a5a"), 0.12), 0.015, k.zufall.randf_range(-8, 8))
	# Decke mit Reif, Streifenvorhang in der Tür zur Bar, zwei Röhren
	k.viereck(Vector3(-22.9, 2.92, -10.9), Vector3(-15.1, 2.92, -10.9), Vector3(-15.1, 2.92, -3.1), Vector3(-22.9, 2.92, -3.1), Color("#7f929c"))
	for i in 6:
		k.quader(Vector3(-15.0, 0.12, -9.66 + i * 0.27), Vector3(0.02, 2.05, 0.22 if i != 3 else 0.12), Color("#a8c4cc"), 0.0, k.zufall.randf_range(-14, 14))
	_roehre(k, Vector3(-20.8, 2.84, -7), false, Color("#d0f2ff"))
	_roehre(k, Vector3(-17.9, 2.84, -8.6), true, Color("#d0f2ff"))


# --- Leergut ------------------------------------------------------------------------

static func _leergut(k: Kulisse) -> void:
	k.stelle(Vector3.ZERO)
	k.aus(Kulisse.PUTZ, func() -> void: k.fliesen(Rect2(-18.85, -2.85, 3.7, 8.7), 0.006, Color("#57565a"), 1.2, Color("#4e4d52"), 0.0))
	for p: Vector3 in [Vector3(-16.9, 0.012, 0.8), Vector3(-17.2, 0.012, 4.2), Vector3(-16.6, 0.012, -1.7)]:
		k.lache(p, k.zufall.randf_range(0.3, 0.6), Color("#5a4428"), 10)
	k.muell(Rect2(-17.8, -2.6, 1.8, 8.2), 60, 0.012)
	for w: Array in [[Vector3(-18.85, 0, 1.5), 90.0, -4.35, 4.35, []], [Vector3(-15.15, 0, 1.5), -90.0, -4.35, 4.35, [3.1, 1.4, 2.2]], [Vector3(-17, 0, 5.85), 180.0, -1.85, 1.85, []], [Vector3(-17, 0, -2.85), 0.0, -1.85, 1.85, [0.0, 1.2, 2.2]]]:
		k.stelle(w[0], w[1])
		var l: Array = w[4]
		if l.is_empty():
			k.mauer(Vector2(w[2], 0), Vector2(w[3], 2.9), Color("#77706a"), Vector2(0.5, 0.24), 0.97)
		else:
			k.mauer(Vector2(w[2], 0), Vector2(l[0] - l[1] / 2.0 - 0.1, 2.9), Color("#77706a"), Vector2(0.5, 0.24), 0.97)
			k.mauer(Vector2(l[0] + l[1] / 2.0 + 0.1, 0), Vector2(w[3], 2.9), Color("#77706a"), Vector2(0.5, 0.24), 0.97)
			k.mauer(Vector2(l[0] - l[1] / 2.0 - 0.1, l[2] + 0.12), Vector2(l[0] + l[1] / 2.0 + 0.1, 2.9), Color("#77706a"), Vector2(0.5, 0.24), 0.97)
			ClubKulisse._tuerrahmen(k, l[0], l[1], l[2])
	# Strichliste: Pfand als Rente. Fünferblöcke, hinten immer krakeliger
	k.stelle(Vector3(-15.13, 0, 1.5), -90)
	for r in 4:
		for b in 5:
			var o := Vector2(-1.35 + b * 0.36, 2.02 - r * 0.24)
			for i in 4:
				k.feld(o + Vector2(i * 0.055, 0), Vector2(0.014, 0.16), 0.04, Color("#e8e4d8"), k.zufall.randf_range(-6, 6) * (1.0 + r * 0.8))
			if r * 5 + b < 17:
				k.feld(o + Vector2(0.08, 0), Vector2(0.25, 0.014), 0.042, Color("#e8e4d8"), 34)
	k.stelle(Vector3.ZERO)
	# Türme aus Kästen: hohe Wand links, halbhohe Reihe rechts, Ecke am Ende
	for i in 6:
		for r in 2:
			var hoch := [7, 6, 7, 5, 6, 4][i] as int
			for y in hoch:
				_kasten_grob(k, Vector3(-18.6 + r * 0.42, y * 0.29, -1.35 + i * 0.58 + (y % 2) * 0.02), KASTENFARBEN[(i * 3 + y / 2 + r) % 4], y == hoch - 1)
	for i in 6:
		for y in [5, 4, 5, 3, 4, 2][i] as int:
			_kasten_grob(k, Vector3(-15.6 + (y % 2) * 0.03, y * 0.29, 0.35 + i * 0.4), KASTENFARBEN[(i + y) % 4], y >= [4, 3, 4, 2, 3, 1][i])
	for i in 6:
		for y in [4, 3, 2, 4, 4, 1][i] as int:
			_kasten_grob(k, Vector3(-18.55 + (i % 3) * 0.46, y * 0.29, 4.4 + (i / 3) * 0.5), KASTENFARBEN[(i * 2 + y) % 4], true)
	# Ein Turm lehnt bedenklich, daneben ein Sackkarren
	k.stelle(Vector3(-16.0, 0, 3.4))
	k.rohr(Vector3(-0.1, 0.1, 0), Vector3(0.35, 1.3, 0), 0.018, Color("#c23a2a"), 5)
	k.rohr(Vector3(-0.1, 0.1, 0.34), Vector3(0.35, 1.3, 0.34), 0.018, Color("#c23a2a"), 5)
	for i in 3:
		k.rohr(Vector3(0.05 + i * 0.13, 0.5 + i * 0.34, 0), Vector3(0.05 + i * 0.13, 0.5 + i * 0.34, 0.34), 0.014, Color("#c23a2a"), 4)
	for z: float in [-0.06, 0.4]:
		k.drehteil(Vector3(0.02, 0.12, z), [[0.0, 0.12], [0.05, 0.12]], SCHWARZ, 10, Basis(Vector3.RIGHT, PI / 2.0))
	k.quader(Vector3(-0.2, 0.02, 0.17), Vector3(0.24, 0.02, 0.36), STAHL)
	k.stelle(Vector3.ZERO)
	k.viereck(Vector3(-18.9, 2.92, -2.9), Vector3(-15.1, 2.92, -2.9), Vector3(-15.1, 2.92, 5.9), Vector3(-18.9, 2.92, 5.9), Color("#2c2622"))
	for x: float in [-18.3, -16.0]:
		k.rohr(Vector3(x, 2.75, -2.8), Vector3(x, 2.75, 5.8), 0.05, Color("#8a5a3a"), 7)
	_birne(k, Vector3(-17, 2.35, 1.6), 2.92)


## Kasten für große Stapel: Flaschenhälse nur, wo man sie sieht
static func _kasten_grob(k: Kulisse, o: Vector3, ton: Color, offen: bool) -> void:
	k.quader(o, Vector3(0.41, 0.27, 0.36), k.schwanke(ton, 0.1), 0.012)
	k.quader(o + Vector3(0.207, 0.1, 0), Vector3(0.008, 0.09, 0.2), ton.lightened(0.5))
	k.quader(o + Vector3(-0.207, 0.1, 0), Vector3(0.008, 0.09, 0.2), ton.lightened(0.5))
	if offen:
		for i in 9:
			k.quader(o + Vector3(-0.13 + (i % 3) * 0.13, 0.26, -0.11 + (i / 3) * 0.11), Vector3(0.035, 0.09, 0.035), Color("#5a3018"))


# --- Spielecke -----------------------------------------------------------------------

static func _spiel(k: Kulisse) -> void:
	k.stelle(Vector3.ZERO)
	# Teppichboden mit Muster aus den Neunzigern
	k.matte(Vector3(-5.5, 0.006, 16), Vector2(8.7, 7.7), Color("#4a2f4a"))
	for i in 60:
		var p := Vector3(k.zufall.randf_range(-9.6, -1.4), 0.009, k.zufall.randf_range(12.4, 19.6))
		k.matte(p, Vector2(k.zufall.randf_range(0.1, 0.5), 0.06), [Color("#c8843a"), Color("#3a8a8a"), Color("#a83a6a")][i % 3], k.zufall.randf() * 180.0)
	for i in 12:
		k.lache(Vector3(k.zufall.randf_range(-9.2, -1.8), 0.011, k.zufall.randf_range(12.6, 18.4)), k.zufall.randf_range(0.12, 0.3), Color("#2f1e2c"), 9)
	k.muell(Rect2(-9.4, 12.4, 8.0, 6.0), 60, 0.013, [Rect2(-6.2, 14.6, 2.4, 2.6)] as Array[Rect2])
	var waende := [[Vector3(-9.85, 0, 16), 90.0, -3.85, 3.85], [Vector3(-1.15, 0, 16), -90.0, -3.85, 3.85], [Vector3(-5.5, 0, 19.85), 180.0, -4.35, 4.35]]
	for w: Array in waende:
		k.stelle(w[0], w[1])
		k.taefelung(w[2], w[3], 1.05, HOLZ.darkened(0.1))
		k.mauer(Vector2(w[2], 1.14), Vector2(w[3], 3.4), Color("#5f7a66"), Vector2(0.6, 0.24), 0.985)
	var toene := [Color("#c23a4a"), Color("#2f8a8c"), Color("#d99a2f"), Color("#6a4aa0"), Color("#d8d0b8"), Color("#3f6aa0")]
	# Westwand: Automat steht bei z 17, daneben Dartscheibe mit Löchern in der Wand
	k.stelle(Vector3(-9.85, 0, 16), 90)
	for r: Array in [[0.3, SCHWARZ], [0.25, Color("#d8cfb4")], [0.19, Color("#3f7a4a")], [0.15, Color("#d8cfb4")], [0.06, Color("#c23a2a")]]:
		k.drehteil(Vector3(1.6, 1.75, 0.05), [[0.0, r[0]], [0.08 + (0.3 - r[0]) * 0.03, r[0]]], r[1], 14, Basis(Vector3.RIGHT, PI / 2.0))
	for i in 13:
		k.klecks(Vector2(1.6 + k.zufall.randf_range(-0.8, 0.8), 1.75 + k.zufall.randf_range(-0.6, 0.6)), Vector2(0.014, 0.014), 0.045, SCHWARZ, 5)
	for i in 3:
		var p := Vector3(1.6 + [0.12, -0.42, 0.7][i], 1.75 + [0.09, 0.3, -0.5][i], 0.06)
		k.rohr(p, p + Vector3(0.02, 0.02, 0.16), 0.006, [Color("#c23a2a"), Color("#2f5a8a"), Color("#c23a2a")][i], 4)
	k.stelle(Vector3(-9.8, 0, 16), 90)
	k.plakat(Vector2(-2.6, 2.1), Vector2(0.8, 1.1), toene[0], toene[4], 0, -4)
	k.plakat(Vector2(3.1, 2.2), Vector2(0.8, 1.1), toene[3], Color("#f0d080"), 5, 4)
	k.neon([Vector2(-1.9, 2.95), Vector2(-1.4, 3.15), Vector2(-0.9, 2.95), Vector2(-0.4, 3.15), Vector2(0.1, 2.95)], 0.08, Color("#6ab0ff"))
	# Ostwand: Pokale im Regal, Tabelle
	k.stelle(Vector3(-1.15, 0, 16), -90)
	k.quader(Vector3(0.6, 1.7, 0.14), Vector3(2.0, 0.05, 0.26), HOLZ.lightened(0.1), 0.01)
	for i in 6:
		var h := [0.34, 0.24, 0.42, 0.2, 0.3, 0.26][i] as float
		k.drehteil(Vector3(-0.2 + i * 0.32, 1.75, 0.14), [[0.0, 0.06], [0.04, 0.06], [0.06, 0.015], [h * 0.45, 0.015], [h * 0.6, 0.06], [h, 0.075]], MESSING if i != 3 else Color("#a8b0b8"), 8)
	k.quader(Vector3(-1.9, 1.35, 0.03), Vector3(1.0, 1.3, 0.04), Color("#28382e"), 0.01)
	for i in 6:
		k.feld(Vector2(-2.0 + k.zufall.randf_range(-0.05, 0.05), 2.45 - i * 0.18), Vector2(k.zufall.randf_range(0.4, 0.7), 0.03), 0.062, Color("#e8e4d8"), k.zufall.randf_range(-2, 2))
	k.stelle(Vector3(-1.2, 0, 16), -90)
	k.plakat(Vector2(2.7, 2.15), Vector2(0.8, 1.1), toene[1], Color("#f0e0c0"), 1, 3)
	# Südwand: Merch-Stand. Shirts auf der Stange, Stapel, Strichliste, Kasse mit Spinnweben
	k.stelle(Vector3(-5, 0, 19.84), 180)
	k.rohr(Vector3(-1.7, 2.25, 0.22), Vector3(1.7, 2.25, 0.22), 0.02, STAHL, 6)
	for i in 9:
		var x := -1.6 + i * 0.4
		var ton: Color = [Color("#e84a9a"), Color("#2a2430"), Color("#e8e0d0")][i % 3]
		k.quader(Vector3(x, 1.55, 0.22), Vector3(0.36, 0.62, 0.05), k.schwanke(ton, 0.05), 0.02, k.zufall.randf_range(-20, 20))
		for s: float in [-1.0, 1.0]:
			k.quader(Vector3(x + s * 0.2, 1.93, 0.22), Vector3(0.13, 0.2, 0.05), ton.darkened(0.08), 0.02)
		k.klecks(Vector2(x, 1.92), Vector2(0.09, 0.09), 0.26, Color("#ffd060") if i % 3 != 0 else Color("#2a2430"), 7)
	k.quader(Vector3(2.7, 1.3, 0.03), Vector3(0.8, 1.0, 0.04), Color("#28382e"), 0.01)
	k.feld(Vector2(2.7, 2.1), Vector2(0.56, 0.05), 0.062, Color("#e8e4d8"))
	k.klecks(Vector2(2.7, 1.72), Vector2(0.17, 0.2), 0.062, Color("#e8e4d8"), 12)
	k.klecks(Vector2(2.7, 1.72), Vector2(0.13, 0.16), 0.066, Color("#28382e"), 12)
	# Ausrangierte Sessel in der Nordwestecke, davor ein Kistentisch
	k.stelle(Vector3(-9.2, 0, 13.6), 90)
	for x: float in [-0.48, 0.48]:
		k.quader(Vector3(x, 0.06, 0.02), Vector3(0.88, 0.34, 0.8), Color("#6a4a2a"), 0.05)
		k.quader(Vector3(x, 0.38, 0.06), Vector3(0.6, 0.12, 0.66), Color("#8a6a3a"), 0.04)
		k.quader(Vector3(x, 0.4, -0.32), Vector3(0.86, 0.5, 0.18), Color("#6a4a2a"), 0.06)
	# Lampe über dem Kicker, Decke
	k.stelle(Vector3.ZERO)
	for x: float in [-5.6, -4.4]:
		k.rohr(Vector3(x, 2.3, 16), Vector3(x, 3.42, 16), 0.012, SCHWARZ, 4)
	k.quader(Vector3(-5, 2.18, 16), Vector3(1.7, 0.16, 0.42), Color("#2f6a44"), 0.05)
	k.stoff = "hell"
	k.quader(Vector3(-5, 2.15, 16), Vector3(1.5, 0.03, 0.3), Color("#c8ffb8"))
	k.stoff = "matt"
	k.viereck(Vector3(-9.9, 3.41, 12.1), Vector3(-1.1, 3.41, 12.1), Vector3(-1.1, 3.41, 19.9), Vector3(-9.9, 3.41, 19.9), Color("#221c28"))
	for i in 5:
		k.quader(Vector3(-5.5, 3.26, 12.9 + i * 1.6), Vector3(8.7, 0.15, 0.14), DUNKELHOLZ)
	k.lichterkette(Vector3(-9.8, 3.1, 12.4), Vector3(-1.2, 3.1, 12.4), 0.3, BUNT, 0.4)


## Verkaufstisch mit Shirts und Kasse, fällt als Ganzes um
static func _merch(k: Kulisse) -> void:
	k.stelle(Vector3.ZERO, 180)
	for i in 8:
		k.quader(Vector3(-1.4 + i * 0.4, 0.0, 0.26), Vector3(0.38, 0.95, 0.04), k.schwanke(Color("#6a3a4a"), 0.12), 0.01)
	k.quader(Vector3(0, 0.95, 0), Vector3(3.3, 0.06, 0.68), Color("#8f5a34"), 0.015)
	for i in 5:
		var x := -1.35 + i * 0.52
		for j in 4 + i % 3:
			k.quader(Vector3(x, 1.01 + j * 0.045, 0.02), Vector3(0.4, 0.04, 0.34), k.schwanke([Color("#e84a9a"), Color("#2a2430"), Color("#e8e0d0")][i % 3], 0.05), 0.012, k.zufall.randf_range(-3, 3))
	k.quader(Vector3(1.3, 1.01, -0.05), Vector3(0.34, 0.2, 0.3), Color("#a8303a"), 0.02)


static func _lichtpult(k: Kulisse) -> void:
	# Bedient wird von Westen, die Schräge zeigt nach −x
	k.quader(Vector3(0.05, 0, 0), Vector3(0.5, 0.86, 1.6), Color("#2a2832"), 0.03)
	for z: float in [-0.5, 0.0, 0.5]:
		k.quader(Vector3(-0.21, 0.12, z), Vector3(0.03, 0.6, 0.42), Color("#34323e"), 0.01)
	k.stelle(Vector3(-0.02, 0.86, 0), -90, 0)
	k.quader(Vector3(0, 0, 0), Vector3(1.7, 0.09, 0.6), Color("#3a3844"), 0.02)
	for i in 14:
		k.quader(Vector3(-0.72 + i * 0.11, 0.09, 0.2), Vector3(0.02, 0.006, 0.13), Color("#121218"))
		k.quader(Vector3(-0.72 + i * 0.11, 0.093, 0.15 + (i * 7 % 5) * 0.022), Vector3(0.045, 0.02, 0.025), Color("#d8d4c8"), 0.004)
	for i in 3:
		var ton: Color = [Color("#ff4a3a"), Color("#ffc040"), Color("#4ac8ff")][i]
		var x := -0.55 + i * 0.55
		k.quader(Vector3(x, 0.09, -0.02), Vector3(0.2, 0.012, 0.16), Color("#1a1a22"), 0.004)
		k.rohr(Vector3(x, 0.09, -0.02), Vector3(x, 0.24, 0.03), 0.014, STAHL.lightened(0.2), 6)
		k.kugel(Vector3(x, 0.26, 0.035), 0.032, ton, 7)
		k.stoff = "hell"
		k.quader(Vector3(x, 0.09, -0.16), Vector3(0.05, 0.02, 0.05), ton)
		k.stoff = "matt"
	k.becher(Vector3(0.72, 0.09, -0.16), Color("#c4262c"), true)


static func _kicker(k: Kulisse) -> void:
	for x: float in [-0.6, 0.6]:
		for z: float in [-0.3, 0.3]:
			k.quader(Vector3(x, 0, z), Vector3(0.1, 0.7, 0.1), DUNKELHOLZ.lightened(0.05), 0.015)
	for s: float in [-1.0, 1.0]:
		k.quader(Vector3(0, 0.62, s * 0.37), Vector3(1.5, 0.32, 0.05), Color("#7a2f34"), 0.015)
		k.quader(Vector3(s * 0.725, 0.62, 0), Vector3(0.05, 0.32, 0.74), Color("#7a2f34"), 0.015)
		k.quader(Vector3(0, 0.94, s * 0.37), Vector3(1.54, 0.025, 0.09), HOLZ.lightened(0.15))
		k.quader(Vector3(s * 0.695, 0.72, 0), Vector3(0.02, 0.1, 0.22), SCHWARZ)
	k.quader(Vector3(0, 0.66, 0), Vector3(1.42, 0.05, 0.7), Color("#2f7a44"))
	k.quader(Vector3(0, 0.711, 0), Vector3(0.012, 0.002, 0.68), Color("#e8f0e8"))
	for i in 8:
		var x := -0.6 + i * 0.171
		var rot := i in [0, 1, 3, 5]
		k.rohr(Vector3(x, 0.86, -0.62), Vector3(x, 0.86, 0.62), 0.009, STAHL.lightened(0.3), 5)
		var griff := -0.6 if rot else 0.6
		k.rohr(Vector3(x, 0.86, griff - 0.06), Vector3(x, 0.86, griff + 0.06), 0.02, SCHWARZ, 6)
		var zahl := [1, 2, 3, 5, 5, 3, 2, 1][i] as int
		for j in zahl:
			var z := (j - (zahl - 1) / 2.0) * (0.13 if zahl == 5 else 0.21)
			k.quader(Vector3(x, 0.745, z), Vector3(0.03, 0.13, 0.045), Color("#c23a2a") if rot else Color("#2f5a9a"), 0.008)
			k.kugel(Vector3(x, 0.895, z), 0.02, Color("#d8a884"), 5)
	k.kugel(Vector3(0.24, 0.728, 0.1), 0.017, Color("#f4efe0"), 6)
	k.becher(Vector3(0.7, 0.965, 0.34))


static func _automat(k: Kulisse) -> void:
	# Vorn ist +x, der Automat steht an der Westwand
	k.quader(Vector3(0, 0.06, 0), Vector3(0.72, 1.84, 0.92), Color("#a82f34"), 0.02)
	for z: float in [-0.36, 0.36]:
		k.quader(Vector3(0.2, 0, z), Vector3(0.08, 0.06, 0.08), SCHWARZ)
		k.quader(Vector3(-0.2, 0, z), Vector3(0.08, 0.06, 0.08), SCHWARZ)
	k.quader(Vector3(0.345, 0.55, -0.12), Vector3(0.04, 1.2, 0.6), SCHWARZ)
	k.stoff = "hell"
	k.quader(Vector3(0.36, 1.78, 0), Vector3(0.02, 0.1, 0.84), Color("#8fd0ff"))
	k.quader(Vector3(0.366, 0.58, -0.435), Vector3(0.012, 1.14, 0.03), Color("#8fd0ff"))
	k.stoff = "matt"
	for r in 4:
		k.quader(Vector3(0.36, 0.68 + r * 0.27, -0.12), Vector3(0.05, 0.015, 0.56), STAHL)
		for i in 4:
			if (r * 3 + i * 5) % 7 == 0:
				continue
			k.quader(Vector3(0.372, 0.695 + r * 0.27, -0.33 + i * 0.14), Vector3(0.03, 0.18, 0.11), [Color("#e0b040"), Color("#c23a2a"), Color("#3f7a4a"), Color("#d8d0b8"), Color("#6a4aa0")][(r * 2 + i) % 5], 0.01)
	k.quader(Vector3(0.36, 0.2, -0.12), Vector3(0.03, 0.22, 0.56), SCHWARZ.lightened(0.05), 0.01)
	for i in 9:
		k.quader(Vector3(0.365, 1.05 + (i / 3) * 0.075, 0.24 + (i % 3) * 0.075), Vector3(0.02, 0.055, 0.055), Color("#d8d0c0"), 0.005)
	k.quader(Vector3(0.365, 0.86, 0.31), Vector3(0.02, 0.08, 0.05), STAHL.lightened(0.3))
	# Beulen von früheren Kunden
	k.stelle(Vector3(0.362, 0, 0), 90)
	k.klecks(Vector2(-0.28, 0.62), Vector2(0.11, 0.09), 0.004, Color("#7a2226"), 8)
	k.klecks(Vector2(0.1, 0.44), Vector2(0.08, 0.06), 0.004, Color("#7a2226"), 7)
	k.stelle(Vector3.ZERO)


# --- Gasse --------------------------------------------------------------------------------

static func _asphalt(k: Kulisse, r: Rect2) -> void:
	# Beton. Als Lack spiegelt der Boden flach betrachtet das helle Band in großen weißen Zacken.
	k.aus(Kulisse.PUTZ, func() -> void: k.fliesen(r, 0.006, Color("#4d4c55"), 1.3, Color("#484750"), 0.0))
	for i in int(r.get_area() / 9.0):
		var p := Vector3(k.zufall.randf_range(r.position.x + 0.5, r.end.x - 0.5), 0.01, k.zufall.randf_range(r.position.y + 0.5, r.end.y - 0.5))
		k.lache(p, k.zufall.randf_range(0.2, 0.7), Color("#3c3b44") if i % 3 else Color("#5b5a66"), 9)
	k.muell(r.grow(-0.4), int(r.get_area() * 0.75), 0.014)


static func _gasse(k: Kulisse) -> void:
	k.stelle(Vector3.ZERO)
	_asphalt(k, Rect2(9.15, 12.15, 8.7, 7.7))
	# Klowand im Westen mit Tür, Hallenwand im Norden, Mauern zur Straße
	k.stelle(Vector3(9.15, 0, 16), 90)
	k.mauer(Vector2(-3.85, 0), Vector2(-1.5, 3.1), Color("#7f8a84"), Vector2(0.6, 0.24), 0.96)
	k.mauer(Vector2(-0.1, 0), Vector2(3.85, 3.1), Color("#7f8a84"), Vector2(0.6, 0.24), 0.96)
	k.mauer(Vector2(-1.5, 2.3), Vector2(-0.1, 3.1), Color("#7f8a84"), Vector2(0.6, 0.24), 0.96)
	ClubKulisse._tuerrahmen(k, -0.8, 1.2, 2.2)
	k.quader(Vector3(0, 3.1, -0.1), Vector3(7.8, 0.14, 0.4), Color("#5a5c62"), 0.02)
	# Lüfter der Klos mit grünlicher Schliere
	k.quader(Vector3(1.6, 1.9, 0.18), Vector3(0.9, 0.9, 0.34), STAHL, 0.03)
	for i in 6:
		k.feld(Vector2(1.6, 2.06 + i * 0.115), Vector2(0.72, 0.05), 0.36, Color("#26242c"))
	k.schliere(Vector2(1.45, 1.9), 0.09, 1.3, 0.02, Color("#6a7a4a"))
	k.stelle(Vector3(12, 0, 12.15))
	k.mauer(Vector2(-2.85, 0), Vector2(3.6, 5.6), ZIEGEL.darkened(0.2), Vector2(0.62, 0.2), 0.96)
	k.rohr(Vector3(-2.4, 0, 0.12), Vector3(-2.4, 5.6, 0.12), 0.07, STAHL.darkened(0.2), 8)
	for f: Array in [[Vector2(1.6, 2.4), Color("#2fa8a0")], [Vector2(2.3, 2.25), Color("#e05a8a")], [Vector2(0.9, 2.2), Color("#e0a83a")]]:
		k.klecks(f[0], Vector2(0.62, 0.5), 0.045, f[1].darkened(0.55), 9)
		k.klecks(f[0], Vector2(0.52, 0.41), 0.049, f[1], 9)
		k.schliere(f[0] + Vector2(0.15, -0.3), 0.03, 0.6, 0.049, f[1])
	k.stelle(Vector3(17.85, 0, 16), -90)
	_hofmauer(k, -3.85, 3.85)
	k.stelle(Vector3(13.5, 0, 19.85), 180)
	_hofmauer(k, -4.35, -0.95)
	_hofmauer(k, 1.95, 4.35)
	# Tor aus Gitterstäben mit Wellblech und Kette
	for x: float in [-0.95, 1.95]:
		k.quader(Vector3(x, 0, 0), Vector3(0.24, 3.3, 0.3), Color("#5a5c62"), 0.03)
	k.quader(Vector3(0.5, 2.62, -0.05), Vector3(2.7, 0.08, 0.06), STAHL.darkened(0.3))
	k.quader(Vector3(0.5, 0.12, -0.05), Vector3(2.7, 0.08, 0.06), STAHL.darkened(0.3))
	for i in 17:
		k.quader(Vector3(-0.78 + i * 0.16, 0.1, -0.05), Vector3(0.03, 2.62 + (i % 2) * 0.1, 0.03), STAHL.darkened(0.3))
	for i in 9:
		k.kugel(Vector3(0.2 + i * 0.075, 1.2 - sin(i * 0.39) * 0.16, 0.03 + (i % 2) * 0.02), 0.032, STAHL.lightened(0.25), 5)
	k.quader(Vector3(0.52, 0.94, 0.04), Vector3(0.12, 0.14, 0.06), MESSING, 0.015)
	# Container mit Säcken, zwei Mülltonnen, Paletten
	k.stelle(Vector3(11.4, 0, 13.0))
	k.quader(Vector3(0, 0.12, 0), Vector3(2.5, 1.12, 1.24), Color("#2f6a54"), 0.05)
	for i in 6:
		k.quader(Vector3(-1.05 + i * 0.42, 0.2, 0.62), Vector3(0.07, 0.94, 0.05), Color("#28584a"))
	k.quader(Vector3(0, 1.24, 0), Vector3(2.6, 0.06, 1.34), Color("#28584a"), 0.02)
	k.quader(Vector3(-0.6, 1.5, -0.55), Vector3(1.25, 0.05, 1.2), Color("#28584a"), 0.02)
	for i in 7:
		k.kugel(Vector3(-0.9 + i * 0.32, 1.38 + (i % 2) * 0.1, k.zufall.randf_range(-0.3, 0.35)), k.zufall.randf_range(0.2, 0.3), k.schwanke(Color("#2a2a33") if i % 3 else Color("#c8c0b0"), 0.1), 7)
	for i in 6:
		k.drehteil(Vector3([1.7, 2.1, 1.85, -1.75, 2.45, 1.5][i], 0, [0.3, 0.05, 0.75, 0.2, 0.5, 1.0][i]), [[0.0, 0.2], [0.12, 0.3], [0.34, 0.26], [0.46, 0.07], [0.54, 0.1]], k.schwanke(Color("#2c2c36"), 0.1), 8)
	k.stelle(Vector3(9.55, 0, 18.7))
	for z: float in [-0.32, 0.32]:
		k.quader(Vector3(0, 0.08, z), Vector3(0.6, 0.98, 0.56), Color("#3f4a54") if z < 0.0 else Color("#8a6a2a"), 0.03)
		k.quader(Vector3(0, 1.06, z), Vector3(0.66, 0.08, 0.6), Color("#343c46") if z < 0.0 else Color("#74581f"), 0.02)
	k.stelle(Vector3(17.4, 0, 15.4), 90)
	for i in 5:
		for j in 5:
			k.quader(Vector3(0, i * 0.145 + 0.09, -0.35 + j * 0.17), Vector3(1.6, 0.025, 0.13), k.schwanke(Color("#a87a4a"), 0.14))
		for x: float in [-0.7, 0.0, 0.7]:
			k.quader(Vector3(x, i * 0.145, 0), Vector3(0.1, 0.09, 0.8), Color("#7a5632"))
	# Klappstuhl mit Aussicht: Blick auf den Lüfter, daneben ein Eimer voller Kippen
	k.stelle(Vector3(16.8, 0, 18.4), -60)
	for s: float in [-1.0, 1.0]:
		k.rohr(Vector3(s * 0.26, 0, 0.3), Vector3(s * 0.26, 0.95, -0.34), 0.014, STAHL.lightened(0.2), 5)
		k.rohr(Vector3(s * 0.23, 0, -0.32), Vector3(s * 0.23, 0.46, 0.26), 0.014, STAHL.lightened(0.2), 5)
	for i in 5:
		k.quader(Vector3(0, 0.44, -0.18 + i * 0.1), Vector3(0.5, 0.02, 0.09), [Color("#c8d0d4"), Color("#3f7ab0")][i % 2])
		k.quader(Vector3(0, 0.56 + i * 0.09, -0.2 - i * 0.035), Vector3(0.5, 0.08, 0.02), [Color("#c8d0d4"), Color("#3f7ab0")][i % 2])
	k.drehteil(Vector3(0.62, 0, 0.1), [[0.0, 0.1], [0.2, 0.13], [0.2, 0.11], [0.15, 0.1]], Color("#c8a02e"), 9)
	# Natriumlampe am Mast, Wäscheleine voller Handtücher quer herüber
	k.stelle(Vector3.ZERO)
	k.drehteil(Vector3(14.9, 0, 19.55), [[0.0, 0.12], [0.3, 0.09], [3.7, 0.06]], Color("#4a4c54"), 8)
	k.rohr(Vector3(14.9, 3.65, 19.55), Vector3(14.3, 3.8, 19.2), 0.04, Color("#4a4c54"), 6)
	k.quader(Vector3(14.2, 3.68, 19.15), Vector3(0.36, 0.12, 0.22), Color("#4a4c54"), 0.02)
	k.stoff = "hell"
	k.quader(Vector3(14.2, 3.64, 19.15), Vector3(0.28, 0.045, 0.16), Color("#ffb84a"))
	k.stoff = "matt"
	k.kabel(Vector3(9.3, 2.95, 15.0), Vector3(17.7, 3.05, 13.4), 0.4, Color("#d8d0c0"), 0.012)


# --- Raucherhof ------------------------------------------------------------------------------

## Um die Feuertonne bleibt Platz zum Kämpfen, darum liegt hier alles flach: Himmel und Hölle aus Kreide, ein Gully, ein
## aufgemaltes Spielfeld, das keiner mehr zu Ende spielt, und Teppiche für die, die nicht mehr stehen
static func _hofmitte(k: Kulisse) -> void:
	var kreide := Color("#d8d4cc")
	# Kiesbett um die Feuertonne, damit die Funken nichts anstecken. In der Mitte ist es verrußt
	var kies := Color("#77695a")
	PlatzBoden.fleck(k, FEUER + Vector3(0, 0.0125, 0), 2.5, kies, Color("#4d4c55"), 14)
	PlatzBoden.fleck(k, FEUER + Vector3(0, 0.0145, 0), 0.9, Color("#2a2422"), kies, 11)
	for i in 90:
		var w := k.zufall.randf() * TAU
		var o := FEUER + Vector3(cos(w), 0, sin(w)) * k.zufall.randf_range(0.6, 2.35)
		var g := k.zufall.randf_range(0.03, 0.075)
		k.drehteil(o + Vector3(0, 0.012, 0), [[0.0, g], [g * 0.55, g * 0.6]], k.schwanke(kies.lightened(0.12), 0.3), 5)
	k.stelle(Vector3(19.4, 0, -2.9), 8)
	for i in 8:
		var doppelt := i in [2, 5]
		for s: float in ([-0.36, 0.36] if doppelt else [0.0]):
			var m := Vector3(s, 0.019, i * 0.72)
			for r: Array in [[Vector3(0, 0, -0.34), Vector2(0.7, 0.035)], [Vector3(0, 0, 0.34), Vector2(0.7, 0.035)], [Vector3(-0.34, 0, 0), Vector2(0.035, 0.7)], [Vector3(0.34, 0, 0), Vector2(0.035, 0.7)]]:
				k.matte(m + r[0], r[1], k.schwanke(kreide, 0.1), k.zufall.randf_range(-2, 2))
			k.matte(m + Vector3(0, 0.001, 0), Vector2(0.05, 0.3), [Color("#e87aa8"), Color("#7ac8d8"), Color("#e8c860")][i % 3], k.zufall.randf_range(-30, 30))
	k.flasche(Vector3(0.1, 0.0, 6.0), 0.3, 0.04, Color("#3a6a34"), Color("#e0d4b0"), 8)
	k.stelle(Vector3(24.9, 0, 2.3), -22)
	for r: Array in [[2.7, 1.9, Color("#5a2230")], [2.5, 1.7, Color("#b8883a")], [2.35, 1.55, Color("#2f4a5a")], [1.3, 0.8, Color("#8a3a44")]]:
		k.matte(Vector3(0, 0.018 + (2.7 - r[0]) * 0.004, 0), Vector2(r[0], r[1]), r[2])
	for i in 9:
		k.lache(Vector3(k.zufall.randf_range(-1.1, 1.1), 0.028, k.zufall.randf_range(-0.7, 0.7)), k.zufall.randf_range(0.06, 0.18), Color("#241c22"), 8)
	k.stelle(Vector3(21.9, 0, -3.4))
	k.drehteil(Vector3(0, 0.008, 0), [[0.0, 0.4], [0.014, 0.4], [0.014, 0.36], [0.01, 0.36]], Color("#6a6c74"), 14)
	for i in 5:
		k.matte(Vector3(0, 0.022, -0.22 + i * 0.11), Vector2(0.5 - absf(i - 2) * 0.09, 0.05), Color("#26252c"))
	k.stelle(Vector3.ZERO)
	for p: Vector3 in [Vector3(22.6, 0.0175, 3.1), Vector3(25.8, 0.0175, -3.0), Vector3(20.3, 0.0175, 3.4)]:
		k.lache(p, k.zufall.randf_range(0.7, 1.1), Color("#2c3448"), 12)
	# Pappe und ein vergessener Schuh, wo jemand ausgerutscht ist
	k.matte(Vector3(22.4, 0.019, 0.4), Vector2(0.9, 0.6), Color("#a8845a"), 33)
	k.matte(Vector3(22.9, 0.021, 0.7), Vector2(0.7, 0.45), Color("#96744c"), -12)
	k.quader(Vector3(23.1, 0.0, 0.2), Vector3(0.11, 0.08, 0.28), Color("#d8d4c8"), 0.03, 50)


static func _hof(k: Kulisse) -> void:
	k.stelle(Vector3.ZERO)
	_asphalt(k, Rect2(15.15, -6.85, 13.7, 18.7))
	k.muell(Rect2(15.6, 4.6, 12.6, 6.8), 70, 0.016)
	for i in 80:
		var p := Vector3(k.zufall.randf_range(15.6, 28.6), 0.017, k.zufall.randf_range(-6.4, 11.4))
		var w := k.zufall.randf() * TAU
		k.rohr(p, p + Vector3(cos(w), 0, sin(w)) * 0.05, 0.005, Color("#e8dcc8"), 3)
	_hofmitte(k)
	# Mauern: Nord, Süd (offen zur Gasse), Ost
	k.stelle(Vector3(22, 0, -6.85))
	_hofmauer(k, -6.85, 6.85)
	# Vor die Steine, die bis zu 4 cm vorstehen
	k.stelle(Vector3(22, 0, -6.8))
	for i in 5:
		k.plakat(Vector2(-5.2 + i * 0.95, 1.75 + (i % 2) * 0.12), Vector2(0.8, 1.1), [Color("#c23a4a"), Color("#d99a2f"), Color("#2f8a8c"), Color("#d8d0b8"), Color("#6a4aa0")][i], [Color("#f0d080"), Color("#3a2a5a"), Color("#f0e8d8"), Color("#a02a34"), Color("#f0e0c0")][i], i + 1, k.zufall.randf_range(-6, 6))
	k.stelle(Vector3(23.5, 0, 11.85), 180)
	_hofmauer(k, -5.35, 5.35)
	k.stelle(Vector3(28.85, 0, 2.5), -90)
	_hofmauer(k, -9.35, 9.35)
	for f: Array in [[Vector2(-1.4, 1.5), Color("#2fa8a0")], [Vector2(-0.7, 1.35), Color("#e05a8a")], [Vector2(-2.0, 1.3), Color("#e0a83a")], [Vector2(4.7, 1.45), Color("#6a5ac0")], [Vector2(5.3, 1.6), Color("#e0703a")]]:
		k.klecks(f[0], Vector2(0.62, 0.5), 0.045, f[1].darkened(0.55), 9)
		k.klecks(f[0], Vector2(0.52, 0.41), 0.049, f[1], 9)
		k.klecks(f[0] + Vector2(-0.12, 0.12), Vector2(0.2, 0.12), 0.053, f[1].lightened(0.4), 7)
		k.schliere(f[0] + Vector2(0.15, -0.3), 0.03, 0.6, 0.049, f[1])
	# Efeu über der Mauerkrone
	for w: Array in [[Vector3(22, 0, -6.78), 0.0, [2.6, 4.4, 5.6]], [Vector3(23.5, 0, 11.78), 180.0, [-3.9, 0.6, 3.4]], [Vector3(28.78, 0, 2.5), -90.0, [-8.4, 1.6, 8.0]]]:
		k.stelle(w[0], w[1])
		for x: float in w[2]:
			for r in 4:
				var o := Vector2(x + k.zufall.randf_range(-0.5, 0.5), 3.2)
				for i in 9:
					var p := o + Vector2(k.zufall.randf_range(-0.14, 0.14), -k.zufall.randf_range(0.12, 0.24))
					k.feld((o + p) / 2.0, Vector2(o.distance_to(p), 0.014), 0.05, Color("#4a3a24"), rad_to_deg((p - o).angle()))
					for b in 3:
						k.klecks(p + Vector2(k.zufall.randf_range(-0.13, 0.13), k.zufall.randf_range(-0.08, 0.08)), Vector2(0.085, 0.07), 0.055 + b * 0.008, k.schwanke(Color("#4c7038"), 0.3), 5)
					o = p


## Die Seite der Halle mit Außentreppe und Lichterketten, von drinnen ist sie nicht zu sehen
static func _hofhaus(k: Kulisse) -> void:
	# Hallenwand mit Tür unten und Stahltür oben, beleuchtete Fenster der Empore
	k.stelle(Vector3(15.15, 0, 0), 90)
	var wand := ZIEGEL.darkened(0.15)
	k.mauer(Vector2(-11.85, 0), Vector2(-1.1, 3.7), wand, Vector2(0.62, 0.2), 0.95)
	k.mauer(Vector2(1.1, 0), Vector2(11.85, 3.7), wand, Vector2(0.62, 0.2), 0.95)
	k.mauer(Vector2(-1.1, 2.6), Vector2(1.1, 3.7), wand, Vector2(0.62, 0.2), 0.95)
	k.mauer(Vector2(-9.2, 3.7), Vector2(11.85, 7.0), wand.darkened(0.1), Vector2(0.62, 0.2), 0.94)
	k.mauer(Vector2(-10.8, 6.1), Vector2(-9.2, 7.0), wand.darkened(0.1), Vector2(0.62, 0.2), 0.94)
	k.mauer(Vector2(-11.85, 3.7), Vector2(-10.8, 7.0), wand.darkened(0.1), Vector2(0.62, 0.2), 0.94)
	k.quader(Vector3(0, 7.0, 0.0), Vector3(24.0, 0.18, 0.5), Color("#4a4248"), 0.03)
	ClubKulisse._tuerrahmen(k, 0.0, 1.8, 2.4)
	for s: float in [-0.66, 0.66]:
		k.quader(Vector3(-10.0 + s, OBEN, 0.05), Vector3(0.12, 2.3, 0.12), STAHL.darkened(0.2), 0.02)
	for x: float in [-6.2, -3.4, 3.2, 6.0]:
		k.quader(Vector3(x, 4.5, 0.03), Vector3(1.5, 1.4, 0.08), Color("#3a2a26"), 0.02)
		k.stoff = "hell"
		k.feld(Vector2(x, 5.2), Vector2(1.3, 1.2), 0.075, Color("#c8743a") if x < 0.0 else Color("#8a4a9a"))
		k.stoff = "matt"
		k.quader(Vector3(x, 4.6, 0.08), Vector3(0.05, 1.2, 0.04), Color("#3a2a26"))
		k.quader(Vector3(x, 4.42, 0.1), Vector3(1.65, 0.08, 0.26), Color("#8a7a6a"), 0.015)
	# Klimagerät mit Rostfahne und Abluftrohr
	k.quader(Vector3(3.4, 3.1, 0.24), Vector3(0.95, 0.62, 0.44), Color("#a4a8b0"), 0.03)
	for i in 5:
		k.feld(Vector2(3.3, 3.26 + i * 0.075), Vector2(0.55, 0.03), 0.465, Color("#2c2e36"))
	k.schliere(Vector2(3.6, 3.08), 0.05, 1.1, 0.045, Color("#7a4a2a"))
	k.rohr(Vector3(1.8, 2.9, 0.2), Vector3(1.8, 6.9, 0.2), 0.16, STAHL, 9)
	k.rohr(Vector3(1.8, 2.95, 0.2), Vector3(1.8, 2.8, 0.55), 0.16, STAHL, 9)
	# Außentreppe
	k.stelle(Vector3.ZERO)
	var eisen := Color("#6a5550")
	stufen(k, Vector3(16, 0, 2.2), Vector3(16, OBEN, 8.4), 1.5, STAHL, true)
	k.aus(Kulisse.STANDARD, func() -> void: k.fliesen(ClubAnbauten.PODEST.grow(-0.02), OBEN + 0.006, STAHL.darkened(0.1), 0.5, STAHL.darkened(0.25), 0.0))
	for g: Array in ClubAnbauten.kanten_hof():
		gelaender(k, g[0], g[1], eisen)
	for p: Vector3 in [Vector3(16.9, 0, 11.2), Vector3(16.9, 0, 8.5)]:
		k.quader(p, Vector3(0.14, OBEN - 0.2, 0.14), eisen)
	balken(k, Vector3(16.9, OBEN - 0.35, 8.5), Vector3(16.9, 1.6, 11.1), Vector2(0.05, 0.06), eisen)
	# Lichterketten in zwei Höhen von der Hallenwand zur Mauer, Wimpel zwischen den Tischen
	for i in 6:
		k.lichterkette(Vector3(15.25, 5.6 - (i % 2) * 0.7, -5.6 + i * 3.0), Vector3(28.8, 3.35, -5.0 + i * 3.0 + (0.8 if i % 2 else -0.5)), 0.7, WARM if i % 2 == 0 else BUNT, 0.5)
	ClubKulisse._wimpel(k, Vector3(17.2, 4.6, 8.8), Vector3(28.8, 3.4, 5.2))


static func _hof_moebel(k: Kulisse) -> void:
	# Feuertonne
	k.stelle(FEUER)
	k.drehteil(Vector3.ZERO, [[0.0, 0.29], [0.28, 0.3], [0.3, 0.32], [0.32, 0.3], [0.58, 0.3], [0.6, 0.32], [0.62, 0.3], [0.88, 0.3]], Color("#6a4632"), 11)
	k.stoff = "hell"
	k.drehteil(Vector3(0, 0.84, 0), [[0.0, 0.26], [0.05, 0.27]], Color("#ff7a2a"), 9)
	for i in 6:
		k.quader(Vector3(k.zufall.randf_range(-0.12, 0.12), 0.3, 0.29 * (1 if i % 2 else -1) + (0.02 if i % 2 else -0.02)), Vector3(0.05, 0.06, 0.02), Color("#ff9a3a"))
	k.stoff = "matt"
	for i in 5:
		balken(k, Vector3(-0.15 + i * 0.08, 0.7, 0.05), Vector3(-0.35 + i * 0.17, 1.12 + (i % 2) * 0.1, -0.12 + i * 0.06), Vector2(0.05, 0.05), k.schwanke(Color("#5a3a24"), 0.2))
	# Darum herum sitzt man auf Stammstücken und einer Kiste
	for i in 4:
		var w: float = [0.55, 1.95, 3.6, 5.1][i]
		k.drehteil(Vector3(sin(w) * 1.5, 0, cos(w) * 1.5), [[0.0, 0.2], [0.05, 0.22], [0.36, 0.2], [0.4, 0.19]], k.schwanke(Color("#6a4a30"), 0.12), 9)
		k.drehteil(Vector3(sin(w) * 1.5, 0.4, cos(w) * 1.5), [[0.0, 0.17], [0.006, 0.17], [0.006, 0.09]], Color("#b88a58"), 9)
	for i in 3:
		balken(k, Vector3(0.75 + i * 0.03, 0.05 + (i / 2) * 0.09, -1.1 + (i % 2) * 0.12), Vector3(1.35, 0.05 + (i / 2) * 0.09, -0.75 + (i % 2) * 0.12), Vector2(0.09, 0.08), k.schwanke(Color("#7a5232"), 0.15))
	_fahrrad(k, Vector3(20.9, 0.1, 4.4), 28.0, true)
	# Heizpilz
	k.stelle(Vector3(19.2, 0, 9.9))
	k.drehteil(Vector3.ZERO, [[0.0, 0.26], [0.55, 0.24], [0.6, 0.05], [1.95, 0.04], [2.0, 0.14]], STAHL.lightened(0.12), 9)
	k.stoff = "hell"
	k.drehteil(Vector3(0, 2.0, 0), [[0.0, 0.13], [0.28, 0.16]], Color("#ff6a2a"), 9)
	k.stoff = "matt"
	k.drehteil(Vector3(0, 2.28, 0), [[0.0, 0.62], [0.03, 0.62], [0.16, 0.08]], STAHL.lightened(0.2), 12)
	# Palettenbar: Tresen aus Fässern und Brett, dahinter Kästen
	k.stelle(Vector3(24.5, 0, -6.3))
	for x: float in [-0.95, 0.95]:
		k.drehteil(Vector3(x, 0, 0), [[0.0, 0.24], [0.08, 0.27], [0.45, 0.31], [0.82, 0.27], [0.9, 0.24]], k.schwanke(Color("#7a5232"), 0.1), 11)
		for y: float in [0.14, 0.7]:
			k.drehteil(Vector3(x, y, 0), [[0.0, 0.295], [0.05, 0.3]], Color("#4a4650"), 11)
	for i in 3:
		k.quader(Vector3(0, 0.9, -0.19 + i * 0.19), Vector3(2.7, 0.045, 0.17), k.schwanke(Color("#9a6a40"), 0.12), 0.008)
	k.gelage(Vector3(0, 0.945, 0), Vector2(2.3, 0.4), 12)
	# Ecke bei der Tür: Reifen, Bretter
	k.stelle(Vector3(16.2, 0, -6.2))
	for i in 3:
		k.drehteil(Vector3(0.5 + 0.04 * (i % 2), i * 0.19, 0), [[0.0, 0.22], [0.02, 0.34], [0.16, 0.34], [0.18, 0.22], [0.09, 0.18]], Color("#26242c"), 13)
	for i in 4:
		k.rohr(Vector3(-0.45 + i * 0.1, 0, 0.1), Vector3(-0.5 + i * 0.13, 1.9 - i * 0.2, -0.52), 0.035, k.schwanke(Color("#8a6040"), 0.2), 4)
	# Kästen und Kisten in der Südostecke, Pflanzkübel, Fahrrad an der Mauer
	k.stelle(Vector3.ZERO)
	for i in 9:
		ClubKulisse._kasten(k, Vector3(26.6 + (i / 3) * 0.5, (i % 3) * 0.3, 11.2), KASTENFARBEN[(i * 5) % 4])
	ClubKulisse._flightcase(k, Vector3(28.0, 0, 10.6), Vector3(0.9, 0.9, 0.8), 14, Color("#5a2a34"))
	k.pflanze(Vector3(28.3, 0, -6.3), 1.4)
	k.pflanze(Vector3(28.4, 0, 6.9), 1.1, Color("#3f5a6a"))
	k.pflanze(Vector3(18.6, 0, 11.4), 1.3, Color("#8a6a3a"), Color("#6a6a34"))
	_fahrrad(k, Vector3(24.6, 0, 11.55), 180.0, false)


## Was im Hof auf Augenhöhe hängt und steht: Zeltdach über der Palettenbar, zwei Schirme, Grill, Stehlampe und die
## Leine mit allem, was auf der Tanzfläche liegen blieb.
static func _hof_leben(k: Kulisse) -> void:
	var rot := Color("#b03a3a")
	var creme := Color("#e0d0a8")
	k.stelle(ZELT)
	for x: float in [-1.6, 1.6]:
		for z: float in [-0.55, 1.25]:
			k.rohr(Vector3(x, 0, z), Vector3(x, 2.35, z), 0.03, STAHL.lightened(0.25), 6)
	var spitze := Vector3(0, 3.05, 0.35)
	var ecken := [Vector3(-1.75, 2.35, -0.7), Vector3(1.75, 2.35, -0.7), Vector3(1.75, 2.35, 1.4), Vector3(-1.75, 2.35, 1.4)]
	for s in 4:
		var a: Vector3 = ecken[s]
		var b: Vector3 = ecken[(s + 1) % 4]
		var n := 8 if s % 2 == 0 else 5
		for i in n:
			var p := a.lerp(b, float(i) / n)
			var q := a.lerp(b, float(i + 1) / n)
			var ton := k.schwanke(rot if i % 2 else creme, 0.06)
			k.dreieck(p, spitze, q, ton)
			k.dreieck(q, spitze, p, ton.darkened(0.25))
			# Zackenrand
			var m := (p + q) / 2.0 + Vector3.DOWN * 0.26
			for t: Array in [[p, q, m], [q, p, m]]:
				k.dreieck(t[0], t[1], t[2], ton)
	k.lichterkette(Vector3(-1.6, 2.28, 1.3), Vector3(1.6, 2.28, 1.3), 0.18, WARM, 0.25)
	for i in 5:
		k.flasche(Vector3(-1.1 + i * 0.32, 0.95, -0.02), 0.3 - (i % 3) * 0.03, 0.04, [Color("#3a6a34"), Color("#6a3a1a"), Color("#c8b890")][i % 3], Color("#e0d4b0"), 7)
	# Schirme am Kopfende der Biertische, einer hat schon einen Sturm hinter sich
	for i in 2:
		k.stelle(SCHIRME[i], 20.0 * i, 0.0, 4.0 if i else 0.0)
		k.drehteil(Vector3.ZERO, [[0.0, 0.28], [0.09, 0.26], [0.12, 0.05]], Color("#4a4c54"), 10)
		k.rohr(Vector3(0, 0.1, 0), Vector3(0, 2.62, 0), 0.026, Color("#c8c0b0"), 6)
		var farbe: Color = [Color("#c8902f"), Color("#2f6a5a")][i]
		for s in 8:
			var a := TAU * s / 8.0
			var b := TAU * (s + 1) / 8.0
			var p := Vector3(sin(a) * 1.45, 2.12, cos(a) * 1.45)
			var q := Vector3(sin(b) * 1.45, 2.12, cos(b) * 1.45)
			var ton := k.schwanke(farbe if s % 2 else creme, 0.06)
			var o := Vector3(0, 2.6, 0)
			k.dreieck(p, o, q, ton)
			k.dreieck(q, o, p, ton.darkened(0.3))
			k.viereck(p, q, q + Vector3.DOWN * 0.16, p + Vector3.DOWN * 0.16, ton)
			k.viereck(q, p, p + Vector3.DOWN * 0.16, q + Vector3.DOWN * 0.16, ton)
	# Kugelgrill mit dem, was einmal Würste waren
	k.stelle(GRILL)
	for i in 3:
		var w := TAU * i / 3.0
		k.rohr(Vector3(sin(w) * 0.3, 0, cos(w) * 0.3), Vector3(sin(w) * 0.17, 0.62, cos(w) * 0.17), 0.018, STAHL, 5)
	k.drehteil(Vector3(0, 0.55, 0), [[0.0, 0.08], [0.06, 0.22], [0.2, 0.31], [0.26, 0.32]], Color("#3a2c30"), 12)
	k.stoff = "hell"
	k.drehteil(Vector3(0, 0.76, 0), [[0.0, 0.28], [0.02, 0.27]], Color("#ff6a2a"), 10)
	k.stoff = "matt"
	for i in 9:
		var x := -0.26 + i * 0.065
		k.rohr(Vector3(x, 0.82, -sqrt(0.09 - x * x)), Vector3(x, 0.82, sqrt(0.09 - x * x)), 0.006, STAHL.lightened(0.2), 3)
	for i in 5:
		k.rohr(Vector3(-0.17 + i * 0.08, 0.845, -0.1 + (i % 2) * 0.05), Vector3(-0.15 + i * 0.08, 0.845, 0.08 + (i % 2) * 0.05), 0.022, k.schwanke([Color("#8a4a2a"), Color("#2a1c1a")][i % 2], 0.12), 6)
	k.drehteil(Vector3(0.62, 0, 0.1), [[0.0, 0.2], [0.5, 0.2], [0.52, 0.22], [0.55, 0.22]], Color("#7a5232"), 8)
	k.teller(Vector3(0.62, 0.55, 0.1), 0.14)
	k.flasche(Vector3(0.74, 0.55, 0.2), 0.2, 0.035, Color("#c4262c"), Color("#f0e0c0"), 7)
	# Stehlampe aus dem Wohnzimmer, das Kabel führt ins Nichts
	k.stelle(STEHLAMPE)
	k.drehteil(Vector3.ZERO, [[0.0, 0.17], [0.04, 0.16], [0.06, 0.03]], MESSING, 10)
	k.rohr(Vector3(0, 0.05, 0), Vector3(0.03, 1.5, 0), 0.016, MESSING, 6)
	k.stoff = "hell"
	k.drehteil(Vector3(0.03, 1.42, 0), [[0.0, 0.25], [0.3, 0.15]], Color("#ffcf8a"), 10)
	k.stoff = "matt"
	k.drehteil(Vector3(0.03, 1.4, 0), [[0.0, 0.262], [0.03, 0.262]], rot, 10)
	_leine(k)


## Vom Zelt zum Haken neben der Tür
static func _leine(k: Kulisse) -> void:
	k.stelle(Vector3.ZERO)
	var a := ZELT + Vector3(-1.6, 2.32, 1.25)
	var b := Vector3(15.3, 2.75, -4.9)
	var vor := a
	for i in range(1, 13):
		var p := a.lerp(b, i / 12.0) + Vector3.DOWN * sin(PI * i / 12.0) * 0.32
		k.rohr(vor, p, 0.008, Color("#d8d0c0"), 3)
		vor = p
	var laengs := rad_to_deg(atan2(-(b - a).z, (b - a).x))
	for i in 7:
		var s := (i + 0.8) / 8.0
		var p := a.lerp(b, s) + Vector3.DOWN * (sin(PI * s) * 0.32)
		k.stelle(p, laengs + k.zufall.randf_range(-6, 6), 0.0, k.zufall.randf_range(-5, 5))
		var ton: Color = [Color("#3f7a8a"), Color("#e8e0d4"), Color("#c84a6a"), Color("#d8a83a"), Color("#e8e0d4"), Color("#5a4a8a"), Color("#4a7a4a")][i]
		match i % 3:
			0:
				# T-Shirt, an den Schultern aufgehängt
				k.quader(Vector3(0, -0.66, 0), Vector3(0.44, 0.62, 0.05), ton, 0.02)
				for x: float in [-1.0, 1.0]:
					k.quader(Vector3(x * 0.29, -0.3, 0), Vector3(0.18, 0.24, 0.05), ton.darkened(0.08), 0.02)
				k.quader(Vector3(0, -0.42, 0.028), Vector3(0.16, 0.16, 0.01), ton.lightened(0.4))
			1:
				# Unterhose mit Herzen
				k.quader(Vector3(0, -0.2, 0), Vector3(0.38, 0.18, 0.04), ton, 0.01)
				for x: float in [-1.0, 1.0]:
					k.quader(Vector3(x * 0.11, -0.32, 0), Vector3(0.16, 0.14, 0.04), ton, 0.01)
					for y: float in [-0.12, -0.24]:
						k.quader(Vector3(x * 0.09, y, 0.022), Vector3(0.05, 0.05, 0.006), Color("#d0304a"), 0.0, 45)
			2:
				# Zwei Socken, die sich nicht kennen
				for x: float in [-1.0, 1.0]:
					var t := ton if x < 0 else Color("#8a8a94")
					k.quader(Vector3(x * 0.1, -0.38, 0), Vector3(0.09, 0.36, 0.05), t, 0.02)
					k.quader(Vector3(x * 0.1 + 0.05, -0.42, 0), Vector3(0.18, 0.08, 0.05), t.darkened(0.12), 0.02)
		for x: float in [-0.14, 0.14]:
			k.quader(Vector3(x, -0.05, 0), Vector3(0.02, 0.09, 0.07), Color("#c89a5a"))
	k.stelle(Vector3.ZERO)


## Alte Räder: eins lehnt noch, eins hat aufgegeben
static func _fahrrad(k: Kulisse, ort: Vector3, dreh: float, liegt: bool) -> void:
	k.stelle(ort, dreh, -90.0 if liegt else 0.0)
	for x: float in [-0.52, 0.52]:
		k._ring(Vector3(x, 0.34, 0.1), 0.3, 0.335, SCHWARZ.lightened(0.05), 14)
		for i in 4:
			k.feld(Vector2(x, 0.34), Vector2(0.6, 0.008), 0.1, STAHL.lightened(0.2), i * 45.0)
	for r: Array in [[Vector3(-0.52, 0.34, 0.1), Vector3(-0.2, 0.86, 0.1)], [Vector3(-0.2, 0.86, 0.1), Vector3(0.4, 0.86, 0.1)], [Vector3(-0.2, 0.86, 0.1), Vector3(-0.02, 0.34, 0.1)], [Vector3(-0.02, 0.34, 0.1), Vector3(0.4, 0.86, 0.1)], [Vector3(-0.52, 0.34, 0.1), Vector3(-0.02, 0.34, 0.1)], [Vector3(0.52, 0.34, 0.1), Vector3(0.38, 0.98, 0.1)], [Vector3(-0.24, 0.96, 0.1), Vector3(-0.2, 0.86, 0.1)]]:
		k.rohr(r[0], r[1], 0.018, Color("#c23a2a"), 5)
	k.quader(Vector3(-0.25, 0.95, 0.1), Vector3(0.24, 0.05, 0.12), SCHWARZ, 0.02)
	k.rohr(Vector3(0.38, 0.98, -0.12), Vector3(0.38, 0.98, 0.32), 0.014, STAHL, 5)


# --- Gasse und Vorplatz ----------------------------------------------------------------------------

## Sperrmüll in der Gasse: Sofa ohne Beine, Kühlschrank auf der Seite, Matratze, Röhrenfernseher
static func _sperrmuell(k: Kulisse) -> void:
	k.stelle(Vector3(-0.35, 0, 0.1), 6)
	var bezug := Color("#8a6a2e")
	k.quader(Vector3(0, 0.05, 0), Vector3(1.7, 0.34, 0.8), bezug, 0.05)
	k.quader(Vector3(0, 0.3, 0.32), Vector3(1.7, 0.55, 0.22), bezug.darkened(0.12), 0.06)
	for s: float in [-0.8, 0.8]:
		k.quader(Vector3(s, 0.1, -0.02), Vector3(0.2, 0.52, 0.78), bezug.darkened(0.06), 0.06)
	k.quader(Vector3(-0.3, 0.39, -0.06), Vector3(0.6, 0.13, 0.58), bezug.lightened(0.1), 0.05, -7)
	k.klecks(Vector2(0.4, 0.62), Vector2(0.14, 0.1), -0.2, Color("#d8d0b4"), 8)
	k.stelle(Vector3(1.05, 0, 0.0), -12)
	k.quader(Vector3(0, 0, 0), Vector3(0.62, 0.6, 1.2), Color("#c8ccc4"), 0.04)
	k.quader(Vector3(-0.33, 0.05, 0), Vector3(0.05, 0.5, 1.12), Color("#b4b8b0"), 0.02)
	k.quader(Vector3(-0.37, 0.24, -0.3), Vector3(0.03, 0.04, 0.3), STAHL.lightened(0.1))
	for i in 4:
		k.quader(Vector3(-0.365, 0.16 + i * 0.08, 0.25 + (i % 2) * 0.1), Vector3(0.012, 0.06, 0.12), [Color("#e05a8a"), Color("#e0a83a"), Color("#2fa8a0"), Color("#e8e0d0")][i])
	# Fernseher obendrauf, die Scheibe eingetreten
	k.stelle(Vector3(1.05, 0.6, 0.1), 18)
	k.quader(Vector3(0, 0, 0), Vector3(0.56, 0.44, 0.42), Color("#3a3034"), 0.03)
	k.quader(Vector3(0, 0.07, -0.2), Vector3(0.42, 0.31, 0.03), Color("#14161e"), 0.02)
	k.vieleck(PackedVector2Array([Vector2(-0.1, 0.12), Vector2(0.09, 0.15), Vector2(0.13, 0.28), Vector2(0.0, 0.33), Vector2(-0.13, 0.24)]), -0.222, Color("#5a6a7a"))
	# Matratze quer dagegen gelehnt
	k.stelle(Vector3(-0.2, 0.02, 0.62), 4, -16)
	k.quader(Vector3.ZERO, Vector3(1.9, 0.95, 0.17), Color("#c4bca4"), 0.05)
	for i in 5:
		k.quader(Vector3(-0.76 + i * 0.38, 0.04, -0.09), Vector3(0.07, 0.88, 0.012), Color("#7a8ab0"))


## Paletten, die Pfütze mit dem Licht der Laterne darin und Fahrspuren zum Tor
static func _gassenmitte(k: Kulisse) -> void:
	k.stelle(Vector3.ZERO)
	k.lache(Vector3(12.0, 0.016, 16.6), 1.45, Color("#1c2434"), 15)
	k.lache(Vector3(11.8, 0.018, 16.7), 1.15, Color("#2a3a52"), 13)
	k.lache(Vector3(12.5, 0.02, 17.1), 0.42, Color("#8a6430"), 9)
	k.lache(Vector3(12.55, 0.022, 17.15), 0.2, Color("#e0a850"), 8)
	k.lache(Vector3(15.5, 0.016, 13.9), 0.6, Color("#1c2434"), 11)
	for s: float in [-0.55, 0.55]:
		for i in 5:
			k.matte(Vector3(13.0 + s + sin(i * 0.8) * 0.12, 0.0155, 19.4 - i * 0.62), Vector2(0.16, 0.5), Color("#26262e"), k.zufall.randf_range(-7, 7))
	# Zwei Paletten liegen flach im Weg, eine ist durchgebrochen
	for r: Array in [[Vector3(15.2, 0, 15.6), 24.0, 5], [Vector3(10.6, 0, 14.75), -8.0, 3]]:
		k.stelle(r[0], r[1])
		for j in r[2]:
			k.quader(Vector3(0, 0.09, -0.35 + j * 0.17), Vector3(1.2, 0.025, 0.13), k.schwanke(Color("#a87a4a"), 0.14), 0.0, 0.0 if j < 3 else k.zufall.randf_range(-14, 14))
		for x: float in [-0.52, 0.0, 0.52]:
			k.quader(Vector3(x, 0, 0), Vector3(0.1, 0.09, 0.8), Color("#7a5632"))
	k.stelle(Vector3.ZERO)
	k.muell(Rect2(9.8, 13.8, 7.4, 5.6), 34, 0.017)


## Durch das Gittertor sieht man den Vorplatz von hinten: Späti, Laterne, Fahrradleiche, die Schlange
static func _vorplatz(k: Kulisse) -> void:
	k.stelle(Vector3.ZERO)
	k.aus(Kulisse.PUTZ, func() -> void: k.fliesen(Rect2(9.2, 20.4, 9.6, 5.4), 0.0, Color("#4a4854"), 0.9, Color("#403e4a")))
	# Späti mit Vordach, Kühlschrank und Leuchtschild
	k.stelle(Vector3(12.4, 0, 26.6), 180)
	k.quader(Vector3.ZERO, Vector3(5.4, 3.0, 1.4), Color("#5a3a44"), 0.04)
	k.quader(Vector3(0, 2.35, 0.95), Vector3(5.6, 0.12, 0.9), Color("#c23a4a"), 0.02)
	for i in 7:
		k.quader(Vector3(-2.4 + i * 0.8, 2.36, 0.96), Vector3(0.4, 0.125, 0.92), Color("#e8dcc8"), 0.01)
	k.stoff = "hell"
	k.quader(Vector3(-0.9, 0.95, 0.7), Vector3(2.6, 1.15, 0.04), Color("#ffd890"))
	k.quader(Vector3(1.6, 0.1, 0.7), Vector3(0.9, 2.05, 0.04), Color("#c8e8ff"))
	k.quader(Vector3(-0.4, 2.62, 0.74), Vector3(3.2, 0.34, 0.05), Color("#ff5a8a"))
	k.stoff = "matt"
	for i in 14:
		k.flasche(Vector3(-2.05 + (i % 7) * 0.38, 0.97 + (i / 7) * 0.5, 0.78), 0.3, 0.05, [Color("#3a6a34"), Color("#7a4a20"), Color("#c8c0a0"), Color("#a83a5a")][i % 4])
	k.quader(Vector3(-0.9, 0.85, 0.85), Vector3(2.8, 0.08, 0.4), Color("#8f5a34"), 0.01)
	k.stelle(Vector3.ZERO)
	k.lichterkette(Vector3(9.6, 3.4, 22.0), Vector3(17.0, 3.6, 23.4), 0.5, [Color("#ffc470"), Color("#ff7ab0"), Color("#7ad0ff")])
	_fahrrad(k, Vector3(16.2, 0, 24.6), 170.0, false)



# --- Straße dahinter -------------------------------------------------------------------------------

## Von der Außentreppe sieht man über die Mauer: Gehweg, Fahrbahn, Häuser rundherum, Himmel
static func _strasse(k: Kulisse) -> void:
	k.stelle(Vector3.ZERO)
	for r: Array in [[29.2, -9.0, 60.0, 46.0], [9.0, 20.2, 29.2, 46.0], [15.3, -30.0, 60.0, -7.2], [29.2, -9.0, 60.0, -7.2]]:
		k.viereck(Vector3(r[0], -0.02, r[1]), Vector3(r[0], -0.02, r[3]), Vector3(r[2], -0.02, r[3]), Vector3(r[2], -0.02, r[1]), Color("#26252e"))
	for i in 9:
		k.matte(Vector3(34, 0.0, -14 + i * 5.0), Vector2(0.18, 2.2), Color("#b8b4a8"))
	k.quader(Vector3(30.6, -0.02, 12), Vector3(2.4, 0.12, 44), Color("#4a4852"))
	for h: Array in [[40.5, -10.0, 6.0, 8.0], [41.5, -3.5, 6.5, 10.5], [40.0, 3.6, 6.0, 7.5], [41.0, 10.4, 6.5, 9.5], [40.5, 17.4, 6.5, 8.0], [40.0, 24.0, 6.0, 10.0], [17.5, -13.0, 7.0, 8.5], [25.0, -13.5, 7.0, 7.0], [32.5, -14.0, 6.5, 9.5],
			[12.0, 28.0, 7.0, 9.0], [19.5, 28.5, 7.0, 7.5], [27.0, 28.0, 7.0, 10.0]]:
		ClubKulisse._haus(k, Vector3(h[0], 0, h[1]), h[2], h[3])
	# Laternen auf dem Gehweg
	for z: float in [-4.0, 8.0, 20.0]:
		k.drehteil(Vector3(30.8, 0, z), [[0.0, 0.1], [0.3, 0.07], [5.0, 0.05]], Color("#3a3c44"), 7)
		k.rohr(Vector3(30.8, 4.95, z), Vector3(32.0, 5.2, z), 0.04, Color("#3a3c44"), 5)
		k.stoff = "hell"
		k.quader(Vector3(32.0, 5.05, z), Vector3(0.5, 0.08, 0.2), Color("#ffd8a0"))
		k.stoff = "matt"
	k.stoff = "hell"
	k.stelle(Vector3(48, 21, -10), -78, 0)
	k.vieleck(ClubKulisse._kreis(1.5, 12), 0.0, Color("#ffe8b8"))
	for i in 90:
		var w := k.zufall.randf_range(-PI * 0.75, PI * 0.75)
		k.stelle(Vector3(20 + cos(w) * 40.0, k.zufall.randf_range(14, 34), 4 + sin(w) * 40.0), -90.0 - rad_to_deg(w), 0, 45)
		k.feld(Vector2.ZERO, Vector2.ONE * k.zufall.randf_range(0.06, 0.17), 0.0, Color("#d8d8ff"))
	k.stoff = "matt"
