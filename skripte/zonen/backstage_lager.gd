class_name BackstageLager
extends BackstageRaum
## Lager mit Laufsteg, Laderampe und Aufgang zur Bühne.


static func _wort(name_: String, i := 0) -> String:
	return Texte.alle(name_)[i].replace(" / ", "\n")


static func lager(k: Kulisse) -> void:
	decke = 6.0
	var unten := Color("#4e4a3c")
	var wand := Color("#6a6450")
	streiche(k, "lager", unten, wand, 1.4, 0.8, Color("#2e2e2a"))
	for s: String in ["n", "s", "w", "o"]:
		var w := seite(k, "lager", s)
		# Stahlträger und nackte Ziegel dazwischen
		for f: Vector2 in w.frei:
			var x := f.x + 0.4
			while x < f.y - 0.2:
				k.quader(Vector3(x, 0, 0.07), Vector3(0.18, w.hoch, 0.14), Color("#565c66"), 0.01)
				x += 3.1
		for i in 3:
			k.putzstelle(Vector2(k.zufall.randf_range(w.a + 1.4, w.e - 1.4), k.zufall.randf_range(3.7, 5.2)), Vector2(k.zufall.randf_range(0.9, 1.9), 0.8), wand, ROST)
	_nordwand(k)
	_suedwand(k)
	seite(k, "lager", "w")
	_schaltkasten(k, -2.3, 1.5, true)
	_kabelrolle(k, Vector2(-3.3, 1.9), 0.3, Color("#c8601c"))
	_kabelrolle(k, Vector2(-4.0, 1.85), 0.27, Color("#22222a"))
	k.plakat(Vector2(-4.6, 3.4), Vector2(1.5, 2.1), Color("#2a2036"), Color("#e85aa0"), 0, 2)
	_ostwand(k)
	_stufen(k)
	_decke(k)
	_boden(k)
	_kram(k)


## Unter dem Laufsteg: Regale und die Hintertür zur Laderampe
static func _nordwand(k: Kulisse) -> void:
	seite(k, "lager", "n")
	_regal(k, 31.0, 33.4)
	_regal(k, 34.0, 36.4)
	k.plakat(Vector2(37.0, 4.6), Vector2(1.6, 2.0), Color("#c8b48a"), Color("#2a3a5a"), 5, 3)
	k.plakat(Vector2(33.4, 4.5), Vector2(1.4, 1.9), Color("#a8324a"), PAPIER, 2, -2)
	_warnschild(k, Vector2(38.0, 2.52))


static func _warnschild(k: Kulisse, m: Vector2) -> void:
	k.quader(Vector3(m.x, m.y - 0.08, 0.03), Vector3(1.4, 0.16, 0.03), GELB, 0.005)
	for i in 9:
		k.feld(Vector2(m.x - 0.64 + i * 0.16, m.y), Vector2(0.06, 0.16), 0.062, DUNKEL, 24)


## Kistenberg ZUGABE und Regale im Rücken der großen Stapel
static func _suedwand(k: Kulisse) -> void:
	seite(k, "lager", "s")
	_regal(k, -39.2, -36.8)
	_regal(k, -33.0, -31.9)
	_feuerloescher(k, -31.3)
	k.stelle(Vector3.ZERO)
	# 47 Kisten, alle unbenutzt: 15 unten, 14, 11 und 7 darüber
	var zahl := 0
	for reihe: Array in [[0.0, 5, 3], [0.42, 5, 3], [0.84, 4, 3], [1.26, 3, 2]]:
		for i in reihe[1]:
			for j in reihe[2]:
				if zahl >= 47:
					continue
				zahl += 1
				var o := Vector3(33.55 + i * 0.66 + reihe[0] * 0.35, reihe[0], 7.55 - j * 0.46)
				var dreh := k.zufall.randf_range(-5, 5)
				_holzkiste(k, o, Vector3(0.62, 0.41, 0.42), dreh, HOLZ.lightened(0.05))
				if j == reihe[2] - 1 or reihe[0] > 1.0:
					k.stelle(o, 180 + dreh)
					k.feld(Vector2(0, 0.21), Vector2(0.44, 0.14), 0.222, PAPIER.darkened(0.1))
					schreibe(k, _wort("wand.lager", 0), Vector2(0, 0.21), 0.09, Color("#a8242a"), 0, "titel", 0.4, 0.23)
				k.stelle(Vector3.ZERO)


