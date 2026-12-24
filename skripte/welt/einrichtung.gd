class_name Einrichtung
## Aussehen der Möbel, die umkippen können. Jedes Stück ist ein fertiges Netz mit dem Ursprung am Boden in der Mitte.


## Als Knoten für Zerstoerbar.mit()
## weite: ab dieser Entfernung unsichtbar, 0 heißt immer zu sehen
static func hole(name_: String, saat: int, macht: Callable, schatten := true, weite := 0.0) -> Node3D:
	var n := Node3D.new()
	Kulisse.haenge_an(n, Kulisse.hole("moebel_" + name_, saat, macht), schatten, weite)
	return n


static func stehtisch(saat: int) -> Node3D:
	return hole("stehtisch_%d" % (saat % 4), saat % 4 + 1, func(k: Kulisse) -> void:
		k.drehteil(Vector3.ZERO, [[0.0, 0.27], [0.025, 0.27], [0.05, 0.06], [0.1, 0.042], [0.98, 0.042], [1.04, 0.13]], Color("#3a3840"), 9)
		k.drehteil(Vector3(0, 1.04, 0), [[0.0, 0.34], [0.015, 0.36], [0.045, 0.36], [0.06, 0.345]], Color("#8a5a36"), 12)
		k.drehteil(Vector3(0, 1.045, 0), [[0.0, 0.366], [0.03, 0.366]], Color("#c9953f"), 12)
		# Ringe von Gläsern und verschütteter Rest
		k.lache(Vector3(0.12, 1.102, -0.08), 0.1, Color("#5a3820"))
		k.lache(Vector3(-0.15, 1.102, 0.1), 0.06, Color("#5a3820"))
		for i in 4:
			var w := k.zufall.randf() * TAU
			k.kugel(Vector3(cos(w) * 0.3, 1.11, sin(w) * 0.3), 0.012, Color("#e8dcc8"), 5)
		var w2 := k.zufall.randf() * TAU
		k.quader(Vector3(cos(w2) * 0.24, 1.1, sin(w2) * 0.24), Vector3(0.09, 0.004, 0.09), Color("#d8d0c0"), 0.0, 30)
		k.quader(Vector3(cos(w2 + 0.5) * 0.27, 1.1, sin(w2 + 0.5) * 0.27), Vector3(0.09, 0.004, 0.09), Color("#b8402f"), 0.0, 70))


static func tisch(g: Vector3, ton: Color) -> Node3D:
	return hole("tisch_%s_%s" % [g, ton.to_html()], 3, func(k: Kulisse) -> void:
		var n := maxi(3, roundi(g.x / 0.16)) if g.x <= g.z else maxi(3, roundi(g.z / 0.16))
		for i in n:
			var t := (i + 0.5) / n - 0.5
			if g.x <= g.z:
				k.quader(Vector3(t * g.x, g.y - 0.05, 0), Vector3(g.x / n - 0.008, 0.05, g.z), k.schwanke(ton, 0.12), 0.006)
			else:
				k.quader(Vector3(0, g.y - 0.05, t * g.z), Vector3(g.x, 0.05, g.z / n - 0.008), k.schwanke(ton, 0.12), 0.006)
		for x: float in [-1.0, 1.0]:
			k.quader(Vector3(x * (g.x / 2.0 - 0.09), g.y - 0.13, 0), Vector3(0.05, 0.08, g.z - 0.14), ton.darkened(0.3))
			for z: float in [-1.0, 1.0]:
				k.quader(Vector3(x * (g.x / 2.0 - 0.09), 0, z * (g.z / 2.0 - 0.09)), Vector3(0.07, g.y - 0.05, 0.07), ton.darkened(0.35), 0.012)
		k.quader(Vector3(0, g.y * 0.3, 0), Vector3(g.x - 0.2, 0.05, 0.05) if g.x > g.z else Vector3(0.05, 0.05, g.z - 0.2), ton.darkened(0.4)))


static func stapel(g: Vector3, ton: Color, saat: int) -> Node3D:
	return hole("stapel_%s_%s_%d" % [g, ton.to_html(), saat % 3], saat % 3 + 5, func(k: Kulisse) -> void:
		var h := g.y / 3.0
		for i in 3:
			_kiste(k, Vector3((i % 2) * 0.08 - 0.04, h * i, 0), Vector3(g.x - 0.1, h - 0.02, g.z - 0.1), ton.lightened(i * 0.06), k.zufall.randf_range(-4, 4)))


