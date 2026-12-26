class_name Strassenkram
## Was auf Straße, Parkwiese und Platz herumsteht, damit nirgends leerer Asphalt bleibt. Fein gebaut und ohne Kollision.

## Weiter weg sieht man es hinter Mauern und Zäunen ohnehin nicht
const WEITE := 34.0

const STAHL := Color("#6b737e")
const GUMMI := Color("#1e1e22")


static func _hole(name_: String, saat: int, macht: Callable) -> Node3D:
	return Einrichtung.hole(name_, saat, macht, true, WEITE)


## Jemand wohnt auf der Straße: Sofa, Teppich, Stehlampe, Fernseher auf der Kiste. Man sitzt mit Blick nach -x. 3,4 × 1,6 × 2,6 m
static func wohnzimmer() -> Node3D:
	return _hole("wohnzimmer", 201, func(k: Kulisse) -> void:
		k.belag = Kulisse.STOFF
		# Teppich mit Rand und Fransen
		k.quader(Vector3(-0.1, 0, 0), Vector3(3.2, 0.022, 2.5), Color("#7a2f38"), 0.0, 3.0)
		k.matte(Vector3(-0.1, 0.026, 0), Vector2(2.8, 2.1), Color("#b0603a"), 3.0)
		k.matte(Vector3(-0.1, 0.030, 0), Vector2(1.5, 1.0), Color("#d9b06a"), 3.0)
		k.matte(Vector3(-0.1, 0.034, 0), Vector2(1.0, 0.6), Color("#7a2f38"), 3.0)
		for s: float in [-1.0, 1.0]:
			for i in 13:
				k.matte(Vector3(-0.1 + s * 1.66, 0.016, -1.1 + i * 0.185), Vector2(0.1, 0.05), Color("#d9b06a"), 3.0)
		# Sofa, ein Kissen fehlt, dafür ist die Feder da
		var stoff := Color("#4f7a72")
		k.quader(Vector3(1.05, 0.1, 0), Vector3(0.86, 0.26, 2.0), stoff.darkened(0.2), 0.04)
		k.quader(Vector3(1.4, 0.3, 0), Vector3(0.24, 0.55, 2.0), stoff, 0.07)
		for z: float in [-1.0, 1.0]:
			k.quader(Vector3(1.05, 0.1, z * 1.02), Vector3(0.9, 0.52, 0.22), stoff.lightened(0.08), 0.07)
		k.quader(Vector3(0.96, 0.36, -0.44), Vector3(0.68, 0.17, 0.86), stoff.lightened(0.12), 0.05, 3.0)
		k.quader(Vector3(1.12, 0.52, 0.55), Vector3(0.14, 0.36, 0.42), Color("#c9963a"), 0.05, -14.0)
		k.belag = Kulisse.METALL
		for i in 7:
			var w := i * 1.5
			k.rohr(Vector3(0.95 + cos(w) * 0.07, 0.36 + i * 0.035, 0.42 + sin(w) * 0.07), Vector3(0.95 + cos(w + 1.5) * 0.07, 0.36 + (i + 1) * 0.035, 0.42 + sin(w + 1.5) * 0.07), 0.009, STAHL, 4)
		k.belag = Kulisse.HOLZ
		for x: float in [0.7, 1.4]:
			for z: float in [-0.9, 0.9]:
				k.walze(Vector3(x, 0, z), 0.04, 0.11, Color("#4a2e1c"), 5)
		# Fernseher auf der Kiste, er rauscht
		k.quader(Vector3(-1.25, 0, 0.1), Vector3(0.46, 0.42, 0.7), Color("#8a6236"), 0.01, 6.0)
		k.belag = Kulisse.LACK
		k.quader(Vector3(-1.27, 0.42, 0.1), Vector3(0.44, 0.5, 0.62), Color("#4a3a34"), 0.05, 6.0)
		k.stoff = "hell"
		k.quader(Vector3(-1.045, 0.5, 0.05), Vector3(0.02, 0.34, 0.4), Color("#8fb6d8"), 0.0, 6.0)
		k.stoff = "matt"
		for i in 5:
			k.quader(Vector3(-1.033, 0.53 + i * 0.065, 0.05 + (i % 2) * 0.03), Vector3(0.02, 0.016, 0.34), Color("#3a4a5a"), 0.0, 6.0)
		for s: float in [-1.0, 1.0]:
			k.rohr(Vector3(-1.3, 0.92, 0.1), Vector3(-1.36, 1.32, 0.1 + s * 0.26), 0.006, STAHL, 3)
		# Stehlampe
		k.belag = Kulisse.METALL
		k.drehteil(Vector3(1.2, 0, -1.35), [[0.0, 0.17], [0.04, 0.15], [0.05, 0.02], [1.42, 0.018]], Color("#8a7a4a"), 8)
		k.stoff = "hell"
		k.drehteil(Vector3(1.2, 1.36, -1.35), [[0.0, 0.25], [0.28, 0.13]], Color("#ffcf8a"), 9)
		k.stoff = "matt"
		k.belag = -1
		k.gelage(Vector3(-0.1, 0.035, 0.2), Vector2(1.0, 0.9), 6)
		k.flasche(Vector3(0.35, 0.027, -0.85), 0.26, 0.036, Color("#3f7a3c")))


