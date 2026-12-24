class_name ClubKulisse
## Die feste Ausstattung des Clubs als wenige große Netze: Wände, Decke, Theke, Empore, Bühne, Klos, Raucherhof.
## Nichts davon hat Kollision, die steht in ClubRaum. Wer hier etwas in den Weg stellt, legt dort eine Sperre dazu.

const ZIEGEL := Color("#74443a")
const HOLZ := Color("#6b4029")
const DUNKELHOLZ := Color("#3c2219")
const MESSING := Color("#c9953f")
const STAHL := Color("#6d7380")
const SCHWARZ := Color("#1d1820")
const WARM: Array[Color] = [Color("#ffc46a"), Color("#ffb04a"), Color("#ffd890")]
const BUNT: Array[Color] = [Color("#ff5fb0"), Color("#ffc24a"), Color("#4fe0d0"), Color("#ff7a3a"), Color("#9a7aff")]


static func stelle_auf(wurzel: Node3D) -> void:
	for t: Array in [["halle", _halle], ["decke", _decke], ["theke", _theke], ["empore", _empore], ["buehne", _buehne], ["klos", _klos], ["hof", _hof], ["ecken", _ecken]]:
		var k := Node3D.new()
		k.name = "Kulisse_" + t[0]
		wurzel.add_child(k)
		Kulisse.haenge_an(k, Kulisse.hole("club_" + t[0], hash(t[0]) % 1000, t[1]), t[0] in ["theke", "buehne", "empore"])


# --- Wände: x läuft nach rechts, davor ist der Abstand zur Wand für alles, was auf den Ziegeln hängt ------------------

static func links(k: Kulisse, davor := 0.0) -> void:
	k.stelle(Vector3(-14.85, 0, 0), 90)
	k.lage = k.lage.translated_local(Vector3(0, 0, davor))


static func rechts(k: Kulisse, davor := 0.0) -> void:
	k.stelle(Vector3(14.85, 0, 0), -90)
	k.lage = k.lage.translated_local(Vector3(0, 0, davor))


static func hinten(k: Kulisse, davor := 0.0) -> void:
	k.stelle(Vector3(0, 0, 11.85), 180)
	k.lage = k.lage.translated_local(Vector3(0, 0, davor))


static func vorn(k: Kulisse, davor := 0.0) -> void:
	k.stelle(Vector3(0, 0, -11.85))
	k.lage = k.lage.translated_local(Vector3(0, 0, davor))


## Holz bis Brusthöhe, darüber Ziegel, oben bröckelnder Putz. loecher: [Mitte, Breite, Höhe]
static func _wand(k: Kulisse, a: float, e: float, loecher := []) -> void:
	var x := a
	for l: Array in loecher + [[e + 0.5, 1.0, 0.0]]:
		var bis: float = l[0] - l[1] / 2.0 - 0.1
		if bis - x > 0.1:
			k.taefelung(x, bis, 1.15, HOLZ)
			k.mauer(Vector2(x, 1.24), Vector2(bis, 3.4), ZIEGEL, Vector2(0.5, 0.2), 0.985)
		if l[2] > 0.0:
			k.mauer(Vector2(bis, l[2] + 0.2), Vector2(l[0] + l[1] / 2.0 + 0.1, 3.4), ZIEGEL, Vector2(0.5, 0.2), 0.985)
			_tuerrahmen(k, l[0], l[1], l[2])
		x = l[0] + l[1] / 2.0 + 0.1
	k.mauer(Vector2(a, 3.4), Vector2(e, 5.0), ZIEGEL.darkened(0.15), Vector2(0.5, 0.2), 0.95)
	k.mauer(Vector2(a, 5.0), Vector2(e, 6.9), ZIEGEL.darkened(0.38), Vector2(0.5, 0.2), 0.88)
	k.quader(Vector3((a + e) / 2.0, 6.6, 0.06), Vector3(e - a, 0.12, 0.14), DUNKELHOLZ)
	# Pfeiler teilen die langen Wände
	var n := maxi(1, roundi((e - a) / 6.0))
	for i in n + 1:
		var p := lerpf(a + 0.2, e - 0.2, float(i) / n)
		if loecher.any(func(l: Array) -> bool: return absf(l[0] - p) < l[1] / 2.0 + 0.4):
			continue
		k.quader(Vector3(p, 0, 0.09), Vector3(0.34, 6.6, 0.18), DUNKELHOLZ.lightened(0.05), 0.03)
		k.quader(Vector3(p, 0, 0.11), Vector3(0.44, 0.3, 0.22), DUNKELHOLZ.darkened(0.2), 0.02)
		k.quader(Vector3(p, 3.3, 0.11), Vector3(0.44, 0.12, 0.22), HOLZ, 0.02)


static func _tuerrahmen(k: Kulisse, x: float, b: float, h: float) -> void:
	for s: float in [-1.0, 1.0]:
		k.quader(Vector3(x + s * (b / 2.0 + 0.06), 0, 0.05), Vector3(0.14, h + 0.14, 0.12), HOLZ.lightened(0.06), 0.02)
	k.quader(Vector3(x, h + 0.02, 0.06), Vector3(b + 0.36, 0.16, 0.15), HOLZ.lightened(0.12), 0.02)


static func _halle(k: Kulisse) -> void:
	k.dielen(Rect2(-14.85, -11.85, 29.7, 23.7), 0.006, Color("#6a4632"), 0.3, 2.8)
	links(k)
	_wand(k, -11.85, 11.85)
	rechts(k)
	_wand(k, -11.85, 11.85, [[0.0, 1.8, 2.4]])
	hinten(k)
	_wand(k, -14.85, 14.85, [[-4.0, 1.4, 2.3], [12.0, 1.8, 2.4]])
	vorn(k)
	_wand(k, -14.85, -8.1)
	_wand(k, 8.1, 14.85, [[11.0, 1.6, 2.4]])
	_wandschmuck(k)
	# Rand der Tanzfläche mit Leuchtleiste
	k.stelle(Vector3(0, 0, -3))
	for s: float in [-1.0, 1.0]:
		k.quader(Vector3(s * 6.08, 0.0, 0), Vector3(0.16, 0.035, 10.32), STAHL, 0.01)
		k.quader(Vector3(0, 0.0, s * 5.08), Vector3(12.0, 0.035, 0.16), STAHL, 0.01)
		k.stoff = "hell"
		k.quader(Vector3(s * 6.08, 0.035, 0), Vector3(0.04, 0.008, 10.2), Color("#ff5fc0"))
		k.quader(Vector3(0, 0.035, s * 5.08), Vector3(12.1, 0.008, 0.04), Color("#ff5fc0"))
		k.stoff = "matt"
	k.stelle(Vector3.ZERO)
	k.muell(Rect2(-14, -11, 28, 22), 230, 0.012, [Rect2(-6.2, -8.2, 12.4, 10.4), Rect2(-14.9, -8.2, 4.4, 10.6)] as Array[Rect2])
	# Klebrige Stellen
	for i in 26:
		k.lache(Vector3(k.zufall.randf_range(-13, 13), 0.011, k.zufall.randf_range(3, 11)), k.zufall.randf_range(0.2, 0.7), Color("#3a2219"), 10)


