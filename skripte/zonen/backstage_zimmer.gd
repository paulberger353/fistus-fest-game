class_name BackstageZimmer
extends BackstageRaum
## Zimmer im Backstage: VIP-Raum, Küche, Raucherkammer, Instrumentenkammer, Künstlerklo, Garderobe.


static func _wort(name_: String, i := 0) -> String:
	return Texte.alle(name_)[i].replace(" / ", "\n")


# --- VIP-Raum --------------------------------------------------------------------

static func vip(k: Kulisse) -> void:
	decke = 3.5
	var wand := Color("#5a2c46")
	for s: String in ["n", "s", "w", "o"]:
		var w := seite(k, "vip", s)
		k.aus(Kulisse.PUTZ, func() -> void: anstrich(k, w, 0.0, w.hoch, wand))
		for f: Vector2 in w.frei:
			_streifen(k, f.x, f.y, 1.72, wand)
			_polster(k, f.x, f.y, 1.65, Color("#6a2040"))
		zargen(k, w, GOLD.darkened(0.3))
	# Nordwand hinter dem Podest: Neon und seine drei Kunden, alle drei sind er
	seite(k, "vip", "n")
	k.quader(Vector3(6.6, 1.95, 0.02), Vector3(1.9, 1.15, 0.015), Color("#22121e"), 0.005)
	_neon_glas(k, Vector2(6.45, 2.45))
	for i in 3:
		var x := 2.75 + i * 0.95
		_kunde(k, Vector2(x, 2.45), i)
		k.quader(Vector3(x, 1.86, 0.02), Vector3(0.62, 0.14, 0.02), GOLD.darkened(0.2), 0.005)
		schreibe(k, _wort("wand.vip", i), Vector2(x, 1.93), 0.07, DUNKEL, 0, "maschine", 0.56, 0.032)
	_bild(k, Vector2(8.3, 2.4), Vector2(0.6, 0.8), Color("#2a3a5a"), -4)
	seite(k, "vip", "o")
	_bild(k, Vector2(-9.1, 2.3), Vector2(0.7, 0.9), Color("#5a2a30"), 3)
	_plakat(k, Vector2(-7.8, 2.4), Vector2(0.8, 1.1), Color("#e8dcc0"), Color("#a8245a"), 4, -2)
	_bild(k, Vector2(-6.7, 2.3), Vector2(0.55, 0.45), Color("#2a3a5a"), -6)
	_bild(k, Vector2(-3.4, 2.3), Vector2(0.45, 0.6), Color("#4a2a5a"), 5)
	_anrichte(k, -4.8)
	seite(k, "vip", "w")
	_plakat(k, Vector2(4.2, 2.45), Vector2(0.7, 0.95), Color("#2a2036"), GELB, 2, -5)
	_bild(k, Vector2(5.4, 2.65), Vector2(0.6, 0.75), Color("#4a2a5a"), 3)
	_bild(k, Vector2(7.7, 2.65), Vector2(0.75, 0.95), Color("#2a3a5a"), -4)
	_bild(k, Vector2(8.9, 2.5), Vector2(0.5, 0.6), Color("#5a2a30"), 6)
	seite(k, "vip", "s")
	_bild(k, Vector2(-9.8, 2.35), Vector2(0.8, 1.0), Color("#5a2a30"), 2)
	k.quader(Vector3(-8.35, 1.85, 0.02), Vector3(1.15, 1.1, 0.015), Color("#22121e"), 0.005)
	_neon_herz(k, Vector2(-8.35, 2.4))
	_vip_boden(k)
	# Bühne für einen, der nur redet: Podestkante mit Messing und Lichtern
	k.stelle(Vector3.ZERO)
	for i in 3:
		var x := 6.4 - i * 0.3333
		k.quader(Vector3(x - 0.02, 0.2 * i + 0.19, -6.5), Vector3(0.05, 0.02, 6.65), GOLD, 0.006)
		_hell(k, func() -> void: k.kasten(Vector3(x + 0.004, 0.2 * i + 0.15, -6.5), Vector3(0.012, 0.025, 6.6), Color("#c02a78")))
	k.pflanze(Vector3(2.5, 0.6, -9.5), 1.25, GOLD.darkened(0.3))
	k.pflanze(Vector3(10.5, 0, -3.45), 0.95)
	k.pflanze(Vector3(4.95, 0.6, -3.5), 0.8)
	k.pflanze(Vector3(10.6, 0, -9.6), 1.1, GOLD.darkened(0.3))
	for p: Array in [[Vector3(4.7, 0.62, -8.9), "#8a2a5a", 20], [Vector3(4.3, 0.62, -9.3), "#d8a830", -30], [Vector3(8.6, 0.02, -8.9), "#2f6a7a", 40], [Vector3(9.4, 0.02, -7.6), "#c0306a", -10], [Vector3(6.9, 0.02, -8.3), "#d8a830", 12]]:
		_kissen(k, p[0], Color(p[1]), p[2], 0.55)
	k.stelle(Vector3(2.75, 0.6, -5.0))
	_stehlampe(k)
	k.stelle(Vector3(2.8, 0.6, -8.05))
	_kuehler(k)
	# Sein Vortrag steht schräg neben dem Podest, damit ihn jeder sehen muss
	k.stelle(Vector3(7.5, 0, -9.3), 12)
	_flipchart(k)
	k.stelle(Vector3(7.7, 0, -5.4))
	_kronleuchter(k)
	# Karton mit 400 linken Socken hinter dem Podest
	k.stelle(Vector3(2.62, 0.6, -3.55))
	_karton(k, Vector3.ZERO, Vector3(0.62, 0.42, 0.5), 0, true)
	for i in 26:
		var w := k.zufall.randf() * TAU
		var o := Vector3(k.zufall.randf_range(-0.24, 0.24), 0.36 + i * 0.006, k.zufall.randf_range(-0.18, 0.18))
		k.rohr(o, o + Vector3(cos(w) * 0.12, 0.03, sin(w) * 0.12), 0.032, k.schwanke([Color("#3f7d5a"), Color("#d89c25"), Color("#c0306a"), Color("#3f78c0"), PAPIER][i % 5], 0.1), 5)
	k.stelle(Vector3(2.62, 0.6, -3.55), 0)
	schreibe(k, _wort("wand.vip", 3), Vector2(0, 0.2), 0.06, DUNKEL, 0, "maschine", 0.5, 0.262)
	# Decke: Balken und Lichterketten
	k.stelle(Vector3.ZERO)
	for x: float in [3.4, 5.6, 7.8, 10.0]:
		k.kasten(Vector3(x, 3.44, -6.5), Vector3(0.14, 0.12, 6.7), Color("#321a28"))
	for z: float in [-9.4, -6.6, -3.6]:
		var x := 2.2
		while x < 10.7:
			k.lichterkette(Vector3(x, 3.38, z), Vector3(x + 1.25, 3.38, z), 0.2, [Color("#ff5fb0"), Color("#ffd24a"), Color("#ff8a5a")], 0.23)
			x += 1.25


static func _neon_glas(k: Kulisse, m: Vector2) -> void:
	var rosa := Color("#ff4fa8")
	var blau := Color("#4fe0ff")
	_hell(k, func() -> void:
		# Schiefes Cocktailglas und Stern
		for p: Array in [[Vector2(-0.5, 0.45), Vector2(0.4, 0.45)], [Vector2(-0.5, 0.45), Vector2(-0.05, 0.0)], [Vector2(0.4, 0.45), Vector2(-0.05, 0.0)], [Vector2(-0.05, 0.0), Vector2(-0.05, -0.32)], [Vector2(-0.3, -0.34), Vector2(0.2, -0.34)]]:
			k.rohr(Vector3(m.x + p[0].x, m.y + p[0].y, 0.07), Vector3(m.x + p[1].x, m.y + p[1].y, 0.07), 0.022, rosa, 6)
		k.rohr(Vector3(m.x - 0.3, m.y + 0.26, 0.07), Vector3(m.x + 0.2, m.y + 0.26, 0.07), 0.016, blau, 6)
		k.rohr(Vector3(m.x + 0.1, m.y + 0.2, 0.08), Vector3(m.x + 0.5, m.y + 0.6, 0.08), 0.012, blau, 6)
		var vorher := Vector2.ZERO
		for i in 11:
			var p := m + Vector2(0.78, 0.05) + Vector2.from_angle(TAU * i / 10.0 + PI / 2.0) * (0.24 if i % 2 == 0 else 0.1)
			if i > 0:
				k.rohr(Vector3(vorher.x, vorher.y, 0.07), Vector3(p.x, p.y, 0.07), 0.016, Color("#ffd24a"), 5)
			vorher = p)


static func _neon_herz(k: Kulisse, m: Vector2) -> void:
	_hell(k, func() -> void:
		var herz := PackedVector2Array([Vector2(0, -0.34), Vector2(-0.3, -0.04), Vector2(-0.38, 0.14), Vector2(-0.3, 0.3), Vector2(-0.14, 0.32), Vector2(0, 0.18), Vector2(0.14, 0.32), Vector2(0.3, 0.3), Vector2(0.38, 0.14), Vector2(0.3, -0.04), Vector2(0, -0.34)])
		for i in herz.size() - 1:
			k.rohr(Vector3(m.x + herz[i].x, m.y + herz[i].y, 0.07), Vector3(m.x + herz[i + 1].x, m.y + herz[i + 1].y, 0.07), 0.024, Color("#ffb0dc"), 6)
		k.rohr(Vector3(m.x - 0.45, m.y - 0.34, 0.08), Vector3(m.x + 0.45, m.y + 0.36, 0.08), 0.014, Color("#8ff0ff"), 6))