## Roller vom Lieferdienst, umgekippt, die Pizzen liegen daneben. Räder in z. 1,2 × 0,75 × 1,9 m
static func pizzaroller() -> Node3D:
	return _hole("pizzaroller", 202, func(k: Kulisse) -> void:
		var rot := Color("#c8362c")
		k.stelle(Vector3(0.32, 0.17, 0), 0.0, 0.0, 74.0)
		k.belag = Kulisse.GUMMI
		for z: float in [-0.66, 0.62]:
			k.rohr(Vector3(-0.06, 0.24, z), Vector3(0.06, 0.24, z), 0.24, GUMMI, 10)
			k.rohr(Vector3(-0.065, 0.24, z), Vector3(0.065, 0.24, z), 0.12, STAHL, 8)
		k.belag = Kulisse.LACK
		k.quader(Vector3(0, 0.24, 0.02), Vector3(0.3, 0.1, 0.72), rot.darkened(0.15), 0.03)
		k.quader(Vector3(0, 0.3, 0.5), Vector3(0.32, 0.36, 0.62), rot, 0.09)
		k.quader(Vector3(0, 0.3, -0.42), Vector3(0.4, 0.62, 0.08), rot, 0.03)
		k.quader(Vector3(0, 0.46, -0.68), Vector3(0.16, 0.07, 0.4), rot, 0.03)
		k.quader(Vector3(0, 0.66, 0.36), Vector3(0.27, 0.09, 0.6), Color("#2a2628"), 0.03)
		k.quader(Vector3(0, 0.7, 0.86), Vector3(0.46, 0.44, 0.44), Color("#e8e0d0"), 0.03)
		k.quader(Vector3(0, 0.84, 1.085), Vector3(0.3, 0.16, 0.01), rot)
		k.belag = Kulisse.METALL
		k.rohr(Vector3(0, 0.3, -0.6), Vector3(0, 1.0, -0.38), 0.03, STAHL, 6)
		k.rohr(Vector3(-0.32, 1.02, -0.34), Vector3(0.32, 1.02, -0.34), 0.02, Color("#2a2a30"), 6)
		k.quader(Vector3(0, 0.92, -0.47), Vector3(0.2, 0.17, 0.12), rot, 0.03)
		k.stoff = "hell"
		k.quader(Vector3(0, 0.95, -0.535), Vector3(0.11, 0.1, 0.02), Color("#ffe6a8"))
		k.stoff = "matt"
		# Ladung: drei Kartons, einer ist aufgegangen
		k.stelle(Vector3.ZERO)
		k.belag = Kulisse.PUTZ
		for p: Array in [[-0.72, 0.95, 20.0, 0.0], [-0.62, 0.9, 52.0, 0.055], [-1.0, 0.1, -12.0, 0.0]]:
			k.quader(Vector3(p[0], p[3], p[1]), Vector3(0.4, 0.05, 0.4), k.schwanke(Color("#c8a878"), 0.1), 0.0, p[2])
		k.belag = -1
		k.drehteil(Vector3(-0.42, 0.0, 1.45), [[0.0, 0.17], [0.02, 0.18]], Color("#c98a3a"), 10)
		k.drehteil(Vector3(-0.42, 0.021, 1.45), [[0.0, 0.15], [0.006, 0.15]], Color("#d8482c"), 10)
		for i in 6:
			k.drehteil(Vector3(-0.42 + cos(i * 1.05) * 0.09, 0.027, 1.45 + sin(i * 1.05) * 0.09), [[0.0, 0.026], [0.006, 0.024]], Color("#8a1f1c"), 6))


