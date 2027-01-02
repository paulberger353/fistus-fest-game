class_name MoebelFein
## Kleinteile an Möbeln und Geräten in Club und Bühne: Schrauben, Gitter, Nähte, Kratzer, Aufkleber und das, was auf Tischen liegen bleibt.
## Maße und Lage passen zu den groben Netzen in Einrichtung, ClubUmbau und ClubHalle. Keine Kollision, kein Schatten.
## Hingestellt und gebacken wird über RaumFein.

const STAHL := ClubKulisse.STAHL
const SCHWARZ := ClubKulisse.SCHWARZ
const MESSING := ClubKulisse.MESSING
const HOLZ := ClubKulisse.HOLZ
const PAPIER := Color("#e6dfcc")
const CHROM := Color("#b4bac4")


static func _r(k: Kulisse, a: float, b: float) -> float:
	return k.zufall.randf_range(a, b)


## Ring aus Draht um die y-Achse
static func draht(k: Kulisse, m: Vector3, r: float, dick: float, ton: Color, ecken := 20) -> void:
	for i in ecken:
		var a := TAU * i / ecken
		var b := TAU * (i + 1) / ecken
		k.rohr(m + Vector3(cos(a), 0, sin(a)) * r, m + Vector3(cos(b), 0, sin(b)) * r, dick, ton, 4)


## Lautsprechergitter vor einer runden Öffnung, in Wandlage
static func gitter(k: Kulisse, m: Vector2, r: float, z: float, ringe: int, ton := Color("#3a3844")) -> void:
	Feinbau.an(k, Transform3D(Basis(Vector3.RIGHT, PI / 2.0), Vector3(m.x, m.y, z)), func() -> void:
		for i in ringe:
			draht(k, Vector3(0, 0.016 * (1.0 - float(i) / ringe), 0), r * (i + 1) / ringe, 0.0036, ton, 12 + i * 3)
		for i in 8:
			var d := Vector3(cos(TAU * i / 8.0), 0, sin(TAU * i / 8.0))
			k.rohr(d * r * 0.12 + Vector3(0, 0.018, 0), d * r + Vector3(0, -0.002, 0), 0.0045, ton, 4)
			k.drehteil(d * r * 1.03 + Vector3(0, -0.004, 0), [[0.0, 0.013], [0.006, 0.012], [0.012, 0.007]], STAHL.lightened(0.15), 7)
		k.drehteil(Vector3(0, 0.014, 0), [[0.0, r * 0.13], [0.008, r * 0.11]], MESSING, 10))


## Kugelecke aus Blech mit drei Nieten. hin zeigt aus der Kiste heraus, je Achse +1 oder −1
static func kugelecke(k: Kulisse, o: Vector3, hin: Vector3, g := 0.06) -> void:
	k.kasten(o - hin * g * 0.36, Vector3.ONE * g, STAHL.lightened(0.12))
	k.kugel(o + hin * g * 0.02, g * 0.34, STAHL.lightened(0.22), 7)
	for a in 3:
		var n := Vector3.ZERO
		n[a] = hin[a]
		k.kugel(o - hin * g * 0.5 + n * g * 0.64, g * 0.1, STAHL.darkened(0.2), 5)


## Aschenbecher aus Glas oder Blech mit Kippen
static func ascher(k: Kulisse, o: Vector3, r := 0.055, kippen := 6) -> void:
	k.drehteil(o, [[0.0, r * 0.85], [0.006, r * 0.95], [0.026, r], [0.028, r * 0.84], [0.01, r * 0.7]], Color("#7a848c"), 14)
	k.drehteil(o + Vector3.UP * 0.008, [[0.0, r * 0.68], [0.004, r * 0.5]], Color("#4a464a"), 9)
	for i in kippen:
		var w := k.zufall.randf() * TAU
		var a := o + Vector3(cos(w), 0, sin(w)) * r * 0.2 + Vector3.UP * 0.014
		var b := o + Vector3(cos(w), 0, sin(w)) * r * _r(k, 0.8, 1.25) + Vector3.UP * _r(k, 0.026, 0.034)
		k.rohr(a, a.lerp(b, 0.68), 0.0042, Color("#e8e2d4"), 6)
		k.rohr(a.lerp(b, 0.68), b, 0.0044, Color("#c8843a"), 6)


static func nussschale(k: Kulisse, o: Vector3) -> void:
	k.drehteil(o, [[0.0, 0.03], [0.008, 0.032], [0.035, 0.06], [0.04, 0.061], [0.038, 0.054]], Color("#8a3a30"), 12)
	for i in 26:
		var w := k.zufall.randf() * TAU
		var r := sqrt(k.zufall.randf()) * 0.046
		k.kugel(o + Vector3(cos(w) * r, 0.03 + _r(k, 0.0, 0.01), sin(w) * r), 0.0075, k.schwanke(Color("#c89a5a"), 0.2), 5)
	for i in 5:
		var w := k.zufall.randf() * TAU
		k.kugel(o + Vector3(cos(w) * 0.08, 0.005, sin(w) * 0.08), 0.007, Color("#c89a5a"), 5)


## Schälchen, Ringe, Deckel, Kratzer auf einer runden Platte. y ist die Oberkante
static func _tischrest(k: Kulisse, y: float, r: float) -> void:
	for i in 7:
		var w := k.zufall.randf() * TAU
		var d := r * _r(k, 0.2, 0.8)
		k._ring(Vector3(cos(w) * d, y + 0.0012 + i * 0.0002, sin(w) * d), 0.031, 0.036, Color("#5a3820").lerp(Color("#a87848"), k.zufall.randf() * 0.5), 18)
	Feinbau.an(k, Feinbau.liegend(Vector3(0, y + 0.0028, 0)), func() -> void:
		for i in 16:
			var w := k.zufall.randf() * TAU
			var d := r * sqrt(k.zufall.randf()) * 0.82
			k.feld(Vector2(cos(w), sin(w)) * d, Vector2(_r(k, 0.03, 0.1), 0.0025), i * 0.00005, Color("#c89868") if i % 3 else Color("#4a2e1c"), _r(k, 0, 180)))


## Stehtisch: Nieten im Messingrand, Streben und Kaugummis unter der Platte, Stellfüße, oben Ascher, Nüsse und Deckel
static func stehtisch(k: Kulisse) -> void:
	k.stelle(Vector3.ZERO)
	for i in 28:
		var w := TAU * i / 28.0
		k.kugel(Vector3(cos(w) * 0.366, 1.06, sin(w) * 0.366), 0.0055, MESSING.lightened(0.25), 5)
	draht(k, Vector3(0, 1.078, 0), 0.3655, 0.0035, MESSING.darkened(0.15), 28)
	# Unter der Platte: Kreuz mit Schrauben und das, was alle dort hinkleben
	for i in 4:
		var d := Vector3(cos(TAU * i / 4.0 + 0.4), 0, sin(TAU * i / 4.0 + 0.4))
		k.kasten(d * 0.17 + Vector3(0, 1.032, 0), Vector3(0.24, 0.014, 0.034), SCHWARZ.lightened(0.14), Basis(Vector3.UP, -atan2(d.z, d.x)))
		k.rohr(Vector3(0, 0.86, 0) + d * 0.04, d * 0.2 + Vector3(0, 1.026, 0), 0.007, STAHL, 6)
		for u: float in [0.2, 0.26]:
			k.drehteil(d * u + Vector3(0, 1.019, 0), [[0.0, 0.006], [0.006, 0.009]], STAHL.lightened(0.2), 6)
	for i in 9:
		var w := k.zufall.randf() * TAU
		var d := _r(k, 0.16, 0.32)
		k.drehteil(Vector3(cos(w) * d, 1.034, sin(w) * d), [[0.0, 0.004], [0.006, _r(k, 0.008, 0.014)]], Feinbau.eine(k, [Color("#d8a8b0"), Color("#b8c8b0"), Color("#d8d0c0"), Color("#8ab0b8")]), 7)
	# Rohr: Schweißnaht, Kabelbinder, Klebeband, ein Haken mit Haargummi
	draht(k, Vector3(0, 0.102, 0), 0.044, 0.005, STAHL.darkened(0.1), 12)
	for y: float in [0.34, 0.37, 0.72]:
		k.drehteil(Vector3(0, y, 0), [[0.0, 0.0435], [0.001, 0.0445], [0.02, 0.0445], [0.021, 0.0435]], [Color("#d8d0c0"), Color("#c23a4a"), Color("#4ab0a0")][k.zufall.randi() % 3], 12)
	k.rohr(Vector3(0.04, 0.95, 0), Vector3(0.1, 0.93, 0), 0.006, STAHL.lightened(0.2), 6)
	k.rohr(Vector3(0.1, 0.93, 0), Vector3(0.115, 0.96, 0), 0.006, STAHL.lightened(0.2), 6)
	Feinbau.an(k, Transform3D(Basis(Vector3.RIGHT, PI / 2.0), Vector3(0.1, 0.9, 0.006)), func() -> void: draht(k, Vector3.ZERO, 0.026, 0.004, Color("#c0306a"), 12))
	for i in 3:
		Feinbau.an(k, Feinbau.dreh_y(k.zufall.randf() * 360.0), func() -> void: Feinbau.aufkleber(k, Vector2(0, _r(k, 0.5, 0.85)), 0.055, 0.0455))
	# Fuß: Rille, Stellfüße, getretene Kratzer
	draht(k, Vector3(0, 0.0265, 0), 0.245, 0.003, STAHL.lightened(0.12), 24)
	for i in 5:
		var w := TAU * i / 5.0
		var d := Vector3(cos(w), 0, sin(w))
		k.drehteil(d * 0.235, [[0.0, 0.022], [0.012, 0.02], [0.03, 0.01], [0.04, 0.008]], STAHL.lightened(0.15), 8)
		k.kasten(d * 0.15 + Vector3(0, 0.043, 0), Vector3(0.05, 0.003, 0.005), STAHL.lightened(0.3), Basis(Vector3.UP, -w + 0.5) * Basis(Vector3.BACK, -0.11))
	# Oben
	_tischrest(k, 1.1, 0.34)
	ascher(k, Vector3(0.0, 1.1, 0.02), 0.052, 7)
	if k.zufall.randf() < 0.6:
		nussschale(k, Vector3(-0.21, 1.1, -0.14))
	else:
		ClubFein._strohhalme(k, Vector3(-0.22, 1.1, -0.13))
	for p: Vector3 in [Vector3(0.05, 1.1015, 0.28), Vector3(-0.11, 1.1015, 0.24), Vector3(-0.27, 1.1015, -0.02)]:
		ClubFein._bierdeckel(k, p)
	for i in 4:
		Feinbau.kronkorken(k, Vector3(_r(k, -0.18, 0.18), 1.102, _r(k, 0.16, 0.26)))
	k.quader(Vector3(0.28, 1.101, 0.0), Vector3(0.022, 0.012, 0.07), Feinbau.eine(k, Feinbau.BUNT), 0.004, 30)
	Feinbau.papierknaeuel(k, Vector3(0.13, 1.112, -0.28), 0.026)


