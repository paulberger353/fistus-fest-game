class_name HallenFein
## Zweite Schicht Kleinteile in Halle und Raucherhof: Wandschmuck, geprägte Blechdecke, Papierketten, Wabenkugeln, Fassungen an
## den Lichterketten, Maserung, Rahmen der Leuchtplatten. Verteilt und gebacken wird über RaumFein.

## Freie Rechtecke je Wand, x und y in Wandlage wie in ClubKulisse.links, rechts, hinten und vorn
const FREI := {
	"links": [Rect2(-11.45, 3.75, 2.75, 2.4), Rect2(10.05, 3.45, 1.4, 2.95), Rect2(-4.2, 4.35, 1.45, 1.7), Rect2(-1.9, 3.85, 1.1, 2.05), Rect2(7.65, 2.4, 3.25, 0.65), Rect2(2.2, 4.8, 1.5, 1.4), Rect2(6.6, 5.4, 2.2, 0.8), Rect2(-5.65, 2.4, 2.4, 0.65), Rect2(7.2, 3.85, 1.25, 1.05), Rect2(-5.25, 3.85, 1.05, 1.25), Rect2(-8.7, 5.75, 2.7, 0.45), Rect2(-11.45, 1.85, 1.0, 1.2), Rect2(-8.15, 4.1, 1.4, 0.8), Rect2(8.8, 4.15, 1.1, 0.85), Rect2(4.45, 5.05, 0.8, 1.15), Rect2(1.3, 4.8, 0.65, 1.4)],
	"rechts": [Rect2(-1.85, 3.95, 7.25, 2.55), Rect2(-10.95, 3.35, 4.9, 3.15), Rect2(6.0, 4.1, 2.7, 2.4), Rect2(-5.6, 3.3, 1.5, 3.2), Rect2(-1.15, 2.6, 2.3, 1.35), Rect2(-4.1, 5.25, 2.25, 1.25), Rect2(-10.0, 0.65, 3.55, 0.4), Rect2(-8.4, 1.85, 1.15, 1.2), Rect2(-11.45, 3.45, 0.45, 3.05), Rect2(6.2, 0.35, 1.75, 0.7), Rect2(10.65, 5.05, 0.8, 1.45), Rect2(-4.1, 3.3, 0.75, 1.5), Rect2(-5.55, 0.45, 1.85, 0.6), Rect2(1.15, 1.85, 0.8, 1.2), Rect2(-5.65, 1.5, 0.6, 1.55), Rect2(-4.15, 1.75, 0.7, 1.3)],
	"hinten": [Rect2(-4.0, 5.2, 2.8, 1.0), Rect2(-14.25, 5.5, 3.0, 0.7), Rect2(9.75, 5.6, 2.85, 0.6), Rect2(-13.2, 4.45, 1.75, 0.85), Rect2(-2.3, 4.35, 1.7, 0.85), Rect2(-5.5, 2.5, 2.55, 0.55), Rect2(10.65, 2.6, 3.1, 0.45), Rect2(2.85, 4.05, 2.0, 0.65), Rect2(13.25, 4.15, 1.2, 1.0), Rect2(5.85, 3.9, 0.8, 1.5), Rect2(11.4, 3.85, 0.65, 1.75), Rect2(-13.3, 0.3, 2.8, 0.4), Rect2(-8.35, 4.05, 0.5, 2.15), Rect2(12.7, 5.6, 1.75, 0.6), Rect2(-7.05, 3.85, 1.6, 0.65), Rect2(6.95, 3.85, 0.95, 1.05)],
	"vorn_w": [Rect2(-14.4, 3.35, 4.9, 3.15), Rect2(-9.5, 3.45, 1.0, 2.3), Rect2(-11.65, 1.25, 0.55, 1.8), Rect2(-14.45, 0.6, 1.35, 0.45), Rect2(-14.45, 1.25, 1.0, 0.4), Rect2(-8.9, 5.75, 0.4, 0.75), Rect2(-11.1, 1.25, 0.6, 0.45), Rect2(-12.5, 1.25, 0.4, 0.6)],
	"vorn_o": [Rect2(9.65, 3.8, 4.35, 2.45), Rect2(9.25, 2.6, 3.85, 0.45), Rect2(8.5, 4.45, 1.15, 1.3), Rect2(14.05, 3.45, 0.4, 3.05), Rect2(12.3, 3.35, 1.65, 0.45), Rect2(12.35, 1.8, 0.8, 0.8), Rect2(8.55, 3.35, 0.65, 0.8), Rect2(9.15, 1.65, 0.5, 0.9), Rect2(12.05, 1.25, 1.05, 0.4), Rect2(12.45, 0.3, 0.65, 0.6), Rect2(8.5, 5.75, 0.4, 0.75), Rect2(8.5, 2.5, 0.45, 0.6), Rect2(9.2, 0.3, 0.45, 0.55), Rect2(13.15, 0.3, 0.5, 0.4), Rect2(11.95, 1.65, 0.4, 0.4), Rect2(9.25, 4.05, 0.4, 0.4)]}
