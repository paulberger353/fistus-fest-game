class_name Ramponiert
## Wie ein Abgangsort danach aussieht, was beim Einschlag herumfliegt und was am Opfer hängen bleibt.
## Gezeichnet wie der Ort selbst: Ursprung am Boden in der Mitte, +z zeigt zu Fistus. Je Ort ein Netz.

const KETCHUP := Color("#a8241c")
const SENF := Color("#d8a428")
const NASS := Color("#5b87a0")
const GLAS := Color("#a8d8c8")
const DUNKEL := Color("#17131a")
## Farbe, Menge, Größe der Wolken
const WOLKEN := {
	"blau": [[Color("#2f7ec8"), 26, 0.05], [Color("#e8e4da"), 8, 0.09]],
	"muell": [[Color("#8a7a5a"), 14, 0.08], [Color("#4f8a4a"), 8, 0.07], [Color("#d8d2c4"), 10, 0.07]],
	"sosse": [[KETCHUP, 18, 0.05], [SENF, 14, 0.05]],
	"scherben": [[GLAS, 22, 0.05], [Color("#e0b048"), 18, 0.035]],
	"wasser": [[Color("#7fc4e0"), 34, 0.05]],
	"pappe": [[Color("#b08a56"), 16, 0.09], [Color("#2a262e"), 12, 0.07]],
	"essen": [[Color("#e8d8a8"), 16, 0.07], [Color("#d88a4a"), 12, 0.06], [Color("#5f9a4a"), 8, 0.06]],
	"popcorn": [[Color("#fff0c0"), 20, 0.06]],
	"krumen": [[Color("#d8a24a"), 26, 0.035], [Color("#f0d070"), 12, 0.05]],
	"gold": [[Color("#e8b838"), 16, 0.05], [Color("#7fc4e0"), 18, 0.05]],
	"stoff": [[Color("#c83a6a"), 10, 0.11], [Color("#3a6ac8"), 10, 0.11], [Color("#e8e0d0"), 8, 0.1]],
	"eis": [[Color("#e8f6fc"), 28, 0.07], [Color("#7fc4e0"), 16, 0.04]],
	"fell": [[Color("#efe6d4"), 16, 0.1]],
}
## Rand, der beim Tragen leuchtet: Mitte, Breite, Tiefe oder Höhe, steht er senkrecht? Eine Breite von 0 heißt Ring.
const RAENDER := {
	"dixi": [Vector3(0, 1.1, 0.63), 0.92, 2.0, true],
	"container": [Vector3(0, 1.3, 0.3), 2.3, 0.95, false],
	"imbiss": [Vector3(0, 1.17, 0), 2.84, 0.48, false],
	"einkaufswagen": [Vector3(0, 1.0, 0), 0.6, 0.9, false],
	"theke": [Vector3(0, 1.13, 0), 9.9, 0.8, false],
	"klo": [Vector3(0, 0.49, 0), 0.0, 0.26, false],
	"box": [Vector3(0, 0.72, 0.33), 0.7, 1.38, true],
	"buffet": [Vector3(0, 0.87, 0), 3.0, 0.9, false],
	"popcorn": [Vector3(0, 1.07, 0.3), 0.74, 0.68, true],
	"fritteuse": [Vector3(0, 1.14, 0), 0.6, 0.5, false],
	"thron": [Vector3(0, 0.46, 0), 0.0, 0.3, false],
	"kleiderstange": [Vector3(0, 0.88, 0), 2.4, 1.66, true],
	"eiswanne": [Vector3(0, 0.64, 0), 2.3, 1.35, false],
	"trommel": [Vector3(0, 0.37, 0.62), 0.0, 0.35, true],
}


static func netz(art: String, kaputt: bool) -> ArrayMesh:
	return Kulisse.hole("abgang_%s_%s" % [art, kaputt], art.hash() % 1000, func(k: Kulisse) -> void: _male(k, art, kaputt)).get("matt")


static func rahmen(art: String) -> ArrayMesh:
	return Kulisse.hole("abgangsrand_" + art, 1, func(k: Kulisse) -> void:
		var r: Array = RAENDER[art]
		var p := PackedVector2Array()
		if r[1] > 0.0:
			p = PackedVector2Array([Vector2(-r[1], -r[2]), Vector2(r[1], -r[2]), Vector2(r[1], r[2]), Vector2(-r[1], r[2])])
			for i in 4:
				p[i] *= 0.5
		else:
			for i in 16:
				p.append(Vector2.from_angle(TAU * i / 16.0) * r[2])
		for i in p.size():
			var a := p[i]
			var b := p[(i + 1) % p.size()]
			k.rohr(r[0] + _in(a, r[3]), r[0] + _in(b, r[3]), 0.022, Color.WHITE, 5)).matt


