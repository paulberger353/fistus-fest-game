class_name PlatzBoden
## Spuren auf dem Boden des Vorplatzes: Pflasterrinne, Bordsteine, Ölflecken, Reifenspuren, Kippen. Dazu, wie jeder Raum unter den Füßen klingt.

const STEIN := Color("#6e6a72")
const OEL := Color("#15131a")
const HOF := Color("#42403f")
const ASPHALT := Color("#3d3b44")


static func stelle_auf(wurzel: Node3D) -> void:
	for t: Array in [["mitte", _mitte], ["hof", _hof], ["strasse", _strasse]]:
		var k := Node3D.new()
		k.name = "Boden_" + t[0]
		wurzel.add_child(k)
		Kulisse.haenge_an(k, Kulisse.hole("platzboden_" + t[0], hash(t[0]) % 1000, t[1]))


## Der erste Treffer zählt, Kleines steht deshalb vorn
static func klaenge(z: Zone) -> void:
	for f: Array in [[Rect2(25.5, -6.5, 5, 5), "schritt_holz"], [Rect2(26.9, -8, 2.2, 8), "schritt_holz"], [Rect2(-26, -4, 6, 6), "schritt_kies"], [Rect2(-20, -4, 8, 1.6), "schritt_blech"],
			[Rect2(-34, -4, 8, 2.8), "schritt_blech"], [Rect2(24.9, 2.8, 3.8, 13.4), "schritt_kies"], [Rect2(19.9, -1, 8.8, 4), "schritt_kies"], [Rect2(24.9, -12.2, 3.8, 11.6), "schritt_kies"],
			[Rect2(20, -16, 14, 32), "schritt_wiese"], [Rect2(-34, -1.2, 14, 17.2), "schritt_beton"], [Rect2(-8.8, 12.7, 8.2, 3.3), "schritt_beton"], [Rect2(-34, 16, 68, 2.4), "schritt_beton"], [Rect2(-34, 25.6, 68, 2.4), "schritt_beton"]]:
		z.boden_klang(f[0], f[1])


## Fleck ohne harte Kante: drei Ringe, jeder etwas näher am Ton des Bodens
static func fleck(k: Kulisse, mitte: Vector3, r: float, ton: Color, grund: Color, ecken := 9) -> void:
	var form := []
	for i in ecken:
		var w := TAU * i / ecken
		form.append(Vector3(cos(w), 0, sin(w)) * r * k.zufall.randf_range(0.72, 1.12))
	var stufen := [0.0, 0.52, 0.78, 1.0]
	for i in ecken:
		var a: Vector3 = form[i]
		var b: Vector3 = form[(i + 1) % ecken]
		k.dreieck(mitte, mitte + a * stufen[1], mitte + b * stufen[1], ton)
		for s in range(1, 3):
			var t := ton.lerp(grund, 0.38 * s)
			k.dreieck(mitte + a * stufen[s], mitte + a * stufen[s + 1], mitte + b * stufen[s + 1], t)
			k.dreieck(mitte + a * stufen[s], mitte + b * stufen[s + 1], mitte + b * stufen[s], t)


## Zwei Bahnen Gummi entlang der Punkte, immer wieder unterbrochen
static func _reifen(k: Kulisse, punkte: Array, y: float, grund: Color, spur := 1.5) -> void:
	for i in punkte.size() - 1:
		var a: Vector2 = punkte[i]
		var b: Vector2 = punkte[i + 1]
		var n := maxi(1, roundi(a.distance_to(b) / 0.55))
		var quer := (b - a).normalized().orthogonal()
		for s: float in [-0.5, 0.5]:
			for j in n:
				if k.zufall.randf() < 0.3:
					continue
				var m := a.lerp(b, (j + 0.5) / n) + quer * spur * s
				k.matte(Vector3(m.x, y, m.y), Vector2(0.19, a.distance_to(b) / n), grund.lerp(OEL, k.zufall.randf_range(0.25, 0.6)), rad_to_deg(atan2(b.x - a.x, b.y - a.y)))


static func _bordstein(k: Kulisse, a: Vector2, b: Vector2, hoch := 0.05) -> void:
	var n := roundi(a.distance_to(b) / 0.8)
	var dreh := rad_to_deg(-atan2(b.y - a.y, b.x - a.x))
	for i in n:
		var m := a.lerp(b, (i + 0.5) / n)
		# Hier und da ist einer abgesackt oder fehlt
		var z := k.zufall.randf()
		if z < 0.05:
			continue
		k.quader(Vector3(m.x, 0, m.y), Vector3(0.77, hoch * (0.45 if z < 0.15 else 1.0), 0.17), k.schwanke(STEIN, 0.16), 0.012, dreh + (k.zufall.randf_range(-5.0, 5.0) if z < 0.3 else 0.0))


