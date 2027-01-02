class_name Strassenmoebel
## Was draußen steht, fein gebaut und ohne Kollision: Dixi, Lastenrad, Haltestelle, Container, Campingstuhl, Mülltonne.


## Vorn ist +x. 1,2 × 2,3 × 1,2 m
static func dixi() -> Node3D:
	return Einrichtung.hole("dixi", 5, func(k: Kulisse) -> void:
		var blau := Color("#2f7fb0")
		var hell := Color("#d8e4ea")
		k.quader(Vector3(0, 0, 0), Vector3(1.24, 0.14, 1.24), Color("#4a4e58"), 0.02)
		k.quader(Vector3(0, 0.14, 0), Vector3(1.12, 1.98, 1.12), blau)
		for x: float in [-0.56, 0.56]:
			for z: float in [-0.56, 0.56]:
				k.quader(Vector3(x, 0.1, z), Vector3(0.1, 2.06, 0.1), blau.darkened(0.25), 0.02)
		# Gerippte Seiten mit Lüftung
		for s: float in [-1.0, 1.0]:
			for i in 7:
				k.quader(Vector3(-0.42 + i * 0.14, 0.24, s * 0.565), Vector3(0.05, 1.4, 0.03), k.schwanke(blau.lightened(0.06), 0.06))
			for i in 4:
				k.quader(Vector3(0, 1.74 + i * 0.09, s * 0.57), Vector3(0.7, 0.045, 0.02), Color("#183c54"))
		for i in 7:
			k.quader(Vector3(-0.565, 0.24, -0.42 + i * 0.14), Vector3(0.03, 1.75, 0.05), blau.lightened(0.06))
		# Dach
		k.quader(Vector3(0, 2.12, 0), Vector3(1.28, 0.08, 1.28), hell.darkened(0.12), 0.02)
		k.drehteil(Vector3(0, 2.2, 0), [[0.0, 0.8], [0.1, 0.52], [0.13, 0.2]], hell, 4, Basis(Vector3.UP, PI / 4.0))
		k.rohr(Vector3(-0.4, 2.1, 0.38), Vector3(-0.4, 2.42, 0.38), 0.05, Color("#5a6068"), 7)
		# Tür mit Griff, Anzeige, Aufkleber und Trittspuren
		k.quader(Vector3(0.58, 0.18, 0), Vector3(0.05, 1.86, 0.92), hell, 0.015)
		k.quader(Vector3(0.612, 0.3, 0), Vector3(0.012, 0.72, 0.74), hell.darkened(0.10))
		for y: float in [0.45, 1.7]:
			k.quader(Vector3(0.61, y, -0.43), Vector3(0.05, 0.16, 0.06), Color("#5a6068"))
		k.quader(Vector3(0.62, 1.02, 0.34), Vector3(0.05, 0.2, 0.07), Color("#3a4048"))
		k.quader(Vector3(0.65, 1.09, 0.31), Vector3(0.02, 0.05, 0.14), Color("#8a9098"))
		k.stoff = "hell"
		k.quader(Vector3(0.615, 1.29, 0.34), Vector3(0.012, 0.06, 0.12), Color("#4fe07a"))
		k.stoff = "matt"
		k.stelle(Vector3(0.62, 0, 0), 90)
		k.klecks(Vector2(0.12, 0.42), Vector2(0.3, 0.2), 0.004, Color("#7a6a4a"), 9)
		k.klecks(Vector2(-0.15, 0.3), Vector2(0.24, 0.16), 0.005, Color("#6a5a3c"), 8)
		k.feld(Vector2(-0.1, 1.32), Vector2(0.22, 0.13), 0.004, Color("#ff5fb0"), 9)
		k.feld(Vector2(-0.22, 1.02), Vector2(0.14, 0.14), 0.004, Color("#ffc24a"), -14)
		k.klecks(Vector2(0.05, 0.98), Vector2(0.12, 0.12), 0.004, Color("#3ad0a0"), 7)
		for i in 4:
			k.schliere(Vector2(-0.35 + i * 0.2, 0.62), 0.03, 0.4, 0.003, Color("#a8b0a8"))
		k.stelle(Vector3.ZERO)
		k.lache(Vector3(0.75, 0.012, 0.2), 0.32, Color("#3a5a78"))
		# Unterseite: Fistus sieht sie, sobald er es umgetreten hat
		for x: float in [-0.42, 0.42]:
			k.quader(Vector3(x, -0.05, 0), Vector3(0.16, 0.06, 1.2), Color("#6a5030"), 0.01)
		k.quader(Vector3(0, -0.035, 0), Vector3(0.6, 0.04, 0.72), Color("#2a5a7a"), 0.02)
		for s: float in [-1.0, 1.0]:
			k.quader(Vector3(0, -0.03, s * 0.5), Vector3(1.0, 0.035, 0.07), Color("#30333c"))
			k.quader(Vector3(s * 0.14, -0.048, 0), Vector3(0.03, 0.02, 0.6), Color("#1d425c"))
		k.drehteil(Vector3(0.0, -0.09, 0.2), [[0.0, 0.07], [0.06, 0.09]], Color("#c8a040"), 7)
		k.quader(Vector3(0.0, -0.043, -0.22), Vector3(0.26, 0.012, 0.16), Color("#d8d0b8")))