static func _in(p: Vector2, senkrecht: bool) -> Vector3:
	return Vector3(p.x, p.y, 0) if senkrecht else Vector3(p.x, 0, p.y)


static var _leuchtet: ShaderMaterial


## Ein ruhiger, warmer Ton für alle Ränder zusammen
static func leuchtstoff() -> ShaderMaterial:
	if _leuchtet == null:
		_leuchtet = Hervorhebung._stoff(Hervorhebung.TOENE.sache, 0.32, 0.5, 0.0)
	return _leuchtet


static func leeren() -> void:
	_leuchtet = null


static func spritze(art: String, ort: Vector3, nach_vorn: Vector3) -> void:
	for w: Array in WOLKEN.get(art, []):
		Blut._wolke(ort, nach_vorn * 0.5 + Vector3.UP, w[1], w[0], w[2])
	if art == "scherben":
		for i in 4:
			Teilchen.wirf("scherbe", ort, Vector3(randf_range(-2, 2), randf_range(2, 4), 0) + nach_vorn * randf_range(0.5, 2.0))


# --- Spuren ---------------------------------------------------------------

static func _male(k: Kulisse, art: String, kaputt: bool) -> void:
	k.streuung = 0.06
	match art:
		"container": _container(k)
		"imbiss": _imbiss(k)
		"theke": _theke(k)
		"klo": _klo(k)
		"fritteuse": _fritteuse(k, kaputt)
		"thron": _thron(k)
		"eiswanne": _eiswanne(k)
		"trommel": _trommel(k)
		# Die Popcornmaschine war schon vorher voller Popcorn, jetzt liegt es auch davor
		"popcorn": _popcorn(k)


static func _streu(k: Kulisse, n: int, feld: Rect2, y: float, toene: Array, gross: Vector2) -> void:
	for i in n:
		var g := Feinbau.rnd(k, gross.x, gross.y)
		k.quader(Vector3(Feinbau.rnd(k, feld.position.x, feld.end.x), y, Feinbau.rnd(k, feld.position.y, feld.end.y)), Vector3(g, g * 0.5, g * Feinbau.rnd(k, 0.5, 1.4)), Feinbau.eine(k, toene), 0.004, k.zufall.randf() * 90.0)


static func _container(k: Kulisse) -> void:
	# Beule im Blech und was alles nicht mehr hineinpasste
	Feinbau.an(k, Transform3D(Basis.IDENTITY, Vector3(0.45, 0.7, 0.79)), func() -> void:
		k.klecks(Vector2.ZERO, Vector2(0.26, 0.2), 0.002, Color("#1d2a26"), 11)
		k.klecks(Vector2(-0.03, 0.03), Vector2(0.17, 0.13), 0.005, Color("#47625a"), 9)
		for i in 5:
			Feinbau.riss(k, Vector2.ZERO, TAU * i / 5.0 + 0.3, 0.34, 0.016, 0.007, Color("#101814"), 0))
	k.lache(Vector3(0.5, 0.012, 1.35), 0.42, Color("#4a4630"))
	_streu(k, 16, Rect2(-0.9, 0.95, 1.9, 0.8), 0.012, [Color("#d8d2c4"), Color("#8a7a5a"), Color("#5f8a4a"), Color("#c8702a")], Vector2(0.05, 0.14))
	# Bananenschale über der Kante
	for s: float in [-1.0, 0.0, 1.0]:
		k.rohr(Vector3(-0.6, 1.3, 0.74), Vector3(-0.6 + s * 0.09, 1.16, 0.83), 0.018, Color("#e0c040"), 5)


static func _imbiss(k: Kulisse) -> void:
	# Zwei breite Wischspuren über das Brett, vorn läuft es herunter
	for z: Array in [[-0.08, KETCHUP, 0.11], [0.08, SENF, 0.07]]:
		Feinbau.an(k, Feinbau.liegend(Vector3(0, 1.153, z[0])), func() -> void:
			for i in 9:
				k.klecks(Vector2(-1.0 + i * 0.25, sin(i * 1.3) * 0.03), Vector2(0.2, z[2]), 0.002 + i * 0.0006, k.schwanke(z[1], 0.08), 10))
	Feinbau.an(k, Transform3D(Basis.IDENTITY, Vector3(0, 1.13, 0.247)), func() -> void:
		for i in 7:
			k.schliere(Vector2(-0.95 + i * 0.3, 0.0), 0.022, Feinbau.rnd(k, 0.12, 0.42), 0.003, KETCHUP if i % 3 else SENF))
	# Umgefallene Flasche und Pommes am Boden
	Feinbau.an(k, Transform3D(Basis(Vector3.BACK, PI / 2.0), Vector3(0.9, 1.19, 0.02)), func() -> void: k.flasche(Vector3.ZERO, 0.22, 0.035, KETCHUP))
	_streu(k, 18, Rect2(-1.0, 0.32, 2.0, 0.6), 0.015, [Color("#e8c050"), Color("#d8a838")], Vector2(0.03, 0.08))
	k.lache(Vector3(0.3, 0.013, 0.55), 0.2, KETCHUP)