## Till als Kunde seiner selbst: ohne alles, mit Schnauzer, mit Sonnenbrille und Hut
static func _kunde(k: Kulisse, c: Vector2, i: int) -> void:
	k.rahmen(c, Vector2(0.62, 0.84), GOLD, [Color("#2a3a5a"), Color("#5a2a30"), Color("#2f5a4a")][i], [-2.0, 3.0, -1.0][i])
	var haut := Color("#e8b898")
	var haar := Color("#2d2018")
	k.vieleck(PackedVector2Array([c + Vector2(-0.24, -0.38), c + Vector2(-0.15, -0.15), c + Vector2(0.15, -0.15), c + Vector2(0.24, -0.38)]), 0.022, Color("#f2efe8"))
	k.vieleck(PackedVector2Array([c + Vector2(-0.05, -0.15), c + Vector2(0, -0.36), c + Vector2(0.05, -0.15)]), 0.026, Color("#2a2a34"))
	k.vieleck(PackedVector2Array([c + Vector2(-0.14, 0.02), c + Vector2(-0.17, 0.24), c + Vector2(0, 0.31), c + Vector2(0.17, 0.24), c + Vector2(0.14, 0.02)]), 0.029, haar)
	k.vieleck(PackedVector2Array([c + Vector2(-0.11, -0.05), c + Vector2(-0.12, 0.17), c + Vector2(0.12, 0.17), c + Vector2(0.11, -0.05), c + Vector2(0, -0.14)]), 0.036, haut)
	for s: float in [-1.0, 1.0]:
		k.feld(c + Vector2(s * 0.05, 0.08), Vector2(0.035, 0.02), 0.043, DUNKEL)
	k.feld(c + Vector2(0, -0.06), Vector2(0.08, 0.014), 0.043, Color("#8a4038"))
	if i == 1:
		k.feld(c + Vector2(0, -0.02), Vector2(0.15, 0.035), 0.046, haar)
	if i == 2:
		k.feld(c + Vector2(0, 0.08), Vector2(0.2, 0.05), 0.046, DUNKEL)
		k.feld(c + Vector2(0, 0.19), Vector2(0.36, 0.035), 0.046, Color("#c4262c"))
		k.feld(c + Vector2(0, 0.26), Vector2(0.2, 0.12), 0.046, Color("#c4262c"))


## Anrichte an der Ostwand, 2,4 m breit, mit Flaschenregal darüber
static func _anrichte(k: Kulisse, m: float) -> void:
	k.quader(Vector3(m, 0.14, 0.5), Vector3(2.3, 0.88, 0.94), Color("#3a2418"), 0.02)
	k.quader(Vector3(m, 1.02, 0.51), Vector3(2.4, 0.06, 1.0), Color("#5a3a24"), 0.012)
	for i in 4:
		var x := m - 0.84 + i * 0.56
		k.quader(Vector3(x, 0.22, 0.975), Vector3(0.5, 0.7, 0.015), Color("#4a3020"), 0.006)
		k.kugel(Vector3(x + 0.16, 0.6, 0.99), 0.02, GOLD, 6)
		k.walze(Vector3(x, 0, 0.88), 0.025, 0.14, GOLD.darkened(0.3), 6)
	k.gelage(Vector3(m, 1.08, 0.5), Vector2(2.2, 0.8), 26)
	for y: float in [1.75, 2.2]:
		k.quader(Vector3(m, y, 0.12), Vector3(2.0, 0.035, 0.24), Color("#3a2418"))
		for i in 13:
			k.flasche(Vector3(m - 0.9 + i * 0.15, y + 0.035, 0.12), k.zufall.randf_range(0.2, 0.34), 0.042, [Color("#3f5a2a"), Color("#5a3018"), Color("#2a5a6a"), Color("#8a2a3a")][k.zufall.randi() % 4], PAPIER, 7)
	_hell(k, func() -> void: k.kasten(Vector3(m, 2.18, 0.05), Vector3(1.9, 0.02, 0.02), Color("#ff9a50")))


static func _vip_boden(k: Kulisse) -> void:
	k.stelle(Vector3.ZERO)
	var t := Color("#4a2844")
	k.matte(Vector3(8.6, 0.006, -6.3), Vector2(4.2, 6.2), GOLD.darkened(0.35))
	k.matte(Vector3(8.6, 0.011, -6.3), Vector2(4.0, 6.0), Color("#2a1428"))
	for i in 9:
		for j in 14:
			var m := Vector3(8.6 - 1.8 + i * 0.45, 0.016, -6.3 - 2.9 + j * 0.446)
			k.matte(m, Vector2(0.43, 0.43), k.schwanke(t.lightened(0.07) if (i + j) % 2 else t, 0.05))
			if (i + j) % 2 == 0:
				k.matte(m + Vector3(0, 0.005, 0), Vector2(0.14, 0.14), Color("#8a3a60"), 45)
	k.matte(Vector3(3.7, 0.606, -6.5), Vector2(2.9, 4.4), Color("#6a2438"))
	k.matte(Vector3(3.7, 0.611, -6.5), Vector2(2.7, 4.2), Color("#3a1c34"))
	for i in 7:
		k.matte(Vector3(3.7, 0.615, -8.3 + i * 0.6), Vector2(2.5, 0.05), GOLD.darkened(0.2))
	k.muell(Rect2(6.7, -9.6, 4.0, 6.2), 26, 0.022, [Rect2(6.7, -7.4, 2.2, 1.6), Rect2(9.7, -6.2, 1.3, 2.8), Rect2(8.9, -10, 1.4, 1.4)])
	k.muell(Rect2(2.4, -9.6, 2.7, 6.2), 16, 0.62, [Rect2(2.2, -7.8, 2.2, 2.6)])


# --- Küche -----------------------------------------------------------------------

static func kueche(k: Kulisse) -> void:
	decke = 3.2
	var kachel := Color("#d8d2b8")
	var wand := Color("#8a8a6a")
	for s: String in ["n", "s", "w", "o"]:
		var w := seite(k, "kueche", s)
		k.aus(Kulisse.PUTZ, func() -> void: anstrich(k, w, 1.9, w.hoch, wand))
		k.aus(Kulisse.LACK, func() -> void:
			anstrich(k, w, 0.0, 1.9, Color("#8f8a74"))
			for f: Vector2 in w.frei:
				_kacheln(k, Vector2(f.x, 0.1), Vector2(f.y, 1.88), kachel, 0.2, 0.02)
			for t: Dictionary in w.tueren:
				if t.ab > 0.0:
					_kacheln(k, Vector2(t.m - t.breite / 2.0, 0.1), Vector2(t.m + t.breite / 2.0, t.ab), kachel, 0.2, 0.02))
		for f: Vector2 in w.frei:
			k.quader(Vector3((f.x + f.y) / 2.0, 1.88, 0.02), Vector3(f.y - f.x, 0.06, 0.04), Color("#3f6a62"), 0.01)
			for i in int((f.y - f.x) * 1.2):
				k.schliere(Vector2(k.zufall.randf_range(f.x + 0.1, f.y - 0.1), 3.15), k.zufall.randf_range(0.05, 0.2), k.zufall.randf_range(0.3, 1.0), 0.006, wand.darkened(0.25))
		zargen(k, w, Color("#6a6e70"))
	k.stelle(Vector3.ZERO)
	k.aus(Kulisse.LACK, func() -> void: _bodenkacheln(k, Rect2(1.15, 1.65, 9.7, 7.7), 0.012, Color("#a8a28c"), 0.5, Color("#6a7268"), 0.02))
	k.aus(Kulisse.NASS, func() -> void:
		for p: Array in [[2.3, 5.4, 0.6], [2.6, 6.0, 0.42], [2.2, 4.7, 0.35]]:
			k.lache(Vector3(p[0], 0.018, p[1]), p[2], Color("#5a6a6a")))
	_herdzeile(k)
	_kochinsel(k)
	_spuele(k)
	_buffet(k)
	# Regal und Kühlschrank an der Ostwand, dazwischen die Durchreiche in die Garderobe
	seite(k, "kueche", "o")
	_regal(k, 5.35, 6.65)
	k.quader(Vector3(8.65, 0.05, 0.36), Vector3(0.95, 1.95, 0.7), Color("#b8bcbc"), 0.03)
	k.kasten(Vector3(8.65, 1.25, 0.715), Vector3(0.93, 0.015, 0.012), DUNKEL)
	k.rohr(Vector3(8.28, 0.75, 0.75), Vector3(8.28, 1.15, 0.75), 0.016, STAHL)
	k.rohr(Vector3(8.28, 1.35, 0.75), Vector3(8.28, 1.7, 0.75), 0.016, STAHL)
	zettel_mit(k, _wort("wand.kueche", 1), Vector2(8.75, 1.55), Vector2(0.4, 0.26), 4, Color("#e8e0a0"))
	k.lage = k.lage * Transform3D(Basis.IDENTITY, Vector3(0, 0, 0.71))
	schreibe(k, _wort("wand.kueche", 1).split("\n")[0], Vector2(8.75, 1.62), 0.07, DUNKEL, 4, "blase", 0.36, 0.03)
	seite(k, "kueche", "o")
	k.quader(Vector3(7.5, 1.02, 0.12), Vector3(1.6, 0.05, 0.6), STAHL, 0.01)
	k.quader(Vector3(7.5, 1.95, 0.02), Vector3(1.6, 0.08, 0.1), STAHL, 0.01)
	for i in 4:
		k.teller(Vector3(7.05 + i * 0.3, 1.07, 0.2), 0.12)
	k.walze(Vector3(7.95, 1.07, 0.32), 0.035, 0.06, GOLD, 9, 0.012)
	# Karte über der Tür zur Kreuzung, für heute Abend
	k.feld(Vector2(3.2, 2.62), Vector2(1.5, 0.66), 0.02, Color("#22302a"))
	k.rahmen(Vector2(3.2, 2.62), Vector2(1.5, 0.66), HOLZ, Color("#22302a"))
	var zeilen := _wort("wand.kueche", 0).split("\n")
	for i in zeilen.size():
		schreibe(k, zeilen[i], Vector2(3.2, 2.8 - i * 0.18), 0.12, PAPIER, 0, "maschine", 1.3, 0.05)
	# Decke: Lüftungshaube, Rohre, Lampen mit Fliegen
	k.stelle(Vector3.ZERO)
	_rohrzug(k, Vector3(1.2, 2.95, 2.9), Vector3(10.8, 2.95, 2.9), 0.09, ROHR)
	_rohrzug(k, Vector3(1.2, 2.98, 6.4), Vector3(10.8, 2.98, 6.4), 0.13, Color("#878e96"))
	for x: float in [4.4, 5.7, 7.0]:
		k.rohr(Vector3(x, 3.2, 4.9), Vector3(x, 2.35, 4.9), 0.008, DUNKEL, 4)
		k.drehteil(Vector3(x, 2.12, 4.9), [[0.0, 0.26], [0.06, 0.22], [0.2, 0.05], [0.26, 0.04]], Color("#3f6a62"), 12)
		_hell(k, func() -> void: k.kugel(Vector3(x, 2.15, 4.9), 0.07, Color("#ffd88a"), 8))
	k.muell(Rect2(1.9, 2.6, 8.0, 1.5), 14, 0.016)
	k.muell(Rect2(1.9, 5.8, 8.0, 2.6), 22, 0.016)


