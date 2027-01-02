class_name Wandwerk
## Was an freien Wandstücken, Decken und Böden hängt, klebt und steckt: Schallplatten, Fotos, Pässe am Band, Kabelrollen, Regale,
## Ventile, Pfannen, Krüge, Löcher im Putz, Lochplatten, Maserung. Ein Stück füllt ein Rechteck mit so vielen Dingen, wie hineinpassen.
## Wandlage: x nach rechts, y nach oben, z zum Betrachter. z ist die Oberfläche, auf der alles sitzt.

const STAHL := ClubKulisse.STAHL
const SCHWARZ := ClubKulisse.SCHWARZ
const MESSING := ClubKulisse.MESSING
const HOLZ := ClubKulisse.HOLZ
const DUNKELHOLZ := ClubKulisse.DUNKELHOLZ
const CHROM := MoebelFein.CHROM
const PAPIER := MoebelFein.PAPIER
const FEST: Array[Color] = [Color("#c23a4a"), Color("#2f8a8c"), Color("#d99a2f"), Color("#6a4aa0"), Color("#d8d0b8"), Color("#3f6aa0"), Color("#e05a8a")]

## Name: Platzbedarf eines Stücks in Metern
const MASSE := {"platten": Vector2(0.37, 0.37), "fotos": Vector2(0.4, 0.5), "paesse": Vector2(0.17, 0.52), "spulen": Vector2(0.5, 0.62), "ventile": Vector2(0.62, 0.7), "pfannen": Vector2(0.34, 0.6),
	"kruege": Vector2(0.24, 0.34), "faecher": Vector2(0.62, 0.62), "putz": Vector2(0.62, 0.46), "gitarren": Vector2(0.52, 1.2), "regal": Vector2(0.95, 0.48), "stern": Vector2(0.95, 0.95), "hauben": Vector2(0.4, 0.42), "rollen": Vector2(0.24, 0.3)}


static func _r(k: Kulisse, a: float, b: float) -> float:
	return k.zufall.randf_range(a, b)


## Füllt f mit dem ersten Stück aus arten, das hineinpasst. Die Reihenfolge wandert mit nr, sonst sähe jede Wand gleich aus
static func fuelle(k: Kulisse, f: Rect2, z: float, arten: Array, nr := 0, dicht := 1.0) -> void:
	# Große Flächen teilen, dann hängen verschiedene Dinge nebeneinander
	if arten.size() > 1 and (f.size.x > 2.6 or f.size.y > 1.9):
		var halb := f.size / 2.0
		var quer := f.size.x > 2.6
		fuelle(k, Rect2(f.position, Vector2(halb.x, f.size.y) if quer else Vector2(f.size.x, halb.y)), z, arten, nr, dicht)
		fuelle(k, Rect2(f.position + (Vector2(halb.x, 0) if quer else Vector2(0, halb.y)), Vector2(halb.x, f.size.y) if quer else Vector2(f.size.x, halb.y)), z, arten, nr + 1, dicht)
		return
	for i in arten.size():
		var art: String = arten[(nr + i) % arten.size()]
		var g: Vector2 = MASSE[art]
		if f.size.x < g.x or f.size.y < g.y:
			continue
		var nx := int(f.size.x / g.x)
		var ny := int(f.size.y / g.y)
		var weit := Vector2(f.size.x / nx, f.size.y / ny).min(g * 1.45)
		var eck := f.get_center() - Vector2(nx - 1, ny - 1) * weit / 2.0
		for x in nx:
			for y in ny:
				if k.zufall.randf() > dicht:
					continue
				_eins(k, art, eck + Vector2(x, y) * weit, z, x + y * nx + nr)
		return


static func _eins(k: Kulisse, art: String, m: Vector2, z: float, i: int) -> void:
	match art:
		"platten": platte(k, m, z, i)
		"fotos": foto(k, m, Vector2(_r(k, 0.26, 0.33), _r(k, 0.32, 0.41)), z, i)
		"paesse": pass_am_band(k, m + Vector2(0, 0.2), z, i)
		"spulen": spule(k, m + Vector2(0, 0.24), z, i)
		"ventile": ventil(k, m, z, i)
		"pfannen": pfanne(k, m + Vector2(0, 0.24), z, i)
		"kruege": krug(k, m + Vector2(0, 0.1), z, i)
		"faecher": faecher(k, m, _r(k, 0.22, 0.29), z, i)
		"putz": putzloch(k, m, z)
		"gitarren": gitarre(k, m, z, i)
		"regal": regal(k, m, z, i)
		"stern": stern(k, m, z, i)
		"rollen": rolle(k, m + Vector2(0, 0.05), z, i)
		"hauben": haube(k, m + Vector2(0, 0.14), z, i)


static func _nagel(k: Kulisse, m: Vector2, z: float) -> void:
	k.drehteil(Vector3(m.x, m.y, z), [[0.0, 0.004], [0.022, 0.004], [0.022, 0.009], [0.026, 0.006]], CHROM, 6, Basis(Vector3.RIGHT, PI / 2.0))


## Schallplatte mit Rillen, Etikett und Loch, jede dritte golden im Rahmen
static func platte(k: Kulisse, m: Vector2, z: float, i: int) -> void:
	var gold := i % 3 == 1
	var ton := Color("#c89a3a") if gold else Color("#201c24")
	var r := 0.15
	if gold:
		k.quader(Vector3(m.x, m.y - 0.17, z + 0.006), Vector3(0.34, 0.34, 0.012), Color("#2a2028"), 0.0)
		BackstageWindfang.leistenrahmen(k, m - Vector2(0.18, 0.18), m + Vector2(0.18, 0.18), [[0.0, z], [0.0, z + 0.024], [0.008, z + 0.03], [0.022, z + 0.014]], MESSING)
		z += 0.0125
		r = 0.135
	else:
		_nagel(k, m, z + 0.006)
	# Rillen als Wellen im Profil, von außen nach innen
	var profil := [[0.0, r], [0.004, r]]
	for j in 7:
		profil.append([0.0062 if j % 2 else 0.0038, r - 0.008 - j * (r - 0.07) / 7.0])
	k.drehteil(Vector3(m.x, m.y, z), profil, ton, 26, Basis(Vector3.RIGHT, PI / 2.0))
	k.drehteil(Vector3(m.x, m.y, z), [[0.005, 0.066], [0.0075, 0.06], [0.0075, 0.012]], FEST[i % 7], 18, Basis(Vector3.RIGHT, PI / 2.0))
	k.drehteil(Vector3(m.x, m.y, z), [[0.0078, 0.03], [0.0084, 0.028], [0.0084, 0.008]], PAPIER, 12, Basis(Vector3.RIGHT, PI / 2.0))
	# Glanz quer über die Rillen
	for s: float in [0.6, 3.74]:
		for j in 3:
			var w := s + j * 0.07
			k.dreieck(Vector3(m.x + cos(w) * 0.07, m.y + sin(w) * 0.07, z + 0.0092), Vector3(m.x + cos(w) * r * 0.97, m.y + sin(w) * r * 0.97, z + 0.0072), Vector3(m.x + cos(w + 0.045) * r * 0.97, m.y + sin(w + 0.045) * r * 0.97, z + 0.0072), ton.lightened(0.3))


