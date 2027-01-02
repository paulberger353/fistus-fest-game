class_name PultsaalFein
## Feines im Saal hinter dem Pult (Pultkulisse): Nägel und Abfall am Boden, Klemmen und Zubehör an den Traversen, Gitter
## vor den Boxen, Gläser an der Bar, Spuren an Wänden und Säulen. Maße aus Pultkulisse. Gebacken wird über RaumFein.

const BODEN := Pultkulisse.BODEN
const DECKE := Pultkulisse.DECKE
const OBEN := Pultkulisse.OBEN
const SEITE := Pultkulisse.SEITE
const RUECKEN := Pultkulisse.RUECKEN
const HINTEN := Pultkulisse.HINTEN
const BREIT := Pultkulisse.BREIT
const STAHL := ClubKulisse.STAHL
const SCHWARZ := ClubKulisse.SCHWARZ
const MESSING := ClubKulisse.MESSING
const CHROM := MoebelFein.CHROM


static func _r(k: Kulisse, a: float, b: float) -> float:
	return k.zufall.randf_range(a, b)


static func saal(k: Kulisse) -> void:
	_boden(k)
	_waende(k)
	_empore(k)
	_technik(k)
	_bar(k)


static func _boden(k: Kulisse) -> void:
	k.stelle(Vector3.ZERO)
	for f: Rect2 in [Rect2(-BREIT, 1.3, 3.0, 11.8), Rect2(9.0, 1.3, 3.0, 11.8), Rect2(-BREIT, 13.2, BREIT * 2.0, 9.0)]:
		ClubFein.naegel(k, f, BODEN + 0.006, 0.28, 1.3, [] as Array[Rect2], Color("#1a1216"))
		Feinbau.streu(k, f, int(f.get_area() * 1.6), ["korken", "kippe", "konfetti", "papier", "becher", "konfetti", "zettel"], BODEN + 0.01)
	# Stehtische am Rand: Messingband, Ascher, Deckel
	for i in 8:
		var s := -1.0 if i % 2 else 1.0
		var o := Vector3(s * (10.7 + 0.2 * (i % 3)), BODEN, 4.2 + (i / 2) * 4.3)
		MoebelFein.draht(k, o + Vector3(0, 1.07, 0), 0.362, 0.01, MESSING, 24)
		for j in 20:
			var w := TAU * j / 20.0
			k.kugel(o + Vector3(cos(w) * 0.37, 1.07, sin(w) * 0.37), 0.007, MESSING.lightened(0.2), 5)
		MoebelFein.ascher(k, o + Vector3(0, 1.09, 0), 0.05, 6)
		for j in 3:
			ClubFein._bierdeckel(k, o + Vector3(cos(j * 2.1 + 1.0) * 0.27, 1.0915, sin(j * 2.1 + 1.0) * 0.27))
		MoebelFein.draht(k, o + Vector3(0, 0.3, 0), 0.19, 0.011, CHROM, 18)
		for j in 3:
			k.rohr(o + Vector3(0, 0.3, 0), o + Vector3(cos(j * TAU / 3.0) * 0.19, 0.3, sin(j * TAU / 3.0) * 0.19), 0.008, CHROM, 5)