## Herd, Fritteuse und Topf an der Südwand
static func _herdzeile(k: Kulisse) -> void:
	var stahl := Color("#a8b0b4")
	seite(k, "kueche", "s")
	# Wandlage: x läuft rückwärts, von -7,95 bis -1,15
	for i in 7:
		var x := -7.46 + i * 0.97
		k.quader(Vector3(x, 0.1, 0.37), Vector3(0.95, 0.78, 0.7), k.schwanke(stahl, 0.06), 0.012)
		k.quader(Vector3(x, 0.0, 0.33), Vector3(0.9, 0.1, 0.6), DUNKEL)
		if i in [1, 2]:
			k.feld(Vector2(x, 0.45), Vector2(0.7, 0.4), 0.735, Color("#1c1c20"))
			k.rohr(Vector3(x - 0.33, 0.72, 0.77), Vector3(x + 0.33, 0.72, 0.77), 0.014, STAHL)
			for j in 4:
				k.drehteil(Vector3(x - 0.3 + j * 0.2, 0.82, 0.73), [[0.0, 0.03], [0.03, 0.026]], DUNKEL, 8, Basis(Vector3.RIGHT, PI / 2.0))
		else:
			k.kasten(Vector3(x, 0.72, 0.74), Vector3(0.4, 0.02, 0.03), STAHL)
	k.quader(Vector3(-4.55, 0.88, 0.375), Vector3(6.8, 0.045, 0.76), stahl.lightened(0.1), 0.01)
	for i in 4:
		_ring(k, Vector3(-6.7 + (i % 2) * 0.5 + (i / 2) * 0.97, 0.935, 0.38), 0.15, 0.012, DUNKEL, Vector3.RIGHT, Vector3.BACK, 12)
	# Der Topf kocht seit drei Tagen
	k.drehteil(Vector3(-6.2, 0.94, 0.38), [[0.0, 0.25], [0.42, 0.26], [0.44, 0.28], [0.44, 0.24], [0.36, 0.24]], Color("#8a9096"), 16)
	k.aus(Kulisse.NASS, func() -> void: k.drehteil(Vector3(-6.2, 1.3, 0.38), [[0.0, 0.24], [0.005, 0.0]], Color("#6a7a2a"), 14))
	for i in 7:
		k.kugel(Vector3(-6.2 + cos(i * 2.1) * 0.13, 1.31, 0.38 + sin(i * 2.1) * 0.13), 0.03, Color("#a0b04a"), 6)
	k.rohr(Vector3(-6.1, 1.2, 0.3), Vector3(-5.86, 1.62, 0.16), 0.014, HOLZ, 5)
	k.drehteil(Vector3(-5.25, 0.94, 0.4), [[0.0, 0.13], [0.05, 0.17]], Color("#2a2a2e"), 12)
	k.rohr(Vector3(-5.1, 0.98, 0.42), Vector3(-4.8, 1.02, 0.6), 0.014, DUNKEL, 5)
	# Fritteuse und schmutzige Teller
	k.quader(Vector3(-3.6, 0.93, 0.36), Vector3(0.6, 0.2, 0.5), stahl.darkened(0.12), 0.02)
	k.feld(Vector2(-3.6, 1.03), Vector2(0.4, 0.08), 0.62, DUNKEL)
	for i in 9:
		k.teller(Vector3(-2.7 + 0.01 * (i % 3), 0.93 + i * 0.022, 0.34), 0.15, k.schwanke(PAPIER, 0.08))
	for i in 5:
		k.teller(Vector3(-2.3, 0.93 + i * 0.022, 0.42), 0.13, k.schwanke(PAPIER, 0.08))
	k.gelage(Vector3(-1.7, 0.93, 0.35), Vector2(0.9, 0.5), 12)
	# Haube mit Fett an der Kante
	k.quader(Vector3(-6.3, 2.0, 0.42), Vector3(2.3, 0.16, 0.84), stahl.darkened(0.08), 0.02)
	k.quader(Vector3(-6.3, 2.16, 0.32), Vector3(1.7, 0.4, 0.6), stahl.darkened(0.14), 0.1)
	k.quader(Vector3(-6.3, 2.56, 0.26), Vector3(0.6, 0.64, 0.46), stahl.darkened(0.2))
	for i in 14:
		k.walze(Vector3(-7.4 + i * 0.17, 1.96 - 0.03 * (i % 3), 0.82), 0.008, 0.05, Color("#8a6a20"), 5)
	_hell(k, func() -> void: k.kasten(Vector3(-6.3, 1.99, 0.4), Vector3(1.4, 0.02, 0.12), Color("#ffe0a0")))
	k.rohr(Vector3(-4.7, 1.75, 0.07), Vector3(-1.4, 1.75, 0.07), 0.014, STAHL, 6)
	for i in 11:
		var x := -4.55 + i * 0.29
		k.rohr(Vector3(x, 1.74, 0.08), Vector3(x, 1.45, 0.08), 0.009, STAHL, 4)
		k.drehteil(Vector3(x, 1.4, 0.08), [[-0.01, 0.07 if i % 3 else 0.04], [0.02, 0.06]], [STAHL, Color("#6a7078"), DUNKEL][i % 3], 9, Basis(Vector3.RIGHT, PI / 2.0))