## Lautsprecherturm: Gitter, Kugelecken, Griffe, Typenschilder, Spanngurte mit Ratsche, hinten Anschlüsse und Kabel
static func boxenturm(k: Kulisse) -> void:
	k.belag = Kulisse.METALL
	k.stelle(Vector3.ZERO)
	for i in 4:
		for x: float in [-1.0, 1.0]:
			for z: float in [-1.0, 1.0]:
				for y: float in [0.01, 0.96]:
					kugelecke(k, Vector3(x * 0.557, i + y, z * 0.457), Vector3(x, 1.0 if y > 0.5 else -1.0, z), 0.085)
				k.quader(Vector3(x * 0.553, i + 0.09, z * 0.453), Vector3(0.022, 0.79, 0.022), STAHL.darkened(0.12), 0.004)
		# Ganz oben hängt ein Schild davor, dort bleibt die Front glatt
		if i < 3:
			if i % 2 == 0:
				gitter(k, Vector2(0, i + 0.485), 0.41, 0.515, 7)
			else:
				for y: float in [0.2425, 0.7275]:
					gitter(k, Vector2(0, i + y), 0.205, 0.515, 5)
			k.stelle(Vector3(0, i, 0.45))
			for p: Vector2 in Feinbau.ecken(Vector2(0, 0.485), Vector2(1.04, 0.9), 0.1) + [Vector2(-0.45, 0.485), Vector2(0.45, 0.485)]:
				Feinbau.schraube(k, p, 0.001, 0.011, STAHL.lightened(0.1))
			k.quader(Vector3(0.38, 0.1, 0.003), Vector3(0.16, 0.045, 0.006), MESSING, 0.002)
			for j in 3:
				k.feld(Vector2(0.38, 0.112 + j * 0.01), Vector2(0.11 - j * 0.02, 0.004), 0.0065, SCHWARZ)
			for j in 9:
				k.feld(Vector2(_r(k, -0.48, 0.48), _r(k, 0.05, 0.92)), Vector2(_r(k, 0.03, 0.14), 0.004), 0.0015, Color("#5a5666"), _r(k, -60, 60))
		for s: float in [-1.0, 1.0]:
			k.stelle(Vector3(s * 0.565, i, 0), s * 90.0)
			k.quader(Vector3(0, 0.395, 0.002), Vector3(0.34, 0.15, 0.01), SCHWARZ.lightened(0.05), 0.006)
			k.rohr(Vector3(-0.12, 0.47, 0.038), Vector3(0.12, 0.47, 0.038), 0.014, STAHL.lightened(0.1), 9)
			for x: float in [-0.12, 0.12]:
				k.rohr(Vector3(x, 0.47, 0.038), Vector3(x, 0.47, 0.008), 0.011, STAHL, 7)
			Feinbau.schrauben(k, Feinbau.ecken(Vector2(0, 0.47), Vector2(0.34, 0.15), 0.02), 0.0125, 0.008)
			for j in 3:
				Feinbau.aufkleber(k, Vector2(_r(k, -0.32, 0.32), [0.18, 0.72, 0.8][j]), _r(k, 0.08, 0.15), -0.0125 + j * 0.0008)
			for j in 8:
				k.feld(Vector2(_r(k, -0.38, 0.38), _r(k, 0.08, 0.9)), Vector2(_r(k, 0.04, 0.18), 0.005), -0.013, Color("#55515f"), _r(k, -50, 50))
			k.stelle(Vector3.ZERO)
	# Spanngurte: Steppnaht, Ratsche mit Hebel und lose Enden
	for x: float in [-0.36, 0.36]:
		for i in 66:
			for s: float in [-1.0, 1.0]:
				k.kasten(Vector3(x + s * 0.019, 0.06 + i * 0.048, 0.4768), Vector3(0.003, 0.03, 0.0015), Color("#ffe0a0"))
		Feinbau.an(k, Transform3D(Basis.IDENTITY, Vector3(x, 1.46, 0.5)), func() -> void:
			k.rohr(Vector3(-0.045, 0, 0.012), Vector3(0.045, 0, 0.012), 0.014, STAHL.lightened(0.2), 9)
			for s: float in [-1.0, 1.0]:
				k.drehteil(Vector3(s * 0.046, 0, 0.012), [[-0.004, 0.026], [0.004, 0.026]], STAHL, 12, Basis(Vector3.BACK, PI / 2.0))
				k.kasten(Vector3(s * 0.042, 0.06, 0.02), Vector3(0.006, 0.13, 0.022), STAHL.lightened(0.1), Basis(Vector3.RIGHT, 0.16))
			k.kasten(Vector3(0, 0.12, 0.03), Vector3(0.09, 0.024, 0.016), SCHWARZ))
		k.kasten(Vector3(x + 0.01, 1.2, 0.489), Vector3(0.044, 0.34, 0.004), Color("#c8701c"), Basis(Vector3.BACK, 0.06))
	# Rückseite: Anschlussfelder, Kühlrippen, Kabel von Kiste zu Kiste
	k.stelle(Vector3(0, 0, -0.45), 180)
	for i in 4:
		k.quader(Vector3(0, i + 0.3, 0.004), Vector3(0.5, 0.34, 0.012), STAHL.darkened(0.35), 0.005)
		Feinbau.schrauben(k, Feinbau.ecken(Vector2(0, i + 0.47), Vector2(0.5, 0.34), 0.02), 0.0105, 0.007)
		for j in 12:
			k.quader(Vector3(-0.2 + j * 0.02, i + 0.34, 0.012), Vector3(0.006, 0.26, 0.03), SCHWARZ.lightened(0.1))
		for j in 4:
			Feinbau.an(k, Transform3D(Basis(Vector3.RIGHT, PI / 2.0), Vector3(0.09 + (j % 2) * 0.09, i + 0.4 + (j / 2) * 0.12, 0.01)), func() -> void:
				k.drehteil(Vector3.ZERO, [[0.0, 0.032], [0.008, 0.032], [0.01, 0.022], [0.004, 0.016]], STAHL.lightened(0.1), 12)
				if j % 2 == 0:
					k.drehteil(Vector3(0, 0.006, 0), [[0.0, 0.016], [0.05, 0.015], [0.06, 0.008]], SCHWARZ, 9))
		if i < 3:
			Feinbau.kabel(k, [Vector3(0.09, i + 0.4, 0.06), Vector3(0.3, i + 0.9, 0.035), Vector3(0.09, i + 1.52, 0.06)], 0.009, [SCHWARZ, Color("#c25a20"), Color("#2f4a7a")][i], 0.02, false)
	Feinbau.kabel(k, [Vector3(-0.1, 0.52, 0.05), Vector3(-0.35, 0.2, 0.03), Vector3(-0.42, 0.01, 0.12)], 0.011, SCHWARZ, 0.02, false)
	k.stelle(Vector3.ZERO)
	# Unterlage: Bohlenstöße und Keile
	for i in 4:
		k.quader(Vector3(-0.42 + i * 0.28, 0, 0.482), Vector3(0.26, 0.046, 0.012), k.schwanke(Color("#7a5634"), 0.15), 0.003)
		k.kasten(Vector3(-0.45 + i * 0.3, 0.014, 0.53), Vector3(0.05, 0.03, 0.08), k.schwanke(HOLZ, 0.15), Basis(Vector3.RIGHT, 0.24))
	k.belag = -1


