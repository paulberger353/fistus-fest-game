class_name Platzmoebel
## Was die Mitte des Vorplatzes, den Lieferhof und den Park füllt, fein gebaut und ohne Kollision.

const BRETT := Color("#a8713a")
const ROST := Color("#7a4326")
const STAHL := Color("#6b737e")


## Durchgerostetes Ölfass mit Brennholz, die Flammen kommen von der Zone. 0,62 × 0,95 m
static func feuertonne() -> Node3D:
	return Einrichtung.hole("feuertonne", 11, func(k: Kulisse) -> void:
		k.belag = Kulisse.METALL
		k.drehteil(Vector3.ZERO, [[0.0, 0.29], [0.03, 0.31], [0.30, 0.30], [0.32, 0.325], [0.35, 0.30], [0.60, 0.30], [0.62, 0.325], [0.65, 0.30], [0.90, 0.30], [0.95, 0.32]], ROST, 12)
		for i in 26:
			var w := k.zufall.randf() * TAU
			var y := k.zufall.randf_range(0.06, 0.86)
			var q := k.lage
			k.lage = Transform3D(Basis(Vector3.UP, w), Vector3(sin(w), 0, cos(w)) * 0.306)
			k.feld(Vector2(0, y), Vector2(k.zufall.randf_range(0.05, 0.13), k.zufall.randf_range(0.04, 0.16)), 0.0, [Color("#4a2a1c"), Color("#a05a2a"), Color("#3a6a5a")][i % 3], k.zufall.randf_range(-20, 20))
			k.lage = q
		k.stoff = "hell"
		# Glut scheint durch die Löcher
		for i in 9:
			var w := TAU * i / 9.0
			var q := k.lage
			k.lage = Transform3D(Basis(Vector3.UP, w), Vector3(sin(w), 0, cos(w)) * 0.309)
			k.klecks(Vector2(0, 0.2 + 0.05 * (i % 3)), Vector2(0.045, 0.045), 0.0, Color("#ff7a1c"), 6)
			k.lage = q
		k.drehteil(Vector3(0, 0.86, 0), [[0.0, 0.28], [0.03, 0.2]], Color("#ff6a14"), 9)
		k.stoff = "matt"
		k.belag = Kulisse.HOLZ
		for i in 7:
			var w := TAU * i / 7.0 + 0.3
			var a := Vector3(cos(w), 0, sin(w))
			k.rohr(a * 0.16 + Vector3.UP * 0.7, -a * k.zufall.randf_range(0.05, 0.2) + Vector3.UP * k.zufall.randf_range(1.02, 1.2), 0.035, k.schwanke(Color("#3a241a"), 0.3), 5))


## Umgedrehte Getränkekiste mit Karopolster zum Sitzen. 0,7 × 0,45 × 0,5 m
static func kistensitz(saat: int) -> Node3D:
	return Einrichtung.hole("kistensitz_%d" % saat, 20 + saat, func(k: Kulisse) -> void:
		var ton: Color = [Color("#b8332c"), Color("#2f6a9a"), Color("#c9962e")][saat % 3]
		k.quader(Vector3.ZERO, Vector3(0.6, 0.34, 0.42), ton, 0.02)
		for s: float in [-1.0, 1.0]:
			for i in 4:
				k.quader(Vector3(-0.21 + i * 0.14, 0.07, s * 0.212), Vector3(0.08, 0.17, 0.012), ton.darkened(0.45))
			k.quader(Vector3(s * 0.302, 0.18, 0), Vector3(0.012, 0.07, 0.18), ton.darkened(0.6))
		k.belag = Kulisse.STOFF
		k.quader(Vector3(0, 0.34, 0), Vector3(0.62, 0.09, 0.44), Color("#7a6a52"), 0.035, saat * 4.0)
		for i in 3:
			k.quader(Vector3(-0.18 + i * 0.18, 0.431, 0), Vector3(0.04, 0.004, 0.36), Color("#4a5a7a"), 0.0, saat * 4.0))