## Offener Schacht mit Gitter drumherum, unten brennt noch Licht. 1,3 × 1,1 × 1,3 m
static func schacht() -> Node3D:
	return _hole("schacht", 203, func(k: Kulisse) -> void:
		k.drehteil(Vector3(0, 0.004, 0), [[0.0, 0.42], [0.012, 0.4]], Color("#5a5862"), 12)
		k.drehteil(Vector3(0, 0.017, 0), [[0.0, 0.33], [0.001, 0.33]], Color("#060508"), 12)
		k.stoff = "hell"
		k.drehteil(Vector3(0.05, 0.0185, 0.05), [[0.0, 0.09], [0.001, 0.09]], Color("#b8862a"), 9)
		k.stoff = "matt"
		k.belag = Kulisse.METALL
		k.stelle(Vector3(0.9, 0.03, 0.55), 20.0, 0.0, 5.0)
		k.drehteil(Vector3.ZERO, [[0.0, 0.34], [0.05, 0.33]], Color("#4a4852"), 12)
		k.stelle(Vector3.ZERO)
		var rot := Color("#c23a2c")
		var weiss := Color("#e6dfd2")
		for s in 4:
			if s == 2:
				continue  # Dort steigt man ein, wenn denn mal einer käme
			k.stelle(Vector3.ZERO, s * 90.0)
			for x: float in [-0.62, 0.62]:
				k.rohr(Vector3(x, 0.0, 0.64), Vector3(x, 1.05, 0.64), 0.02, STAHL, 5)
			k.rohr(Vector3(-0.62, 0.35, 0.64), Vector3(0.62, 0.35, 0.64), 0.014, STAHL, 4)
			for i in 6:
				k.quader(Vector3(-0.515 + i * 0.206, 0.78, 0.64), Vector3(0.206, 0.17, 0.03), rot if i % 2 else weiss)
		k.stelle(Vector3.ZERO)
		# Die Leiter schaut heraus
		for x: float in [-0.16, 0.16]:
			k.rohr(Vector3(x, 0.0, -0.26), Vector3(x, 0.72, -0.36), 0.018, Color("#c8a040"), 5)
		for i in 3:
			k.rohr(Vector3(-0.16, 0.18 + i * 0.2, -0.285 - i * 0.027), Vector3(0.16, 0.18 + i * 0.2, -0.285 - i * 0.027), 0.013, Color("#c8a040"), 4))