static func _wandschmuck(k: Kulisse) -> void:
	var toene := [Color("#c23a4a"), Color("#2f8a8c"), Color("#d99a2f"), Color("#6a4aa0"), Color("#d8d0b8"), Color("#3f6aa0")]
	hinten(k, 0.04)
	# Garderobe: Jacken an Haken
	k.quader(Vector3(8.6, 1.95, 0.08), Vector3(2.6, 0.12, 0.06), HOLZ.lightened(0.1))
	for i in 8:
		_jacke(k, Vector3(7.5 + i * 0.31, 1.9, 0.12), [Color("#3a4a6a"), Color("#6a3a3a"), Color("#2c2c34"), Color("#7a6a3a"), Color("#4a5a3a"), Color("#8a4a6a")][i % 6])
	for i in 9:
		var x := [-13.2, -11.9, -10.4, -8.9, -7.4, -1.3, 0.2, 1.7, 3.3][i] as float
		k.plakat(Vector2(x, 2.25 + (i % 3) * 0.12), Vector2(0.78, 1.08), toene[i % 6].darkened(0.1), toene[(i + 2) % 6].lightened(0.15), i, k.zufall.randf_range(-5, 5))
	for i in 3:
		k.rahmen(Vector2(5.0 + i * 0.75, 2.2 + (i % 2) * 0.35), Vector2(0.5, 0.62), MESSING, toene[i].darkened(0.35), k.zufall.randf_range(-7, 7))
	# Cocktailglas aus Neon
	k.neon([Vector2(-6.3, 4.6), Vector2(-5.6, 3.8), Vector2(-4.9, 4.6), Vector2(-6.3, 4.6)], 0.14, Color("#4fe0d0"))
	k.neon([Vector2(-5.6, 3.8), Vector2(-5.6, 3.1)], 0.14, Color("#4fe0d0"))
	k.neon([Vector2(-6.0, 3.1), Vector2(-5.2, 3.1)], 0.14, Color("#4fe0d0"))
	k.neon([Vector2(-5.3, 4.3), Vector2(-4.6, 5.1)], 0.18, Color("#ff5fb0"))
	k.putzstelle(Vector2(1.4, 4.4), Vector2(0.9, 0.5), Color("#8a6a5a"), ZIEGEL)
	rechts(k, 0.04)
	for i in 8:
		var x := [-10.4, -8.9, -6.2, -4.6, -3.0, 2.4, 3.9, 5.4][i] as float
		k.plakat(Vector2(x, 2.2 + (i % 2) * 0.2), Vector2(0.8, 1.1), toene[(i + 3) % 6].darkened(0.15), toene[(i + 1) % 6].lightened(0.2), i + 2, k.zufall.randf_range(-6, 6))
	# Herz aus Neon neben dem Weg in den Hof
	k.neon([Vector2(-2.6, 3.5), Vector2(-3.3, 4.2), Vector2(-3.3, 4.6), Vector2(-2.95, 4.8), Vector2(-2.6, 4.5), Vector2(-2.25, 4.8), Vector2(-1.9, 4.6), Vector2(-1.9, 4.2), Vector2(-2.6, 3.5)], 0.14, Color("#ff4f7a"))
	# Tuch in der Chill-Ecke
	var tuch := [Color("#8a3a5a"), Color("#c8813a"), Color("#2f6a6a"), Color("#c8b06a")]
	for i in 6:
		for s: float in [-1.0, 1.0]:
			k.vieleck(PackedVector2Array([Vector2(8.4, 3.2), Vector2(8.4 + s * (0.35 + i * 0.22), 4.1 - i * 0.02), Vector2(8.4 + s * (0.55 + i * 0.22), 3.2 - i * 0.05), Vector2(8.4 + s * (0.35 + i * 0.22), 2.35)]), 0.10 - i * 0.012, tuch[i % 4])
	vorn(k, 0.04)
	# Pfeil zur Backstage-Tür und Lampen daneben
	k.neon([Vector2(9.0, 4.4), Vector2(9.6, 3.6), Vector2(9.35, 3.65)], 0.14, Color("#ffb03a"))
	k.neon([Vector2(9.6, 3.6), Vector2(9.62, 3.9)], 0.14, Color("#ffb03a"))
	for x: float in [9.75, 12.25]:
		k.quader(Vector3(x, 2.1, 0.08), Vector3(0.1, 0.3, 0.1), MESSING)
		k.stoff = "hell"
		k.drehteil(Vector3(x, 2.36, 0.14), [[0.0, 0.05], [0.14, 0.09], [0.2, 0.05]], Color("#ffc880"), 7)
		k.stoff = "matt"
	for i in 4:
		k.plakat(Vector2(-13.6 + i * 1.5, 2.3 + (i % 2) * 0.2), Vector2(0.8, 1.1), toene[i].darkened(0.1), toene[(i + 3) % 6].lightened(0.2), i + 1, k.zufall.randf_range(-6, 6))
	k.plakat(Vector2(8.7, 2.0), Vector2(0.62, 0.86), Color("#d8d0b8"), Color("#a02a34"), 4, 4)
	k.plakat(Vector2(13.9, 2.2), Vector2(0.8, 1.1), Color("#2c2438"), Color("#ffc24a"), 5, -3)
	# Warnstreifen auf dem Boden vor der Tür
	k.stelle(Vector3(11, 0, -11.2))
	for i in 9:
		k.matte(Vector3(-1.2 + i * 0.3, 0.013, 0), Vector2(0.15, 0.26), Color("#d9a02c") if i % 2 == 0 else SCHWARZ, 20)


static func _jacke(k: Kulisse, o: Vector3, ton: Color) -> void:
	k.quader(o + Vector3(0, -0.72, 0.03), Vector3(0.26, 0.66, 0.12), k.schwanke(ton, 0.1), 0.05, k.zufall.randf_range(-12, 12))
	for s: float in [-1.0, 1.0]:
		k.rohr(o + Vector3(s * 0.11, -0.1, 0.05), o + Vector3(s * 0.17, -0.62, 0.08), 0.045, ton.darkened(0.12), 5)
	k.quader(o + Vector3(0, -0.08, 0.06), Vector3(0.12, 0.08, 0.1), ton.lightened(0.15))


# --- Decke -----------------------------------------------------------------

static func _decke(k: Kulisse) -> void:
	k.stelle(Vector3.ZERO)
	# Lüftungsrohre
	for x: float in [-9.2, 9.2]:
		k.rohr(Vector3(x, 6.05, -11.7), Vector3(x, 6.05, 11.7), 0.3, STAHL.darkened(0.35), 10)
		for i in 12:
			k.rohr(Vector3(x, 6.05, -11.0 + i * 2.0), Vector3(x, 6.05, -10.9 + i * 2.0), 0.335, STAHL.darkened(0.15), 10)
		for i in 5:
			k.quader(Vector3(x, 5.66, -8.0 + i * 4.0), Vector3(0.34, 0.08, 0.5), STAHL.darkened(0.5))
	for i in 5:
		k.kabel(Vector3(-14.6 + i * 6.0, 6.45, -11 + i), Vector3(-10 + i * 5.5, 6.4, 11), 0.35, Color("#15111a"), 0.02)
	# Traversen über der Tanzfläche
	var e := [Vector3(-6.3, 5.95, -8.3), Vector3(6.3, 5.95, -8.3), Vector3(6.3, 5.95, 2.3), Vector3(-6.3, 5.95, 2.3)]
	for i in 4:
		k.traverse(e[i], e[(i + 1) % 4], 0.3)
		k.rohr(e[i], e[i] + Vector3.UP * 1.0, 0.03, STAHL, 5)
	k.traverse(Vector3(-6.3, 5.95, -3), Vector3(6.3, 5.95, -3), 0.3)
	k.quader(Vector3(0, 5.72, -3), Vector3(0.3, 0.22, 0.3), SCHWARZ)
	k.rohr(Vector3(0, 5.75, -3), Vector3(0, 5.3, -3), 0.02, STAHL, 5)
	for s: Array in LEUCHTEN_OBEN:
		k.scheinwerfer(s[0], s[1], s[2], 1.25)
	# Lichterketten über den Tischen
	var ketten := [[Vector3(-14.8, 4.7, 3.4), Vector3(-5, 5.6, 6.4)], [Vector3(-5, 5.6, 6.4), Vector3(4, 5.6, 3.6)], [Vector3(4, 5.6, 3.6), Vector3(14.8, 4.7, 5.6)],
		[Vector3(-14.8, 4.9, 9.6), Vector3(-6, 5.6, 9.4)], [Vector3(-6, 5.6, 9.4), Vector3(3, 5.6, 7.4)], [Vector3(3, 5.6, 7.4), Vector3(14.8, 4.4, 10.6)], [Vector3(-9, 5.6, 11.7), Vector3(1, 5.7, 11.7)]]
	for c: Array in ketten:
		k.lichterkette(c[0], c[1], 0.55, WARM, 0.46)
	# Wimpel
	for w: Array in [[Vector3(-14.7, 5.2, 0.5), Vector3(-6.5, 5.7, 2.6)], [Vector3(6.5, 5.7, 2.6), Vector3(14.7, 5.2, -4)], [Vector3(-6, 5.7, 10.4), Vector3(8, 5.7, 11.2)]]:
		_wimpel(k, w[0], w[1])
	# Hängelampen über den Stehtischen und dem Buffet
	for o: Vector3 in HAENGELAMPEN:
		haengelampe(k, o, 6.5)


## Ort, Ziel, Farbe. Die ersten vier bekommen einen sichtbaren Lichtkegel
const LEUCHTEN_OBEN := [
	[Vector3(-6.3, 5.65, -6.6), Vector3(-1.5, 0, -2), Color("#ff5fc0")], [Vector3(6.3, 5.65, -6.6), Vector3(1.5, 0, -2), Color("#4fd8ff")],
	[Vector3(-6.3, 5.65, 0.6), Vector3(-1, 0, -5), Color("#ffb84a")], [Vector3(6.3, 5.65, 0.6), Vector3(1, 0, -5), Color("#a07aff")],
	[Vector3(-3, 5.65, 2.3), Vector3(-2, 0, -2), Color("#ff7a4a")], [Vector3(3, 5.65, 2.3), Vector3(2, 0, -2), Color("#5fe0c0")],
	[Vector3(-3, 5.65, -8.3), Vector3(-3, 1, -15), Color("#ffd080")], [Vector3(3, 5.65, -8.3), Vector3(3, 1, -15), Color("#ffd080")],
	[Vector3(0, 5.65, -8.3), Vector3(0, 1, -16), Color("#ff9ad8")]]
const HAENGELAMPEN: Array[Vector3] = [Vector3(-3, 2.9, 4.6), Vector3(3, 2.9, 4.6), Vector3(-9, 2.7, 7.0), Vector3(9, 2.9, 6)]


static func haengelampe(k: Kulisse, o: Vector3, decke: float, ton := Color("#2f5a4c")) -> void:
	k.rohr(o + Vector3.UP * 0.2, Vector3(o.x, decke, o.z), 0.012, SCHWARZ, 4)
	k.drehteil(o, [[0.0, 0.32], [0.04, 0.31], [0.16, 0.14], [0.24, 0.05]], ton, 10)
	k.stoff = "hell"
	k.drehteil(o + Vector3(0, -0.03, 0), [[0.0, 0.05], [0.03, 0.09], [0.06, 0.05]], Color("#ffd08a"), 7)
	k.stoff = "matt"


