class_name BuehnenseitenFein
## Feines neben, über und unter der Hauptbühne der Zone 4: Seitenbühnen, Lichtbrücke, Unterbühne und die hängenden Boxen,
## die auch in Zone 2 vor der Bühne hängen. Maße aus BuehnenPlan und BuehnenKulisse. Keine Kollision, kein Schatten.

const B := BuehnenPlan.BODEN
const O := BuehnenPlan.OBEN
const U := BuehnenPlan.UNTEN
const STAHL := ClubKulisse.STAHL
const SCHWARZ := ClubKulisse.SCHWARZ
const MESSING := ClubKulisse.MESSING
const CHROM := MoebelFein.CHROM
const HOLZ := Color("#6b4a30")
const KREPP := Color("#e8e0d0")


static func _r(k: Kulisse, a: float, b: float) -> float:
	return k.zufall.randf_range(a, b)


# --- Hängende Boxen --------------------------------------------------------------

## Vier Boxen an einer Kette: Gitter, Flugrahmen, Bolzen, Winkelschienen, Kabel, Kettenzug. lage steht auf der obersten
static func _ampel(k: Kulisse, s: float, oben: Vector3, kipp: float, tief: float, toener: int, seil: Vector3) -> void:
	for i in 4:
		k.stelle(oben + Vector3(0, -i * 0.42, -i * i * 0.03), -s * 8.0, i * kipp)
		var v := tief / 2.0
		# Rahmen vor der Front, dazwischen feines Gitter aus Stäben
		BackstageWindfang.leistenrahmen(k, Vector2(-0.49, 0.012), Vector2(0.49, 0.388), [[0.0, 0.0], [0.0, v + 0.058], [0.014, v + 0.062], [0.026, v + 0.045]], SCHWARZ.lightened(0.1))
		for j in 38:
			k.kasten(Vector3(-0.455 + j * 0.0246, 0.2, v + 0.05), Vector3(0.0035, 0.33, 0.0035), Color("#3a3844"))
		for j in 13:
			k.kasten(Vector3(0, 0.045 + j * 0.0258, v + 0.053), Vector3(0.93, 0.003, 0.003), Color("#44424e"))
		k.quader(Vector3(0.0, 0.18, v + 0.053), Vector3(0.13, 0.034, 0.008), MESSING, 0.002)
		for seite: float in [-1.0, 1.0]:
			# Lochschiene mit Bolzen und Splint, Griffmulde, Kantenblech
			k.stelle(oben + Vector3(0, -i * 0.42, -i * i * 0.03), -s * 8.0, i * kipp)
			k.lage = k.lage * Transform3D(Basis(Vector3.UP, seite * PI / 2.0), Vector3(seite * 0.5, 0, 0))
			for x: float in [-v + 0.07, v - 0.07]:
				k.quader(Vector3(x, -0.03, 0.004), Vector3(0.045, 0.46, 0.012), STAHL, 0.003)
				for j in 5:
					k.klecks(Vector2(x, 0.05 + j * 0.075), Vector2(0.008, 0.008), 0.0165, Color("#15131a"), 8)
				for y: float in [0.0, 0.39]:
					Feinbau.schraube(k, Vector2(x, y), 0.016, 0.013, CHROM)
				k.rohr(Vector3(x, 0.0, 0.03), Vector3(x + 0.03, -0.06, 0.034), 0.0022, CHROM, 4)
			k.quader(Vector3(0, 0.14, 0.001), Vector3(0.18, 0.1, 0.008), SCHWARZ.lightened(0.04), 0.004)
			k.rohr(Vector3(-0.06, 0.19, 0.024), Vector3(0.06, 0.19, 0.024), 0.009, STAHL, 8)
			Feinbau.aufkleber(k, Vector2(_r(k, -0.06, 0.06), 0.32), 0.07, 0.0015)
		# Hinten Anschlüsse und die Kabelschleife zur nächsten
		k.stelle(oben + Vector3(0, -i * 0.42, -i * i * 0.03), -s * 8.0, i * kipp)
		k.lage = k.lage * Transform3D(Basis(Vector3.UP, PI), Vector3(0, 0, -v))
		k.quader(Vector3(0, 0.09, 0.002), Vector3(0.36, 0.22, 0.01), STAHL.darkened(0.35), 0.003)
		for j in 11:
			k.quader(Vector3(-0.15 + j * 0.016, 0.11, 0.01), Vector3(0.005, 0.18, 0.02), SCHWARZ.lightened(0.1))
		for j in 2:
			Feinbau.an(k, Transform3D(Basis(Vector3.RIGHT, PI / 2.0), Vector3(0.08 + j * 0.06, 0.2, 0.01)), func() -> void:
				k.drehteil(Vector3.ZERO, [[0.0, 0.022], [0.006, 0.022], [0.008, 0.015], [0.045, 0.013]], CHROM.darkened(0.2), 10))
		if i < 3:
			Feinbau.kabel(k, [Vector3(0.14, 0.2, 0.055), Vector3(0.2, -0.02, 0.09), Vector3(0.08, -0.22, 0.05)], 0.008, SCHWARZ, 0.015, false)
	# Flugrahmen, Schäkel, Kettenzug und Kette
	k.stelle(oben + Vector3(0, 0.43, 0), -s * 8.0)
	for x: float in [-0.46, 0.46]:
		k.quader(Vector3(x, 0, 0), Vector3(0.05, 0.06, tief + 0.16), STAHL.lightened(0.05), 0.006)
		for j in 7:
			k.kasten(Vector3(x, 0.0615, -tief / 2.0 + j * tief / 6.0), Vector3(0.018, 0.002, 0.018), Color("#15131a"))
	for z: float in [-tief / 2.0 + 0.04, tief / 2.0 - 0.04]:
		k.quader(Vector3(0, 0.004, z), Vector3(0.94, 0.05, 0.05), STAHL.lightened(0.05), 0.006)
	k.stelle(Vector3.ZERO)
	var fuss := oben + Vector3(0, 0.49, 0)
	var d := (seil - fuss).normalized()
	var n := int(fuss.distance_to(seil) / 0.05)
	for j in n:
		var p := fuss + d * (j + 0.5) * 0.05
		k.kasten(p, Vector3(0.022, 0.05, 0.007), CHROM.darkened(0.15), Basis(Vector3.UP, PI / 2.0 * (j % 2)))
	k.drehteil(fuss + d * 0.3, [[0.0, 0.05], [0.02, 0.09], [0.2, 0.09], [0.24, 0.05]], Color("#d8a030"), 12)
	for j in 5:
		k.drehteil(fuss + d * 0.3 + Vector3.UP * (0.04 + j * 0.034), [[0.0, 0.094], [0.008, 0.094]], SCHWARZ, 12)
	Feinbau.kabel(k, [oben + Vector3(0.1, 0.3, -tief / 2.0 - 0.06), fuss + Vector3(0.1, 0.4, -0.05), seil + Vector3(0.06, 0, 0)], 0.012, SCHWARZ, 0.03, false)
	Feinbau.kabel(k, [oben + Vector3(0.14, 0.3, -tief / 2.0 - 0.06), fuss + Vector3(0.14, 0.5, -0.05), seil + Vector3(0.1, 0, 0)], 0.008, Color("#7a2f2a"), 0.05, false)