## Zu verschenken: Matratzen, Kühlschrank, ein Karton Bücher. 2,4 × 1,5 × 1,6 m
static func verschenken() -> Node3D:
	return _hole("verschenken", 204, func(k: Kulisse) -> void:
		k.belag = Kulisse.STOFF
		for i in 3:
			var ton: Color = [Color("#c8bca0"), Color("#a8b4c0"), Color("#d0b8a8")][i]
			var o := Vector3(-0.3 + i * 0.05, i * 0.2, 0)
			k.quader(o, Vector3(1.9, 0.19, 0.95), ton, 0.05, [0.0, 7.0, -5.0][i])
			for s: float in [-0.3, 0.0, 0.3]:
				k.quader(o + Vector3(0, 0.188, s), Vector3(1.75, 0.006, 0.06), ton.darkened(0.2), 0.0, [0.0, 7.0, -5.0][i])
		# Der Fleck erzählt seine eigene Geschichte
		k.lache(Vector3(-0.5, 0.598, 0.1), 0.24, Color("#9a7a4a"))
		k.belag = Kulisse.LACK
		var weiss := Color("#c9ccc6")
		k.quader(Vector3(1.05, 0, -0.25), Vector3(0.56, 1.36, 0.56), weiss, 0.03, -12.0)
		k.stelle(Vector3(1.05, 0, -0.25), -12.0)
		k.quader(Vector3(0, 0.04, 0.29), Vector3(0.54, 0.92, 0.03), weiss.lightened(0.15), 0.01)
		k.quader(Vector3(0, 0.99, 0.29), Vector3(0.54, 0.34, 0.03), weiss.lightened(0.15), 0.01)
		for y: float in [0.62, 1.06]:
			k.quader(Vector3(-0.21, y, 0.32), Vector3(0.03, 0.2, 0.03), STAHL)
		for p: Array in [[0.1, 0.72, Color("#d8a83a")], [-0.05, 0.55, Color("#b8364a")], [0.14, 0.4, Color("#3a7a9a")]]:
			k.quader(Vector3(p[0], p[1], 0.306), Vector3(0.09, 0.07, 0.01), p[2])
		k.stelle(Vector3.ZERO)
		k.belag = Kulisse.PUTZ
		k.quader(Vector3(0.9, 0, 0.5), Vector3(0.5, 0.3, 0.38), Color("#a87a44"), 0.01, 15.0)
		k.belag = -1
		for i in 6:
			k.quader(Vector3(0.72 + i * 0.07, 0.2, 0.5 - i * 0.018), Vector3(0.045, 0.19, 0.24), [Color("#8a2f38"), Color("#2f6a5a"), Color("#c9963a"), Color("#3a4a7a")][i % 4], 0.0, 15.0 + k.zufall.randf_range(-6, 6)))


## Telefonzelle, vorn ist -z. Drinnen stapelt sich Pfand. 0,95 × 2,4 × 0,95 m
static func telefonzelle() -> Node3D:
	return _hole("telefonzelle", 205, func(k: Kulisse) -> void:
		var gelb := Color("#d8a82a")
		k.belag = Kulisse.LACK
		k.quader(Vector3.ZERO, Vector3(0.95, 0.1, 0.95), Color("#3a3a42"), 0.02)
		for x: float in [-0.44, 0.44]:
			for z: float in [-0.44, 0.44]:
				k.quader(Vector3(x, 0.1, z), Vector3(0.07, 2.05, 0.07), gelb, 0.01)
		k.quader(Vector3(0, 2.13, 0), Vector3(1.0, 0.24, 1.0), gelb, 0.05)
		k.quader(Vector3(0, 0.1, 0.44), Vector3(0.85, 2.03, 0.03), gelb.darkened(0.15))
		for s: float in [-1.0, 1.0]:
			k.quader(Vector3(s * 0.44, 0.1, 0), Vector3(0.03, 0.42, 0.82), gelb.darkened(0.1))
			k.quader(Vector3(s * 0.44, 1.16, 0), Vector3(0.03, 0.04, 0.82), gelb)
			# Was von den Scheiben übrig ist
			for i in 3:
				k.dreieck(Vector3(s * 0.44, 0.52, -0.38 + i * 0.27), Vector3(s * 0.44, 0.68 + 0.12 * (i % 2), -0.3 + i * 0.27), Vector3(s * 0.44, 0.52, -0.14 + i * 0.27), Color("#9ac0c8"))
				k.dreieck(Vector3(s * 0.44, 0.52, -0.14 + i * 0.27), Vector3(s * 0.44, 0.68 + 0.12 * (i % 2), -0.3 + i * 0.27), Vector3(s * 0.44, 0.52, -0.38 + i * 0.27), Color("#9ac0c8"))
		k.stoff = "hell"
		k.quader(Vector3(0, 2.1, 0), Vector3(0.6, 0.03, 0.6), Color("#d8e8c8"))
		k.stoff = "matt"
		k.belag = Kulisse.METALL
		k.quader(Vector3(0, 1.05, 0.34), Vector3(0.36, 0.56, 0.18), Color("#4a5058"), 0.02)
		for i in 9:
			k.quader(Vector3(-0.09 + (i % 3) * 0.06, 1.2 + (i / 3) * 0.06, 0.245), Vector3(0.04, 0.04, 0.02), Color("#c8ccd0"))
		# Der Hörer hängt
		k.rohr(Vector3(0.15, 1.36, 0.24), Vector3(0.24, 0.72, 0.12), 0.01, STAHL, 4)
		k.quader(Vector3(0.24, 0.52, 0.12), Vector3(0.05, 0.22, 0.05), Color("#22242a"), 0.02, 20.0)
		k.belag = -1
		for i in 8:
			k.flasche(Vector3(-0.3 + (i % 4) * 0.13, 0.1, -0.2 + (i / 4) * 0.16), 0.24, 0.035, [Color("#3f7a3c"), Color("#6a4220")][i % 2], Color("#d8cfb4"), 5))