## Gerahmtes Foto: Leute auf einer Bühne, ein Berg, ein Hund, ein Bus. Alles aus Flächen
static func foto(k: Kulisse, m: Vector2, g: Vector2, z: float, i: int) -> void:
	var war := k.lage
	k.lage = war.translated_local(Vector3(m.x, m.y, z)) * Transform3D(Basis(Vector3.BACK, _r(k, -0.07, 0.07)), Vector3.ZERO)
	var h := g / 2.0
	var rand: Color = [MESSING, SCHWARZ, HOLZ, Color("#8a8690"), Color("#7a2a34")][i % 5]
	k.quader(Vector3(0, -h.y, 0.005), Vector3(g.x, g.y, 0.01), PAPIER, 0.0)
	BackstageWindfang.leistenrahmen(k, -h, h, [[0.0, 0.0], [0.0, 0.02], [0.006, 0.026], [0.014, 0.022], [0.024, 0.0115]], rand)
	var b := h - Vector2(0.05, 0.05)
	var himmel: Color = [Color("#3a2a5a"), Color("#c8a06a"), Color("#4a7a9a"), Color("#2a2230"), Color("#8a5a6a")][(i * 3 + 1) % 5]
	k.feld(Vector2.ZERO, b * 2.0, 0.0122, himmel)
	match i % 4:
		0:
			# Band im Gegenlicht
			for j in 5:
				k.dreieck(Vector3(-b.x + j * b.x * 0.5, b.y, 0.0128), Vector3(-b.x * 0.5 + j * b.x * 0.26, -b.y * 0.4, 0.0128), Vector3(-b.x + j * b.x * 0.5 + 0.02, b.y, 0.0128), himmel.lightened(0.35))
			k.feld(Vector2(0, -b.y * 0.8), Vector2(b.x * 2.0, b.y * 0.4), 0.0133, Color("#1a141c"))
			for j in 4:
				var x := -b.x * 0.7 + j * b.x * 0.46
				var t: Color = FEST[(i + j) % 7].darkened(0.2)
				k.vieleck(PackedVector2Array([Vector2(x - 0.014, -b.y * 0.65), Vector2(x + 0.014, -b.y * 0.65), Vector2(x + 0.017, -b.y * 0.1), Vector2(x - 0.017, -b.y * 0.1)]), 0.0138, t)
				k.klecks(Vector2(x, 0.004), Vector2(0.011, 0.013), 0.0142, Color("#c89a7a"), 8)
				k.feld(Vector2(x + 0.02, b.y * 0.12), Vector2(0.006, 0.05), 0.0142, t, -35)
		1:
			# Berge, Sonne, ein Zelt
			k.klecks(Vector2(b.x * 0.4, b.y * 0.4), Vector2(0.022, 0.022), 0.0127, Color("#f0c860"), 12)
			for j in 5:
				var x := -b.x + j * b.x * 0.48
				k.dreieck(Vector3(maxf(x - 0.06, -b.x), -b.y * 0.3, 0.0131 + j * 0.0002), Vector3(x + 0.01, b.y * (0.1 + 0.16 * (j % 3)), 0.0131 + j * 0.0002), Vector3(minf(x + 0.07, b.x), -b.y * 0.3, 0.0131 + j * 0.0002), himmel.darkened(0.25 + j * 0.06))
			k.feld(Vector2(0, -b.y * 0.65), Vector2(b.x * 2.0, b.y * 0.7), 0.0142, Color("#4a6a3a"))
			k.dreieck(Vector3(-0.04, -b.y * 0.75, 0.0146), Vector3(-0.01, -b.y * 0.35, 0.0146), Vector3(0.03, -b.y * 0.75, 0.0146), Color("#c8602a"))
			k.dreieck(Vector3(-0.012, -b.y * 0.75, 0.015), Vector3(-0.01, -b.y * 0.5, 0.015), Vector3(0.006, -b.y * 0.75, 0.015), SCHWARZ)
		2:
			# Hund mit Sonnenbrille
			k.klecks(Vector2(0, -b.y * 0.75), Vector2(0.05, 0.045), 0.0128, Color("#9a6a3a"), 11)
			k.klecks(Vector2(0, -0.005), Vector2(0.04, 0.038), 0.0133, Color("#b07a44"), 12)
			for s: float in [-1.0, 1.0]:
				k.vieleck(PackedVector2Array([Vector2(s * 0.03, 0.025), Vector2(s * 0.056, 0.01), Vector2(s * 0.05, -0.035), Vector2(s * 0.036, -0.01)]), 0.0138, Color("#6a4224"))
				k.klecks(Vector2(s * 0.015, 0.008), Vector2(0.013, 0.01), 0.0143, SCHWARZ, 8)
			k.klecks(Vector2(0, -0.02), Vector2(0.018, 0.013), 0.0142, Color("#d8b48a"), 9)
			k.klecks(Vector2(0, -0.013), Vector2(0.007, 0.005), 0.0147, SCHWARZ, 7)
			k.feld(Vector2(0, 0.01), Vector2(0.02, 0.003), 0.0148, SCHWARZ)
		3:
			# Bus auf der Straße
			k.feld(Vector2(0, -b.y * 0.7), Vector2(b.x * 2.0, b.y * 0.6), 0.0127, Color("#4a464e"))
			k.feld(Vector2(0, -0.01), Vector2(b.x * 1.5, 0.07), 0.0132, FEST[i % 7])
			k.feld(Vector2(0, -0.022), Vector2(b.x * 1.5, 0.008), 0.0137, PAPIER)
			for j in 4:
				k.feld(Vector2(-b.x * 0.56 + j * b.x * 0.36, 0.008), Vector2(0.026, 0.02), 0.0137, Color("#a8c8d8"))
			for s: float in [-0.5, 0.5]:
				k.klecks(Vector2(s * b.x, -0.046), Vector2(0.013, 0.013), 0.0142, SCHWARZ, 10)
				k.klecks(Vector2(s * b.x, -0.046), Vector2(0.006, 0.006), 0.0146, CHROM, 8)
	# Glas spiegelt
	k.vieleck(PackedVector2Array([Vector2(-b.x * 0.7, b.y * 0.95), Vector2(-b.x * 0.45, b.y * 0.95), Vector2(-b.x * 0.9, b.y * 0.2), Vector2(-b.x * 0.9, b.y * 0.5)]), 0.0155, himmel.lightened(0.45))
	k.lage = war
	_nagel(k, m + Vector2(0, h.y + 0.012), z)


## Ausweis am bunten Band, hängt an einem Haken
static func pass_am_band(k: Kulisse, m: Vector2, z: float, i: int) -> void:
	_nagel(k, m, z)
	var ton: Color = FEST[i % 7]
	var schief := _r(k, -0.025, 0.025)
	for s: float in [-1.0, 1.0]:
		var vor := Vector3(m.x, m.y + 0.006, z + 0.014)
		for j in range(1, 6):
			var t := j / 5.0
			var p := Vector3(m.x + s * sin(t * PI) * 0.032 + schief * t, m.y - 0.25 * t, z + 0.012 + s * 0.002)
			var d := (p - vor).normalized()
			var q := Vector3(-d.y, d.x, 0) * 0.008
			k.viereck(vor - q, p - q, p + q, vor + q, ton if j % 2 else ton.lightened(0.14))
			vor = p
	var o := Vector2(m.x + schief, m.y - 0.27)
	k.kasten(Vector3(o.x, o.y + 0.012, z + 0.014), Vector3(0.014, 0.03, 0.01), CHROM)
	var war := k.lage
	k.lage = war.translated_local(Vector3(o.x, o.y - 0.06, z + 0.008)) * Transform3D(Basis(Vector3.BACK, _r(k, -0.15, 0.15)), Vector3.ZERO)
	k.quader(Vector3(0, -0.06, 0), Vector3(0.088, 0.12, 0.008), Color("#c8d0d4"), 0.003)
	k.feld(Vector2(0, 0.0), Vector2(0.076, 0.106), 0.0046, [PAPIER, Color("#e8c860"), Color("#e88ab0"), Color("#8ac0c8")][i % 4])
	k.feld(Vector2(0, 0.038), Vector2(0.076, 0.026), 0.005, ton)
	k.feld(Vector2(-0.016, 0.0), Vector2(0.032, 0.036), 0.005, Color("#4a4450"))
	k.klecks(Vector2(-0.016, 0.004), Vector2(0.009, 0.011), 0.0054, Color("#c89a7a"), 8)
	k.feld(Vector2(-0.016, -0.013), Vector2(0.024, 0.01), 0.0054, ton.darkened(0.2))
	for j in 3:
		k.feld(Vector2(0.018, 0.012 - j * 0.01), Vector2(0.024, 0.004), 0.005, SCHWARZ)
	for j in 9:
		k.feld(Vector2(-0.03 + j * 0.0075, -0.04), Vector2(0.002 + (j * 7 % 3) * 0.0012, 0.014), 0.005, SCHWARZ)
	k.lage = war