static func _waende(k: Kulisse) -> void:
	for s: float in [-1.0, 1.0]:
		k.stelle(Vector3(s * BREIT, BODEN, 14.0), 90.0 if s < 0 else -90.0)
		Feinbau.sockelleiste(k, -12.9, 12.9, 0.18, 0.06, Color("#3a2224"))
		RaumFein._wandspuren(k, -12.8, 12.8, 2.5, 0.8)
		Feinbau.kabel(k, range(17).map(func(i: int) -> Vector3: return Vector3(-12.8 + i * 1.6, 2.6, 0.06)), 0.014, SCHWARZ, 0.04)
		Feinbau.rohrleitung(k, [Vector3(-12.8, 6.1, 0.1), Vector3(12.8, 6.1, 0.1)], 0.05, Color("#8a5a3a"), 1.6)
	# Säulen: Kanten aus Blech, Schrauben, Fassung der Lichtleiste, Aufkleber
	for s: float in [-1.0, 1.0]:
		for i in 6:
			var o := Vector3(s * SEITE, BODEN, 2.6 + i * 3.8)
			k.stelle(o)
			for x: float in [-0.21, 0.21]:
				for z: float in [-0.21, 0.21]:
					k.quader(Vector3(x, 0.36, z), Vector3(0.035, 2.1, 0.035), STAHL.darkened(0.1), 0.006)
			for l: Array in [[Vector3(-s * 0.21, 0, 0), -s * 90.0], [Vector3(0, 0, -0.21), 180.0]]:
				k.stelle(o + l[0], l[1])
				for y: float in [0.47, 2.6]:
					k.quader(Vector3(0, y, 0.016), Vector3(0.12, 0.04, 0.05), SCHWARZ, 0.006)
				for x: float in [-0.07, 0.07]:
					k.quader(Vector3(x, 0.5, 0.008), Vector3(0.02, 2.1, 0.03), STAHL.darkened(0.25), 0.003)
				for j in 4:
					Feinbau.aufkleber(k, Vector2(0.13 if j % 2 else -0.13, 0.9 + j * 0.42), 0.085, 0.002)
				for x: float in [-0.25, 0.25]:
					Feinbau.schraube(k, Vector2(x, 0.24), 0.1, 0.014, CHROM)
	# Rückwand
	k.stelle(Vector3(0, BODEN, HINTEN), 180.0)
	RaumFein._wandspuren(k, -11.5, 11.5, 2.5, 0.4, false, [Rect2(-4.0, 0, 11.6, 2.5), Rect2(-9.0, 0, 3.0, 2.8)] as Array[Rect2])
	# Decke: Nieten an den Trägern, Flansche der Lüftung, Schellen
	k.stelle(Vector3.ZERO)
	for i in 7:
		var z := 3.0 + i * 3.9
		for j in 47:
			for y: float in [-0.38, -0.05]:
				k.kugel(Vector3(-11.5 + j * 0.5, DECKE + y, z - 0.132), 0.018, STAHL, 5)
	for x: float in [-7.4, 7.9]:
		for i in 9:
			for j in 10:
				var w := TAU * j / 10.0
				k.kugel(Vector3(x + cos(w) * 0.325, DECKE - 0.62 + sin(w) * 0.325, 2.395 + i * 2.9), 0.016, CHROM, 5)
		for i in 8:
			var z := 3.85 + i * 2.9
			k.quader(Vector3(x - signf(x) * 0.29, DECKE - 0.76, z), Vector3(0.05, 0.28, 0.6), STAHL.darkened(0.2), 0.008)
			for j in 7:
				k.quader(Vector3(x - signf(x) * 0.318, DECKE - 0.73 + j * 0.034, z), Vector3(0.01, 0.014, 0.52), SCHWARZ)


static func _empore(k: Kulisse) -> void:
	k.stelle(Vector3.ZERO)
	for s: float in [-1.0, 1.0]:
		for i in 14:
			var o := Vector3(s * SEITE, OBEN, 1.3 + i * 1.55)
			_pfosten(k, o)
			if i < 13:
				# Zwischen den Pfosten ein Gitter aus Zierstäben
				for j in range(1, 8):
					var p := o + Vector3(0, 0, j * 1.55 / 8.0)
					k.rohr(p, p + Vector3.UP * 0.5, 0.008, STAHL.lightened(0.05), 5)
					k.kugel(p + Vector3.UP * 0.27, 0.022, MESSING, 7)
		k.quader(Vector3(s * (SEITE - 0.025), OBEN - 0.05, 14.0), Vector3(0.03, 0.05, 26.0), Color("#7a5040"), 0.008)
		for i in 60:
			k.kugel(Vector3(s * (SEITE - 0.012), OBEN - 0.2, 1.3 + i * 0.43), 0.014, MESSING, 6)
	for i in 13:
		var o := Vector3(-SEITE + i * 1.565, OBEN, RUECKEN)
		_pfosten(k, o)
		if i < 12:
			for j in range(1, 8):
				var p := o + Vector3(j * 1.565 / 8.0, 0, 0)
				k.rohr(p, p + Vector3.UP * 0.5, 0.008, STAHL.lightened(0.05), 5)
				k.kugel(p + Vector3.UP * 0.27, 0.022, MESSING, 7)
	# Unterseite: Balken und Bohlenfugen
	for s: float in [-1.0, 1.0]:
		for i in 13:
			k.quader(Vector3(s * (SEITE + BREIT) / 2.0, OBEN - 0.34, 2.0 + i * 2.0), Vector3(BREIT - SEITE - 0.05, 0.12, 0.12), Color("#3c2620"), 0.01)
	for i in 9:
		k.quader(Vector3(-8.0 + i * 2.0, OBEN - 0.34, (RUECKEN + HINTEN) / 2.0), Vector3(0.12, 0.12, HINTEN - RUECKEN - 0.1), Color("#3c2620"), 0.01)