static func _kochinsel(k: Kulisse) -> void:
	k.stelle(Vector3(5.7, 0, 4.9))
	var holz := Color("#7a5a3a")
	k.quader(Vector3(0, 0.1, 0), Vector3(4.8, 0.74, 1.22), Color("#3f6a62"), 0.015)
	k.quader(Vector3.ZERO, Vector3(4.7, 0.1, 1.1), DUNKEL)
	k.quader(Vector3(0, 0.84, 0), Vector3(5.0, 0.08, 1.4), holz, 0.015)
	for i in 6:
		for z: float in [-1.0, 1.0]:
			k.quader(Vector3(-2.0 + i * 0.8, 0.16, z * 0.615), Vector3(0.74, 0.62, 0.02), Color("#4a7a70"), 0.008)
			k.kugel(Vector3(-2.0 + i * 0.8 + 0.25, 0.6, z * 0.635), 0.022, GOLD, 6)
	# Schneidebrett, Kohl, Messerblock, umgefallene Kelle
	k.quader(Vector3(-1.6, 0.92, 0.1), Vector3(0.7, 0.04, 0.45), HOLZ.lightened(0.15), 0.01, 8)
	k.kugel(Vector3(-1.72, 1.09, 0.06), 0.14, Color("#6a9a4a"), 9)
	for i in 12:
		k.quader(Vector3(k.zufall.randf_range(-1.5, -1.2), 0.965, k.zufall.randf_range(-0.1, 0.3)), Vector3(0.06, 0.012, 0.02), Color("#a8c878"), 0.0, i * 31.0)
	k.quader(Vector3(-2.2, 0.92, -0.35), Vector3(0.16, 0.24, 0.2), DUNKEL, 0.02)
	for i in 4:
		k.rohr(Vector3(-2.26 + i * 0.04, 1.15, -0.35), Vector3(-2.27 + i * 0.045, 1.28, -0.39), 0.013, HOLZ, 5)
	k.gelage(Vector3(1.5, 0.92, -0.2), Vector2(1.7, 0.7), 24)
	for i in 5:
		k.walze(Vector3(0.9 + i * 0.16, 0.92, 0.5), 0.05, 0.13, [Color("#b8262a"), GELB, Color("#2f5a8a")][i % 3], 9)
	# Töpfe am Gestell über der Insel
	for z: float in [-0.35, 0.35]:
		k.rohr(Vector3(-2.2, 2.45, z), Vector3(2.2, 2.45, z), 0.016, STAHL, 6)
	for x: float in [-2.1, 0.0, 2.1]:
		for z: float in [-0.35, 0.35]:
			k.rohr(Vector3(x, 2.45, z), Vector3(x, 3.2, z), 0.008, STAHL, 4)
	for i in 10:
		var x := -2.0 + i * 0.44
		if absf(fmod(absf(x), 1.3)) < 0.14:
			continue
		var z := -0.35 if i % 2 else 0.35
		var r := 0.1 + 0.025 * (i % 4)
		k.rohr(Vector3(x, 2.44, z), Vector3(x, 2.3, z), 0.008, STAHL, 4)
		k.drehteil(Vector3(x, 2.24 - r, z), [[-0.05, r * 0.92], [0.05, r]], [Color("#b06a3a"), Color("#6a7078"), Color("#2a2a2e")][i % 3], 12, Basis(Vector3.RIGHT, PI / 2.0))


static func _spuele(k: Kulisse) -> void:
	seite(k, "kueche", "w")
	# Wandlage x = -z, die Zeile reicht von -7,6 bis -3,0
	k.quader(Vector3(-5.3, 0.1, 0.32), Vector3(4.55, 0.78, 0.6), Color("#98a0a4"), 0.012)
	k.quader(Vector3(-5.3, 0.0, 0.28), Vector3(4.4, 0.1, 0.5), DUNKEL)
	k.quader(Vector3(-5.3, 0.88, 0.325), Vector3(4.6, 0.045, 0.65), Color("#b8c0c4"), 0.01)
	for x: float in [-5.7, -4.9]:
		k.quader(Vector3(x, 0.925, 0.34), Vector3(0.62, 0.012, 0.42), DUNKEL.lightened(0.1))
		for i in 6:
			k.teller(Vector3(x + k.zufall.randf_range(-0.15, 0.15), 0.94 + i * 0.03, 0.34 + k.zufall.randf_range(-0.08, 0.08)), 0.13, k.schwanke(Color("#b8b090"), 0.1))
	k.rohr(Vector3(-5.3, 0.93, 0.1), Vector3(-5.3, 1.25, 0.1), 0.018, STAHL, 7)
	k.rohr(Vector3(-5.3, 1.25, 0.1), Vector3(-5.3, 1.22, 0.36), 0.016, STAHL, 7)
	k.gelage(Vector3(-6.8, 0.925, 0.3), Vector2(1.2, 0.45), 14)
	k.gelage(Vector3(-3.6, 0.925, 0.3), Vector2(1.0, 0.45), 10)
	zettel_mit(k, _wort("wand.kueche", 3), Vector2(-5.3, 1.6), Vector2(0.66, 0.3), -2)
	# Uhr, die auf zehn nach vier steht
	k.drehteil(Vector3(-3.6, 2.45, 0.02), [[0.0, 0.2], [0.03, 0.2], [0.032, 0.17]], DUNKEL, 14, Basis(Vector3.RIGHT, PI / 2.0))
	k.drehteil(Vector3(-3.6, 2.45, 0.03), [[0.0, 0.17], [0.024, 0.17]], PAPIER, 14, Basis(Vector3.RIGHT, PI / 2.0))
	k.kasten(Vector3(-3.57, 2.5, 0.06), Vector3(0.015, 0.13, 0.008), DUNKEL, Basis(Vector3.BACK, -0.9))
	k.kasten(Vector3(-3.54, 2.42, 0.062), Vector3(0.018, 0.1, 0.008), DUNKEL, Basis(Vector3.BACK, 2.1))


## Buffet an der Nordwand mit Wärmelampen. Die Torte steht in der Mitte.
static func _buffet(k: Kulisse) -> void:
	seite(k, "kueche", "n")
	var m := 7.6
	k.quader(Vector3(m, 0, 0.375), Vector3(4.3, 0.86, 0.7), Color("#8a3040"), 0.02)
	k.quader(Vector3(m, 0.86, 0.385), Vector3(4.42, 0.06, 0.77), PAPIER, 0.01)
	for i in 14:
		k.vieleck(PackedVector2Array([Vector2(m - 2.2 + i * 0.315, 0.88), Vector2(m - 2.2 + i * 0.315, 0.7), Vector2(m - 2.04 + i * 0.315, 0.6), Vector2(m - 1.885 + i * 0.315, 0.7), Vector2(m - 1.885 + i * 0.315, 0.88)]), 0.762, PAPIER.darkened(0.06 * (i % 2)))
	for p: Array in [[5.85, "#c88a3a"], [6.5, "#7a3a24"], [8.7, "#a8b04a"], [9.35, "#d8a830"]]:
		k.quader(Vector3(p[0], 0.92, 0.4), Vector3(0.56, 0.09, 0.44), STAHL, 0.02)
		for i in 14:
			k.kugel(Vector3(p[0] + k.zufall.randf_range(-0.2, 0.2), 1.02, 0.4 + k.zufall.randf_range(-0.14, 0.14)), 0.055, k.schwanke(Color(p[1]), 0.2), 6)
		k.rohr(Vector3(p[0], 1.95, 0.4), Vector3(p[0], 1.62, 0.4), 0.01, DUNKEL, 4)
		k.drehteil(Vector3(p[0], 1.48, 0.4), [[0.0, 0.12], [0.1, 0.09], [0.16, 0.03]], Color("#b8262a"), 10)
		_hell(k, func() -> void: k.kugel(Vector3(p[0], 1.5, 0.4), 0.05, Color("#ff6a3a"), 7))
	k.quader(Vector3(m, 1.95, 0.4), Vector3(4.3, 0.05, 0.06), STAHL, 0.01)
	for x: float in [5.5, 9.7]:
		k.rohr(Vector3(x, 0.92, 0.1), Vector3(x, 1.97, 0.4), 0.02, STAHL, 6)
	zettel_mit(k, _wort("wand.kueche", 2), Vector2(7.5, 1.72), Vector2(0.62, 0.2), 3, Color("#ffe08a"), Color("#c4262c"), "blase")


## Torte in Form von Udo, 0,5 m breit, steht auf 0,92 m. Eigenes Netz, sie verschwindet beim Essen.
static func torte(k: Kulisse) -> void:
	k.walze(Vector3.ZERO, 0.3, 0.02, STAHL, 16)
	k.walze(Vector3(0, 0.02, 0), 0.26, 0.13, Color("#f0c8d8"), 14)
	for i in 14:
		var w := TAU * i / 14.0
		k.kugel(Vector3(cos(w) * 0.255, 0.15, sin(w) * 0.255), 0.03, Color("#fff4e8"), 6)
	k.kugel(Vector3(0, 0.33, 0), 0.17, Color("#e0a882"), 10)
	for i in 16:
		var w := PI * 0.3 + i * PI * 1.4 / 15.0
		k.rohr(Vector3(sin(w) * 0.12, 0.46, cos(w) * 0.12), Vector3(sin(w) * 0.23, 0.2, cos(w) * 0.23), 0.04, k.schwanke(Color("#e8c45a"), 0.12), 5)
	k.quader(Vector3(0, 0.33, 0.16), Vector3(0.26, 0.07, 0.04), DUNKEL, 0.015)
	k.rohr(Vector3(-0.09, 0.26, 0.165), Vector3(0.09, 0.26, 0.165), 0.022, Color("#b08030"), 6)
	for i in 5:
		k.walze(Vector3(-0.2 + i * 0.1, 0.15, -0.16), 0.01, 0.12, [GELB, PAPIER][i % 2], 5)


# --- Raucherkammer ---------------------------------------------------------------