## Klapptisch aus dem Biergarten, längs in z. 0,6 × 0,77 × 2,2 m
static func biertisch(saat: int) -> Node3D:
	return Einrichtung.hole("biertisch_%d" % saat, 30 + saat, func(k: Kulisse) -> void:
		k.belag = Kulisse.HOLZ
		for i in 4:
			k.quader(Vector3(-0.225 + i * 0.15, 0.735, 0), Vector3(0.144, 0.032, 2.2), k.schwanke(Color("#c27a32"), 0.12), 0.006)
		for z: float in [-0.95, 0.95]:
			k.quader(Vector3(0, 0.7, z), Vector3(0.54, 0.035, 0.07), Color("#8a5626"))
		k.belag = Kulisse.METALL
		var gruen := Color("#3f5a46")
		for z: float in [-0.82, 0.82]:
			for x: float in [-0.22, 0.22]:
				k.rohr(Vector3(x, 0.02, z), Vector3(x, 0.7, z), 0.018, gruen, 6)
			k.rohr(Vector3(-0.27, 0.02, z), Vector3(0.27, 0.02, z), 0.018, gruen, 6)
			k.rohr(Vector3(-0.22, 0.45, z), Vector3(0.22, 0.45, z), 0.012, gruen, 5)
			k.rohr(Vector3(0, 0.44, z), Vector3(0, 0.68, z * 0.45), 0.012, gruen, 5)
		k.belag = -1
		# Eingeritzt: Strichliste und ein Herz
		for i in 7:
			k.quader(Vector3(-0.1 + (i % 5) * 0.035, 0.7675, 0.3 + (i / 5) * 0.12), Vector3(0.008, 0.002, 0.09), Color("#4a2c14"))
		k.gelage(Vector3(0, 0.768, -0.2), Vector2(0.44, 1.5), 9 + saat * 2))


## Litfaßsäule mit sechs Lagen Plakaten, die oberste hängt in Fetzen. Durchmesser 1 m, 2,9 m hoch
static func litfasssaeule() -> Node3D:
	return Einrichtung.hole("litfasssaeule", 41, func(k: Kulisse) -> void:
		var beton := Color("#8c867c")
		k.belag = Kulisse.PUTZ
		k.drehteil(Vector3.ZERO, [[0.0, 0.56], [0.18, 0.56], [0.24, 0.5], [2.42, 0.5]], beton, 14)
		k.belag = Kulisse.METALL
		k.drehteil(Vector3(0, 2.42, 0), [[0.0, 0.5], [0.03, 0.62], [0.12, 0.62], [0.2, 0.52], [0.36, 0.3], [0.46, 0.08], [0.6, 0.03]], Color("#3a6a5c"), 14)
		k.belag = -1
		var farben := [Color("#d8a83a"), Color("#b8364a"), Color("#3a7a9a"), Color("#e2d6b8"), Color("#7a4a8a"), Color("#4a7a4a"), Color("#e08a3a")]
		var war := k.lage
		for i in 14:
			var w := TAU * i / 14.0
			for r in 2:
				if (i + r) % 2:
					continue
				k.lage = war * Transform3D(Basis(Vector3.UP, w), Vector3(sin(w), 0, cos(w)) * 0.505)
				k.plakat(Vector2(0, 0.82 + r * 0.98), Vector2(0.4, 0.78), farben[(i + r * 3) % 7], farben[(i * 2 + 4) % 7].darkened(0.2), (i + r) % 6, k.zufall.randf_range(-3, 3))
			if i % 3 == 0:
				# Abgerissene Ecke steht ab
				k.lage = war * Transform3D(Basis(Vector3.UP, w + 0.1), Vector3(sin(w + 0.1), 0, cos(w + 0.1)) * 0.52)
				k.dreieck(Vector3(-0.12, 1.3, 0), Vector3(0.1, 1.42, 0.0), Vector3(0.05, 1.12, 0.12), Color("#e8e0cc"))
				k.dreieck(Vector3(-0.12, 1.3, 0), Vector3(0.05, 1.12, 0.12), Vector3(0.1, 1.42, 0.0), Color("#c8bfa8"))
		k.lage = war)


