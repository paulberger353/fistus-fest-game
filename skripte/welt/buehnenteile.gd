class_name Buehnenteile
## Einzelteile der Bühne, die erst im Lauf des Kampfs gebraucht werden: der umgefallene Turm, die offene Basstrommel,
## der eingerollte Vorhang, der zerfetzte Aufsteller, Udos geheimer Beutel und sein Handtuch.

const VORHANG := Color("#8a682c")


static func _hole(name_: String, saat: int, macht: Callable) -> Node3D:
	return Einrichtung.hole(name_, saat, macht)


## Liegt mit der Rückseite unten und dem Fuß im Ursprung, 4 m lang nach -z
static func turm_kaputt() -> Node3D:
	return _hole("turm_kaputt", 5, func(k: Kulisse) -> void:
		var holz := Color("#26232c")
		var span := Color("#a8804c")
		# Vier Boxen, gegeneinander verrutscht, zwei sind aufgeplatzt
		for i in 4:
			var ort := Vector3([0.0, 0.16, -0.12, 0.28][i], [0.0, 0.0, 0.05, 0.0][i], -0.5 - i * 1.02)
			k.stelle(ort, [3.0, -9.0, 6.0, 21.0][i], 0.0, [0.0, 0.0, 7.0, 0.0][i])
			k.quader(Vector3.ZERO, Vector3(1.05, 0.74, 0.92), holz, 0.04)
			var offen := i in [1, 3]
			for x: float in [-0.25, 0.25]:
				if offen and x > 0.0:
					# Loch, der Lautsprecher hängt am Kabel daneben
					k.drehteil(Vector3(x, 0.735, 0), [[0.0, 0.2], [0.012, 0.19]], Color("#0c0b10"), 9)
					for j in 9:
						var w := TAU * j / 9.0
						var a := Vector3(x + cos(w) * 0.21, 0.746, sin(w) * 0.21)
						var b := Vector3(x + cos(w + 0.7) * 0.21, 0.746, sin(w + 0.7) * 0.21)
						k.dreieck(b, a, Vector3(x + cos(w + 0.35) * 0.13, 0.80, sin(w + 0.35) * 0.13), span)
					continue
				k.drehteil(Vector3(x, 0.74, 0), [[0.0, 0.21], [0.02, 0.2], [0.02, 0.17]], Color("#5a5666"), 11)
				k.drehteil(Vector3(x, 0.742, 0), [[0.0, 0.17], [0.004, 0.06], [0.03, 0.05]], Color("#14121a"), 11)
			for s: float in [-1.0, 1.0]:
				k.quader(Vector3(s * 0.4, 0.70, 0.40), Vector3(0.12, 0.05, 0.05), Color("#8a8f98"))
		k.stelle(Vector3.ZERO)
		for l: Array in [[Vector3(0.75, 0.05, -1.9), Vector3(0.42, 0.72, -1.5), 25.0], [Vector3(1.05, 0.04, -3.9), Vector3(0.62, 0.72, -3.6), -30.0]]:
			var vor: Vector3 = l[1]
			for i in 5:
				var t := (i + 1) / 5.0
				var p := (l[1] as Vector3).lerp(l[0], t) + Vector3.UP * sin(t * PI) * 0.18
				k.rohr(vor, p, 0.012, Color("#c23a3a") if i % 2 else Color("#1a1a20"), 5)
				vor = p
			k.stelle(l[0], 0.0, l[2])
			k.drehteil(Vector3.ZERO, [[0.0, 0.07], [0.07, 0.08], [0.09, 0.2], [0.13, 0.21]], Color("#6a6674"), 11)
			k.drehteil(Vector3(0, 0.1, 0), [[0.0, 0.07], [0.02, 0.18]], Color("#14121a"), 11)
			k.stelle(Vector3.ZERO)
		# Spannholz, Schrauben und ein gerissener Gurt
		for i in 14:
			var w := i * 2.4
			var r := 0.75 + (i % 4) * 0.16
			k.stelle(Vector3(cos(w) * r, 0.0, -2.0 + sin(w) * r * 2.0), i * 37.0)
			k.quader(Vector3.ZERO, Vector3(0.05 + (i % 3) * 0.05, 0.02, 0.16 + (i % 4) * 0.05), span if i % 3 else holz)
		k.stelle(Vector3.ZERO)
		var gurt := Vector3(-0.7, 0.02, -0.4)
		for i in 7:
			var p := Vector3(-0.72 - sin(i * 1.4) * 0.12, 0.02, -0.4 - (i + 1) * 0.34)
			k.quader((gurt + p) / 2.0, Vector3(0.06, 0.012, 0.38), Color("#d0a030"), 0.0, rad_to_deg(atan2(p.x - gurt.x, p.z - gurt.z)))
			gurt = p)