## Bretterkiste mit Rahmen und Schrägleiste
static func _kiste(k: Kulisse, o: Vector3, g: Vector3, ton: Color, dreh := 0.0) -> void:
	var war := k.lage
	k.lage = war * Transform3D(Basis(Vector3.UP, deg_to_rad(dreh)), o)
	k.quader(Vector3(0, 0.01, 0), g - Vector3(0.05, 0.02, 0.05), ton.darkened(0.35))
	var d := 0.05
	for s: float in [-1.0, 1.0]:
		var n := maxi(2, roundi(g.y / 0.17))
		for i in n:
			var y := (i + 0.5) / n * g.y
			k.kasten(Vector3(0, y, s * (g.z / 2.0 - 0.012)), Vector3(g.x - 0.02, g.y / n - 0.012, 0.022), k.schwanke(ton, 0.13))
			k.kasten(Vector3(s * (g.x / 2.0 - 0.012), y, 0), Vector3(0.022, g.y / n - 0.012, g.z - 0.02), k.schwanke(ton, 0.13))
		for x: float in [-1.0, 1.0]:
			k.kasten(Vector3(x * (g.x / 2.0 - d / 2.0), g.y / 2.0, s * g.z / 2.0), Vector3(d, g.y, 0.024), ton.lightened(0.1))
			k.kasten(Vector3(x * g.x / 2.0, g.y / 2.0, s * (g.z / 2.0 - d / 2.0)), Vector3(0.024, g.y, d), ton.lightened(0.1))
		var l := Vector2(g.x - d * 2.0, g.y)
		k.kasten(Vector3(0, g.y / 2.0, s * g.z / 2.0), Vector3(l.length() - d, d, 0.02), ton.lightened(0.05), Basis(Vector3.BACK, l.angle()))
	for i in 4:
		k.kasten(Vector3(((i + 0.5) / 4.0 - 0.5) * g.x, g.y - 0.008, 0), Vector3(g.x / 4.0 - 0.012, 0.02, g.z), k.schwanke(ton.lightened(0.08), 0.12))
	k.lage = war


## Tisch mit Decke, Platten, Schüsseln und Resten. g wie die Kollision
static func buffet(g: Vector3) -> Node3D:
	return hole("buffet", 9, func(k: Kulisse) -> void:
		k.quader(Vector3(0, g.y - 0.05, 0), Vector3(g.x, 0.05, g.z), Color("#e4dac8"), 0.01)
		for i in 20:
			for s: float in [-1.0, 1.0]:
				k.quader(Vector3((i - 9.5) * g.x / 20.0, 0.16 + k.zufall.randf() * 0.05, s * (g.z / 2.0 + (0.012 if i % 2 else -0.012))), Vector3(g.x / 20.0, g.y - 0.2, 0.03), k.schwanke(Color("#e4dac8") if i % 4 < 2 else Color("#c8483c"), 0.06))
		for x: float in [-1.0, 1.0]:
			for i in 6:
				k.quader(Vector3(x * (g.x / 2.0 + (0.01 if i % 2 else -0.01)), 0.18, (i - 2.5) * g.z / 6.0), Vector3(0.03, g.y - 0.22, g.z / 6.0), k.schwanke(Color("#e4dac8"), 0.06))
		var y := g.y
		k.lache(Vector3(0.45, y + 0.002, 0.2), 0.16, Color("#a03a2a"))
		k.lache(Vector3(-0.9, y + 0.002, -0.22), 0.12, Color("#8a6a2a"))
		# Aufschnitt, Würstchen, Salat, Käsewürfel, Torte
		k.quader(Vector3(-1.15, y, 0.05), Vector3(0.5, 0.02, 0.34), Color("#b8bcc4"), 0.01, 6)
		for i in 9:
			k.drehteil(Vector3(-1.32 + (i % 3) * 0.16, y + 0.02 + (i % 2) * 0.012, -0.05 + (i / 3) * 0.1), [[0.0, 0.07], [0.012, 0.066]], [Color("#c8706a"), Color("#d89a7a"), Color("#a8463c")][i % 3], 8)
		k.drehteil(Vector3(-0.6, y, 0.0), [[0.0, 0.12], [0.12, 0.2]], Color("#6a8ab0"), 10)
		for i in 16:
			k.kugel(Vector3(-0.6 + k.zufall.randf_range(-0.12, 0.12), y + 0.12 + k.zufall.randf() * 0.03, k.zufall.randf_range(-0.12, 0.12)), 0.035, [Color("#6a9a3a"), Color("#8ab04a"), Color("#c8402f"), Color("#e0c060")][i % 4], 5)
		k.quader(Vector3(-0.1, y, -0.12), Vector3(0.42, 0.02, 0.3), Color("#b8bcc4"), 0.01, -8)
		for i in 8:
			k.rohr(Vector3(-0.26 + i * 0.045, y + 0.04, -0.22), Vector3(-0.24 + i * 0.045, y + 0.04, -0.02), 0.019, Color("#b0563a").darkened(k.zufall.randf() * 0.25), 6)
		k.drehteil(Vector3(0.55, y, -0.1), [[0.0, 0.2], [0.02, 0.21]], Color("#d8d4cc"), 11)
		k.drehteil(Vector3(0.55, y + 0.02, -0.1), [[0.0, 0.16], [0.12, 0.16], [0.13, 0.15]], Color("#e8a0b4"), 11)
		k.drehteil(Vector3(0.52, y + 0.15, -0.08), [[0.0, 0.08], [0.06, 0.05]], Color("#f4e8e0"), 8)
		for i in 7:
			k.kugel(Vector3(0.55 + cos(i * 0.9) * 0.13, y + 0.16, -0.1 + sin(i * 0.9) * 0.13), 0.018, Color("#c8202c"), 5)
		for i in 12:
			var o := Vector3(1.0 + (i % 4) * 0.07, y, 0.12 + (i / 4) * 0.07)
			k.quader(o, Vector3(0.035, 0.035, 0.035), Color("#e8c04a"), 0.0, i * 20)
			k.rohr(o + Vector3.UP * 0.03, o + Vector3(0.005, 0.09, 0), 0.003, Color("#e0c8a0"), 3)
		k.gelage(Vector3(1.15, y, -0.2), Vector2(0.55, 0.4), 5)
		for i in 4:
			k.teller(Vector3(0.2, y + i * 0.012, 0.28), 0.11))