## Aufgeschossenes Kabel am Haken: einzelne Schläge, Klettband, Stecker
static func spule(k: Kulisse, m: Vector2, z: float, i: int) -> void:
	var ton: Color = [Color("#1c1a22"), Color("#c8601c"), Color("#24406a"), Color("#26232c"), Color("#7a2f2a"), Color("#3f6a4a")][i % 6]
	k.quader(Vector3(m.x, m.y - 0.05, z + 0.005), Vector3(0.05, 0.1, 0.01), STAHL, 0.002)
	k.rohr(Vector3(m.x, m.y, z + 0.01), Vector3(m.x, m.y, z + 0.13), 0.008, STAHL.lightened(0.1), 7)
	k.rohr(Vector3(m.x, m.y, z + 0.13), Vector3(m.x, m.y + 0.035, z + 0.14), 0.008, STAHL.lightened(0.1), 7)
	for j in 7:
		var rx := 0.15 + _r(k, -0.018, 0.018)
		var ry := 0.205 + _r(k, -0.02, 0.02)
		var tief := z + 0.024 + j * 0.0155
		var schub := _r(k, -0.012, 0.012)
		var t := k.schwanke(ton, 0.1)
		var vor := Vector3.ZERO
		for w in 19:
			var a := PI / 2.0 + TAU * w / 18.0
			var p := Vector3(m.x + cos(a) * rx + schub * (1.0 - sin(a)), m.y + 0.008 + (sin(a) - 1.0) * ry, tief + sin(a * 2.0 + j) * 0.004)
			if w > 0:
				k.rohr(vor, p, 0.0078, t, 5)
			vor = p
	k.drehteil(Vector3(m.x - 0.15, m.y - 0.25, z + 0.07), [[0.0, 0.055], [0.05, 0.055]], FEST[(i + 2) % 7], 8)
	k.rohr(Vector3(m.x + 0.1, m.y - 0.3, z + 0.11), Vector3(m.x + 0.115, m.y - 0.36, z + 0.115), 0.014, CHROM, 9)
	k.rohr(Vector3(m.x + 0.115, m.y - 0.36, z + 0.115), Vector3(m.x + 0.12, m.y - 0.38, z + 0.116), 0.01, SCHWARZ, 9)


## Rohrstück mit Flanschen, Handrad und Druckmesser
static func ventil(k: Kulisse, m: Vector2, z: float, i: int) -> void:
	var ton: Color = [Color("#8a5a3a"), Color("#54707c"), Color("#7a3a34"), Color("#6a6a5a")][i % 4]
	var t := z + 0.085
	k.rohr(Vector3(m.x - 0.3, m.y - 0.12, t), Vector3(m.x + 0.3, m.y - 0.12, t), 0.036, ton, 12)
	for s: float in [-1.0, 1.0]:
		k.rohr(Vector3(m.x + s * 0.3, m.y - 0.12, t), Vector3(m.x + s * 0.3, m.y - 0.12, z), 0.036, ton.darkened(0.1), 12)
		k.kugel(Vector3(m.x + s * 0.3, m.y - 0.12, t), 0.038, ton, 10)
		k.rohr(Vector3(m.x + s * 0.3, m.y - 0.12, z), Vector3(m.x + s * 0.3, m.y - 0.12, z + 0.012), 0.062, STAHL, 14)
		for x: float in [0.085, 0.105]:
			k.rohr(Vector3(m.x + s * x, m.y - 0.12, t), Vector3(m.x + s * (x + 0.014), m.y - 0.12, t), 0.06, ton.lightened(0.08), 14)
		for j in 6:
			var w := TAU * j / 6.0
			k.rohr(Vector3(m.x + s * 0.078, m.y - 0.12 + cos(w) * 0.048, t + sin(w) * 0.048), Vector3(m.x + s * 0.126, m.y - 0.12 + cos(w) * 0.048, t + sin(w) * 0.048), 0.007, CHROM, 6)
	k.kugel(Vector3(m.x, m.y - 0.12, t), 0.062, ton.lightened(0.05), 12)
	k.rohr(Vector3(m.x, m.y - 0.12, t), Vector3(m.x, m.y - 0.12, t + 0.12), 0.012, CHROM, 8)
	# Handrad
	var o := Vector3(m.x, m.y - 0.12, t + 0.12)
	var rot: Color = [Color("#c23a2a"), Color("#d8b030"), Color("#2f6a9a")][i % 3]
	for j in 16:
		var a := TAU * j / 16.0
		var b := TAU * (j + 1) / 16.0
		k.rohr(o + Vector3(cos(a), sin(a), 0) * 0.085, o + Vector3(cos(b), sin(b), 0) * 0.085, 0.011, rot, 6)
	for j in 4:
		var a := TAU * j / 4.0 + 0.4
		k.rohr(o, o + Vector3(cos(a), sin(a), 0) * 0.085, 0.008, rot, 6)
	k.kugel(o, 0.018, CHROM, 8)
	# Druckmesser auf einem Stutzen
	k.rohr(Vector3(m.x + 0.2, m.y - 0.1, t), Vector3(m.x + 0.2, m.y + 0.06, t), 0.01, MESSING, 7)
	var u := Vector3(m.x + 0.2, m.y + 0.13, t)
	var b := Basis(Vector3.RIGHT, PI / 2.0)
	k.drehteil(u + Vector3.FORWARD * 0.02, [[0.0, 0.07], [0.04, 0.074], [0.046, 0.066], [0.04, 0.062]], MESSING, 18, b)
	k.drehteil(u + Vector3.FORWARD * 0.02, [[0.034, 0.064], [0.0342, 0.0]], PAPIER, 18, b)
	for j in 9:
		var a := deg_to_rad(225.0 - j * 33.75)
		k.feld(Vector2(u.x + cos(a) * 0.05, u.y + sin(a) * 0.05), Vector2(0.014, 0.0035), u.z + 0.0152, SCHWARZ if j < 7 else Color("#c23a2a"), rad_to_deg(a))
	k.feld(Vector2(u.x + 0.014, u.y + 0.014), Vector2(0.05, 0.005), u.z + 0.0165, Color("#c23a2a"), _r(k, 10, 80))
	k.kugel(u + Vector3(0, 0, 0.016), 0.007, SCHWARZ, 6)
	# Anhänger am Draht
	k.rohr(Vector3(m.x - 0.18, m.y - 0.16, t + 0.03), Vector3(m.x - 0.18, m.y - 0.23, t + 0.03), 0.002, STAHL, 4)
	k.kasten(Vector3(m.x - 0.18, m.y - 0.27, t + 0.03), Vector3(0.06, 0.08, 0.003), [PAPIER, Color("#e8c860")][i % 2], Basis(Vector3.BACK, _r(k, -0.2, 0.2)))