## Das Fell ist heraus, in der Trommel ist Platz für einen. Öffnung nach +z, Halbmesser 0,66, Mitte in 0,68 m Höhe
static func basstrommel_offen() -> Node3D:
	return _hole("basstrommel_offen", 6, func(k: Kulisse) -> void:
		var rot := Color("#b0413e")
		var chrom := Color("#a8aeb8")
		var tief := 0.92
		var n := 22
		for i in n:
			var a := TAU * i / n
			var b := TAU * (i + 1) / n
			var pa := Vector3(cos(a), sin(a), 0)
			var pb := Vector3(cos(b), sin(b), 0)
			var hinten := Vector3(0, 0, -tief / 2.0)
			var vorn := -hinten
			var m := Vector3(0, 0.68, 0)
			var ton := rot if i % 2 else rot.darkened(0.06)
			k.viereck(m + pa * 0.66 + vorn, m + pa * 0.66 + hinten, m + pb * 0.66 + hinten, m + pb * 0.66 + vorn, ton)
			k.viereck(m + pb * 0.64 + vorn, m + pb * 0.64 + hinten, m + pa * 0.64 + hinten, m + pa * 0.64 + vorn, Color("#8a6238") if i % 2 else Color("#7c5630"))
			# Spannreifen vorn und hinten, vorn hängen noch Fetzen vom Fell
			for z: float in [tief / 2.0, -tief / 2.0]:
				k.rohr(m + pa * 0.67 + Vector3(0, 0, z), m + pb * 0.67 + Vector3(0, 0, z), 0.03, chrom, 6)
			if i % 3 != 1:
				var spitz: Vector3 = (pa + pb).normalized() * [0.42, 0.52, 0.36, 0.56][i % 4]
				k.dreieck(m + pa * 0.65 + vorn, m + pb * 0.65 + vorn, m + spitz + vorn * 1.05, Color("#e8e0d0"))
				k.dreieck(m + pb * 0.65 + vorn, m + pa * 0.65 + vorn, m + spitz + vorn * 1.05, Color("#c8bfae"))
			k.dreieck(m + hinten, m + pa * 0.65 + hinten, m + pb * 0.65 + hinten, Color("#d8d0c0"))
		for i in 8:
			var a := TAU * (i + 0.5) / 8.0
			var p := Vector3(cos(a), sin(a), 0) * 0.70 + Vector3(0, 0.68, 0)
			k.rohr(p + Vector3(0, 0, -tief / 2.0), p + Vector3(0, 0, tief / 2.0), 0.011, chrom, 4)
			for z: float in [-0.2, 0.2]:
				k.kugel(p + Vector3(0, 0, z), 0.035, chrom, 5)
		for x: float in [-1.0, 1.0]:
			k.rohr(Vector3(x * 0.55, 0.35, 0.3), Vector3(x * 0.86, 0.0, 0.52), 0.016, chrom, 5))