## Einkaufswagen, liegt auf der Seite, wenn liegt. 0,55 × 1,0 × 0,9 m
static func einkaufswagen(liegt := false) -> Node3D:
	return Einrichtung.hole("einkaufswagen_%s" % liegt, 51, func(k: Kulisse) -> void:
		var draht := Color("#9aa2ac")
		if liegt:
			k.stelle(Vector3(0.45, 0.28, 0), 12.0, 0.0, 88.0)
		k.belag = Kulisse.METALL
		var ecken := [Vector3(-0.2, 0.5, -0.38), Vector3(0.2, 0.5, -0.38), Vector3(0.24, 0.5, 0.36), Vector3(-0.24, 0.5, 0.36)]
		var oben := [Vector3(-0.25, 0.92, -0.46), Vector3(0.25, 0.92, -0.46), Vector3(0.29, 0.98, 0.42), Vector3(-0.29, 0.98, 0.42)]
		for i in 4:
			var j := (i + 1) % 4
			k.rohr(ecken[i], ecken[j], 0.011, draht, 4)
			k.rohr(oben[i], oben[j], 0.014, draht, 5)
			for h: float in [0.33, 0.66]:
				k.rohr(ecken[i].lerp(oben[i], h), ecken[j].lerp(oben[j], h), 0.006, draht, 3)
			for s in 6:
				k.rohr(ecken[i].lerp(ecken[j], s / 6.0), oben[i].lerp(oben[j], s / 6.0), 0.006, draht, 3)
		for i in 5:
			k.rohr(ecken[0].lerp(ecken[1], (i + 0.5) / 5.0), ecken[3].lerp(ecken[2], (i + 0.5) / 5.0), 0.006, draht, 3)
		k.rohr(Vector3(-0.29, 1.0, 0.48), Vector3(0.29, 1.0, 0.48), 0.02, Color("#c8322c"), 6)
		for x: float in [-0.24, 0.24]:
			k.rohr(Vector3(x, 0.12, -0.34), Vector3(x, 0.14, 0.38), 0.014, draht, 5)
			k.rohr(Vector3(x, 0.14, 0.38), Vector3(x, 1.0, 0.48), 0.014, draht, 5)
			for z: float in [-0.32, 0.34]:
				k.belag = Kulisse.GUMMI
				k.rohr(Vector3(x - 0.015, 0.05, z), Vector3(x + 0.015, 0.05, z), 0.05, Color("#26262a"), 8)
				k.belag = Kulisse.METALL)


## Rondell mit Bordstein, auf dem seit 1998 ein Brunnen entstehen soll: toter Baum, Säcke, Roller. Durchmesser 3 m
static func muellinsel() -> Node3D:
	return Einrichtung.hole("muellinsel", 61, func(k: Kulisse) -> void:
		k.belag = Kulisse.PUTZ
		for i in 16:
			var w := TAU * i / 16.0
			var q := k.lage
			k.lage = Transform3D(Basis(Vector3.UP, -w), Vector3(cos(w), 0, sin(w)) * 1.4)
			k.quader(Vector3.ZERO, Vector3(0.18, 0.16, 0.53), k.schwanke(Color("#8d8a88"), 0.12), 0.02)
			k.lage = q
		k.belag = Kulisse.STANDARD
		k.drehteil(Vector3.ZERO, [[0.0, 1.34], [0.1, 1.33], [0.2, 0.9], [0.26, 0.4]], Color("#4a3c2c"), 14)
		for i in 40:
			var w := k.zufall.randf() * TAU
			var r := sqrt(k.zufall.randf()) * 1.25
			var o := Vector3(cos(w) * r, 0.1 + 0.14 * (1.0 - r / 1.3), sin(w) * r)
			var h := Vector3(k.zufall.randf_range(-0.08, 0.08), k.zufall.randf_range(0.1, 0.3), k.zufall.randf_range(-0.08, 0.08))
			for s: float in [1.0, -1.0]:
				k.dreieck(o - Vector3(0.02, 0, 0) * s, o + h, o + Vector3(0.02, 0, 0) * s, k.schwanke(Color("#66793a"), 0.25))
		# Ständer für die Ankündigung
		for x: float in [-0.45, 0.45]:
			k.quader(Vector3(x, 0, 1.204), Vector3(0.05, 1.3, 0.025), Color("#7b8088"), 0.005)
		for y: float in [0.86, 1.1]:
			k.quader(Vector3(0, y, 1.21), Vector3(1.3, 0.05, 0.03), Color("#8d929a"), 0.005)
		# Toter Baum
		k.belag = Kulisse.HOLZ
		var holz := Color("#5a4636")
		k.rohr(Vector3(0, 0.15, 0), Vector3(0.06, 1.1, 0.04), 0.1, holz, 7)
		k.rohr(Vector3(0.06, 1.1, 0.04), Vector3(-0.04, 2.0, 0.0), 0.075, holz, 7)
		k.rohr(Vector3(-0.04, 2.0, 0), Vector3(0.12, 2.7, 0.08), 0.045, holz, 6)
		for a: Array in [[1.3, 0.4, 0.8, 0.65], [1.6, 2.4, 0.9, 0.7], [1.9, 4.2, 0.7, 0.6], [2.2, 5.4, 0.55, 0.45], [2.4, 1.4, 0.45, 0.4]]:
			var von := Vector3(0.0, a[0], 0.02)
			var nach := von + Vector3(cos(a[1]) * a[2], a[3], sin(a[1]) * a[2])
			k.rohr(von, nach, 0.032, holz, 5)
			k.rohr(von.lerp(nach, 0.6), von.lerp(nach, 0.6) + Vector3(cos(a[1] + 0.9) * 0.35, 0.3, sin(a[1] + 0.9) * 0.35), 0.016, holz, 4)
		k.belag = -1
		# Einer hat eine Unterhose in den Baum geworfen
		k.stelle(Vector3(0.52, 1.72, 0.3), 30.0, 0.0, 14.0)
		k.klecks(Vector2.ZERO, Vector2(0.17, 0.1), 0.0, Color("#e8a0b8"), 7)
		k.stelle(Vector3(0.52, 1.72, 0.298), 210.0, 0.0, -14.0)
		k.klecks(Vector2.ZERO, Vector2(0.17, 0.1), 0.0, Color("#e8a0b8"), 7)
		k.stelle(Vector3.ZERO)
		for s: Array in [[-0.75, 0.45, 0.32], [-0.35, 0.85, 0.27], [-0.95, -0.1, 0.25], [0.55, -0.75, 0.3]]:
			k.belag = Kulisse.GUMMI
			k.drehteil(Vector3(s[0], 0.12, s[1]), [[0.0, s[2] * 0.7], [s[2] * 0.4, s[2]], [s[2] * 1.0, s[2] * 0.85], [s[2] * 1.5, s[2] * 0.2], [s[2] * 1.75, s[2] * 0.28]], Color("#22242c"), 8)
		k.belag = -1
		# Zwei umgekippte Leihroller
		for r: Array in [[Vector3(0.75, 0.2, 0.35), 40.0, Color("#3ac06a")], [Vector3(0.2, 0.22, -0.85), -70.0, Color("#e0582c")]]:
			k.stelle(r[0], r[1], 0.0, 78.0)
			k.quader(Vector3(0, 0.08, 0), Vector3(0.15, 0.05, 0.75), r[2], 0.02)
			k.rohr(Vector3(0, 0.1, 0.42), Vector3(0, 1.0, 0.3), 0.025, Color("#3a3e46"), 6)
			k.rohr(Vector3(-0.22, 1.0, 0.3), Vector3(0.22, 1.0, 0.3), 0.018, Color("#26282e"), 6)
			k.belag = Kulisse.GUMMI
			for z: float in [-0.42, 0.46]:
				k.rohr(Vector3(-0.025, 0.1, z), Vector3(0.025, 0.1, z), 0.1, Color("#1e1e22"), 10)
			k.belag = -1
		k.stelle(Vector3.ZERO))


