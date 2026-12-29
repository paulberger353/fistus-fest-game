class_name ClubHalle
extends Object
## Was die großen Bodenflächen der Halle und der Klos füllt: kaputter Bulle, Absperrgitter vor der Bühne, roter Teppich
## zur Backstage-Tür, Putzwagen. Nur im Club, auf der Bühne (Zone 4) bleibt der Boden davor frei.

const BULLE := Vector3(11.3, 0, 2.3)
const PUTZWAGEN := Vector3(2.7, 0, 15.3)
const TROMMEL := Vector3(-6.9, 0, -10.2)
## Mitte der Gitter vor der Bühne, jedes 2 m breit
const GITTER := [-5.0, -2.8, 2.8, 5.0]
const VOR_DER_BUEHNE := -11.1
const STAHL := Color("#b4bac4")


static func stelle_auf(bau: Bau) -> void:
	var bulle := bau.ding("bulle", BULLE, Vector3(0.7, 1.35, 1.7), 3, "tisch_kippt")
	bulle.mit(Einrichtung.hole("bulle", 11, _bulle))
	bau.tafel(Texte.text("schild.bulle"), Vector3(14.76, 3.35, 3.2), -90, 0.17, Color("#ffe0a0"), Color("#5a2430"))
	bau.licht(Vector3(11.0, 3.0, 2.2), Color("#ffc890"), 2.4, 5.0)
	var wagen := bau.ding("putzwagen", PUTZWAGEN, Vector3(0.6, 0.95, 1.0), 2, "metall_kippt")
	wagen.mit(Einrichtung.hole("putzwagen", 12, _putzwagen))
	bau.ding("kabeltrommel", TROMMEL, Vector3(0.9, 0.7, 0.9), 2, "tisch_kippt").mit(Einrichtung.hole("kabeltrommel_club", 13, _trommel))
	for x: float in GITTER:
		bau.sperre(Vector3(x, 0, VOR_DER_BUEHNE), Vector3(2.0, 1.1, 0.3))
	Kulisse.haenge_an(bau.fest, Kulisse.hole("club_hallenboden", 14, _boden), true)


## Mechanischer Bulle auf seinem Ständer, nach vorn weggesackt
static func _bulle(k: Kulisse) -> void:
	var fell := Color("#6a4030")
	k.walze(Vector3.ZERO, 0.34, 0.1, STAHL.darkened(0.3), 10)
	k.walze(Vector3(0, 0.1, 0), 0.12, 0.55, STAHL, 8)
	k.stelle(Vector3(0, 0.62, 0.05), 0, -13)
	k.stoff = "matt"
	k.quader(Vector3(0, 0.0, 0.05), Vector3(0.62, 0.5, 1.15), fell, 0.12)
	k.quader(Vector3(0, 0.06, -0.5), Vector3(0.5, 0.46, 0.35), fell.darkened(0.12), 0.1)
	# Kopf mit Maul, Hörnern und zwei verschieden großen Augen
	k.quader(Vector3(0, 0.2, -0.78), Vector3(0.4, 0.36, 0.34), fell.lightened(0.06), 0.07)
	k.quader(Vector3(0, 0.17, -0.97), Vector3(0.3, 0.2, 0.14), Color("#c89a84"), 0.04)
	for s: float in [-1.0, 1.0]:
		k.rohr(Vector3(s * 0.17, 0.5, -0.74), Vector3(s * 0.36, 0.56, -0.78), 0.05, Color("#e0d4b4"), 6)
		k.rohr(Vector3(s * 0.36, 0.56, -0.78), Vector3(s * 0.4, 0.74, -0.86), 0.032, Color("#e0d4b4"), 5)
		k.quader(Vector3(s * 0.11, 0.41, -0.955), Vector3(0.09 if s > 0 else 0.06, 0.08, 0.02), Color("#f0ead8"))
		k.quader(Vector3(s * 0.1, 0.42, -0.968), Vector3(0.03, 0.03, 0.01), Color("#1a1416"))
		k.quader(Vector3(s * 0.08, 0.25, -1.045), Vector3(0.04, 0.03, 0.01), Color("#4a2a26"))
	# Sattel, Griff, Schwanz aus Tau, Flicken aus Klebeband
	k.quader(Vector3(0, 0.49, 0.1), Vector3(0.66, 0.05, 0.5), Color("#a83a2e"), 0.02)
	k.quader(Vector3(0, 0.54, 0.32), Vector3(0.44, 0.12, 0.07), Color("#8a2f26"), 0.03)
	k.rohr(Vector3(0, 0.53, -0.14), Vector3(0, 0.68, -0.16), 0.03, Color("#d8b04a"), 6)
	k.rohr(Vector3(0, 0.4, 0.6), Vector3(0.1, 0.02, 0.82), 0.025, Color("#d8c8a0"), 5)
	for p: Array in [[0.315, 0.2, 0.3], [-0.315, 0.28, -0.05]]:
		k.quader(Vector3(p[0], p[1], p[2]), Vector3(0.012, 0.07, 0.26), Color("#c8ccd0"), 0.0, 8)
		k.quader(Vector3(p[0], p[1] - 0.05, p[2]), Vector3(0.014, 0.18, 0.06), Color("#b4b8bc"))
	k.stelle(Vector3.ZERO)