static func _wimpel(k: Kulisse, a: Vector3, b: Vector3) -> void:
	var n := roundi(a.distance_to(b) / 0.42)
	var quer := (b - a).normalized() * 0.15
	var vorher := a
	for i in range(1, n + 1):
		var t := float(i) / n
		var p := a.lerp(b, t) + Vector3.DOWN * 1.6 * t * (1.0 - t)
		k.rohr(vorher, p, 0.008, Color("#d8d0c0"), 3)
		var ton: Color = BUNT[i % 5].darkened(0.15)
		k.dreieck(p - quer, p + quer, p + Vector3.DOWN * 0.34, ton)
		k.dreieck(p + quer, p - quer, p + Vector3.DOWN * 0.34, ton.darkened(0.1))
		vorher = p


# --- Theke und Empore --------------------------------------------------------

static func _theke(k: Kulisse) -> void:
	# Vorderseite: Kassetten, Messingleiste, Fußstange
	k.stelle(Vector3(-10.65, 0, -3), 90)
	k.quader(Vector3(0, 0, 0.02), Vector3(10.06, 0.16, 0.08), DUNKELHOLZ)
	for i in 10:
		var x := -4.5 + i
		k.quader(Vector3(x, 0.18, 0.02), Vector3(0.94, 0.80, 0.05), HOLZ, 0.015)
		k.quader(Vector3(x, 0.28, 0.055), Vector3(0.70, 0.58, 0.03), k.schwanke(HOLZ.lightened(0.08), 0.12), 0.012)
		k.quader(Vector3(x, 0.38, 0.075), Vector3(0.46, 0.38, 0.02), k.schwanke(Color("#8a3340"), 0.1), 0.01)
	for i in 11:
		k.quader(Vector3(-5.0 + i, 0.0, 0.05), Vector3(0.1, 1.08, 0.09), DUNKELHOLZ.lightened(0.05), 0.02)
		k.rohr(Vector3(-5.0 + i, 0.2, 0.08), Vector3(-5.0 + i, 0.2, 0.26), 0.016, MESSING, 5)
	k.rohr(Vector3(-5.0, 0.2, 0.26), Vector3(5.0, 0.2, 0.26), 0.026, MESSING, 7)
	k.stoff = "hell"
	k.quader(Vector3(0, 1.035, 0.09), Vector3(10.0, 0.022, 0.02), Color("#ffb04a"))
	k.stoff = "matt"
	# Platte mit dickem Rand
	k.stelle(Vector3(-11, 1.1, -3))
	k.quader(Vector3(0, 0.0, 0), Vector3(0.98, 0.055, 10.2), Color("#8f5a34"), 0.02)
	k.quader(Vector3(0.49, 0.005, 0), Vector3(0.03, 0.045, 10.2), MESSING)
	# Auf der Theke. Frei bleiben Schnaps (z −4,8 bis −3,3) und Zapfhahn (−1,8 bis −1,0)
	k.stelle(Vector3(-11, 1.155, -3))
	for p: Array in [[-4.2, 1.2, 8], [-2.55, 1.1, 8], [0.6, 0.7, 5], [3.4, 1.5, 11], [4.5, 0.8, 5]]:
		k.gelage(Vector3(0, 0, p[0]), Vector2(0.72, p[1]), p[2])
	for z: float in [-3.4, 0.75, 2.7]:
		# Kleine Lampen mit rotem Schirm
		k.drehteil(Vector3(-0.32, 0, z), [[0.0, 0.07], [0.02, 0.07], [0.04, 0.02], [0.26, 0.015]], MESSING, 7)
		k.stoff = "hell"
		k.drehteil(Vector3(-0.32, 0.24, z), [[0.0, 0.11], [0.15, 0.06]], Color("#ff9a4a"), 8)
		k.stoff = "matt"
	# Handtuch, Schale mit Nüssen, Kasse
	k.quader(Vector3(0.3, 0.0, 3.9), Vector3(0.22, 0.015, 0.4), Color("#c8c0b4"), 0.0, 14)
	k.drehteil(Vector3(0.1, 0, 2.5), [[0.0, 0.06], [0.05, 0.11]], Color("#a86a3a"), 8)
	k.quader(Vector3(-0.25, 0, 1.25), Vector3(0.36, 0.2, 0.38), Color("#3a3f4a"), 0.03)
	k.quader(Vector3(-0.3, 0.2, 1.25), Vector3(0.12, 0.16, 0.34), Color("#2c3038"), 0.02)
	k.stoff = "hell"
	k.quader(Vector3(-0.365, 0.24, 1.25), Vector3(0.01, 0.08, 0.24), Color("#6be0a0"))
	k.stoff = "matt"
	# Abtropfgitter am Zapfhahn
	k.quader(Vector3(0.22, 0.0, 1.6), Vector3(0.3, 0.02, 0.5), STAHL)
	# Rückwand mit Spiegel und drei Böden voller Flaschen
	k.stelle(Vector3(-14.5, 0, -3), 90)
	k.quader(Vector3(0, 0, 0.05), Vector3(9.0, 1.0, 0.14), DUNKELHOLZ, 0.02)
	for i in 9:
		k.quader(Vector3(-4.0 + i, 0.12, 0.13), Vector3(0.88, 0.76, 0.03), HOLZ.darkened(0.12), 0.01)
		k.kugel(Vector3(-3.66 + i, 0.55, 0.17), 0.022, MESSING, 5)
	k.quader(Vector3(0, 1.0, 0.14), Vector3(9.1, 0.06, 0.34), Color("#8f5a34"), 0.015)
	for i in 6:
		k.feld(Vector2(-3.75 + i * 1.5, 1.95), Vector2(1.42, 1.6), 0.012, Color("#5a4a5c").lerp(Color("#8a7078"), k.zufall.randf()))
		k.vieleck(PackedVector2Array([Vector2(-4.3 + i * 1.5, 1.2), Vector2(-4.0 + i * 1.5, 1.2), Vector2(-3.4 + i * 1.5, 2.7), Vector2(-3.7 + i * 1.5, 2.7)]), 0.014, Color("#a08a94"))
	for x: float in [-4.5, -3.0, -1.5, 0.0, 1.5, 3.0, 4.5]:
		k.quader(Vector3(x, 1.06, 0.12), Vector3(0.09, 1.86, 0.26), DUNKELHOLZ.lightened(0.06), 0.015)
	k.quader(Vector3(0, 2.86, 0.14), Vector3(9.3, 0.16, 0.36), HOLZ.lightened(0.05), 0.03)
	var glas := [Color("#3f6a34"), Color("#7a4218"), Color("#c8a24a"), Color("#8fb8c4"), Color("#a8302c"), Color("#4a3a8a"), Color("#d8d0b0"), Color("#2f7a72")]
	for reihe in 3:
		var y := [1.06, 1.60, 2.14][reihe] as float
		if reihe > 0:
			k.quader(Vector3(0, y - 0.035, 0.12), Vector3(9.0, 0.035, 0.26), HOLZ.lightened(0.1))
			k.stoff = "hell"
			k.quader(Vector3(0, y - 0.05, 0.05), Vector3(8.9, 0.014, 0.03), Color("#ffae4a"))
			k.stoff = "matt"
		var x := -4.36
		while x < 4.4:
			if absf(fposmod(x + 0.75, 1.5) - 0.75) > 0.1 and k.zufall.randf() < 0.9:
				var r := k.zufall.randf_range(0.032, 0.05)
				if k.zufall.randf() < 0.14:
					k.drehteil(Vector3(x, y, 0.15), [[0.0, 0.03], [0.09, 0.038]], Color("#a8b8c4"), 6)
				else:
					k.flasche(Vector3(x, y, 0.15), k.zufall.randf_range(0.26, 0.38), r, glas[k.zufall.randi() % 8], [Color("#d8cfb4"), Color("#2a2028"), Color("#b8452f"), Color("#e0b040")][k.zufall.randi() % 4], 6)
			x += k.zufall.randf_range(0.11, 0.155)
	# Fässer und Kästen hinter der Theke, Gläser hängen über dem Tresen
	k.stelle(Vector3.ZERO)
	for z: float in [-7.3, 1.0]:
		k.drehteil(Vector3(-14.0, 0, z), [[0.0, 0.19], [0.05, 0.21], [0.25, 0.225], [0.45, 0.21], [0.5, 0.19]], STAHL, 10)
	for i in 5:
		haengelampe(k, Vector3(-11, 2.35, -7.2 + i * 2.1), 3.6, Color("#8a2f34"))
	for s: float in [-10.75, -11.25]:
		k.rohr(Vector3(s, 2.95, -8), Vector3(s, 2.95, 2), 0.018, MESSING, 5)
	for i in 34:
		if i % 7 != 3:
			k.drehteil(Vector3(-11 + (i % 2) * 0.2 - 0.1, 2.70, -7.8 + i * 0.29), [[0.0, 0.045], [0.10, 0.03], [0.11, 0.008], [0.2, 0.008], [0.21, 0.04]], Color("#b4c0cc"), 6)
	for z: float in [-7.9, -3, 1.9]:
		k.rohr(Vector3(-11, 2.95, z), Vector3(-11, 3.6, z), 0.015, MESSING, 4)