## Drei Bügel, vier Räder, keines davon fährt noch. 2,6 × 1,0 × 1,6 m
static func fahrradleichen() -> Node3D:
	return Einrichtung.hole("fahrradleichen", 71, func(k: Kulisse) -> void:
		k.belag = Kulisse.METALL
		for i in 3:
			var x := -0.9 + i * 0.9
			for z: float in [-0.35, 0.35]:
				k.rohr(Vector3(x, 0, z), Vector3(x, 0.72, z), 0.025, STAHL, 7)
			k.rohr(Vector3(x, 0.72, -0.35), Vector3(x, 0.72, 0.35), 0.025, STAHL, 7)
		var rad := func(m: Vector3, acht: float, ton: Color) -> void:
			var vor := Vector3.INF
			for i in 13:
				var w := TAU * i / 12.0
				var p := m + Vector3(sin(w * 2.0) * acht, sin(w) * 0.32, cos(w) * 0.32)
				if vor != Vector3.INF:
					k.belag = Kulisse.GUMMI
					k.rohr(vor, p, 0.018, Color("#232326"), 5)
					k.belag = Kulisse.METALL
				if i % 2 == 0:
					k.rohr(m, p, 0.003, ton, 3)
				vor = p
		for r: Array in [[-1.15, 6.0, Color("#b8424a"), 3], [-0.6, -8.0, Color("#3a7a8a"), 2], [0.35, 14.0, Color("#c8a23a"), 1], [1.05, -20.0, Color("#6a7a4a"), 3]]:
			k.stelle(Vector3(r[0], 0, 0), 0.0, 0.0, r[1])
			if r[3] & 1:
				rad.call(Vector3(0, 0.33, -0.52), 0.05, STAHL)
			if r[3] & 2:
				rad.call(Vector3(0, 0.33, 0.52), 0.0, STAHL)
			var t: Color = r[2]
			for s: Array in [[Vector3(0, 0.33, 0.52), Vector3(0, 0.36, 0.05)], [Vector3(0, 0.36, 0.05), Vector3(0, 0.82, 0.18)], [Vector3(0, 0.33, 0.52), Vector3(0, 0.75, 0.16)],
					[Vector3(0, 0.36, 0.05), Vector3(0, 0.76, -0.38)], [Vector3(0, 0.72, 0.15), Vector3(0, 0.82, -0.36)], [Vector3(0, 0.95, -0.34), Vector3(0, 0.33, -0.52)]]:
				k.rohr(s[0], s[1], 0.017, t, 6)
			if r[3] != 1:
				k.quader(Vector3(0, 0.83, 0.2), Vector3(0.12, 0.05, 0.24), Color("#2a2220"), 0.02)
			k.rohr(Vector3(-0.24, 0.98, -0.32), Vector3(0.24, 0.98, -0.32), 0.014, STAHL, 5)
		k.stelle(Vector3.ZERO))