## Schlagzeug: Spannböckchen, Stimmschrauben, Flügelmuttern, Rillen in den Becken, Fußmaschine, Mikrofone, Teppichfransen
static func schlagzeug(k: Kulisse) -> void:
	k.stelle(Vector3.ZERO)
	for s: float in [-1.0, 1.0]:
		for i in 62:
			k.kasten(Vector3(s * 1.17, 0.012, -0.94 + i * 0.0308), Vector3(0.07, 0.004, 0.009), k.schwanke(Color("#c8a878"), 0.2), Basis(Vector3.UP, _r(k, -0.3, 0.3)))
	for r: Array in [[1.92, 1.52, Color("#c89a4a")], [1.72, 1.32, Color("#3a4a5a")]]:
		for s: float in [-1.0, 1.0]:
			k.matte(Vector3(0, 0.0168, s * r[1] / 2.0), Vector2(r[0], 0.03), r[2])
			k.matte(Vector3(s * r[0] / 2.0, 0.0172, 0), Vector2(0.03, r[1]), r[2])
	for i in 15:
		for j in 11:
			if (i + j) % 2 == 0:
				k.matte(Vector3(-0.77 + i * 0.11, 0.0176, -0.55 + j * 0.11), Vector2(0.05, 0.05), [Color("#c89a4a"), Color("#a83a3a"), Color("#3a5a6a")][(i * 2 + j) % 3], 45)
	# Basstrommel von vorn: acht Böckchen, Spannreifen, Loch im Fell, Aufkleber, Füße
	k.stelle(Vector3(0, 0.36, 0.15), 0, 90)
	for i in 10:
		var d := Vector3(cos(TAU * i / 10.0), 0, sin(TAU * i / 10.0))
		k.kasten(d * 0.342 + Vector3(0, 0.21, 0), Vector3(0.026, 0.09, 0.03), CHROM, Basis(Vector3.UP, -TAU * i / 10.0))
		k.rohr(d * 0.35 + Vector3(0, 0.02, 0), d * 0.35 + Vector3(0, 0.44, 0), 0.0055, CHROM.lightened(0.15), 6)
		k.kasten(d * 0.352 + Vector3(0, 0.45, 0), Vector3(0.02, 0.028, 0.036), CHROM.darkened(0.15), Basis(Vector3.UP, -TAU * i / 10.0))
		k.kasten(d * 0.352 + Vector3(0, 0.47, 0), Vector3(0.006, 0.02, 0.04), CHROM.lightened(0.1), Basis(Vector3.UP, -TAU * i / 10.0 + 0.4))
	draht(k, Vector3(0, 0.455, 0), 0.325, 0.006, SCHWARZ, 26)
	k.lage = Transform3D(Basis.IDENTITY, Vector3(0, 0.36, 0.606))
	k.klecks(Vector2(0.19, -0.14), Vector2(0.065, 0.065), 0.002, Color("#0e0c12"), 16)
	for i in 5:
		Feinbau.aufkleber(k, Vector2.from_angle(0.6 + i * 1.15) * 0.25, _r(k, 0.05, 0.08), 0.0025)
	k.stelle(Vector3.ZERO)
	for s: float in [-1.0, 1.0]:
		k.rohr(Vector3(s * 0.3, 0.28, 0.42), Vector3(s * 0.42, 0.015, 0.52), 0.009, CHROM, 7)
		k.drehteil(Vector3(s * 0.42, 0.014, 0.52), [[0.0, 0.016], [0.02, 0.014]], SCHWARZ, 8)
	# Fußmaschine mit Kette und Schlegel
	k.quader(Vector3(0, 0.018, -0.16), Vector3(0.11, 0.012, 0.3), STAHL.lightened(0.1), 0.003)
	k.kasten(Vector3(0, 0.065, -0.17), Vector3(0.085, 0.01, 0.27), STAHL.lightened(0.25), Basis(Vector3.RIGHT, -0.24))
	for i in 7:
		k.kasten(Vector3(0, 0.072 + (i - 3) * 0.008, -0.17 + (i - 3) * 0.033), Vector3(0.07, 0.006, 0.006), SCHWARZ, Basis(Vector3.RIGHT, -0.24))
	for s: float in [-0.055, 0.055]:
		k.rohr(Vector3(s, 0.02, 0.02), Vector3(s, 0.24, 0.02), 0.008, CHROM, 7)
	k.rohr(Vector3(-0.06, 0.235, 0.02), Vector3(0.06, 0.235, 0.02), 0.007, CHROM, 7)
	for i in 12:
		k.kasten(Vector3(0, 0.1 + i * 0.011, -0.012), Vector3(0.01, 0.007, 0.006), CHROM.darkened(0.2 * (i % 2)))
	k.rohr(Vector3(0.015, 0.235, 0.02), Vector3(0.015, 0.4, 0.09), 0.005, CHROM, 6)
	k.kugel(Vector3(0.015, 0.41, 0.1), 0.03, Color("#d8d0c0"), 8)
	# Toms: Böckchen, Stimmschrauben, Gaffaband, Dellen im Fell
	for t: Array in [[Vector3(-0.62, 0.32, -0.05), 0.2, 0.3], [Vector3(0.64, 0.26, -0.05), 0.24, 0.38], [Vector3(-0.22, 0.74, 0.22), 0.16, 0.2], [Vector3(0.22, 0.74, 0.22), 0.18, 0.22]]:
		k.stelle(t[0], 0, -10 if t[0].y > 0.6 else 0)
		for i in 6:
			var w := TAU * i / 6.0
			var d := Vector3(cos(w), 0, sin(w))
			k.kasten(d * (t[1] * 1.03 + 0.006) + Vector3(0, t[2] * 0.5, 0), Vector3(0.022, t[2] * 0.28, 0.026), CHROM, Basis(Vector3.UP, -w))
			k.drehteil(d * t[1] * 1.045 + Vector3(0, t[2] - 0.004, 0), [[0.0, 0.009], [0.008, 0.009], [0.01, 0.005], [0.026, 0.005]], CHROM.lightened(0.15), 6)
		for i in 6:
			var w := k.zufall.randf() * TAU
			var d: float = k.zufall.randf() * t[1] * 0.6
			k._ring(Vector3(cos(w) * d, t[2] + 0.0068 + i * 0.0001, sin(w) * d), 0.0, _r(k, 0.006, 0.014), Color("#b8ae9c"), 8)
		k.matte(Vector3(t[1] * 0.55, t[2] + 0.0078, 0.02), Vector2(0.07, 0.03), Color("#6a6a70"), 20)
		k.drehteil(Vector3(0, t[2] * 0.5, 0), [[0.0, t[1] * 1.004], [0.006, t[1] * 1.004]], MESSING, 16)
		k.stelle(Vector3.ZERO)
	# Halter zwischen Hängetoms und Basstrommel
	k.rohr(Vector3(0, 0.68, 0.3), Vector3(0, 0.98, 0.25), 0.014, CHROM, 9)
	for s: float in [-1.0, 1.0]:
		k.rohr(Vector3(0, 0.86, 0.27), Vector3(s * 0.08, 0.86, 0.25), 0.011, CHROM, 8)
		k.kugel(Vector3(s * 0.045, 0.86, 0.26), 0.02, CHROM.darkened(0.1), 8)
	# Becken: Rillen, Kuppe, Filz und Flügelmutter, am Stativ Klemmen
	for b: Array in [[Vector3(-0.85, 1.25, 0.25), 0.27, 9.0], [Vector3(0.88, 1.35, 0.2), 0.3, -11.0], [Vector3(-0.98, 0.95, -0.3), 0.2, 0.0]]:
		var o: Vector3 = b[0]
		k.stelle(o, 0, 0, b[2])
		for i in 9:
			var t := 0.33 + i * 0.07
			k._ring(Vector3(0, lerpf(0.0305, 0.0112, (t - 0.3) / 0.66), 0), b[1] * t, b[1] * (t + 0.018), Color("#a87a28") if i % 2 else Color("#ecc868"), 26)
		k.drehteil(Vector3(0, 0.055, 0), [[0.0, 0.016], [0.012, 0.015]], Color("#8a3030"), 9)
		k.drehteil(Vector3(0, 0.067, 0), [[0.0, 0.007], [0.014, 0.006]], CHROM, 7)
		for s: float in [-1.0, 1.0]:
			k.kasten(Vector3(s * 0.013, 0.08, 0), Vector3(0.016, 0.016, 0.004), CHROM.lightened(0.1))
		k.stelle(Vector3.ZERO)
		for y: float in [0.5, 0.82]:
			if y < o.y - 0.1:
				k.drehteil(Vector3(o.x, y, o.z), [[0.0, 0.017], [0.004, 0.02], [0.04, 0.02], [0.044, 0.017]], CHROM.darkened(0.15), 9)
				k.rohr(Vector3(o.x + 0.018, y + 0.022, o.z), Vector3(o.x + 0.045, y + 0.022, o.z), 0.005, CHROM, 6)
				k.kasten(Vector3(o.x + 0.05, y + 0.022, o.z), Vector3(0.006, 0.034, 0.012), CHROM.lightened(0.15))
		for i in 3:
			var w := TAU * i / 3.0
			k.drehteil(Vector3(o.x + cos(w) * 0.24, 0.012, o.z + sin(w) * 0.24), [[0.0, 0.016], [0.022, 0.012]], SCHWARZ, 8)
	# Zwei Mikrofone am Galgen, Kabel zum Rand, Stöcke im Köcher
	for m: Array in [[Vector3(-0.5, 0, 0.5), Vector3(-0.3, 1.02, 0.34)], [Vector3(0.52, 0, 0.52), Vector3(0.58, 0.74, 0.16)]]:
		var fuss: Vector3 = m[0]
		k.drehteil(fuss + Vector3.UP * 0.016, [[0.0, 0.07], [0.012, 0.068], [0.018, 0.02]], SCHWARZ, 12)
		var oben := fuss + Vector3(0, m[1].y + 0.08, 0)
		k.rohr(fuss + Vector3.UP * 0.03, oben, 0.007, STAHL, 7)
		var spitze: Vector3 = m[1]
		k.rohr(oben, spitze, 0.006, STAHL, 7)
		k.kugel(oben, 0.014, SCHWARZ, 7)
		var hin := (spitze - oben).normalized()
		k.rohr(spitze - hin * 0.02, spitze + hin * 0.06, 0.012, SCHWARZ, 9)
		k.kugel(spitze + hin * 0.07, 0.019, STAHL.lightened(0.2), 9)
		Feinbau.kabel(k, [spitze, oben + Vector3(0, -0.05, 0.01), fuss + Vector3(0.05, 0.02, 0.02), fuss + Vector3(0.1, 0.02, 0.38)], 0.005, SCHWARZ, 0.02, false)
	k.drehteil(Vector3(0.9, 0.3, -0.12), [[0.0, 0.03], [0.2, 0.036], [0.2, 0.031]], Color("#3a2a26"), 9)
	for i in 5:
		var a := Vector3(0.9 + (i - 2) * 0.009, 0.32, -0.12 + (i % 2) * 0.014)
		var e := a + Vector3((i - 2) * 0.02, 0.34, _r(k, -0.02, 0.02))
		k.rohr(a, e, 0.0065, k.schwanke(Color("#d8b888"), 0.1), 6)
		k.kugel(e, 0.0085, Color("#d8b888"), 6)
	k.rohr(Vector3(0.64, 0.5, -0.05), Vector3(0.9, 0.42, -0.1), 0.007, CHROM, 6)