## Nicht begehbar, aber voll: Geländer, Tische und Leute, die herunterschauen
static func _empore(k: Kulisse) -> void:
	k.stelle(Vector3(-12.5, 3.6, -3), 90)
	k.quader(Vector3(0, -0.14, 0.02), Vector3(14.1, 0.36, 0.12), HOLZ.darkened(0.1), 0.03)
	k.stoff = "hell"
	k.quader(Vector3(0, -0.16, 0.05), Vector3(14.0, 0.025, 0.03), Color("#ff9a4a"))
	k.stoff = "matt"
	for i in 57:
		k.drehteil(Vector3(-7.0 + i * 0.25, 0.2, 0), [[0.0, 0.028], [0.25, 0.018], [0.42, 0.034], [0.6, 0.018], [0.78, 0.026]], DUNKELHOLZ.lightened(0.1), 5)
	k.quader(Vector3(0, 0.98, 0), Vector3(14.1, 0.08, 0.14), HOLZ.lightened(0.12), 0.02)
	for i in 6:
		k.quader(Vector3(-7.0 + i * 2.8, 0.2, 0), Vector3(0.14, 0.95, 0.14), DUNKELHOLZ, 0.02)
	# Tuch hängt über dem Geländer
	for t: Array in [[-3.6, Color("#a82f3c")], [2.9, Color("#2f7a78")]]:
		for i in 7:
			k.quader(Vector3(t[0] + i * 0.2, 0.05 - (i % 2) * 0.05, 0.09 + (i % 2) * 0.02), Vector3(0.21, 0.95, 0.03), k.schwanke(t[1], 0.12))
	k.lichterkette(Vector3(-7, 0.95, 0.12), Vector3(0, 0.95, 0.12), 0.3, WARM, 0.36)
	k.lichterkette(Vector3(0, 0.95, 0.12), Vector3(7, 0.95, 0.12), 0.3, WARM, 0.36)
	# Unterseite mit Balken
	for i in 9:
		k.quader(Vector3(-6.6 + i * 1.65, -0.17, -1.2), Vector3(0.14, 0.17, 2.4), DUNKELHOLZ)
	for i in 3:
		var x := -4.8 + i * 4.6
		k.drehteil(Vector3(x, 0.2, -1.1), [[0.0, 0.2], [0.03, 0.2], [0.05, 0.04], [0.7, 0.04], [0.72, 0.42], [0.76, 0.42]], DUNKELHOLZ, 8)
		k.gelage(Vector3(x, 0.97, -1.1), Vector2(0.6, 0.6), 5)
		k.stoff = "hell"
		k.drehteil(Vector3(x + 0.05, 0.98, -1.1), [[0.0, 0.05], [0.13, 0.06]], Color("#ff9a4a"), 7)
		k.stoff = "matt"
	var i := 0
	for x: float in [-6.2, -5.4, -3.9, -1.5, -0.7, 0.9, 2.2, 4.9, 5.8]:
		gestalt(k, Vector3(x, 0.2, -0.38 - (i % 3) * 0.16), [Color("#5a3a4a"), Color("#3a4a5a"), Color("#6a4a34"), Color("#4a3a62")][i % 4], i)
		i += 1


## Grobe Gestalt für die Ferne, schaut nach +z
static func gestalt(k: Kulisse, o: Vector3, ton: Color, art: int) -> void:
	var war := k.lage
	k.lage = war * Transform3D(Basis(Vector3.UP, k.zufall.randf_range(-0.6, 0.6)) * Basis(Vector3.RIGHT, 0.16 if art % 2 == 0 else 0.02), o)
	var haut := Color("#c08a68").darkened(k.zufall.randf() * 0.35)
	for s: float in [-1.0, 1.0]:
		k.drehteil(Vector3(s * 0.09, 0, 0), [[0.0, 0.06], [0.8, 0.09]], Color("#2a2838"), 6)
		var hand := Vector3(s * 0.24, 0.92, 0.24) if art % 3 != 1 or s < 0.0 else Vector3(0.3, 1.78, 0.12)
		k.rohr(Vector3(s * 0.21, 1.36, 0), Vector3(s * 0.29, 1.12, 0.1), 0.05, ton, 6)
		k.rohr(Vector3(s * 0.29, 1.12, 0.1), hand, 0.042, haut, 6)
	k.drehteil(Vector3(0, 0.78, 0), [[0.0, 0.15], [0.35, 0.17], [0.58, 0.21], [0.68, 0.09]], ton, 7)
	k.drehteil(Vector3(0, 1.46, 0.02), [[0.0, 0.05], [0.08, 0.10], [0.2, 0.115], [0.28, 0.07]], haut, 7)
	k.drehteil(Vector3(0, 1.62, -0.015), [[0.0, 0.122], [0.1, 0.12], [0.16, 0.06]], [Color("#2a1a14"), Color("#8a5a2a"), Color("#c8a050"), Color("#1a1418")][art % 4], 7)
	k.lage = war


# --- Bühne -------------------------------------------------------------------

static func _buehne(k: Kulisse) -> void:
	k.stelle(Vector3.ZERO)
	k.dielen(Rect2(-7.85, -19.85, 15.7, 7.85), 1.006, Color("#3f3238"), 0.34, 3.2)
	# Vorderkante: Riffelblech, Leuchtleiste, Ecken
	k.quader(Vector3(0, 0.93, -11.98), Vector3(16, 0.085, 0.12), STAHL, 0.02)
	k.stoff = "hell"
	k.quader(Vector3(0, 0.80, -11.94), Vector3(15.9, 0.045, 0.03), Color("#ff4fb4"))
	k.quader(Vector3(0, 0.12, -11.94), Vector3(15.9, 0.02, 0.03), Color("#ff9a4a"))
	k.stoff = "matt"
	for i in 10:
		k.quader(Vector3(-7.2 + i * 1.6, 0.16, -11.97), Vector3(1.5, 0.6, 0.06), Color("#2a2430"), 0.02)
		for j in 5:
			k.quader(Vector3(-7.2 + i * 1.6, 0.22 + j * 0.105, -11.93), Vector3(1.3, 0.03, 0.02), SCHWARZ)
	# Portal aus Traversen
	for s: float in [-1.0, 1.0]:
		k.traverse(Vector3(s * 7.72, 1.0, -12.35), Vector3(s * 7.72, 6.9, -12.35), 0.32)
		k.quader(Vector3(s * 7.72, 1.0, -12.35), Vector3(0.5, 0.05, 0.5), STAHL)
	k.traverse(Vector3(-7.7, 6.6, -12.35), Vector3(7.7, 6.6, -12.35), 0.34)
	k.traverse(Vector3(-7.6, 7.3, -16.4), Vector3(7.6, 7.3, -16.4), 0.32)
	var toene := [Color("#ffd080"), Color("#ff5fc0"), Color("#5fd8ff"), Color("#ffb04a"), Color("#a07aff"), Color("#ff7a4a"), Color("#ffd080")]
	for i in 7:
		k.scheinwerfer(Vector3(-6 + i * 2.0, 6.25, -12.3), Vector3(-4 + i * 1.3, 1, -16.5), toene[i], 1.2)
		k.scheinwerfer(Vector3(-6 + i * 2.0, 6.95, -16.4), Vector3(-5 + i * 1.6, 1, -14), toene[6 - i], 1.1)
	# Hängende Boxen
	for s: float in [-1.0, 1.0]:
		for i in 4:
			k.stelle(Vector3(s * 6.7, 5.4 - i * 0.42 + 0.0, -12.55 - i * i * 0.03), -s * 8.0, i * 7.0)
			k.box(Vector3.ZERO, Vector3(1.0, 0.4, 0.55), SCHWARZ.lightened(0.06), Color("#8a3a6a"), 1)
		k.stelle(Vector3.ZERO)
		k.rohr(Vector3(s * 6.7, 5.75, -12.6), Vector3(s * 6.7, 6.6, -12.4), 0.02, STAHL, 4)
	# Roter Vorhang an den Seiten
	for s: float in [-1.0, 1.0]:
		for i in 24:
			var z := -12.8 - i * 0.29
			var t := (i % 2) * 0.12
			k.stelle(Vector3(s * (7.66 - t), 1.0, z), -s * 90.0)
			k.quader(Vector3.ZERO, Vector3(0.3, 6.6, 0.1), k.schwanke(Color("#8a2430"), 0.14), 0.03)
		k.stelle(Vector3.ZERO)
	# Kleinkram auf dem Boden: Kabel, Klebeband, Handtücher, Flaschen
	for i in 16:
		var a := Vector3(k.zufall.randf_range(-7, 7), 1.018, k.zufall.randf_range(-19, -17.8 if i % 2 else -13.2))
		k.kabel(a, a + Vector3(k.zufall.randf_range(-3, 3), 0, k.zufall.randf_range(-0.8, 0.8)).clamp(Vector3(-7 - a.x, 0, -1), Vector3(7 - a.x, 0, 1)), 0.0, [SCHWARZ, Color("#8a3a2a"), Color("#2f4a7a")][i % 3], 0.014)
	for p: Vector3 in [Vector3(-3.4, 1.012, -13.6), Vector3(0, 1.012, -14.2), Vector3(3.6, 1.012, -13.4), Vector3(5.4, 1.012, -17.6)]:
		k.matte(p, Vector2(0.4, 0.06), Color("#e8e0d0"), 45)
		k.matte(p + Vector3.UP * 0.001, Vector2(0.4, 0.06), Color("#e8e0d0"), -45)
	k.muell(Rect2(-7, -19, 14, 6), 46, 1.012, [Rect2(-2.4, -18, 4.8, 1.8)] as Array[Rect2])
	# Verstärker und Kisten hinten
	for p: Array in [[Vector3(5.9, 1, -19.1), 0.9, 1.1], [Vector3(6.9, 1, -19.0), 0.8, 0.8], [Vector3(-7.0, 1, -19.2), 0.8, 1.2]]:
		_flightcase(k, p[0], Vector3(p[1], p[2], 0.7))