## Was herausläuft, wenn es liegt, dazu die abgerollte Rolle. Mitte ist, wo es stand
static func dixi_lache() -> Node3D:
	return Einrichtung.hole("dixi_lache", 9, func(k: Kulisse) -> void:
		k.lache(Vector3(0.0, 0.0125, 0.0), 0.78, Color("#2f6fa0"), 13)
		k.lache(Vector3(0.55, 0.0135, 0.5), 0.34, Color("#3a86b8"), 10)
		k.lache(Vector3(0.95, 0.0125, -0.15), 0.16, Color("#2f6fa0"), 7)
		var p := Vector2(0.2, 0.3)
		var w := 0.3
		for i in 11:
			var q := p + Vector2.from_angle(w) * 0.17
			var m := (p + q) / 2.0
			k.matte(Vector3(m.x, 0.016, m.y), Vector2(0.18, 0.1), Color("#e8e2d8").darkened(0.05 * (i % 2)), -rad_to_deg(w))
			p = q
			w += 0.35 * sin(i * 1.1)
		k.rohr(Vector3(p.x, 0.06, p.y - 0.05), Vector3(p.x, 0.06, p.y + 0.05), 0.055, Color("#e8e2d8"), 8), false)


## Kiste vorn bei -z, Sattel bei +z. 0,7 × 1,1 × 2 m
static func lastenrad() -> Node3D:
	return Einrichtung.hole("lastenrad", 6, func(k: Kulisse) -> void:
		var holz := Color("#b8864e")
		var rahmen := Color("#4f8a4a")
		# Kiste aus Brettern
		k.quader(Vector3(0, 0.3, -0.5), Vector3(0.62, 0.04, 0.84), holz.darkened(0.35))
		for i in 4:
			for s: float in [-1.0, 1.0]:
				k.quader(Vector3(s * 0.33, 0.32 + i * 0.145, -0.5), Vector3(0.03, 0.13, 0.9), k.schwanke(holz, 0.14))
				k.quader(Vector3(0, 0.32 + i * 0.145, -0.5 + s * 0.44), Vector3(0.66, 0.13, 0.03), k.schwanke(holz, 0.14))
		for x: float in [-0.35, 0.35]:
			for z: float in [-0.95, -0.05]:
				k.quader(Vector3(x, 0.28, z), Vector3(0.05, 0.63, 0.05), holz.darkened(0.3))
		# Gemüse und Hafermilch
		k.quader(Vector3(0, 0.72, -0.5), Vector3(0.6, 0.03, 0.82), Color("#4a3420"))
		for i in 9:
			k.kugel(Vector3(k.zufall.randf_range(-0.22, 0.22), 0.78, k.zufall.randf_range(-0.82, -0.2)), k.zufall.randf_range(0.05, 0.085), [Color("#c8402e"), Color("#d8a03a"), Color("#6a8a3a")][i % 3], 6)
		for i in 5:
			k.drehteil(Vector3(-0.2 + i * 0.05, 0.75, -0.3), [[0.0, 0.03], [0.16, 0.05], [0.3, 0.02]], k.schwanke(Color("#5a8a3a"), 0.2), 5)
		k.quader(Vector3(0.18, 0.75, -0.26), Vector3(0.09, 0.22, 0.09), Color("#e8e0d0"))
		# Räder mit Speichen
		for r: Array in [[Vector3(-0.42, 0.26, -0.5), 0.26], [Vector3(0.42, 0.26, -0.5), 0.26], [Vector3(0, 0.33, 0.72), 0.33]]:
			var o: Vector3 = r[0]
			var g: float = r[1]
			for i in 14:
				var a := TAU * i / 14.0
				var b := TAU * (i + 1) / 14.0
				k.rohr(o + Vector3(0, cos(a), sin(a)) * g * 0.93, o + Vector3(0, cos(b), sin(b)) * g * 0.93, 0.026, Color("#1c1a20"), 5)
				if i % 2 == 0:
					k.rohr(o, o + Vector3(0, cos(a), sin(a)) * g * 0.9, 0.005, Color("#a8a8b0"), 3)
			k.rohr(o - Vector3(0.04, 0, 0), o + Vector3(0.04, 0, 0), 0.035, Color("#8a8a92"), 6)
		# Rahmen, Sattel, Lenker
		k.rohr(Vector3(0, 0.36, -0.1), Vector3(0, 0.33, 0.72), 0.035, rahmen, 6)
		k.rohr(Vector3(0, 0.36, 0.38), Vector3(0, 0.88, 0.52), 0.028, rahmen, 6)
		k.rohr(Vector3(0, 0.78, 0.5), Vector3(0, 0.33, 0.72), 0.02, rahmen, 5)
		k.rohr(Vector3(0, 0.4, -0.02), Vector3(0, 0.98, 0.1), 0.026, rahmen, 6)
		k.quader(Vector3(0, 0.88, 0.55), Vector3(0.18, 0.06, 0.28), Color("#5a3420"), 0.02)
		k.rohr(Vector3(-0.3, 1.0, 0.18), Vector3(0.3, 1.0, 0.18), 0.017, Color("#8a8a92"), 6)
		k.rohr(Vector3(0, 0.98, 0.1), Vector3(0, 1.0, 0.18), 0.02, Color("#8a8a92"), 5)
		for x: float in [-0.3, 0.3]:
			k.rohr(Vector3(x, 1.0, 0.18), Vector3(x * 0.86, 1.0, 0.26), 0.025, Color("#8a5a34"), 6)
		k.rohr(Vector3(-0.13, 0.3, 0.36), Vector3(0.13, 0.42, 0.36), 0.012, Color("#6a6a72"), 4)
		k.stoff = "hell"
		k.quader(Vector3(0, 0.55, -0.965), Vector3(0.1, 0.07, 0.03), Color("#fff0c0"))
		k.quader(Vector3(0, 0.66, 1.03), Vector3(0.07, 0.05, 0.03), Color("#ff3a2a"))
		k.stoff = "matt"
		k.quader(Vector3(0, 0.67, 0.9), Vector3(0.16, 0.02, 0.36), Color("#3a3840")))