## Kicker: Feldlinien, Netze, Gummipuffer, Muttern, Zählperlen, Kantenbleche, Trikots
static func kicker(k: Kulisse) -> void:
	k.stelle(Vector3.ZERO)
	var weiss := Color("#e8f0e8")
	var y := 0.7108
	k._ring(Vector3(0, y + 0.0006, 0), 0.1, 0.11, weiss, 26)
	k._ring(Vector3(0, y + 0.0008, 0), 0.0, 0.014, weiss, 9)
	for s: float in [-1.0, 1.0]:
		for g: Vector2 in [Vector2(0.24, 0.44), Vector2(0.1, 0.24)]:
			k.matte(Vector3(s * (0.685 - g.x), y + 0.0004, 0), Vector2(0.009, g.y), weiss)
			for q: float in [-1.0, 1.0]:
				k.matte(Vector3(s * (0.685 - g.x / 2.0), y + 0.0005, q * g.y / 2.0), Vector2(g.x, 0.009), weiss)
		# Tor: Rahmen und Netz
		for q: float in [-0.11, 0.11]:
			k.rohr(Vector3(s * 0.682, 0.715, q), Vector3(s * 0.682, 0.825, q), 0.006, weiss, 6)
		k.rohr(Vector3(s * 0.682, 0.825, -0.11), Vector3(s * 0.682, 0.825, 0.11), 0.006, weiss, 6)
		for i in 9:
			k.rohr(Vector3(s * 0.684, 0.72, -0.1 + i * 0.025), Vector3(s * 0.684, 0.82, -0.1 + i * 0.025), 0.0015, Color("#c8c8c0"), 3)
		for i in 5:
			k.rohr(Vector3(s * 0.684, 0.725 + i * 0.021, -0.11), Vector3(s * 0.684, 0.725 + i * 0.021, 0.11), 0.0015, Color("#c8c8c0"), 3)
		# Zählperlen auf Draht über dem Tor
		k.rohr(Vector3(s * 0.725, 1.0, -0.2), Vector3(s * 0.725, 1.0, 0.2), 0.0035, CHROM, 6)
		for q: float in [-0.2, 0.2]:
			k.rohr(Vector3(s * 0.725, 0.94, q), Vector3(s * 0.725, 1.005, q), 0.005, CHROM, 6)
		for i in 10:
			k.kugel(Vector3(s * 0.725, 1.0, -0.17 + i * 0.024 + (0.1 if i > 5 else 0.0)), 0.011, Color("#e0c040") if i % 5 else Color("#c23a2a"), 7)
		# Abgewetzte Kanten und Kantenbleche
		for q: float in [-1.0, 1.0]:
			k.quader(Vector3(s * 0.748, 0.63, q * 0.388), Vector3(0.03, 0.3, 0.03), STAHL, 0.005)
			k.quader(Vector3(s * 0.745, 0.94, q * 0.372), Vector3(0.06, 0.03, 0.1), STAHL.lightened(0.1), 0.006)
			k.drehteil(Vector3(s * 0.6, 0.0, q * 0.3), [[0.0, 0.045], [0.02, 0.045], [0.03, 0.02], [0.05, 0.02]], SCHWARZ, 10)
			k.kasten(Vector3(s * 0.6, 0.6, q * 0.3), Vector3(0.13, 0.03, 0.13), STAHL.darkened(0.2))
			Feinbau.an(k, Transform3D(Basis(Vector3.UP, 0.0 if q > 0 else PI), Vector3(s * 0.6, 0, q * 0.35)), func() -> void:
				Feinbau.schrauben(k, [Vector2(-0.025, 0.5), Vector2(0.025, 0.5), Vector2(0, 0.42)], 0.0005, 0.009))
	for s: float in [-1.0, 1.0]:
		k.stelle(Vector3(0, 0, s * 0.395), 0.0 if s > 0 else 180.0)
		for i in 8:
			# Lagerbuchse je Stange
			var x := (-0.6 + i * 0.171) * s
			Feinbau.an(k, Transform3D(Basis(Vector3.RIGHT, PI / 2.0), Vector3(x, 0.86, 0)), func() -> void:
				k.drehteil(Vector3.ZERO, [[0.0, 0.03], [0.006, 0.03], [0.01, 0.018], [0.02, 0.016]], SCHWARZ.lightened(0.08), 12)
				for j in 3:
					k.kugel(Vector3(cos(j * TAU / 3.0), 0.007, sin(j * TAU / 3.0)) * Vector3(0.024, 1, 0.024), 0.004, STAHL.lightened(0.2), 5))
		for i in 6:
			Feinbau.aufkleber(k, Vector2(-0.62 + i * 0.25 + _r(k, -0.05, 0.05), _r(k, 0.68, 0.76)), _r(k, 0.06, 0.1), 0.0015)
		for i in 12:
			k.feld(Vector2(_r(k, -0.7, 0.7), _r(k, 0.64, 0.92)), Vector2(_r(k, 0.03, 0.12), 0.003), 0.0008, Color("#b86a60"), _r(k, -60, 60))
		k.quader(Vector3(0, 0.655, 0.001), Vector3(1.42, 0.012, 0.006), MESSING, 0.002)
	# Münzschacht und Ballrückgabe
	k.stelle(Vector3(0, 0, 0.395))
	k.quader(Vector3(0.45, 0.5, -0.02), Vector3(0.22, 0.13, 0.04), STAHL, 0.006)
	k.quader(Vector3(0.4, 0.55, 0.021), Vector3(0.008, 0.045, 0.002), SCHWARZ)
	k.rohr(Vector3(0.49, 0.57, 0.02), Vector3(0.49, 0.57, 0.06), 0.008, CHROM, 7)
	k.kasten(Vector3(0.49, 0.57, 0.064), Vector3(0.05, 0.014, 0.008), SCHWARZ)
	k.stelle(Vector3.ZERO)
	# Stangen: Puffer und Ringe, Figuren: Haare, Hose, Schuhe, Schraube
	for i in 8:
		var x := -0.6 + i * 0.171
		var rot := i in [0, 1, 3, 5]
		for s: float in [-1.0, 1.0]:
			k.rohr(Vector3(x, 0.86, s * 0.335), Vector3(x, 0.86, s * 0.3), 0.017, SCHWARZ, 9)
			k.rohr(Vector3(x, 0.86, s * 0.3), Vector3(x, 0.86, s * 0.292), 0.014, CHROM, 9)
		k.kugel(Vector3(x, 0.86, 0.62 if rot else -0.62), 0.014, CHROM, 7)
		for j in 5:
			k.rohr(Vector3(x, 0.86, (-0.645 if rot else 0.555) + j * 0.02), Vector3(x, 0.86, (-0.639 if rot else 0.561) + j * 0.02), 0.0225, SCHWARZ.lightened(0.14), 9)
		var zahl := [1, 2, 3, 5, 5, 3, 2, 1][i] as int
		for j in zahl:
			var z := (j - (zahl - 1) / 2.0) * (0.13 if zahl == 5 else 0.21)
			var t := Color("#c23a2a") if rot else Color("#2f5a9a")
			k.quader(Vector3(x, 0.742, z), Vector3(0.033, 0.042, 0.049), Color("#e8e0d0"), 0.006)
			k.quader(Vector3(x + 0.004, 0.734, z), Vector3(0.036, 0.018, 0.04), SCHWARZ, 0.004)
			k.kasten(Vector3(x, 0.835, z), Vector3(0.033, 0.01, 0.05), t.lightened(0.5))
			k.rohr(Vector3(x - 0.02, 0.86, z), Vector3(x + 0.02, 0.86, z), 0.006, CHROM, 6)
			for s: float in [-1.0, 1.0]:
				k.kasten(Vector3(x, 0.835, z + s * 0.029), Vector3(0.018, 0.06, 0.012), t.darkened(0.15))
			k.kugel(Vector3(x - 0.002, 0.905, z), 0.0195, [Color("#3a2418"), Color("#d8b04a"), Color("#1c181c"), Color("#a84a20")][(i * 3 + j) % 4], 7)
	ClubFein._bierdeckel(k, Vector3(-0.5, 0.9655, 0.37))
	ascher(k, Vector3(-0.66, 0.965, -0.37), 0.042, 4)


