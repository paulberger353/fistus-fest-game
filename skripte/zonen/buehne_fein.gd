class_name BuehneFein
## Feines auf den Bühnen: Nägel in den Dielen, Klebeband, Beschläge am Gestänge, Saum am Vorhang, dazu das DJ-Pult.
## klub ist die Bühne in Zone 2, haupt die Hauptbühne in Zone 4, pult hängt am Netz djpult. Hingestellt wird in ClubFein.

const B := 1.0
const STAHL := ClubKulisse.STAHL
const SCHWARZ := ClubKulisse.SCHWARZ
const GOLD := Color("#d8a03c")
const KREPP := Color("#e8e0d0")


static func _r(k: Kulisse, a: float, b: float) -> float:
	return k.zufall.randf_range(a, b)


static func klub(k: Kulisse) -> void:
	k.stelle(Vector3.ZERO)
	_boden(k, Rect2(-7.8, -19.8, 15.6, 7.7), [Rect2(-2.5, -18, 5.0, 1.9)] as Array[Rect2], 90)
	_kante(k)
	for s: float in [-1.0, 1.0]:
		ClubFein.gestaenge(k, Vector3(s * 7.72, 1.05, -12.35), Vector3(s * 7.72, 6.9, -12.35), 0.32)
		_saum(k, s, range(24).map(func(i: int) -> float: return -12.8 - i * 0.29))
	ClubFein.gestaenge(k, Vector3(-7.7, 6.6, -12.35), Vector3(7.7, 6.6, -12.35), 0.34)
	ClubFein.gestaenge(k, Vector3(-7.6, 7.3, -16.4), Vector3(7.6, 7.3, -16.4), 0.32)
	for i in 7:
		ClubFein.strahlerzubehoer(k, Vector3(-6 + i * 2.0, 6.25, -12.3), Vector3(-4 + i * 1.3, 1, -16.5), 1.2)
		ClubFein.strahlerzubehoer(k, Vector3(-6 + i * 2.0, 6.95, -16.4), Vector3(-5 + i * 1.6, 1, -14), 1.1)


static func haupt(k: Kulisse) -> void:
	k.stelle(Vector3.ZERO)
	_boden(k, Rect2(-7.8, -31.7, 15.6, 19.6), [Rect2(-2.6, -30.8, 5.2, 1.6), Rect2(-1.0, -25.5, 3.2, 1.9), Rect2(-4.6, -24.6, 2.0, 2.0), Rect2(3.4, -27.2, 2.0, 2.0)] as Array[Rect2], 210)
	_kante(k)
	ClubFein.gestaenge(k, Vector3(-7.7, 7.6, -13.0), Vector3(7.7, 7.6, -13.0), 0.34)
	for z: float in [-19.4, -26.4]:
		ClubFein.gestaenge(k, Vector3(-7.6, 7.3, z), Vector3(7.6, 7.3, z), 0.32)
	for i in 7:
		ClubFein.strahlerzubehoer(k, Vector3(-6 + i * 2.0, BuehnenPlan.OBEN - 0.42, -13.75), Vector3(-4 + i * 1.3, B, -18.5), 1.1)
		ClubFein.strahlerzubehoer(k, Vector3(-6 + i * 2.0, 6.95, -19.4), Vector3(-5 + i * 1.6, B, -16), 1.1)
	for s: float in [-1.0, 1.0]:
		_saum(k, s, range(62).map(func(i: int) -> float: return -13.9 - i * 0.285).filter(func(z: float) -> bool: return z > -17.9 or z < -21.1))


## Nägel, Kratzer, Klebeband in Resten, Kleinkram
static func _boden(k: Kulisse, f: Rect2, frei: Array[Rect2], zahl: int) -> void:
	ClubFein.naegel(k, f, B + 0.008, 0.34, 1.6, frei, Color("#17121a"))
	k.lage = Transform3D(Basis(Vector3.RIGHT, -PI / 2.0), Vector3(0, B + 0.0095, 0))
	for i in zahl * 2:
		var p := Vector2(_r(k, f.position.x, f.end.x), -_r(k, f.position.y, f.end.y))
		match i % 4:
			0, 1: k.feld(p, Vector2(_r(k, 0.1, 0.6), 0.007), 0.0, Color("#5c4a54"), _r(k, -35, 35))
			2: k.klecks(p, Vector2(0.026, 0.013), 0.0002, Color("#1c151c"), 7)
			3: k.feld(p, Vector2(_r(k, 0.06, 0.2), 0.05), 0.0006, Feinbau.eine(k, [KREPP, GOLD, Color("#c43a4a"), Color("#4ab0a0")]), _r(k, 0, 180))
	k.stelle(Vector3.ZERO)
	Feinbau.streu(k, f, zahl, ["kippe", "konfetti", "korken", "papier", "zettel", "konfetti"], B + 0.0125, frei)