## Querungshilfe mitten auf der Straße. Der hintere Poller hat verloren. Lang in z. 1,3 × 1,2 × 3 m
static func verkehrsinsel() -> Node3D:
	return _hole("verkehrsinsel", 206, func(k: Kulisse) -> void:
		k.belag = Kulisse.PUTZ
		for s: float in [-1.0, 1.0]:
			k.quader(Vector3(0, 0, s * 1.05), Vector3(1.2, 0.14, 0.95), Color("#8d8a88"), 0.05)
			k.matte(Vector3(0, 0.143, s * 1.05), Vector2(0.95, 0.7), Color("#6a6670"))
		k.belag = Kulisse.METALL
		for s: float in [-1.0, 1.0]:
			k.stelle(Vector3(0, 0.12, s * 1.05), 0.0, 0.0, 0.0 if s < 0.0 else -52.0)
			k.drehteil(Vector3.ZERO, [[0.0, 0.12], [0.05, 0.12], [0.06, 0.05], [0.95, 0.05]], Color("#c8c4bc"), 8)
			k.quader(Vector3(0, 0.55, 0), Vector3(0.36, 0.52, 0.05), Color("#2a62a8"), 0.02)
			for i in 3:
				k.quader(Vector3(-0.06 + i * 0.05, 0.67 + i * 0.06, -0.028), Vector3(0.07, 0.06, 0.006), Color("#ece6da"), 0.0)
			k.quader(Vector3(0, 0.3, 0), Vector3(0.12, 0.2, 0.12), Color("#e0b030"), 0.01)
		k.stelle(Vector3.ZERO)
		k.belag = -1
		k.becher(Vector3(0.3, 0.143, -0.8))
		k.dose(Vector3(-0.35, 0.143, 1.2), Color("#3a6a9a"), true, 0.7))