static func bierpong(g: Vector3) -> Node3D:
	return hole("bierpong", 4, func(k: Kulisse) -> void:
		var blau := Color("#2f6a9a")
		k.quader(Vector3(0, g.y - 0.05, 0), Vector3(g.x, 0.05, g.z), blau, 0.01)
		for z: float in [-1.0, 0.0, 1.0]:
			k.matte(Vector3(0, g.y + 0.002, z * (g.z / 2.0 - 0.06)), Vector2(g.x - 0.08, 0.035), Color("#e8e4d8"))
		for x: float in [-1.0, 1.0]:
			k.matte(Vector3(x * (g.x / 2.0 - 0.06), g.y + 0.0025, 0), Vector2(0.035, g.z - 0.1), Color("#e8e4d8"))
			for z: float in [-0.85, 0.85]:
				k.rohr(Vector3(x * 0.36, 0, z - 0.12), Vector3(x * 0.36, g.y - 0.05, z + 0.12), 0.02, Color("#8a8f98"), 6)
				k.rohr(Vector3(x * 0.36, 0, z + 0.12), Vector3(x * 0.36, g.y - 0.05, z - 0.12), 0.02, Color("#8a8f98"), 6)
		k.lache(Vector3(0.12, g.y + 0.003, 0.35), 0.16, Color("#9ab0b8"))
		k.lache(Vector3(-0.2, g.y + 0.003, -0.4), 0.1, Color("#9ab0b8"))
		k.kugel(Vector3(0.24, g.y + 0.02, 0.1), 0.02, Color("#f4f0e4"), 7)
		k.kugel(Vector3(-0.3, 0.02, 1.0), 0.02, Color("#f4f0e4"), 7))