## Altglascontainer mit drei Löchern und dem Leergutautomaten daneben. Vorn ist +z, 2,4 × 1,6 × 1,2 m
static func altglas() -> Node3D:
	return Einrichtung.hole("altglas", 81, func(k: Kulisse) -> void:
		var gruen := Color("#3c7a52")
		k.quader(Vector3(-0.3, 0.08, 0), Vector3(1.7, 1.3, 1.1), gruen, 0.12)
		k.quader(Vector3(-0.3, 1.38, 0), Vector3(1.4, 0.16, 0.8), gruen.lightened(0.08), 0.08)
		for x: float in [-0.9, 0.3]:
			k.quader(Vector3(x, 0, 0), Vector3(0.16, 0.1, 0.9), Color("#3a3e44"))
		for i in 3:
			var x := -0.85 + i * 0.55
			k.belag = Kulisse.GUMMI
			k.klecks(Vector2(x, 1.08), Vector2(0.15, 0.15), 0.556, Color("#15181a"), 12)
			k.belag = -1
			k.quader(Vector3(x, 0.62, 0.55), Vector3(0.4, 0.2, 0.012), [Color("#e8e8e0"), Color("#7a4a26"), Color("#4a8a4a")][i])
		for i in 8:
			k.matte(Vector3(-1.0 + i * 0.24, 0.006, 0.75 + 0.06 * (i % 3)), Vector2(0.05, 0.04), [Color("#8ac0a0"), Color("#8a5a2c")][i % 2], i * 40.0)
		for i in 4:
			k.flasche(Vector3(-1.05 + i * 0.17, 0, 0.66 + 0.05 * (i % 2)), 0.24, 0.032, [Color("#3a6a3a"), Color("#5a3a1c")][i % 2])
		# Automat
		k.quader(Vector3(0.92, 0, 0.05), Vector3(0.62, 1.62, 0.8), Color("#d8d4c8"), 0.03)
		k.quader(Vector3(0.92, 1.34, 0.46), Vector3(0.56, 0.2, 0.02), Color("#c8402c"))
		k.belag = Kulisse.GUMMI
		k.klecks(Vector2(0.92, 1.05), Vector2(0.13, 0.13), 0.458, Color("#121214"), 12)
		k.belag = -1
		k.stoff = "hell"
		k.quader(Vector3(1.1, 0.72, 0.455), Vector3(0.14, 0.09, 0.01), Color("#ff4a30"))
		k.stoff = "matt"
		k.quader(Vector3(0.84, 0.6, 0.455), Vector3(0.24, 0.2, 0.01), Color("#f2ead0"))
		k.quader(Vector3(0.92, 0.3, 0.46), Vector3(0.3, 0.04, 0.05), STAHL))