static func pfanne(k: Kulisse, m: Vector2, z: float, i: int) -> void:
	k.rohr(Vector3(m.x, m.y, z), Vector3(m.x, m.y + 0.008, z + 0.05), 0.006, CHROM, 6)
	var ton: Color = [Color("#2a2830"), Color("#a86a3a"), Color("#8a929c")][i % 3]
	if i % 3 == 2:
		# Kelle
		k.rohr(Vector3(m.x, m.y + 0.01, z + 0.03), Vector3(m.x, m.y - 0.3, z + 0.03), 0.007, CHROM, 7)
		k.drehteil(Vector3(m.x, m.y - 0.35, z + 0.035), [[0.0, 0.01], [0.006, 0.035], [0.025, 0.052], [0.045, 0.056], [0.046, 0.052], [0.02, 0.04]], CHROM, 14, Basis(Vector3.RIGHT, 0.5))
		for j in 3:
			k.rohr(Vector3(m.x - 0.09 + j * 0.02, m.y, z + 0.03), Vector3(m.x - 0.09 + j * 0.02, m.y - 0.26, z + 0.03), 0.004, CHROM, 5)
		k.kasten(Vector3(m.x - 0.07, m.y - 0.3, z + 0.03), Vector3(0.07, 0.09, 0.006), HOLZ.lightened(0.2))
		return
	k.kasten(Vector3(m.x, m.y - 0.09, z + 0.03), Vector3(0.026, 0.2, 0.014), SCHWARZ)
	k.drehteil(Vector3(m.x, m.y - 0.005, z + 0.022), [[0.0, 0.014], [0.014, 0.014]], CHROM, 10, Basis(Vector3.RIGHT, PI / 2.0))
	k.drehteil(Vector3(m.x, m.y - 0.32, z + 0.006), [[0.0, 0.0], [0.0, 0.11], [0.008, 0.122], [0.045, 0.14], [0.047, 0.136], [0.012, 0.112], [0.01, 0.0]], ton, 20, Basis(Vector3.RIGHT, PI / 2.0))
	for s: float in [-0.01, 0.01]:
		k.kugel(Vector3(m.x + s, m.y - 0.185, z + 0.04), 0.006, CHROM, 6)
	for j in 5:
		k.feld(Vector2(m.x + _r(k, -0.06, 0.06), m.y - 0.32 + _r(k, -0.06, 0.06)), Vector2(_r(k, 0.02, 0.07), 0.003), z + 0.0178, ton.lightened(0.25), _r(k, -60, 60))


## Bierkrug mit Rippen und Henkel am Haken
static func krug(k: Kulisse, m: Vector2, z: float, i: int) -> void:
	k.rohr(Vector3(m.x, m.y, z), Vector3(m.x, m.y + 0.005, z + 0.05), 0.006, MESSING, 6)
	var ton: Color = [Color("#8a929a"), Color("#b0886a"), Color("#6a8a92"), Color("#c8b890")][i % 4]
	var o := Vector3(m.x + 0.02, m.y - 0.15, z + 0.075)
	k.drehteil(o, [[0.0, 0.0], [0.0, 0.05], [0.01, 0.056], [0.03, 0.05], [0.12, 0.05], [0.135, 0.055], [0.142, 0.05], [0.13, 0.044], [0.03, 0.042]], ton, 14)
	for j in 10:
		var w := TAU * (j + 0.5) / 10.0
		k.rohr(o + Vector3(cos(w) * 0.05, 0.032, sin(w) * 0.05), o + Vector3(cos(w) * 0.05, 0.115, sin(w) * 0.05), 0.006, ton.lightened(0.1), 5)
	var vor := o + Vector3(-0.05, 0.12, 0)
	for j in range(1, 8):
		var w := PI / 2.0 + j * PI / 7.0
		var p := o + Vector3(-0.055 + cos(w) * 0.042, 0.075 + sin(w) * 0.045, 0)
		k.rohr(vor, p, 0.008, ton.darkened(0.06), 6)
		vor = p
	if i % 3 == 0:
		k.drehteil(o + Vector3.UP * 0.14, [[0.0, 0.056], [0.008, 0.054], [0.018, 0.02], [0.034, 0.012], [0.04, 0.004]], CHROM, 12)
	else:
		Feinbau.an(k, Transform3D(Basis.IDENTITY, o + Vector3(0, 0.075, 0.057)), func() -> void: k.klecks(Vector2.ZERO, Vector2(0.022, 0.026), 0.0, FEST[i % 7], 9))


## Papierfächer: gefaltet, zwei Farben, Knopf in der Mitte
static func faecher(k: Kulisse, m: Vector2, r: float, z: float, i: int) -> void:
	var o := Vector3(m.x, m.y, z + 0.035)
	for lage in 2:
		var ton: Color = FEST[(i + lage * 3) % 7]
		var gross := r * (1.0 - lage * 0.42)
		var n := 22
		for j in n * 2:
			var a := PI * j / n
			var b := PI * (j + 1) / n
			var ha := (0.022 if j % 2 else -0.022) + lage * 0.03
			var hb := (-0.022 if j % 2 else 0.022) + lage * 0.03
			var p := o + Vector3(cos(a) * gross, sin(a) * gross, ha)
			var q := o + Vector3(cos(b) * gross, sin(b) * gross, hb)
			var c := o + Vector3(0, 0, lage * 0.03 + 0.004)
			Feinbau.blatt(k, c, p, q, Vector3.BACK, ton if j % 2 else ton.darkened(0.16))
			# heller Streifen am Rand
			Feinbau.blatt(k, c.lerp(p, 0.86) + Vector3.BACK * 0.0012, p + Vector3.BACK * 0.0012, q + Vector3.BACK * 0.0012, Vector3.BACK, ton.lightened(0.3))
	k.drehteil(o + Vector3.BACK * 0.03, [[0.0, 0.035], [0.008, 0.032], [0.012, 0.0]], FEST[(i + 5) % 7], 14, Basis(Vector3.RIGHT, PI / 2.0))


## Hier fehlt der Putz: Bruchkante aus Schollen, dahinter Ziegel in Reihen
static func putzloch(k: Kulisse, m: Vector2, z: float) -> void:
	var g := Vector2(_r(k, 0.18, 0.28), _r(k, 0.13, 0.2))
	var n := 15
	var rand: Array[Vector2] = []
	for i in n:
		var w := TAU * i / n
		rand.append(m + Vector2(cos(w) * g.x, sin(w) * g.y) * _r(k, 0.8, 1.1))
	for i in n:
		k.dreieck(Vector3(m.x, m.y, z + 0.0016), Vector3(rand[(i + 1) % n].x, rand[(i + 1) % n].y, z + 0.0016), Vector3(rand[i].x, rand[i].y, z + 0.0016), Color("#4a3a38"))
	var y := m.y - g.y
	var reihe := 0
	while y < m.y + g.y:
		var x := m.x - g.x - 0.05 + (reihe % 2) * 0.055
		while x < m.x + g.x:
			var p := Vector2(x + 0.05, y + 0.02) - m
			if (p / (g * 0.78)).length() < 1.0:
				k.kasten(Vector3(x + 0.05, y + 0.02, z + 0.005), Vector3(0.1, 0.034, 0.007 + k.zufall.randf() * 0.005), k.schwanke(Color("#8a4a38"), 0.25))
			x += 0.11
		y += 0.043
		reihe += 1
	# Schollen ringsum stehen ein wenig ab
	for i in n:
		var a := rand[i]
		var b := rand[(i + 1) % n]
		var aus := ((a + b) / 2.0 - m).normalized() * _r(k, 0.02, 0.05)
		var h := z + _r(k, 0.006, 0.014)
		var ton := k.schwanke(Color("#9a9488"), 0.15)
		k.viereck(Vector3(a.x, a.y, h), Vector3(b.x, b.y, h), Vector3(b.x + aus.x, b.y + aus.y, z + 0.001), Vector3(a.x + aus.x, a.y + aus.y, z + 0.001), ton)
		k.viereck(Vector3(b.x + aus.x, b.y + aus.y, z + 0.001), Vector3(b.x, b.y, h), Vector3(a.x, a.y, h), Vector3(a.x + aus.x, a.y + aus.y, z + 0.001), ton)
		k.viereck(Vector3(a.x, a.y, z + 0.0016), Vector3(b.x, b.y, z + 0.0016), Vector3(b.x, b.y, h), Vector3(a.x, a.y, h), ton.darkened(0.35))
		k.viereck(Vector3(b.x, b.y, z + 0.0016), Vector3(a.x, a.y, z + 0.0016), Vector3(a.x, a.y, h), Vector3(b.x, b.y, h), ton.darkened(0.35))