static func raucher(k: Kulisse) -> void:
	decke = 3.0
	streiche(k, "raucher", Color("#4c463a"), Color("#6a6250"), 1.2, 1.4)
	seite(k, "raucher", "o")
	schreibe(k, _wort("wand.raucher", 1), Vector2(-8.1, 2.1), 0.17, Color("#c4262c"), -3, "titel", 2.1)
	_plakat(k, Vector2(-6.2, 1.8), Vector2(0.7, 1.0), Color("#c8b48a"), Color("#8a2430"), 2, 4)
	_kritzel(k, Vector2(-9.2, 1.4), Vector2(0.9, 0.25), PAPIER, 10)
	seite(k, "raucher", "w")
	_plakat(k, Vector2(9.1, 1.8), Vector2(0.6, 0.85), Color("#2a3a5a"), GELB, 5, -4)
	for i in 4:
		_zettel(k, Vector2(6.0 + i * 0.42, 1.65 + 0.1 * (i % 2)), Vector2(0.26, 0.36), k.zufall.randf_range(-9, 9))
	seite(k, "raucher", "n")
	schreibe(k, _wort("wand.raucher", 0), Vector2(14.9, 2.35), 0.13, Color("#3f9a5a"), 6, "schwung", 1.3)
	# Bank aus Paletten mit Polstern aus Bühnenvorhang
	k.stelle(Vector3(11.42, 0, -7.5), 90)
	for i in 3:
		k.quader(Vector3(-1.0 + i * 1.0, 0.0, 0), Vector3(0.95, 0.12, 0.54), HOLZ, 0.01)
		k.quader(Vector3(-1.0 + i * 1.0, 0.16, 0), Vector3(0.95, 0.12, 0.54), HOLZ.darkened(0.12), 0.01)
		k.quader(Vector3(-1.0 + i * 1.0, 0.3, 0.0), Vector3(0.92, 0.16, 0.52), k.schwanke(Color("#7a2030"), 0.1), 0.06)
	# Ölfass als Tisch, voller Kippen
	k.stelle(Vector3(15.2, 0, -6.8))
	_fass(k, Vector3.ZERO, 0.36, 0.86, Color("#3f5c6e"))
	k.walze(Vector3(0, 0.86, 0), 0.4, 0.03, HOLZ, 14)
	k.gelage(Vector3(0, 0.89, 0), Vector2(0.5, 0.5), 8)
	k.drehteil(Vector3(0.05, 0.89, 0.1), [[0.0, 0.1], [0.04, 0.12]], DUNKEL, 10)
	for i in 16:
		var w := i * 1.1
		k.rohr(Vector3(0.05 + cos(w) * 0.03, 0.93, 0.1 + sin(w) * 0.03), Vector3(0.05 + cos(w) * 0.09, 0.97, 0.1 + sin(w) * 0.09), 0.008, PAPIER if i % 3 else Color("#d8a860"), 4)
	# Der Boden besteht aus Kippen
	k.stelle(Vector3.ZERO)
	for i in 26:
		fleck(k, Vector3(k.zufall.randf_range(11.5, 15.6), 0.012, k.zufall.randf_range(-9.6, -5.4)), k.zufall.randf_range(0.2, 0.6), [Color("#5a564c"), Color("#6a6456"), Color("#423e36")][i % 3])
	_kippen(k, Rect2(11.3, -9.7, 4.4, 4.4), 420)
	k.muell(Rect2(11.4, -9.7, 4.3, 0.6), 12, 0.014)
	for p: Array in [[14.9, 0.0, -9.4, 3], [15.45, 0.0, -9.4, 2], [11.5, 0.0, -9.55, 2]]:
		for i in p[3]:
			_bierkiste(k, Vector3(p[0], i * 0.275, p[2]), i == p[3] - 1, [Color("#7a3430"), Color("#345a3a")][i % 2])
	# Dachluke mit Lüfter, darüber der Mond
	k.stelle(Vector3.ZERO)
	k.kasten(Vector3(13.4, 2.99, -7.6), Vector3(1.5, 0.05, 1.5), Color("#565c66"))
	# Nachthimmel: Mond, ein paar Sterne, am Rand der Neonschein vom Vorplatz
	_hell(k, func() -> void:
		k.kasten(Vector3(13.4, 2.96, -7.6), Vector3(1.3, 0.02, 1.3), Color("#0c1230"))
		for i in 3:
			k.kasten(Vector3(13.4, 2.948 - i * 0.002, -7.06 + i * 0.07), Vector3(1.3, 0.002, 0.34 - i * 0.12), [Color("#1a1440"), Color("#2e1850"), Color("#54205e")][i])
		k.walze(Vector3(13.26, 2.938, -7.86), 0.16, 0.01, Color("#e6ecff"), 14)
		for m: Array in [[-0.05, 0.03, 0.035], [0.06, -0.05, 0.025], [0.03, 0.08, 0.02]]:
			k.walze(Vector3(13.26 + m[0], 2.934, -7.86 + m[1]), m[2], 0.004, Color("#b4c0e4"), 7)
		for i in 9:
			k.kasten(Vector3(13.4 + k.zufall.randf_range(-0.6, 0.6), 2.944, -7.75 + k.zufall.randf_range(-0.42, 0.42)), Vector3(0.014, 0.004, 0.014), Color("#c8d4ff")))
	for i in 5:
		k.kasten(Vector3(12.82 + i * 0.29, 2.92, -7.6), Vector3(0.03, 0.04, 1.4), DUNKEL)
	_rohrzug(k, Vector3(11.3, 2.8, -5.5), Vector3(15.7, 2.8, -5.5), 0.08, ROHR)
	# Die Funzel
	k.rohr(Vector3(15.2, 3.0, -6.8), Vector3(15.2, 2.3, -6.8), 0.008, DUNKEL, 4)
	k.drehteil(Vector3(15.2, 2.12, -6.8), [[0.0, 0.2], [0.05, 0.17], [0.16, 0.04]], Color("#2f4a3a"), 10)
	_hell(k, func() -> void: k.kugel(Vector3(15.2, 2.14, -6.8), 0.05, Color("#ffb050"), 7))


## Rauchmelder mit Socke darüber. Ursprung an der Decke.
static func rauchmelder(k: Kulisse, mit_socke: bool) -> void:
	k.drehteil(Vector3(0, -0.06, 0), [[0.0, 0.09], [0.02, 0.11], [0.06, 0.11]], PAPIER, 12)
	if mit_socke:
		k.belag = Kulisse.STOFF
		k.drehteil(Vector3(0, -0.16, 0), [[0.0, 0.08], [0.06, 0.125], [0.15, 0.125]], Color("#d89c25"), 10)
		k.rohr(Vector3(0.03, -0.14, 0), Vector3(0.1, -0.36, 0.02), 0.055, Color("#d89c25"), 7)
		k.rohr(Vector3(0.1, -0.36, 0.02), Vector3(0.2, -0.42, 0.05), 0.05, Color("#c4262c"), 7)
		k.belag = -1
	else:
		_hell(k, func() -> void: k.kugel(Vector3(0.05, -0.07, 0.03), 0.018, Color("#ff2020"), 6))


# --- Instrumentenkammer ----------------------------------------------------------

static func instrumente(k: Kulisse) -> void:
	decke = 3.0
	streiche(k, "instrumente", Color("#3e342e"), Color("#564a40"), 1.0, 0.5)
	k.stelle(Vector3.ZERO)
	_dielen(k, Rect2(16.15, -9.85, 4.7, 4.7), 0.012, Color("#4c3a2a"), 0.26, 2.0)
	# Links fünf Kontrabässe, rechts drei. Gebraucht wird keiner.
	for i in 5:
		_kontrabass(k, Vector3(16.62, 0, -9.55 + i * 0.6), 90 + k.zufall.randf_range(-12, 12), k.schwanke([Color("#8a4a24"), Color("#6a3420"), Color("#a86430")][i % 3], 0.08))
	for i in 3:
		_kontrabass(k, Vector3(20.3, 0, -9.45 + i * 0.62), -90 + k.zufall.randf_range(-12, 12), [Color("#5a2a1c"), Color("#8a4a24"), Color("#3a2430")][i])
	seite(k, "instrumente", "o")
	_case(k, Vector3(-6.85, 0, 0.45), Vector3(1.2, 0.5, 0.8))
	seite(k, "instrumente", "o")
	_case(k, Vector3(-6.8, 0.5, 0.42), Vector3(0.9, 0.36, 0.6), false, Color("#4a3a48"), 5)
	seite(k, "instrumente", "o")
	zettel_mit(k, _wort("wand.instrumente", 0), Vector2(-6.6, 1.75), Vector2(0.7, 0.42), -3)
	for i in 3:
		_kabelrolle(k, Vector2(-5.5 - i * 0.0, 1.0 + i * 0.6), 0.22, [Color("#22222a"), Color("#c8601c"), Color("#24406a")][i])
	seite(k, "instrumente", "w")
	_plakat(k, Vector2(6.1, 1.8), Vector2(0.75, 1.05), Color("#e8dcc0"), Color("#2a2036"), 4, 3)
	# Rückwand: Geigen und Hörner, die auch keiner spielt
	seite(k, "instrumente", "n")
	k.quader(Vector3(18.45, 1.3, 0.05), Vector3(2.7, 0.08, 0.1), HOLZ.lightened(0.05), 0.01)
	for i in 4:
		var x := 17.4 + i * 0.5
		var c := k.schwanke([Color("#a85a24"), Color("#7a3a1c")][i % 2], 0.1)
		k.klecks(Vector2(x, 1.0), Vector2(0.13, 0.14), 0.05, c, 10)
		k.klecks(Vector2(x, 1.17), Vector2(0.1, 0.1), 0.055, c.lightened(0.08), 10)
		k.quader(Vector3(x, 1.12, 0.07), Vector3(0.035, 0.42, 0.03), DUNKEL, 0.004)
	k.belag = Kulisse.METALL
	for i in 2:
		var x := 19.3 + i * 0.42
		_ring(k, Vector3(x, 1.72, 0.1), 0.15, 0.028, GOLD)
		k.drehteil(Vector3(x + 0.12, 1.6, 0.12), [[0.0, 0.03], [0.12, 0.05], [0.2, 0.13]], GOLD.lightened(0.1), 12, Basis(Vector3.BACK, deg_to_rad(-70)))
	k.belag = -1
	_plakat(k, Vector2(17.9, 1.95), Vector2(0.8, 1.0), Color("#24304a"), GOLD, 2, -2)
	# Notenständer, umgefallen
	k.stelle(Vector3(19.0, 0, -9.2), 20)
	k.rohr(Vector3(0, 0, 0), Vector3(0, 1.1, 0), 0.014, STAHL, 6)
	for i in 3:
		var w := TAU * i / 3.0
		k.rohr(Vector3(0, 0.18, 0), Vector3(cos(w) * 0.24, 0.0, sin(w) * 0.24), 0.01, STAHL, 5)
	k.quader(Vector3(0, 1.08, 0.02), Vector3(0.46, 0.32, 0.02), DUNKEL, 0.005)
	k.feld(Vector2(-0.1, 1.25), Vector2(0.18, 0.26), 0.036, PAPIER)
	k.feld(Vector2(0.11, 1.25), Vector2(0.18, 0.26), 0.036, PAPIER, 4)
	k.stelle(Vector3.ZERO)
	k.muell(Rect2(17.3, -9.7, 2.2, 1.0), 8, 0.014)
	_kabelbuendel(k, Vector3(16.2, 2.85, -5.4), Vector3(20.8, 2.85, -5.4))