## Bauabsperrung um ein Loch mit Zelt, seit 2019. 4 × 2,6 m
static func baugrube() -> Node3D:
	return Einrichtung.hole("baugrube", 91, func(k: Kulisse) -> void:
		k.lache(Vector3(0.9, 0.02, 0), 0.85, Color("#0e0c10"), 11)
		k.belag = Kulisse.STANDARD
		for i in 22:
			var w := TAU * i / 22.0
			k.kugel(Vector3(0.9 + cos(w) * 0.95, 0.05, sin(w) * 0.95), k.zufall.randf_range(0.06, 0.15), k.schwanke(Color("#5a4a38"), 0.2), 5)
		k.belag = -1
		# Schranken rundherum, zur Hausseite bleibt ein Spalt
		var schranke := func(a: Vector3, e: Vector3) -> void:
			var mitte := (a + e) / 2.0
			var lang := a.distance_to(e)
			var war := k.lage
			k.lage = Transform3D(Basis(Vector3.UP, atan2(-(e - a).z, (e - a).x)), mitte)
			for y: float in [0.42, 0.82]:
				var n := roundi(lang / 0.3)
				for i in n:
					k.quader(Vector3(-lang / 2.0 + (i + 0.5) * lang / n, y, 0), Vector3(lang / n, 0.15, 0.03), Color("#e8e2d8") if i % 2 else Color("#d0402c"))
			for x: float in [-lang / 2.0 + 0.15, lang / 2.0 - 0.15]:
				k.quader(Vector3(x, 0, 0), Vector3(0.05, 1.0, 0.05), Color("#d8d4cc"))
				k.belag = Kulisse.GUMMI
				k.quader(Vector3(x, 0, 0), Vector3(0.28, 0.1, 0.5), Color("#2a2a2e"), 0.03)
				k.belag = -1
				k.stoff = "hell"
				k.walze(Vector3(x, 1.0, 0), 0.07, 0.14, Color("#ffb020"), 8)
				k.stoff = "matt"
			k.lage = war
		schranke.call(Vector3(-1.95, 0, -1.3), Vector3(0, 0, -1.3))
		schranke.call(Vector3(0, 0, -1.3), Vector3(1.95, 0, -1.3))
		schranke.call(Vector3(1.95, 0, -1.3), Vector3(1.95, 0, 1.3))
		schranke.call(Vector3(1.95, 0, 1.3), Vector3(0.1, 0, 1.3))
		# Zwei Latten halten das Schild über der Schranke
		for x: float in [0.4, 1.5]:
			k.quader(Vector3(x, 0, 1.325), Vector3(0.06, 1.5, 0.022), Color("#8a6236"), 0.004)
			for y: float in [0.5, 0.9]:
				Feinbau.schraube(k, Vector2(x, y), 1.336, 0.01)
		for y: float in [1.1, 1.28]:
			k.quader(Vector3(0.95, y, 1.332), Vector3(1.5, 0.05, 0.022), Color("#94693c"), 0.004)
		# Arbeiterzelt, rot-weiß gestreift, offen nach +z
		k.belag = Kulisse.STOFF
		for i in 6:
			var z := -1.0 + i * 0.32
			var ton := Color("#e6e0d4") if i % 2 else Color("#c84434")
			for s: float in [-1.0, 1.0]:
				var a := Vector3(-1.05 + s * 0.8, 0.0, z)
				var b := Vector3(-1.05 + s * 0.8, 1.05, z)
				var c := Vector3(-1.05, 1.7, z)
				var d := Vector3(0, 0, 0.32)
				for f: Array in [[a, b], [b, c]]:
					k.viereck(f[0], f[1], f[1] + d, f[0] + d, ton)
					k.viereck(f[0] + d, f[1] + d, f[1], f[0], ton.darkened(0.25))
		k.belag = -1
		k.quader(Vector3(-1.35, 0, 0.3), Vector3(0.4, 0.32, 0.3), Color("#b8332c"), 0.02)
		k.quader(Vector3(-1.35, 0.32, 0.3), Vector3(0.28, 0.17, 0.09), Color("#e0a030"), 0.02)
		k.rohr(Vector3(-1.45, 0.49, 0.3), Vector3(-1.6, 0.85, 0.3), 0.005, STAHL, 4))


## Palette mit Pfandkästen, etwas schief gestapelt. 1,2 × 1,3 × 1,0 m
static func pfandkisten() -> Node3D:
	return Einrichtung.hole("pfandkisten", 101, func(k: Kulisse) -> void:
		for z: float in [-0.4, 0.0, 0.4]:
			k.quader(Vector3(0, 0, z), Vector3(1.2, 0.1, 0.1), Color("#8a6236"))
		for i in 6:
			k.quader(Vector3(-0.5 + i * 0.2, 0.1, 0), Vector3(0.15, 0.03, 0.96), k.schwanke(Color("#a87a44"), 0.15))
		for lage_ in 4:
			for i in 4:
				if lage_ == 3 and i > 1:
					continue
				var ton: Color = [Color("#b8332c"), Color("#c9962e"), Color("#2f6a9a"), Color("#3c7a52")][(i + lage_ * 3) % 4]
				var o := Vector3(-0.29 + (i % 2) * 0.58, 0.13 + lage_ * 0.29, -0.23 + (i / 2) * 0.46) + Vector3(k.zufall.randf_range(-0.03, 0.03), 0, k.zufall.randf_range(-0.03, 0.03))
				k.quader(o, Vector3(0.54, 0.28, 0.42), ton, 0.02, k.zufall.randf_range(-3, 3))
				for s: float in [-1.0, 1.0]:
					k.quader(o + Vector3(0, 0.17, s * 0.212), Vector3(0.2, 0.06, 0.012), ton.darkened(0.6))
					for f in 3:
						k.quader(o + Vector3(-0.16 + f * 0.16, 0.04, s * 0.211), Vector3(0.09, 0.09, 0.01), ton.darkened(0.3)))