## Der goldene Vorhang, eng um einen Kerl gewickelt. Achse entlang x, Öffnung für den Kopf bei +x, Länge 1,5
static func vorhang_rolle() -> Node3D:
	return _hole("vorhang_rolle", 7, func(k: Kulisse) -> void:
		var n := 15
		var ringe := [[-1.02, 0.13], [-0.98, 0.24], [-0.7, 0.29], [-0.35, 0.33], [0.05, 0.36], [0.36, 0.37], [0.52, 0.33], [0.56, 0.25]]
		for r in ringe.size() - 1:
			for i in n:
				var punkte: Array[Vector3] = []
				for p: Array in [[r, i], [r, i + 1], [r + 1, i + 1], [r + 1, i]]:
					var w: float = TAU * p[1] / n
					# Falten laufen schräg um die Rolle
					var weit: float = ringe[p[0]][1] * (1.0 + 0.07 * sin(w * 5.0 + ringe[p[0]][0] * 6.0))
					punkte.append(Vector3(ringe[p[0]][0], sin(w) * weit, cos(w) * weit))
				var ton := VORHANG.lightened(0.10) if (i + r) % 3 == 0 else VORHANG.darkened(0.16) if (i + r) % 3 == 1 else VORHANG
				k.viereck(punkte[0], punkte[1], punkte[2], punkte[3], ton)
		# Zwei Vorhangseile halten ihn fest, dazu hängt ein Zipfel herunter
		for x: float in [-0.52, 0.12]:
			for i in 14:
				var a := TAU * i / 14.0
				var b := TAU * (i + 1) / 14.0
				var weit := 0.34 if x < 0.0 else 0.385
				k.rohr(Vector3(x, sin(a) * weit, cos(a) * weit), Vector3(x, sin(b) * weit, cos(b) * weit), 0.022, Color("#d8b04a"), 5)
			k.rohr(Vector3(x, 0.34, 0), Vector3(x, 1.16, 0), 0.02, Color("#d8b04a"), 5)
			k.drehteil(Vector3(x, -0.66, 0.1), [[0.0, 0.06], [0.16, 0.045], [0.18, 0.02], [0.3, 0.014]], Color("#d8b04a"), 7)
		for i in 5:
			var x := -0.94 + i * 0.13
			k.viereck(Vector3(x, -0.24, 0.05), Vector3(x + 0.02, -0.62 - (i % 2) * 0.08, 0.12), Vector3(x + 0.13, -0.66 - (i % 3) * 0.05, 0.10), Vector3(x + 0.13, -0.26, 0.05), VORHANG.darkened(0.05 * (i % 3)))
			k.viereck(Vector3(x + 0.13, -0.26, 0.05), Vector3(x + 0.13, -0.66 - (i % 3) * 0.05, 0.10), Vector3(x + 0.02, -0.62 - (i % 2) * 0.08, 0.12), Vector3(x, -0.24, 0.05), VORHANG.darkened(0.3)))


