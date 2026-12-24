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
		k.lache(Vector3(0.75, 0.012, 0.2), 0.32, Color("#3a5a78")))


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


## Laubbaum mit Wurzeln, Ästen und einer Krone aus vielen Büscheln, etwa 5 m hoch
static func baum(art: int) -> Node3D:
	return Einrichtung.hole("baum_%d" % art, 30 + art, func(k: Kulisse) -> void:
		var rinde := Color("#5e4030")
		var laub: Color = [Color("#4e7a34"), Color("#6a8a30"), Color("#3f6e44")][art % 3]
		var hoch := 1.9 + (art % 3) * 0.25
		var vor := Vector3.ZERO
		var dick := 0.24
		for i in 5:
			var p := Vector3(sin(i * 0.8 + art) * 0.08, hoch * (i + 1) / 5.0, cos(i * 1.1 + art) * 0.07)
			k.rohr(vor, p, dick, k.schwanke(rinde, 0.14), 7)
			vor = p
			dick *= 0.86
		for i in 6:
			var w := TAU * i / 6.0 + art
			k.rohr(Vector3(cos(w) * 0.12, 0.28, sin(w) * 0.12), Vector3(cos(w) * 0.48, -0.03, sin(w) * 0.48), 0.07, k.schwanke(rinde, 0.14), 5)
		# Äste und Büschel
		var buesche := [[Vector3(0, hoch + 1.7, 0), 0.95]]
		for i in 7:
			var w := TAU * i / 7.0 + art * 0.7
			var r := k.zufall.randf_range(0.85, 1.2)
			var e := Vector3(cos(w) * r, hoch + k.zufall.randf_range(0.45, 1.3), sin(w) * r)
			k.rohr(vor, vor.lerp(e, 0.9), 0.065, k.schwanke(rinde, 0.14), 5)
			buesche.append([e, k.zufall.randf_range(0.62, 0.86)])
		for b: Array in buesche:
			var m: Vector3 = b[0]
			var g: float = b[1]
			var ton := k.schwanke(laub, 0.16)
			k.drehteil(m + Vector3.DOWN * g * 0.75, [[0.0, g * 0.45], [g * 0.35, g * 0.92], [g * 0.8, g], [g * 1.2, g * 0.72], [g * 1.5, g * 0.22]], ton, 8, Basis(Vector3(k.zufall.randf(), k.zufall.randf(), 0.3).normalized(), k.zufall.randf_range(-0.4, 0.4)))
			# Einzelne Blätter brechen den Umriss auf
			for i in 34:
				var r := Vector3(k.zufall.randfn(), k.zufall.randfn() * 0.8, k.zufall.randfn()).normalized()
				var o := m + r * g * k.zufall.randf_range(0.92, 1.08)
				var q := r.cross(Vector3(k.zufall.randf(), 1, k.zufall.randf())).normalized() * k.zufall.randf_range(0.1, 0.19)
				var s := r * 0.1 + Vector3.DOWN * k.zufall.randf_range(0.04, 0.2)
				var f := ton.lightened(k.zufall.randf() * 0.22) if r.y > 0.0 else ton.darkened(k.zufall.randf() * 0.3)
				k.dreieck(o - q, o + s, o + q, f)
				k.dreieck(o + q, o + s, o - q, f))