## Wartehäuschen, die Rückwand liegt bei z = 0, davor (-z) die Bank
static func haltestelle() -> Node3D:
	return Einrichtung.hole("haltestelle", 8, func(k: Kulisse) -> void:
		var stahl := Color("#5d7480")
		for x: float in [-2.0, -0.68, 0.68, 2.0]:
			k.quader(Vector3(x, 0, 0), Vector3(0.09, 2.42, 0.17), stahl, 0.015)
		for y: float in [0.08, 0.62, 2.3]:
			k.quader(Vector3(0, y, 0), Vector3(4.0, 0.08, 0.16), stahl.darkened(0.1))
		for i in 3:
			var m := -1.34 + i * 1.34
			k.quader(Vector3(m, 0.16, 0), Vector3(1.22, 0.46, 0.08), Color("#8a4a5a"))
			k.quader(Vector3(m, 0.7, 0), Vector3(1.22, 1.6, 0.04), Color("#7a98a4"))
			for s: float in [-1.0, 1.0]:
				k.stelle(Vector3(m, 0, s * 0.022), 0 if s > 0.0 else 180)
				# Schräger Glanz, Kratzer, ein Einschlag
				k.vieleck(PackedVector2Array([Vector2(-0.5, 0.75), Vector2(-0.28, 0.75), Vector2(0.3, 2.25), Vector2(0.08, 2.25)]), 0.002, Color("#94b0ba"))
				k.vieleck(PackedVector2Array([Vector2(-0.16, 0.75), Vector2(-0.08, 0.75), Vector2(0.5, 2.25), Vector2(0.42, 2.25)]), 0.002, Color("#94b0ba"))
				if i == 2:
					for j in 9:
						var w := TAU * j / 9.0 + 0.2
						var v := Vector2(cos(w), sin(w))
						k.vieleck(PackedVector2Array([Vector2(0.1, 1.5) + v.orthogonal() * 0.012, Vector2(0.1, 1.5) - v.orthogonal() * 0.012, Vector2(0.1, 1.5) + v * k.zufall.randf_range(0.2, 0.5)]), 0.004, Color("#dce8ec"))
				k.stelle(Vector3.ZERO)
		k.stelle(Vector3(-1.3, 0, -0.03), 180)
		k.quader(Vector3(0, 1.0, 0.02), Vector3(0.62, 0.86, 0.04), Color("#3a4850"))
		k.feld(Vector2(0, 1.43), Vector2(0.54, 0.78), 0.043, Color("#e8e2d0"))
		for i in 9:
			k.feld(Vector2(-0.04, 1.72 - i * 0.07), Vector2(k.zufall.randf_range(0.26, 0.42), 0.022), 0.046, Color("#5a5868"))
		k.klecks(Vector2(0.1, 1.3), Vector2(0.3, 0.2), 0.049, Color("#c8303a"), 8)
		k.stelle(Vector3.ZERO)
		# Dach mit Regenrinne und Leuchte
		k.quader(Vector3(0, 2.42, -0.6), Vector3(4.3, 0.08, 1.6), Color("#3f5562"), 0.02)
		k.quader(Vector3(0, 2.5, -0.6), Vector3(4.1, 0.05, 1.4), Color("#4d6674"))
		k.quader(Vector3(0, 2.34, -1.36), Vector3(4.3, 0.1, 0.08), Color("#8a4a5a"))
		for x: float in [-1.9, 1.9]:
			k.rohr(Vector3(x, 1.7, -0.05), Vector3(x, 2.4, -0.95), 0.03, stahl, 5)
		k.stoff = "hell"
		k.quader(Vector3(0, 2.38, -0.55), Vector3(1.5, 0.04, 0.12), Color("#ffe8b8"))
		k.stoff = "matt"
		# Bank aus Latten
		for i in 4:
			k.quader(Vector3(0, 0.41, -0.52 - i * 0.125), Vector3(2.6, 0.045, 0.1), k.schwanke(Color("#a8763e"), 0.14))
		for x: float in [-1.1, 0.0, 1.1]:
			k.quader(Vector3(x, 0, -0.7), Vector3(0.07, 0.41, 0.42), Color("#3a4850"))
		k.becher(Vector3(0.9, 0.455, -0.7))
		k.flasche(Vector3(-0.95, 0.455, -0.62), 0.25, 0.035, Color("#3f5a2a"))
		k.muell(Rect2(-1.9, -1.4, 3.8, 1.2), 14, 0.006)
		# Haltestellenschild
		k.rohr(Vector3(2.6, 0, -0.9), Vector3(2.6, 2.7, -0.9), 0.035, Color("#8a8f98"), 6)
		k.lage = Transform3D(Basis(Vector3.RIGHT, PI / 2.0), Vector3(2.6, 2.75, -0.92))
		k.drehteil(Vector3.ZERO, [[0.0, 0.3], [0.04, 0.3]], Color("#2f7a4a"), 14)
		for z: float in [-0.004, 0.044]:
			k.matte(Vector3(0, z, 0), Vector2(0.3, 0.07), Color("#ffd23a"))
			for x: float in [-0.12, 0.12]:
				k.matte(Vector3(x, z, 0), Vector2(0.07, 0.34), Color("#ffd23a")))