## Poller mit Reflexband, einer davon hat schon ein Auto gesehen
static func poller(krumm := 0.0) -> Node3D:
	return Einrichtung.hole("poller_%d" % int(krumm), 111, func(k: Kulisse) -> void:
		k.stelle(Vector3.ZERO, 0.0, 0.0, krumm)
		k.belag = Kulisse.METALL
		k.drehteil(Vector3.ZERO, [[0.0, 0.14], [0.04, 0.14], [0.06, 0.08], [0.82, 0.08], [0.9, 0.04]], Color("#d86a2a"), 9)
		k.walze(Vector3(0, 0.62, 0), 0.084, 0.1, Color("#ece6da"), 9))


## Unterschriften, Tomatenstangen und das Schild dazu: Es sind keine Tomaten. 3,2 × 1,8 m
static func hanfbeet() -> Node3D:
	return Einrichtung.hole("hanfbeet", 121, func(k: Kulisse) -> void:
		for s: Array in [[Vector3(0, 0, -0.85), Vector3(3.2, 0.32, 0.08)], [Vector3(0, 0, 0.85), Vector3(3.2, 0.32, 0.08)], [Vector3(-1.56, 0, 0), Vector3(0.08, 0.32, 1.7)], [Vector3(1.56, 0, 0), Vector3(0.08, 0.32, 1.7)]]:
			k.quader(s[0], s[1], Color("#8a6236"), 0.01)
		k.belag = Kulisse.STANDARD
		k.quader(Vector3.ZERO, Vector3(3.06, 0.26, 1.64), Color("#3a2a20"))
		# Zwei Latten mit Querholz tragen das Pappschild
		k.belag = Kulisse.HOLZ
		for x: float in [0.85, 1.4]:
			k.quader(Vector3(x, 0, 0.93), Vector3(0.05, 1.18, 0.03), Color("#8a6236"), 0.005)
		for y: float in [0.86, 0.98]:
			k.quader(Vector3(1.12, y, 0.955), Vector3(1.0, 0.045, 0.02), Color("#94693c"), 0.004)
		k.belag = Kulisse.STANDARD
		for i in 8:
			var o := Vector3(-1.2 + (i % 4) * 0.8, 0.26, -0.4 + (i / 4) * 0.8)
			var hoch := k.zufall.randf_range(0.9, 1.35)
			k.rohr(o + Vector3(0.06, 0, 0), o + Vector3(0.06, hoch + 0.15, 0), 0.012, Color("#a8804a"), 4)
			k.rohr(o, o + Vector3(0, hoch, 0), 0.014, Color("#5a7a3a"), 5)
			for b in 16:
				var h := 0.18 + b / 16.0 * (hoch - 0.16)
				var w := b * 2.4
				var lang := lerpf(0.34, 0.12, b / 16.0)
				# Sieben schmale Finger je Blatt, dafür kennt man sie
				for f in 5:
					var d := Vector3(cos(w + (f - 2) * 0.42), 0.35 - 0.1 * absf(f - 2), sin(w + (f - 2) * 0.42)) * lang * (1.0 - 0.18 * absf(f - 2))
					var q := Vector3(-d.z, 0, d.x).normalized() * 0.022
					var a := o + Vector3.UP * h
					var gruen := k.schwanke(Color("#4c8a3c"), 0.18)
					k.dreieck(a - q * 0.3, a + d * 0.5 + q, a + d, gruen)
					k.dreieck(a + d, a + d * 0.5 + q, a - q * 0.3, gruen.darkened(0.2))
			k.kugel(o + Vector3.UP * hoch, 0.06, Color("#8aa858"), 6)
		k.belag = -1
		# Pfähle für das Schild
		for x: float in [0.75, 1.65]:
			k.quader(Vector3(x, 0, 0.965), Vector3(0.06, 1.2, 0.025), Color("#7a5a38"), 0.005)
		# Alibi: eine einzige Tomate, aus Plastik
		k.kugel(Vector3(-1.25, 0.31, 0.62), 0.05, Color("#d8302a"), 8))