static func _theke(k: Kulisse) -> void:
	# Wo er entlangrutschte, steht nichts mehr: blanker Streifen, Bierlachen, Scherben
	Feinbau.an(k, Feinbau.liegend(Vector3(0, 1.135, 0.03)), func() -> void:
		for i in 12:
			k.klecks(Vector2(-1.5 + i * 0.27, sin(i * 1.1) * 0.04), Vector2(0.22, 0.13), 0.002 + i * 0.0005, k.schwanke(Color("#a8783a"), 0.06), 10))
	_streu(k, 20, Rect2(-1.6, -0.28, 3.3, 0.55), 1.14, [GLAS, GLAS.darkened(0.25)], Vector2(0.02, 0.06))
	_streu(k, 22, Rect2(-1.6, 0.5, 3.2, 0.8), 0.014, [GLAS, GLAS.darkened(0.25), Color("#c8a050")], Vector2(0.025, 0.08))
	k.lache(Vector3(1.5, 0.014, 0.85), 0.38, Color("#8a6428"))
	Feinbau.an(k, Transform3D(Basis.IDENTITY, Vector3(1.2, 1.02, 0.42)), func() -> void:
		for i in 3:
			Feinbau.riss(k, Vector2.ZERO, -0.7 - i * 0.8, 0.5, 0.018, 0.004)
		for i in 5:
			k.schliere(Vector2(-2.2 + i * 0.5, 0.05), 0.016, Feinbau.rnd(k, 0.15, 0.4), 0.003, Color("#c8963c")))


static func _klo(k: Kulisse) -> void:
	k.lache(Vector3(0.1, 0.012, 0.55), 0.5, NASS)
	k.lache(Vector3(-0.35, 0.014, 0.3), 0.22, NASS.lightened(0.08))
	# Ein Sprung in der Schüssel und die Brille daneben am Boden
	Feinbau.an(k, Transform3D(Basis.IDENTITY, Vector3(0.05, 0.42, 0.262)), func() -> void: Feinbau.riss(k, Vector2.ZERO, -1.4, 0.3, 0.012, 0.003, Color("#2a2a30")))
	var mitte := Vector3(0.46, 0.03, 0.62)
	for i in 14:
		var a := TAU * i / 16.0
		var b := TAU * (i + 1) / 16.0
		k.rohr(mitte + Vector3(cos(a) * 0.17, 0.0, sin(a) * 0.22), mitte + Vector3(cos(b) * 0.17, 0.0, sin(b) * 0.22), 0.026, Kloschuessel.BRILLE, 6)
	for i in 5:
		k.quader(Vector3(Feinbau.rnd(k, -0.4, 0.5), 0.016, Feinbau.rnd(k, 0.5, 1.0)), Vector3(0.11, 0.003, 0.11), Color("#ece8de"), 0.0, k.zufall.randf() * 90.0)


static func _fritteuse(k: Kulisse, kaputt: bool) -> void:
	# Zettel an der Wand darüber: Darin ist nichts heiß
	Feinbau.an(k, Transform3D(Basis.IDENTITY, Vector3(0, 1.52, -0.27)), func() -> void:
		BackstageRaum.zettel_mit(k, "\n".join(Texte.alle("schild.fritteuse")), Vector2.ZERO, Vector2(0.4, 0.26), -3.0))
	if not kaputt:
		return
	_streu(k, 34, Rect2(-0.42, -0.22, 0.84, 0.5), 1.135, [Color("#d8a24a"), Color("#c08a34"), Color("#f0d070")], Vector2(0.015, 0.05))
	_streu(k, 30, Rect2(-0.6, 0.45, 1.2, 0.9), 0.012, [Color("#d8a24a"), Color("#e8c050")], Vector2(0.02, 0.08))
	# Der Korb hängt verbogen über der Kante
	var korb := Color("#8d929c")
	for i in 5:
		k.rohr(Vector3(-0.12 + i * 0.06, 1.15, 0.24), Vector3(-0.1 + i * 0.05, 0.98, 0.31), 0.006, korb, 4)
	for y: float in [1.15, 1.07, 0.98]:
		k.rohr(Vector3(-0.13, y, 0.24 + (1.15 - y) * 0.4), Vector3(0.13, y, 0.24 + (1.15 - y) * 0.4), 0.007, korb, 4)
	k.rohr(Vector3(0.1, 1.15, 0.24), Vector3(0.26, 1.24, 0.1), 0.01, Color("#2a262e"), 5)
	Feinbau.an(k, Transform3D(Basis.IDENTITY, Vector3(-0.1, 0.9, 0.3)), func() -> void:
		for i in 4:
			k.schliere(Vector2(-0.15 + i * 0.1, 0.0), 0.016, Feinbau.rnd(k, 0.1, 0.35), 0.004, Color("#c89a3a")))