static func haenger_klub(k: Kulisse) -> void:
	for s: float in [-1.0, 1.0]:
		_ampel(k, s, Vector3(s * 6.7, 5.4, -12.55), 7.0, 0.55, 2, Vector3(s * 6.7, 6.5, -12.4))


static func haenger_fest(k: Kulisse) -> void:
	for s: float in [-1.0, 1.0]:
		_ampel(k, s, Vector3(s * 7.0, 4.1, -11.75), 7.0, 0.5, 1, Vector3(s * 7.0, 7.5, -12.8))


# --- Seitenbühnen ------------------------------------------------------------------

## Gitterstufen, Nieten und Schellen am Geländer. a und b auf dem Boden wie in ClubUmbau.gelaender
static func gelaender(k: Kulisse, a: Vector3, b: Vector3, lack := Color("#2f2c36")) -> void:
	var n := maxi(1, roundi(a.distance_to(b) / 0.17))
	var d := (b - a).normalized()
	var flach := Vector3(d.x, 0, d.z).normalized()
	var quer := flach.cross(Vector3.UP)
	var dreh := atan2(flach.x, flach.z)
	for i in n + 1:
		var p := a.lerp(b, float(i) / n)
		if i % 11 == 0 or i == n:
			# Pfosten: Fußplatte mit Schrauben, Kappe, Schelle
			k.kasten(p + Vector3(0, 0.008, 0), Vector3(0.13, 0.014, 0.13), lack.lightened(0.12), Basis(Vector3.UP, dreh))
			for e: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
				k.drehteil(p + quer * e.x * 0.048 + flach * e.y * 0.048 + Vector3.UP * 0.015, [[0.0, 0.009], [0.008, 0.008]], CHROM, 6)
			k.kasten(p + Vector3(0, 1.02, 0), Vector3(0.082, 0.03, 0.082), lack.lightened(0.2), Basis(Vector3.UP, dreh))
			for s: float in [-1.0, 1.0]:
				k.kugel(p + Vector3(0, 0.98, 0) + quer * s * 0.032, 0.009, CHROM, 6)
		else:
			# Zierhülsen an jedem Stab
			for y: float in [0.5, 0.56]:
				k.drehteil(p + Vector3(0, y, 0), [[0.0, 0.016], [0.008, 0.021], [0.022, 0.021], [0.03, 0.016]], lack.lightened(0.22), 8)
			if i % 2 == 0:
				k.kugel(p + Vector3(0, 0.79, 0), 0.02, MESSING.darkened(0.1), 7)
		if i < n and i % 3 == 0:
			k.kugel(p + Vector3(0, 0.962, 0) + d * 0.085 + quer * 0.017, 0.007, CHROM, 5)
			k.kugel(p + Vector3(0, 0.962, 0) + d * 0.085 - quer * 0.017, 0.007, CHROM, 5)
	# Handlauf: Maserung, Kerben, Aufkleber auf dem oberen Rand
	var lang := a.distance_to(b)
	for i in int(lang * 5.0):
		var t := k.zufall.randf()
		var b2 := Basis(Vector3.UP, dreh)
		if absf(d.y) < 0.1:
			k.kasten(a.lerp(b, t) + Vector3(0, 1.0755, 0) + quer * _r(k, -0.03, 0.03), Vector3(0.004, 0.001, _r(k, 0.05, 0.22)), Color("#4a3020") if i % 3 else Color("#b88a5a"), b2)