## Snackautomat: Wendeln, Preisschilder, Scharniere, Schloss, Lüftungsschlitze, Kabel
static func automat(k: Kulisse) -> void:
	k.stelle(Vector3(0.362, 0, 0), 90)
	for r in 4:
		var y := 0.695 + r * 0.27
		for i in 4:
			var x := 0.33 - i * 0.14
			for j in 15:
				var a := j * 0.9
				var p := Vector3(x + cos(a) * 0.045, y + 0.09 + sin(a) * 0.045, -0.02 + j * 0.0042)
				var q := Vector3(x + cos(a + 0.9) * 0.045, y + 0.09 + sin(a + 0.9) * 0.045, -0.02 + (j + 1) * 0.0042)
				k.rohr(p, q, 0.0026, CHROM, 4)
			k.quader(Vector3(x, y - 0.022, 0.026), Vector3(0.07, 0.022, 0.004), PAPIER, 0.001)
			k.feld(Vector2(x - 0.01, y - 0.011), Vector2(0.03, 0.006), 0.0305, SCHWARZ)
			k.feld(Vector2(x + 0.02, y - 0.011), Vector2(0.01, 0.009), 0.0306, Color("#c23a2a"))
	# Rahmen der Scheibe, Scharniere, Schloss
	BackstageWindfang.leistenrahmen(k, Vector2(-0.2, 0.53), Vector2(0.44, 1.77), [[0.0, 0.0], [0.0, 0.026], [0.012, 0.032], [0.026, 0.01]], STAHL.darkened(0.2))
	for y: float in [0.5, 1.15, 1.7]:
		k.rohr(Vector3(0.455, y, 0.01), Vector3(0.455, y + 0.09, 0.01), 0.011, STAHL, 9)
		k.quader(Vector3(0.435, y, 0.002), Vector3(0.03, 0.09, 0.005), STAHL.lightened(0.1), 0.001)
	Feinbau.an(k, Transform3D(Basis(Vector3.RIGHT, PI / 2.0), Vector3(-0.38, 0.72, 0.0)), func() -> void:
		k.drehteil(Vector3.ZERO, [[0.0, 0.024], [0.012, 0.024], [0.016, 0.014]], CHROM, 14))
	k.quader(Vector3(-0.38, 0.712, 0.016), Vector3(0.004, 0.016, 0.002), SCHWARZ)
	# Bezahlfeld: Münzschlitz, Scheinleser, Anzeige, abgegriffene Tasten
	k.quader(Vector3(-0.31, 1.33, 0.004), Vector3(0.2, 0.1, 0.02), SCHWARZ.lightened(0.08), 0.005)
	ClubFein._hell(k, func() -> void:
		for i in 9:
			k.feld(Vector2(-0.385 + i * 0.018, 1.38), Vector2(0.011, 0.024 if i % 4 else 0.008), 0.0245, Color("#ff7a3a")))
	k.quader(Vector3(-0.31, 1.45, 0.004), Vector3(0.13, 0.05, 0.03), STAHL.lightened(0.15), 0.006)
	k.quader(Vector3(-0.31, 1.472, 0.034), Vector3(0.09, 0.007, 0.002), SCHWARZ)
	for i in 9:
		k.feld(Vector2(-0.24 - (i % 3) * 0.075, 1.0775 + (i / 3) * 0.075), Vector2(0.02, 0.026), 0.0135, Color("#4a4640"))
	# Klappe mit Griffleiste, Warnzettel, Kratzer und Aufkleber
	k.rohr(Vector3(-0.12, 0.425, 0.02), Vector3(0.36, 0.425, 0.02), 0.01, STAHL.lightened(0.1), 8)
	for i in 11:
		k.feld(Vector2(-0.12 + i * 0.05, 0.3), Vector2(0.008, 0.16), 0.0135, Color("#2a2830"))
	for i in 7:
		Feinbau.aufkleber(k, Vector2([-0.33, -0.26, 0.38, -0.36, 0.3, 0.05, -0.3][i], [0.5, 0.6, 0.35, 0.2, 0.14, 0.13, 1.6][i]), _r(k, 0.07, 0.12), 0.0055)
	for i in 22:
		k.feld(Vector2(_r(k, -0.43, 0.43), _r(k, 0.1, 0.5)), Vector2(_r(k, 0.03, 0.14), 0.004), 0.0048, Color("#d8867a"), _r(k, -70, 70))
	Feinbau.schrauben(k, Feinbau.ecken(Vector2(0, 0.98), Vector2(0.92, 1.8), 0.03), 0.0, 0.009)
	# Seiten: Lüftungsschlitze, Nähte, Kabel nach hinten
	for s: float in [-1.0, 1.0]:
		k.stelle(Vector3(0, 0, s * 0.46), 0.0 if s > 0 else 180.0)
		for i in 12:
			k.kasten(Vector3(-0.1, 0.25 + i * 0.03, 0.002), Vector3(0.34, 0.016, 0.012), Color("#7a2226"), Basis(Vector3.RIGHT, 0.5))
		for x: float in [-0.33, 0.33]:
			for i in 7:
				k.kugel(Vector3(x, 0.2 + i * 0.26, 0.0), 0.008, STAHL, 5)
		for i in 3:
			Feinbau.aufkleber(k, Vector2(_r(k, -0.25, 0.25), 0.9 + i * 0.3), _r(k, 0.1, 0.17), 0.0015)
	k.stelle(Vector3.ZERO)
	Feinbau.kabel(k, [Vector3(-0.3, 0.2, 0.46), Vector3(-0.3, 0.03, 0.56), Vector3(-0.33, 0.02, 0.9)], 0.01, SCHWARZ, 0.0, false)