const HOF := {
	"n": [Rect2(-0.9, 0.5, 1.3, 1.45), Rect2(-4.95, 0.5, 2.35, 0.65), Rect2(-6.8, 0.05, 0.45, 2.75), Rect2(-0.9, 2.1, 1.65, 0.65), Rect2(4.15, 0.2, 1.85, 0.5), Rect2(1.85, 0.2, 1.25, 0.65), Rect2(0.95, 1.2, 0.7, 1.1), Rect2(2.95, 0.95, 0.5, 1.35), Rect2(-6.35, 1.95, 0.7, 0.8), Rect2(4.15, 0.9, 1.2, 0.45), Rect2(0.4, 1.05, 0.45, 1.05), Rect2(-1.65, 0.5, 0.75, 0.6), Rect2(3.6, 1.35, 0.45, 0.95), Rect2(-3.75, 2.35, 0.9, 0.45), Rect2(-4.4, 0.05, 0.85, 0.45), Rect2(-2.45, 0.75, 0.5, 0.5)],
	"s": [Rect2(-3.35, 1.15, 2.35, 1.6), Rect2(0.7, 0.25, 1.8, 1.25), Rect2(1.4, 1.65, 1.35, 1.1), Rect2(4.1, 1.55, 1.15, 1.2), Rect2(2.95, 0.25, 1.25, 1.1), Rect2(-0.1, 0.1, 0.7, 1.45), Rect2(-5.25, 0.1, 0.9, 1.0), Rect2(-5.2, 1.5, 0.6, 1.3), Rect2(-0.8, 1.65, 0.7, 1.1), Rect2(-2.4, 0.35, 0.75, 0.7), Rect2(4.2, 0.05, 0.45, 0.95), Rect2(-4.25, 0.95, 0.9, 0.45), Rect2(-1.0, 1.0, 0.4, 0.65), Rect2(2.5, 0.05, 0.45, 0.5), Rect2(-0.55, 0.35, 0.45, 0.5), Rect2(2.5, 0.85, 0.45, 0.45)],
	"o": [Rect2(-7.2, 0.6, 0.85, 2.15), Rect2(-6.35, 0.2, 2.8, 1.25), Rect2(-5.05, 1.9, 1.25, 0.85), Rect2(-1.3, 2.1, 1.2, 0.65), Rect2(0.1, 1.8, 1.05, 0.95), Rect2(0.0, 0.2, 2.8, 0.95), Rect2(2.55, 1.4, 1.45, 0.95), Rect2(6.0, 0.25, 0.85, 2.5), Rect2(2.4, 2.35, 1.15, 0.4), Rect2(3.8, 2.35, 1.15, 0.4), Rect2(6.85, 0.2, 0.45, 1.2), Rect2(6.85, 1.6, 0.4, 1.15)]}
const ZIEGEL := 0.046
const DECKE := 7.0
const TANZ := Rect2(-6.0, -8.0, 12.0, 10.0)