## Trittkanten und Riffel auf einer Treppe aus ClubUmbau.stufen
static func stufen(k: Kulisse, unten: Vector3, oben: Vector3, breite: float, ton: Color, gitter: bool) -> void:
	var weg := oben - unten
	var n := roundi(weg.y / 0.168)
	var flach := Vector3(weg.x, 0, weg.z)
	var f := flach.normalized()
	var tief := flach.length() / n
	var b := Basis(Vector3.UP, atan2(f.x, f.z))
	var quer := f.cross(Vector3.UP)
	for i in n:
		var p := unten + flach * (i + 0.5) / n + Vector3.UP * weg.y * (i + 0.72) / n
		if gitter:
			for j in int(breite / 0.055):
				k.kasten(p + quer * (-breite / 2.0 + 0.03 + j * 0.055) + Vector3(0, -0.018, 0), Vector3(0.005, 0.022, tief * 0.95), ton.darkened(0.1), b)
			for j in int(breite / 0.05):
				k.kasten(p + quer * (-breite / 2.0 + 0.025 + j * 0.05) - f * tief * 0.5 + Vector3(0, 0.0115, 0), Vector3(0.022, 0.003, 0.02), ton.lightened(0.32), b)
		else:
			for j in 5:
				k.kasten(p + f * (0.03 + j * 0.008 - tief * 0.5) + Vector3(0, 0.0012, 0), Vector3(breite * 0.96, 0.0024, 0.004), Color("#2a2326"), b)
			for s: float in [-0.44, -0.15, 0.15, 0.44]:
				k.kugel(p + quer * s * breite - f * tief * 0.5 + Vector3(0, 0.004, 0), 0.006, MESSING.lightened(0.25), 5)
			for j in 4:
				k.kasten(p + quer * _r(k, -0.45, 0.45) * breite + f * _r(k, 0.0, 0.3) * tief + Vector3(0, 0.0008, 0), Vector3(_r(k, 0.03, 0.14), 0.0014, 0.004), ton.darkened(0.35), b * Basis(Vector3.UP, _r(k, -0.8, 0.8)))


## Was beide Seiten gemeinsam haben: Wände, Treppen, Geländer, Boden
static func _seite(k: Kulisse, s: float, wand: Color) -> void:
	k.stelle(Vector3.ZERO)
	var a := BuehnenPlan.AB
	var x := s * BuehnenPlan.AUF
	var innen := s * (BuehnenPlan.AUF - BuehnenPlan.AUF_BREIT / 2.0)
	var steil := (O - B) / (BuehnenPlan.AUF_BIS - BuehnenPlan.AUF_VON)
	stufen(k, Vector3(x, B, BuehnenPlan.AUF_VON), Vector3(x, O, BuehnenPlan.AUF_BIS), BuehnenPlan.AUF_BREIT - 0.1, BuehnenPlan.GITTER, true)
	gelaender(k, Vector3(innen, B, BuehnenPlan.AUF_VON - 0.1), Vector3(innen, B, BuehnenPlan.AUF_VON + 1.3))
	gelaender(k, Vector3(innen, B + 1.3 * steil, BuehnenPlan.AUF_VON + 1.3), Vector3(innen, O, BuehnenPlan.AUF_BIS))
	var m := s * (a.x + a.y) / 2.0
	stufen(k, Vector3(m, U, BuehnenPlan.AB_BIS), Vector3(m, B, BuehnenPlan.AB_VON), a.y - a.x - 0.06, Color("#6a646a"), false)
	for g: Array in [[a.x, BuehnenPlan.AB_BIS, a.x, BuehnenPlan.AB_VON], [a.y, BuehnenPlan.AB_BIS, a.y, BuehnenPlan.AB_VON], [a.x, BuehnenPlan.AB_BIS, a.y, BuehnenPlan.AB_BIS]]:
		gelaender(k, Vector3(s * g[0], B, g[1]), Vector3(s * g[2], B, g[3]))
	# Wände in Wandlage: Leiste, Farbnasen, Risse, Rohre unter der Decke, Kabel, Dosen
	for w: Array in [[Vector3(s * 12.85, B, -17.1), -s * 90.0, -4.7, 4.7, 6.9], [Vector3(s * 8.15, B, -15.1), s * 90.0, -2.75, 2.8, 3.4], [Vector3(s * 10.5, B, -21.85), 0.0, -2.3, 2.3, 6.9], [Vector3(s * 10.5, B, -12.35), 180.0, -2.3, 2.3, 3.2]]:
		k.stelle(w[0], w[1])
		var von: float = w[2]
		var bis: float = w[3]
		Feinbau.sockelleiste(k, von, bis, 0.13, 0.05, Color("#2c2830"))
		for i in int((bis - von) * 5.0):
			var o := Vector2(_r(k, von + 0.1, bis - 0.1), _r(k, 0.25, 1.55))
			match i % 5:
				0: k.klecks(o, Vector2(_r(k, 0.03, 0.09), _r(k, 0.02, 0.05)), 0.0062, wand.lightened(0.3), 8)
				1: k.klecks(o, Vector2(_r(k, 0.02, 0.06), _r(k, 0.02, 0.05)), 0.0066, wand.darkened(0.45), 8)
				2: k.feld(o, Vector2(_r(k, 0.08, 0.4), 0.006), 0.007, wand.darkened(0.3), _r(k, -14, 14))
				3: k.schliere(Vector2(o.x, 1.6), _r(k, 0.01, 0.022), _r(k, 0.1, 0.35), 0.0092, wand.lightened(0.25))
				4: Feinbau.aufkleber(k, o, _r(k, 0.06, 0.12), 0.0075)
		for i in int((bis - von) * 0.9):
			Feinbau.riss(k, Vector2(_r(k, von + 0.3, bis - 0.3), _r(k, 1.0, 1.5)), -PI / 2.0 + _r(k, -0.8, 0.8), _r(k, 0.3, 0.7), 0.008, 0.0072, wand.darkened(0.6))
		for i in 3:
			Feinbau.rohrleitung(k, [Vector3(von + 0.1, 2.95 + i * 0.09, 0.075), Vector3(bis - 0.1, 2.95 + i * 0.09, 0.075)], [0.022, 0.03, 0.018][i], [Color("#8a5a3a"), Color("#8a8e96"), Color("#9a3a34")][i], 0.9)
		BackstageFein._dose(k, Vector2(von + 0.5, 0.35))
		BackstageFein._dose(k, Vector2(bis - 0.7, 0.35))
	# Boden: Nägel oder Fugen, Klebeband, Kabelreste, Kippen
	k.stelle(Vector3.ZERO)
	var f := Rect2(8.3 if s > 0 else -12.7, -21.6, 4.4, 9.0)
	var frei: Array[Rect2] = [Rect2(minf(s * 9.95, s * 11.35), -17.85, 1.4, 3.9)]
	ClubFein.naegel(k, f, B + 0.0125, 0.26, 1.1, frei, Color("#17121a"))
	Feinbau.streu(k, f, 70, ["kippe", "korken", "papier", "zettel", "kippe", "kiesel"], B + 0.0135, frei)
	for i in 26:
		var p := Vector3(_r(k, f.position.x, f.end.x), B + 0.0115, _r(k, f.position.y, f.end.y))
		if not frei[0].grow(0.3).has_point(Vector2(p.x, p.z)):
			k.matte(p, Vector2(_r(k, 0.08, 0.3), 0.048), Feinbau.eine(k, [KREPP, MESSING, Color("#c43a4a"), Color("#4ab0a0")]), _r(k, 0, 180))