## Aufgang zur Bühne: Vorhangspalt mit violettem Licht, davor die Schatten der Menge
static func _ostwand(k: Kulisse) -> void:
	seite(k, "lager", "o")
	var m := 2.5
	k.quader(Vector3(m - 1.28, 0.7, 0.08), Vector3(0.22, 2.9, 0.16), Color("#2e2e2a"), 0.02)
	k.quader(Vector3(m + 1.28, 0.7, 0.08), Vector3(0.22, 2.9, 0.16), Color("#2e2e2a"), 0.02)
	k.quader(Vector3(m, 3.6, 0.08), Vector3(2.78, 0.24, 0.16), Color("#2e2e2a"), 0.02)
	k.feld(Vector2(m, 2.15), Vector2(2.36, 2.9), 0.006, Color("#160c20"))
	_hell(k, func() -> void:
		for i in 9:
			k.feld(Vector2(m, 0.92 + i * 0.3), Vector2(2.3, 0.3), 0.012 + i * 0.0002, Color("#24103c").lerp(Color("#d88aff"), pow(i / 8.0, 1.4)))
		for i in 5:
			k.vieleck(PackedVector2Array([Vector2(m - 0.9 + i * 0.45, 3.55), Vector2(m - 0.98 + i * 0.36, 1.2), Vector2(m - 0.7 + i * 0.36, 1.2)]), 0.02, Color("#ffd8ff")))
	# Köpfe und Arme der Menge
	for i in 13:
		var x := m - 1.1 + i * 0.18
		var h := 1.18 + 0.16 * sin(i * 2.3)
		k.klecks(Vector2(x, h), Vector2(0.1, 0.12), 0.026, Color("#0e0716"), 9)
		k.feld(Vector2(x, 0.92), Vector2(0.24, 0.42), 0.0265, Color("#0e0716"))
		if i % 3 == 1:
			k.feld(Vector2(x + 0.1, h + 0.22), Vector2(0.045, 0.42), 0.027, Color("#0e0716"), -12)
			k.klecks(Vector2(x + 0.14, h + 0.45), Vector2(0.045, 0.05), 0.0275, Color("#0e0716"), 7)
	# Vorhang, halb aufgezogen
	k.belag = Kulisse.STOFF
	for s: float in [-1.0, 1.0]:
		for i in 5:
			k.rohr(Vector3(m + s * (1.14 - i * 0.12), 0.75, 0.12), Vector3(m + s * (1.12 - i * 0.07), 3.6, 0.12), 0.08, k.schwanke(Color("#7a1424"), 0.12), 6)
	k.belag = -1
	for s: float in [-1.0, 1.0]:
		for i in 9:
			k.feld(Vector2(m + s * 1.28, 0.85 + i * 0.32), Vector2(0.22, 0.16), 0.163, GELB if i % 2 else DUNKEL)
	# Schild aus Glühbirnen
	k.quader(Vector3(m, 3.95, 0.1), Vector3(3.1, 0.86, 0.12), Color("#3a1424"), 0.02)
	schreibe(k, Texte.alle("schild.flur")[2], Vector2(m, 4.38), 0.5, Color("#ffe08a"), 0, "titel", 2.7, 0.175)
	_hell(k, func() -> void:
		for i in 15:
			for y: float in [4.0, 4.76]:
				k.kugel(Vector3(m - 1.47 + i * 0.21, y, 0.19), 0.032, Color("#ffe6a0"), 6)
		k.kasten(Vector3(m, 3.58, 0.17), Vector3(2.3, 0.03, 0.02), Color("#ffb0ff")))
	# Rest der Wand: Boxenturm in der Ecke und Lastentafel
	schreibe(k, _wort("wand.lager", 1), Vector2(-2.7, 3.5), 0.17, GELB, 0, "titel", 3.0)
	k.plakat(Vector2(-4.4, 1.7), Vector2(0.8, 1.1), Color("#2a2036"), GELB, 4, 4)
	_zettel(k, Vector2(-3.0, 1.75), Vector2(0.3, 0.42), -6)
	_zettel(k, Vector2(-2.6, 1.7), Vector2(0.3, 0.42), 7)
	_feuerloescher(k, -0.1)