static func gitarre(k: Kulisse, m: Vector2, z: float, i: int) -> void:
	var ton: Color = FEST[(i * 2) % 7]
	var o := Vector2(m.x, m.y - 0.26)
	var t := z + 0.03
	# Korpus aus zwei Hälften mit Kante
	var rand: Array[Vector2] = []
	for j in 24:
		var w := TAU * j / 24.0
		var r := 0.15 + 0.035 * cos(2.0 * w) * -1.0 + 0.028 * sin(3.0 * w + i)
		rand.append(o + Vector2(cos(w) * r, sin(w) * (r + 0.03)))
	for j in 24:
		var a := rand[j]
		var b := rand[(j + 1) % 24]
		var ai := a.lerp(o, 0.1)
		var bi := b.lerp(o, 0.1)
		k.viereck(Vector3(b.x, b.y, t), Vector3(a.x, a.y, t), Vector3(a.x, a.y, t + 0.03), Vector3(b.x, b.y, t + 0.03), ton.darkened(0.4))
		k.viereck(Vector3(a.x, a.y, t), Vector3(b.x, b.y, t), Vector3(b.x, b.y, t + 0.03), Vector3(a.x, a.y, t + 0.03), ton.darkened(0.4))
		for s in 2:
			var p := [[b, a, ai, bi], [a, b, bi, ai]][s] as Array
			k.viereck(Vector3(p[0].x, p[0].y, t + 0.03), Vector3(p[1].x, p[1].y, t + 0.03), Vector3(p[2].x, p[2].y, t + 0.038), Vector3(p[3].x, p[3].y, t + 0.038), ton.darkened(0.25))
		Feinbau.blatt(k, Vector3(o.x, o.y, t + 0.039), Vector3(ai.x, ai.y, t + 0.038), Vector3(bi.x, bi.y, t + 0.038), Vector3.BACK, ton.lightened(0.05 * (j % 3)))
	k.klecks(o + Vector2(0.05, -0.05), Vector2(0.06, 0.09), t + 0.0415, PAPIER, 9)
	for y: float in [-0.02, 0.05]:
		k.quader(Vector3(o.x, o.y + y - 0.012, t + 0.045), Vector3(0.075, 0.024, 0.01), SCHWARZ, 0.003)
		for j in 6:
			k.kugel(Vector3(o.x - 0.028 + j * 0.011, o.y + y, t + 0.051), 0.003, CHROM, 5)
	k.quader(Vector3(o.x, o.y - 0.1, t + 0.044), Vector3(0.08, 0.022, 0.012), CHROM, 0.003)
	for j in 3:
		k.drehteil(Vector3(o.x + 0.07 + j * 0.016, o.y - 0.06 - j * 0.034, t + 0.04), [[0.0, 0.012], [0.012, 0.01], [0.013, 0.0]], MESSING, 10, Basis(Vector3.RIGHT, PI / 2.0))
	# Hals mit Bünden, Kopf mit Wirbeln, sechs Saiten
	k.quader(Vector3(o.x, o.y + 0.1, t + 0.034), Vector3(0.05, 0.58, 0.022), Color("#5a3a24"), 0.005)
	for j in 15:
		k.quader(Vector3(o.x, o.y + 0.66 - 0.56 * (1.0 - pow(0.94, j)) * 1.6, t + 0.0455), Vector3(0.05, 0.004, 0.003), CHROM)
	k.quader(Vector3(o.x, o.y + 0.68, t + 0.03), Vector3(0.075, 0.14, 0.018), ton.darkened(0.3), 0.006)
	for j in 6:
		var s := -1.0 if j < 3 else 1.0
		var y := o.y + 0.71 + (j % 3) * 0.04
		k.rohr(Vector3(o.x + s * 0.035, y, t + 0.03), Vector3(o.x + s * 0.052, y, t + 0.03), 0.004, CHROM, 5)
		k.kugel(Vector3(o.x + s * 0.058, y, t + 0.03), 0.009, CHROM, 7)
		k.kugel(Vector3(o.x + s * 0.024, y, t + 0.042), 0.006, CHROM, 6)
		k.rohr(Vector3(o.x - 0.018 + j * 0.0072, o.y - 0.1, t + 0.056), Vector3(o.x - 0.018 + j * 0.0072, o.y + 0.69, t + 0.049), 0.0009, CHROM, 3)
	# Halter: Gabel mit Gummi
	k.quader(Vector3(m.x, o.y + 0.66, z + 0.006), Vector3(0.07, 0.1, 0.012), DUNKELHOLZ, 0.003)
	for s: float in [-1.0, 1.0]:
		k.rohr(Vector3(m.x, o.y + 0.7, z + 0.01), Vector3(m.x + s * 0.034, o.y + 0.665, z + 0.05), 0.006, SCHWARZ, 6)
		k.rohr(Vector3(m.x + s * 0.034, o.y + 0.665, z + 0.05), Vector3(m.x + s * 0.034, o.y + 0.665, z + 0.1), 0.009, SCHWARZ, 7)


## Wandbrett auf zwei Konsolen, darauf steht, was die Leute liegen lassen
static func regal(k: Kulisse, m: Vector2, z: float, i: int) -> void:
	var y := m.y - 0.2
	var b := 0.86
	k.quader(Vector3(m.x, y, z + 0.09), Vector3(b, 0.022, 0.18), k.schwanke(HOLZ.lightened(0.05), 0.2), 0.004)
	for j in 3:
		k.quader(Vector3(m.x + _r(k, -0.1, 0.1), y + 0.0222, z + 0.03 + j * 0.06), Vector3(_r(k, 0.3, 0.6), 0.0006, 0.003), DUNKELHOLZ)
	for s: float in [-0.33, 0.33]:
		k.quader(Vector3(m.x + s, y - 0.13, z + 0.005), Vector3(0.022, 0.13, 0.01), SCHWARZ, 0.002)
		k.quader(Vector3(m.x + s, y - 0.01, z + 0.075), Vector3(0.022, 0.01, 0.14), SCHWARZ, 0.002)
		k.rohr(Vector3(m.x + s, y - 0.115, z + 0.01), Vector3(m.x + s, y - 0.006, z + 0.13), 0.006, SCHWARZ, 6)
		for q: float in [-0.11, -0.04]:
			k.kugel(Vector3(m.x + s, y + q, z + 0.011), 0.006, CHROM, 6)
	Feinbau.regalfuellung(k, Vector3(m.x - b / 2.0 + 0.02, y + 0.0225, z + 0.02), b - 0.04, 0.15, 0.24, [["flaschen", "glaeser"], ["buecher", "kram"], ["dosen", "kartons", "kram"]][i % 3])
	# Etiketten an der Kante
	for j in 4:
		k.quader(Vector3(m.x - 0.3 + j * 0.2, y + 0.002, z + 0.1805), Vector3(0.07, 0.018, 0.0016), PAPIER if j % 2 else Color("#e8c860"))