static func ost(k: Kulisse) -> void:
	_seite(k, 1.0, Color("#3c4a5a"))
	# Verrammelte Tür: Bretter mit Nägeln, Scharniere, Klinke, Schloss
	k.stelle(Vector3(9.4, B, -21.79))
	BackstageWindfang.leistenrahmen(k, Vector2(-0.74, 0.0), Vector2(0.74, 2.26), [[0.0, 0.0], [0.0, 0.06], [0.06, 0.07], [0.09, 0.02]], Color("#2e3a34"))
	for y: float in [0.25, 1.08, 1.9]:
		k.rohr(Vector3(-0.63, y, 0.02), Vector3(-0.63, y + 0.12, 0.02), 0.014, STAHL, 8)
		k.quader(Vector3(-0.55, y, 0.001), Vector3(0.12, 0.1, 0.008), STAHL.darkened(0.1), 0.002)
	k.rohr(Vector3(0.52, 1.02, 0.0), Vector3(0.52, 1.02, 0.06), 0.012, MESSING, 8)
	k.rohr(Vector3(0.52, 1.02, 0.055), Vector3(0.4, 1.02, 0.055), 0.011, MESSING, 8)
	for b: Array in [[0.77, -6.0], [1.42, 7.0]]:
		Feinbau.an(k, Transform3D(Basis(Vector3.BACK, deg_to_rad(b[1])), Vector3(0, b[0], 0.042)), func() -> void:
			for s: float in [-1.0, 1.0]:
				for i in 4:
					Feinbau.schraube(k, Vector2(s * (0.62 + (i % 2) * 0.1), -0.03 + (i / 2) * 0.06), 0.0, 0.009, STAHL.lightened(0.1))
			for i in 9:
				k.feld(Vector2(_r(k, -0.7, 0.7), _r(k, -0.055, 0.055)), Vector2(_r(k, 0.08, 0.3), 0.003), 0.0006, Color("#3a2618")))
	# Inspizientenpult: Knöpfe mit Lämpchen, Beschriftungsband, Telefonhörer, Leselampe, Schrauben
	k.stelle(Vector3(8.15, B, -15.6), 90)
	k.lage = k.lage * Transform3D(Basis(Vector3.RIGHT, 0.45), Vector3(0, 1.0, 0.3))
	for i in 24:
		var o := Vector3(-0.62 + (i % 12) * 0.112, 0.0505, -0.1 + (i / 12) * 0.16)
		k.matte(o + Vector3(0, 0.0005, 0.07), Vector2(0.08, 0.022), KREPP)
		k.matte(o + Vector3(_r(k, -0.01, 0.01), 0.0011, 0.07), Vector2(0.05, 0.004), SCHWARZ, _r(k, -5, 5))
		k.stoff = "hell"
		k.kugel(o + Vector3(0, 0.002, -0.055), 0.008, [Color("#ff5a4a"), Color("#5ae08a"), Color("#ffc84a")][i * 5 % 3], 7)
		k.stoff = "matt"
	for o: Vector3 in [Vector3(-0.71, 0.05, -0.21), Vector3(0.71, 0.05, -0.21), Vector3(0.71, 0.05, 0.21), Vector3(-0.71, 0.05, 0.21)]:
		k.drehteil(o, [[0.0, 0.014], [0.004, 0.013], [0.008, 0.007]], CHROM, 8)
	k.stelle(Vector3(8.15, B, -15.6), 90)
	for x: float in [-0.42, 0.42]:
		BackstageWindfang.leistenrahmen(k, Vector2(x - 0.315, 1.315), Vector2(x + 0.315, 1.745), [[0.0, 0.24], [0.0, 0.256], [0.012, 0.262], [0.03, 0.249]], SCHWARZ.lightened(0.12))
		for i in 3:
			Feinbau.an(k, Transform3D(Basis(Vector3.RIGHT, PI / 2.0), Vector3(x + 0.18 + i * 0.045, 1.327, 0.25)), func() -> void: k.drehteil(Vector3.ZERO, [[0.0, 0.012], [0.014, 0.01]], CHROM, 9))
		for i in 8:
			k.kasten(Vector3(x - 0.2 + i * 0.03, 1.762, 0.14), Vector3(0.014, 0.004, 0.12), Color("#0e0c12"))
	k.stelle(Vector3(8.15, B, -15.6), 90)
	for z: float in [-0.5, 0.0, 0.5]:
		BackstageWindfang.leistenrahmen(k, Vector2(z - 0.22, 0.08), Vector2(z + 0.22, 0.86), [[0.0, 0.52], [0.0, 0.528], [0.014, 0.534], [0.03, 0.521]], Color("#3a4454"))
		k.rohr(Vector3(z + 0.14, 0.42, 0.545), Vector3(z + 0.14, 0.56, 0.545), 0.007, CHROM, 7)
	# Strandkulisse: Latten und Zwingen dahinter stehen schon, hier der Fuß mit Sandsack
	for z: float in [-15.6, -14.2]:
		k.stelle(Vector3(12.45, B, z), 90)
		k.quader(Vector3(0, 0.0, 0), Vector3(0.34, 0.11, 0.2), Color("#8a7a58"), 0.045, _r(k, -12, 12))
		k.quader(Vector3(0, 0.1, 0), Vector3(0.1, 0.03, 0.05), Color("#6a5a40"), 0.01)
		for i in 9:
			k.kasten(Vector3(-0.14 + i * 0.035, 0.056, 0.101), Vector3(0.014, 0.003, 0.003), KREPP)
	# Seilzüge: Klemmen, Umlenkrollen, Gewichte mit Zahlen, Seilenden auf dem Boden
	k.stelle(Vector3(10.7, B, -21.8))
	k.quader(Vector3(0, 1.02, 0.02), Vector3(1.1, 0.05, 0.04), STAHL.darkened(0.2), 0.004)
	for i in 5:
		var x := -0.36 + i * 0.18
		k.quader(Vector3(x, 1.15, 0.055), Vector3(0.05, 0.1, 0.05), [Color("#c23a2a"), Color("#d8a030"), Color("#3a6a8a")][i % 3], 0.006)
		k.kasten(Vector3(x + 0.03, 1.22, 0.09), Vector3(0.016, 0.12, 0.016), CHROM, Basis(Vector3.BACK, -0.35))
		for j in 5:
			k.quader(Vector3(x, 0.57 + (i % 2) * 0.2 + j * 0.06, 0.05), Vector3(0.1, 0.006, 0.08), SCHWARZ)
		k.feld(Vector2(x, 0.72 + (i % 2) * 0.2), Vector2(0.05, 0.04), 0.0865, KREPP)
		for j in 34:
			k.kasten(Vector3(x, 1.3 + j * 0.16, 0.0625), Vector3(0.018, 0.006, 0.006), Color("#8a7a50"), Basis(Vector3.BACK, 0.6))
		Feinbau.an(k, Transform3D(Basis.IDENTITY, Vector3(x, 0.01, 0.16 + 0.05 * (i % 2))), func() -> void:
			for j in 3:
				MoebelFein.draht(k, Vector3(0, j * 0.02, 0), 0.07 + j * 0.006, 0.01, Color("#c8b88a"), 14))
	k.stelle(Vector3(8.62, B, -13.0), 4)
	for i in 5:
		k.drehteil(Vector3(-0.2 + i * 0.1, 0.9, _r(k, -0.3, 0.3)), [[0.0, 0.035], [0.1, 0.04], [0.1, 0.035], [0.02, 0.03]], Color("#e8e0d0"), 11)
	k.stelle(Vector3.ZERO)