## Müllcontainer, vorn ist +z. 2,4 × 1,33 × 1,5 m
static func container() -> Node3D:
	return Einrichtung.hole("container", 9, func(k: Kulisse) -> void:
		var c := Color("#3f7550")
		k.quader(Vector3(0, 0.12, 0), Vector3(2.32, 1.08, 1.4), c, 0.03)
		for i in 7:
			if absf(-0.99 + i * 0.33) > 0.7:
				k.quader(Vector3(-0.99 + i * 0.33, 0.16, 0.71), Vector3(0.08, 0.98, 0.06), c.lightened(0.08), 0.01)
		for s: float in [-1.0, 1.0]:
			for i in 4:
				k.quader(Vector3(s * 1.17, 0.16, -0.48 + i * 0.32), Vector3(0.05, 0.98, 0.08), c.lightened(0.05))
			k.rohr(Vector3(s * 1.2, 0.85, -0.3), Vector3(s * 1.2, 0.85, 0.3), 0.03, Color("#8a8f88"), 6)
			for z: float in [-0.5, 0.5]:
				k.lage = Transform3D(Basis(Vector3.BACK, PI / 2.0), Vector3(s * 0.92 + 0.05, 0.075, z))
				k.drehteil(Vector3.ZERO, [[0.0, 0.075], [0.09, 0.075]], Color("#1c1a20"), 8)
				k.lage = Transform3D.IDENTITY
		k.quader(Vector3(0, 1.16, 0), Vector3(2.44, 0.09, 1.52), c.darkened(0.2), 0.02)
		_container_fein(k, c)
		# Rückwärtiger Deckel offen, vorn quillt es heraus
		k.quader(Vector3(0, 1.25, -0.5), Vector3(2.4, 0.07, 0.5), c.darkened(0.3))
		for i in 16:
			var o := Vector3(k.zufall.randf_range(-1.0, 1.0), 1.17, k.zufall.randf_range(-0.12, 0.5))
			if absf(o.x) < 0.25:
				continue
			match i % 4:
				0: k.drehteil(o, [[0.0, 0.16], [0.09, 0.18], [0.17, 0.08]], k.schwanke(Color("#33303c"), 0.2), 7)
				1: k.quader(o, Vector3(0.24, 0.12, 0.2), k.schwanke(Color("#a88450"), 0.15), 0.0, i * 31.0)
				2: k.becher(o + Vector3.UP * 0.12, Color("#c4262c"), true, i)
				3: k.flasche(o + Vector3.UP * 0.05, 0.25, 0.035, Color("#3f5a2a"))
		for f: Array in [[Vector2(-0.95, 0.35), 0.24], [Vector2(0.98, 0.62), 0.2], [Vector2(0.75, 0.2), 0.16]]:
			k.klecks(f[0], Vector2(f[1], f[1] * 0.7) * 1.3, 0.747, Color("#8a4a2a"), 8)
			k.schliere(f[0], 0.05, 0.3, 0.746, Color("#6a3a24"))
		k.lache(Vector3(1.0, 0.012, 0.95), 0.34, Color("#4a4a2a")))