static func waende(k: Kulisse) -> void:
	var nr := 0
	for s: String in FREI:
		({"links": ClubKulisse.links, "rechts": ClubKulisse.rechts, "hinten": ClubKulisse.hinten, "vorn_w": ClubKulisse.vorn, "vorn_o": ClubKulisse.vorn}[s] as Callable).call(k)
		for f: Rect2 in FREI[s]:
			nr += 1
			if f.end.y < 1.15:
				_kassetten(k, f)
			elif f.position.y > 3.2:
				Wandwerk.fuelle(k, f, ZIEGEL, ["platten", "faecher", "fotos", "stern", "gitarren", "platten", "hauben"], nr, 0.85)
			else:
				Wandwerk.fuelle(k, f, ZIEGEL, ["fotos", "paesse", "platten", "kruege"], nr, 0.85)


## Geschnitzte Felder auf der Täfelung, je Brett eines
static func _kassetten(k: Kulisse, f: Rect2) -> void:
	var n := maxi(1, roundi(f.size.x / 0.34))
	var b := f.size.x / n
	for i in n:
		var a := f.position + Vector2(i * b + 0.03, 0.03)
		var e := f.position + Vector2((i + 1) * b - 0.03, f.size.y - 0.03)
		BackstageWindfang.leistenrahmen(k, a, e, [[0.0, 0.03], [0.0, 0.054], [0.01, 0.06], [0.022, 0.056], [0.034, 0.043]], k.schwanke(ClubKulisse.HOLZ, 0.1))
		var m := (a + e) / 2.0
		var h := (e - a) / 2.0 - Vector2(0.05, 0.05)
		if h.y < 0.06:
			continue
		# Raute mit Blatt oben und unten
		for s: float in [-1.0, 1.0]:
			for q: float in [-1.0, 1.0]:
				Feinbau.blatt(k, Vector3(m.x, m.y, 0.06), Vector3(m.x + s * h.x, m.y, 0.045), Vector3(m.x, m.y + q * h.y * 0.5, 0.045), Vector3.BACK, ClubKulisse.HOLZ.lightened(0.12 if q > 0 else 0.02))
				Feinbau.blatt(k, Vector3(m.x, m.y + q * h.y * 0.55, 0.046), Vector3(m.x + s * h.x * 0.5, m.y + q * h.y * 0.75, 0.05), Vector3(m.x, m.y + q * h.y, 0.046), Vector3.BACK, ClubKulisse.HOLZ.lightened(0.16 if s > 0 else 0.0))
		k.kugel(Vector3(m.x, m.y, 0.06), 0.014, ClubKulisse.MESSING, 8)


static func decke(k: Kulisse) -> void:
	k.stelle(Vector3.ZERO)
	Wandwerk.blechdecke(k, Rect2(-14.85, -11.85, 29.7, 23.7), DECKE, Color("#4a3c46"), 0.8)


static func schmuck(k: Kulisse) -> void:
	k.stelle(Vector3.ZERO)
	# Birnen wie in ClubKulisse._decke
	for c: Array in [[Vector3(-14.8, 6.35, 3.4), Vector3(-5, 5.6, 6.4)], [Vector3(-5, 5.6, 6.4), Vector3(4, 5.6, 3.6)], [Vector3(4, 5.6, 3.6), Vector3(14.8, 4.7, 5.6)], [Vector3(-14.8, 6.45, 9.6), Vector3(-6, 6.4, 9.4)],
			[Vector3(-6, 6.4, 9.4), Vector3(3, 5.6, 7.4)], [Vector3(3, 5.6, 7.4), Vector3(14.8, 6.4, 10.6)], [Vector3(-9, 6.45, 11.7), Vector3(1, 6.45, 11.7)]]:
		Wandwerk.fassungen(k, c[0], c[1], 0.55, 0.46)
	# Papierketten von Träger zu Träger, zwischen den Lüftungsrohren und an den Seiten
	var nr := 0
	for z: float in [2.9, 4.9, 6.9, 8.8, 10.9]:
		Wandwerk.papierkette(k, Vector3(-8.5, 6.55, z), Vector3(0, 6.55, z + 0.5), 0.45, nr)
		Wandwerk.papierkette(k, Vector3(0, 6.55, z + 0.5), Vector3(8.5, 6.55, z), 0.45, nr + 3)
		nr += 1
	for z: float in [-7.2, -5.4, -1.2, 0.8]:
		Wandwerk.papierkette(k, Vector3(-5.9, 6.6, z), Vector3(5.9, 6.6, z + 0.6), 0.16, nr)
		nr += 1
	for s: float in [-1.0, 1.0]:
		for i in 11:
			Wandwerk.papierkette(k, Vector3(s * 14.7, 6.5, -10.6 + i * 2.1), Vector3(s * 9.8, 6.5, -9.7 + i * 2.1), 0.3, nr)
			nr += 1
	for i in 22:
		var x := -8.0 + (i * 37 % 17)
		var z: float = [3.9, 5.9, 7.8, 9.9, -10.2][i % 5]
		Wandwerk.wabenkugel(k, Vector3(x, 5.75 + (i % 3) * 0.18, z), 0.17 + (i * 5 % 4) * 0.035, DECKE - 0.02, Wandwerk.FEST[i % 7])
	for s: float in [-1.0, 1.0]:
		for i in 6:
			Wandwerk.wabenkugel(k, Vector3(s * (11.6 + (i % 2) * 1.4), 5.85 + (i % 3) * 0.12, -9.4 + i * 3.7), 0.2, DECKE - 0.02, Wandwerk.FEST[(i * 3 + 2) % 7])