## Stern aus Holz mit Glühbirnen in Blechfassungen
static func stern(k: Kulisse, m: Vector2, z: float, i: int) -> void:
	var r := 0.42
	var ton: Color = FEST[(i * 2) % 7]
	var ecken: Array[Vector3] = []
	for j in 10:
		var w := PI / 2.0 + TAU * j / 10.0
		var l := r if j % 2 == 0 else r * 0.45
		ecken.append(Vector3(m.x + cos(w) * l, m.y + sin(w) * l, z + 0.02))
	var c := Vector3(m.x, m.y, z + 0.06)
	for j in 10:
		var a := ecken[j]
		var b := ecken[(j + 1) % 10]
		Feinbau.blatt(k, c, a, b, Vector3.BACK, ton if j % 2 else ton.darkened(0.2))
		Feinbau.blatt(k, a, b, b - Vector3(0, 0, 0.02), (a + b) / 2.0 - Vector3(m.x, m.y, a.z), ton.darkened(0.45), true)
		Feinbau.blatt(k, a, b - Vector3(0, 0, 0.02), a - Vector3(0, 0, 0.02), (a + b) / 2.0 - Vector3(m.x, m.y, a.z), ton.darkened(0.45), true)
		for t: float in [0.06, 0.53]:
			var p := a.lerp(b, t).lerp(c, 0.14)
			k.drehteil(p, [[0.0, 0.022], [0.016, 0.02], [0.018, 0.014]], MESSING, 9, Basis(Vector3.RIGHT, PI / 2.0))
			k.stoff = "hell"
			k.kugel(p + Vector3.BACK * 0.034, 0.018, ClubKulisse.WARM[(j + i) % 3], 8)
			k.stoff = "matt"


## Hut oder Helm am Haken
static func haube(k: Kulisse, m: Vector2, z: float, i: int) -> void:
	k.rohr(Vector3(m.x, m.y, z), Vector3(m.x, m.y + 0.01, z + 0.07), 0.007, MESSING, 6)
	var ton: Color = [Color("#3a2c24"), Color("#c8a468"), Color("#c23a4a"), Color("#26242c"), Color("#d8b030")][i % 5]
	var b := Basis(Vector3.RIGHT, PI / 2.0 - 0.25)
	var o := Vector3(m.x, m.y - 0.07, z + 0.025)
	k.drehteil(o, [[0.0, 0.1], [0.0, 0.165], [0.006, 0.172], [0.012, 0.165], [0.012, 0.1]], ton, 22, b)
	k.drehteil(o, [[0.01, 0.102], [0.03, 0.1], [0.08, 0.092], [0.105, 0.08], [0.112, 0.05], [0.1, 0.0]], ton.lightened(0.05), 18, b)
	k.drehteil(o, [[0.014, 0.1035], [0.04, 0.1015]], FEST[(i + 3) % 7], 18, b)
	k.kasten(o + b * Vector3(0.095, 0.045, 0), Vector3(0.006, 0.08, 0.03), FEST[(i + 1) % 7], b * Basis(Vector3.BACK, -0.3))


## Klopapier am Halter, ein Blatt hängt herunter, manche Rolle ist leer
static func rolle(k: Kulisse, m: Vector2, z: float, i: int) -> void:
	k.quader(Vector3(m.x, m.y - 0.03, z + 0.006), Vector3(0.15, 0.06, 0.012), CHROM, 0.003)
	for s: float in [-1.0, 1.0]:
		k.rohr(Vector3(m.x + s * 0.066, m.y, z + 0.01), Vector3(m.x + s * 0.066, m.y, z + 0.075), 0.006, CHROM, 6)
		k.kugel(Vector3(m.x + s * 0.066, m.y, z + 0.075), 0.009, CHROM, 7)
		k.kugel(Vector3(m.x + s * 0.05, m.y - 0.018, z + 0.0125), 0.005, STAHL, 5)
	var quer := Basis(Vector3.BACK, -PI / 2.0)
	if i % 4 == 2:
		k.drehteil(Vector3(m.x - 0.05, m.y, z + 0.075), [[0.0, 0.02], [0.1, 0.02]], Color("#a8865a"), 12, quer)
		return
	var r := 0.045 + (i % 3) * 0.006
	k.drehteil(Vector3(m.x - 0.05, m.y, z + 0.075), [[0.0, 0.018], [0.0, r], [0.1, r], [0.1, 0.018]], PAPIER, 16, quer)
	for s: float in [-0.0505, 0.0505]:
		for q: float in [0.028, 0.036]:
			for j in 10:
				var a := TAU * j / 10.0
				var b := TAU * (j + 1) / 10.0
				k.rohr(Vector3(m.x + s, m.y + cos(a) * q, z + 0.075 + sin(a) * q), Vector3(m.x + s, m.y + cos(b) * q, z + 0.075 + sin(b) * q), 0.0007, PAPIER.darkened(0.3), 3)
	var lang := 0.08 + (i * 7 % 5) * 0.02
	k.kasten(Vector3(m.x, m.y - lang / 2.0, z + 0.075 + r), Vector3(0.096, lang, 0.0012), PAPIER.lightened(0.1))
	for j in 8:
		k.kasten(Vector3(m.x - 0.042 + j * 0.012, m.y - 0.045, z + 0.076 + r), Vector3(0.005, 0.0015, 0.0006), PAPIER.darkened(0.3))


## Sprünge, abgeschlagene Ecken und Kalk auf Wandfliesen
static func fliesenschaden(k: Kulisse, f: Rect2, z: float) -> void:
	for i in int(f.get_area() * 22.0):
		var o := Vector2(_r(k, f.position.x + 0.05, f.end.x - 0.05), _r(k, f.position.y + 0.05, f.end.y - 0.05))
		match i % 4:
			0: Feinbau.riss(k, o, _r(k, 0, TAU), _r(k, 0.08, 0.2), 0.004, z + 0.0035, Color("#3a3634"))
			1:
				k.klecks(o, Vector2(_r(k, 0.012, 0.03), _r(k, 0.01, 0.024)), z + 0.0032, Color("#8a6a54"), 7)
				k.klecks(o, Vector2(0.008, 0.007), z + 0.0038, Color("#5a4438"), 6)
			2: k.schliere(o, _r(k, 0.006, 0.02), _r(k, 0.06, 0.2), z + 0.003, Color("#e0dcc8"))
			3: k.kugel(Vector3(o.x, o.y, z + 0.002), _r(k, 0.003, 0.007), Color("#d8ecf0"), 6)


# --- Decken ------------------------------------------------------------------------