## Kontrabass, 1,85 m hoch, lehnt leicht nach hinten, vorn ist +z
static func _kontrabass(k: Kulisse, ort: Vector3, dreh: float, ton: Color) -> void:
	k.stelle(ort, dreh, -6)
	k.belag = Kulisse.HOLZ
	var umriss := [Vector2(0, 0.1), Vector2(-0.26, 0.14), Vector2(-0.33, 0.36), Vector2(-0.28, 0.56), Vector2(-0.19, 0.68), Vector2(-0.24, 0.84), Vector2(-0.2, 1.0), Vector2(-0.06, 1.12), Vector2(0.06, 1.12), Vector2(0.2, 1.0), Vector2(0.24, 0.84), Vector2(0.19, 0.68), Vector2(0.28, 0.56), Vector2(0.33, 0.36), Vector2(0.26, 0.14)]
	k.vieleck(PackedVector2Array(umriss), 0.12, ton)
	for i in umriss.size():
		var a: Vector2 = umriss[i]
		var b: Vector2 = umriss[(i + 1) % umriss.size()]
		k.viereck(Vector3(a.x, a.y, 0.12), Vector3(b.x, b.y, 0.12), Vector3(b.x, b.y, -0.1), Vector3(a.x, a.y, -0.1), ton.darkened(0.3))
		k.viereck(Vector3(a.x, a.y, -0.1), Vector3(b.x, b.y, -0.1), Vector3(b.x, b.y, 0.12), Vector3(a.x, a.y, 0.12), ton.darkened(0.3))
	for s: float in [-1.0, 1.0]:
		k.feld(Vector2(s * 0.13, 0.6), Vector2(0.018, 0.24), 0.125, DUNKEL, s * 9)
	k.quader(Vector3(0, 0.9, 0.12), Vector3(0.07, 0.78, 0.04), DUNKEL, 0.01)
	k.quader(Vector3(0, 1.68, 0.08), Vector3(0.09, 0.16, 0.07), ton.darkened(0.2), 0.02)
	k.quader(Vector3(0, 0.52, 0.12), Vector3(0.2, 0.09, 0.05), ton.lightened(0.2), 0.01)
	k.vieleck(PackedVector2Array([Vector2(-0.05, 0.4), Vector2(-0.03, 0.16), Vector2(0.03, 0.16), Vector2(0.05, 0.4)]), 0.14, DUNKEL)
	for i in 4:
		k.rohr(Vector3(-0.03 + i * 0.02, 0.38, 0.165), Vector3(-0.024 + i * 0.016, 1.7, 0.165), 0.003, PAPIER, 3)
		k.rohr(Vector3(0.05 if i % 2 else -0.05, 1.7 + (i / 2) * 0.07, 0.1), Vector3(0.11 if i % 2 else -0.11, 1.71 + (i / 2) * 0.07, 0.1), 0.012, STAHL, 5)
	k.rohr(Vector3(0, 0, 0), Vector3(0, 0.12, 0), 0.012, STAHL, 5)
	k.belag = -1
	k.stelle(Vector3.ZERO)


# --- Künstlerklo -----------------------------------------------------------------

static func klo(k: Kulisse) -> void:
	decke = 2.8
	var kachel := Color("#8ab0a8")
	for s: String in ["n", "s", "w", "o"]:
		var w := seite(k, "klo", s)
		k.aus(Kulisse.PUTZ, func() -> void: anstrich(k, w, 1.5, w.hoch, Color("#7c8c8a")))
		k.aus(Kulisse.LACK, func() -> void:
			anstrich(k, w, 0.0, 1.5, Color("#5a6a68"))
			for f: Vector2 in w.frei:
				_kacheln(k, Vector2(f.x, 0.08), Vector2(f.y, 1.48), kachel, 0.18, 0.05))
		for f: Vector2 in w.frei:
			k.quader(Vector3((f.x + f.y) / 2.0, 1.48, 0.02), Vector3(f.y - f.x, 0.05, 0.04), Color("#3a5a58"), 0.01)
			for i in 3:
				_kritzel(k, Vector2(k.zufall.randf_range(f.x + 0.3, f.y - 0.3), k.zufall.randf_range(1.65, 2.3)), Vector2(0.4, 0.14), [PAPIER, Color("#2fd0c8"), Color("#e85aa0")][i], 6)
		zargen(k, w)
	k.stelle(Vector3.ZERO)
	k.aus(Kulisse.LACK, func() -> void: _bodenkacheln(k, Rect2(22.15, 1.65, 5.7, 4.2), 0.012, Color("#8a9492"), 0.4, Color("#5a6664"), 0.03))
	k.aus(Kulisse.NASS, func() -> void:
		for p: Array in [[23.4, 4.2, 0.45], [24.2, 4.3, 0.3], [25.2, 3.2, 0.25]]:
			k.lache(Vector3(p[0], 0.018, p[1]), p[2], Color("#56665a")))
	# Der Thron: Podest mit rotem Samt, goldener Sitz, Kordel davor
	k.quader(Vector3(27.12, 0, 2.52), Vector3(1.45, 0.28, 1.72), Color("#7a2030"), 0.02)
	k.quader(Vector3(27.12, 0.28, 2.52), Vector3(1.49, 0.025, 1.76), GOLD, 0.008)
	seite(k, "klo", "o")
	k.belag = Kulisse.STOFF
	for i in 11:
		k.rohr(Vector3(1.72 + i * 0.16, 0.3, 0.06), Vector3(1.78 + i * 0.15, 2.6, 0.08), 0.085, k.schwanke(Color("#8a2030"), 0.12), 6)
	k.belag = -1
	k.quader(Vector3(2.52, 2.55, 0.1), Vector3(1.9, 0.12, 0.2), GOLD, 0.03)
	k.vieleck(PackedVector2Array([Vector2(2.22, 2.05), Vector2(2.16, 2.38), Vector2(2.34, 2.22), Vector2(2.52, 2.44), Vector2(2.7, 2.22), Vector2(2.88, 2.38), Vector2(2.82, 2.05)]), 0.2, GOLD)
	k.stelle(Vector3(27.35, 0.305, 2.5), -90)
	k.drehteil(Vector3.ZERO, [[0.0, 0.18], [0.1, 0.13], [0.32, 0.23], [0.4, 0.25]], Color("#f0ece0"), 12)
	_ring(k, Vector3(0, 0.42, 0), 0.2, 0.035, GOLD, Vector3.RIGHT, Vector3.BACK, 16)
	k.quader(Vector3(0, 0.36, -0.3), Vector3(0.5, 0.44, 0.18), Color("#f0ece0"), 0.03)
	k.quader(Vector3(0, 0.8, -0.3), Vector3(0.54, 0.05, 0.22), GOLD, 0.015)
	k.stelle(Vector3.ZERO)
	for z: float in [1.95, 3.1]:
		k.walze(Vector3(26.2, 0, z), 0.14, 0.03, GOLD.darkened(0.2), 12)
		k.walze(Vector3(26.2, 0.03, z), 0.022, 0.86, GOLD, 8)
		k.kugel(Vector3(26.2, 0.94, z), 0.05, GOLD, 8)
	k.kabel(Vector3(26.2, 0.84, 1.95), Vector3(26.2, 0.84, 3.1), 0.22, Color("#8a2030"), 0.028)
	seite(k, "klo", "n")
	zettel_mit(k, _wort("wand.klo", 0), Vector2(26.2, 1.85), Vector2(0.62, 0.2), 0, GOLD, DUNKEL, "titel")
	# Für alle anderen gibt es einen Eimer
	seite(k, "klo", "s")
	schreibe(k, _wort("wand.klo", 1), Vector2(-23.3, 1.85), 0.13, PAPIER, -4, "maschine", 1.5)
	k.vieleck(PackedVector2Array([Vector2(-23.4, 1.72), Vector2(-23.3, 1.5), Vector2(-23.2, 1.72)]), 0.03, PAPIER)
	k.quader(Vector3(-23.4, 0, 0.62), Vector3(2.4, 0.11, 1.22), Color("#4a5654"), 0.015)
	k.drehteil(Vector3(-23.3, 0.11, 0.55), [[0.0, 0.15], [0.32, 0.2], [0.34, 0.21], [0.34, 0.18], [0.1, 0.14]], Color("#7a8288"), 14)
	k.aus(Kulisse.NASS, func() -> void: k.drehteil(Vector3(-23.3, 0.33, 0.55), [[0.0, 0.17], [0.004, 0.0]], Color("#b0a030"), 12))
	k.rohr(Vector3(-22.9, 0.12, 0.3), Vector3(-22.6, 1.25, 0.12), 0.014, HOLZ, 5)
	k.quader(Vector3(-22.9, 0.12, 0.32), Vector3(0.24, 0.1, 0.14), PAPIER.darkened(0.3), 0.03)
	# Waschbecken und blinder Spiegel an der Westwand
	seite(k, "klo", "w")
	for x: float in [-3.7, -2.6]:
		k.quader(Vector3(x, 0.72, 0.2), Vector3(0.56, 0.14, 0.4), Color("#e8ecea"), 0.04)
		k.walze(Vector3(x, 0.05, 0.12), 0.035, 0.68, STAHL, 7)
		k.rohr(Vector3(x, 0.86, 0.06), Vector3(x, 0.98, 0.16), 0.014, STAHL, 6)
		k.quader(Vector3(x, 1.25, 0.015), Vector3(0.5, 0.7, 0.03), Color("#8a9a9a"), 0.006)
		k.vieleck(PackedVector2Array([Vector2(x - 0.12, 1.3), Vector2(x, 1.3), Vector2(x + 0.18, 1.9), Vector2(x + 0.06, 1.9)]), 0.034, Color("#a8bcbc"))
	k.stelle(Vector3.ZERO)
	_rohrzug(k, Vector3(22.2, 2.62, 1.9), Vector3(27.8, 2.62, 1.9), 0.07, Color("#54707c"))
	k.quader(Vector3(24.6, 2.68, 3.6), Vector3(1.3, 0.08, 0.2), Color("#a8acb0"), 0.02)
	_hell(k, func() -> void: k.kasten(Vector3(24.6, 2.66, 3.6), Vector3(1.2, 0.03, 0.12), Color("#d8f4ff")))
	k.muell(Rect2(22.3, 1.9, 3.8, 2.4), 12, 0.016)