static func _thron(k: Kulisse) -> void:
	k.lache(Vector3(0.1, 0.014, 0.9), 0.5, NASS)
	# Die Krone ist ihm vom Kopf gerollt
	var gold := Color("#d8a428")
	Feinbau.an(k, Transform3D(Basis(Vector3.BACK, 0.35), Vector3(0.5, 0.03, 0.75)), func() -> void:
		for i in 10:
			var a := TAU * i / 10.0
			var b := TAU * (i + 1) / 10.0
			var von := Vector3(cos(a), 0, sin(a)) * 0.11
			var bis := Vector3(cos(b), 0, sin(b)) * 0.11
			k.viereck(von, bis, bis + Vector3.UP * 0.05, von + Vector3.UP * 0.05, gold)
			k.viereck(bis, von, von + Vector3.UP * 0.05, bis + Vector3.UP * 0.05, gold.darkened(0.2))
			if i % 2 == 0:
				k.rohr(von + Vector3.UP * 0.05, von * 1.15 + Vector3.UP * 0.12, 0.014, gold, 4))
	for i in 7:
		k.quader(Vector3(Feinbau.rnd(k, -0.6, 0.5), 0.018, Feinbau.rnd(k, 0.6, 1.2)), Vector3(0.11, 0.003, 0.11), Color("#ece8de"), 0.0, k.zufall.randf() * 90.0)


static func _eiswanne(k: Kulisse) -> void:
	for i in 6:
		var w := TAU * i / 6.0 + 0.4
		k.lache(Vector3(cos(w) * 1.35, 0.012 + i * 0.001, sin(w) * 0.92), Feinbau.rnd(k, 0.2, 0.42), NASS.lightened(0.1))
	for i in 34:
		var w := k.zufall.randf() * TAU
		var g := Feinbau.rnd(k, 0.05, 0.11)
		k.quader(Vector3(cos(w) * Feinbau.rnd(k, 1.25, 1.8), 0.012, sin(w) * Feinbau.rnd(k, 0.8, 1.3)), Vector3.ONE * g, Color("#e4f4fc").darkened(k.zufall.randf() * 0.16), 0.01, k.zufall.randf() * 90.0)
	k.dose(Vector3(0.7, 0.0, 1.05), Color("#3a8a4a"), true, 40.0)
	k.dose(Vector3(-0.9, 0.0, 1.15), Color("#c83a3a"), true, 110.0)


static func _trommel(k: Kulisse) -> void:
	# Loch im Fell mit Fetzen ringsum
	Feinbau.an(k, Transform3D(Basis.IDENTITY, Vector3(0, 0.36, 0.63)), func() -> void:
		k.klecks(Vector2.ZERO, Vector2(0.25, 0.25), 0.002, DUNKEL, 15)
		for i in 11:
			var w := TAU * i / 11.0
			var r := Vector2.from_angle(w) * 0.27
			var q := r.orthogonal().normalized() * 0.06
			var spitze := Vector3(r.x * 0.55, r.y * 0.55, 0.05 + 0.07 * k.zufall.randf())
			Feinbau.blatt(k, Vector3(r.x - q.x, r.y - q.y, 0.006), Vector3(r.x + q.x, r.y + q.y, 0.006), spitze, Vector3.BACK, Color("#efe6d4"), true)
		for i in 3:
			Feinbau.riss(k, Vector2.from_angle(i * 2.1) * 0.22, i * 2.1, 0.12, 0.01, 0.007, DUNKEL, 0))


static func _popcorn(k: Kulisse) -> void:
	_streu(k, 60, Rect2(-0.7, 0.3, 1.4, 1.0), 0.012, [Color("#fff0c0"), Color("#f0c860")], Vector2(0.03, 0.06))


# --- Andenken -------------------------------------------------------------