## Drei breite Stufen mit Riffelblech und Warnkante, dazu Geländer
static func _stufen(k: Kulisse) -> void:
	k.stelle(Vector3(0, 0, 2.5))
	for i in 3:
		var x := 40.55 + i * 0.5
		var h := 0.25 * (i + 1)
		k.quader(Vector3(x, 0, 0), Vector3(0.5, h - 0.012, 3.0), Color("#57524a"))
		k.quader(Vector3(x, h - 0.012, 0), Vector3(0.5, 0.012, 3.0), Color("#7a7468"))
		for j in 25:
			k.kasten(Vector3(x - 0.255, h - 0.035, -1.44 + j * 0.12), Vector3(0.012, 0.07, 0.11), GELB if j % 2 else DUNKEL)
		for j in 15:
			k.kasten(Vector3(x + 0.04, h + 0.003, -1.3 + j * 0.186), Vector3(0.2, 0.006, 0.03), STAHL.darkened(0.15), Basis(Vector3.UP, 0.6 if j % 2 else -0.6))
	for s: float in [-1.52, 1.52]:
		for p: Vector2 in [Vector2(40.36, 0.0), Vector2(41.7, 0.75)]:
			k.rohr(Vector3(p.x, p.y, s), Vector3(p.x, p.y + 0.95, s), 0.024, GELB, 7)
		k.rohr(Vector3(40.36, 0.95, s), Vector3(41.7, 1.7, s), 0.027, GELB, 7)
		k.rohr(Vector3(40.36, 0.5, s), Vector3(41.7, 1.25, s), 0.018, GELB, 6)
	k.stelle(Vector3.ZERO)
	_warnband(k, Vector3(39.9, 0.014, 1.0), Vector3(39.9, 0.014, 4.0), 0.12)


static func _decke(k: Kulisse) -> void:
	k.stelle(Vector3.ZERO)
	for z: float in [-4.6, -0.9, 2.8]:
		k.traverse(Vector3(29.3, 5.45, z), Vector3(41.7, 5.45, z), 0.34)
		for i in 5:
			var x := 30.8 + i * 2.35
			k.scheinwerfer(Vector3(x, 5.05, z), Vector3(35.5, 0, z * 0.2 - 1.0), [Color("#8a6a30"), Color("#5a2a7a"), Color("#8a6a30"), Color("#2a5a6a"), Color("#8a7a50")][i], 1.1)
	for x: float in [32.6, 38.4]:
		k.traverse(Vector3(x, 5.75, -7.7), Vector3(x, 5.75, 7.7), 0.26)
	_kabelbuendel(k, Vector3(29.3, 5.75, -2.2), Vector3(41.7, 5.75, -2.2))
	_rohrzug(k, Vector3(29.3, 5.6, 6.9), Vector3(41.7, 5.6, 6.9), 0.16, Color("#878e96"))
	_rohrzug(k, Vector3(29.3, 5.5, 4.6), Vector3(41.7, 5.5, 4.6), 0.09, ROHR)
	for p: Array in [[31.2, 5.0], [36.2, 5.0], [39.4, 5.0], [31.6, -5.6], [36.4, -5.6]]:
		_neonroehre(k, Vector3(p[0], 4.7, p[1]), Vector3(p[0] + 1.6, 4.7, p[1]), Color("#ffeeb8"))
		for d: float in [0.2, 1.4]:
			k.rohr(Vector3(p[0] + d, 4.76, p[1]), Vector3(p[0] + d, 6.0, p[1]), 0.008, DUNKEL, 4)