## Kanten, Wülste, Schloss, Scharniere, Beulen und Kratzer am Müllcontainer
static func _container_fein(k: Kulisse, c: Color) -> void:
	var stahl := Color("#8a8f88")
	# Umgeschlagener Rand mit runder Kante, darunter ein Wulst
	for s: float in [-1.0, 1.0]:
		k.rohr(Vector3(-1.2, 1.205, s * 0.76), Vector3(1.2, 1.205, s * 0.76), 0.035, c.lightened(0.1), 8)
		k.rohr(Vector3(s * 1.22, 1.205, -0.74), Vector3(s * 1.22, 1.205, 0.74), 0.035, c.lightened(0.1), 8)
		for e: float in [-1.0, 1.0]:
			k.kugel(Vector3(s * 1.21, 1.205, e * 0.75), 0.05, c.lightened(0.06), 8)
			# Eckpfosten
			k.quader(Vector3(s * 1.15, 0.13, e * 0.69), Vector3(0.09, 1.02, 0.09), c.lightened(0.05), 0.025)
			# Radgabel mit Bolzen
			k.quader(Vector3(s * 0.94, 0.09, e * 0.5), Vector3(0.17, 0.05, 0.16), stahl.darkened(0.3), 0.01)
			for b: float in [-0.07, 0.07]:
				k.quader(Vector3(s * 0.94 + b, 0.03, e * 0.5), Vector3(0.015, 0.1, 0.08), stahl.darkened(0.2))
		# Taschen für die Gabel des Müllwagens
		k.quader(Vector3(s * 1.2, 0.93, 0), Vector3(0.05, 0.16, 0.34), c.darkened(0.25), 0.015)
		for b: float in [-0.3, 0.3]:
			k.quader(Vector3(s * 1.19, 0.79, b), Vector3(0.06, 0.12, 0.05), stahl.darkened(0.15), 0.01)
	k.rohr(Vector3(-1.12, 0.17, 0.72), Vector3(1.12, 0.17, 0.72), 0.03, c.darkened(0.12), 7)
	# Deckel hinten: Sicken, Scharniere, Griffmulden
	for i in 6:
		k.quader(Vector3(-0.98 + i * 0.392, 1.32, -0.5), Vector3(0.16, 0.022, 0.4), c.darkened(0.22), 0.01)
	for x: float in [-0.95, 0.0, 0.95]:
		k.rohr(Vector3(x - 0.09, 1.27, -0.77), Vector3(x + 0.09, 1.27, -0.77), 0.028, stahl, 7)
	# Verriegelung vorn, das Schloss hängt offen
	k.quader(Vector3(0.52, 1.02, 0.725), Vector3(0.14, 0.12, 0.03), stahl.darkened(0.1), 0.008)
	k.rohr(Vector3(0.49, 1.05, 0.75), Vector3(0.49, 0.99, 0.75), 0.008, stahl.lightened(0.2), 5)
	k.rohr(Vector3(0.55, 1.05, 0.75), Vector3(0.55, 1.01, 0.75), 0.008, stahl.lightened(0.2), 5)
	k.quader(Vector3(0.52, 0.92, 0.75), Vector3(0.08, 0.075, 0.03), Color("#c8a040"), 0.008)
	Feinbau.schrauben(k, [Vector2(0.465, 1.12), Vector2(0.575, 1.12), Vector2(0.465, 1.04), Vector2(0.575, 1.04)], 0.742, 0.008)
	# Blanke Kratzer, Beulen und Rost an den unteren Kanten
	for i in 9:
		Feinbau.an(k, Transform3D(Basis.IDENTITY, Vector3(0, 0, 0.703)), func() -> void:
			Feinbau.riss(k, Vector2(k.zufall.randf_range(-1.05, 1.0), k.zufall.randf_range(0.3, 1.05)), k.zufall.randf_range(-0.5, 0.5), k.zufall.randf_range(0.08, 0.3), 0.009, 0.002, c.lightened(0.3), 0))
	for i in 7:
		var x := -1.05 + i * 0.35 + k.zufall.randf_range(-0.06, 0.06)
		k.klecks(Vector2(x, 0.2), Vector2(k.zufall.randf_range(0.05, 0.12), 0.05), 0.746, Color("#7a4228"), 7)
	Feinbau.an(k, Transform3D(Basis.IDENTITY, Vector3(0, 0, 0.704)), func() -> void:
		Feinbau.aufkleber(k, Vector2(-0.83, 0.93), 0.13)
		Feinbau.aufkleber(k, Vector2(0.86, 0.86), 0.1)
		Feinbau.kritzel(k, Vector2(0.72, 0.62), 0.3, Color("#e8e2d8")))


## Vorn ist +x
static func campingstuhl(saat: int) -> Node3D:
	return Einrichtung.hole("campingstuhl_%d" % saat, saat, func(k: Kulisse) -> void:
		var stoff: Color = [Color("#2f8a80"), Color("#c8683a"), Color("#8a4a8a")][saat % 3]
		var rohr := Color("#a8adb4")
		for z: float in [-0.27, 0.27]:
			k.rohr(Vector3(-0.26, 0.0, z), Vector3(0.26, 0.42, z), 0.015, rohr, 5)
			k.rohr(Vector3(0.26, 0.0, z), Vector3(-0.24, 0.42, z), 0.015, rohr, 5)
			k.rohr(Vector3(-0.24, 0.42, z), Vector3(-0.36, 0.92, z), 0.016, rohr, 5)
			k.rohr(Vector3(0.24, 0.42, z), Vector3(0.24, 0.62, z), 0.014, rohr, 5)
			k.quader(Vector3(-0.02, 0.61, z), Vector3(0.56, 0.03, 0.06), Color("#3a3038"), 0.01)
		for i in 5:
			var t := i / 5.0
			k.quader(Vector3(-0.2 + i * 0.1, 0.39 - sin(t * PI) * 0.03, 0), Vector3(0.096, 0.025, 0.54), stoff.lightened(0.18) if i % 2 else stoff)
			var o := Vector3(-0.25 - t * 0.105, 0.44 + t * 0.46, 0)
			k.quader(o, Vector3(0.025, 0.094, 0.54), stoff if i % 2 else stoff.lightened(0.18))
		k.dose(Vector3(0.18, 0.64, 0.27), Color("#c8a02e")))