## Eimer, Wringer, Wischmopp, Klopapier und das Schild, das keiner liest
static func _putzwagen(k: Kulisse) -> void:
	var gelb := Color("#d8a82a")
	for x: float in [-0.24, 0.24]:
		for z: float in [-0.42, 0.42]:
			k.walze(Vector3(x, 0, z), 0.05, 0.05, Color("#2a2a30"), 6)
			k.rohr(Vector3(x, 0.05, z), Vector3(x, 0.92, z), 0.018, STAHL, 5)
	k.quader(Vector3(0, 0.1, 0), Vector3(0.56, 0.04, 0.96), STAHL.darkened(0.2))
	k.quader(Vector3(0, 0.56, 0.22), Vector3(0.56, 0.04, 0.5), STAHL.darkened(0.1))
	k.drehteil(Vector3(0, 0.14, -0.2), [[0.0, 0.18], [0.34, 0.23], [0.35, 0.2], [0.3, 0.19]], gelb, 9)
	k.quader(Vector3(0, 0.44, -0.2), Vector3(0.3, 0.14, 0.2), gelb.darkened(0.2), 0.03)
	k.quader(Vector3(0, 0.14, 0.26), Vector3(0.42, 0.34, 0.38), Color("#3a5a8a"), 0.05)
	for i in 4:
		k.walze(Vector3(-0.16 + (i % 2) * 0.16, 0.6 + (i / 2) * 0.1, 0.12 + (i % 3) * 0.05), 0.06, 0.1, Color("#e8e4d8"), 8)
	k.flasche(Vector3(0.18, 0.6, 0.34), 0.26, 0.04, Color("#3a8a6a"))
	k.flasche(Vector3(0.05, 0.6, 0.38), 0.22, 0.045, Color("#c84a7a"))
	k.rohr(Vector3(0.08, 0.35, -0.22), Vector3(-0.3, 1.62, -0.36), 0.016, Color("#b88a4a"), 5)
	k.drehteil(Vector3(-0.3, 1.5, -0.36), [[0.0, 0.05], [0.1, 0.13], [0.2, 0.03]], Color("#c8c4b0"), 7)


static func _trommel(k: Kulisse) -> void:
	var holz := Color("#a87a48")
	k.walze(Vector3(0, 0, 0), 0.45, 0.06, holz, 12)
	k.walze(Vector3(0, 0.06, 0), 0.3, 0.54, Color("#26242c"), 12)
	for i in 5:
		k.drehteil(Vector3(0, 0.08 + i * 0.105, 0), [[0.0, 0.3], [0.045, 0.345], [0.09, 0.3]], Color("#2e2c36") if i % 2 else Color("#c8502e"), 12)
	k.walze(Vector3(0, 0.62, 0), 0.45, 0.06, holz.lightened(0.05), 12)
	k.becher(Vector3(0.2, 0.68, 0.1))
	k.dose(Vector3(-0.1, 0.68, -0.18), Color("#3a7ab0"))
	k.lache(Vector3(-0.1, 0.684, 0.12), 0.12, Color("#5a3a20"), 8)