static func west(k: Kulisse) -> void:
	_seite(k, -1.0, Color("#6a3040"))
	# Hemdenstange: Bügelhaken, Nummern, Rollen, Kragen und Knöpfe
	k.stelle(Vector3(-12.3, B, -14.6), 90)
	for x: float in [-1.4, 1.4]:
		for z: float in [-0.3, 0.3]:
			k.drehteil(Vector3(x - 0.012, 0.02, z), [[0.0, 0.026], [0.024, 0.026]], SCHWARZ, 12, Basis(Vector3.BACK, -PI / 2.0))
		k.kugel(Vector3(x, 1.77, 0), 0.03, CHROM, 9)
	for i in 12:
		var x := -1.25 + i * 0.227
		var vor := Vector3(x, 1.7, 0)
		for j in 7:
			var w := -0.5 + j * 0.62
			var p := Vector3(x, 1.752 + sin(w) * 0.03, cos(w) * 0.03)
			if j > 0:
				k.rohr(vor, p, 0.0035, CHROM, 5)
			vor = p
		k.kasten(Vector3(x + 0.012, 1.63, 0.03), Vector3(0.002, 0.05, 0.034), KREPP, Basis(Vector3.RIGHT, _r(k, -0.2, 0.2)))
	# Schminktisch: Fassungen der Birnen, Zettel am Rahmen, Puderdosen, Pinsel, Lippenstifte
	k.stelle(Vector3(-8.15, B, -15.4), -90)
	BackstageWindfang.leistenrahmen(k, Vector2(-0.87, 1.03), Vector2(0.87, 2.22), [[0.0, 0.0], [0.0, 0.075], [0.02, 0.085], [0.07, 0.056]], MESSING)
	for i in 9:
		Feinbau.an(k, Transform3D(Basis(Vector3.RIGHT, PI / 2.0), Vector3(-0.8 + i * 0.2, 2.16, 0.055)), func() -> void: k.drehteil(Vector3.ZERO, [[0.0, 0.03], [0.012, 0.028]], CHROM, 11))
	for i in 7:
		k.feld(Vector2(-0.68 + i * 0.05, 1.2 + (i % 3) * 0.05), Vector2(0.09, 0.12), 0.0635 + i * 0.0003, [KREPP, Color("#d8a0b0"), Color("#a8c0c8")][i % 3], _r(k, -14, 14))
	k.stelle(Vector3.ZERO)
	# Seile, Federboa-Haken und Haarnetze an der Wand
	k.stelle(Vector3(-8.15, B, -16.1), -90)
	for x: float in [-1.7, 1.7]:
		k.rohr(Vector3(x, 2.35, 0.0), Vector3(x, 2.38, 0.09), 0.009, MESSING, 7)
		k.kugel(Vector3(x, 2.385, 0.095), 0.015, MESSING, 7)
	k.stelle(Vector3(-8.5, B, -13.95))
	MoebelFein.draht(k, Vector3(0, 0.2, 0), 0.12, 0.007, CHROM, 18)
	for i in 4:
		k.rohr(Vector3(0, 0.2, 0), Vector3(cos(i * PI / 2.0), 0, sin(i * PI / 2.0)) * 0.12 + Vector3.UP * 0.2, 0.005, CHROM, 5)
	for i in 16:
		k.kugel(Vector3(cos(TAU * i / 16.0), 0, sin(TAU * i / 16.0)) * 0.192 + Vector3.UP * 0.45, 0.007, MESSING, 5)
	k.stelle(Vector3.ZERO)
	# Lippenstifte, Wattepads und Haarnadeln, die vom Tisch gefallen sind
	for i in 60:
		var o := Vector3(_r(k, -9.6, -8.5), B + 0.012, _r(k, -16.5, -13.2))
		match i % 3:
			0: k.drehteil(o, [[0.0, 0.026], [0.006, 0.024]], Color("#f0e8e0"), 10)
			1: k.kasten(o, Vector3(0.05, 0.003, 0.004), SCHWARZ, Basis(Vector3.UP, _r(k, 0, 3)))
			2: k.kasten(o + Vector3(0, 0.006, 0), Vector3(0.05, 0.014, 0.014), Color("#c0306a") if i % 2 else MESSING, Basis(Vector3.UP, _r(k, 0, 3)))