## Vorderkante: Riffelblech, Schrauben, Aufkleber aus der ersten Reihe
static func _kante(k: Kulisse) -> void:
	for i in 160:
		k.lage = Transform3D(Basis(Vector3.RIGHT, -PI / 2.0) * Basis(Vector3.BACK, 0.7 if i % 2 else -0.7), Vector3(-7.95 + i * 0.1, 1.0165, -11.965 - 0.02 * (i % 2)))
		k.feld(Vector2.ZERO, Vector2(0.05, 0.01), 0.0, STAHL.lightened(0.22))
	k.stelle(Vector3(0, 0, -11.94))
	for i in 10:
		var x := -7.2 + i * 1.6
		Feinbau.schrauben(k, Feinbau.ecken(Vector2(x, 0.46), Vector2(1.5, 0.6), 0.04), 0.002, 0.012, STAHL)
		if i % 3 != 1:
			Feinbau.aufkleber(k, Vector2(x + _r(k, -0.6, 0.6), _r(k, 0.3, 0.6)), _r(k, 0.08, 0.14), 0.024)
	k.stelle(Vector3.ZERO)


## Vorhang: goldene Borte mit Fransen, hier und da ein Flicken
static func _saum(k: Kulisse, s: float, tiefen: Array) -> void:
	for i in tiefen.size():
		k.stelle(Vector3(s * (7.66 - (i % 2) * 0.12), B, tiefen[i]), -s * 90.0)
		k.quader(Vector3(0, 0.1, 0.052), Vector3(0.285, 0.035, 0.006), GOLD, 0.002)
		for j in 7:
			k.kasten(Vector3(-0.13 + j * 0.043, 0.052, 0.054), Vector3(0.012, 0.09, 0.005), k.schwanke(GOLD, 0.2))
		if i % 6 == 2:
			k.feld(Vector2(0, _r(k, 0.6, 1.9)), Vector2(0.14, 0.14), 0.056, Color("#6a1c28"), _r(k, -20, 20))
	k.stelle(Vector3.ZERO)