static func _boden(k: Kulisse) -> void:
	# Fallmatten um den Bullen, eine ist verrutscht
	for i in 9:
		if i == 4:
			continue
		var o := Vector3((i % 3 - 1) * 1.02, 0, (i / 3 - 1) * 1.02)
		k.stelle(BULLE + o + (Vector3(0.22, 0, 0.1) if i == 8 else Vector3.ZERO), 14.0 if i == 8 else 0.0)
		k.quader(Vector3.ZERO, Vector3(1.0, 0.035, 1.0), k.schwanke(Color("#2f5a9a") if i % 2 else Color("#a83a34"), 0.1), 0.02)
	k.stelle(BULLE)
	k.quader(Vector3.ZERO, Vector3(1.0, 0.03, 1.0), Color("#3a3a44"))
	# Schaltkasten für den Bullen, das Kabel ist herausgerissen
	k.stelle(BULLE + Vector3(1.75, 0, -1.0), 20)
	k.quader(Vector3.ZERO, Vector3(0.34, 0.95, 0.26), Color("#c8942e"), 0.03)
	k.quader(Vector3(0, 0.95, 0), Vector3(0.38, 0.05, 0.3), Color("#3a3a44"), 0.01)
	k.walze(Vector3(0.0, 1.0, 0.02), 0.05, 0.05, Color("#d83a2e"), 8)
	k.stelle(Vector3.ZERO)
	k.rohr(BULLE + Vector3(1.6, 0.02, -0.9), BULLE + Vector3(0.5, 0.045, -0.4), 0.018, Color("#1c1c22"), 5)
	# Absperrgitter
	for x: float in GITTER:
		k.stelle(Vector3(x, 0, VOR_DER_BUEHNE), k.zufall.randf_range(-3.0, 3.0))
		for y: float in [0.16, 1.05]:
			k.rohr(Vector3(-0.98, y, 0), Vector3(0.98, y, 0), 0.034, STAHL, 6)
		for i in 13:
			k.rohr(Vector3(-0.98 + i * 0.1633, 0.16, 0), Vector3(-0.98 + i * 0.1633, 1.05, 0), 0.034 if i % 12 == 0 else 0.015, STAHL.darkened(0.08), 4)
		for s: float in [-0.7, 0.7]:
			k.quader(Vector3(s, 0, 0), Vector3(0.05, 0.03, 0.55), STAHL.darkened(0.25))
			k.quader(Vector3(s, 0.0, 0), Vector3(0.04, 0.18, 0.04), STAHL.darkened(0.25))
	k.stelle(Vector3(-2.8, 0.42, VOR_DER_BUEHNE + 0.03))
	k.quader(Vector3.ZERO, Vector3(1.2, 0.42, 0.02), Color("#d8c89a"), 0.0, 0)
	k.stelle(Vector3(5.2, 0.7, VOR_DER_BUEHNE), 4)
	k.quader(Vector3.ZERO, Vector3(0.5, 0.4, 0.12), Color("#4a6a3a"), 0.04)
	# Bodenscheinwerfer und Kabel zwischen den Gittern
	k.stelle(Vector3.ZERO)
	for x: float in [-7.3, 0.0, 7.0]:
		k.scheinwerfer(Vector3(x, 0.25, VOR_DER_BUEHNE), Vector3(x * 0.8, 3.0, -8.0), Color("#ff7ac0") if x != 0.0 else Color("#7ad0ff"), 0.9)
	var a := Vector3(-6.9, 0.02, -10.2)
	for p: Vector3 in [Vector3(-6.2, 0.02, -10.7), Vector3(-5.0, 0.02, -10.6), Vector3(-3.7, 0.02, -10.95), Vector3(-1.2, 0.02, -10.8), Vector3(0.0, 0.02, -11.2)]:
		k.rohr(a, p, 0.02, Color("#1c1a22"), 5)
		a = p
	# Roter Teppich zur Backstage-Tür, abgetreten, mit Pfeilen aus Klebeband
	k.stelle(Vector3(11, 0, -8.6), 1.5)
	k.matte(Vector3(0, 0.011, 0), Vector2(2.1, 6.4), Color("#c8963a"))
	k.matte(Vector3(0, 0.0125, 0), Vector2(1.9, 6.4), Color("#8a2230"))
	for i in 7:
		k.lache(Vector3(k.zufall.randf_range(-0.7, 0.7), 0.0145, k.zufall.randf_range(-2.8, 2.8)), k.zufall.randf_range(0.1, 0.32), [Color("#6a1826"), Color("#a03a40"), Color("#4a141e")][i % 3], 7)
	for z: float in [1.9, 0.3]:
		for s: float in [-1.0, 1.0]:
			k.matte(Vector3(s * 0.17, 0.0165, z), Vector2(0.09, 0.6), Color("#e0d8b8"), s * 38.0)
	# Kordelständer an der Wand, eine Kordel hängt durch
	k.stelle(Vector3.ZERO)
	for x: float in [9.75, 12.35]:
		for z: float in [-11.4, -10.2]:
			k.drehteil(Vector3(x, 0, z), [[0.0, 0.16], [0.03, 0.16], [0.06, 0.03], [0.95, 0.025], [0.97, 0.05], [1.04, 0.02]], Color("#c8a04a"), 8)
		var vor := Vector3(x, 0.92, -11.4)
		for i in range(1, 6):
			var t := i / 5.0
			var p := Vector3(x, 0.92 - sin(t * PI) * 0.28, lerpf(-11.4, -10.2, t))
			k.rohr(vor, p, 0.025, Color("#a02838"), 5)
			vor = p
	# Nass, und das seit Freitag
	k.stelle(PUTZWAGEN + Vector3(-1.0, 0, 0.7), 25)
	k.lache(Vector3(0.3, 0.012, -0.6), 0.8, Color("#5a7a84"), 11)
	for s: float in [-1.0, 1.0]:
		k.viereck(Vector3(-0.15, 0, s * 0.16), Vector3(0.15, 0, s * 0.16), Vector3(0.1, 0.62, s * 0.01), Vector3(-0.1, 0.62, s * 0.01), Color("#e0b82e"))
		k.viereck(Vector3(0.15, 0, s * 0.16), Vector3(-0.15, 0, s * 0.16), Vector3(-0.1, 0.62, s * 0.01), Vector3(0.1, 0.62, s * 0.01), Color("#c89a20"))