static func _boden(k: Kulisse) -> void:
	k.stelle(Vector3.ZERO)
	for i in 5:
		k.matte(Vector3(31.0 + i * 2.3, 0.002, 0), Vector2(0.02, 15.7), Color("#302e2c"))
	for z: float in [-4.6, -1.4, 1.8, 5.0]:
		k.matte(Vector3(35.5, 0.003, z), Vector2(12.7, 0.02), Color("#302e2c"))
	_boden_dreck(k, Rect2(30.8, -6.0, 9.4, 9.6), 24, 30)
	k.stelle(Vector3.ZERO)
	for p: Array in [[Vector3(37.0, 0.009, -0.6), 0.5], [Vector3(32.0, 0.009, 2.5), 0.3], [Vector3(34.6, 0.009, -4.4), 0.36], [Vector3(39.4, 0.009, -3.8), 0.24]]:
		k.lache(p[0], p[1], Color("#1a181a"))
		k.lache(p[0] + Vector3(0.05, 0.004, 0.03), p[1] * 0.5, Color("#2a2438"))
	# Umriss der Bühne in Originalgröße auf dem Boden, damit niemand daneben singt
	for p: Array in [[Vector2(31.6, -4.4), Vector2(39.2, -4.4)], [Vector2(39.2, -4.4), Vector2(39.2, 3.0)], [Vector2(39.2, 3.0), Vector2(31.6, 3.0)], [Vector2(31.6, 3.0), Vector2(31.6, -4.4)]]:
		leitlinie(k, [p[0], p[1]], Color("#c8c0a8"), 0.013, 0.07)
	for p: Array in [[Vector2(35.4, -0.7), Color("#c4262c")], [Vector2(33.2, 0.8), GELB], [Vector2(37.6, 0.8), GELB]]:
		for d: float in [45.0, -45.0]:
			k.matte(Vector3(p[0].x, 0.016 + d * 0.00002, p[0].y), Vector2(0.55, 0.08), p[1], d)
	for z: float in [-1.0, 1.0]:
		_warnband(k, Vector3(29.3, 0.015, z), Vector3(31.0, 0.015, z))
	for x: float in [37.2, 38.8]:
		_warnband(k, Vector3(x, 0.015, -7.8), Vector3(x, 0.015, -6.6))
	for i in 3:
		var v := Vector3(29.2, 0.022, 4.0 - i * 0.07)
		for p: Vector3 in [Vector3(31.2, 0.022, 4.15 - i * 0.07), Vector3(35.4, 0.022, 3.7 - i * 0.06), Vector3(39.6, 0.022, 4.2 - i * 0.07), Vector3(41.7, 0.022, 4.3 - i * 0.07)]:
			k.rohr(v, p, 0.018, [DUNKEL, Color("#c8601c"), Color("#24406a")][i], 4)
			v = p
	k.muell(Rect2(30.8, -6.3, 9.4, 0.7), 14)
	k.muell(Rect2(31.0, 3.4, 8.6, 0.7), 18)
	_kippen(k, Rect2(30.8, -6.0, 9.4, 9.6), 70)


## Was an den Rändern steht: Sackkarre, Fässer, Boxenturm unter dem Steg
static func _kram(k: Kulisse) -> void:
	k.stelle(Vector3.ZERO)
	for p: Array in [[41.45, 0.0, 0.35], [41.45, 0.0, -0.15], [36.75, 0.0, -7.55], [29.5, 0.0, 5.4], [29.5, 0.62, 5.4], [29.5, 0.0, 4.88]]:
		_fass(k, Vector3(p[0], p[1], p[2]), 0.23, 0.62, Color("#8a8f98") if p[2] > 0 else Color("#6a5a48"))
	for p: Array in [[39.3, -7.6, 4], [39.75, -7.6, 3], [31.0, 5.0, 3]]:
		for i in p[2]:
			_bierkiste(k, Vector3(p[0], i * 0.275, p[1]), i == p[2] - 1, [Color("#7a3430"), Color("#345a3a")][i % 2])
	k.stelle(Vector3(39.75, 0, 3.75), 200)
	_sackkarre(k)
	k.stelle(Vector3.ZERO)