static func _pfosten(k: Kulisse, o: Vector3) -> void:
	k.drehteil(o, [[0.0, 0.06], [0.012, 0.058], [0.02, 0.032], [0.05, 0.03]], STAHL, 10)
	for y: float in [0.5, 1.0]:
		k.kugel(o + Vector3.UP * y, 0.042 if y > 0.6 else 0.032, STAHL.lightened(0.15), 9)
	for i in 4:
		k.kugel(o + Vector3(cos(i * PI / 2.0), 0, sin(i * PI / 2.0)) * 0.045 + Vector3.UP * 0.013, 0.008, CHROM, 5)


static func _technik(k: Kulisse) -> void:
	k.stelle(Vector3.ZERO)
	for i in 4:
		var z := 3.2 + i * 4.6
		ClubFein.gestaenge(k, Vector3(-SEITE, 4.75, z), Vector3(SEITE, 4.75, z), 0.32)
		for j in 7:
			ClubFein.strahlerzubehoer(k, Vector3(-7.2 + j * 2.4, 4.55, z), Vector3(-7.2 + j * 2.4 + (j - 3) * 0.5, BODEN, z + (1.5 if i % 2 else -1.5)), 1.15)
	for s: float in [-1.0, 1.0]:
		ClubFein.gestaenge(k, Vector3(s * 6.4, 4.75, 3.2), Vector3(s * 6.4, 4.75, 17.0), 0.28)
		for i in 6:
			k.stelle(Vector3(s * 7.7, 4.15 - i * 0.4, 1.7 + i * i * 0.022), s * -10.0, i * 3.2)
			for x: float in [-0.52, 0.52]:
				k.quader(Vector3(x, -0.01, 0), Vector3(0.02, 0.4, 0.5), STAHL, 0.004)
				for y: float in [0.05, 0.33]:
					k.kugel(Vector3(x, y, 0.2), 0.022, CHROM, 7)
					k.kugel(Vector3(x, y, -0.2), 0.022, CHROM, 7)
			for j in 30:
				k.kasten(Vector3(-0.48 + j * 0.033, 0.19, 0.362), Vector3(0.005, 0.34, 0.005), Color("#3a3844"))
			for j in 2:
				k.quader(Vector3(0, 0.01 + j * 0.35, 0.355), Vector3(1.03, 0.018, 0.02), STAHL.darkened(0.1), 0.003)
		for i in 3:
			k.stelle(Vector3(s * 8.3, BODEN, 1.75), s * -14.0)
			for y: float in [0.225, 0.675]:
				MoebelFein.gitter(k, Vector2(0, i * 0.92 + y), 0.18, 0.5, 5)
			for x: float in [-0.62, 0.62]:
				for z: float in [-0.42, 0.42]:
					for y: float in [0.01, 0.89]:
						MoebelFein.kugelecke(k, Vector3(x, i * 0.92 + y, z), Vector3(signf(x), 1.0 if y > 0.5 else -1.0, signf(z)), 0.085)
	k.stelle(Vector3.ZERO)
	# Technikpult: Reglerreihen, Schirmrahmen, Lampen, Kabelstrang
	for i in 40:
		k.quader(Vector3(2.75 + (i % 20) * 0.12, BODEN + 0.95, 18.5 + (i / 20) * 0.1), Vector3(0.03, 0.02, 0.05), Color("#d8d4c8") if i % 3 else Color("#c23a2a"), 0.004)
	for i in 3:
		k.stelle(Vector3(3.05 + i * 0.85, BODEN + 1.0, 18.735), 180)
		BackstageWindfang.leistenrahmen(k, Vector2(-0.325, -0.025), Vector2(0.325, 0.385), [[0.0, 0.0], [0.0, 0.02], [0.012, 0.026], [0.03, 0.012]], SCHWARZ)
	k.stelle(Vector3.ZERO)
	for i in 6:
		Feinbau.kabel(k, [Vector3(2.9 + i * 0.35, BODEN + 0.7, 19.26), Vector3(3.2 + i * 0.2, BODEN + 0.2, 19.4), Vector3(3.6 + i * 0.05, BODEN + 0.02, 21.0)], 0.014, [SCHWARZ, Color("#7a2f2a"), Color("#2a4060")][i % 3], 0.02, false)