## Tischtennisplatte aus Beton, das Netz ist ein Brett. Gespielt wird mit Bechern. Lang in x. 2,4 × 0,95 × 1,3 m
static func tischtennis() -> Node3D:
	return _hole("tischtennis", 207, func(k: Kulisse) -> void:
		k.belag = Kulisse.PUTZ
		var beton := Color("#8a8a86")
		for s: float in [-0.75, 0.75]:
			k.quader(Vector3(s, 0, 0), Vector3(0.22, 0.68, 0.9), beton.darkened(0.2), 0.03)
		k.quader(Vector3(0, 0.68, 0), Vector3(2.4, 0.09, 1.3), Color("#4a7a68"), 0.02)
		for z: float in [-0.62, 0.0, 0.62]:
			k.quader(Vector3(0, 0.77, z), Vector3(2.36, 0.002, 0.02), Color("#d8d4c4"))
		for x: float in [-1.17, 1.17]:
			k.quader(Vector3(x, 0.77, 0), Vector3(0.025, 0.002, 1.26), Color("#d8d4c4"))
		k.belag = Kulisse.HOLZ
		k.quader(Vector3(0, 0.77, 0), Vector3(0.03, 0.15, 1.36), Color("#a8713a"), 0.0, 2.0)
		k.belag = Kulisse.LACK
		# Mit der Dose verziert
		k.stelle(Vector3(0, 0, 0.452))
		k.klecks(Vector2(-0.75, 0.36), Vector2(0.13, 0.16), 0.0, Color("#e84a9a"), 7)
		k.klecks(Vector2(0.75, 0.4), Vector2(0.14, 0.1), 0.0, Color("#3ac0b0"), 6)
		k.stelle(Vector3.ZERO)
		k.belag = -1
		for s: float in [-1.0, 1.0]:
			var n := 0
			for reihe in 3:
				for i in 3 - reihe:
					n += 1
					# Zwei hat schon jemand abgeräumt
					if s > 0.0 and n in [2, 6]:
						continue
					k.becher(Vector3(s * (1.02 - reihe * 0.09), 0.771, (i - (2 - reihe) / 2.0) * 0.105))
		k.becher(Vector3(0.45, 0.772, -0.4), Color("#c4262c"), true, 1.2)
		k.lache(Vector3(0.52, 0.773, -0.34), 0.13, Color("#7a5a24"))
		k.kugel(Vector3(-0.3, 0.79, 0.3), 0.02, Color("#f0ece0"), 6)
		k.flasche(Vector3(-0.5, 0.772, -0.48), 0.25, 0.034, Color("#3f5a2a")))


## Kugelgrill neben der Picknickdecke. Die Wurst war einmal eine. 2,2 × 0,9 × 1,6 m
static func kugelgrill() -> Node3D:
	return _hole("kugelgrill", 208, func(k: Kulisse) -> void:
		k.belag = Kulisse.METALL
		for i in 3:
			var w := TAU * i / 3.0
			k.rohr(Vector3(cos(w) * 0.3, 0, sin(w) * 0.3), Vector3(cos(w) * 0.14, 0.56, sin(w) * 0.14), 0.014, STAHL, 5)
		k.drehteil(Vector3(0, 0.5, 0), [[0.0, 0.08], [0.08, 0.22], [0.2, 0.3], [0.24, 0.31]], Color("#22242a"), 11)
		k.drehteil(Vector3(0, 0.745, 0), [[0.0, 0.29], [0.004, 0.29]], Color("#3a3230"), 11)
		k.stoff = "hell"
		for i in 5:
			k.quader(Vector3(cos(i * 1.3) * 0.13, 0.75, sin(i * 1.3) * 0.13), Vector3(0.07, 0.006, 0.05), Color("#ff6a1c"), 0.0, i * 40.0)
		k.stoff = "matt"
		for i in 7:
			k.rohr(Vector3(-0.27 + i * 0.09, 0.765, -sqrt(0.0841 - pow(-0.27 + i * 0.09, 2.0))), Vector3(-0.27 + i * 0.09, 0.765, sqrt(0.0841 - pow(-0.27 + i * 0.09, 2.0))), 0.005, STAHL, 3)
		k.belag = -1
		for i in 3:
			k.rohr(Vector3(-0.12 + i * 0.1, 0.785, -0.08), Vector3(-0.09 + i * 0.1, 0.785, 0.08), 0.02, Color("#2a1a14"), 5)
		# Deckel und Decke
		k.belag = Kulisse.METALL
		k.stelle(Vector3(0.42, 0.14, 0.42), 30.0, 0.0, 62.0)
		k.drehteil(Vector3.ZERO, [[0.0, 0.3], [0.12, 0.27], [0.2, 0.15], [0.23, 0.04]], Color("#2a2c34"), 11)
		k.stelle(Vector3.ZERO)
		k.belag = Kulisse.STOFF
		k.matte(Vector3(-1.4, 0.014, 0.1), Vector2(1.5, 1.5), Color("#a83a3a"), 12.0)
		for i in 4:
			for j in 4:
				if (i + j) % 2:
					k.matte(Vector3(-1.4, 0.017, 0.1) + Basis(Vector3.UP, deg_to_rad(12.0)) * Vector3(-0.5625 + i * 0.375, 0, -0.5625 + j * 0.375), Vector2(0.36, 0.36), Color("#e0d6c4"), 12.0)
		k.belag = -1
		k.gelage(Vector3(-1.4, 0.018, 0.1), Vector2(1.1, 1.0), 6))