## Flicken, Nähte, Kissen und ein Loch, aus dem der Schaumstoff schaut. Lehne bei −z, Sitzfläche 0,52 m hoch.
static func sofa(k: Kulisse) -> void:
	for x: float in [-0.36, 0.36]:
		k.quader(Vector3(x, 0.522, 0.02), Vector3(0.012, 0.006, 0.76), Color("#3a221c"))
	for x: float in [-0.7, 0.0, 0.7]:
		k.kugel(Vector3(x, 0.74, -0.2), 0.022, Color("#3a221c"), 5)
	for p: Array in [[Vector3(-0.62, 0.521, 0.18), Vector2(0.24, 0.2), Color("#5a7a4a"), 12.0], [Vector3(0.08, 0.521, 0.28), Vector2(0.18, 0.2), Color("#3a5a8a"), -8.0], [Vector3(-0.15, 0.521, -0.05), Vector2(0.16, 0.14), Color("#c89a3a"), 30.0]]:
		k.stelle(p[0], p[3])
		k.quader(Vector3.ZERO, Vector3(p[1].x, 0.007, p[1].y), p[2])
		for i in 4:
			for s: float in [-1.0, 1.0]:
				k.quader(Vector3((i - 1.5) * p[1].x * 0.27, 0.004, s * p[1].y * 0.5), Vector3(0.012, 0.007, 0.05), Color("#e8dcc0"))
	# Vorn ein Flicken und der aufgeplatzte Bezug
	k.stelle(Vector3(-0.45, 0.2, 0.428), 0, 0, 7)
	k.quader(Vector3.ZERO, Vector3(0.26, 0.2, 0.014), Color("#8a4a6a"))
	k.stelle(Vector3(0.25, 0.3, 0.425))
	for i in 6:
		k.kugel(Vector3(-0.12 + i * 0.048, sin(i * 2.1) * 0.02, 0.004), 0.035, Color("#e0cc8a"), 5)
	# Zwei Kissen, eins davon nass
	k.stelle(Vector3(-0.82, 0.52, -0.1), 24, -24)
	k.quader(Vector3.ZERO, Vector3(0.42, 0.4, 0.14), Color("#c8803a"), 0.06)
	k.quader(Vector3(0, 0.1, 0.072), Vector3(0.2, 0.2, 0.006), Color("#e8c87a"))
	k.stelle(Vector3(-0.4, 0.52, -0.12), -10, -20)
	k.quader(Vector3.ZERO, Vector3(0.38, 0.36, 0.13), Color("#3a7a80"), 0.06)
	k.stelle(Vector3.ZERO)
	# Pizzakarton als Beistelltisch, seit Tagen
	k.stelle(Vector3(-0.05, 0.525, 0.1), 15)
	k.quader(Vector3.ZERO, Vector3(0.34, 0.04, 0.34), Color("#d8c4a0"), 0.0)
	k.lache(Vector3(0, 0.045, 0), 0.1, Color("#a8602e"), 8)
	k.stelle(Vector3.ZERO)


## Neben den Tütchen: zwei Linien, eine halbe, die Karte und ein Zettel, der als Röhrchen dient
static func pulver(k: Kulisse) -> void:
	var weiss := Color("#fae3e3")
	k.matte(Vector3(0, 0.003, 0), Vector2(0.24, 0.17), Color("#2c3038"), 8)
	for l: Array in [[-0.05, 0.12], [-0.015, 0.12], [0.02, 0.05]]:
		for i in 6:
			k.quader(Vector3(l[0] + k.zufall.randf_range(-0.002, 0.002), 0.004, -l[1] / 2.0 + (i + 0.5) * l[1] / 6.0), Vector3(0.011, k.zufall.randf_range(0.004, 0.007), l[1] / 5.0), k.schwanke(weiss, 0.05), 0.002)
	k.drehteil(Vector3(0.065, 0.004, 0.03), [[0.0, 0.03], [0.008, 0.018], [0.014, 0.004]], Color("#e0bdbd"), 9)
	k.quader(Vector3(0.06, 0.004, -0.045), Vector3(0.085, 0.002, 0.054), Color("#3a7ab0"), 0.0, 24)
	k.quader(Vector3(0.06, 0.006, -0.055), Vector3(0.07, 0.001, 0.012), Color("#e8c050"), 0.0, 24)
	k.rohr(Vector3(-0.1, 0.012, -0.05), Vector3(-0.085, 0.012, 0.045), 0.007, Color("#8ab08a"), 7)