static func tonne() -> Node3D:
	return Einrichtung.hole("tonne", 4, func(k: Kulisse) -> void:
		var c := Color("#4a5058")
		k.drehteil(Vector3.ZERO, [[0.0, 0.25], [0.04, 0.27], [0.86, 0.31], [0.9, 0.33]], c, 10)
		for y: float in [0.22, 0.5, 0.74]:
			k.drehteil(Vector3(0, y, 0), [[0.0, 0.295], [0.035, 0.3]], c.lightened(0.14), 10)
		k.drehteil(Vector3(0.03, 0.9, 0), [[0.0, 0.33], [0.05, 0.31], [0.1, 0.12]], c.darkened(0.12), 10)
		k.rohr(Vector3(-0.06, 1.0, 0), Vector3(0.12, 1.0, 0), 0.02, Color("#8a9098"), 5)
		k.stelle(Vector3(0, 0, 0.3))
		k.klecks(Vector2(0.02, 0.5), Vector2(0.2, 0.2), 0.012, Color("#d8b03a"), 7)
		k.stelle(Vector3.ZERO))


## Laubbaum mit Borke, Wurzeln, Ästen und einer Krone aus einzelnen Blättern, etwa 5 m hoch
static func baum(art: int) -> Node3D:
	return Einrichtung.hole("baum_%d" % art, 30 + art, func(k: Kulisse) -> void:
		var rinde := Color("#5e4030")
		var laub: Color = [Color("#4e7a34"), Color("#6a8a30"), Color("#3f6e44")][art % 3]
		var hoch := 1.9 + (art % 3) * 0.25
		var vor := Vector3.ZERO
		var dick := 0.24
		k.belag = Kulisse.HOLZ
		for i in 5:
			var p := Vector3(sin(i * 0.8 + art) * 0.08, hoch * (i + 1) / 5.0, cos(i * 1.1 + art) * 0.07)
			k.rohr(vor, p, dick, k.schwanke(rinde.darkened(0.25), 0.1), 9)
			# Borke: versetzte Schuppen mit dunklen Fugen
			var schuppen := maxi(6, roundi(dick * 46.0))
			for r in 3:
				for j in schuppen:
					var w := TAU * (j + (r % 2) * 0.5) / schuppen + k.zufall.randf_range(-0.12, 0.12)
					var o := vor.lerp(p, (r + 0.5) / 3.0)
					Feinbau.an(k, Transform3D(Basis(Vector3.UP, PI / 2.0 - w), o + Vector3(cos(w), 0, sin(w)) * dick * 0.93), func() -> void:
						var g := Vector2(TAU * dick / schuppen * k.zufall.randf_range(0.36, 0.46), hoch / 30.0 * k.zufall.randf_range(0.8, 1.15))
						var z := k.zufall.randf_range(0.02, 0.045)
						var t := k.schwanke(rinde, 0.2)
						var e := [Vector2(-g.x, -g.y * 0.7), Vector2(-g.x * 0.8, g.y * 0.8), Vector2(0, g.y), Vector2(g.x, g.y * 0.6), Vector2(g.x * 0.7, -g.y), Vector2(-g.x * 0.2, -g.y * 1.05)]
						for q in 6:
							var c: Vector2 = e[q]
							var d: Vector2 = e[(q + 1) % 6]
							Feinbau.blatt(k, Vector3(0, 0, z), Vector3(c.x, c.y, z * 0.75), Vector3(d.x, d.y, z * 0.75), Vector3.BACK, t)
							Feinbau.blatt(k, Vector3(c.x, c.y, z * 0.75), Vector3(d.x, d.y, z * 0.75), Vector3(c.x, c.y, -0.02) * Vector3(1.1, 1.1, 1), Vector3(c.x + d.x, c.y + d.y, 0), t.darkened(0.3)))
			vor = p
			dick *= 0.86
		for i in 7:
			var w := TAU * i / 7.0 + art
			var r := k.zufall.randf_range(0.42, 0.62)
			var a := Vector3(cos(w) * 0.12, 0.3, sin(w) * 0.12)
			var m := Vector3(cos(w + 0.1) * r * 0.62, 0.09, sin(w + 0.1) * r * 0.62)
			k.rohr(a, m, 0.075, k.schwanke(rinde, 0.14), 6)
			k.rohr(m, Vector3(cos(w + 0.25) * r, -0.03, sin(w + 0.25) * r), 0.05, k.schwanke(rinde, 0.14), 5)
			k.rohr(m, Vector3(cos(w - 0.3) * r * 0.95, -0.03, sin(w - 0.3) * r * 0.95), 0.034, k.schwanke(rinde, 0.14), 5)
		# Astloch und eingeritztes Herz
		Feinbau.an(k, Transform3D(Basis(Vector3.UP, art * 2.0), Vector3(0, hoch * 0.62, 0)), func() -> void:
			k.klecks(Vector2(0, 0), Vector2(0.08, 0.1), 0.235, rinde.lightened(0.12), 9)
			k.klecks(Vector2(0, 0), Vector2(0.05, 0.07), 0.238, Color("#1e1410"), 9))
		# Äste mit Zweigen
		var buesche := [[Vector3(0, hoch + 1.7, 0), 0.95]]
		for i in 7:
			var w := TAU * i / 7.0 + art * 0.7
			var r := k.zufall.randf_range(0.85, 1.2)
			var e := Vector3(cos(w) * r, hoch + k.zufall.randf_range(0.45, 1.3), sin(w) * r)
			var m := vor.lerp(e, 0.5) + Vector3.DOWN * 0.08
			k.rohr(vor, m, 0.07, k.schwanke(rinde, 0.14), 6)
			k.rohr(m, e, 0.045, k.schwanke(rinde, 0.14), 5)
			for z in 3:
				var q := m.lerp(e, z / 3.0)
				k.rohr(q, q + Vector3(k.zufall.randfn(), k.zufall.randf(), k.zufall.randfn()).normalized() * 0.45, 0.016, k.schwanke(rinde, 0.14), 4)
			buesche.append([e, k.zufall.randf_range(0.62, 0.86)])
		k.belag = Kulisse.STANDARD
		for b: Array in buesche:
			var m: Vector3 = b[0]
			var g: float = b[1]
			var ton := k.schwanke(laub, 0.16)
			# Dunkler Kern, damit man nicht durchschaut, darüber Blätter in Lagen
			k.drehteil(m + Vector3.DOWN * g * 0.62, [[0.0, g * 0.36], [g * 0.3, g * 0.74], [g * 0.65, g * 0.82], [g * 1.0, g * 0.58], [g * 1.24, g * 0.18]], ton.darkened(0.5), 9)
			var zahl := roundi(330.0 * g * g) + 90
			for i in zahl:
				# Gleichmäßig über die Kugel verteilt
				var y := 1.0 - 2.0 * (i + 0.5) / zahl
				var w := i * 2.39996
				var r := Vector3(cos(w) * sqrt(1.0 - y * y), y * 0.84, sin(w) * sqrt(1.0 - y * y))
				var o := m + r * g * k.zufall.randf_range(0.76, 1.06)
				var lang := k.zufall.randf_range(0.13, 0.24)
				var quer := r.cross(Vector3(k.zufall.randf_range(-0.4, 0.4), 1, k.zufall.randf_range(-0.4, 0.4))).normalized() * lang * 0.42
				var ab := (r * 0.55 + Vector3.DOWN * k.zufall.randf_range(0.5, 1.0) + quer * k.zufall.randf_range(-2.0, 2.0)).normalized() * lang
				var f := ton.lerp(laub.lightened(0.3), clampf(r.y * 0.6 + 0.2 + k.zufall.randf_range(-0.2, 0.2), 0.0, 1.0))
				if r.y < -0.1:
					f = ton.darkened(0.34)
				var mitte := o + ab * 0.45 + r * 0.03
				Feinbau.blatt(k, o, mitte - quer, o + ab, r, f, true)
				Feinbau.blatt(k, o, mitte + quer, o + ab, r, f.lightened(0.1), true)
		k.belag = -1)