# --- Garderobe -------------------------------------------------------------------

static func garderobe(k: Kulisse) -> void:
	decke = 3.8
	var wand := Color("#6e4650")
	for s: String in ["n", "s", "w", "o"]:
		var w := seite(k, "garderobe", s)
		k.aus(Kulisse.PUTZ, func() -> void: anstrich(k, w, 0.0, w.hoch, wand))
		for f: Vector2 in w.frei:
			_taefelung(k, f.x, f.y, 0.9, Color("#5a3a2c"))
			var x := f.x + 0.1
			while x < f.y - 0.12:
				k.feld(Vector2(x + 0.05, (0.95 + decke) / 2.0), Vector2(0.1, decke - 0.95), 0.007, wand.darkened(0.18))
				x += 0.34
			k.quader(Vector3((f.x + f.y) / 2.0, decke - 0.14, 0.03), Vector3(f.y - f.x, 0.09, 0.06), Color("#3a2420"), 0.015)
		zargen(k, w)
	# Udo hinter Udo neben Udo
	var gruende := [Color("#2a3a5a"), Color("#5a2a30"), Color("#2f5a4a"), Color("#4a2a5a")]
	var haenge := func(s: String, plaetze: Array) -> void:
		seite(k, "garderobe", s)
		for i in plaetze.size():
			var p: Array = plaetze[i]
			_bild(k, Vector2(p[0], p[1]), Vector2(p[2], p[3]), gruende[i % 4], k.zufall.randf_range(-6, 6))
	haenge.call("n", [[11.8, 2.4, 0.6, 0.75], [12.6, 1.8, 0.5, 0.62], [12.65, 2.8, 0.55, 0.7], [13.5, 2.3, 0.7, 0.9], [14.4, 1.75, 0.45, 0.55], [14.45, 2.75, 0.5, 0.62], [17.7, 1.9, 0.6, 0.8], [18.5, 2.7, 0.55, 0.7], [19.3, 2.0, 0.75, 1.0], [20.2, 2.6, 0.5, 0.62]])
	haenge.call("s", [[-20.4, 2.7, 0.5, 0.62], [-19.6, 2.2, 0.65, 0.85], [-18.7, 2.8, 0.5, 0.6], [-18.0, 2.0, 0.6, 0.75], [-14.3, 2.6, 0.55, 0.7], [-13.5, 2.0, 0.55, 0.7], [-12.7, 2.7, 0.6, 0.78], [-11.7, 2.3, 0.6, 0.75]])
	haenge.call("o", [[8.6, 2.5, 0.7, 0.9], [9.6, 2.9, 0.5, 0.62], [10.5, 2.65, 0.6, 0.78], [11.5, 2.9, 0.5, 0.6], [12.5, 2.1, 0.8, 1.05], [13.6, 2.6, 0.55, 0.7], [5.6, 2.3, 0.5, 0.65]])
	haenge.call("w", [[-14.2, 2.5, 0.6, 0.78], [-13.3, 2.0, 0.6, 0.78], [-9.0 - 4.0, 3.0, 0.45, 0.55], [-6.4, 2.2, 0.6, 0.78], [-5.6, 2.8, 0.5, 0.62], [-7.5, 2.75, 0.7, 0.55]])
	seite(k, "garderobe", "s")
	for i in 2:
		_goldplatte(k, Vector2(-17.55 - i * 0.55, 1.28))
		_goldplatte(k, Vector2(-14.4 + i * 0.55, 1.35))
	_boa(k, Vector3(-17.8, 2.9, 0.07), Vector3(-17.1, 3.3, 0.07), 0.4, Color("#ff4fa8"))
	_boa(k, Vector3(-14.9, 3.3, 0.07), Vector3(-13.4, 3.2, 0.07), 0.3, Color("#8a5ae0"))
	# Boden: Dielen, in der Mitte ein runder Teppich mit seinem Stern
	k.stelle(Vector3.ZERO)
	_dielen(k, Rect2(11.15, 5.15, 9.7, 9.7), 0.014, Color("#5a4032"), 0.26, 2.2)
	var rund := func(r: float, y: float, ton: Color) -> void: k.walze(Vector3(16, 0, 10), r, y, ton, 28)
	rund.call(3.3, 0.02, GOLD.darkened(0.3))
	rund.call(3.15, 0.026, Color("#7a2438"))
	rund.call(2.4, 0.031, Color("#3a2450"))
	for i in 5:
		var w := TAU * i / 5.0 - PI / 2.0
		var a := Vector3(16 + cos(w) * 2.1, 0.037, 10 + sin(w) * 2.1)
		for s: float in [-1.0, 1.0]:
			var b := Vector3(16 + cos(w + s * PI / 5.0) * 0.85, 0.037, 10 + sin(w + s * PI / 5.0) * 0.85)
			if s > 0: k.dreieck(Vector3(16, 0.037, 10), a, b, GOLD)
			else: k.dreieck(Vector3(16, 0.037, 10), b, a, GOLD.darkened(0.14))
	k.muell(Rect2(11.6, 5.4, 8.8, 9.0), 30, 0.03, [Rect2(15.2, 5, 1.6, 1.6), Rect2(13.5, 7.5, 5, 5)])
	# Schminktisch und Spiegelrahmen an der Westwand
	k.stelle(Vector3(11.44, 0, 10.5), 90)
	_schminktisch(k)
	k.stelle(Vector3(11.44, 0, 10.5), 90)
	for s: float in [-1.0, 1.0]:
		k.quader(Vector3(s * 1.6, 0.05, 0), Vector3(0.95, 0.75, 0.5), Color("#8a6038"), 0.015)
		for i in 3:
			k.quader(Vector3(s * 1.6, 0.12 + i * 0.22, 0.255), Vector3(0.84, 0.19, 0.012), Color("#7a5430"), 0.006)
			k.kugel(Vector3(s * 1.6, 0.21 + i * 0.22, 0.27), 0.02, GOLD, 6)
		k.gelage(Vector3(s * 1.6, 0.8, 0), Vector2(0.8, 0.4), 9)
	spiegelrahmen(k)
	# Hocker davor, Kleiderständer mit Hüten, Kartons, Pflanzen
	k.stelle(Vector3(12.5, 0, 13.1))
	k.walze(Vector3.ZERO, 0.2, 0.04, STAHL, 12)
	k.walze(Vector3.ZERO, 0.03, 0.42, STAHL, 8)
	k.walze(Vector3(0, 0.42, 0), 0.23, 0.1, Color("#c0306a"), 14)
	k.stelle(Vector3.ZERO)
	for p: Array in [[20.45, 0.0, 5.5, 0.6, 0.42, 0.5, 8], [20.5, 0.42, 5.5, 0.5, 0.36, 0.4, -6], [19.75, 0.0, 5.45, 0.55, 0.36, 0.4, -4], [20.5, 0.0, 12.4, 0.5, 0.4, 0.5, 3], [20.5, 0.4, 12.4, 0.45, 0.3, 0.42, -7]]:
		_karton(k, Vector3(p[0], p[1], p[2]), Vector3(p[3], p[4], p[5]), p[6], p[1] > 0.0)
		k.stelle(Vector3.ZERO)
	k.pflanze(Vector3(11.6, 0, 5.6), 1.0, GOLD.darkened(0.3), Color("#3a6a44"))
	k.pflanze(Vector3(20.5, 0, 13.2), 0.9, GOLD.darkened(0.3), Color("#3a6a44"))
	# Decke: Balken und Lichterketten zur Discokugel in der Mitte
	for z: float in [6.6, 10.0, 13.4]:
		k.kasten(Vector3(16, 3.74, z), Vector3(9.7, 0.12, 0.16), Color("#3a2420"))
	_rohrzug(k, Vector3(11.3, 3.6, 5.4), Vector3(11.3, 3.6, 14.7), 0.07, ROHR)
	for p: Vector2 in [Vector2(11.3, 5.3), Vector2(20.7, 5.3), Vector2(11.3, 14.7), Vector2(20.7, 14.7)]:
		var a := Vector3(p.x, 3.6, p.y)
		var m := Vector3((p.x + 16) / 2.0, 3.55, (p.y + 10) / 2.0)
		k.lichterkette(a, m, 0.2, [Color("#ffd24a"), Color("#ff8fd0")], 0.3)
		k.lichterkette(m, Vector3(16, 3.6, 10), 0.2, [Color("#ffd24a"), Color("#ff8fd0")], 0.3)