# --- Lichtbrücke ---------------------------------------------------------------------

static func bruecke(k: Kulisse) -> void:
	k.stelle(Vector3.ZERO)
	var b := BuehnenPlan.BRUECKE
	var ton := Color("#6a6e78")
	# Rost: kurze Zähne zwischen den Stäben, Klammern am Rand
	for i in 190:
		var x := -12.85 + i * 0.1357
		for j in 6:
			k.kasten(Vector3(x, O + 0.004, b.position.y + 0.17 + j * 0.18), Vector3(0.008, 0.01, 0.14), ton.darkened(0.2 if (i + j) % 2 else 0.05))
	for i in 27:
		for z: float in [b.position.y + 0.05, b.end.y - 0.05]:
			k.quader(Vector3(-12.7 + i * 0.977, O + 0.012, z), Vector3(0.07, 0.012, 0.05), STAHL.lightened(0.1), 0.003)
			k.drehteil(Vector3(-12.7 + i * 0.977, O + 0.024, z), [[0.0, 0.012], [0.008, 0.011]], CHROM, 6)
	ClubFein.gestaenge(k, Vector3(-13, O - 0.42, b.end.y - 0.1), Vector3(13, O - 0.42, b.end.y - 0.1), 0.3)
	var x2 := BuehnenPlan.AUF - BuehnenPlan.AUF_BREIT / 2.0
	for s: float in [-1.0, 1.0]:
		gelaender(k, Vector3(s * 8.15, O, b.position.y + 0.04), Vector3(s * x2, O, b.position.y + 0.04))
		gelaender(k, Vector3(s * x2, O, BuehnenPlan.AUF_BIS), Vector3(s * x2, O, b.position.y + 0.04))
	# Rohrgeländer: Kupplungen mit Schrauben, Fußplatten, Warnband, angeklemmte Farbfolien
	for z: float in [b.position.y + 0.04, b.end.y - 0.04]:
		for i in 11:
			var x := -7.85 + i * 1.57
			k.quader(Vector3(x, O + 0.017, z), Vector3(0.14, 0.014, 0.12), STAHL, 0.003)
			for y: float in [0.15, 0.6, 1.08]:
				k.quader(Vector3(x, O + y - 0.036, z), Vector3(0.085, 0.072, 0.078), STAHL.lightened(0.14), 0.014)
				for s: float in [-1.0, 1.0]:
					k.drehteil(Vector3(x + 0.026, O + y, z + s * 0.039), [[0.0, 0.01], [0.01, 0.009]], CHROM, 6, Basis(Vector3.RIGHT, s * PI / 2.0))
			if i % 3 == 1 and i < 10:
				for j in 6:
					k.rohr(Vector3(x + 0.25 + j * 0.09, O + 1.08, z), Vector3(x + 0.29 + j * 0.09, O + 1.08, z), 0.0315, SCHWARZ if j % 2 else Color("#d8b030"), 9)
	for i in 6:
		var o := Vector3(-6.5 + i * 2.6, O + 1.32, b.end.y + 0.1)
		ClubFein.strahlerzubehoer(k, o, Vector3(o.x * 0.7, 0, -4), 0.9)
		ClubFein.klemme(k, o + Vector3(0, -0.2, -0.14))
		# Ersatzfolien am Band
		for j in 4:
			k.kasten(o + Vector3(0.45 + j * 0.02, -0.42, -0.17 - j * 0.006), Vector3(0.18, 0.2, 0.002), [Color("#e0508a"), Color("#50a8d8"), Color("#e0a040"), Color("#8a60c0")][(i + j) % 4], Basis(Vector3.BACK, _r(k, -0.15, 0.15)))
	# Kram des Beleuchters: Becher, Zeitung, Lampen im Karton, Kippen zwischen den Stäben
	k.stelle(Vector3(-12.65, O, -12.55), 0)
	ClubFein.bierglas(k, Vector3(0.05, 0.45, 0.04), 0.4)
	MoebelFein.ascher(k, Vector3(0.19, 0.45, -0.06), 0.045, 8)
	for i in 5:
		k.quader(Vector3(0.0, 0.45 + i * 0.002, -0.09), Vector3(0.14, 0.0018, 0.1), KREPP, 0.0, -10 + i * 5)
	k.stelle(Vector3.ZERO)
	Feinbau.streu(k, Rect2(-12.7, b.position.y + 0.15, 25.4, 0.95), 90, ["kippe", "korken", "papier", "kippe", "zettel"], O + 0.018)
	for i in 3:
		Feinbau.kabel(k, range(14).map(func(j: int) -> Vector3: return Vector3(-12.4 + j * 1.9, O + 0.028 + i * 0.004, b.position.y + 0.13 + i * 0.03)), 0.011, [Color("#7a2f2a"), SCHWARZ, Color("#2a4060")][i], 0.0, i == 1)