static func _flightcase(k: Kulisse, o: Vector3, g: Vector3, dreh := 0.0, ton := Color("#2b2a35")) -> void:
	var war := k.lage
	k.lage = war * Transform3D(Basis(Vector3.UP, deg_to_rad(dreh)), o)
	k.quader(Vector3(0, 0.06, 0), g - Vector3(0, 0.06, 0), ton, 0.02)
	for x: float in [-1.0, 1.0]:
		for z: float in [-1.0, 1.0]:
			k.quader(Vector3(x * g.x / 2.0, 0.06, z * g.z / 2.0), Vector3(0.05, g.y - 0.06, 0.05), STAHL.lightened(0.15))
			k.kugel(Vector3(x * (g.x / 2.0 - 0.08), 0.03, z * (g.z / 2.0 - 0.08)), 0.035, SCHWARZ, 5)
		k.quader(Vector3(x * g.x * 0.25, g.y * 0.62, g.z / 2.0 + 0.005), Vector3(0.12, 0.09, 0.02), STAHL.lightened(0.25))
	k.quader(Vector3(0, g.y * 0.7, 0), Vector3(g.x + 0.02, 0.03, g.z + 0.02), STAHL)
	k.lage = war


# --- Klos --------------------------------------------------------------------

static func _klos(k: Kulisse) -> void:
	var fliese := Color("#9fc0bd")
	var gelb := Color("#c8b88a")
	k.stelle(Vector3.ZERO)
	k.fliesen(Rect2(-0.85, 12.0, 9.7, 7.85), 0.006, Color("#8a9a96"), 0.4, Color("#5d6f72"), 0.03)
	var waende := [[Vector3(-0.85, 0, 16), 90.0, -3.85, 4.0], [Vector3(8.85, 0, 16), -90.0, -4.0, 3.85], [Vector3(4, 0, 19.85), 180.0, -4.85, 4.85]]
	for w: Array in waende:
		k.stelle(w[0], w[1])
		k.wandfliesen(Vector2(w[2], 0.0), Vector2(w[3], 1.75), fliese, 0.25, 0.05)
		k.wandfliesen(Vector2(w[2], 1.75), Vector2(w[3], 1.9), Color("#c4553f"), 0.15, 0.04)
		for i in 5:
			var o := Vector2(k.zufall.randf_range(w[2] + 0.4, w[3] - 0.4), k.zufall.randf_range(2.15, 2.75))
			k.klecks(o, Vector2(0.4, 0.2), 0.01, Color("#6a7a6a"), 9)
			k.schliere(o, 0.05, k.zufall.randf_range(0.5, 1.3), 0.016, gelb.darkened(0.35))
		k.rohr(Vector3(w[2], 2.75, 0.1), Vector3(w[3], 2.75, 0.1), 0.05, Color("#8a5a3a"), 7)
		k.rohr(Vector3(w[2], 2.58, 0.07), Vector3(w[3], 2.58, 0.07), 0.028, STAHL, 6)
	# Schmierereien
	k.stelle(Vector3(-0.85, 0, 16), 90)
	for i in 12:
		var o := Vector2(k.zufall.randf_range(-3.4, 3.6), k.zufall.randf_range(1.2, 2.3))
		var ton: Color = [Color("#2a2a34"), Color("#b0302f"), Color("#2f5aa0"), Color("#3f7a3a")][i % 4]
		var vor := o
		for j in 5:
			var p := o + Vector2(j * 0.07, k.zufall.randf_range(-0.12, 0.12))
			k.feld((vor + p) / 2.0, Vector2(maxf(vor.distance_to(p), 0.02), 0.014), 0.018, ton, rad_to_deg((p - vor).angle()))
			vor = p
	# Pissoirs: Wasserrohr und Spülknopf, davor Pfützen
	for i in 3:
		var x := 2.0 - i * 1.3
		k.drehteil(Vector3(x, 1.22, 0.12), [[0.0, 0.05], [0.12, 0.05]], STAHL.lightened(0.2), 7)
		k.rohr(Vector3(x, 1.3, 0.1), Vector3(x, 2.58, 0.07), 0.018, STAHL, 5)
		k.quader(Vector3(x, 0.55, 0.39), Vector3(0.3, 0.05, 0.04), Color("#dfe8e8"))
		k.kugel(Vector3(x, 0.72, 0.25), 0.03, Color("#ffb84a"), 5)
	k.stelle(Vector3.ZERO)
	for p: Vector3 in [Vector3(0.2, 0.012, 14.2), Vector3(0.3, 0.012, 16.4), Vector3(5.3, 0.012, 17.6), Vector3(7.4, 0.012, 14.6), Vector3(3.6, 0.012, 13.6)]:
		k.lache(p, k.zufall.randf_range(0.35, 0.75), Color("#6f7a4a").lerp(Color("#5a8a94"), k.zufall.randf()), 11)
	# Kabinen: Rahmen, eine Tür hängt schief, eine liegt daneben
	for i in 4:
		var x := 2.5 + i * 1.8
		k.quader(Vector3(x, 0.0, 18.22), Vector3(0.09, 2.2, 0.09), STAHL, 0.01)
		if i < 3:
			k.quader(Vector3(x + 0.9, 2.12, 18.22), Vector3(1.8, 0.09, 0.07), STAHL, 0.01)
			k.drehteil(Vector3(x + 0.2, 0.7, 19.6), [[0.0, 0.055], [0.11, 0.055]], Color("#e8e4d8"), 8)
			k.matte(Vector3(x + 0.5, 0.013, 18.7), Vector2(0.1, 0.5), Color("#e0dccf"), k.zufall.randf_range(-40, 40))
	k.stelle(Vector3(8.68, 0.02, 17.2), -90, -9)
	k.quader(Vector3(0, 0, 0.02), Vector3(0.8, 1.9, 0.045), Color("#4a7a80"), 0.01)
	k.klecks(Vector2(0.05, 1.0), Vector2(0.14, 0.16), 0.06, Color("#22343a"), 7)
	# Waschtisch: Hähne, Seife, Lampen über dem Spiegel
	k.stelle(Vector3(8.82, 0, 14.5), -90)
	for x: float in [-0.45, 0.45]:
		k.drehteil(Vector3(x, 0.89, 0.27), [[0.0, 0.17], [0.012, 0.2]], Color("#c8d4d6"), 9)
		k.rohr(Vector3(x, 0.9, 0.09), Vector3(x, 1.08, 0.09), 0.018, STAHL.lightened(0.3), 6)
		k.rohr(Vector3(x, 1.08, 0.09), Vector3(x, 1.05, 0.24), 0.016, STAHL.lightened(0.3), 6)
		k.rohr(Vector3(x, 0.7, 0.25), Vector3(x, 0.3, 0.1), 0.03, STAHL, 6)
	k.rahmen(Vector2(0, 1.65), Vector2(1.6, 0.9), STAHL, Color("#7fa0ac"))
	for i in 6:
		k.feld(Vector2(-0.3 + i * 0.13, 1.6 + (i % 3) * 0.12), Vector2(0.4, 0.008), 0.05, Color("#dfeaf0"), 25 + i * 27)
	k.stoff = "hell"
	k.quader(Vector3(0, 2.2, 0.09), Vector3(1.3, 0.05, 0.05), Color("#dff4ff"))
	k.stoff = "matt"
	k.quader(Vector3(-1.2, 1.25, 0.09), Vector3(0.24, 0.34, 0.16), Color("#c8c4b8"), 0.03)
	k.quader(Vector3(1.15, 1.15, 0.06), Vector3(0.12, 0.2, 0.1), Color("#d8a03a"), 0.02)
	# Deckenleuchten
	k.stelle(Vector3.ZERO)
	for z: float in [14.0, 17.6]:
		k.quader(Vector3(4, 2.9, z), Vector3(1.5, 0.05, 0.2), STAHL.darkened(0.2))
		k.stoff = "hell"
		k.quader(Vector3(4, 2.86, z), Vector3(1.35, 0.04, 0.09), Color("#e4f6ff"))
		k.stoff = "matt"
	k.muell(Rect2(-0.4, 12.6, 8.8, 5.4), 90, 0.012)
	_klodecke(k)
	_kloecke(k)


# --- Raucherhof ---------------------------------------------------------------