## Linie aus Kreide oder alter Farbe, stellenweise abgetreten
static func _linie(k: Kulisse, punkte: Array, breit: float, ton: Color, y := 0.0071, weg := 0.12) -> void:
	for i in punkte.size() - 1:
		var a: Vector2 = punkte[i]
		var b: Vector2 = punkte[i + 1]
		var n := maxi(1, roundi(a.distance_to(b) / 0.32))
		for j in n:
			if k.zufall.randf() < weg:
				continue
			var m := a.lerp(b, (j + 0.5) / n)
			k.matte(Vector3(m.x, y, m.y), Vector2(breit * k.zufall.randf_range(0.7, 1.15), a.distance_to(b) / n * 1.04), k.schwanke(ton, 0.14), rad_to_deg(atan2(b.x - a.x, b.y - a.y)))


## Der Kampfplatz im Westen bleibt frei, erzählt aber am Boden: Hüpfkästchen bis zur Flasche und der Umriss von einem, der es versucht hat
static func _kreide(k: Kulisse) -> void:
	var kreide := Color("#b9b6c4")
	var blau := Color("#7f9ec4")
	var lage := Transform2D(deg_to_rad(-14.0), Vector2(-12.2, 9.6))
	var feld := func(x: float, z: float) -> void:
		_linie(k, [Vector2(x, z), Vector2(x + 0.6, z), Vector2(x + 0.6, z + 0.6), Vector2(x, z + 0.6), Vector2(x, z)].map(func(p: Vector2) -> Vector2: return lage * p), 0.035, kreide, 0.0074, 0.06)
	for f: Array in [[0.0, 0.0], [0.6, 0.0], [1.2, -0.3], [1.2, 0.3], [1.8, 0.0], [2.4, -0.3], [2.4, 0.3], [3.0, 0.0]]:
		feld.call(f[0], f[1])
	# Statt des Himmels kommt am Ende das Bier
	_linie(k, [Vector2(3.75, 0.1), Vector2(4.35, 0.1), Vector2(4.5, 0.22), Vector2(4.8, 0.22), Vector2(4.8, 0.38), Vector2(4.5, 0.38), Vector2(4.35, 0.5), Vector2(3.75, 0.5), Vector2(3.75, 0.1)].map(func(p: Vector2) -> Vector2: return lage * p), 0.045, Color("#d8b24a"), 0.0074, 0.0)
	var mann := [Vector2(0, 0), Vector2(0.16, 0.1), Vector2(0.18, 0.3), Vector2(0.1, 0.42), Vector2(0.42, 0.52), Vector2(0.86, 0.24), Vector2(0.96, 0.36), Vector2(0.44, 0.78), Vector2(0.32, 1.1), Vector2(0.62, 1.6), Vector2(0.86, 1.98), Vector2(0.66, 2.06), Vector2(0.3, 1.66), Vector2(0.04, 1.3),
		Vector2(-0.2, 1.7), Vector2(-0.16, 2.2), Vector2(-0.38, 2.2), Vector2(-0.44, 1.6), Vector2(-0.3, 1.1), Vector2(-0.34, 0.74), Vector2(-0.74, 0.96), Vector2(-0.92, 0.66), Vector2(-0.8, 0.56), Vector2(-0.4, 0.5), Vector2(-0.1, 0.42), Vector2(-0.2, 0.28), Vector2(-0.16, 0.08), Vector2(0, 0)]
	var wo := Transform2D(deg_to_rad(38.0), Vector2(-9.2, 5.4))
	_linie(k, mann.map(func(p: Vector2) -> Vector2: return wo * p), 0.05, kreide, 0.0076, 0.04)
	# Die Flasche lag daneben, sie haben sie auch umrandet
	_linie(k, [Vector2(1.2, 0.1), Vector2(1.36, 0.1), Vector2(1.36, 0.42), Vector2(1.31, 0.5), Vector2(1.31, 0.66), Vector2(1.25, 0.66), Vector2(1.25, 0.5), Vector2(1.2, 0.42), Vector2(1.2, 0.1)].map(func(p: Vector2) -> Vector2: return wo * p), 0.035, blau, 0.0076, 0.0)