## Abgehängte Lochplatten in Schienen. f liegt in der Ebene x, z, y ist die Unterkante der rohen Decke. Einzelne Platten fehlen oder haben Flecken
static func lochdecke(k: Kulisse, f: Rect2, y: float, ton: Color, fehlt := 0.06, frei: Array[Rect2] = []) -> void:
	var war := k.lage
	var n := Vector2i(maxi(1, roundi(f.size.x / 0.62)), maxi(1, roundi(f.size.y / 0.62)))
	var g := f.size / Vector2(n)
	k.lage = Transform3D(Basis(Vector3.RIGHT, PI / 2.0), Vector3(0, y, 0))
	var schiene := ton.lightened(0.18)
	for i in n.x + 1:
		k.quader(Vector3(f.position.x + i * g.x, f.position.y, 0.014), Vector3(0.026, f.size.y, 0.012), schiene)
	for j in n.y + 1:
		k.quader(Vector3(f.get_center().x, f.position.y + j * g.y - 0.013, 0.013), Vector3(f.size.x, 0.026, 0.01), schiene.darkened(0.05))
	for i in n.x:
		for j in n.y:
			var c := f.position + (Vector2(i, j) + Vector2(0.5, 0.5)) * g
			if frei.any(func(r: Rect2) -> bool: return r.has_point(c)):
				continue
			if k.zufall.randf() < fehlt:
				# Platte fehlt: dunkles Loch, ein Kabel schaut heraus
				k.feld(c, g - Vector2(0.03, 0.03), 0.0025, Color("#141218"))
				k.rohr(Vector3(c.x - 0.1, c.y, 0.004), Vector3(c.x + 0.05, c.y + 0.06, 0.05), 0.006, Color("#7a2f2a"), 5)
				k.rohr(Vector3(c.x + 0.05, c.y + 0.06, 0.05), Vector3(c.x + 0.16, c.y - 0.05, 0.004), 0.006, Color("#7a2f2a"), 5)
				continue
			var t := k.schwanke(ton, 0.08)
			k.feld(c, g - Vector2(0.026, 0.026), 0.006, t)
			for x in 6:
				for z in 6:
					var p := c + Vector2(x - 2.5, z - 2.5) * g / 7.0
					k.klecks(p, Vector2(0.013, 0.013), 0.0068, t.darkened(0.55), 5)
			if k.zufall.randf() < 0.1:
				k.klecks(c + Vector2(_r(k, -0.1, 0.1), _r(k, -0.1, 0.1)), Vector2(_r(k, 0.08, 0.18), _r(k, 0.06, 0.16)), 0.0077, Color("#6a5638").lerp(t, 0.5), 11)
			for e: Vector2 in Feinbau.ecken(c, g, 0.05):
				k.klecks(e, Vector2(0.008, 0.008), 0.0075, CHROM, 5)
	k.lage = war


## Geprägte Blechdecke: Kassetten mit abgesetztem Rand, Blüte in der Mitte, Perlen in den Ecken
static func blechdecke(k: Kulisse, f: Rect2, y: float, ton: Color, mass := 0.75, frei: Array[Rect2] = []) -> void:
	var war := k.lage
	var n := Vector2i(maxi(1, roundi(f.size.x / mass)), maxi(1, roundi(f.size.y / mass)))
	var g := f.size / Vector2(n)
	k.lage = Transform3D(Basis(Vector3.RIGHT, PI / 2.0), Vector3(0, y, 0))
	for i in n.x:
		for j in n.y:
			var c := f.position + (Vector2(i, j) + Vector2(0.5, 0.5)) * g
			if frei.any(func(r: Rect2) -> bool: return r.has_point(c)):
				continue
			var t := k.schwanke(ton, 0.1)
			var h := g / 2.0 - Vector2(0.004, 0.004)
			BackstageWindfang.leistenrahmen(k, c - h, c + h, [[0.0, 0.002], [0.02, 0.022], [0.06, 0.024], [0.085, 0.008], [0.12, 0.006]], t)
			k.feld(c, (h - Vector2(0.12, 0.12)) * 2.0, 0.006, t.darkened(0.12))
			for b in 8:
				var w := TAU * b / 8.0
				var d := Vector2(cos(w), sin(w))
				var q := Vector2(-d.y, d.x) * 0.035
				var r := h.x * (0.56 if b % 2 == 0 else 0.44)
				var spitze := c + d * r
				var bauch := c + d * r * 0.55
				Feinbau.blatt(k, Vector3(c.x, c.y, 0.022), Vector3(bauch.x + q.x, bauch.y + q.y, 0.008), Vector3(spitze.x, spitze.y, 0.012), Vector3.BACK, t.lightened(0.14))
				Feinbau.blatt(k, Vector3(c.x, c.y, 0.022), Vector3(spitze.x, spitze.y, 0.012), Vector3(bauch.x - q.x, bauch.y - q.y, 0.008), Vector3.BACK, t.darkened(0.06))
			k.drehteil(Vector3(c.x, c.y, 0.018), [[0.0, 0.034], [0.01, 0.028], [0.016, 0.0]], t.lightened(0.2), 9, Basis(Vector3.RIGHT, PI / 2.0))
			for e: Vector2 in Feinbau.ecken(c, h * 2.0, 0.04):
				k.drehteil(Vector3(e.x, e.y, 0.022), [[0.0, 0.016], [0.01, 0.011], [0.013, 0.0]], t.lightened(0.16), 7, Basis(Vector3.RIGHT, PI / 2.0))
	k.lage = war


# --- Böden -------------------------------------------------------------------------

## Maserung in den Dielen: geschwungene Jahresringe, Astlöcher mit Ringen, Splitter. Die Dielen laufen in x-Richtung, wenn quer falsch ist
static func maserung(k: Kulisse, f: Rect2, y: float, ton: Color, zahl: int, quer := false, frei: Array[Rect2] = []) -> void:
	var war := k.lage
	k.lage = Transform3D(Basis(Vector3.RIGHT, -PI / 2.0), Vector3(0, y, 0))
	for i in zahl:
		var o := Vector2(_r(k, f.position.x, f.end.x), _r(k, f.position.y, f.end.y))
		if frei.any(func(r: Rect2) -> bool: return r.has_point(o)):
			continue
		var t := ton.darkened(_r(k, 0.1, 0.35)) if i % 3 else ton.lightened(_r(k, 0.08, 0.2))
		var h := (i % 9) * 0.00006
		if i % 11 == 0:
			for r: float in [0.014, 0.024, 0.034]:
				for s in 9:
					var a := TAU * s / 9.0
					var b := TAU * (s + 1) / 9.0
					_strich(k, o, Vector2(cos(a) * r * 1.9, sin(a) * r), Vector2(cos(b) * r * 1.9, sin(b) * r), 0.0035, h, t.darkened(0.2), quer)
			continue
		var lang := _r(k, 0.25, 0.9)
		var bogen := _r(k, -0.02, 0.02)
		for s in 5:
			var a := Vector2((s / 5.0 - 0.5) * lang, sin(s / 5.0 * PI) * bogen)
			var b := Vector2(((s + 1) / 5.0 - 0.5) * lang, sin((s + 1) / 5.0 * PI) * bogen)
			_strich(k, o, a, b, 0.0045 * (1.0 - absf(s - 2.0) * 0.25), h, t, quer)
	k.lage = war


static func _strich(k: Kulisse, o: Vector2, a: Vector2, b: Vector2, breit: float, z: float, ton: Color, quer: bool) -> void:
	if quer:
		a = Vector2(a.y, a.x)
		b = Vector2(b.y, b.x)
	var q := (b - a).orthogonal().normalized() * breit
	a = Vector2(o.x + a.x, -o.y + a.y)
	b = Vector2(o.x + b.x, -o.y + b.y)
	k.vieleck(PackedVector2Array([a - q, b - q, b + q, a + q]), z, ton)