## Was nach dem Abgang am Kopf hängt: Klobrille, Frittierkorb, Popcorn, Torte, T-Shirt
static func andenken(art: String, f: Figur) -> void:
	if not art in ["klo", "fritteuse", "popcorn", "buffet", "kleiderstange", "imbiss"] or f.skelett == null or f.has_meta("andenken"):
		return
	f.set_meta("andenken", art)
	var n := MeshInstance3D.new()
	n.mesh = Kulisse.hole("andenken_" + art, 7, func(k: Kulisse) -> void: _male_andenken(k, art)).matt
	n.material_override = Materialien.hole("Kulisse")
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.visibility_range_end = 25.0
	f.am_kopf(n, Vector3.ZERO)


## Ursprung am Halsansatz, das Gesicht schaut nach −z
static func _male_andenken(k: Kulisse, art: String) -> void:
	k.streuung = 0.06
	match art:
		"klo":
			for i in 18:
				var a := TAU * i / 18.0
				var b := TAU * (i + 1) / 18.0
				k.rohr(Vector3(cos(a) * 0.16, 0.02 - sin(a) * 0.05, sin(a) * 0.2), Vector3(cos(b) * 0.16, 0.02 - sin(b) * 0.05, sin(b) * 0.2), 0.026, Kloschuessel.BRILLE, 6)
		"fritteuse":
			for i in 9:
				var w := TAU * i / 9.0
				k.rohr(Vector3(cos(w) * 0.13, 0.32, sin(w) * 0.13), Vector3(cos(w) * 0.13, 0.17, sin(w) * 0.13), 0.005, Color("#a0a5ae"), 4)
			for y: float in [0.17, 0.25, 0.32]:
				for i in 9:
					k.rohr(Vector3(cos(TAU * i / 9.0) * 0.13, y, sin(TAU * i / 9.0) * 0.13), Vector3(cos(TAU * (i + 1) / 9.0) * 0.13, y, sin(TAU * (i + 1) / 9.0) * 0.13), 0.005, Color("#a0a5ae"), 4)
			k.rohr(Vector3(0.0, 0.3, 0.13), Vector3(0.03, 0.36, 0.34), 0.009, Color("#2a262e"), 5)
		"popcorn":
			for i in 26:
				var w := k.zufall.randf() * TAU
				k.quader(Vector3(cos(w) * Feinbau.rnd(k, 0.02, 0.12), Feinbau.rnd(k, 0.26, 0.31), sin(w) * Feinbau.rnd(k, 0.02, 0.12)), Vector3.ONE * Feinbau.rnd(k, 0.03, 0.05), Color("#fff0c0") if i % 4 else Color("#f0c860"), 0.01, k.zufall.randf() * 90.0)
		"buffet":
			k.drehteil(Vector3(0.02, 0.27, 0.0), [[0.0, 0.13], [0.03, 0.14], [0.06, 0.09], [0.08, 0.0]], Color("#f4e8d8"), 10, Basis(Vector3.BACK, 0.15))
			k.kugel(Vector3(0.03, 0.36, 0.0), 0.022, Color("#c8202a"))
			for i in 5:
				k.rohr(Vector3(-0.1 + i * 0.05, 0.27, -0.12), Vector3(-0.1 + i * 0.05, Feinbau.rnd(k, 0.12, 0.22), -0.135), 0.012, Color("#f4e8d8"), 5)
		"kleiderstange":
			# Bügel um den Hals, das Hemd hängt noch halb daran
			k.rohr(Vector3(-0.22, 0.0, 0.06), Vector3(0.22, 0.02, 0.06), 0.008, Color("#c8ccd4"), 5)
			k.rohr(Vector3(-0.22, 0.0, 0.06), Vector3(0.0, 0.1, 0.1), 0.008, Color("#c8ccd4"), 5)
			k.rohr(Vector3(0.22, 0.02, 0.06), Vector3(0.0, 0.1, 0.1), 0.008, Color("#c8ccd4"), 5)
			for s: float in [-1.0, 1.0]:
				Feinbau.blatt(k, Vector3(s * 0.21, 0.01, 0.07), Vector3(s * 0.02, 0.06, 0.1), Vector3(s * 0.15, -0.34, 0.13), Vector3.BACK, Color("#c83a6a"), true)
		"imbiss":
			for z: Array in [[-0.03, KETCHUP], [0.03, SENF]]:
				for i in 7:
					k.kugel(Vector3(-0.09 + i * 0.03, 0.285 - absf(i - 3) * 0.006, z[0] + sin(i * 2.0) * 0.015), 0.02, z[1])