static func _mitte(k: Kulisse) -> void:
	# Pflasterrinne quer über den Platz, sie führt von der Außentreppe zum Park
	var alt := k.belag
	k.belag = -1
	for i in 124:
		var x := -11.6 + i * 0.25
		var z := 3.35 + 0.35 * sin(x * 0.23)
		if absf(x - 1.0) < 1.1 or x > 6.9 and x < 17.1 and k.zufall.randf() < 0.12:
			continue
		for s in 3:
			if k.zufall.randf() < 0.04:
				continue
			k.quader(Vector3(x + 0.125 * (s % 2), 0, z - 0.2 + s * 0.2), Vector3(0.23, 0.012 if s == 1 else 0.018, 0.18), k.schwanke(STEIN.darkened(0.25 if s == 1 else 0.12), 0.2))
	# Gehwegplatten an der Haltestelle, mit Bordstein davor
	k.fliesen(Rect2(-8.6, 12.8, 7.9, 3.1), 0.016, Color("#625f68"), 0.62, Color(0, 0, 0, 0), 0.05)
	_bordstein(k, Vector2(-0.6, 12.7), Vector2(-0.6, 15.8))
	_bordstein(k, Vector2(-8.7, 12.7), Vector2(-8.7, 15.8))
	# Rund um die Müllinsel
	for e: Array in [[Vector2(1.35, -3.3), Vector2(4.65, -3.3)], [Vector2(1.35, 0.1), Vector2(4.65, 0.1)], [Vector2(1.3, -3.2), Vector2(1.3, 0.0)], [Vector2(4.7, -3.2), Vector2(4.7, 0.0)]]:
		_bordstein(k, e[0], e[1], 0.035)
	_kreide(k)
	# Unter jedem Auto tropft es
	for p: Array in [[9.0, 5.6, 0.8], [9.3, 8.6, 0.5], [15.0, 3.9, 0.7], [15.5, 11.2, 0.9], [12.0, 6.8, 0.6], [10.6, 12.2, 0.7], [1.2, 5.2, 0.8], [15.0, -5.0, 0.7], [15.2, -9.0, 0.6], [-5.6, 1.4, 0.4]]:
		fleck(k, Vector3(p[0], 0.0068, p[1]), p[2], OEL, ASPHALT)
		fleck(k, Vector3(p[0] + 0.5, 0.0069, p[1] - 0.35), p[2] * 0.3, OEL.lightened(0.05), ASPHALT, 7)
	# Ruß um die Feuertonne
	fleck(k, Vector3(-9, 0.0067, -0.5), 1.5, Color("#1a1716"), ASPHALT, 13)
	_reifen(k, [Vector2(-14.5, 10.5), Vector2(-9.0, 9.6), Vector2(-3.0, 8.9), Vector2(3.0, 9.2), Vector2(7.5, 10.4)], 0.0066, ASPHALT)
	_reifen(k, [Vector2(12.0, 9.8), Vector2(10.5, 11.0), Vector2(7.0, 11.4)], 0.0066, ASPHALT)
	# Zertretene Flugblätter und platte Pappe
	for i in 46:
		var p := Vector2(k.zufall.randf_range(-13, 13), k.zufall.randf_range(-5.4, 14))
		k.matte(Vector3(p.x, 0.0078 + i * 0.00001, p.y), Vector2(0.21, 0.3) if i % 9 else Vector2(0.62, 0.46), k.schwanke([Color("#8f8a96"), Color("#a35a7a"), Color("#a8904a"), Color("#4f7f86")][i % 4] if i % 9 else Color("#7a5e3e"), 0.2), k.zufall.randf() * 180.0)
	k.belag = alt
	# Dreck sammelt sich dort, wo der Wind ihn liegen lässt
	for r: Array in [[Rect2(-11.8, -15.6, 13, 0.9), 26], [Rect2(-19.6, 15.0, 10, 0.7), 18], [Rect2(18.8, -15, 0.9, 13), 20], [Rect2(1.4, 0.2, 3.3, 0.5), 14], [Rect2(8.6, -3.4, 4.8, 2.9), 26], [Rect2(-10.6, -2.4, 3.4, 3.8), 18]]:
		k.muell(r[0], r[1], 0.012)