static func _hof(k: Kulisse) -> void:
	k.stelle(Vector3.ZERO)
	k.fliesen(Rect2(15.15, -4.85, 8.7, 9.7), 0.006, Color("#6d6a70"), 0.6, Color("#5c595f"), 0.02)
	var ziegel := Color("#9a5a44")
	for w: Array in [[Vector3(19.5, 0, -4.85), 0.0, -4.35, 4.35], [Vector3(19.5, 0, 4.85), 180.0, -4.35, 4.35], [Vector3(23.85, 0, 0), -90.0, -4.85, 4.85]]:
		k.stelle(w[0], w[1])
		k.mauer(Vector2(w[2], 0.0), Vector2(w[3], 3.1), ziegel, Vector2(0.44, 0.18), 0.97)
		k.quader(Vector3(0, 3.1, 0.0), Vector3(w[3] - w[2] + 0.2, 0.12, 0.42), Color("#7a7678"), 0.03)
		# Scherben auf der Mauerkrone
		for i in 26:
			var x := k.zufall.randf_range(w[2], w[3])
			k.dreieck(Vector3(x - 0.04, 3.2, 0.02), Vector3(x + k.zufall.randf_range(-0.03, 0.03), 3.2 + k.zufall.randf_range(0.08, 0.2), 0.02), Vector3(x + 0.04, 3.2, 0.02), Color("#5a8a5a").lerp(Color("#8a5a2a"), k.zufall.randf()))
	k.stelle(Vector3(15.15, 0, 0), 90)
	k.mauer(Vector2(-4.85, 0), Vector2(-1.1, 5.4), ziegel.darkened(0.15), Vector2(0.44, 0.18), 0.95)
	k.mauer(Vector2(1.1, 0), Vector2(4.85, 5.4), ziegel.darkened(0.15), Vector2(0.44, 0.18), 0.95)
	k.mauer(Vector2(-1.1, 2.6), Vector2(1.1, 5.4), ziegel.darkened(0.15), Vector2(0.44, 0.18), 0.95)
	_tuerrahmen(k, 0.0, 1.8, 2.4)
	# Bunte Sprühbilder
	k.stelle(Vector3(23.85, 0, 0), -90)
	for f: Array in [[Vector2(-2.6, 1.5), Color("#2fa8a0")], [Vector2(-1.9, 1.35), Color("#e05a8a")], [Vector2(-3.2, 1.3), Color("#e0a83a")], [Vector2(2.7, 1.45), Color("#6a5ac0")], [Vector2(3.3, 1.6), Color("#e0703a")]]:
		k.klecks(f[0], Vector2(0.62, 0.5), 0.045, f[1].darkened(0.55), 9)
		k.klecks(f[0], Vector2(0.52, 0.41), 0.049, f[1], 9)
		k.klecks(f[0] + Vector2(-0.12, 0.12), Vector2(0.2, 0.12), 0.053, f[1].lightened(0.4), 7)
		k.schliere(f[0] + Vector2(0.15, -0.3), 0.03, 0.6, 0.049, f[1])
	k.stelle(Vector3(19.5, 0, -4.81))
	for i in 4:
		k.plakat(Vector2(-3.4 + i * 0.95, 1.7 + (i % 2) * 0.12), Vector2(0.8, 1.1), [Color("#c23a4a"), Color("#d99a2f"), Color("#2f8a8c"), Color("#d8d0b8")][i], [Color("#f0d080"), Color("#3a2a5a"), Color("#f0e8d8"), Color("#a02a34")][i], i + 1, k.zufall.randf_range(-6, 6))
	# Feuertonne
	k.stelle(Vector3(22.9, 0, -0.2))
	k.drehteil(Vector3.ZERO, [[0.0, 0.29], [0.28, 0.3], [0.3, 0.32], [0.32, 0.3], [0.58, 0.3], [0.6, 0.32], [0.62, 0.3], [0.88, 0.3]], Color("#6a4632"), 11)
	k.stoff = "hell"
	k.drehteil(Vector3(0, 0.84, 0), [[0.0, 0.26], [0.05, 0.27]], Color("#ff7a2a"), 9)
	for i in 6:
		k.quader(Vector3(k.zufall.randf_range(-0.12, 0.12), 0.3, 0.29 * (1 if i % 2 else -1) + (0.02 if i % 2 else -0.02)), Vector3(0.05, 0.06, 0.02), Color("#ff9a3a"))
	k.stoff = "matt"
	# Heizpilz
	k.stelle(Vector3(19.8, 0, 0.9))
	k.drehteil(Vector3.ZERO, [[0.0, 0.26], [0.55, 0.24], [0.6, 0.05], [1.95, 0.04], [2.0, 0.14]], STAHL.lightened(0.12), 9)
	k.stoff = "hell"
	k.drehteil(Vector3(0, 2.0, 0), [[0.0, 0.13], [0.28, 0.16]], Color("#ff6a2a"), 9)
	k.stoff = "matt"
	k.drehteil(Vector3(0, 2.28, 0), [[0.0, 0.62], [0.03, 0.62], [0.16, 0.08]], STAHL.lightened(0.2), 12)
	# Sitzbank aus Paletten, Kisten, Pflanzen
	k.stelle(Vector3(16.9, 0, 4.2), 180)
	_palettenbank(k)
	k.stelle(Vector3.ZERO)
	k.pflanze(Vector3(23.3, 0, -4.3), 1.3)
	k.pflanze(Vector3(15.7, 0, -4.3), 1.0, Color("#3f5a6a"))
	k.pflanze(Vector3(23.2, 0, 4.3), 1.15, Color("#8a6a3a"), Color("#6a6a34"))
	for i in 3:
		_kasten(k, Vector3(21.6 + (i % 2) * 0.05, i * 0.3, 4.45), [Color("#a8402f"), Color("#2f5a8a"), Color("#a8402f")][i])
	_kasten(k, Vector3(22.2, 0, 4.4), Color("#c8902f"))
	# Lichterketten über dem Hof
	for i in 5:
		k.lichterkette(Vector3(15.2, 4.3, -4.2 + i * 2.1), Vector3(23.8, 3.3, -3.8 + i * 1.9 + (0.5 if i % 2 else -0.3)), 0.35, WARM if i % 2 == 0 else BUNT, 0.4)
	k.muell(Rect2(15.4, -4.6, 8.2, 9.2), 90, 0.012)
	for i in 70:
		var p := Vector3(k.zufall.randf_range(15.6, 23.6), 0.014, k.zufall.randf_range(-4.5, 4.5))
		var w := k.zufall.randf() * TAU
		k.rohr(p, p + Vector3(cos(w), 0, sin(w)) * 0.05, 0.005, Color("#e8dcc8"), 3)
	_hofecken(k)
	# Häuser hinter der Mauer
	for h: Array in [[27.5, -7.0, 5.0, 7.5], [28.5, -1.5, 5.5, 10.0], [27.0, 4.5, 5.0, 6.5], [20.0, -9.0, 7.0, 8.0], [21.0, 9.5, 8.0, 7.0], [26.0, 9.5, 4.0, 9.5]]:
		_haus(k, Vector3(h[0], 0, h[1]), h[2], h[3])
	# Mond und Sterne
	k.stoff = "hell"
	k.stelle(Vector3(33, 15, -6), -72, 0)
	k.vieleck(_kreis(1.0, 12), 0.0, Color("#ffe8b8"))
	for i in 60:
		k.stelle(Vector3(34 + k.zufall.randf() * 4.0, k.zufall.randf_range(8, 24), k.zufall.randf_range(-22, 22)), -90, 0, 45)
		k.feld(Vector2.ZERO, Vector2.ONE * k.zufall.randf_range(0.04, 0.12), 0.0, Color("#d8d8ff"))
	k.stoff = "matt"


## Abgehängte Decke mit fehlenden Platten, Rohren und einem Kabel, das herunterhängt
static func _klodecke(k: Kulisse) -> void:
	k.stelle(Vector3.ZERO)
	for i in 13:
		for j in 10:
			var a := Vector3(-0.75 + i * 0.75, 2.895, 12.2 + j * 0.78)
			if (i * 7 + j * 5) % 17 == 0:
				# Loch: dunkel, dahinter ein Rohr
				k.viereck(a + Vector3(0, 0, 0.78), a + Vector3(0.75, 0, 0.78), a + Vector3(0.75, 0, 0), a, Color("#15181c"))
				k.rohr(a + Vector3(0.1, -0.02, 0.4), a + Vector3(0.65, -0.02, 0.4), 0.045, Color("#8a5a3a"), 6)
				continue
			var ton := k.schwanke(Color("#8c9aa0"), 0.1)
			if (i * 3 + j * 11) % 13 == 0:
				ton = Color("#8a7a58")
			k.viereck(a + Vector3(0.02, 0, 0.76), a + Vector3(0.73, 0, 0.76), a + Vector3(0.73, 0, 0.02), a + Vector3(0.02, 0, 0.02), ton)
	# Zwei Platten hängen schief, darunter baumelt ein Kabel
	for p: Array in [[Vector3(1.9, 2.72, 15.3), 24.0], [Vector3(6.4, 2.75, 16.6), -20.0]]:
		k.stelle(p[0], 15, 0, p[1])
		k.quader(Vector3.ZERO, Vector3(0.7, 0.03, 0.72), Color("#97a4a8"))
	k.stelle(Vector3.ZERO)
	var vor := Vector3(6.2, 2.9, 16.4)
	for i in 7:
		var p := vor + Vector3(sin(i * 1.3) * 0.07, -0.13, cos(i * 1.7) * 0.05)
		k.rohr(vor, p, 0.014, Color("#1c1c22"), 5)
		vor = p
	k.stoff = "hell"
	k.kugel(vor, 0.022, Color("#ffd060"), 4)
	k.stoff = "matt"