## Ausrangierte Waschmaschine, vorn ist +z. Aus der offenen Tür hängt eine vergessene Socke
static func waschmaschine() -> Node3D:
	return Einrichtung.hole("waschmaschine", 131, func(k: Kulisse) -> void:
		var weiss := Color("#b9b6ae")
		k.quader(Vector3(0, 0.03, 0), Vector3(0.72, 0.68, 0.7), weiss, 0.03)
		k.quader(Vector3(0, 0.71, 0), Vector3(0.76, 0.035, 0.74), weiss.lightened(0.12), 0.015)
		for s: float in [-1.0, 1.0]:
			for t: float in [-1.0, 1.0]:
				k.walze(Vector3(s * 0.28, 0, t * 0.27), 0.035, 0.03, Color("#2a2a2e"), 8)
			# Eingeprägte Sicken an den Seiten
			for y: float in [0.2, 0.44]:
				k.quader(Vector3(s * 0.362, y, 0), Vector3(0.012, 0.14, 0.5), weiss.darkened(0.1), 0.004)
		# Blende mit Waschmittelfach, Drehknopf, Tasten und totem Lämpchen
		k.quader(Vector3(0, 0.585, 0.352), Vector3(0.7, 0.11, 0.02), Color("#8f9298"), 0.006)
		k.quader(Vector3(-0.23, 0.6, 0.365), Vector3(0.2, 0.08, 0.02), weiss.lightened(0.08), 0.006)
		k.quader(Vector3(-0.23, 0.615, 0.378), Vector3(0.09, 0.018, 0.01), Color("#3a3c42"))
		var war := k.lage
		k.lage = war * Transform3D(Basis(Vector3.RIGHT, PI / 2.0), Vector3(0.2, 0.64, 0.36))
		k.drehteil(Vector3.ZERO, [[0.0, 0.042], [0.025, 0.038], [0.03, 0.02]], Color("#d8d4ca"), 14)
		k.lage = war
		k.feld(Vector2(0.2, 0.662), Vector2(0.008, 0.03), 0.392, Color("#c4262c"))
		for i in 3:
			k.quader(Vector3(0.0 + i * 0.045, 0.625, 0.364), Vector3(0.028, 0.022, 0.012), Color("#4a4d55"), 0.004)
		# Bullauge: Dichtung, dunkle Trommel, die Tür steht offen
		k.lage = war * Transform3D(Basis(Vector3.RIGHT, PI / 2.0), Vector3(0, 0.33, 0.35))
		k.drehteil(Vector3.ZERO, [[0.0, 0.225], [0.02, 0.215], [0.022, 0.18]], Color("#6a6d74"), 20)
		k.drehteil(Vector3.ZERO, [[0.0, 0.182], [0.024, 0.178], [0.0245, 0.0]], Color("#17161b"), 20)
		k.lage = war * Transform3D(Basis(Vector3.UP, deg_to_rad(-118.0)), Vector3(-0.22, 0.33, 0.36)) * Transform3D(Basis(Vector3.RIGHT, PI / 2.0), Vector3(0.21, 0, 0))
		k.drehteil(Vector3.ZERO, [[0.0, 0.2], [0.03, 0.2], [0.035, 0.165]], Color("#c9ccd2"), 20)
		k.drehteil(Vector3(0, 0.03, 0), [[0.0, 0.165], [0.05, 0.12], [0.075, 0.0]], Color("#5a7480"), 16)
		k.lage = war
		# Socke, geringelt
		for i in 6:
			var a := Vector3(0.05 + sin(i * 0.8) * 0.012, 0.24 - i * 0.03, 0.375 + minf(i, 2) * 0.008)
			k.quader(a, Vector3(0.075, 0.031, 0.022), Color("#d8623a") if i % 2 else Color("#e8dcc0"), 0.006)
		k.quader(Vector3(0.085, 0.055, 0.392), Vector3(0.14, 0.045, 0.026), Color("#d8623a"), 0.01)
		# Rost läuft aus den Ecken, ein Tritt hat sie erwischt
		for f: Array in [[Vector2(-0.31, 0.12), 0.05], [Vector2(0.3, 0.09), 0.07], [Vector2(0.31, 0.5), 0.03]]:
			k.klecks(f[0], Vector2(f[1], f[1] * 0.8), 0.3535, Color("#8a4a2a"), 8)
			k.schliere(f[0], 0.02, 0.08, 0.353, Color("#6a3a24"))
		Feinbau.an(k, Transform3D(Basis.IDENTITY, Vector3(0, 0, 0.351)), func() -> void:
			Feinbau.aufkleber(k, Vector2(0.28, 0.42), 0.09)
			Feinbau.riss(k, Vector2(-0.3, 0.5), -1.2, 0.2, 0.008, 0.003, Color("#5a5c62"), 1)))