## Udo aus Pappe, zerrissen: Rumpf mit abgerissenem Bein, daneben der Kopf und Fetzen. Liegt flach, Kopf nach -z
static func aufsteller_kaputt() -> Node3D:
	return _hole("aufsteller_kaputt", 9, func(k: Kulisse) -> void:
		var pappe := Color("#a8824e")
		var legen := func(ort: Vector3, dreh: float, hebt: float) -> void:
			k.lage = Transform3D(Basis(Vector3.UP, deg_to_rad(dreh)) * Basis(Vector3.RIGHT, deg_to_rad(-90.0 + hebt)), ort)
		var teil := func(punkte: Array, z: float, ton: Color) -> void:
			k.vieleck(PackedVector2Array(punkte), z, ton)
		# Rumpf: Kante der Pappe ragt überall unter dem Bild heraus
		legen.call(Vector3(0, 0.03, 0.55), 4.0, 2.0)
		teil.call([Vector2(-0.27, 0.03), Vector2(-0.12, 0.09), Vector2(-0.02, 0.0), Vector2(0.03, 0.34), Vector2(0.13, 0.42), Vector2(0.27, 0.36), Vector2(0.33, 1.05), Vector2(0.31, 1.36), Vector2(0.18, 1.29), Vector2(0.1, 1.42), Vector2(0.0, 1.3), Vector2(-0.12, 1.45), Vector2(-0.22, 1.33), Vector2(-0.32, 1.4), Vector2(-0.33, 1.0), Vector2(-0.27, 0.85)], 0.0, pappe)
		teil.call([Vector2(-0.23, 0.07), Vector2(-0.13, 0.14), Vector2(-0.05, 0.08), Vector2(0.0, 0.8), Vector2(-0.22, 0.82)], 0.006, Color("#e4dccb"))
		teil.call([Vector2(0.04, 0.42), Vector2(0.13, 0.49), Vector2(0.23, 0.44), Vector2(0.23, 0.82), Vector2(0.01, 0.8)], 0.006, Color("#d8cfbc"))
		teil.call([Vector2(-0.25, 0.8), Vector2(0.24, 0.8), Vector2(0.27, 1.27), Vector2(0.17, 1.23), Vector2(0.09, 1.34), Vector2(0.0, 1.24), Vector2(-0.12, 1.37), Vector2(-0.21, 1.27), Vector2(-0.28, 1.3)], 0.008, Color("#c8953a"))
		for f: Array in [[Vector2(-0.12, 1.15), Color("#2a1a1a")], [Vector2(0.1, 1.0), Color("#a02a34")], [Vector2(0.14, 1.15), Color("#2a1a1a")], [Vector2(-0.08, 0.92), Color("#a02a34")]]:
			k.klecks(f[0], Vector2(0.06, 0.05), 0.011, f[1], 6)
		# Zwei Schuhabdrücke gehen quer darüber
		for i in 2:
			k.klecks(Vector2(-0.05 + i * 0.16, 0.62 + i * 0.24), Vector2(0.05, 0.11), 0.013, Color("#4a4038"), 8)
		# Der Kopf ist ab, die Sonnenbrille sitzt noch
		legen.call(Vector3(0.62, 0.035, -0.62), -38.0, 5.0)
		teil.call([Vector2(-0.12, -0.03), Vector2(-0.03, 0.04), Vector2(0.05, -0.04), Vector2(0.13, 0.02), Vector2(0.19, 0.24), Vector2(0.09, 0.34), Vector2(-0.12, 0.34), Vector2(-0.19, 0.22)], 0.0, pappe)
		teil.call([Vector2(-0.1, 0.01), Vector2(-0.03, 0.07), Vector2(0.05, 0.0), Vector2(0.11, 0.05), Vector2(0.13, 0.22), Vector2(-0.13, 0.22)], 0.006, Color("#c98a5a"))
		teil.call([Vector2(-0.15, 0.15), Vector2(-0.06, 0.22), Vector2(0.13, 0.2), Vector2(0.16, 0.28), Vector2(0.05, 0.32), Vector2(-0.12, 0.31)], 0.01, Color("#e0b84a"))
		k.feld(Vector2(0, 0.15), Vector2(0.23, 0.05), 0.013, Color("#2a2030"))
		k.feld(Vector2(0, 0.05), Vector2(0.12, 0.035), 0.013, Color("#f4f0e4"))
		# Ein Bein und Schnipsel, von beiden Seiten
		legen.call(Vector3(-0.7, 0.03, 0.35), 62.0, 3.0)
		teil.call([Vector2(-0.12, 0.0), Vector2(0.1, 0.02), Vector2(0.12, 0.32), Vector2(0.03, 0.26), Vector2(-0.04, 0.38), Vector2(-0.12, 0.28)], 0.0, Color("#d8cfbc"))
		for i in 16:
			var w := i * 2.4
			var r := 0.5 + (i % 5) * 0.17
			legen.call(Vector3(cos(w) * r, 0.016 + (i % 3) * 0.004, sin(w) * r), i * 71.0, (i % 4) * 5.0)
			var g := 0.05 + (i % 4) * 0.022
			teil.call([Vector2(-g, -g * 0.5), Vector2(g * 0.8, -g * 0.8), Vector2(g, g * 0.4), Vector2(0.0, g), Vector2(-g * 0.7, g * 0.6)], 0.0, [pappe, Color("#f0e8d8"), Color("#c8953a"), Color("#e4dccb")][i % 4])
		k.lage = Transform3D.IDENTITY)