## DJ-Pult im Maß des Netzes djpult: Plattenspieler, Mischer, Klapprechner, Beschläge, hinten Platten und Verstärker
static func pult(k: Kulisse) -> void:
	k.stelle(Vector3.ZERO)
	for s: float in [-1.0, 1.0]:
		var m := Vector3(s * 0.85, 1.24, 0)
		k.drehteil(m, [[0.0, 0.236], [0.012, 0.236], [0.016, 0.23]], STAHL.lightened(0.1), 30)
		for i in 40:
			var w := TAU * i / 40.0
			k.kasten(m + Vector3(cos(w) * 0.2365, 0.006, sin(w) * 0.2365), Vector3(0.004, 0.005, 0.012), KREPP, Basis(Vector3.UP, -w))
		for r in 7:
			k.drehteil(m + Vector3(0, 0.0201 + r * 0.0004, 0), [[0.0, 0.215 - r * 0.02], [0.0006, 0.215 - r * 0.02]], Color("#201c2a") if r % 2 else Color("#0f0d15"), 28)
		var arm := m + Vector3(0.255, 0.012, -0.19)
		k.drehteil(arm, [[0.0, 0.034], [0.018, 0.034], [0.022, 0.02], [0.05, 0.02]], STAHL, 14)
		k.rohr(arm + Vector3(0.012, 0.046, -0.07), arm + Vector3(-0.02, 0.046, 0.18), 0.005, STAHL.lightened(0.35), 8)
		k.rohr(arm + Vector3(-0.02, 0.046, 0.18), arm + Vector3(-0.085, 0.036, 0.25), 0.005, STAHL.lightened(0.35), 8)
		k.quader(m + Vector3(0.272, 0.0, 0.13), Vector3(0.03, 0.003, 0.2), SCHWARZ.lightened(0.12))
		k.quader(m + Vector3(0.272, 0.003, 0.11), Vector3(0.026, 0.012, 0.016), STAHL.lightened(0.3), 0.003)
		k.quader(m + Vector3(-0.262, 0, 0.23), Vector3(0.05, 0.008, 0.04), STAHL.lightened(0.2), 0.003)
		ClubFein._hell(k, func() -> void: k.kugel(m + Vector3(-0.262, 0.012, 0.17), 0.007, Color("#ff4a3a"), 6))
	# Mischer: Drehknöpfe, Schieber, Pegel, Überblender
	var y := 1.261
	for a in 4:
		var x := -0.147 + a * 0.13
		for b in 3:
			k.drehteil(Vector3(x, y, -0.255 + b * 0.034), [[0.0, 0.013], [0.004, 0.012], [0.018, 0.01]], SCHWARZ.lightened(0.16), 10)
		k.quader(Vector3(x, y, 0.075), Vector3(0.007, 0.0015, 0.11), Color("#0c0a10"))
		k.quader(Vector3(x, y, 0.05 + 0.02 * ((a * 7) % 4)), Vector3(0.026, 0.014, 0.013), KREPP, 0.003)
	k.quader(Vector3(0, y, 0.225), Vector3(0.17, 0.0015, 0.008), Color("#0c0a10"))
	k.quader(Vector3(0.03, y, 0.225), Vector3(0.015, 0.016, 0.03), KREPP, 0.003)
	ClubFein._hell(k, func() -> void:
		for a in 2:
			for i in 10:
				k.kasten(Vector3(-0.275 + a * 0.545, y + 0.002, 0.12 - i * 0.022), Vector3(0.012, 0.003, 0.014), Color("#4ae07a") if i < 6 else Color("#ffc03a") if i < 8 else Color("#ff4a3a")))
	k.stelle(Vector3(1.45, 1.16, -0.12), 152)
	k.quader(Vector3(0, 0.0, 0), Vector3(0.32, 0.014, 0.21), STAHL.lightened(0.15), 0.004)
	for a in 11:
		for b in 4:
			k.kasten(Vector3(-0.125 + a * 0.025, 0.0155, b * 0.022 - 0.02), Vector3(0.02, 0.003, 0.017), SCHWARZ)
	k.kasten(Vector3(0, 0.115, -0.13), Vector3(0.32, 0.21, 0.008), STAHL.lightened(0.15), Basis(Vector3.RIGHT, -0.25))
	# Kanten mit Ecken und Schrauben, Griffe und Aufkleber an den Seiten
	k.stelle(Vector3.ZERO)
	for z: float in [-0.48, 0.52]:
		k.quader(Vector3(0, 1.1, z), Vector3(3.5, 0.062, 0.012), STAHL.darkened(0.1), 0.003)
	for s: float in [-1.0, 1.0]:
		k.quader(Vector3(s * 1.75, 1.1, 0.02), Vector3(0.012, 0.062, 1.0), STAHL.darkened(0.1), 0.003)
		for z: float in [-0.475, 0.515]:
			k.quader(Vector3(s * 1.74, 1.092, z), Vector3(0.07, 0.078, 0.07), STAHL.lightened(0.2), 0.014)
		k.stelle(Vector3(s * 1.7, 0, 0), s * 90.0)
		k.quader(Vector3(0, 0.62, 0.004), Vector3(0.24, 0.13, 0.014), SCHWARZ, 0.006)
		k.rohr(Vector3(-0.08, 0.685, 0.034), Vector3(0.08, 0.685, 0.034), 0.012, STAHL, 8)
		for i in 5:
			Feinbau.aufkleber(k, Vector2(_r(k, -0.35, 0.35), [0.2, 0.36, 0.5, 0.85, 0.95][i]), _r(k, 0.09, 0.15), 0.004)
		k.stelle(Vector3.ZERO)
	# Fassungen an beiden Enden jeder Leuchtröhre
	for i in 12:
		for h: float in [0.1, 1.0]:
			k.quader(Vector3(-1.5 + i * 0.273, h - 0.015, 0.462), Vector3(0.062, 0.03, 0.028), SCHWARZ, 0.005)
	k.stelle(Vector3(0, 0, -0.45), 180)
	for x: float in [-1.1, 0.0, 1.1]:
		BackstageWindfang.leistenrahmen(k, Vector2(x - 0.52, 0.08), Vector2(x + 0.52, 0.56), [[0.0, 0.0], [0.0, 0.03], [0.012, 0.036], [0.03, 0.02]], Color("#4a3a4a"))
	for f: float in [-1.1, 1.1]:
		var x := f - 0.48
		while x < f + 0.47:
			k.quader(Vector3(x, 0.11, 0.015), Vector3(0.007, _r(k, 0.3, 0.33), 0.03), k.schwanke(Feinbau.eine(k, Feinbau.BUNT), 0.2))
			x += _r(k, 0.0085, 0.014)
	for i in 3:
		k.quader(Vector3(0, 0.12 + i * 0.13, 0.015), Vector3(0.92, 0.115, 0.03), Color("#2a2a34"), 0.004)
		for j in 7:
			k.drehteil(Vector3(-0.3 + j * 0.07, 0.177 + i * 0.13, 0.03), [[0.0, 0.015], [0.014, 0.012]], STAHL, 9, Basis(Vector3.RIGHT, PI / 2.0))
	k.stelle(Vector3.ZERO)