## Verkaufstisch: Säume an den Shirts, Buttons auf Filz, Armbänder, Kasse mit Tasten, Stifte, Preisschilder
static func merch(k: Kulisse) -> void:
	k.stelle(Vector3.ZERO, 180)
	for i in 8:
		var x := -1.4 + i * 0.4
		for u: float in [-0.12, 0.0, 0.12]:
			k.quader(Vector3(x + u, 0.02, 0.281), Vector3(0.012, 0.9, 0.004), Color("#4a2432"), 0.001)
		for y: float in [0.1, 0.85]:
			for u: float in [-0.16, 0.16]:
				k.kugel(Vector3(x + u, y, 0.281), 0.006, STAHL, 5)
	k.quader(Vector3(0, 0.955, 0.341), Vector3(3.3, 0.045, 0.006), Color("#6a3f24"), 0.002)
	for i in 5:
		var x := -1.35 + i * 0.52
		var hoch := 1.01 + (4 + i % 3) * 0.045 - 0.005
		var ton: Color = [Color("#e84a9a"), Color("#2a2430"), Color("#e8e0d0")][i % 3]
		# Kragen, gefaltete Ärmel, Naht, Größenschild
		k._ring(Vector3(x, hoch + 0.003, -0.1), 0.045, 0.06, ton.darkened(0.3), 16)
		k._ring(Vector3(x, hoch + 0.0035, -0.1), 0.0, 0.044, ton.darkened(0.55), 14)
		for s: float in [-1.0, 1.0]:
			k.matte(Vector3(x + s * 0.13, hoch + 0.002, 0.0), Vector2(0.005, 0.3), ton.darkened(0.3))
		for j in 14:
			k.matte(Vector3(x - 0.17 + j * 0.026, hoch + 0.0025, 0.16), Vector2(0.014, 0.004), ton.lightened(0.35))
		k.matte(Vector3(x, hoch + 0.004, 0.04), Vector2(0.14, 0.12), Color("#ffd060") if i % 3 != 0 else Color("#2a2430"), 45)
		k.matte(Vector3(x, hoch + 0.0045, 0.04), Vector2(0.07, 0.07), ton.lightened(0.2), 20)
		for j in 4 + i % 3:
			k.kasten(Vector3(x + 0.1, 1.03 + j * 0.045, 0.192), Vector3(0.03, 0.02, 0.003), PAPIER)
		# Preisschild im Aufsteller
		k.kasten(Vector3(x + 0.24, 1.05, 0.26), Vector3(0.1, 0.075, 0.004), PAPIER, Basis(Vector3.RIGHT, -0.3))
		k.kasten(Vector3(x + 0.24, 1.055, 0.263), Vector3(0.06, 0.02, 0.003), Color("#c23a2a"), Basis(Vector3.RIGHT, -0.3))
	# Kasse: Schublade, Tasten, Bon
	k.quader(Vector3(1.3, 1.02, 0.101), Vector3(0.3, 0.06, 0.006), Color("#8a2630"), 0.002)
	k.rohr(Vector3(1.26, 1.05, 0.115), Vector3(1.34, 1.05, 0.115), 0.005, CHROM, 6)
	for i in 12:
		k.quader(Vector3(1.22 + (i % 4) * 0.035, 1.2095, -0.02 + (i / 4) * 0.035), Vector3(0.026, 0.012, 0.026), PAPIER if i != 11 else Color("#4a9a5a"), 0.004)
	k.kasten(Vector3(1.3, 1.26, -0.14), Vector3(0.2, 0.09, 0.02), SCHWARZ, Basis(Vector3.RIGHT, -0.2))
	ClubFein._hell(k, func() -> void: k.kasten(Vector3(1.3, 1.262, -0.128), Vector3(0.15, 0.04, 0.003), Color("#6ae08a"), Basis(Vector3.RIGHT, -0.2)))
	k.kasten(Vector3(1.4, 1.24, -0.04), Vector3(0.05, 0.08, 0.001), PAPIER, Basis(Vector3.RIGHT, -0.5))
	# Tablett mit Buttons, Armbänder, Aufkleberstapel, Stift an der Schnur
	k.quader(Vector3(0.92, 1.0105, 0.0), Vector3(0.3, 0.012, 0.24), Color("#22202a"), 0.004)
	for i in 30:
		var o := Vector3(0.8 + (i % 6) * 0.048, 1.0225, -0.09 + (i / 6) * 0.045)
		k.drehteil(o, [[0.0, 0.018], [0.004, 0.0175], [0.007, 0.011]], Feinbau.eine(k, Feinbau.BUNT), 12)
		k._ring(o + Vector3.UP * 0.0074, 0.0, 0.006, PAPIER, 7)
	for i in 9:
		Feinbau.an(k, Transform3D(Basis(Vector3.UP, i * 0.7), Vector3(-1.05 + (i % 3) * 0.05 - 0.05, 1.016 + i * 0.006, 0.28)), func() -> void: draht(k, Vector3.ZERO, 0.032, 0.004, Feinbau.BUNT[i % Feinbau.BUNT.size()], 14))
	for i in 8:
		k.quader(Vector3(0.62, 1.01 + i * 0.002, 0.27), Vector3(0.1, 0.0018, 0.07), Feinbau.eine(k, Feinbau.BUNT), 0.0, _r(k, -12, 12))
	k.rohr(Vector3(0.3, 1.018, 0.3), Vector3(0.42, 1.018, 0.27), 0.005, Color("#2f5a9a"), 7)
	Feinbau.kabel(k, [Vector3(0.3, 1.018, 0.3), Vector3(0.28, 0.98, 0.35), Vector3(0.1, 0.9, 0.35)], 0.0025, PAPIER, 0.03, false)
	ClubFein._trinkgeld(k, Vector3(1.52, 1.01, 0.18))
	k.stelle(Vector3.ZERO)


## Lichtpult: Reglerbahnen mit Skala, Knopfreihen, Lämpchen, Schwanenhals, Klebeband mit Namen, hinten Stecker
static func lichtpult(k: Kulisse) -> void:
	k.belag = Kulisse.METALL
	k.stelle(Vector3(-0.02, 0.86, 0), -90, 0)
	for i in 14:
		var x := -0.72 + i * 0.11
		for j in 9:
			k.matte(Vector3(x + 0.026, 0.0908, 0.145 + j * 0.0135), Vector2(0.012 if j % 4 else 0.02, 0.0018), PAPIER)
		k.matte(Vector3(x, 0.0909, 0.283), Vector2(0.07, 0.016), PAPIER if i % 5 else Color("#e0b040"))
		k.matte(Vector3(x - 0.01, 0.0913, 0.283), Vector2(0.035, 0.003), SCHWARZ, _r(k, -6, 6))
		for j in 2:
			k.quader(Vector3(x, 0.09, 0.108 - j * 0.022), Vector3(0.026, 0.008, 0.014), SCHWARZ.lightened(0.2), 0.003)
		k.stoff = "hell"
		k.quader(Vector3(x + 0.026, 0.09, 0.108), Vector3(0.006, 0.006, 0.006), [Color("#4ae07a"), Color("#ffc03a"), Color("#ff4a3a")][i * 5 % 3])
		k.stoff = "matt"
	for i in 24:
		k.drehteil(Vector3(-0.77 + (i % 12) * 0.14, 0.09, -0.19 - (i / 12) * 0.05), [[0.0, 0.014], [0.004, 0.015], [0.018, 0.012], [0.02, 0.008]], SCHWARZ.lightened(0.15), 11)
		k.matte(Vector3(-0.77 + (i % 12) * 0.14, 0.1102, -0.196 - (i / 12) * 0.05), Vector2(0.003, 0.014), PAPIER, i * 31.0)
	Feinbau.an(k, Feinbau.liegend(Vector3(0, 0.0902, 0)), func() -> void:
		for x: float in [-0.82, -0.28, 0.28, 0.82]:
			for z: float in [-0.27, 0.27]:
				Feinbau.schraube(k, Vector2(x, z), 0.0, 0.006))
	# Schwanenhals
	var vor := Vector3(0.6, 0.09, -0.24)
	for i in 9:
		var w := i * 0.2
		var p := Vector3(0.6 - (1.0 - cos(w)) * 0.11, 0.09 + sin(w) * 0.26, -0.24 + i * 0.006)
		k.rohr(vor, p, 0.0055, CHROM, 6)
		vor = p
	k.drehteil(vor + Vector3(-0.01, -0.03, 0), [[0.0, 0.028], [0.035, 0.012]], SCHWARZ, 10)
	k.stelle(Vector3.ZERO)
	# Korpus: Türen mit Griff und Schloss, Aufkleber, Kabel aus der Rückwand
	k.stelle(Vector3(-0.225, 0, 0), -90)
	for z: float in [-0.5, 0.0, 0.5]:
		k.rohr(Vector3(z + 0.14, 0.36, 0.022), Vector3(z + 0.14, 0.5, 0.022), 0.007, CHROM, 7)
		for y: float in [0.2, 0.62]:
			k.quader(Vector3(z - 0.19, y, 0.002), Vector3(0.03, 0.05, 0.008), STAHL, 0.002)
		for i in 7:
			k.feld(Vector2(z - 0.02, 0.17 + i * 0.016), Vector2(0.16, 0.006), 0.0008, SCHWARZ)
		Feinbau.aufkleber(k, Vector2(z + _r(k, -0.08, 0.04), _r(k, 0.42, 0.6)), 0.1, 0.001)
	k.stelle(Vector3(0.3, 0, 0), 90)
	for i in 8:
		Feinbau.an(k, Transform3D(Basis(Vector3.RIGHT, PI / 2.0), Vector3(-0.6 + i * 0.17, 0.6, 0)), func() -> void:
			k.drehteil(Vector3.ZERO, [[0.0, 0.022], [0.006, 0.022], [0.008, 0.015], [0.05, 0.014]], CHROM.darkened(0.2), 10))
		Feinbau.kabel(k, [Vector3(-0.6 + i * 0.17, 0.6, 0.05), Vector3(-0.55 + i * 0.15, 0.3, 0.07), Vector3(-0.3 + i * 0.07, 0.015, 0.1)], 0.008, [SCHWARZ, Color("#8a3a2a"), Color("#2f4a7a")][i % 3], 0.01, false)
	k.stelle(Vector3.ZERO)
	k.belag = -1