## Flacher Tisch der Chill-Ecke aus zwei Paletten
static func chilltisch(g: Vector3) -> Node3D:
	return hole("chilltisch", 6, func(k: Kulisse) -> void:
		var ton := Color("#a4774a")
		for y: float in [0.06, 0.28]:
			for i in 7:
				k.quader(Vector3(0, y + 0.11, (i - 3) * g.z / 7.0), Vector3(g.x - 0.02, 0.024, g.z / 7.0 - 0.025), k.schwanke(ton, 0.14))
			for x: float in [-0.32, 0.0, 0.32]:
				for z: float in [-0.5, 0.0, 0.5]:
					k.quader(Vector3(x, y, z), Vector3(0.1, 0.11, 0.12), ton.darkened(0.35))
		for x: float in [-0.3, 0.3]:
			for z: float in [-0.52, 0.52]:
				k.drehteil(Vector3(x, 0, z), [[0.0, 0.03], [0.06, 0.03]], Color("#2a2a30"), 6)
		k.quader(Vector3(0, g.y - 0.085, 0), Vector3(g.x, 0.03, g.z), Color("#7a4c32"), 0.008)
		k.quader(Vector3(0, g.y - 0.055, 0), Vector3(g.x - 0.03, 0.055, g.z - 0.03), Color("#8a5a3c"), 0.01)
		# Brandlöcher, Blättchen, Feuerzeug
		for i in 5:
			k.lache(Vector3(k.zufall.randf_range(-0.3, 0.3), g.y + 0.002, k.zufall.randf_range(-0.55, 0.55)), 0.018, Color("#2a1a14"), 7)
		k.quader(Vector3(0.3, g.y, 0.2), Vector3(0.05, 0.02, 0.08), Color("#d8402f"), 0.0, 20)
		k.quader(Vector3(-0.3, g.y, 0.18), Vector3(0.022, 0.018, 0.075), Color("#3fa0c8"), 0.0, -35)
		k.drehteil(Vector3(0.31, g.y, -0.28), [[0.0, 0.05], [0.028, 0.06]], Color("#3a3a44"), 9)
		k.quader(Vector3(-0.32, g.y, -0.18), Vector3(0.09, 0.012, 0.13), Color("#c8b888"), 0.0, 12))


## Pappkamerad: Detlef, zum Umtreten
static func aufsteller() -> Node3D:
	return hole("aufsteller", 2, func(k: Kulisse) -> void:
		k.quader(Vector3(0, 0, -0.02), Vector3(0.5, 0.03, 0.24), Color("#8a6a42"))
		k.kasten(Vector3(0, 0.55, -0.1), Vector3(0.12, 1.1, 0.02), Color("#a8824e"), Basis(Vector3.RIGHT, 0.14))
		var schicht := func(punkte: Array, z: float, ton: Color) -> void:
			var p := PackedVector2Array()
			for v: Vector2 in punkte:
				p.append(v)
			k.vieleck(p, z, ton)
		var umriss := [Vector2(-0.24, 0.02), Vector2(0.24, 0.02), Vector2(0.25, 0.85), Vector2(0.31, 1.05), Vector2(0.29, 1.42), Vector2(0.17, 1.5), Vector2(0.19, 1.74), Vector2(0.08, 1.82), Vector2(-0.12, 1.82), Vector2(-0.19, 1.7), Vector2(-0.15, 1.5), Vector2(-0.30, 1.4), Vector2(-0.31, 1.0), Vector2(-0.25, 0.85)]
		schicht.call(umriss, 0.0, Color("#f0e8d8"))
		var hinten := umriss.duplicate()
		hinten.reverse()
		k.lage = Transform3D(Basis(Vector3.UP, PI), Vector3(0, 0, -0.012))
		schicht.call(umriss.map(func(v: Vector2) -> Vector2: return Vector2(-v.x, v.y)), 0.0, Color("#a8824e"))
		k.lage = Transform3D.IDENTITY
		schicht.call([Vector2(-0.19, 0.06), Vector2(-0.02, 0.06), Vector2(0.0, 0.8), Vector2(-0.21, 0.82)], 0.006, Color("#e4dccb"))
		schicht.call([Vector2(0.03, 0.06), Vector2(0.19, 0.06), Vector2(0.21, 0.82), Vector2(0.0, 0.8)], 0.006, Color("#d8cfbc"))
		schicht.call([Vector2(-0.22, 0.8), Vector2(0.22, 0.8), Vector2(0.25, 1.38), Vector2(0.1, 1.47), Vector2(-0.1, 1.47), Vector2(-0.26, 1.36)], 0.008, Color("#c8953a"))
		for f: Array in [[Vector2(-0.12, 1.2), Color("#2a1a1a")], [Vector2(0.1, 1.05), Color("#a02a34")], [Vector2(0.14, 1.3), Color("#2a1a1a")], [Vector2(-0.08, 0.95), Color("#a02a34")]]:
			k.klecks(f[0], Vector2(0.06, 0.05), 0.011, f[1], 6)
		schicht.call([Vector2(-0.06, 1.46), Vector2(0.0, 1.18), Vector2(0.06, 1.46)], 0.012, Color("#c98a5a"))
		schicht.call([Vector2(-0.11, 1.45), Vector2(0.11, 1.45), Vector2(0.13, 1.7), Vector2(-0.13, 1.7)], 0.014, Color("#c98a5a"))
		schicht.call([Vector2(-0.15, 1.62), Vector2(-0.06, 1.7), Vector2(0.13, 1.68), Vector2(0.16, 1.76), Vector2(0.05, 1.8), Vector2(-0.12, 1.79)], 0.016, Color("#e0b84a"))
		k.feld(Vector2(0, 1.62), Vector2(0.23, 0.05), 0.018, Color("#2a2030"))
		k.feld(Vector2(0, 1.51), Vector2(0.12, 0.035), 0.018, Color("#f4f0e4")))