## Udos geheimer Vorrat: Jutebeutel mit aufgemalter Blume, oben offen. 0,3 hoch, Öffnung oben
static func beutel() -> Node3D:
	return _hole("beutel", 3, func(k: Kulisse) -> void:
		var jute := Color("#a88a58")
		k.drehteil(Vector3.ZERO, [[0.0, 0.06], [0.02, 0.10], [0.10, 0.115], [0.19, 0.095], [0.225, 0.055], [0.25, 0.06], [0.30, 0.085]], jute, 9)
		k.drehteil(Vector3(0, 0.215, 0), [[0.0, 0.066], [0.018, 0.066]], Color("#7a3a2a"), 9)
		for p: Array in [[Vector3(0.02, 0.3, 0.02), Color("#ff5fb0")], [Vector3(-0.03, 0.305, 0.0), Color("#5fd8e6")], [Vector3(0.0, 0.3, -0.035), Color("#ffc23a")], [Vector3(0.045, 0.3, -0.02), Color("#8adf5a")]]:
			k.kugel(p[0], 0.028, p[1], 5)
		k.lage = Transform3D(Basis.IDENTITY, Vector3(0, 0.105, 0.105))
		for i in 6:
			var w := TAU * i / 6.0
			k.klecks(Vector2(cos(w), sin(w)) * 0.035, Vector2(0.021, 0.021), 0.012, Color("#e86aa8"), 6)
		k.klecks(Vector2.ZERO, Vector2(0.018, 0.018), 0.016, Color("#ffd34d"), 6)
		k.lage = Transform3D.IDENTITY)


## Udos Handtuch mit Udos Gesicht, hängt über einer Kante: vorn 0,75 lang, Kante im Ursprung, Bild nach +z
static func handtuch() -> Node3D:
	return _hole("handtuch", 4, func(k: Kulisse) -> void:
		var tuch := Color("#e8dcc4")
		k.quader(Vector3(0, -0.012, -0.10), Vector3(0.5, 0.024, 0.22), tuch, 0.008)
		k.lage = Transform3D(Basis(Vector3.RIGHT, 0.04), Vector3(0, 0, 0.012))
		k.kasten(Vector3(0, -0.36, 0), Vector3(0.5, 0.74, 0.016), tuch)
		k.kasten(Vector3(0, -0.70, 0.002), Vector3(0.5, 0.05, 0.018), Color("#c23a7a"))
		k.kasten(Vector3(0, -0.63, 0.002), Vector3(0.5, 0.02, 0.018), Color("#c23a7a"))
		var z := 0.0105
		var teil := func(punkte: Array, vorn: float, ton: Color) -> void:
			k.vieleck(PackedVector2Array(punkte), z + vorn, ton)
		teil.call([Vector2(-0.09, -0.5), Vector2(0.09, -0.5), Vector2(0.14, -0.38), Vector2(0.14, -0.2), Vector2(-0.14, -0.2), Vector2(-0.14, -0.38)], 0.0, Color("#c98a5a"))
		teil.call([Vector2(0.0, -0.5), Vector2(0.09, -0.5), Vector2(0.14, -0.38), Vector2(0.14, -0.2), Vector2(0.03, -0.2)], 0.001, Color("#b87848"))
		teil.call([Vector2(-0.18, -0.26), Vector2(-0.13, -0.22), Vector2(0.0, -0.2), Vector2(0.14, -0.23), Vector2(0.18, -0.13), Vector2(0.07, -0.06), Vector2(-0.12, -0.06), Vector2(-0.19, -0.14)], 0.002, Color("#e0b84a"))
		k.feld(Vector2(-0.065, -0.3), Vector2(0.11, 0.065), z + 0.003, Color("#2a2030"), 3.0)
		k.feld(Vector2(0.065, -0.3), Vector2(0.11, 0.065), z + 0.003, Color("#2a2030"), -3.0)
		k.feld(Vector2(0, -0.285), Vector2(0.05, 0.016), z + 0.003, Color("#d0a030"))
		k.feld(Vector2(0, -0.43), Vector2(0.13, 0.04), z + 0.003, Color("#f8f4e8"))
		k.feld(Vector2(0.03, -0.43), Vector2(0.02, 0.04), z + 0.004, Color("#e8c040"))
		k.lage = Transform3D.IDENTITY)