## Beton: Poren, abgeplatzte Ecken, feine Risse, Spritzer. Alles flach, nichts zum Stolpern
static func beton(k: Kulisse, f: Rect2, y: float, ton: Color, zahl: int) -> void:
	var war := k.lage
	k.lage = Transform3D(Basis(Vector3.RIGHT, -PI / 2.0), Vector3(0, y, 0))
	for i in zahl:
		var o := Vector2(_r(k, f.position.x, f.end.x), -_r(k, f.position.y, f.end.y))
		var h := (i % 9) * 0.00006
		match i % 12:
			0:
				Feinbau.riss(k, o, _r(k, 0, TAU), _r(k, 0.2, 0.6), 0.007, h, ton.darkened(0.5))
			1:
				var t := Feinbau.eine(k, [PAPIER, Color("#c8a040"), Color("#7a3a3a"), Color("#4a6a7a")]) as Color
				for j in 5:
					k.klecks(o + Vector2(_r(k, -0.1, 0.1), _r(k, -0.1, 0.1)), Vector2.ONE * _r(k, 0.005, 0.016), h, t.lerp(ton, 0.35), 7)
			_:
				k.klecks(o, Vector2(_r(k, 0.006, 0.022), _r(k, 0.005, 0.016)), h, ton.darkened(_r(k, 0.15, 0.45)) if i % 2 else ton.lightened(_r(k, 0.06, 0.2)), 6)
	k.lage = war


## Kurze Fasern eines Teppichs in zwei Tönen, dazu Fusseln
static func teppich(k: Kulisse, f: Rect2, y: float, ton: Color, zahl: int) -> void:
	for i in zahl:
		var o := Vector3(_r(k, f.position.x, f.end.x), y, _r(k, f.position.y, f.end.y))
		var d := Vector3(_r(k, -1, 1), 0, _r(k, -1, 1)).normalized()
		var q := Vector3(-d.z, 0, d.x) * 0.005
		Feinbau.blatt(k, o - q, o + q, o + d * 0.03 + Vector3.UP * 0.007, Vector3.UP, ton.lightened(0.16) if i % 2 else ton.darkened(0.3))


## Bodenfliesen: kleine Einleger an den Kreuzungen, Fugenreste, Sprünge
static func fugen(k: Kulisse, f: Rect2, y: float, ton: Color, mass: float) -> void:
	for i in int(f.size.x / mass):
		for j in int(f.size.y / mass):
			var o := Vector3(f.position.x + (i + 0.5) * mass, y + (i + j) % 3 * 0.0001, f.position.y + (j + 0.5) * mass)
			var t := k.schwanke([Color("#5a7a78"), Color("#a86a4a"), Color("#3a4a54")][(i * 2 + j) % 3], 0.1)
			k.quader(o + Vector3.DOWN * 0.004, Vector3(0.05, 0.005, 0.05), t, 0.0015, 45.0)
			k.matte(o + Vector3.UP * 0.0014, Vector2(0.022, 0.022), t.lightened(0.3), 0.0)
			if k.zufall.randf() < 0.3:
				Feinbau.an(k, Feinbau.liegend(o + Vector3(_r(k, -0.1, 0.1), 0.0005, _r(k, -0.1, 0.1))), func() -> void: Feinbau.riss(k, Vector2.ZERO, _r(k, 0, TAU), _r(k, 0.08, 0.22), 0.004, 0.0, ton.darkened(0.55)))


# --- Schmuck für ein Fest ---------------------------------------------------------------

## Papierkette aus ineinandergesteckten Ringen zwischen zwei Punkten
static func papierkette(k: Kulisse, a: Vector3, b: Vector3, haengt: float, nr := 0) -> void:
	var n := maxi(3, roundi(a.distance_to(b) * 1.04 / 0.105))
	var vor := (b - a).normalized()
	var quer := vor.cross(Vector3.UP).normalized()
	for i in n + 1:
		var t := float(i) / n
		var o := a.lerp(b, t) + Vector3.DOWN * haengt * 4.0 * t * (1.0 - t)
		var d := (vor + Vector3.DOWN * haengt * 4.0 * (1.0 - 2.0 * t) / a.distance_to(b)).normalized()
		# Jeder zweite Ring steht, die anderen liegen
		var u := quer if i % 2 else quer.cross(d).normalized()
		var breit := u.cross(d).normalized() * 0.016
		var ton: Color = FEST[(i + nr) % 7]
		for s in 10:
			var w := TAU * s / 10.0
			var v := TAU * (s + 1) / 10.0
			var p := o + (d * cos(w) * 1.15 + u * sin(w)) * 0.056
			var q := o + (d * cos(v) * 1.15 + u * sin(v)) * 0.056
			var aus := (p + q) / 2.0 - o
			for seite: float in [1.0, -1.0]:
				var f := ton if seite > 0 else ton.darkened(0.25)
				Feinbau.blatt(k, p - breit, q - breit, q + breit, aus * seite, f)
				Feinbau.blatt(k, p - breit, q + breit, p + breit, aus * seite, f)


## Wabenkugel aus Seidenpapier an einem Faden
static func wabenkugel(k: Kulisse, o: Vector3, r: float, decke: float, ton: Color) -> void:
	k.rohr(o + Vector3.UP * r, Vector3(o.x, decke, o.z), 0.002, PAPIER, 3)
	var n := 18
	for i in n:
		var a := TAU * i / n
		var b := TAU * (i + 1) / n
		var m := (a + b) / 2.0
		for j in 8:
			var u := -PI / 2.0 + PI * j / 8.0
			var v := -PI / 2.0 + PI * (j + 1) / 8.0
			# Zwischen zwei Rippen fällt das Papier nach innen
			for s: Array in [[a, m, 1.0, 0.86], [m, b, 0.86, 1.0]]:
				var ecke := func(w: float, h: float, mal: float) -> Vector3: return o + Vector3(cos(w) * cos(h) * mal, sin(h), sin(w) * cos(h) * mal) * r
				var t := ton.lightened(0.1) if s[2] > 0.9 else ton.darkened(0.14)
				var hin: Vector3 = ecke.call(m, (u + v) / 2.0, 1.0) - o
				Feinbau.blatt(k, ecke.call(s[0], u, s[2]), ecke.call(s[1], u, s[3]), ecke.call(s[1], v, s[3]), hin, t)
				Feinbau.blatt(k, ecke.call(s[0], u, s[2]), ecke.call(s[1], v, s[3]), ecke.call(s[0], v, s[2]), hin, t)
	k.drehteil(o + Vector3.DOWN * (r + 0.06), [[0.0, 0.012], [0.05, 0.006], [0.06, 0.012]], ton.darkened(0.2), 7)


## Fassung, Klammer und Draht an jeder Birne einer Kulisse.lichterkette, mit denselben Maßen aufgerufen
static func fassungen(k: Kulisse, a: Vector3, b: Vector3, haengt: float, abstand := 0.42) -> void:
	var n := maxi(2, roundi(a.distance_to(b) / abstand))
	for i in range(1, n):
		var t := float(i) / n
		var p := a.lerp(b, t) + Vector3.DOWN * haengt * 4.0 * t * (1.0 - t)
		k.drehteil(p + Vector3.DOWN * 0.064, [[0.0, 0.024], [0.008, 0.026], [0.012, 0.021], [0.02, 0.021], [0.024, 0.026], [0.032, 0.022], [0.05, 0.019]], Color("#3a3240"), 9)
		k.drehteil(p + Vector3.DOWN * 0.012, [[0.0, 0.014], [0.024, 0.014]], SCHWARZ, 7)
		MoebelFein.draht(k, p + Vector3.DOWN * 0.1, 0.0385, 0.0018, CHROM, 9)
		for s in 3:
			var w := TAU * s / 3.0
			k.rohr(p + Vector3(cos(w) * 0.025, -0.06, sin(w) * 0.025), p + Vector3(cos(w) * 0.0385, -0.1, sin(w) * 0.0385), 0.0016, CHROM, 3)
			k.rohr(p + Vector3(cos(w) * 0.0385, -0.1, sin(w) * 0.0385), p + Vector3(0, -0.158, 0), 0.0016, CHROM, 3)