static func jackenstaender() -> Node3D:
	return hole("jackenstaender", 8, func(k: Kulisse) -> void:
		var stahl := Color("#8a8f98")
		for i in 3:
			var w := TAU * i / 3.0
			k.rohr(Vector3(cos(w) * 0.26, 0.02, sin(w) * 0.26), Vector3(0, 0.2, 0), 0.018, stahl, 5)
		k.rohr(Vector3(0, 0.1, 0), Vector3(0, 1.7, 0), 0.022, stahl, 6)
		for i in 5:
			var w := TAU * i / 5.0
			k.rohr(Vector3(0, 1.62, 0), Vector3(cos(w) * 0.2, 1.7, sin(w) * 0.2), 0.013, stahl, 5)
			k.stelle(Vector3(cos(w) * 0.2, 0, sin(w) * 0.2), -rad_to_deg(w) + 90)
			ClubKulisse._jacke(k, Vector3(0, 1.66, 0), [Color("#3a4a6a"), Color("#6a3a4a"), Color("#7a6a3a"), Color("#2c2c34"), Color("#4a6a5a")][i])
			k.stelle(Vector3.ZERO))


## Vier große Boxen übereinander, mit Spanngurten. 1,1 × 4 × 0,9 m, vorn ist +z
static func boxenturm() -> Node3D:
	return hole("boxenturm", 3, func(k: Kulisse) -> void:
		for i in 4:
			var o := Vector3(k.zufall.randf_range(-0.02, 0.02), i, 0)
			k.box(o, Vector3(1.1, 0.97, 0.9), Color("#24212c"), [Color("#ff4fb4"), Color("#4fd8ff"), Color("#ffb03a"), Color("#ff4fb4")][i], 1 if i % 2 == 0 else 2)
			for x: float in [-1.0, 1.0]:
				for y: float in [0.03, 0.94]:
					k.quader(o + Vector3(x * 0.52, y - 0.03, 0.42), Vector3(0.1, 0.1, 0.1), Color("#8a90a0"))
				k.quader(o + Vector3(x * 0.555, 0.42, 0), Vector3(0.02, 0.09, 0.26), Color("#0f0d14"))
		for x: float in [-0.36, 0.36]:
			k.quader(Vector3(x, 0, 0.47), Vector3(0.05, 3.97, 0.012), Color("#d8802a"))
			k.quader(Vector3(x, 3.97, 0), Vector3(0.05, 0.012, 0.95), Color("#d8802a"))
			k.quader(Vector3(x, 1.4, 0.48), Vector3(0.1, 0.12, 0.04), Color("#8a90a0"))
		k.quader(Vector3(0, 0.0, 0), Vector3(1.16, 0.05, 0.96), Color("#6a4a2c")))


## Bodenbox für die Musiker, schaut schräg nach oben
static func monitorbox() -> Node3D:
	return hole("monitorbox", 2, func(k: Kulisse) -> void:
		var ton := Color("#2c2a36")
		k.vieleck(PackedVector2Array([Vector2(-0.3, 0.0), Vector2(0.3, 0.0), Vector2(0.3, 0.16), Vector2(-0.3, 0.16)]), 0.2, ton)
		k.viereck(Vector3(-0.3, 0.16, 0.2), Vector3(-0.3, 0.35, -0.12), Vector3(0.3, 0.35, -0.12), Vector3(0.3, 0.16, 0.2), ton.lightened(0.1))
		k.quader(Vector3(0, 0, -0.04), Vector3(0.58, 0.34, 0.24), ton)
		k.lage = Transform3D(Basis(Vector3.RIGHT, atan2(0.32, 0.19) - 0.0), Vector3(0, 0.262, 0.045))
		k.drehteil(Vector3(-0.08, 0, 0), [[0.0, 0.14], [0.02, 0.13]], ton.darkened(0.5), 12)
		k.drehteil(Vector3(-0.08, 0.02, 0), [[0.0, 0.05], [0.015, 0.03]], ton.lightened(0.2), 8)
		k.quader(Vector3(0.17, 0, 0), Vector3(0.16, 0.015, 0.18), ton.darkened(0.5)))