## Leihroller, einer auf dem anderen. 1,9 × 0,85 × 1,7 m
static func leihroller() -> Node3D:
	return _hole("leihroller", 209, func(k: Kulisse) -> void:
		for r: Array in [[Vector3(-0.3, 0.12, 0.1), 15.0, 80.0, Color("#3ac06a")], [Vector3(0.35, 0.16, -0.1), 160.0, 76.0, Color("#e0582c")], [Vector3(0.0, 0.32, 0.25), 75.0, 70.0, Color("#3ac06a")], [Vector3(-0.1, 0.46, -0.35), -60.0, 66.0, Color("#d8d43a")]]:
			k.stelle(r[0], r[1], 0.0, r[2])
			k.belag = Kulisse.LACK
			k.quader(Vector3(0, 0.08, 0), Vector3(0.15, 0.05, 0.75), r[3], 0.02)
			k.quader(Vector3(0, 0.45, 0.4), Vector3(0.05, 0.3, 0.05), r[3])
			k.belag = Kulisse.METALL
			k.rohr(Vector3(0, 0.1, 0.42), Vector3(0, 1.0, 0.3), 0.025, Color("#3a3e46"), 6)
			k.rohr(Vector3(-0.22, 1.0, 0.3), Vector3(0.22, 1.0, 0.3), 0.018, Color("#26282e"), 6)
			k.belag = Kulisse.GUMMI
			for z: float in [-0.42, 0.46]:
				k.rohr(Vector3(-0.025, 0.1, z), Vector3(0.025, 0.1, z), 0.1, GUMMI, 9)
		k.stelle(Vector3.ZERO))