## Gitterrost, Geländer und Stützen des Laufstegs samt beider Treppen
static func laufsteg(k: Kulisse) -> void:
	k.stelle(Vector3.ZERO)
	k.belag = Kulisse.METALL
	var stahl := Color("#6a7078")
	for i in 118:
		k.kasten(Vector3(29.2 + i * 0.1085, 2.812, -7.2), Vector3(0.04, 0.012, 1.56), stahl)
	for z: float in [-7.9, -7.2, -6.46]:
		k.kasten(Vector3(35.5, 2.7, z), Vector3(12.7, 0.2, 0.07), stahl.darkened(0.2))
	for x: float in [31.0, 33.7, 36.6, 40.0]:
		k.quader(Vector3(x, 0, -6.52), Vector3(0.12, 2.6, 0.12), Color("#565c66"), 0.01)
		k.rohr(Vector3(x, 2.1, -6.52), Vector3(x + 0.5, 2.6, -6.52), 0.03, Color("#565c66"), 5)
		k.rohr(Vector3(x, 2.1, -6.52), Vector3(x - 0.5, 2.6, -6.52), 0.03, Color("#565c66"), 5)
	var gelb := GELB.darkened(0.1)
	for y: float in [3.35, 3.85]:
		k.rohr(Vector3(30.65, y, -6.43), Vector3(40.35, y, -6.43), 0.026, gelb, 7)
	k.kasten(Vector3(35.5, 2.88, -6.43), Vector3(9.7, 0.12, 0.02), gelb.darkened(0.3))
	for i in 9:
		k.rohr(Vector3(30.65 + i * 1.2125, 2.8, -6.43), Vector3(30.65 + i * 1.2125, 3.85, -6.43), 0.024, gelb, 6)
	# Treppen: Wangen, Kanten und Geländer auf der Raumseite
	for s: Array in [[29.88, 30.65], [41.12, 40.35]]:
		for x: float in [s[0] - 0.72, s[0] + 0.72]:
			k.viereck(Vector3(x, 0.0, -1.5), Vector3(x, 0.24, -1.5), Vector3(x, 2.86, -6.4), Vector3(x, 2.56, -6.4), stahl.darkened(0.25))
			k.viereck(Vector3(x, 2.56, -6.4), Vector3(x, 2.86, -6.4), Vector3(x, 0.24, -1.5), Vector3(x, 0.0, -1.5), stahl.darkened(0.25))
		for i in 16:
			var y := 2.8 * (i + 1.0) / 16.0
			var z := -1.6 - 4.8 * i / 16.0
			k.kasten(Vector3(s[0], y - 0.03, z - 0.01), Vector3(1.42, 0.06, 0.02), gelb if i in [0, 15] else Color("#8a9098"))
		for y: float in [0.5, 0.95]:
			k.rohr(Vector3(s[1], y, -1.65), Vector3(s[1], y + 2.8, -6.43), 0.024, gelb, 7)
		for i in 6:
			var t := i / 5.0
			k.rohr(Vector3(s[1], 2.8 * t, lerpf(-1.65, -6.43, t)), Vector3(s[1], 2.8 * t + 0.95, lerpf(-1.65, -6.43, t)), 0.02, gelb, 6)
	k.belag = -1
	# Ausguck: Klappstuhl, Fernglas am Faden, leere Flaschen
	k.stelle(Vector3(41.2, 2.815, -7.35), -60)
	for x: float in [-0.22, 0.22]:
		k.rohr(Vector3(x, 0, 0.2), Vector3(x, 0.85, -0.24), 0.014, STAHL, 6)
		k.rohr(Vector3(x, 0, -0.22), Vector3(x, 0.45, 0.2), 0.014, STAHL, 6)
	k.quader(Vector3(0, 0.43, 0), Vector3(0.46, 0.03, 0.42), Color("#c4262c"), 0.01)
	k.quader(Vector3(0, 0.62, -0.18), Vector3(0.46, 0.24, 0.02), Color("#c4262c"), 0.005)
	k.stelle(Vector3.ZERO)
	for i in 5:
		k.flasche(Vector3(40.5 + i * 0.11, 2.82, -7.8 + 0.05 * (i % 2)), 0.25, 0.034, [Color("#3f5a2a"), Color("#5a3018")][i % 2])
	_kippen_oben(k)


static func _kippen_oben(k: Kulisse) -> void:
	k.stelle(Vector3(0, 2.815, 0))
	_kippen(k, Rect2(40.4, -7.8, 1.3, 1.2), 26)
	k.stelle(Vector3.ZERO)


## Fernglas auf dem Geländer, Ursprung am Fuß
static func fernglas(k: Kulisse) -> void:
	k.belag = Kulisse.METALL
	k.rohr(Vector3.ZERO, Vector3(0, 0.12, 0), 0.02, STAHL, 6)
	for x: float in [-0.055, 0.055]:
		k.drehteil(Vector3(x, 0.17, -0.12), [[0.0, 0.05], [0.1, 0.045], [0.14, 0.032], [0.24, 0.03]], DUNKEL, 9, Basis(Vector3.RIGHT, PI / 2.0))
	k.quader(Vector3(0, 0.15, -0.02), Vector3(0.08, 0.04, 0.08), GOLD, 0.01)
	k.belag = -1