# --- Unterbühne ----------------------------------------------------------------------

static func unten(k: Kulisse) -> void:
	k.stelle(Vector3.ZERO)
	var decke := B - 0.4
	# Unterseite der Bühne: Bretter mit Nagelspitzen, Winkel und Kabel an den Balken, Spinnweben
	for i in 52:
		var z := -21.9 + i * 0.1325
		if fposmod(z + 21.3 + 0.06, 1.4) < 0.14:
			continue
		for j in 5:
			k.quader(Vector3(-5.56 + j * 2.78, decke - 0.0045, z), Vector3(2.74, 0.004, 0.118), k.schwanke(Color("#4a3628"), 0.16))
	for i in 5:
		var z := -21.3 + i * 1.4
		for j in 19:
			var x := -6.6 + j * 0.733
			k.quader(Vector3(x, decke - 0.15, z + 0.0635), Vector3(0.05, 0.14, 0.008), STAHL.darkened(0.15), 0.002)
			for y: float in [-0.12, -0.05]:
				k.kugel(Vector3(x, decke + y, z + 0.069), 0.008, CHROM, 5)
		Feinbau.kabel(k, range(12).map(func(j: int) -> Vector3: return Vector3(-6.8 + j * 1.236, decke - 0.03, z + 0.095)), 0.011, [SCHWARZ, Color("#7a2f2a"), Color("#2a4060")][i % 3], 0.035)
		for e: float in [-6.85, 6.85]:
			for j in 5:
				k.rohr(Vector3(e, decke - 0.02 - j * 0.05, z + 0.07), Vector3(e - signf(e) * (0.28 - j * 0.045), decke - 0.02, z + 0.07), 0.0012, Color("#8a8690"), 3)
	# Stützen: Winkel, Schrauben, Kerben mit Jahreszahl-Strichen, Kabelbinder
	for x: float in [-4.6, 4.6]:
		for z: float in [-20.6, -16.4]:
			for s in 4:
				Feinbau.an(k, Transform3D(Basis(Vector3.UP, s * PI / 2.0), Vector3(x, U, z)), func() -> void:
					Feinbau.an(k, Transform3D(Basis.IDENTITY, Vector3(0, 0, 0.1)), func() -> void:
						k.quader(Vector3(0, 0.08, 0.002), Vector3(0.14, 0.16, 0.008), STAHL.darkened(0.1), 0.002)
						Feinbau.schrauben(k, [Vector2(-0.04, 0.12), Vector2(0.04, 0.12), Vector2(0, 0.2)], 0.006, 0.01)
						for i in 7:
							k.feld(Vector2(_r(k, -0.08, 0.08), _r(k, 0.4, 2.0)), Vector2(0.004, _r(k, 0.1, 0.4)), 0.0006 + i * 0.00005, Color("#3a2618"))
						for i in 6:
							k.feld(Vector2(-0.05 + i * 0.016, 1.3), Vector2(0.004, 0.06), 0.001, Color("#d8b888"), _r(k, -8, 8))
						Feinbau.aufkleber(k, Vector2(0, _r(k, 0.8, 1.2)), 0.08, 0.0012)))
			k.quader(Vector3(x, U + 1.62, z), Vector3(0.212, 0.03, 0.212), Color("#c8902e"), 0.002)
	# Wände: Sockel, Leitungen, Risse, Ausblühungen, Kreidestriche
	for w: Array in [[Vector3(0, U, -22), 0.0, -6.95, 6.95], [Vector3(0, U, -15), 180.0, -6.95, 6.95], [Vector3(7.0, U, -16.4), -90.0, -1.3, 1.3], [Vector3(-7.0, U, -16.4), 90.0, -1.3, 1.3], [Vector3(7.0, U, -20.6), -90.0, -1.3, 1.3], [Vector3(-7.0, U, -20.6), 90.0, -1.3, 1.3]]:
		k.stelle(w[0], w[1])
		var von: float = w[2]
		var bis: float = w[3]
		Feinbau.sockelleiste(k, von, bis, 0.1, 0.05, Color("#3a353a"))
		Feinbau.rohrleitung(k, [Vector3(von + 0.05, 1.98, 0.09), Vector3(bis - 0.05, 1.98, 0.09)], 0.034, Color("#7a4a34"), 0.8)
		Feinbau.rohrleitung(k, [Vector3(von + 0.05, 1.88, 0.08), Vector3(bis - 0.05, 1.88, 0.08)], 0.02, Color("#7a7e86"), 0.8)
		for i in int((bis - von) * 4.0):
			var o := Vector2(_r(k, von + 0.1, bis - 0.1), _r(k, 0.15, 1.7))
			if i % 3 == 0:
				k.klecks(o, Vector2(_r(k, 0.05, 0.16), _r(k, 0.03, 0.1)), 0.0462 + (i % 5) * 0.0003, Color("#8a8288"), 9)
			else:
				k.klecks(o, Vector2(_r(k, 0.03, 0.1), _r(k, 0.02, 0.06)), 0.0482 + (i % 5) * 0.0003, Color("#3c363c"), 8)
		for i in int((bis - von) * 0.5) + 1:
			Feinbau.riss(k, Vector2(_r(k, von + 0.3, bis - 0.3), _r(k, 1.2, 1.7)), -PI / 2.0 + _r(k, -0.7, 0.7), _r(k, 0.4, 0.9), 0.012, 0.0505, Color("#1c181c"))
	# Versenkung: Bolzen an der Schere, Kette, Ölflecken, Warnkante
	k.stelle(Vector3(3.0, U, -20.4), 6)
	for z: float in [-0.5, 0.5]:
		for p: Vector3 in [Vector3(0, 0.61, z), Vector3(-0.7, 0.13, z), Vector3(0.7, 0.13, z), Vector3(-0.7, 1.09, z), Vector3(0.7, 1.09, z)]:
			k.drehteil(p - Vector3(0, 0, 0.05), [[0.0, 0.05], [0.1, 0.05]], STAHL, 12, Basis(Vector3.RIGHT, PI / 2.0))
			k.drehteil(p + Vector3(0, 0, 0.05), [[0.0, 0.024], [0.014, 0.022]], CHROM, 6, Basis(Vector3.RIGHT, PI / 2.0))
	for i in 17:
		k.quader(Vector3(-0.8 + i * 0.1, 1.115, 0.652), Vector3(0.05, 0.07, 0.006), Color("#d8b030") if i % 2 else SCHWARZ)
	for i in 30:
		k.kasten(Vector3(0.55, 0.16 + i * 0.032, 0.0), Vector3(0.014, 0.034, 0.005), CHROM.darkened(0.2), Basis(Vector3.UP, PI / 2.0 * (i % 2)))
	k.stelle(Vector3.ZERO)
	for i in 9:
		BackstageRaum.fleck(k, Vector3(3.0 + _r(k, -1.0, 1.0), U + 0.0135 + i * 0.0003, -20.3 + _r(k, -0.9, 1.1)), _r(k, 0.05, 0.2), Color("#1c1a1e"))
	# Bänder und Kisten: Rücken mit Etikett, Spulen obenauf
	k.stelle(Vector3(-3.0, U, -21.95))
	for i in 14:
		k.quader(Vector3(0.75 + (i % 7) * 0.075, 0.97 + (i / 7) * 0.36, 0.2205), Vector3(0.04, 0.1, 0.002), KREPP)
		k.quader(Vector3(0.75 + (i % 7) * 0.075, 1.02 + (i / 7) * 0.36, 0.2225), Vector3(0.02, 0.006, 0.001), SCHWARZ)
	for i in 3:
		var m := Vector3(0.8 + i * 0.2, 1.54 + i * 0.014, 0.13)
		k._ring(m, 0.03, 0.08, Color("#4a2e22"), 20)
		MoebelFein.draht(k, m, 0.084, 0.004, CHROM, 22)
		for j in 3:
			k.kasten(m + Vector3(cos(j * TAU / 3.0), 0.02, sin(j * TAU / 3.0)) * 0.045, Vector3(0.07, 0.003, 0.02), CHROM, Basis(Vector3.UP, -j * TAU / 3.0))
	k.stelle(Vector3.ZERO)
	# Boden: Staub, Schrauben, Kippen, Konfetti, das durch die Ritzen gerieselt ist
	Feinbau.streu(k, Rect2(-6.7, -21.7, 13.4, 6.5), 170, ["konfetti", "kippe", "korken", "kiesel", "papier", "konfetti", "zettel"], U + 0.015, [Rect2(2.0, -21.2, 2.0, 1.6)] as Array[Rect2])