static func boden(k: Kulisse) -> void:
	k.stelle(Vector3.ZERO)
	Wandwerk.maserung(k, Rect2(-14.7, -11.7, 29.4, 23.4), 0.0148, Color("#6a4632"), 9000, false, [TANZ.grow(0.2)] as Array[Rect2])
	# Leuchtplatten: Rahmen aus Blech in den Fugen, Schrauben an jeder Kreuzung, Gummiprofil
	for i in 13:
		k.quader(Vector3(-6.0 + i, 0.004, -3.0), Vector3(0.036, 0.021, 10.0), Color("#3a3640"), 0.005)
	for j in 11:
		k.quader(Vector3(0, 0.004, -8.0 + j), Vector3(12.0, 0.0205, 0.036), Color("#3a3640"), 0.005)
	for i in 13:
		for j in 11:
			var o := Vector3(-6.0 + i, 0.0245, -8.0 + j)
			k.drehteil(o, [[0.0, 0.034], [0.003, 0.03], [0.004, 0.0]], ClubKulisse.STAHL, 8)
			k.kasten(o + Vector3.UP * 0.0042, Vector3(0.03, 0.001, 0.005), ClubKulisse.SCHWARZ, Basis(Vector3.UP, i * 1.3 + j))
			k.kasten(o + Vector3.UP * 0.0042, Vector3(0.005, 0.0012, 0.03), ClubKulisse.SCHWARZ, Basis(Vector3.UP, i * 1.3 + j))
	for i in 12:
		for j in 10:
			for e: Vector2 in Feinbau.ecken(Vector2(-5.5 + i, -7.5 + j), Vector2(0.96, 0.96), 0.07):
				k.drehteil(Vector3(e.x, 0.022, e.y), [[0.0, 0.016], [0.002, 0.014], [0.0021, 0.0]], MoebelFein.CHROM, 7)


static func hof(k: Kulisse) -> void:
	var nr := 0
	for w: Array in [["n", Vector3(22, 0, -6.8), 0.0], ["s", Vector3(23.5, 0, 11.8), 180.0], ["o", Vector3(28.8, 0, 2.5), -90.0]]:
		k.stelle(w[1], w[2])
		for f: Rect2 in HOF[w[0]]:
			nr += 1
			if f.end.y < 1.3:
				Wandwerk.fuelle(k, f, 0.0185, ["putz"], nr, 0.4)
			else:
				Wandwerk.fuelle(k, f, 0.0185, ["faecher", "ventile", "stern", "spulen"], nr, 0.75)
	k.stelle(Vector3.ZERO)
	Wandwerk.beton(k, Rect2(15.3, -6.7, 13.4, 18.4), 0.0137, Color("#3a3a42"), 9000)
	for i in 7:
		Wandwerk.papierkette(k, Vector3(15.3, 3.9, -5.6 + i * 2.6), Vector3(22.0, 4.5, -4.6 + i * 2.4), 0.5, i)
		Wandwerk.papierkette(k, Vector3(22.0, 4.5, -4.6 + i * 2.4), Vector3(28.7, 3.2, -5.2 + i * 2.5), 0.4, i + 3)