static func _bar(k: Kulisse) -> void:
	# Theke vorn: Kassetten, Fußstange, Barhocker, auf der Platte Gläser und Zapfsäulen
	k.stelle(Vector3(-2.0, BODEN, 24.3), 180.0)
	for i in 12:
		var x := -5.04 + i * 0.916
		BackstageWindfang.leistenrahmen(k, Vector2(x - 0.4, 0.24), Vector2(x + 0.4, 0.96), [[0.0, 0.0], [0.0, 0.02], [0.02, 0.03], [0.06, 0.008]], Color("#74462e"))
		k.rohr(Vector3(x, 0.2, 0.0), Vector3(x, 0.2, 0.2), 0.014, MESSING, 7)
		k.kugel(Vector3(x, 0.2, 0.2), 0.034, MESSING, 9)
	k.rohr(Vector3(-5.4, 0.2, 0.2), Vector3(5.4, 0.2, 0.2), 0.022, MESSING, 9)
	for i in 8:
		var o := Vector3(-4.6 + i * 1.3, 0, 0.62)
		k.drehteil(o, [[0.0, 0.2], [0.02, 0.2], [0.04, 0.03], [0.7, 0.03], [0.71, 0.18], [0.78, 0.2], [0.8, 0.17]], Color("#3a3438"), 12)
		MoebelFein.draht(k, o + Vector3.UP * 0.28, 0.15, 0.01, CHROM, 16)
		MoebelFein.draht(k, o + Vector3.UP * 0.74, 0.198, 0.008, MESSING, 20)
	k.stelle(Vector3.ZERO)
	for i in 34:
		ClubFein.bierglas(k, Vector3(-7.3 + i * 0.32 + _r(k, -0.08, 0.08), BODEN + 1.15, 24.4 + _r(k, -0.15, 0.25)), _r(k, 0.1, 1.0))
	for x: float in [-4.6, 0.4]:
		k.rohr(Vector3(x - 0.28, BODEN + 1.52, 24.55), Vector3(x + 0.28, BODEN + 1.52, 24.55), 0.045, MESSING, 12)
		k.rohr(Vector3(x, BODEN + 1.14, 24.55), Vector3(x, BODEN + 1.52, 24.55), 0.04, MESSING, 12)
		for i in 4:
			k.rohr(Vector3(x - 0.21 + i * 0.14, BODEN + 1.5, 24.5), Vector3(x - 0.21 + i * 0.14, BODEN + 1.4, 24.44), 0.011, CHROM, 7)
			k.drehteil(Vector3(x - 0.21 + i * 0.14, BODEN + 1.56, 24.55), [[0.0, 0.012], [0.03, 0.018], [0.12, 0.014], [0.13, 0.006]], [Color("#c23a2a"), SCHWARZ][i % 2], 8)
	# Flaschen im Regal: Etiketten und Verschlüsse, Leisten vor den Brettern
	for h in 3:
		k.quader(Vector3(-2.0, BODEN + 1.19 + h * 0.46, 26.375), Vector3(10.6, 0.03, 0.014), MESSING.darkened(0.2), 0.003)
		for i in 26:
			if (i * 7 + h * 5) % 9 == 0:
				continue
			var hoch := 0.27 + 0.05 * ((i + h) % 3)
			var o := Vector3(-7.1 + i * 0.41, BODEN + 1.19 + h * 0.46, 26.5)
			k.drehteil(o + Vector3.UP * (hoch - 0.012), [[0.0, 0.019], [0.02, 0.019], [0.024, 0.014]], [MESSING, Color("#c23a2a"), CHROM][i % 3], 9)
			k.drehteil(o + Vector3.UP * hoch * 0.12, [[0.0, 0.0462], [0.07, 0.0462]], Color("#d8cfb4") if i % 2 else Color("#c8a050"), 10)
			# Dazwischen kleinere Flaschen und Gläser, damit das Regal voll ist
			Feinbau.flasche(k, o + Vector3(0.13, 0, 0.02), Feinbau.GLASTOENE[i % 4], 0.22, 0.03)
			k.drehteil(o + Vector3(0.24, 0, -0.03), [[0.0, 0.024], [0.01, 0.026], [0.1, 0.034], [0.102, 0.03]], Color("#a8b8c0"), 9)