## Bollerwagen vom letzten Vatertag, das Fass ist leer. Deichsel bei -z. 0,75 × 0,95 × 1,7 m
static func bollerwagen() -> Node3D:
	return _hole("bollerwagen", 210, func(k: Kulisse) -> void:
		k.belag = Kulisse.HOLZ
		var holz := Color("#a8713a")
		k.quader(Vector3(0, 0.27, 0.1), Vector3(0.62, 0.04, 1.06), holz.darkened(0.2))
		for s: float in [-1.0, 1.0]:
			for i in 2:
				k.quader(Vector3(s * 0.31, 0.32 + i * 0.13, 0.1), Vector3(0.025, 0.11, 1.08), k.schwanke(holz, 0.12))
				k.quader(Vector3(0, 0.32 + i * 0.13, 0.1 + s * 0.53), Vector3(0.6, 0.11, 0.025), k.schwanke(holz, 0.12))
			for z: float in [-0.25, 0.45]:
				k.belag = Kulisse.METALL
				k.rohr(Vector3(s * 0.33, 0.2, z), Vector3(s * 0.39, 0.2, z), 0.2, Color("#b8332c"), 10)
				k.belag = Kulisse.HOLZ
		k.belag = Kulisse.METALL
		k.rohr(Vector3(0, 0.25, -0.44), Vector3(0.08, 0.06, -1.1), 0.02, STAHL, 5)
		k.rohr(Vector3(-0.08, 0.06, -1.12), Vector3(0.24, 0.06, -1.08), 0.018, STAHL, 5)
		k.stelle(Vector3(0, 0.55, 0.3), 0.0, 90.0)
		k.drehteil(Vector3(0, -0.24, 0), [[0.0, 0.17], [0.04, 0.19], [0.24, 0.21], [0.44, 0.19], [0.48, 0.17]], Color("#9aa2ac"), 10)
		k.stelle(Vector3.ZERO)
		k.rohr(Vector3(0, 0.5, 0.54), Vector3(0, 0.5, 0.66), 0.018, Color("#c8a040"), 5)
		# Birkenzweig, wie es sich gehört
		k.belag = Kulisse.HOLZ
		k.rohr(Vector3(-0.27, 0.3, -0.35), Vector3(-0.34, 1.25, -0.42), 0.014, Color("#d8d4c8"), 5)
		k.belag = Kulisse.STANDARD
		for i in 24:
			var o := Vector3(-0.27, 0.3, -0.35).lerp(Vector3(-0.34, 1.25, -0.42), 0.3 + i * 0.03)
			var w := i * 2.4
			var r := Vector3(cos(w), 0.3, sin(w)) * 0.13
			var q := Vector3(-sin(w), 0, cos(w)) * 0.1
			for s: float in [-1.0, 1.0]:
				k.dreieck(o, o + r + q * s, o + r * 2.0, k.schwanke(Color("#7aa83e"), 0.25))
		k.belag = -1
		for i in 3:
			k.flasche(Vector3(-0.15 + i * 0.14, 0.31, -0.28), 0.25, 0.034, Color("#6a4220"), Color("#d8cfb4"), 5))


## Klappleiter vor der Fassade, der Eimer ist umgefallen und die Farbe hart. 1,5 × 1,9 × 1,3 m
static func malerleiter() -> Node3D:
	return _hole("malerleiter", 211, func(k: Kulisse) -> void:
		var lila := Color("#7a4aa8")
		k.belag = Kulisse.METALL
		for x: float in [-0.24, 0.24]:
			k.rohr(Vector3(x * 1.15, 0, -0.42), Vector3(x, 1.85, 0), 0.022, Color("#a8aeb6"), 5)
			k.rohr(Vector3(x * 1.15, 0, 0.42), Vector3(x, 1.85, 0), 0.022, Color("#a8aeb6"), 5)
		for i in 6:
			var t := (i + 1) / 7.0
			k.quader(Vector3(0, 1.85 * t, 0.42 * (1.0 - t)), Vector3(0.5, 0.03, 0.08), Color("#c8ccd0"))
		k.quader(Vector3(0, 1.84, 0), Vector3(0.52, 0.04, 0.24), Color("#c23a2c"), 0.01)
		k.belag = Kulisse.LACK
		k.drehteil(Vector3(0.05, 1.88, 0), [[0.0, 0.09], [0.16, 0.11]], Color("#d8d4c8"), 8)
		k.rohr(Vector3(0.1, 1.95, 0.02), Vector3(0.24, 2.2, 0.05), 0.014, Color("#a8713a"), 4)
		k.stelle(Vector3(0.75, 0.13, 0.35), 30.0, 0.0, 90.0)
		k.drehteil(Vector3.ZERO, [[0.0, 0.11], [0.26, 0.14]], Color("#d8d4c8"), 9)
		k.stelle(Vector3.ZERO)
		k.lache(Vector3(0.35, 0.008, 0.5), 0.36, lila, 11)
		k.lache(Vector3(-0.1, 0.009, 0.75), 0.13, lila, 7)
		for i in 6:
			k.matte(Vector3(0.1 - i * 0.06 + (i % 2) * 0.2, 0.0095, 0.95 + i * 0.34), Vector2(0.1, 0.24), lila.darkened(0.05 * i), 8.0))