## Rahmen mit Birnen um den Schminkspiegel, Mitte bei 11,17 / 10,5. Das Glas ist Sache von Spiegel.
static func spiegelrahmen(k: Kulisse) -> void:
	k.stelle(Vector3(11.15, 0, 10.5), 90)
	var holz := Color("#6a4428")
	k.quader(Vector3(0, 0.9, 0.012), Vector3(2.16, 1.36, 0.024), holz, 0.008)
	for s: float in [-1.0, 1.0]:
		k.quader(Vector3(s * 1.02, 0.9, 0.05), Vector3(0.13, 1.36, 0.06), holz.lightened(0.1), 0.015)
		k.quader(Vector3(0, 1.58 + s * 0.62 - 0.06, 0.05), Vector3(2.16, 0.12, 0.06), holz.lightened(0.1), 0.015)
	var birnen: Array[Vector2] = []
	for i in 9:
		birnen.append(Vector2(-1.0 + i * 0.25, 2.2))
	for i in 5:
		for s: float in [-1.0, 1.0]:
			birnen.append(Vector2(s * 1.02, 1.04 + i * 0.23))
	for p in birnen:
		k.drehteil(Vector3(p.x, p.y, 0.08), [[0.0, 0.052], [0.03, 0.036]], GOLD, 9, Basis(Vector3.RIGHT, PI / 2.0))
		_hell(k, func() -> void: k.kugel(Vector3(p.x, p.y, 0.14), 0.038, Color("#ffeab0"), 8))
	_boa(k, Vector3(-1.12, 2.35, 0.1), Vector3(-0.3, 2.36, 0.12), 0.5, Color("#4fd0e0"))


## Kleiderstange mit Glitzerblusen und Hüten, 2,4 m lang entlang z
static func kleiderstange(k: Kulisse) -> void:
	for z: float in [-1.12, 1.12]:
		k.rohr(Vector3(0, 0.06, z), Vector3(0, 1.7, z), 0.022, STAHL, 7)
		k.rohr(Vector3(-0.26, 0.06, z), Vector3(0.26, 0.06, z), 0.02, STAHL, 6)
		for x: float in [-0.24, 0.24]:
			k.kugel(Vector3(x, 0.04, z), 0.035, DUNKEL, 6)
	k.rohr(Vector3(0, 1.7, -1.18), Vector3(0, 1.7, 1.18), 0.022, STAHL, 8)
	var glitzer := [Color("#c0306a"), Color("#2f8ab0"), Color("#c9a040"), Color("#7a3ab0"), Color("#b8bcc8"), Color("#c4262c")]
	for i in 16:
		_bluse(k, Vector3(0, 1.61, -1.0 + i * 0.133), glitzer[i % 6])
	for i in 8:
		k.quader(Vector3(-0.02, 0.02, -0.9 + i * 0.25), Vector3(0.26, 0.09, 0.11), [Color("#e8e2d4"), DUNKEL, Color("#c9a040")][i % 3], 0.035)


## Discokugel, Mitte bei 0
static func discokugel(k: Kulisse) -> void:
	k.belag = Kulisse.GLAS
	k.kugel(Vector3.ZERO, 0.3, Color("#aeb8c8"), 14)
	k.belag = Kulisse.METALL
	for i in 11:
		var h := -0.27 + i * 0.054
		var r := sqrt(maxf(0.0, 0.092 - h * h))
		var n := maxi(3, int(r * 60))
		for j in n:
			var w := TAU * j / n
			k.kasten(Vector3(cos(w) * r, h, sin(w) * r), Vector3(0.012, 0.042, 0.04), k.schwanke(Color("#e8eef8"), 0.2), Basis(Vector3.UP, -w) * Basis(Vector3.BACK, asin(clampf(h / 0.304, -1.0, 1.0))))
	k.rohr(Vector3(0, 0.29, 0), Vector3(0, 0.7, 0), 0.01, STAHL, 5)
	k.belag = -1


## Dieselbe Kugel auf dem Boden: halb eingedrückt in ihren Splittern
static func discokugel_kaputt(k: Kulisse) -> void:
	k.belag = Kulisse.METALL
	k.drehteil(Vector3(0, 0.0, 0), [[0.0, 0.27], [0.12, 0.3], [0.17, 0.22], [0.1, 0.12]], Color("#98a2b2"), 12)
	for i in 60:
		var w := k.zufall.randf() * TAU
		var r := k.zufall.randf_range(0.25, 1.1)
		k.matte(Vector3(cos(w) * r, 0.012 + i * 0.0002, sin(w) * r), Vector2(0.05, 0.045), k.schwanke(Color("#e8eef8"), 0.25), k.zufall.randf_range(0, 180))
	k.belag = -1


## Offener Plattenkoffer in Fistus' Größe, Mitte am Boden, der Deckel steht hinten bei +z
static func plattenkoffer(k: Kulisse) -> void:
	var c := Color("#39485c")
	k.quader(Vector3.ZERO, Vector3(1.0, 0.06, 0.76), c, 0.01)
	for s: float in [-1.0, 1.0]:
		k.quader(Vector3(s * 0.485, 0.04, 0), Vector3(0.03, 0.48, 0.76), c.lightened(0.05), 0.006)
		k.quader(Vector3(0, 0.04, s * 0.365), Vector3(1.0, 0.48, 0.03), c, 0.006)
		for t: float in [-1.0, 1.0]:
			for y: float in [0.0, 0.46]:
				k.quader(Vector3(s * 0.48, y, t * 0.36), Vector3(0.09, 0.08, 0.09), STAHL.lightened(0.15), 0.02)
		k.quader(Vector3(s * 0.3, 0.33, -0.39), Vector3(0.12, 0.13, 0.03), STAHL, 0.008)
	k.lage = Transform3D(Basis(Vector3.RIGHT, deg_to_rad(12)), Vector3(0, 0.5, 0.39))
	k.quader(Vector3(0, 0, 0), Vector3(1.0, 0.76, 0.07), c, 0.012)
	k.lage = k.lage * Transform3D(Basis(Vector3.UP, PI), Vector3.ZERO)
	k.feld(Vector2(0, 0.38), Vector2(0.9, 0.66), 0.038, Color("#4a1830"))
	_plakat(k, Vector2(-0.2, 0.42), Vector2(0.34, 0.46), Color("#2a2036"), Color("#e85aa0"), 0, 4)
	k.lage = Transform3D.IDENTITY
	# Zwei Platten sind noch drin, der Rest liegt davor
	for i in 2:
		k.kasten(Vector3(-0.42 + i * 0.03, 0.22, 0.1), Vector3(0.012, 0.32, 0.32), [PAPIER, Color("#c4262c")][i])
	for i in 7:
		k.quader(Vector3(0.75 + (i % 3) * 0.16, 0.004 + i * 0.006, -0.1 + (i % 4) * 0.13), Vector3(0.32, 0.006, 0.32), [Color("#c4262c"), PAPIER, DUNKEL, Color("#2f8ab0"), Color("#d8a830")][i % 5], 0.0, i * 37.0)