## Sperrmüll: Federn, Kedernaht, Flecken, Knöpfe am Fernseher, Kühlgitter, Nähte der Matratze
static func sperrmuell(k: Kulisse) -> void:
	k.stelle(Vector3(-0.35, 0, 0.1), 6)
	for x: float in [-0.84, -0.3, 0.3, 0.84]:
		k.rohr(Vector3(x * 0.98, 0.392, -0.38), Vector3(x * 0.98, 0.392, 0.2), 0.007, Color("#5a4420"), 5)
	for i in 3:
		var o := Vector3(0.35 + i * 0.15, 0.39, -0.1 - i * 0.07)
		var vor := o
		for j in 22:
			var w := j * 0.8
			var p := o + Vector3(cos(w) * 0.035, j * 0.0062, sin(w) * 0.035)
			if j > 0:
				k.rohr(vor, p, 0.0035, STAHL.lightened(0.1), 4)
			vor = p
		for j in 6:
			k.kugel(o + Vector3(_r(k, -0.06, 0.06), 0.0, _r(k, -0.05, 0.05)), _r(k, 0.02, 0.04), Color("#e0d09a"), 6)
	k.stelle(Vector3(-0.35, 0, -0.302), 186)
	for i in 14:
		k.klecks(Vector2(_r(k, -0.75, 0.75), _r(k, 0.1, 0.34)), Vector2(_r(k, 0.02, 0.07), _r(k, 0.015, 0.04)), 0.0035 + i * 0.0002, Color("#5a4420"), 8)
	k.stelle(Vector3(1.05, 0, 0.0), -12)
	# Kühlschrank: Dichtung, Gitter und Verdichter auf der Rückseite
	for i in 15:
		k.rohr(Vector3(0.325, 0.08, -0.5 + i * 0.07), Vector3(0.325, 0.52, -0.5 + i * 0.07), 0.005, SCHWARZ, 5)
	for y: float in [0.1, 0.3, 0.5]:
		k.rohr(Vector3(0.33, y, -0.52), Vector3(0.33, y, 0.5), 0.006, SCHWARZ.lightened(0.1), 5)
	for z: float in [-0.56, 0.56]:
		k.quader(Vector3(-0.345, 0.05, z), Vector3(0.02, 0.5, 0.012), Color("#6a6e6a"), 0.002)
	for i in 26:
		k.kasten(Vector3(-0.3561, _r(k, 0.08, 0.52), _r(k, -0.5, 0.5)), Vector3(0.001, _r(k, 0.01, 0.03), _r(k, 0.01, 0.05)), Color("#9a6a40"))
	# Fernseher: Drehknöpfe, Lautsprecherschlitze, Antenne, Scherben im Rahmen
	k.stelle(Vector3(1.05, 0.6, 0.1), 198)
	for i in 2:
		Feinbau.an(k, Transform3D(Basis(Vector3.RIGHT, PI / 2.0), Vector3(0.245, 0.33 - i * 0.08, 0.21)), func() -> void:
			k.drehteil(Vector3.ZERO, [[0.0, 0.021], [0.004, 0.021], [0.006, 0.014], [0.024, 0.012]], CHROM, 12))
	for i in 8:
		k.feld(Vector2(0.245, 0.07 + i * 0.015), Vector2(0.036, 0.006), 0.2115, SCHWARZ)
	for i in 12:
		var w := TAU * i / 12.0
		var r := Vector2(cos(w) * 0.18, 0.225 + sin(w) * 0.13)
		k.dreieck(Vector3(r.x, r.y, 0.219), Vector3(r.x * 0.62 + _r(k, -0.02, 0.02), 0.225 + (r.y - 0.225) * 0.62, 0.222), Vector3(cos(w + 0.5) * 0.18, 0.225 + sin(w + 0.5) * 0.13, 0.219), Color("#8a9aa8"))
		k.dreieck(Vector3(r.x, r.y, 0.219), Vector3(cos(w + 0.5) * 0.18, 0.225 + sin(w + 0.5) * 0.13, 0.219), Vector3(r.x * 0.62, 0.225 + (r.y - 0.225) * 0.62, 0.222), Color("#8a9aa8"))
	for s: float in [-1.0, 1.0]:
		k.rohr(Vector3(s * 0.03, 0.44, -0.05), Vector3(s * 0.32, 0.86, -0.1), 0.004, CHROM, 5)
		k.kugel(Vector3(s * 0.32, 0.86, -0.1), 0.01, CHROM, 6)
	k.drehteil(Vector3(0, 0.438, -0.05), [[0.0, 0.05], [0.02, 0.04], [0.028, 0.02]], SCHWARZ, 10)
	# Matratze: Keder ringsum, Knöpfe, Flecken
	k.stelle(Vector3(-0.2, 0.02, 0.62), 4, -16)
	for z: float in [-0.083, 0.083]:
		for y: float in [0.012, 0.938]:
			k.rohr(Vector3(-0.92, y, z), Vector3(0.92, y, z), 0.008, Color("#8a8468"), 6)
		for x: float in [-0.938, 0.938]:
			k.rohr(Vector3(x, 0.03, z), Vector3(x, 0.92, z), 0.008, Color("#8a8468"), 6)
	for s: float in [-1.0, 1.0]:
		for i in 6:
			for j in 3:
				k.kugel(Vector3(-0.7 + i * 0.28, 0.2 + j * 0.28, s * 0.086), 0.013, Color("#a89e80"), 6)
				for l in 4:
					k.kasten(Vector3(-0.7 + i * 0.28, 0.2 + j * 0.28, s * 0.0862) + Vector3(cos(l * PI / 2.0 + 0.78), sin(l * PI / 2.0 + 0.78), 0) * 0.032, Vector3(0.036, 0.004, 0.002), Color("#a09676"), Basis(Vector3.BACK, l * PI / 2.0 + 0.78))
	k.stelle(Vector3.ZERO)


## Buffet: Spitzenborte am Tuch, Servietten, Besteck, Petersilie, Spieße, Schildchen, Krümel
static func buffet(k: Kulisse) -> void:
	var y := 0.85
	k.stelle(Vector3.ZERO)
	for s: float in [-1.0, 1.0]:
		k.stelle(Vector3(0, 0, s * 0.452), 0.0 if s > 0 else 180.0)
		for i in 50:
			var x := -1.47 + i * 0.06
			k.klecks(Vector2(x, y - 0.06), Vector2(0.031, 0.034), 0.034 + 0.0008 * (i % 2), Color("#f4eee0"), 10)
			k.klecks(Vector2(x, y - 0.066), Vector2(0.01, 0.011), 0.0362, Color("#c8483c"), 7)
			k.klecks(Vector2(x + 0.03, y - 0.046), Vector2(0.005, 0.005), 0.0362, Color("#b8402f"), 5)
		k.quader(Vector3(0, y - 0.034, 0.03), Vector3(3.02, 0.01, 0.01), Color("#f4eee0"), 0.002)
		# Saum unten und Klammern am Rand
		for i in 20:
			k.quader(Vector3((i - 9.5) * 0.15, 0.2, 0.03), Vector3(0.14, 0.012, 0.008), Color("#f0e6d0"), 0.002)
		for i in 6:
			k.quader(Vector3(-1.25 + i * 0.5, y - 0.04, 0.028), Vector3(0.05, 0.05, 0.022), STAHL.lightened(0.15), 0.004)
		for i in 9:
			k.klecks(Vector2(_r(k, -1.4, 1.4), _r(k, 0.3, 0.7)), Vector2(_r(k, 0.01, 0.04), _r(k, 0.02, 0.06)), 0.0285, Color("#a8402f") if i % 2 else Color("#9a7a3a"), 8)
	k.stelle(Vector3.ZERO)
	# Rand der Platten, Petersilie, Gurkenscheiben, Gabel und Zange
	for p: Array in [[Vector3(-1.15, y, 0.05), Vector2(0.5, 0.34), 6.0], [Vector3(-0.1, y, -0.12), Vector2(0.42, 0.3), -8.0]]:
		k.stelle(p[0], p[2])
		for s: float in [-1.0, 1.0]:
			k.rohr(Vector3(-p[1].x / 2.0, 0.02, s * p[1].y / 2.0), Vector3(p[1].x / 2.0, 0.02, s * p[1].y / 2.0), 0.007, CHROM, 7)
			k.rohr(Vector3(s * p[1].x / 2.0, 0.02, -p[1].y / 2.0), Vector3(s * p[1].x / 2.0, 0.02, p[1].y / 2.0), 0.007, CHROM, 7)
			k.rohr(Vector3(s * (p[1].x / 2.0 + 0.03), 0.026, -0.05), Vector3(s * (p[1].x / 2.0 + 0.03), 0.026, 0.05), 0.005, CHROM, 6)
		for i in 7:
			var o := Vector3((-0.44 + i * 0.145) * p[1].x, 0.024, p[1].y * 0.4)
			for j in 5:
				k.kugel(o + Vector3(_r(k, -0.02, 0.02), _r(k, 0.0, 0.016), _r(k, -0.012, 0.012)), 0.011, k.schwanke(Color("#4a8a3a"), 0.25), 5)
		for i in 5:
			k.drehteil(Vector3((-0.3 + i * 0.15) * p[1].x, 0.021, -p[1].y * 0.4), [[0.0, 0.021], [0.004, 0.021]], Color("#3a6a30"), 12)
			k._ring(Vector3((-0.3 + i * 0.15) * p[1].x, 0.0256, -p[1].y * 0.4), 0.0, 0.018, Color("#b8d08a"), 12)
	k.stelle(Vector3.ZERO)
	for i in 9:
		# Spießchen mit Papierfahne
		var o := Vector3(-1.32 + (i % 3) * 0.16, y + 0.03, -0.05 + (i / 3) * 0.1)
		k.rohr(o, o + Vector3(0, 0.07, 0), 0.0018, Color("#e0c8a0"), 4)
		k.kasten(o + Vector3(0.014, 0.06, 0), Vector3(0.028, 0.017, 0.001), Feinbau.BUNT[i % Feinbau.BUNT.size()])
	# Salatschüssel: Rand, Löffel, Zwiebelringe
	draht(k, Vector3(-0.6, y + 0.12, 0), 0.2, 0.006, Color("#8aa8c8"), 24)
	k.rohr(Vector3(-0.6, y + 0.13, 0.03), Vector3(-0.38, y + 0.2, 0.15), 0.007, HOLZ.lightened(0.3), 7)
	for i in 9:
		Feinbau.an(k, Transform3D(Basis(Vector3.RIGHT, _r(k, -0.5, 0.5)), Vector3(-0.6 + _r(k, -0.11, 0.11), y + 0.165, _r(k, -0.11, 0.11))), func() -> void: draht(k, Vector3.ZERO, 0.02, 0.003, Color("#e8d0e0"), 10))
	# Torte: Sahnetupfen am Fuß, Kerzen, angeschnittenes Stück auf dem Teller
	for i in 24:
		var w := TAU * i / 24.0
		k.drehteil(Vector3(0.55 + cos(w) * 0.165, y + 0.021, -0.1 + sin(w) * 0.165), [[0.0, 0.019], [0.012, 0.014], [0.024, 0.003]], Color("#f8f0e8"), 7)
		if i % 2:
			k.drehteil(Vector3(0.55 + cos(w) * 0.145, y + 0.15, -0.1 + sin(w) * 0.145), [[0.0, 0.014], [0.01, 0.01], [0.018, 0.002]], Color("#f8f0e8"), 7)
	for i in 5:
		var w := TAU * i / 5.0 + 0.3
		var o := Vector3(0.52 + cos(w) * 0.06, y + 0.17, -0.08 + sin(w) * 0.06)
		k.walze(o, 0.005, 0.07, Feinbau.BUNT[i], 7)
		k.rohr(o + Vector3.UP * 0.07, o + Vector3(0.002, 0.082, 0), 0.0012, SCHWARZ, 3)
	# Servietten, Besteck im Becher, Tellerstapel mit Rändern
	for i in 12:
		k.quader(Vector3(-0.32, y + i * 0.0028, 0.26), Vector3(0.15, 0.0026, 0.15), Color("#c8483c") if i % 3 == 0 else Color("#f0e8dc"), 0.0, 8 + i * 2.2)
	k.drehteil(Vector3(-0.1, y, 0.3), [[0.0, 0.036], [0.1, 0.044], [0.1, 0.04]], Color("#3a6a8a"), 11)
	for i in 11:
		var w := TAU * i / 11.0
		var a := Vector3(-0.1, y + 0.02, 0.3)
		var e := a + Vector3(cos(w) * 0.05, 0.17 + _r(k, -0.02, 0.02), sin(w) * 0.05)
		k.rohr(a, e, 0.0035, CHROM, 5)
		if i % 2:
			k.kugel(e, 0.011, CHROM, 6)
		else:
			for j in 3:
				k.rohr(e + Vector3((j - 1) * 0.005, 0, 0), e + Vector3((j - 1) * 0.006, 0.026, 0), 0.0015, CHROM, 3)
	for i in 4:
		draht(k, Vector3(0.2, y + 0.008 + i * 0.012, 0.28), 0.108, 0.003, Color("#3a6a8a"), 20)
	# Schildchen zum Aufstellen, Krümel, zerdrückte Trauben, eine Gabel daneben
	for x: float in [-1.15, -0.6, -0.1, 0.55, 1.1]:
		for s: float in [-1.0, 1.0]:
			k.kasten(Vector3(x, y + 0.03, 0.385 + s * 0.012), Vector3(0.09, 0.062, 0.002), PAPIER, Basis(Vector3.RIGHT, -s * 0.38))
		for j in 2:
			k.kasten(Vector3(x - 0.005, y + 0.037 - j * 0.014, 0.3995 + j * 0.0055), Vector3(0.06 - j * 0.015, 0.004, 0.001), SCHWARZ, Basis(Vector3.RIGHT, -0.38))
	for i in 90:
		k.kugel(Vector3(_r(k, -1.45, 1.45), y + 0.002, _r(k, -0.42, 0.42)), _r(k, 0.003, 0.007), k.schwanke(Color("#c89a5a"), 0.25), 4)
	for i in 22:
		k.kugel(Vector3(1.38 + _r(k, -0.05, 0.05), y + 0.012 + (i / 9) * 0.014, 0.25 + _r(k, -0.06, 0.06)), 0.013, k.schwanke(Color("#6a2a5a"), 0.2), 6)