## Alles, was in einem Klo an den Wänden und in den Ecken steht
static func _kloecke(k: Kulisse) -> void:
	var weiss := Color("#dfe5e2")
	# Handtrockner und Tampon-Automat neben der Tür, Kritzeleien und Aufkleber
	k.stelle(Vector3(8.85, 0, 16), -90)
	k.quader(Vector3(2.7, 1.2, 0.1), Vector3(0.32, 0.3, 0.2), weiss, 0.04)
	k.walze(Vector3(2.7, 1.12, 0.14), 0.05, 0.1, STAHL, 7)
	k.quader(Vector3(3.25, 1.15, 0.09), Vector3(0.42, 0.72, 0.18), Color("#b83a4a"), 0.02)
	k.feld(Vector2(3.25, 1.68), Vector2(0.3, 0.12), 0.185, Color("#f4e8d0"))
	for i in 3:
		k.feld(Vector2(3.12 + i * 0.13, 1.4), Vector2(0.08, 0.2), 0.185, [Color("#f0c040"), Color("#4fb8c8"), Color("#f4e8d0")][i])
	var toene := [Color("#e05a8a"), Color("#f0b83a"), Color("#2fa8a0"), Color("#6a5ac0"), Color("#d8d0b8"), Color("#e0703a")]
	for w: Array in [[Vector3(8.85, 0, 16), -90.0, -3.6, 3.5], [Vector3(-0.85, 0, 16), 90.0, -3.4, 3.7], [Vector3(4, 0, 19.85), 180.0, -4.5, 4.5]]:
		k.stelle(w[0], w[1])
		for i in 14:
			var o := Vector2(k.zufall.randf_range(w[2], w[3]), k.zufall.randf_range(0.9, 2.35))
			if i % 3 == 0:
				k.klecks(o, Vector2.ONE * k.zufall.randf_range(0.06, 0.1), 0.021, toene[i % 6], 8)
			else:
				k.feld(o, Vector2(k.zufall.randf_range(0.1, 0.2), k.zufall.randf_range(0.07, 0.15)), 0.02, toene[i % 6], k.zufall.randf_range(-25, 25))
				k.feld(o, Vector2(0.06, 0.02), 0.023, Color("#22202a"), k.zufall.randf_range(-25, 25))
	# Großes Sprühbild über den Pissoirs
	k.stelle(Vector3(-0.85, 0, 16), 90)
	for f: Array in [[Vector2(-2.3, 2.1), Color("#e05a8a")], [Vector2(-2.8, 1.95), Color("#4fb8c8")]]:
		k.klecks(f[0], Vector2(0.46, 0.3), 0.022, Color("#22202a"), 9)
		k.klecks(f[0], Vector2(0.4, 0.25), 0.026, f[1], 9)
		k.schliere(f[0] + Vector2(0.1, -0.15), 0.025, 0.5, 0.024, f[1])
	# Putzeimer mit Wischmopp und Warnaufsteller, Klopapierberg, volle Tonne
	k.stelle(Vector3(1.4, 0, 19.3))
	k.drehteil(Vector3.ZERO, [[0.0, 0.15], [0.3, 0.19], [0.3, 0.165], [0.2, 0.15]], Color("#c8a02e"), 10)
	k.rohr(Vector3(0.05, 0.1, 0.05), Vector3(0.35, 1.5, 0.42), 0.016, Color("#a8804a"), 6)
	for i in 9:
		var w := TAU * i / 9.0
		k.rohr(Vector3(0.05, 0.32, 0.05), Vector3(0.05 + cos(w) * 0.17, 0.18, 0.05 + sin(w) * 0.17), 0.014, Color("#c8c0b0"), 4)
	k.stelle(Vector3(0.45, 0, 19.35), 20)
	k.drehteil(Vector3.ZERO, [[0.0, 0.2], [0.62, 0.25], [0.62, 0.22], [0.5, 0.2]], Color("#4a5058"), 9)
	for i in 16:
		k.kugel(Vector3(k.zufall.randf_range(-0.16, 0.16), 0.56 + k.zufall.randf() * 0.18, k.zufall.randf_range(-0.16, 0.16)), k.zufall.randf_range(0.05, 0.09), k.schwanke(Color("#dcd8cc"), 0.12), 5)
	for i in 12:
		k.kugel(Vector3(k.zufall.randf_range(-0.6, 0.5), 0.04, k.zufall.randf_range(-0.9, -0.2)), k.zufall.randf_range(0.03, 0.06), k.schwanke(Color("#dcd8cc"), 0.12), 5)
	# Rollen, die sich quer durch den Raum abgewickelt haben
	k.stelle(Vector3.ZERO)
	for b: Array in [[Vector3(4.6, 0.014, 17.9), 80.0, 9], [Vector3(6.6, 0.014, 13.2), 160.0, 8]]:
		var o: Vector3 = b[0]
		var w: float = deg_to_rad(b[1])
		for i in b[2]:
			var q := o + Vector3(cos(w), 0, -sin(w)) * 0.26
			var r := Vector3(sin(w), 0, cos(w)) * 0.055
			k.viereck(o - r, o + r, q + r, q - r, k.schwanke(Color("#e6e2d6"), 0.05))
			o = q
			w += k.zufall.randf_range(-0.35, 0.35)
		k.drehteil(o + Vector3(0, 0, 0), [[0.0, 0.055], [0.11, 0.055]], Color("#efece2"), 9)
	# Flaschen und Becher auf dem Waschtisch
	k.stelle(Vector3(8.6, 0.902, 14.5), -90)
	k.flasche(Vector3(-0.72, 0, 0.1), 0.3, 0.04, Color("#3a6a34"), Color("#e0d4b0"), 8)
	k.flasche(Vector3(0.08, 0, 0.16), 0.28, 0.04, Color("#4a2a16"), Color("#e0d4b0"), 8)
	k.becher(Vector3(0.7, 0, 0.08))
	k.becher(Vector3(0.66, 0.035, 0.2), Color("#c4262c"), true, 30)


## Raucherhof: Fensterläden, Efeu, Tresen aus Fässern, Aschenbecher, Fahrrad an der Wand
static func _hofecken(k: Kulisse) -> void:
	# Efeu wächst über die Mauerkrone
	for w: Array in [[Vector3(19.5, 0, -4.78), 0.0, [2.2, 3.4, 4.0]], [Vector3(19.5, 0, 4.78), 180.0, [-3.9, -3.2, 1.2]], [Vector3(23.78, 0, 0), -90.0, [-4.4, 4.5, 1.9]]]:
		k.stelle(w[0], w[1])
		for x: float in w[2]:
			for r in 4:
				var o := Vector2(x + k.zufall.randf_range(-0.3, 0.3), 3.2)
				for i in 11:
					var p := o + Vector2(k.zufall.randf_range(-0.12, 0.12), -k.zufall.randf_range(0.1, 0.2))
					k.feld((o + p) / 2.0, Vector2(o.distance_to(p), 0.014), 0.05, Color("#4a3a24"), rad_to_deg((p - o).angle()))
					for b in 3:
						var q := p + Vector2(k.zufall.randf_range(-0.12, 0.12), k.zufall.randf_range(-0.08, 0.08))
						k.klecks(q, Vector2(0.075, 0.06), 0.055 + b * 0.008, k.schwanke(Color("#4c7038"), 0.3), 5)
					o = p
	# Vergittertes Fenster neben der Tür, dahinter Licht
	k.stelle(Vector3(15.2, 0, 0), 90)
	for x: float in [-2.9, 2.9]:
		k.quader(Vector3(x, 1.2, 0.03), Vector3(1.3, 1.25, 0.08), Color("#3a2a26"), 0.02)
		k.stoff = "hell"
		k.feld(Vector2(x, 1.83), Vector2(1.1, 1.05), 0.075, Color("#e8a850"))
		k.stoff = "matt"
		for i in 5:
			k.rohr(Vector3(x - 0.44 + i * 0.22, 1.28, 0.12), Vector3(x - 0.44 + i * 0.22, 2.38, 0.12), 0.013, Color("#22202a"), 5)
		k.quader(Vector3(x, 1.12, 0.1), Vector3(1.45, 0.07, 0.24), Color("#8a7a6a"), 0.015)
		k.flasche(Vector3(x - 0.4, 1.19, 0.12), 0.27, 0.038, Color("#3a6a34"), Color("#e0d4b0"), 8)
		k.dose(Vector3(x + 0.3, 1.19, 0.13), Color("#c8a02e"))
	# Klimagerät mit Rostfahne und Abluftrohr über der Tür
	k.quader(Vector3(-1.9, 3.3, 0.22), Vector3(0.95, 0.62, 0.42), Color("#a4a8b0"), 0.03)
	for i in 5:
		k.feld(Vector2(-2.0, 3.46 + i * 0.075), Vector2(0.55, 0.03), 0.435, Color("#2c2e36"))
	k.schliere(Vector2(-1.7, 3.28), 0.05, 1.1, 0.045, Color("#7a4a2a"))
	k.rohr(Vector3(1.8, 2.7, 0.2), Vector3(1.8, 5.3, 0.2), 0.16, STAHL, 9)
	k.rohr(Vector3(1.8, 2.75, 0.2), Vector3(1.8, 2.6, 0.55), 0.16, STAHL, 9)
	# Fassreihe mit Brett als Ablage an der Mauer
	k.stelle(Vector3(19.6, 0, -4.35))
	for x: float in [-0.95, 0.95]:
		k.drehteil(Vector3(x, 0, 0), [[0.0, 0.24], [0.08, 0.27], [0.45, 0.31], [0.82, 0.27], [0.9, 0.24]], k.schwanke(Color("#7a5232"), 0.1), 11)
		for y: float in [0.14, 0.7]:
			k.drehteil(Vector3(x, y, 0), [[0.0, 0.295], [0.05, 0.3]], Color("#4a4650"), 11)
	for i in 3:
		k.quader(Vector3(0, 0.9, -0.19 + i * 0.19), Vector3(2.7, 0.045, 0.17), k.schwanke(Color("#9a6a40"), 0.12), 0.008)
	k.gelage(Vector3(0, 0.945, 0), Vector2(2.3, 0.4), 12)
	# Alte Reifen, Besen, Bretter in der Ecke
	k.stelle(Vector3(16.2, 0, -4.2))
	for i in 3:
		k.drehteil(Vector3(0.5 + 0.04 * (i % 2), i * 0.19, 0), [[0.0, 0.22], [0.02, 0.34], [0.16, 0.34], [0.18, 0.22], [0.09, 0.18]], Color("#26242c"), 13)
	for i in 4:
		k.rohr(Vector3(1.15 + i * 0.1, 0, 0.1), Vector3(1.25 + i * 0.13, 1.9 - i * 0.2, -0.52), 0.035, k.schwanke(Color("#8a6040"), 0.2), 4)