## Laderampe: Im Tor steht ein beladener Laster, dahinter geht es nicht weiter
static func rampe(k: Kulisse) -> void:
	decke = 3.5
	streiche(k, "rampe", Color("#2c2a2c"), Color("#3c3a3c"), 1.0, 0.6)
	seite(k, "rampe", "n")
	k.quader(Vector3(38, 0, 0.03), Vector3(3.0, 3.1, 0.06), Color("#1a1c22"))
	# Ladefläche mit offenen Türen, drinnen alles bis unter das Dach voll
	for s: float in [-1.0, 1.0]:
		k.quader(Vector3(38 + s * 1.28, 0.35, 0.12), Vector3(0.14, 2.6, 0.2), Color("#b8b4a8"), 0.01)
		k.quader(Vector3(38 + s * 1.42, 0.4, 0.42), Vector3(0.06, 2.5, 0.66), Color("#c8c4b8"), 0.01, s * 12)
		_hell(k, func() -> void: k.kasten(Vector3(38 + s * 1.2, 0.26, 0.2), Vector3(0.2, 0.1, 0.04), Color("#d82020")))
	k.quader(Vector3(38, 2.9, 0.12), Vector3(2.7, 0.14, 0.2), Color("#b8b4a8"), 0.01)
	k.quader(Vector3(38, 0.24, 0.16), Vector3(2.7, 0.14, 0.26), Color("#5a5e66"), 0.01)
	k.lage = k.lage * Transform3D(Basis.IDENTITY, Vector3(38, 0.38, 0.28))
	var war := k.lage
	for i in 4:
		for j in 4:
			k.lage = war
			var o := Vector3(-0.9 + i * 0.6, j * 0.6, 0)
			if (i + j) % 3 == 0:
				k.box(o, Vector3(0.56, 0.58, 0.3), Color("#2a2832"), Color("#8a6a2a"), 1)
			elif (i + j) % 3 == 1:
				_holzkiste(k, o, Vector3(0.56, 0.58, 0.3))
			else:
				k.quader(o, Vector3(0.56, 0.58, 0.3), CASE, 0.02)
				k.kasten(o + Vector3(0, 0.29, 0.155), Vector3(0.12, 0.06, 0.02), STAHL)
	seite(k, "rampe", "w")
	_schaltkasten(k, 9.4, 1.4)
	k.stelle(Vector3.ZERO)
	_holzkiste(k, Vector3(39.4, 0, -8.7), Vector3(0.62, 0.55, 0.55), 6)
	_fass(k, Vector3(36.6, 0, -8.6))
	_boden_dreck(k, Rect2(36.3, -10.6, 3.4, 2.2), 6, 8)
	k.stelle(Vector3.ZERO)
	_kippen(k, Rect2(36.3, -10.4, 3.4, 2.0), 40)
	_hell(k, func() -> void: k.kasten(Vector3(38, 3.2, -8.4), Vector3(0.7, 0.06, 0.12), Color("#ff9a50")))


## Loser Scheinwerfer am Geländer, Ursprung unten, leuchtet nach -z
static func strahler(k: Kulisse) -> void:
	k.belag = Kulisse.METALL
	k.rohr(Vector3(0, 0, 0), Vector3(0, 0.55, 0), 0.025, STAHL, 6)
	k.quader(Vector3.ZERO, Vector3(0.44, 0.04, 0.44), DUNKEL, 0.01)
	k.belag = -1
	k.scheinwerfer(Vector3(0, 0.8, 0), Vector3(0, 0.3, 1.4), Color("#ffe0a0"), 1.7)


static func strahler_kaputt(k: Kulisse) -> void:
	k.scheinwerfer(Vector3(0, 0.2, 0), Vector3(1.0, 0.05, 0.4), Color("#3a3428"), 1.7)
	for i in 30:
		var w := k.zufall.randf() * TAU
		var r := k.zufall.randf_range(0.3, 1.2)
		k.matte(Vector3(cos(w) * r, 0.02, sin(w) * r), Vector2(0.06, 0.03), Color("#c8d8e0"), k.zufall.randf_range(0, 180))