## Sofa: Keder an den Nähten, Knöpfe, Staub in der Ritze, Brandlöcher, Fernbedienung. Die Rückenlehne steht bei −z
static func sofa(k: Kulisse) -> void:
	var leder := Color("#6a3c30")
	var naht := Color("#c89a78")
	# Rautenheftung in der Lehne, Ziernägel um die Armlehnen
	k.stelle(Vector3(0, 0, -0.292))
	BackstageWindfang.polster(k, Vector2(-0.9, 0.55), Vector2(0.9, 0.93), 12, 3, leder, 0.03)
	k.stelle(Vector3.ZERO)
	k.belag = Kulisse.LEDER
	for s: float in [-1.0, 1.0]:
		# Kissen: Keder oben und unten, Steppnaht, Falten
		for r: Array in [[0.505, 0.374], [0.385, 0.404]]:
			k.rohr(Vector3(s * 0.05, r[0], r[1]), Vector3(s * 0.92, r[0], r[1]), 0.009, leder.darkened(0.2), 7)
		k.rohr(Vector3(s * 0.05, 0.52, -0.27), Vector3(s * 0.05, 0.52, 0.36), 0.007, leder.darkened(0.2), 7)
		k.rohr(Vector3(s * 0.915, 0.522, -0.27), Vector3(s * 0.915, 0.522, 0.36), 0.007, leder.darkened(0.2), 7)
		for i in 30:
			k.kasten(Vector3(s * (0.065 + i * 0.029), 0.5215, 0.325), Vector3(0.016, 0.002, 0.003), naht)
		for i in 20:
			k.kasten(Vector3(s * 0.075, 0.5215, -0.25 + i * 0.029), Vector3(0.003, 0.002, 0.016), naht)
		for i in 9:
			k.kasten(Vector3(s * _r(k, 0.15, 0.85), 0.5212, _r(k, -0.2, 0.28)), Vector3(_r(k, 0.06, 0.2), 0.002, 0.004), leder.darkened(0.35), Basis(Vector3.UP, _r(k, -0.9, 0.9)))
		# Armlehne: Keder, Nagelreihe auf der Stirn, abgewetzte Stelle
		for x: float in [0.965, 1.145]:
			k.rohr(Vector3(s * x, 0.708, -0.28), Vector3(s * x, 0.708, 0.42), 0.007, leder.darkened(0.2), 7)
		k.stelle(Vector3(0, 0, 0.431))
		for i in 13:
			k.kugel(Vector3(s * 0.98, 0.12 + i * 0.046, 0), 0.009, MESSING, 6)
			k.kugel(Vector3(s * 1.135, 0.12 + i * 0.046, 0), 0.009, MESSING, 6)
		for i in 4:
			k.kugel(Vector3(s * (1.005 + i * 0.035), 0.69, 0), 0.009, MESSING, 6)
		k.stelle(Vector3.ZERO)
		k.kasten(Vector3(s * 1.055, 0.7125, 0.2), Vector3(0.11, 0.002, 0.26), leder.lightened(0.16))
		k._ring(Vector3(s * 1.05, 0.7142, 0.08), 0.031, 0.037, leder.darkened(0.4), 18)
	k.belag = -1
	# Zargenleiste mit Schrauben, Fransen, Füße
	k.stelle(Vector3(0, 0, 0.382))
	k.quader(Vector3(0, 0.07, 0.004), Vector3(1.86, 0.026, 0.012), HOLZ, 0.003)
	for i in 60:
		k.kasten(Vector3(-0.915 + i * 0.031, 0.045, 0.006), Vector3(0.012, 0.05, 0.006), k.schwanke(MESSING.darkened(0.2), 0.2))
	k.stelle(Vector3.ZERO)
	for s: float in [-1.0, 1.0]:
		k.drehteil(Vector3(s * 1.05, 0.0, 0.36), [[0.0, 0.02], [0.02, 0.032], [0.05, 0.026], [0.06, 0.04]], HOLZ.darkened(0.2), 10)
	# In der Ritze: Münzen, Kronkorken, Kippe, Krümel. Auf der Lehne die Fernbedienung von irgendwas
	for i in 6:
		k.drehteil(Vector3(_r(k, -0.025, 0.025), 0.392, -0.2 + i * 0.1), [[0.0, 0.011], [0.003, 0.011]], MESSING if i % 2 else CHROM, 10)
	for i in 40:
		k.kugel(Vector3(_r(k, -0.9, 0.9), 0.523, _r(k, -0.27, -0.2)), _r(k, 0.003, 0.006), k.schwanke(Color("#c8a870"), 0.3), 4)
	k.quader(Vector3(-1.05, 0.714, -0.12), Vector3(0.05, 0.018, 0.16), SCHWARZ, 0.005, 12)
	for i in 12:
		Feinbau.an(k, Feinbau.dreh_y(12, Vector3(-1.05, 0.732, -0.12)), func() -> void: k.quader(Vector3(-0.013 + (i % 3) * 0.013, 0, -0.05 + (i / 3) * 0.022), Vector3(0.008, 0.003, 0.01), Color("#c23a2a") if i == 0 else PAPIER, 0.001))
	ascher(k, Vector3(1.05, 0.714, 0.3), 0.045, 5)
	for i in 7:
		k.klecks(Vector2(_r(k, -0.85, 0.85), _r(k, 0.12, 0.34)), Vector2(_r(k, 0.02, 0.05), _r(k, 0.01, 0.03)), 0.3835, leder.darkened(0.3), 8)