static func _hof(k: Kulisse) -> void:
	# Betonplatten mit Fugen
	for i in 5:
		k.matte(Vector3(-32.4 + i * 2.8, 0.0062, 7.4), Vector2(0.035, 17.0), HOF.darkened(0.45))
	for i in 6:
		k.matte(Vector3(-27, 0.0062, 0.4 + i * 2.8), Vector2(14.0, 0.035), HOF.darkened(0.45))
	for p: Array in [[-29.2, 3.6, 1.0], [-28.4, 0.8, 0.6], [-32.4, 7.0, 1.1], [-32.0, 11.6, 0.8], [-26.0, 9.0, 0.7], [-24.0, 12.6, 0.9], [-23.2, 6.6, 0.5]]:
		fleck(k, Vector3(p[0], 0.0068, p[1]), p[2], OEL, HOF)
		fleck(k, Vector3(p[0] - 0.7, 0.0069, p[1] + 0.5), p[2] * 0.35, OEL, HOF, 7)
	_reifen(k, [Vector2(-20.4, 10.5), Vector2(-24.0, 10.2), Vector2(-27.6, 8.0), Vector2(-29.2, 4.4)], 0.0066, HOF, 1.6)
	_reifen(k, [Vector2(-20.6, 11.2), Vector2(-25.0, 11.8), Vector2(-29.0, 13.2), Vector2(-32.4, 13.4)], 0.0066, HOF, 1.8)
	# Nachts übt hier einer Kreise mit dem Lieferwagen
	for s: float in [1.55, 3.0]:
		_reifen(k, range(17).map(func(i: int) -> Vector2: return Vector2(-26.6, 8.2) + Vector2.from_angle(TAU * i / 16.0) * s * Vector2(1.0, 0.92)), 0.0067, HOF, 0.32)
	# Ladezone, seit Jahren nicht nachgezogen
	_linie(k, [Vector2(-31.2, 5.2), Vector2(-23.4, 5.2), Vector2(-23.4, 11.6), Vector2(-31.2, 11.6), Vector2(-31.2, 5.2)], 0.14, Color("#8f8d94"), 0.0069, 0.22)
	for i in 9:
		_linie(k, [Vector2(-31.2 + i * 0.86, 10.6), Vector2(-30.5 + i * 0.86, 11.5)], 0.12, Color("#8f8d94"), 0.0069, 0.25)
	# Jemand ist in die gelbe Farbe getreten und zur Rampe gehumpelt
	fleck(k, Vector3(-25.0, 0.0072, 10.2), 0.55, Color("#c79a2c"), HOF.lerp(Color("#c79a2c"), 0.6), 11)
	for i in 13:
		var p := Vector2(-25.3, 9.7).lerp(Vector2(-30.6, 5.6), i / 12.0)
		k.matte(Vector3(p.x + (0.11 if i % 2 else -0.11), 0.0074, p.y + (0.13 if i % 2 else -0.13)), Vector2(0.1, 0.27), Color("#c79a2c").lerp(HOF, i / 15.0), 52.0 + (9.0 if i % 2 else -9.0))
	for i in 12:
		var p := Vector2(k.zufall.randf_range(-31, -22), k.zufall.randf_range(3, 13))
		k.matte(Vector3(p.x, 0.0078, p.y), Vector2(0.21, 0.3) if i % 4 else Vector2(0.7, 0.5), k.schwanke(Color("#8f8a96") if i % 4 else Color("#7a5e3e"), 0.2), k.zufall.randf() * 180.0)
	# Gelbe Sperrfläche vor der Auffahrt
	for i in 8:
		k.matte(Vector3(-33.2 + i * 0.42, 0.0071, 4.9), Vector2(0.14, 1.3), k.schwanke(Color("#b8922c"), 0.2), 35.0)


static func _strasse(k: Kulisse) -> void:
	# Bremsspur bis zum Hydranten, der Rest ist Alltag
	_reifen(k, [Vector2(18.0, 20.4), Vector2(10.5, 20.5), Vector2(4.0, 20.9), Vector2(0.4, 22.0)], 0.0066, Color("#2c2b33"))
	for p: Array in [[-6.4, 22.4, 0.8], [15.6, 22.6, 0.9], [-19.0, 20.4, 0.7], [25.0, 21.0, 0.8]]:
		fleck(k, Vector3(p[0], 0.0068, p[1]), p[2], OEL, Color("#2c2b33"))


## Leuchtpunkte, die im Park über der Wiese treiben
static func gluehwuermchen(ort: Vector3, halb: Vector3) -> CPUParticles3D:
	var p := CPUParticles3D.new()
	p.position = ort
	p.amount = 26
	p.lifetime = 7.0
	p.preprocess = 7.0
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	p.emission_box_extents = halb
	p.gravity = Vector3.ZERO
	p.direction = Vector3.UP
	p.spread = 180.0
	p.initial_velocity_min = 0.08
	p.initial_velocity_max = 0.3
	var kurve := Curve.new()
	for q: Vector2 in [Vector2(0, 0), Vector2(0.15, 1), Vector2(0.4, 0.15), Vector2(0.6, 1), Vector2(0.85, 0.2), Vector2(1, 0)]:
		kurve.add_point(q)
	p.scale_amount_curve = kurve
	var kugel := SphereMesh.new()
	kugel.radius = 0.022
	kugel.height = 0.044
	kugel.radial_segments = 5
	kugel.rings = 2
	kugel.material = Bau.farbe(Color("#d8ff6a"), 3.0)
	p.mesh = kugel
	p.visibility_range_end = 30.0
	return p