static func _kreis(r: float, n: int) -> PackedVector2Array:
	var p := PackedVector2Array()
	for i in n:
		p.append(Vector2.from_angle(TAU * i / n) * r)
	return p


static func _haus(k: Kulisse, o: Vector3, b: float, h: float) -> void:
	k.stelle(o)
	k.quader(Vector3.ZERO, Vector3(b, h, 4.0), Color("#2c2838").lerp(Color("#3a2c34"), k.zufall.randf()))
	k.quader(Vector3(0, h, 0), Vector3(b + 0.3, 0.2, 4.3), Color("#201c2a"))
	k.quader(Vector3(b * 0.25, h, 0.4), Vector3(0.5, 0.9, 0.5), Color("#3a2a2c"))
	k.stoff = "hell"
	for y in range(2, int(h / 1.5)):
		for s: float in [-1.0, 1.0]:
			for i in 3:
				if k.zufall.randf() < 0.45:
					k.quader(Vector3(s * (b / 2.0), y * 1.5, -1.3 + i * 1.3), Vector3(0.05, 0.8, 0.55), Color("#ffca7a").darkened(k.zufall.randf() * 0.4))
				if k.zufall.randf() < 0.45:
					k.quader(Vector3(-b * 0.32 + i * b * 0.32, y * 1.5, s * 2.0), Vector3(0.55, 0.8, 0.05), Color("#ffca7a").darkened(k.zufall.randf() * 0.4))
	k.stoff = "matt"


static func _palettenbank(k: Kulisse) -> void:
	for y: float in [0.0, 0.14, 0.28]:
		for i in 6:
			k.quader(Vector3(0, y + 0.08, -0.35 + i * 0.14), Vector3(2.4, 0.025, 0.1), k.schwanke(Color("#a87a4a"), 0.12))
		for x: float in [-1.1, 0.0, 1.1]:
			k.quader(Vector3(x, y, 0), Vector3(0.1, 0.08, 0.8), Color("#7a5632"))
	for i in 5:
		k.quader(Vector3(0, 0.45 + i * 0.12, -0.42), Vector3(2.4, 0.1, 0.03), k.schwanke(Color("#a87a4a"), 0.12))
	for i in 3:
		k.quader(Vector3(-0.8 + i * 0.8, 0.39, 0.02), Vector3(0.74, 0.11, 0.7), [Color("#8a3a4a"), Color("#3a6a6a"), Color("#a8803a")][i], 0.04)


static func _kasten(k: Kulisse, o: Vector3, ton: Color) -> void:
	k.quader(o, Vector3(0.42, 0.27, 0.32), ton, 0.02)
	k.quader(o + Vector3(0, 0.1, 0.162), Vector3(0.24, 0.09, 0.01), ton.lightened(0.5))
	for i in 4:
		for j in 3:
			k.drehteil(o + Vector3(-0.15 + i * 0.1, 0.24, -0.1 + j * 0.1), [[0.0, 0.03], [0.05, 0.014], [0.09, 0.014]], Color("#5a3018"), 5)


# --- Chill-Ecke, Eingang, Fassecke --------------------------------------------

static func _ecken(k: Kulisse) -> void:
	# Teppich und Kissen
	k.stelle(Vector3(12.2, 0.0, 8.5))
	for r: Array in [[3.6, 3.6, Color("#5a2230"), 0.013], [3.3, 3.3, Color("#c89a4a"), 0.0145], [3.1, 3.1, Color("#7a2f3c"), 0.016], [2.0, 2.0, Color("#2f5a5c"), 0.0175], [1.8, 1.8, Color("#8a3a44"), 0.019]]:
		k.matte(Vector3(0, r[3], 0), Vector2(r[0], r[1]), r[2])
	for i in 24:
		for s: float in [-1.0, 1.0]:
			k.matte(Vector3(-1.75 + i * 0.152, 0.012, s * 1.88), Vector2(0.03, 0.18), Color("#d8c8a0"))
	for p: Array in [[Vector3(2.0, 0, -2.2), Color("#c8803a")], [Vector3(1.5, 0, -2.7), Color("#3a6a7a")], [Vector3(2.1, 0.16, -2.5), Color("#a83a5a")]]:
		k.drehteil(p[0], [[0.0, 0.26], [0.09, 0.34], [0.18, 0.26]], p[1], 8)
	# Regal mit Lavalampe, Büchern, Pflanze
	k.stelle(Vector3(14.6, 0, 5.5), -90)
	for y: float in [0.0, 0.45, 0.9, 1.35]:
		k.quader(Vector3(0, y, 0), Vector3(1.3, 0.04, 0.34), HOLZ.lightened(0.05))
	for x: float in [-0.65, 0.65]:
		k.quader(Vector3(x, 0, 0), Vector3(0.05, 1.42, 0.34), HOLZ)
	for y: float in [0.04, 0.49]:
		var x := -0.58
		while x < 0.5:
			var b := k.zufall.randf_range(0.03, 0.07)
			k.quader(Vector3(x, y, 0.02), Vector3(b - 0.004, k.zufall.randf_range(0.22, 0.34), 0.22), BUNT[k.zufall.randi() % 5].darkened(0.45))
			x += b
	k.gelage(Vector3(0.1, 0.94, 0), Vector2(1.0, 0.24), 6)
	k.drehteil(Vector3(-0.35, 1.39, 0), [[0.0, 0.07], [0.1, 0.05]], STAHL, 8)
	k.stoff = "hell"
	k.drehteil(Vector3(-0.35, 1.49, 0), [[0.0, 0.05], [0.14, 0.075], [0.32, 0.035]], Color("#ff5a6a"), 8)
	k.stoff = "matt"
	k.drehteil(Vector3(-0.35, 1.81, 0), [[0.0, 0.037], [0.08, 0.02]], STAHL, 8)
	k.pflanze(Vector3(0.3, 1.39, 0), 0.5)
	k.stelle(Vector3.ZERO)
	k.pflanze(Vector3(14.3, 0, 11.3), 1.7, Color("#5a4a6a"))
	k.pflanze(Vector3(-14.3, 0, 4.0), 1.5, Color("#6a3a34"))
	k.lichterkette(Vector3(14.75, 2.9, 6.6), Vector3(14.75, 2.9, 10.6), 0.35, BUNT, 0.3)
	k.lichterkette(Vector3(14.75, 2.9, 10.6), Vector3(11.4, 3.0, 11.8), 0.35, BUNT, 0.3)
	# Eingang: Läufer, Pult mit Stempel
	k.stelle(Vector3(-12, 0, 9.9))
	k.matte(Vector3(0, 0.012, 0), Vector2(1.7, 3.6), Color("#7a2430"))
	k.matte(Vector3(0, 0.0135, 0), Vector2(1.45, 3.35), Color("#9a2f3a"))
	k.lache(Vector3(0.3, 0.016, 0.6), 0.35, Color("#4a1a20"))
	# Fässer und Kästen an der Nordwand
	k.stelle(Vector3.ZERO)
	for p: Vector3 in [Vector3(-12.6, 0, -11.3), Vector3(-12.1, 0, -11.35), Vector3(-12.35, 0.55, -11.3), Vector3(-13.2, 0, -11.35)]:
		k.drehteil(p, [[0.0, 0.2], [0.04, 0.22], [0.16, 0.22], [0.18, 0.24], [0.21, 0.22], [0.34, 0.22], [0.36, 0.24], [0.39, 0.22], [0.5, 0.22], [0.54, 0.2]], STAHL.lightened(0.05), 10)
	for i in 6:
		_kasten(k, Vector3(-11.3 + (i / 3) * 0.48, (i % 3) * 0.29, -11.4), [Color("#a8402f"), Color("#2f5a8a"), Color("#3f7a4a")][(i * 2) % 3])
	# Kisten neben der Backstage-Tür
	_flightcase(k, Vector3(14.2, 0, -11.2), Vector3(1.0, 0.9, 0.8))
	_flightcase(k, Vector3(14.3, 0.9, -11.25), Vector3(0.7, 0.55, 0.6), 12, Color("#5a2a34"))
	_flightcase(k, Vector3(8.7, 0, -11.35), Vector3(0.8, 1.1, 0.7), -6)
	# Podest: Teppich, Ringlicht
	k.stelle(Vector3(9.2, 0.45, -2))
	k.matte(Vector3(0, 0.004, 0), Vector2(1.5, 1.5), Color("#d86a9a"))
	k.stelle(Vector3(9.2, 0, -2))
	for s: float in [-1.0, 1.0]:
		k.stoff = "hell"
		k.quader(Vector3(s * 0.805, 0.36, 0), Vector3(0.015, 0.03, 1.55), Color("#ff7ac0"))
		k.quader(Vector3(0, 0.36, s * 0.805), Vector3(1.55, 0.03, 0.015), Color("#ff7ac0"))
		k.stoff = "matt"