## Einzelheiten für die Wagen aus strasse.glb: Türfugen, Griffe, Spiegel, Wischer, Schilder, Rost, Aufkleber.
## Die Punkte werden auf das Blech geworfen, damit nichts schwebt. Vorn ist +z, beim Bus -x.
static func autoteile(name_: String) -> Node3D:
	return Einrichtung.hole("teile_" + name_, name_.length() * 7, func(k: Kulisse) -> void:
		var netz: Mesh = Sache.hole_netz(name_).mesh
		var dreiecke := netz.generate_triangle_mesh()
		var box := netz.get_aabb()
		var bus := name_ == "bus"
		# Vom Blech aus gesehen: seite ist die Richtung, aus der man schaut, l läuft längs, y hoch
		var wurf := func(seite: Vector3, l: float, y: float) -> Dictionary:
			var quer := Vector3(-seite.z, 0, seite.x)
			var von := box.get_center() * Vector3(1, 0, 1) + seite * 8.0 + quer * l + Vector3.UP * y
			return dreiecke.intersect_ray(von, -seite)
		var linie := func(seite: Vector3, punkte: Array, dick: float, ton: Color) -> void:
			for i in punkte.size() - 1:
				var vor := {}
				for t in 9:
					var p: Vector2 = punkte[i].lerp(punkte[i + 1], t / 8.0)
					var h: Dictionary = wurf.call(seite, p.x, p.y)
					if not h.is_empty() and not vor.is_empty() and h.position.distance_to(vor.position) < 0.35:
						k.rohr(vor.position, h.position, dick, ton, 4)
					vor = h
		var platte := func(seite: Vector3, l: float, y: float, g: Vector2, ton: Color, vor := 0.012) -> void:
			var h: Dictionary = wurf.call(seite, l, y)
			if h.is_empty():
				return
			var x := Vector3.UP.cross(h.normal).normalized()
			var hoch: Vector3 = h.normal.cross(x)
			var o: Vector3 = h.position + h.normal * vor
			k.viereck(o - x * g.x / 2.0 + hoch * g.y / 2.0, o + x * g.x / 2.0 + hoch * g.y / 2.0, o + x * g.x / 2.0 - hoch * g.y / 2.0, o - x * g.x / 2.0 - hoch * g.y / 2.0, ton)
		var fuge := Color("#1c1a22")
		var chrom := Color("#b8bcc8")
		var vorn := Vector3.LEFT if bus else Vector3.BACK
		var lang := box.size.x if bus else box.size.z
		var hoehe := box.size.y
		for s: float in [-1.0, 1.0]:
			var seite := vorn.cross(Vector3.UP) * s
			# Nach vorn ist auf der einen Seite rechts, auf der anderen links
			var r := signf(Vector3(-seite.z, 0, seite.x).dot(vorn))
			var tueren: Array = [[0.40, 0.30]] if bus else ([[0.24, -0.02], [-0.02, -0.26]] if name_ != "lieferwagen" and name_ != "muellwagen" else ([[0.30, 0.08]] if name_ == "lieferwagen" else []))
			for t: Array in tueren:
				var a: float = t[0] * lang * r
				var e: float = t[1] * lang * r
				linie.call(seite, [Vector2(a, hoehe * 0.2), Vector2(a, hoehe * (0.88 if bus else 0.56)), Vector2(e, hoehe * (0.88 if bus else 0.56)), Vector2(e, hoehe * 0.2), Vector2(a, hoehe * 0.2)], 0.009, fuge)
				var g: Dictionary = wurf.call(seite, lerpf(a, e, 0.82), hoehe * 0.5)
				if not g.is_empty():
					k.quader(g.position + g.normal * 0.02 - Vector3.UP * 0.02, Vector3(0.17, 0.035, 0.04) if bus else Vector3(0.04, 0.035, 0.17), chrom, 0.008)
			# Dreck und Rost am Schweller, eine Beule, Aufkleber
			for i in (26 if bus else 12):
				var l := k.zufall.randf_range(-0.45, 0.45) * lang
				platte.call(seite, l, hoehe * k.zufall.randf_range(0.14, 0.24), Vector2(k.zufall.randf_range(0.08, 0.26), k.zufall.randf_range(0.04, 0.1)), k.schwanke(Color("#5a3a26") if i % 3 else Color("#3a342e"), 0.25), 0.006)
			platte.call(seite, -0.34 * lang * r, hoehe * 0.42, Vector2(0.2, 0.13), [Color("#f0b83a"), Color("#e05a8a"), Color("#4fb8c8")][name_.length() % 3], 0.008)
			platte.call(seite, -0.34 * lang * r, hoehe * 0.42, Vector2(0.12, 0.03), fuge, 0.012)
			# Außenspiegel
			var m: Dictionary = wurf.call(seite, (0.46 if bus else 0.2) * lang * r, hoehe * (0.68 if bus else 0.6))
			if not m.is_empty():
				var o: Vector3 = m.position + m.normal * 0.14
				k.rohr(m.position, o, 0.018, fuge, 5)
				k.quader(o - Vector3.UP * 0.07, Vector3(0.1, 0.3, 0.16) if bus else Vector3(0.15, 0.13, 0.08), fuge, 0.02)
		var breit := box.size.z if bus else box.size.x
		for richtung: Vector3 in [vorn, -vorn]:
			# Kennzeichen, Leuchten und Kratzer
			var y := hoehe * (0.16 if bus else 0.24)
			platte.call(richtung, 0.0, y, Vector2(0.56, 0.15), fuge, 0.05)
			platte.call(richtung, 0.0, y, Vector2(0.52, 0.115), Color("#e8e6da"), 0.056)
			for i in 6:
				if i != 2:
					platte.call(richtung, -0.17 + i * 0.075, y, Vector2(0.045, 0.07), fuge, 0.061)
			k.stoff = "hell"
			for s: float in [-1.0, 1.0]:
				if richtung == vorn:
					platte.call(richtung, s * breit * 0.36, hoehe * (0.27 if bus else 0.37), Vector2(0.17, 0.12), Color("#ffe8b0"), 0.02)
				else:
					platte.call(richtung, s * breit * 0.38, hoehe * (0.27 if bus else 0.4), Vector2(0.17, 0.09), Color("#e02a2a"), 0.02)
			k.stoff = "matt"
			for i in 5:
				platte.call(richtung, k.zufall.randf_range(-0.4, 0.4) * breit, hoehe * k.zufall.randf_range(0.2, 0.42), Vector2(k.zufall.randf_range(0.1, 0.3), 0.012), k.schwanke(Color("#6a4a36"), 0.3), 0.006)
		# Wischer auf der Scheibe
		for x: float in [-0.22, 0.16]:
			linie.call(vorn, [Vector2(x * breit, hoehe * (0.5 if bus else 0.62)), Vector2((x + 0.17) * breit, hoehe * (0.66 if bus else 0.8))], 0.012, fuge)
		if bus:
			# Zielanzeige über der Scheibe
			platte.call(vorn, 0.0, hoehe * 0.89, Vector2(1.5, 0.24), fuge, 0.02)
			k.stoff = "hell"
			for i in 16:
				if i % 5 != 4:
					platte.call(vorn, -0.62 + i * 0.083, hoehe * 0.89, Vector2(0.05, 0.1 + 0.03 * (i % 3)), Color("#ffb03a"), 0.028)
			k.stoff = "matt"
		PlatzTeile.wagen(k, name_), false, 26.0)