## Schlagzeug, vorn ist +z
static func schlagzeug() -> Node3D:
	return hole("schlagzeug", 7, func(k: Kulisse) -> void:
		var rot := Color("#b0413e")
		var chrom := Color("#a8aeb8")
		var fell := Color("#e8e0d0")
		k.matte(Vector3(0, 0.014, 0), Vector2(2.3, 1.9), Color("#4a2a3a"))
		k.matte(Vector3(0, 0.0155, 0), Vector2(2.1, 1.7), Color("#7a4a3a"))
		# Liegende Basstrommel
		k.stelle(Vector3(0, 0.36, 0.15), 0, 90)
		k.drehteil(Vector3.ZERO, [[0.0, 0.33], [0.42, 0.33]], rot, 14)
		k.drehteil(Vector3(0, 0.40, 0), [[0.0, 0.35], [0.05, 0.35]], chrom, 14)
		k.drehteil(Vector3(0, 0.44, 0), [[0.0, 0.32], [0.015, 0.31]], fell, 14)
		k.stoff = "hell"
		k.drehteil(Vector3(0, 0.456, 0), [[0.0, 0.17], [0.003, 0.17]], Color("#ff4fb4"), 5)
		k.stoff = "matt"
		k.stelle(Vector3.ZERO)
		# Standtoms, Snare, Hängetoms
		for t: Array in [[Vector3(-0.62, 0.32, -0.05), 0.2, 0.3], [Vector3(0.64, 0.26, -0.05), 0.24, 0.38], [Vector3(-0.22, 0.74, 0.22), 0.16, 0.2], [Vector3(0.22, 0.74, 0.22), 0.18, 0.22]]:
			k.stelle(t[0], 0, -10 if t[0].y > 0.6 else 0)
			k.drehteil(Vector3.ZERO, [[0.0, t[1]], [t[2], t[1]]], rot, 12)
			for y: float in [0.0, t[2] - 0.03]:
				k.drehteil(Vector3(0, y, 0), [[0.0, t[1] * 1.06], [0.03, t[1] * 1.06]], chrom, 12)
			k.drehteil(Vector3(0, t[2], 0), [[0.0, t[1] * 0.97], [0.006, t[1] * 0.96]], fell, 12)
			for i in 6:
				var w := TAU * i / 6.0
				k.rohr(Vector3(cos(w) * t[1] * 1.03, 0.02, sin(w) * t[1] * 1.03), Vector3(cos(w) * t[1] * 1.03, t[2] - 0.02, sin(w) * t[1] * 1.03), 0.009, chrom, 4)
			k.stelle(Vector3.ZERO)
		for t: Array in [[-0.62, 0.17], [0.64, 0.2]]:
			for i in 3:
				var w := TAU * i / 3.0
				k.rohr(Vector3(t[0] + cos(w) * t[1], 0.32, -0.05 + sin(w) * t[1]), Vector3(t[0] + cos(w) * t[1] * 1.3, 0.0, -0.05 + sin(w) * t[1] * 1.3), 0.012, chrom, 4)
		# Becken auf Ständern, eines hat einen Sprung
		for b: Array in [[Vector3(-0.85, 1.25, 0.25), 0.27, 9.0], [Vector3(0.88, 1.35, 0.2), 0.3, -11.0], [Vector3(-0.98, 0.95, -0.3), 0.2, 0.0]]:
			var o: Vector3 = b[0]
			k.rohr(Vector3(o.x, 0.25, o.z), o, 0.013, chrom, 5)
			for i in 3:
				var w := TAU * i / 3.0
				k.rohr(Vector3(o.x, 0.3, o.z), Vector3(o.x + cos(w) * 0.24, 0.0, o.z + sin(w) * 0.24), 0.011, chrom, 4)
			k.stelle(o, 0, 0, b[2])
			k.drehteil(Vector3.ZERO, [[0.0, b[1]], [0.01, b[1] * 0.96], [0.03, b[1] * 0.3], [0.055, b[1] * 0.12]], Color("#d0a040"), 14)
			k.stelle(Vector3.ZERO)
		k.dreieck(Vector3(-1.12, 1.24, 0.3), Vector3(-0.95, 1.27, 0.27), Vector3(-1.08, 1.25, 0.42), Color("#2a1a1a")))
