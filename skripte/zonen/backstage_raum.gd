class_name BackstageRaum
## Aussehen von Zone 3: Flur, VIP-Raum, Garderobe und Lager als je ein Netz aus Vertexfarben.
## Alles hier ist nur Bild. Kollisionen stehen in zone3.gd.
## Wände werden in ihrer eigenen Lage gebaut: x an der Wand entlang, y hoch, z in den Raum.

const STAHL := Color("#9aa1ab")
const DUNKEL := Color("#24222a")
const ROHR := Color("#7c6a58")
const CASE := Color("#3c3e4c")
const HOLZ := Color("#7a5a38")
const GOLD := Color("#b98d3c")
const KARTON := Color("#8c6c48")
const GELB := Color("#d8b030")
const PAPIER := Color("#ddd6c4")


## Netze eines Raums aufhängen
static func baue(wurzel: Node3D, name_: String, saat: int, macht: Callable, schatten := true) -> void:
	Kulisse.haenge_an(wurzel, Kulisse.hole(name_, saat, macht), schatten)


## Aussehen für etwas Umkippbares: die schlichten Klötze weg, ein eigenes Netz dran
static func kleide(z: Zerstoerbar, name_: String, macht: Callable) -> void:
	for n: Node in z.modell().get_children():
		n.free()
	var knoten := Node3D.new()
	Kulisse.haenge_an(knoten, Kulisse.hole(name_, hash(name_), macht), true)
	z.mit(knoten)


# --- Bausteine ---------------------------------------------------------------

static func _nord(k: Kulisse, z: float) -> void:
	k.stelle(Vector3(0, 0, z))


## Südwand: x läuft rückwärts, also überall -x angeben
static func _sued(k: Kulisse, z: float) -> void:
	k.stelle(Vector3(0, 0, z), 180)


## Westwand: x = -z der Welt
static func _west(k: Kulisse, x: float) -> void:
	k.stelle(Vector3(x, 0, 0), 90)


## Ostwand: x = z der Welt
static func _ost(k: Kulisse, x: float) -> void:
	k.stelle(Vector3(x, 0, 0), -90)


static func _hell(k: Kulisse, macht: Callable) -> void:
	k.stoff = "hell"
	macht.call()
	k.stoff = "matt"


static func _ring(k: Kulisse, mitte: Vector3, r: float, dick: float, ton: Color, u := Vector3.RIGHT, v := Vector3.UP, ecken := 14) -> void:
	for i in ecken:
		var a := TAU * i / ecken
		var b := TAU * (i + 1) / ecken
		k.rohr(mitte + (u * cos(a) + v * sin(a)) * r, mitte + (u * cos(b) + v * sin(b)) * r, dick, ton, 4)


## Aufgerolltes Kabel am Haken, in Wandlage
static func _kabelrolle(k: Kulisse, ort: Vector2, r: float, ton: Color) -> void:
	k.quader(Vector3(ort.x, ort.y + r - 0.02, 0.05), Vector3(0.05, 0.05, 0.1), STAHL)
	for i in 4:
		_ring(k, Vector3(ort.x + k.zufall.randf_range(-0.02, 0.02), ort.y + k.zufall.randf_range(-0.02, 0.02), 0.04 + i * 0.016), r - i * 0.012, 0.012, k.schwanke(ton, 0.15))
	k.kabel(Vector3(ort.x + r * 0.8, ort.y - r * 0.4, 0.08), Vector3(ort.x + r * 0.2, ort.y - r - 0.35, 0.03), 0.05, ton)


static func _kritzel(k: Kulisse, ort: Vector2, g: Vector2, ton: Color, zahl := 7) -> void:
	var p := Vector3(ort.x - g.x / 2.0, ort.y, 0.011)
	for i in zahl:
		var q := Vector3(ort.x - g.x / 2.0 + g.x * (i + 1.0) / zahl, ort.y + k.zufall.randf_range(-0.5, 0.5) * g.y, 0.011)
		k.rohr(p, q, 0.006, ton, 3)
		p = q
	k.rohr(Vector3(ort.x - g.x * 0.4, ort.y - g.y * 0.7, 0.012), Vector3(ort.x + g.x * 0.45, ort.y - g.y * 0.55, 0.012), 0.005, ton, 3)


## Zettel mit Zeilen: Setliste, Plan
static func _zettel(k: Kulisse, ort: Vector2, g := Vector2(0.24, 0.34), dreh := 0.0, grund := PAPIER) -> void:
	var war := k.lage
	k.lage = war * Transform3D(Basis(Vector3.BACK, deg_to_rad(dreh)), Vector3(ort.x, ort.y, 0))
	k.feld(Vector2.ZERO, g, 0.018, k.schwanke(grund, 0.06))
	k.feld(Vector2(0, g.y * 0.38), Vector2(g.x * 0.7, g.y * 0.07), 0.024, DUNKEL)
	var y := g.y * 0.22
	while y > -g.y * 0.42:
		var b := g.x * k.zufall.randf_range(0.35, 0.8)
		k.feld(Vector2(-g.x * 0.4 + b / 2.0, y), Vector2(b, 0.012), 0.024, Color("#4a4652") if k.zufall.randf() < 0.85 else Color("#b0303a"))
		y -= 0.035
	k.feld(Vector2(0, g.y * 0.5), Vector2(0.09, 0.035), 0.03, Color("#b8b4a8"), 4.0)
	k.lage = war


static func _feuerloescher(k: Kulisse, x: float, y := 0.55) -> void:
	k.quader(Vector3(x, y + 0.1, 0.02), Vector3(0.14, 0.34, 0.03), DUNKEL)
	k.walze(Vector3(x, y, 0.12), 0.085, 0.46, Color("#b8262a"), 10)
	k.drehteil(Vector3(x, y + 0.46, 0.12), [[0.0, 0.085], [0.05, 0.05], [0.09, 0.025]], Color("#b8262a"), 10)
	k.walze(Vector3(x, y + 0.55, 0.12), 0.022, 0.06, STAHL, 6)
	k.quader(Vector3(x + 0.04, y + 0.6, 0.12), Vector3(0.12, 0.025, 0.03), DUNKEL)
	k.kabel(Vector3(x - 0.02, y + 0.57, 0.14), Vector3(x - 0.09, y + 0.15, 0.2), 0.04, DUNKEL, 0.012)
	k.feld(Vector2(x, y + 0.24), Vector2(0.09, 0.12), 0.208, PAPIER)
	k.feld(Vector2(x, y + 1.05), Vector2(0.2, 0.2), 0.016, Color("#c4262c"))
	k.feld(Vector2(x, y + 1.04), Vector2(0.05, 0.12), 0.022, PAPIER)


static func _schaltkasten(k: Kulisse, x: float, y: float, offen := false) -> void:
	k.quader(Vector3(x, y, 0.06), Vector3(0.55, 0.7, 0.12), Color("#7b8088"), 0.015)
	if offen:
		k.feld(Vector2(x, y + 0.35), Vector2(0.45, 0.6), 0.126, DUNKEL)
		for r in 3:
			for i in 6:
				k.quader(Vector3(x - 0.17 + i * 0.068, y + 0.14 + r * 0.19, 0.135), Vector3(0.045, 0.09, 0.02), Color("#d8d4c8") if k.zufall.randf() < 0.8 else Color("#c4262c"))
		for i in 4:
			k.kabel(Vector3(x - 0.15 + i * 0.1, y, 0.1), Vector3(x - 0.3 + i * 0.2, y - 0.5, 0.03), 0.08, [Color("#2a2a30"), Color("#8a2f34"), Color("#2f5a8a"), GELB][i], 0.01)
		k.quader(Vector3(x + 0.55, y + 0.02, 0.03), Vector3(0.45, 0.66, 0.025), Color("#6a7078"), 0.0)
	else:
		k.feld(Vector2(x + 0.18, y + 0.35), Vector2(0.03, 0.12), 0.128, DUNKEL)
	k.vieleck(PackedVector2Array([Vector2(x - 0.2, y + 0.73), Vector2(x, y + 0.73), Vector2(x - 0.1, y + 0.9)]), 0.02, GELB)
	k.feld(Vector2(x - 0.1, y + 0.78), Vector2(0.025, 0.06), 0.027, DUNKEL, -15)
	k.rohr(Vector3(x, y + 0.7, 0.06), Vector3(x, 3.45, 0.06), 0.025, STAHL)


## Flightcase auf seiner Unterseite, vorn und hinten gleich
static func _case(k: Kulisse, unten: Vector3, g: Vector3, rollen := false, ton := CASE, dreh := 0.0) -> void:
	var war := k.lage
	k.lage = war * Transform3D(Basis(Vector3.UP, deg_to_rad(dreh)), unten)
	var h := 0.1 if rollen else 0.0
	if rollen:
		for x: float in [-1.0, 1.0]:
			for z: float in [-1.0, 1.0]:
				var p := Vector3(x * (g.x / 2.0 - 0.11), 0, z * (g.z / 2.0 - 0.09))
				k.quader(p + Vector3(0, 0.08, 0), Vector3(0.1, 0.025, 0.1), STAHL)
				k.rohr(p + Vector3(-0.025, 0.045, 0), p + Vector3(0.025, 0.045, 0), 0.045, DUNKEL, 8)
	var hoch := g.y - h
	k.quader(Vector3(0, h, 0), Vector3(g.x - 0.02, hoch, g.z - 0.02), k.schwanke(ton, 0.08), 0.012)
	var d := 0.035
	for a: float in [-1.0, 1.0]:
		for b: float in [-1.0, 1.0]:
			k.kasten(Vector3(a * (g.x / 2.0 - d / 2.0), h + hoch / 2.0, b * (g.z / 2.0 - d / 2.0)), Vector3(d, hoch, d), STAHL.darkened(0.12))
		for y: float in [h + d / 2.0, h + hoch - d / 2.0]:
			k.kasten(Vector3(0, y, a * (g.z / 2.0 - d / 2.0 + 0.002)), Vector3(g.x, d, d), STAHL)
			k.kasten(Vector3(a * (g.x / 2.0 - d / 2.0 + 0.002), y, 0), Vector3(d, d, g.z), STAHL)
			for b: float in [-1.0, 1.0]:
				k.kugel(Vector3(a * (g.x / 2.0 - d / 2.0), y, b * (g.z / 2.0 - d / 2.0)), 0.032, STAHL.lightened(0.15), 7)
	for s: float in [-1.0, 1.0]:
		var z := s * (g.z / 2.0 - 0.004)
		k.kasten(Vector3(0, h + hoch * 0.62, z), Vector3(g.x - 0.05, 0.018, 0.012), STAHL.darkened(0.2))
		for x: float in [-0.28, 0.28]:
			k.kasten(Vector3(x * g.x, h + hoch * 0.62, z + s * 0.006), Vector3(0.09, 0.11, 0.016), STAHL.lightened(0.1))
			k.kasten(Vector3(x * g.x, h + hoch * 0.6, z + s * 0.016), Vector3(0.04, 0.05, 0.01), DUNKEL)
		# Schablonenschrift als Balken und ein Aufkleber
		for i in 5:
			k.kasten(Vector3(-g.x * 0.14 + i * 0.075, h + hoch * 0.33, z), Vector3(0.05, 0.085, 0.006), Color("#c8c4b8"))
		k.kasten(Vector3(g.x * 0.3, h + hoch * 0.28, z + s * 0.001), Vector3(0.16, 0.11, 0.008), [Color("#c4262c"), GELB, Color("#2f8a6a")][k.zufall.randi() % 3])
	for s: float in [-1.0, 1.0]:
		k.kasten(Vector3(s * (g.x / 2.0 - 0.004), h + hoch * 0.55, 0), Vector3(0.012, 0.12, 0.22), DUNKEL)
		_ring(k, Vector3(s * (g.x / 2.0 + 0.002), h + hoch * 0.55, 0), 0.05, 0.008, STAHL, Vector3.BACK, Vector3.UP, 8)
		for z: float in [-0.3, 0.3]:
			k.kasten(Vector3(s * (g.x / 2.0 - 0.002), h + hoch * 0.55, z * g.z), Vector3(0.014, 0.1, 0.08), STAHL)
			k.kasten(Vector3(s * (g.x / 2.0 + 0.008), h + hoch * 0.53, z * g.z), Vector3(0.008, 0.045, 0.035), DUNKEL)
		k.kasten(Vector3(s * (g.x / 2.0 - 0.006), h + hoch * 0.24, -g.z * 0.17), Vector3(0.012, 0.11, 0.19), [PAPIER, GELB, Color("#c4262c")][k.zufall.randi() % 3])
		for i in 4:
			k.kasten(Vector3(s * (g.x / 2.0 - 0.006), h + hoch * 0.26, g.z * 0.06 + i * 0.06), Vector3(0.012, 0.07, 0.035), Color("#c8c4b8"))
	k.lage = war


static func _holzkiste(k: Kulisse, unten: Vector3, g: Vector3, dreh := 0.0, ton := HOLZ) -> void:
	var war := k.lage
	k.lage = war * Transform3D(Basis(Vector3.UP, deg_to_rad(dreh)), unten)
	k.quader(Vector3.ZERO, g - Vector3(0.05, 0.01, 0.05), ton.darkened(0.3))
	for s: float in [-1.0, 1.0]:
		var n := maxi(2, roundi(g.y / 0.14))
		for i in n:
			var y := g.y * (i + 0.5) / n
			k.kasten(Vector3(0, y, s * (g.z / 2.0 - 0.018)), Vector3(g.x - 0.02, g.y / n - 0.018, 0.02), k.schwanke(ton, 0.14))
			k.kasten(Vector3(s * (g.x / 2.0 - 0.018), y, 0), Vector3(0.02, g.y / n - 0.018, g.z - 0.02), k.schwanke(ton, 0.14))
		for x: float in [-1.0, 1.0]:
			k.kasten(Vector3(x * (g.x / 2.0 - 0.04), g.y / 2.0, s * (g.z / 2.0 - 0.006)), Vector3(0.07, g.y, 0.014), ton.lightened(0.08))
		var a := Vector3(-g.x / 2.0 + 0.09, 0.06, s * (g.z / 2.0 - 0.006))
		k.rohr(a, a + Vector3(g.x - 0.18, g.y - 0.12, 0), 0.022, ton.darkened(0.08), 4)
		k.kasten(Vector3(0, g.y * 0.5, s * (g.z / 2.0 - 0.004)), Vector3(minf(g.x * 0.3, 0.3), 0.1, 0.02), Color("#c9bfa4"))
	k.kasten(Vector3(0, g.y - 0.01, 0), Vector3(g.x - 0.02, 0.02, g.z - 0.02), ton.lightened(0.05))
	k.lage = war


static func _karton(k: Kulisse, unten: Vector3, g: Vector3, dreh := 0.0, offen := false) -> void:
	var war := k.lage
	k.lage = war * Transform3D(Basis(Vector3.UP, deg_to_rad(dreh)), unten)
	var ton := k.schwanke(KARTON, 0.14)
	k.quader(Vector3.ZERO, g, ton, 0.012)
	k.kasten(Vector3(0, g.y * 0.72, 0), Vector3(0.09, g.y * 0.56, g.z + 0.006), ton.lightened(0.28))
	k.kasten(Vector3(-g.x * 0.24, g.y * 0.3, 0), Vector3(g.x * 0.3, g.y * 0.2, g.z + 0.004), PAPIER)
	if offen:
		var farben := [Color("#e8e2d4"), Color("#c4262c"), DUNKEL, Color("#e85aa0")]
		for i in 4:
			k.quader(Vector3(-g.x * 0.3 + i * g.x * 0.2, g.y - 0.02, 0), Vector3(g.x * 0.17, 0.05 + 0.01 * (i % 2), g.z * 0.75), farben[i], 0.02)
		for s: float in [-1.0, 1.0]:
			k.viereck(Vector3(-g.x / 2.0, g.y, s * g.z / 2.0), Vector3(-g.x / 2.0, g.y + 0.09, s * (g.z / 2.0 + 0.07)), Vector3(g.x / 2.0, g.y + 0.09, s * (g.z / 2.0 + 0.07)), Vector3(g.x / 2.0, g.y, s * g.z / 2.0), ton.lightened(0.1))
			k.viereck(Vector3(g.x / 2.0, g.y, s * g.z / 2.0), Vector3(g.x / 2.0, g.y + 0.09, s * (g.z / 2.0 + 0.07)), Vector3(-g.x / 2.0, g.y + 0.09, s * (g.z / 2.0 + 0.07)), Vector3(-g.x / 2.0, g.y, s * g.z / 2.0), ton)
	k.lage = war


static func _fass(k: Kulisse, unten: Vector3, r := 0.24, hoch := 0.62, ton := Color("#8a8f98")) -> void:
	k.drehteil(unten, [[0.0, r * 0.88], [0.04, r], [hoch * 0.3, r * 1.02], [hoch * 0.7, r * 1.02], [hoch - 0.04, r], [hoch, r * 0.88]], ton, 14)
	for y: float in [0.16, hoch * 0.5, hoch - 0.16]:
		k.drehteil(unten + Vector3.UP * y, [[0.0, r * 1.05], [0.03, r * 1.05]], ton.lightened(0.2), 14)
	k.drehteil(unten + Vector3.UP * hoch, [[0.0, r * 0.3], [0.03, r * 0.24]], ton.darkened(0.3), 8)


static func _bierkiste(k: Kulisse, unten: Vector3, voll := true, ton := Color("#7a3430")) -> void:
	var t := k.schwanke(ton, 0.1)
	k.quader(unten, Vector3(0.4, 0.1, 0.3), t, 0.01)
	for s: float in [-1.0, 1.0]:
		k.kasten(unten + Vector3(0, 0.25, s * 0.14), Vector3(0.4, 0.05, 0.022), t.lightened(0.08))
		k.kasten(unten + Vector3(s * 0.19, 0.25, 0), Vector3(0.022, 0.05, 0.3), t.lightened(0.08))
		for x: float in [-1.0, 1.0]:
			k.kasten(unten + Vector3(x * 0.185, 0.16, s * 0.135), Vector3(0.035, 0.14, 0.035), t)
	k.kasten(unten + Vector3(0, 0.05, 0.151), Vector3(0.18, 0.05, 0.006), PAPIER)
	if voll:
		for i in 4:
			for j in 3:
				var o := unten + Vector3(-0.135 + i * 0.09, 0.1, -0.085 + j * 0.085)
				k.drehteil(o, [[0.0, 0.032], [0.13, 0.032], [0.17, 0.013], [0.21, 0.013]], Color("#5a3018"), 6)
				k.walze(o + Vector3.UP * 0.21, 0.015, 0.012, GELB, 6)


## Regal vor einer Wand (in Wandlage), Fächer voller Zeug. Tiefe 0,42 m.
static func _regal(k: Kulisse, a: float, e: float) -> void:
	var holz := Color("#66503a")
	var x := a
	var breite := (e - a) / maxf(1.0, roundf((e - a) / 1.15))
	while x <= e + 0.01:
		for z: float in [0.03, 0.4]:
			k.kasten(Vector3(x, 1.25, z), Vector3(0.05, 2.5, 0.05), Color("#565c66"))
		k.rohr(Vector3(x, 0.2, 0.03), Vector3(x, 0.9, 0.4), 0.012, Color("#565c66"), 4)
		x += breite
	for y: float in [0.14, 0.86, 1.58, 2.3]:
		k.kasten(Vector3((a + e) / 2.0, y, 0.21), Vector3(e - a + 0.06, 0.04, 0.42), k.schwanke(holz, 0.08))
		k.kasten(Vector3((a + e) / 2.0, y - 0.005, 0.425), Vector3(e - a + 0.06, 0.05, 0.012), holz.darkened(0.25))
		var p := a + 0.06
		while p < e - 0.2:
			var art := k.zufall.randi() % 7
			var b := k.zufall.randf_range(0.28, 0.5)
			b = minf(b, e - p - 0.04)
			var o := Vector3(p + b / 2.0, y + 0.02, 0.22)
			var h := k.zufall.randf_range(0.22, 0.46)
			match art:
				0: _karton(k, o, Vector3(b - 0.03, h, 0.34), k.zufall.randf_range(-6, 6))
				1: _case(k, o, Vector3(b - 0.02, h, 0.36), false, [CASE, Color("#4a3a48"), Color("#2f4448")][k.zufall.randi() % 3])
				2:
					if b > 0.4: _bierkiste(k, o, true, [Color("#7a3430"), Color("#345a3a"), Color("#8a6a24")][k.zufall.randi() % 3])
					else: _karton(k, o, Vector3(b - 0.03, h, 0.3), 0, true)
				3: k.box(o, Vector3(b - 0.03, h + 0.1, 0.3), Color("#2a2832"), Color("#4a4658"), 1)
				4:
					for i in int(b / 0.15):
						var q := Vector3(p + 0.08 + i * 0.15, y + 0.02, 0.24)
						k.walze(q, 0.065, 0.17, [Color("#b8262a"), Color("#2f5a8a"), PAPIER, GELB][k.zufall.randi() % 4], 9)
						k.walze(q + Vector3.UP * 0.17, 0.07, 0.015, STAHL, 9)
				5:
					for i in 4:
						_ring(k, Vector3(o.x, o.y + 0.02 + i * 0.022, o.z), b * 0.36, 0.014, DUNKEL if i % 2 else Color("#343a48"), Vector3.RIGHT, Vector3.BACK)
				6:
					_holzkiste(k, o, Vector3(b - 0.03, h, 0.34), k.zufall.randf_range(-5, 5))
			p += b + 0.02


static func _neonroehre(k: Kulisse, a: Vector3, b: Vector3, ton: Color) -> void:
	var d := (b - a).normalized()
	k.kasten((a + b) / 2.0 + Vector3.UP * 0.05, Vector3(absf(d.x) * a.distance_to(b) + 0.1, 0.05, absf(d.z) * a.distance_to(b) + 0.1), Color("#8a8f98"))
	for p: Vector3 in [a, b]:
		k.kasten(p, Vector3(0.08, 0.08, 0.08), DUNKEL)
		k.rohr(p + Vector3.UP * 0.05, Vector3(p.x, 3.5, p.z), 0.008, DUNKEL, 3)
	_hell(k, func() -> void: k.rohr(a + d * 0.04, b - d * 0.04, 0.028, ton, 8))


## Rohre, Kabel und Schellen unter der Decke, von a nach b
static func _rohrzug(k: Kulisse, a: Vector3, b: Vector3, r: float, ton: Color) -> void:
	k.rohr(a, b, r, ton, 9)
	var n := int(a.distance_to(b) / 1.4)
	var d := (b - a).normalized()
	for i in n:
		var p := a.lerp(b, (i + 0.5) / n)
		k.rohr(p - d * 0.035, p + d * 0.035, r * 1.3, ton.darkened(0.3), 9)
		k.kasten(Vector3(p.x, (p.y + 3.5) / 2.0, p.z), Vector3(0.02, 3.5 - p.y, 0.02), DUNKEL)


static func _kabelbuendel(k: Kulisse, a: Vector3, b: Vector3) -> void:
	var n := maxi(1, int(a.distance_to(b) / 1.6))
	var farben := [Color("#1c1c22"), Color("#2c2c36"), Color("#6a2a30"), Color("#24406a")]
	for i in n:
		var p := a.lerp(b, float(i) / n)
		var q := a.lerp(b, float(i + 1) / n)
		for j in 4:
			var v := Vector3(0, (j % 2) * 0.03, j * 0.028 - 0.04)
			k.kabel(p + v, q + v, k.zufall.randf_range(0.05, 0.16), farben[j], 0.011)
		k.kasten(q, Vector3(0.05, 0.08, 0.16), STAHL.darkened(0.2))
		k.kasten(Vector3(q.x, (q.y + 3.5) / 2.0, q.z), Vector3(0.015, 3.5 - q.y, 0.015), DUNKEL)


## Zarge um eine Tür, in Wandlage
static func _zarge(k: Kulisse, x: float, breite: float, hoch: float, ton := Color("#2e2a30")) -> void:
	for s: float in [-1.0, 1.0]:
		k.quader(Vector3(x + s * (breite / 2.0 + 0.06), 0, 0.03), Vector3(0.12, hoch + 0.06, 0.06), ton, 0.012)
		for y: float in [0.3, hoch - 0.3]:
			k.kasten(Vector3(x + s * (breite / 2.0 + 0.06), y, 0.062), Vector3(0.03, 0.03, 0.006), STAHL)
	k.quader(Vector3(x, hoch, 0.035), Vector3(breite + 0.3, 0.12, 0.07), ton.lightened(0.08), 0.012)


static func _boden_dreck(k: Kulisse, f: Rect2, risse: int, flecken: int) -> void:
	k.stelle(Vector3.ZERO)
	for i in flecken:
		var p := Vector3(k.zufall.randf_range(f.position.x, f.end.x), 0.003 + i % 3 * 0.001, k.zufall.randf_range(f.position.y, f.end.y))
		k.lache(p, k.zufall.randf_range(0.12, 0.4), [Color("#34302e"), Color("#3a332a"), Color("#55524e")][i % 3])
	for i in risse:
		var p := Vector3(k.zufall.randf_range(f.position.x, f.end.x), 0.008, k.zufall.randf_range(f.position.y, f.end.y))
		var w := k.zufall.randf() * TAU
		for j in 7:
			w += k.zufall.randf_range(-0.8, 0.8)
			var q := (p + Vector3(cos(w), 0, sin(w)) * 0.16).clamp(Vector3(f.position.x, 0, f.position.y), Vector3(f.end.x, 0.01, f.end.y))
			var s := Vector3(-sin(w), 0, cos(w)) * 0.008 * (1.0 - j / 8.0)
			k.viereck(p - s, q - s * 0.7, q + s * 0.7, p + s, Color("#232124"))
			p = q


## Schräg gestreiftes Warnband auf dem Boden, von a nach b
static func _warnband(k: Kulisse, a: Vector3, b: Vector3, breite := 0.09) -> void:
	var d := (b - a).normalized()
	var s := Vector3(-d.z, 0, d.x) * breite / 2.0
	var n := int(a.distance_to(b) / 0.12)
	for i in n:
		var p := a + d * 0.12 * i
		var q := p + d * 0.12
		k.viereck(p - s, q - s, q + s, p + s, GELB if i % 2 else DUNKEL)


static func _kippen(k: Kulisse, f: Rect2, zahl: int) -> void:
	for i in zahl:
		var p := Vector3(k.zufall.randf_range(f.position.x, f.end.x), 0.012, k.zufall.randf_range(f.position.y, f.end.y))
		var w := k.zufall.randf() * TAU
		k.rohr(p, p + Vector3(cos(w), 0, sin(w)) * 0.05, 0.006, PAPIER, 4)
		k.rohr(p, p - Vector3(cos(w), 0, sin(w)) * 0.022, 0.0062, Color("#c98a3a"), 4)


# --- Flur ----------------------------------------------------------------------

static func flur(k: Kulisse) -> void:
	var unten := Color("#424d58")
	var oben := Color("#666c74")
	# Wände: Sockelfarbe, Stoßkante, Fußleiste. Türen aussparen.
	for seite: Array in [[-1.35, 8.0, false], [1.35, 14.0, true]]:
		var sued: bool = seite[2]
		if sued: _sued(k, seite[0])
		else: _nord(k, seite[0])
		var v := -1.0 if sued else 1.0
		var t: float = seite[1]
		for s: Vector2 in [Vector2(-0.15, t - 0.72), Vector2(t + 0.72, 23.85)]:
			var x := s.x
			while x < s.y - 0.01:
				var e := minf(x + 0.9, s.y)
				k.feld(Vector2(v * (x + e) / 2.0, 0.55), Vector2(e - x, 1.1), 0.001, k.schwanke(unten, 0.07))
				x = e
			k.quader(Vector3(v * (s.x + s.y) / 2.0, 1.1, 0.02), Vector3(s.y - s.x, 0.07, 0.04), Color("#2c323c"), 0.012)
			k.quader(Vector3(v * (s.x + s.y) / 2.0, 0.0, 0.015), Vector3(s.y - s.x, 0.12, 0.03), Color("#2a2a30"), 0.008)
		_zarge(k, v * t, 1.2, 2.2)
		# Schrammen auf Hüfthöhe
		for i in 90:
			var x := k.zufall.randf_range(0.1, 23.6)
			if absf(x - t) > 0.9:
				k.feld(Vector2(v * x, k.zufall.randf_range(0.2, 1.0)), Vector2(k.zufall.randf_range(0.05, 0.28), 0.008), 0.0075, unten.lightened(k.zufall.randf_range(-0.25, 0.3)), k.zufall.randf_range(-18, 18))
	# Nordwand
	_nord(k, -1.35)
	k.putzstelle(Vector2(1.2, 2.55), Vector2(0.42, 0.28), oben, Color("#8a4a38"))
	k.putzstelle(Vector2(10.3, 1.9), Vector2(0.55, 0.4), oben, Color("#8a4a38"))
	k.putzstelle(Vector2(15.3, 2.7), Vector2(0.35, 0.3), oben, Color("#8a4a38"))
	k.putzstelle(Vector2(21.4, 0.62), Vector2(0.4, 0.24), unten, Color("#8a4a38"))
	k.plakat(Vector2(1.0, 1.75), Vector2(0.6, 0.85), Color("#c8b48a"), Color("#8a2430"), 0, -3)
	k.plakat(Vector2(2.2, 1.6), Vector2(0.5, 0.7), Color("#2a3a5a"), GELB, 2, 4)
	_zettel(k, Vector2(2.85, 1.55), Vector2(0.24, 0.34), -5)
	_schaltkasten(k, 5.7, 1.3, true)
	_feuerloescher(k, 6.85)
	_kritzel(k, Vector2(9.6, 1.45), Vector2(0.5, 0.14), Color("#d84a8a"))
	for i in 3:
		_zettel(k, Vector2(9.1 + i * 0.3, 1.75 - 0.05 * (i % 2)), Vector2(0.23, 0.33), k.zufall.randf_range(-6, 6))
	_kabelrolle(k, Vector2(11.3, 1.85), 0.24, Color("#c8601c"))
	_kabelrolle(k, Vector2(11.95, 1.85), 0.22, Color("#22222a"))
	k.plakat(Vector2(13.0, 1.8), Vector2(0.75, 1.05), Color("#e8dcc0"), Color("#2a2036"), 4, 2)
	k.plakat(Vector2(13.85, 1.65), Vector2(0.55, 0.75), Color("#a8324a"), PAPIER, 5, -5)
	k.plakat(Vector2(14.5, 2.05), Vector2(0.45, 0.6), Color("#2f6a5a"), PAPIER, 3, 6)
	_kritzel(k, Vector2(16.4, 1.6), Vector2(0.7, 0.2), DUNKEL, 10)
	_schaltkasten(k, 19.6, 1.35)
	_feuerloescher(k, 20.6)
	_kabelrolle(k, Vector2(21.9, 1.9), 0.25, Color("#22222a"))
	k.plakat(Vector2(22.9, 1.7), Vector2(0.65, 0.9), Color("#c8b48a"), Color("#2a3a5a"), 1, -2)
	# Fallrohre, Leerrohre, Dosen und Wasserläufer
	for seite: Array in [[false, [5.15, 8.8, 16.0, 18.9, 23.4]], [true, [-2.2, -8.4, -13.0, -18.4, -21.7]]]:
		if seite[0]: _sued(k, 1.35)
		else: _nord(k, -1.35)
		for x: float in seite[1]:
			k.rohr(Vector3(x, 0.12, 0.05), Vector3(x, 3.45, 0.05), 0.035, ROHR.darkened(0.1), 8)
			for y: float in [0.6, 1.7, 2.8]:
				k.kasten(Vector3(x, y, 0.045), Vector3(0.11, 0.05, 0.09), STAHL.darkened(0.3))
			k.rohr(Vector3(x + 0.11, 1.5, 0.02), Vector3(x + 0.11, 3.45, 0.02), 0.013, STAHL, 5)
			k.quader(Vector3(x + 0.11, 1.4, 0.03), Vector3(0.11, 0.13, 0.05), Color("#d8d4c8"), 0.012)
			k.schliere(Vector2(x - 0.09, 3.3), 0.07, k.zufall.randf_range(0.5, 1.3), 0.0055, Color("#535660"))
		for i in 9:
			var x := k.zufall.randf_range(1.0, 22.0) * (-1.0 if seite[0] else 1.0)
			k.schliere(Vector2(x, 3.45), k.zufall.randf_range(0.05, 0.16), k.zufall.randf_range(0.3, 0.9), 0.0055, Color("#575b63"))
	# Lüftungsgitter
	for x: float in [3.3, 12.2, 17.0]:
		k.quader(Vector3(x, 2.75, 0.015), Vector3(0.6, 0.34, 0.03), STAHL.darkened(0.25), 0.008)
		for i in 5:
			k.kasten(Vector3(x, 2.8 + i * 0.06, 0.034), Vector3(0.52, 0.022, 0.008), DUNKEL)
	# Südwand
	_sued(k, 1.35)
	k.putzstelle(Vector2(-4.6, 2.2), Vector2(0.6, 0.45), oben, Color("#8a4a38"))
	k.putzstelle(Vector2(-17.6, 2.5), Vector2(0.5, 0.35), oben, Color("#8a4a38"))
	k.putzstelle(Vector2(-22.6, 0.6), Vector2(0.45, 0.3), unten, Color("#8a4a38"))
	_kabelrolle(k, Vector2(-3.0, 1.8), 0.25, Color("#22222a"))
	k.plakat(Vector2(-5.9, 1.75), Vector2(0.8, 1.1), Color("#2a2036"), Color("#e85aa0"), 0, 3)
	k.plakat(Vector2(-6.85, 1.6), Vector2(0.55, 0.75), Color("#c8b48a"), Color("#8a2430"), 4, -4)
	for i in 4:
		_zettel(k, Vector2(-7.55 - i * 0.29, 1.7 + 0.08 * (i % 2)), Vector2(0.23, 0.32), k.zufall.randf_range(-7, 7))
	_feuerloescher(k, -9.3)
	_schaltkasten(k, -10.5, 1.4)
	_kritzel(k, Vector2(-11.9, 2.2), Vector2(0.6, 0.18), Color("#e8e2d4"))
	k.plakat(Vector2(-15.7, 1.75), Vector2(0.75, 1.05), Color("#a8324a"), GELB, 2, -3)
	k.plakat(Vector2(-16.65, 1.9), Vector2(0.5, 0.7), Color("#e8dcc0"), Color("#2f6a5a"), 1, 5)
	_kabelrolle(k, Vector2(-19.2, 1.85), 0.27, Color("#c8601c"))
	_schaltkasten(k, -20.6, 1.3, true)
	k.plakat(Vector2(-22.6, 1.8), Vector2(0.7, 0.95), Color("#2a3a5a"), PAPIER, 3, 2)
	_kritzel(k, Vector2(-1.4, 1.5), Vector2(0.55, 0.2), Color("#2fd0c8"), 9)
	_zettel(k, Vector2(-0.6, 1.7), Vector2(0.28, 0.4), 4)
	# Stirnwand am Eingang: Tür zum Club mit Lichtspalt
	_west(k, -0.15)
	_zarge(k, 0.0, 1.3, 2.3)
	k.feld(Vector2(0, 1.15), Vector2(1.3, 2.3), 0.006, Color("#3a2e38"))
	k.quader(Vector3(0, 0.02, 0.012), Vector3(1.22, 2.24, 0.02), Color("#54453e"), 0.006)
	for y: float in [0.35, 1.35]:
		k.quader(Vector3(0, y, 0.026), Vector3(0.9, 0.7, 0.012), Color("#61504a"), 0.004)
	k.rohr(Vector3(-0.45, 1.05, 0.07), Vector3(0.45, 1.05, 0.07), 0.022, STAHL)
	_hell(k, func() -> void:
		k.kasten(Vector3(0, 0.012, 0.03), Vector3(1.2, 0.012, 0.014), Color("#c85aff"))
		k.kasten(Vector3(0, 2.62, 0.04), Vector3(0.46, 0.17, 0.02), Color("#2fbf6a")))
	k.feld(Vector2(-0.1, 2.62), Vector2(0.16, 0.035), 0.058, PAPIER)
	k.vieleck(PackedVector2Array([Vector2(-0.02, 2.67), Vector2(0.08, 2.62), Vector2(-0.02, 2.57)]), 0.064, PAPIER)
	# Decke: Lüftungskanal, Rohre, Kabel, Lampengehäuse, Querträger
	k.stelle(Vector3.ZERO)
	var blech := Color("#878e96")
	var x := 0.0
	while x < 23.8:
		var e := minf(x + 1.5, 23.85)
		k.kasten(Vector3((x + e) / 2.0, 3.24, 0.82), Vector3(e - x - 0.04, 0.3, 0.46), k.schwanke(blech, 0.08))
		k.kasten(Vector3(x + 0.02, 3.24, 0.82), Vector3(0.06, 0.35, 0.51), blech.darkened(0.25))
		k.kasten(Vector3(x + 0.02, 3.44, 0.82), Vector3(0.03, 0.12, 0.54), DUNKEL)
		x = e
	for gx: float in [5.5, 12.8, 20.0]:
		for i in 6:
			k.kasten(Vector3(gx - 0.25 + i * 0.1, 3.086, 0.82), Vector3(0.05, 0.008, 0.34), DUNKEL)
	_rohrzug(k, Vector3(-0.15, 3.3, -1.18), Vector3(23.85, 3.3, -1.18), 0.085, ROHR)
	_rohrzug(k, Vector3(-0.15, 3.36, -0.9), Vector3(23.85, 3.36, -0.9), 0.045, Color("#8a3a34"))
	_rohrzug(k, Vector3(-0.15, 3.38, -0.68), Vector3(23.85, 3.38, -0.68), 0.032, Color("#54707c"))
	for ax: float in [7.2, 17.6]:
		k.rohr(Vector3(ax, 3.3, -1.18), Vector3(ax, 1.2, -1.22), 0.04, ROHR)
		_ring(k, Vector3(ax, 1.5, -1.14), 0.09, 0.016, Color("#b8262a"))
	_kabelbuendel(k, Vector3(-0.1, 3.3, -0.4), Vector3(23.8, 3.3, -0.4))
	for lx: float in [2.5, 9.5, 16.0, 22.0]:
		k.quader(Vector3(lx, 3.38, 0), Vector3(1.34, 0.09, 0.28), Color("#a8acb0"), 0.02)
		for s: float in [-0.64, 0.64]:
			k.quader(Vector3(lx + s, 3.29, 0), Vector3(0.07, 0.1, 0.24), Color("#6a6e74"), 0.012)
			k.kasten(Vector3(lx + s, 3.48, 0), Vector3(0.03, 0.04, 0.03), DUNKEL)
		for z: float in [-0.11, 0.11]:
			k.rohr(Vector3(lx - 0.64, 3.27, z), Vector3(lx + 0.64, 3.27, z), 0.006, DUNKEL, 3)
	for tx: float in [6.0, 12.6, 19.0]:
		k.kasten(Vector3(tx, 3.45, 0), Vector3(0.16, 0.1, 2.7), Color("#38343e"))
	# Boden: Fugen, Klebeband, Flecken, Müll an den Rändern, Kabel am Fuß der Wand
	for i in 19:
		k.matte(Vector3(1.25 * i + 0.5, 0.002, 0), Vector2(0.016, 2.7), Color("#35353a"))
	_boden_dreck(k, Rect2(0.3, -1.0, 23, 2.0), 9, 26)
	k.stelle(Vector3.ZERO)
	for i in 30:
		var bx := 0.5 + i * 0.78
		k.matte(Vector3(bx, 0.009, -1.08), Vector2(0.45, 0.06), GELB)
		k.matte(Vector3(bx + 0.3, 0.009, 1.08), Vector2(0.45, 0.06), GELB)
	for ax: float in [6.6, 15.8, 21.0]:
		for dx: float in [0.0, 0.3]:
			for s: float in [-1.0, 1.0]:
				k.matte(Vector3(ax + dx, 0.011 + 0.001 * s, s * 0.1), Vector2(0.3, 0.07), PAPIER.darkened(0.15), s * 40.0)
	k.muell(Rect2(0.2, -1.28, 23.4, 0.22), 45)
	k.muell(Rect2(0.2, 1.06, 23.4, 0.22), 45)
	_kippen(k, Rect2(0.2, -1.3, 23.4, 2.6), 80)
	for i in 14:
		var a := Vector3(i * 1.68, 0.018, -1.28 + k.zufall.randf() * 0.04)
		k.rohr(a, Vector3((i + 1) * 1.68, 0.018, -1.28 + k.zufall.randf() * 0.04), 0.016, DUNKEL, 4)


## Gehäuseinhalt einer Leuchtstofflampe: zwei Röhren, eigenes Netz zum Flackern
static func roehre(k: Kulisse) -> void:
	k.stoff = "hell"
	for z: float in [-0.065, 0.065]:
		k.rohr(Vector3(-0.6, 0, z), Vector3(0.6, 0, z), 0.032, Color("#eefff2"), 8)


## Aufgesetzte Füllungen, Beschläge und Aufkleber auf einem Türblatt, x von der Angel aus
static func tuerblatt(k: Kulisse, breite: float, hoch: float) -> void:
	for s: float in [-1.0, 1.0]:
		k.stelle(Vector3(breite / 2.0, 0, s * 0.06), 0 if s > 0 else 180)
		for y: float in [0.18, 1.2]:
			k.quader(Vector3(0, y, 0.006), Vector3(breite - 0.3, 0.8, 0.012), Color("#64524a"), 0.005)
		k.quader(Vector3(0, 0.02, 0.008), Vector3(breite - 0.04, 0.14, 0.016), STAHL.darkened(0.2))
		k.plakat(Vector2(-s * 0.12, 1.55), Vector2(0.3, 0.4), Color("#c8b48a"), Color("#8a2430"), 2 if s > 0 else 0, 4)
		for i in 5:
			k.feld(Vector2(k.zufall.randf_range(-0.35, 0.35), k.zufall.randf_range(0.3, 1.1)), Vector2(0.09, 0.07), 0.022 + i * 0.001, [Color("#2fd0c8"), GELB, Color("#e85aa0"), PAPIER][i % 4], k.zufall.randf_range(-30, 30))


# --- Umkippbares ---------------------------------------------------------------

static func flightstapel(k: Kulisse, g: Vector3) -> void:
	var h := g.y / 3.0
	for i in 3:
		var x := (i % 2) * 0.06 - 0.03
		if i == 1:
			_case(k, Vector3(x - g.x * 0.23, h * i, 0), Vector3(g.x * 0.5, h - 0.006, g.z - 0.1), false, Color("#4a3a48"))
			_case(k, Vector3(x + g.x * 0.27, h * i, 0), Vector3(g.x * 0.44, h - 0.006, g.z - 0.14), false, CASE, 3.0)
		else:
			_case(k, Vector3(x, h * i, 0), Vector3(g.x - 0.08 - i * 0.04, h - 0.006, g.z - 0.08), i == 0)
	k.kabel(Vector3(-g.x * 0.3, g.y + 0.005, -0.3), Vector3(g.x * 0.25, g.y + 0.005, 0.2), -0.04, Color("#c8601c"))
	_ring(k, Vector3(g.x * 0.2, g.y + 0.012, -0.1), 0.17, 0.012, DUNKEL, Vector3.RIGHT, Vector3.BACK)
	k.becher(Vector3(-g.x * 0.28, g.y, 0.2))
	k.flasche(Vector3(-g.x * 0.18, g.y, 0.28), 0.25, 0.034, Color("#3f5a2a"))


static func lagerstapel(k: Kulisse, g: Vector3) -> void:
	var h := g.y / 3.0
	var tief := g.z - 0.06
	var halb := g.x / 2.0
	_holzkiste(k, Vector3(-halb / 2.0, 0, 0), Vector3(halb - 0.03, h - 0.006, tief))
	_holzkiste(k, Vector3(halb / 2.0, 0, 0), Vector3(halb - 0.05, h - 0.006, tief - 0.04), 2.0)
	_case(k, Vector3(0.03, h, 0), Vector3(g.x - 0.12, h - 0.006, tief - 0.06), false, [CASE, Color("#2f4448")][k.zufall.randi() % 2])
	var x := -halb + 0.05
	var i := 0
	while x < halb - 0.35:
		var b := minf(k.zufall.randf_range(0.42, 0.75), halb - x - 0.04)
		var o := Vector3(x + b / 2.0, h * 2.0, 0)
		match i % 3:
			0: _holzkiste(k, o, Vector3(b - 0.04, h, tief - 0.14), k.zufall.randf_range(-5, 5), HOLZ.lightened(0.08))
			1: _karton(k, o, Vector3(b - 0.05, h * 0.8, tief - 0.2), k.zufall.randf_range(-8, 8), true)
			2: k.box(o, Vector3(b - 0.05, h, tief - 0.2), Color("#2a2832"), Color("#8a6a2a"), 1)
		x += b
		i += 1


static func shirtstapel(k: Kulisse, g: Vector3) -> void:
	var h := g.y / 3.0
	for i in 3:
		for s: float in [-1.0, 1.0]:
			_karton(k, Vector3(s * g.x * 0.235 + (i % 2) * 0.04 - 0.02, h * i, 0.012), Vector3(g.x * 0.455, h - 0.008, g.z - 0.05), 0.0, i == 2)


# --- VIP-Raum --------------------------------------------------------------------

static func _polster(k: Kulisse, a: float, e: float, hoch: float, ton: Color) -> void:
	var b := 0.4
	var h := 0.42
	var x := a
	while x < e - 0.05:
		var y := 0.1
		var xe := minf(x + b, e)
		while y < hoch - 0.01:
			var ye := minf(y + h, hoch)
			var m := Vector3((x + xe) / 2.0, (y + ye) / 2.0, 0.07)
			var ecken := [Vector3(x, y, 0.012), Vector3(x, ye, 0.012), Vector3(xe, ye, 0.012), Vector3(xe, y, 0.012)]
			for i in 4:
				k.dreieck(ecken[i], ecken[(i + 1) % 4], m, ton.lightened([0.02, 0.1, -0.06, -0.16][i]) if i != 3 else ton.darkened(0.16))
			k.kugel(Vector3(x, y, 0.03), 0.022, GOLD, 6)
			y = ye
		x = xe
	k.quader(Vector3((a + e) / 2.0, hoch, 0.04), Vector3(e - a, 0.07, 0.08), GOLD, 0.015)
	k.quader(Vector3((a + e) / 2.0, 0.0, 0.035), Vector3(e - a, 0.1, 0.07), DUNKEL, 0.01)


static func _streifen(k: Kulisse, a: float, e: float, ab: float, ton: Color) -> void:
	var x := a + 0.06
	var i := 0
	while x < e - 0.1:
		k.feld(Vector2(x + 0.08, (ab + 3.5) / 2.0), Vector2(0.16, 3.5 - ab), 0.008, k.schwanke(ton.darkened(0.2), 0.04))
		k.feld(Vector2(x + 0.21, (ab + 3.5) / 2.0), Vector2(0.018, 3.5 - ab), 0.008, GOLD.darkened(0.2))
		x += 0.44
		i += 1
	k.quader(Vector3((a + e) / 2.0, 3.36, 0.03), Vector3(e - a, 0.09, 0.06), GOLD.darkened(0.15), 0.015)


static func _bild(k: Kulisse, ort: Vector2, g: Vector2, grund: Color, dreh := 0.0) -> void:
	k.rahmen(ort, g, GOLD, grund, dreh)
	var s := minf(g.x, g.y)
	var c := Vector2(ort.x, ort.y)
	# Kleines Brustbild: immer er
	k.vieleck(PackedVector2Array([c + Vector2(-s * 0.4, -g.y * 0.46), c + Vector2(-s * 0.25, -s * 0.2), c + Vector2(s * 0.25, -s * 0.2), c + Vector2(s * 0.4, -g.y * 0.46)]), 0.022, Color("#e8e2d4"))
	k.vieleck(PackedVector2Array([c + Vector2(-s * 0.36, -s * 0.12), c + Vector2(-s * 0.3, s * 0.26), c + Vector2(0, s * 0.38), c + Vector2(s * 0.3, s * 0.26), c + Vector2(s * 0.36, -s * 0.12)]), 0.029, Color("#e8c45a"))
	k.vieleck(PackedVector2Array([c + Vector2(-s * 0.17, -s * 0.06), c + Vector2(-s * 0.19, s * 0.2), c + Vector2(s * 0.19, s * 0.2), c + Vector2(s * 0.17, -s * 0.06), c + Vector2(0, -s * 0.22)]), 0.036, Color("#e0a882"))
	k.feld(c + Vector2(0, s * 0.08), Vector2(s * 0.36, s * 0.09), 0.043, DUNKEL)
	k.feld(c + Vector2(0, -s * 0.06), Vector2(s * 0.24, s * 0.05), 0.043, Color("#a87a30"))


static func _kissen(k: Kulisse, ort: Vector3, ton: Color, dreh := 0.0, gross := 0.4) -> void:
	var war := k.lage
	k.lage = war * Transform3D(Basis.from_euler(Vector3(0, deg_to_rad(dreh), 0)), ort)
	k.drehteil(Vector3.ZERO, [[0.0, gross * 0.42], [0.05, gross * 0.62], [0.11, gross * 0.5], [0.15, gross * 0.2]], ton, 4)
	k.kugel(Vector3(0, 0.15, 0), 0.02, GOLD, 5)
	k.lage = war


static func sofa(k: Kulisse) -> void:
	var w := Color("#d6cec4")
	var fleck := Color("#a58d62")
	k.stelle(Vector3(8, 0, -7.7))
	for x: float in [-1.0, 1.0]:
		for z: float in [-0.35, 0.35]:
			k.walze(Vector3(x * 0.98, 0, z), 0.035, 0.1, Color("#4a3020"), 7, 0.05)
	k.quader(Vector3(0, 0.1, 0), Vector3(2.2, 0.24, 0.88), w.darkened(0.14), 0.05)
	k.quader(Vector3(0, 0.34, -0.32), Vector3(2.2, 0.52, 0.24), w.darkened(0.06), 0.08)
	for x: float in [-1.0, 1.0]:
		k.quader(Vector3(x * 0.98, 0.34, 0.04), Vector3(0.25, 0.3, 0.84), w, 0.09)
		k.rohr(Vector3(x * 0.98, 0.62, -0.3), Vector3(x * 0.98, 0.62, 0.45), 0.09, w.lightened(0.04), 9)
	for i in 3:
		var x := -0.57 + i * 0.57
		k.quader(Vector3(x, 0.34, 0.08), Vector3(0.55, 0.14 - 0.02 * (i % 2), 0.66), k.schwanke(w, 0.05), 0.05)
		k.quader(Vector3(x, 0.46, -0.17), Vector3(0.53, 0.42, 0.13), k.schwanke(w, 0.05), 0.06, k.zufall.randf_range(-3, 3))
		k.kugel(Vector3(x, 0.68, -0.095), 0.022, w.darkened(0.35), 6)
	k.lache(Vector3(0.35, 0.484, 0.12), 0.15, fleck)
	k.lache(Vector3(-0.62, 0.484, 0.26), 0.09, fleck.darkened(0.15))
	k.stelle(Vector3(8, 0, -7.7 + 0.452))
	k.klecks(Vector2(-0.3, 0.22), Vector2(0.3, 0.14), 0.0, fleck)
	k.stelle(Vector3(8, 0, -7.7))
	_kissen(k, Vector3(-0.72, 0.47, 0.0), Color("#c0306a"), 25)
	_kissen(k, Vector3(0.74, 0.47, -0.02), Color("#d8a830"), -18)


static func vip_tisch(k: Kulisse) -> void:
	var holz := Color("#6a4630")
	k.quader(Vector3(0, 0.45, 0), Vector3(1.8, 0.05, 0.9), holz, 0.008)
	k.quader(Vector3(0, 0.41, 0), Vector3(1.68, 0.04, 0.78), holz.darkened(0.3))
	k.quader(Vector3(0, 0.14, 0), Vector3(1.6, 0.035, 0.68), holz.darkened(0.15))
	for x: float in [-0.82, 0.82]:
		for z: float in [-0.37, 0.37]:
			k.drehteil(Vector3(x, 0, z), [[0.0, 0.025], [0.08, 0.04], [0.3, 0.028], [0.45, 0.045]], GOLD.darkened(0.2), 8)
	for i in 5:
		k.quader(Vector3(-0.5 + i * 0.05, 0.175 + i * 0.018, 0.05 * (i % 2)), Vector3(0.34, 0.016, 0.25), [Color("#c4262c"), PAPIER, Color("#2f5a8a")][i % 3], 0.0, i * 11.0)
	k.flasche(Vector3(0.45, 0.175, 0.1), 0.24, 0.04, Color("#3f5a2a"))
	k.dose(Vector3(0.2, 0.19, 0.2), Color("#33507a"), true, 0.8)
	# Am Rand, zwischen den Sachen zum Nehmen ist kein Platz
	for p: Array in [[-0.84, -0.3], [-0.83, 0.1], [0.84, 0.32], [0.83, -0.12]]:
		k.becher(Vector3(p[0], 0.5, p[1]), Color("#c4262c"), k.zufall.randf() < 0.3, k.zufall.randf() * TAU)
	k.drehteil(Vector3(-0.8, 0.5, 0.33), [[0.0, 0.055], [0.03, 0.068]], DUNKEL, 9)
	for i in 8:
		var w := i * 0.9
		k.rohr(Vector3(-0.8 + cos(w) * 0.02, 0.535 + i * 0.002, 0.33 + sin(w) * 0.02), Vector3(-0.8 + cos(w) * 0.075, 0.55, 0.33 + sin(w) * 0.075), 0.006, PAPIER, 4)
	k.flasche(Vector3(0.82, 0.5, -0.36), 0.3, 0.04, Color("#2f4a2a"), GOLD)
	k.lache(Vector3(0.1, 0.502, 0.4), 0.09, Color("#d8b860"))


static func vip(k: Kulisse) -> void:
	var wand := Color("#5a2c46")
	# Nordwand mit Polstern, Neon und Bildern
	_nord(k, -8.35)
	_streifen(k, 4.15, 11.85, 1.72, wand)
	_polster(k, 4.15, 11.85, 1.65, Color("#7a2444"))
	var rosa := Color("#ff4fa8")
	var blau := Color("#4fe0ff")
	k.quader(Vector3(8.0, 1.9, 0.02), Vector3(1.9, 1.15, 0.015), Color("#22121e"), 0.005)
	_hell(k, func() -> void:
		# Schiefes Cocktailglas und Stern
		for p: Array in [[Vector2(7.35, 2.85), Vector2(8.25, 2.85)], [Vector2(7.35, 2.85), Vector2(7.8, 2.4)], [Vector2(8.25, 2.85), Vector2(7.8, 2.4)], [Vector2(7.8, 2.4), Vector2(7.8, 2.08)], [Vector2(7.55, 2.06), Vector2(8.05, 2.06)]]:
			k.rohr(Vector3(p[0].x, p[0].y, 0.07), Vector3(p[1].x, p[1].y, 0.07), 0.022, rosa, 6)
		k.rohr(Vector3(7.55, 2.66, 0.07), Vector3(8.05, 2.66, 0.07), 0.016, blau, 6)
		k.rohr(Vector3(7.95, 2.6, 0.08), Vector3(8.35, 3.0, 0.08), 0.012, blau, 6)
		var vorher := Vector2.ZERO
		for i in 11:
			var p := Vector2(8.6, 2.45) + Vector2.from_angle(TAU * i / 10.0 + PI / 2.0) * (0.24 if i % 2 == 0 else 0.1)
			if i > 0:
				k.rohr(Vector3(vorher.x, vorher.y, 0.07), Vector3(p.x, p.y, 0.07), 0.016, Color("#ffd24a"), 5)
			vorher = p)
	_bild(k, Vector2(5.1, 2.35), Vector2(0.6, 0.8), Color("#2a3a5a"), -3)
	_bild(k, Vector2(6.3, 2.5), Vector2(0.45, 0.55), Color("#5a2a30"), 4)
	_bild(k, Vector2(9.75, 2.45), Vector2(0.5, 0.65), Color("#2f5a4a"), -5)
	_bild(k, Vector2(10.9, 2.3), Vector2(0.65, 0.85), Color("#4a2a5a"), 2)
	# Ost- und Westwand
	for seite: Array in [[false, -8.35, -1.65], [true, 1.65, 8.35]]:
		if seite[0]: _west(k, 4.15)
		else: _ost(k, 11.85)
		_streifen(k, seite[1], seite[2], 1.12, wand)
		_polster(k, seite[1], seite[2], 1.05, Color("#6a2040"))
	_ost(k, 11.85)
	_bild(k, Vector2(-7.0, 1.9), Vector2(0.7, 0.9), Color("#5a2a30"), 3)
	k.plakat(Vector2(-5.7, 2.1), Vector2(0.8, 1.1), Color("#e8dcc0"), Color("#a8245a"), 4, -2)
	_bild(k, Vector2(-4.4, 1.85), Vector2(0.55, 0.45), Color("#2a3a5a"), -6)
	_bild(k, Vector2(-3.4, 2.2), Vector2(0.45, 0.6), Color("#4a2a5a"), 5)
	# Wandregal mit Flaschen über der Anrichte
	for y: float in [1.45, 1.95]:
		k.quader(Vector3(-2.55, y, 0.11), Vector3(1.3, 0.035, 0.22), Color("#3a2418"))
		for x: float in [-3.05, -2.05]:
			k.viereck(Vector3(x, y, 0.0), Vector3(x, y, 0.18), Vector3(x, y - 0.14, 0.005), Vector3(x, y - 0.14, 0.0), GOLD)
			k.viereck(Vector3(x, y - 0.14, 0.0), Vector3(x, y - 0.14, 0.005), Vector3(x, y, 0.18), Vector3(x, y, 0.0), GOLD)
		for i in 8:
			k.flasche(Vector3(-3.05 + i * 0.145, y + 0.035, 0.11), k.zufall.randf_range(0.2, 0.34), 0.042, [Color("#3f5a2a"), Color("#5a3018"), Color("#2a5a6a"), Color("#8a2a3a")][k.zufall.randi() % 4], PAPIER, 7)
	_west(k, 4.15)
	_bild(k, Vector2(2.6, 1.95), Vector2(0.75, 0.95), Color("#2a3a5a"), -4)
	_bild(k, Vector2(3.6, 2.45), Vector2(0.4, 0.5), Color("#5a2a30"), 6)
	_bild(k, Vector2(6.7, 2.0), Vector2(0.7, 0.9), Color("#4a2a5a"), 3)
	k.plakat(Vector2(7.7, 1.85), Vector2(0.6, 0.85), Color("#2a2036"), GELB, 2, -5)
	# Südwand beiderseits der Tür
	_sued(k, -1.65)
	for f: Array in [[4.15, 7.4, 0.0], [8.6, 11.85, 0.0], [7.4, 8.6, 2.2]]:
		k.feld(Vector2(-(f[0] + f[1]) / 2.0, (f[2] + 3.5) / 2.0), Vector2(f[1] - f[0], 3.5 - f[2]), 0.001, wand)
	_streifen(k, -11.85, -8.75, 1.12, wand)
	_streifen(k, -7.25, -4.15, 1.12, wand)
	for s: Vector2 in [Vector2(-11.85, -8.75), Vector2(-7.25, -4.15)]:
		_polster(k, s.x, s.y, 1.05, Color("#6a2040"))
	_zarge(k, -8.0, 1.2, 2.2, GOLD.darkened(0.3))
	_bild(k, Vector2(-10.3, 1.95), Vector2(0.8, 1.0), Color("#5a2a30"), 2)
	k.quader(Vector3(-5.6, 1.45, 0.02), Vector3(1.15, 1.1, 0.015), Color("#22121e"), 0.005)
	_hell(k, func() -> void:
		var herz := PackedVector2Array([Vector2(0, -0.34), Vector2(-0.3, -0.04), Vector2(-0.38, 0.14), Vector2(-0.3, 0.3), Vector2(-0.14, 0.32), Vector2(0, 0.18), Vector2(0.14, 0.32), Vector2(0.3, 0.3), Vector2(0.38, 0.14), Vector2(0.3, -0.04), Vector2(0, -0.34)])
		for i in herz.size() - 1:
			k.rohr(Vector3(-5.6 + herz[i].x, 2.0 + herz[i].y, 0.07), Vector3(-5.6 + herz[i + 1].x, 2.0 + herz[i + 1].y, 0.07), 0.024, Color("#ffb0dc"), 6)
		k.rohr(Vector3(-6.05, 1.66, 0.08), Vector3(-5.15, 2.36, 0.08), 0.014, Color("#8ff0ff"), 6))
	# Teppich mit Rand und Rauten
	k.stelle(Vector3.ZERO)
	var t := Color("#4a2844")
	k.matte(Vector3(8, 0.006, -5.4), Vector2(5.4, 4.8), GOLD.darkened(0.35))
	k.matte(Vector3(8, 0.011, -5.4), Vector2(5.2, 4.6), Color("#2a1428"))
	for i in 12:
		for j in 11:
			var m := Vector3(8 - 2.4 + i * 0.4 + 0.2, 0.016, -5.4 - 2.2 + j * 0.4 + 0.2)
			k.matte(m, Vector2(0.386, 0.386), k.schwanke(t.lightened(0.07) if (i + j) % 2 else t, 0.05))
			if (i + j) % 2 == 0:
				k.matte(m + Vector3(0, 0.005, 0), Vector2(0.13, 0.13), Color("#8a3a60"), 45)
	for i in 40:
		for s: float in [-1.0, 1.0]:
			k.matte(Vector3(8 - 2.6 + i * 0.133, 0.008, -5.4 + s * 2.5), Vector2(0.025, 0.2), PAPIER.darkened(0.25))
	k.muell(Rect2(4.4, -8.0, 7.2, 6.2), 34, 0.022, [Rect2(6.8, -8.4, 2.4, 3.2), Rect2(7.3, -3.2, 1.4, 1.6)])
	# Anrichte an der Ostwand
	_ost(k, 11.85)
	k.quader(Vector3(-3.1, 0.14, 0.22), Vector3(1.5, 0.66, 0.4), Color("#3a2418"), 0.02)
	k.quader(Vector3(-3.1, 0.8, 0.23), Vector3(1.6, 0.05, 0.45), Color("#5a3a24"), 0.012)
	for i in 3:
		k.quader(Vector3(-3.59 + i * 0.49, 0.2, 0.425), Vector3(0.44, 0.52, 0.015), Color("#4a3020"), 0.006)
		k.kugel(Vector3(-3.45 + i * 0.49, 0.48, 0.44), 0.02, GOLD, 6)
		k.walze(Vector3(-3.75 + i * 0.65, 0, 0.3), 0.025, 0.14, GOLD.darkened(0.3), 6)
	k.gelage(Vector3(-3.1, 0.85, 0.22), Vector2(1.4, 0.34), 14)
	# Champagnerkühler neben dem Sofa
	k.stelle(Vector3(9.55, 0, -8.02))
	k.drehteil(Vector3.ZERO, [[0.0, 0.14], [0.03, 0.03], [0.5, 0.025], [0.54, 0.09]], STAHL, 10)
	k.drehteil(Vector3(0, 0.54, 0), [[0.0, 0.1], [0.24, 0.16], [0.26, 0.175]], Color("#c8ced6"), 12)
	for i in 9:
		k.quader(Vector3(k.zufall.randf_range(-0.09, 0.09), 0.79, k.zufall.randf_range(-0.09, 0.09)), Vector3(0.05, 0.045, 0.05), Color("#d8eef8"), 0.01, i * 37.0)
	k.drehteil(Vector3(0.03, 0.62, 0), [[0.0, 0.045], [0.25, 0.045], [0.32, 0.018], [0.42, 0.018]], Color("#2f4a2a"), 8, Basis(Vector3.BACK, -0.25))
	# Stehlampe in der Ecke
	k.stelle(Vector3(11.4, 0, -7.9))
	k.drehteil(Vector3.ZERO, [[0.0, 0.2], [0.04, 0.18], [0.06, 0.03]], GOLD.darkened(0.2), 10)
	k.walze(Vector3.ZERO, 0.02, 1.55, GOLD.darkened(0.2), 7)
	_hell(k, func() -> void: k.drehteil(Vector3(0, 1.45, 0), [[0.0, 0.27], [0.32, 0.15]], Color("#d89050"), 12))
	for i in 12:
		var w := TAU * i / 12.0
		k.rohr(Vector3(cos(w) * 0.265, 1.45, sin(w) * 0.265), Vector3(cos(w) * 0.265, 1.36, sin(w) * 0.265), 0.008, GOLD, 3)
	# Pflanzen in den Ecken
	k.stelle(Vector3.ZERO)
	k.pflanze(Vector3(4.6, 0, -7.9), 1.3, GOLD.darkened(0.3))
	k.pflanze(Vector3(11.45, 0, -1.95), 0.9)
	k.pflanze(Vector3(4.55, 0, -2.1), 0.9)
	# Kissen am Boden
	for p: Array in [[Vector3(4.75, 0.02, -7.0), "#8a2a5a", 20], [Vector3(4.7, 0.02, -6.35), "#d8a830", -30], [Vector3(10.75, 0.02, -8.0), "#2f6a7a", 40], [Vector3(6.3, 0.02, -8.05), "#c0306a", -10]]:
		_kissen(k, p[0], Color(p[1]), p[2], 0.55)
	# Kronleuchter
	k.stelle(Vector3(8, 0, -5.2))
	k.rohr(Vector3(0, 3.5, 0), Vector3(0, 2.85, 0), 0.012, GOLD, 5)
	k.drehteil(Vector3(0, 2.78, 0), [[0.0, 0.02], [0.05, 0.09], [0.12, 0.04], [0.2, 0.07], [0.24, 0.02]], GOLD, 10)
	for etage: Array in [[0.52, 2.82, 10], [0.3, 3.08, 7]]:
		var r: float = etage[0]
		var y: float = etage[1]
		_ring(k, Vector3(0, y, 0), r, 0.014, GOLD, Vector3.RIGHT, Vector3.BACK, 20)
		for i in etage[2]:
			var w: float = TAU * i / etage[2]
			var p := Vector3(cos(w) * r, y, sin(w) * r)
			k.kabel(Vector3(0, y + 0.02, 0), p, 0.1, GOLD, 0.01)
			k.walze(p, 0.018, 0.08, PAPIER, 6)
			_hell(k, func() -> void:
				k.kugel(p + Vector3(0, 0.11, 0), 0.028, Color("#ffd8a0"), 6)
				k.drehteil(p + Vector3(0, -0.14, 0), [[0.0, 0.004], [0.05, 0.022], [0.1, 0.004]], Color("#ffc0e0"), 5))
	# Flipchart auf dünnen Beinen, die Aufschrift liegt auf x = 4,68
	k.stelle(Vector3(4.6, 0, -5), 90)
	k.quader(Vector3(0, 0.8, 0), Vector3(1.62, 1.22, 0.05), STAHL.darkened(0.2), 0.008)
	k.feld(Vector2(0, 1.41), Vector2(1.52, 1.12), 0.05, Color("#f0f0ea"))
	k.quader(Vector3(0, 2.0, 0.02), Vector3(1.0, 0.08, 0.09), DUNKEL, 0.01)
	k.quader(Vector3(0, 0.79, 0.06), Vector3(1.4, 0.03, 0.09), STAHL)
	for i in 3:
		k.rohr(Vector3(-0.3 + i * 0.12, 0.835, 0.07), Vector3(-0.22 + i * 0.12, 0.835, 0.08), 0.012, [Color("#c4262c"), Color("#2f5a8a"), Color("#2f8a4a")][i], 5)
	for x: float in [-0.7, 0.7]:
		k.rohr(Vector3(x, 0.82, 0), Vector3(x * 1.08, 0, 0.0), 0.022, STAHL, 6)
	var vorher := Vector2(-0.55, 0.98)
	for p: Vector2 in [Vector2(-0.32, 1.1), Vector2(-0.15, 1.04), Vector2(0.1, 1.2), Vector2(0.28, 1.14), Vector2(0.55, 1.9)]:
		k.rohr(Vector3(vorher.x, vorher.y, 0.058), Vector3(p.x, p.y, 0.058), 0.009, Color("#c4262c"), 4)
		vorher = p
	k.vieleck(PackedVector2Array([Vector2(0.46, 1.86), Vector2(0.58, 1.97), Vector2(0.6, 1.82)]), 0.062, Color("#c4262c"))
	k.rohr(Vector3(-0.6, 0.93, 0.056), Vector3(0.65, 0.93, 0.056), 0.006, DUNKEL, 4)
	k.rohr(Vector3(-0.6, 0.93, 0.056), Vector3(-0.6, 1.88, 0.056), 0.006, DUNKEL, 4)
	# Socke
	k.vieleck(PackedVector2Array([Vector2(-0.45, 1.85), Vector2(-0.3, 1.85), Vector2(-0.3, 1.62), Vector2(-0.18, 1.56), Vector2(-0.22, 1.48), Vector2(-0.45, 1.58)]), 0.055, Color("#4a6ab0"))
	# Decke: Balken und Stoffbahnen
	k.stelle(Vector3.ZERO)
	for x: float in [5.6, 8.0, 10.4]:
		k.kasten(Vector3(x, 3.45, -5), Vector3(0.14, 0.1, 6.7), Color("#321a28"))
	for z: float in [-7.9, -2.1]:
		var x := 4.2
		while x < 11.7:
			k.lichterkette(Vector3(x, 3.38, z), Vector3(x + 1.25, 3.38, z), 0.2, [Color("#ff5fb0"), Color("#ffd24a"), Color("#ff8a5a")], 0.21)
			x += 1.25


# --- Garderobe -------------------------------------------------------------------

## Das Riesenporträt, 2 x 3 m, Mitte unten bei (0, 0.4). Wandlage, eigenes Netz.
static func portraet(k: Kulisse) -> void:
	k.stelle(Vector3(14, 0, 7.35), 180)
	var v := func(punkte: Array, z: float, ton: Color) -> void:
		k.vieleck(PackedVector2Array(punkte.map(func(p: Array) -> Vector2: return Vector2(p[0], p[1]))), z, ton)
	k.feld(Vector2(0, 1.9), Vector2(1.9, 2.9), 0.02, Color("#e83a9a"))
	# Strahlenkranz
	for i in 12:
		var a := TAU * i / 12.0
		var p := Vector2(0, 2.1) + Vector2.from_angle(a - 0.12) * 1.4
		var q := Vector2(0, 2.1) + Vector2.from_angle(a + 0.12) * 1.4
		p = p.clamp(Vector2(-0.95, 0.45), Vector2(0.95, 3.35))
		q = q.clamp(Vector2(-0.95, 0.45), Vector2(0.95, 3.35))
		k.dreieck(Vector3(0, 2.1, 0.026), Vector3(p.x, p.y, 0.026), Vector3(q.x, q.y, 0.026), Color("#ff6fbe"))
	var blond := Color("#e8c45a")
	var haut := Color("#e0a882")
	# Mähne hinten
	v.call([[-0.68, 1.15], [-0.86, 1.6], [-0.72, 1.8], [-0.88, 2.25], [-0.68, 2.35], [-0.72, 2.75], [-0.4, 2.85], [-0.25, 3.15], [0.1, 3.0], [0.4, 3.12], [0.5, 2.78], [0.78, 2.6], [0.66, 2.3], [0.86, 2.0], [0.7, 1.75], [0.84, 1.3], [0.45, 1.2], [0.0, 1.4], [-0.4, 1.2]], 0.033, blond.darkened(0.14))
	# Hemd mit Kragen und Kette
	v.call([[-0.85, 0.45], [-0.72, 1.05], [-0.25, 1.35], [0.25, 1.35], [0.72, 1.05], [0.85, 0.45]], 0.04, Color("#e8e2d4"))
	v.call([[-0.22, 1.36], [0.0, 0.65], [0.22, 1.36]], 0.047, haut.darkened(0.08))
	v.call([[-0.34, 1.32], [-0.1, 0.92], [-0.08, 1.38]], 0.054, Color("#f6f0e4"))
	v.call([[0.34, 1.32], [0.08, 1.38], [0.1, 0.92]], 0.054, Color("#f6f0e4"))
	for i in 9:
		var t := i / 8.0
		k.kugel(Vector3(lerpf(-0.13, 0.13, t), 1.22 - sin(t * PI) * 0.22, 0.066), 0.022, Color("#ffd24a"), 6)
	for i in 14:
		k.kugel(Vector3(k.zufall.randf_range(-0.7, 0.7), k.zufall.randf_range(0.55, 0.98), 0.05), 0.014, Color("#ffffff"), 4)
	# Gesicht aus Facetten
	var rand := [[-0.2, 1.32], [-0.4, 1.55], [-0.45, 1.95], [-0.44, 2.4], [-0.2, 2.62], [0.2, 2.62], [0.44, 2.4], [0.45, 1.95], [0.4, 1.55], [0.2, 1.32]]
	for i in rand.size():
		var a: Array = rand[i]
		var b: Array = rand[(i + 1) % rand.size()]
		var ton := haut.lightened(0.1) if i < 5 else haut.darkened(0.12)
		k.dreieck(Vector3(0.02, 2.02, 0.068), Vector3(a[0], a[1], 0.061), Vector3(b[0], b[1], 0.061), k.schwanke(ton, 0.07))
	v.call([[-0.06, 2.22], [-0.11, 1.78], [0.0, 1.7], [0.11, 1.78], [0.06, 2.22]], 0.076, haut.darkened(0.06))
	v.call([[0.0, 2.22], [0.11, 1.78], [0.06, 2.22]], 0.082, haut.darkened(0.2))
	# Sonnenbrille
	for s: float in [-1.0, 1.0]:
		v.call([[s * 0.06, 2.3], [s * 0.42, 2.33], [s * 0.4, 2.08], [s * 0.26, 1.99], [s * 0.1, 2.08]], 0.09, Color("#c9a040"))
		v.call([[s * 0.09, 2.27], [s * 0.39, 2.3], [s * 0.37, 2.1], [s * 0.26, 2.03], [s * 0.12, 2.1]], 0.096, Color("#1c1430"))
		v.call([[s * 0.14, 2.25], [s * 0.22, 2.26], [s * 0.16, 2.12]], 0.102, Color("#8ab0ff"))
		v.call([[s * 0.1, 2.38], [s * 0.4, 2.42], [s * 0.38, 2.48], [s * 0.12, 2.45]], 0.076, blond.darkened(0.35))
	k.rohr(Vector3(-0.07, 2.26, 0.096), Vector3(0.07, 2.26, 0.096), 0.01, Color("#c9a040"), 5)
	# Mund mit Zähnen und Schnauzer
	v.call([[-0.22, 1.6], [0.22, 1.6], [0.13, 1.47], [-0.13, 1.47]], 0.076, Color("#4a141c"))
	v.call([[-0.17, 1.59], [0.17, 1.59], [0.14, 1.54], [-0.14, 1.54]], 0.083, Color("#f6f4ea"))
	v.call([[0.0, 1.73], [-0.2, 1.7], [-0.34, 1.55], [-0.37, 1.42], [-0.26, 1.5], [-0.16, 1.6], [0.0, 1.6], [0.16, 1.6], [0.26, 1.5], [0.37, 1.42], [0.34, 1.55], [0.2, 1.7]], 0.092, Color("#b08030"))
	# Strähnen vorn
	v.call([[-0.46, 2.3], [-0.6, 1.6], [-0.66, 2.35], [-0.52, 2.75], [-0.2, 2.9], [0.15, 2.78], [-0.1, 2.6], [-0.36, 2.52]], 0.098, blond)
	v.call([[0.46, 2.3], [0.62, 1.65], [0.66, 2.4], [0.48, 2.75], [0.2, 2.86], [-0.05, 2.72], [0.2, 2.62], [0.38, 2.5]], 0.104, blond.lightened(0.14))
	v.call([[-0.3, 2.62], [0.05, 2.98], [0.42, 2.82], [0.12, 2.8], [-0.05, 2.66]], 0.11, blond.lightened(0.26))
	# Glanzsterne und Goldrahmen
	for p: Vector2 in [Vector2(0.72, 3.05), Vector2(-0.75, 2.85), Vector2(0.13, 1.56)]:
		for w: float in [0.0, 90.0]:
			k.feld(p, Vector2(0.18, 0.016), 0.116 + w * 0.00007, Color("#ffffff"), w)
	for s: float in [-1.0, 1.0]:
		k.quader(Vector3(s * 0.99, 0.4, 0.05), Vector3(0.11, 3.0, 0.1), GOLD, 0.025)
		k.quader(Vector3(s * 0.93, 0.45, 0.04), Vector3(0.035, 2.9, 0.08), GOLD.darkened(0.3))
		k.quader(Vector3(0, 1.9 + s * 1.47 - 0.055, 0.052), Vector3(2.09, 0.11, 0.104), GOLD.lightened(0.05), 0.025)
		for t: float in [-1.0, 1.0]:
			k.kugel(Vector3(s * 0.99, 1.9 + t * 1.47, 0.1), 0.09, GOLD.lightened(0.15), 8)


static func _bluse(k: Kulisse, ort: Vector3, ton: Color) -> void:
	var war := k.lage
	k.lage = war * Transform3D(Basis(Vector3.UP, k.zufall.randf_range(-0.12, 0.12)), ort)
	var t := k.schwanke(ton, 0.12)
	var v := PackedVector2Array([Vector2(-0.19, -0.62), Vector2(-0.17, -0.2), Vector2(-0.24, -0.34), Vector2(-0.21, -0.06), Vector2(-0.06, 0.0), Vector2(0.0, -0.09), Vector2(0.06, 0.0), Vector2(0.21, -0.06), Vector2(0.24, -0.34), Vector2(0.17, -0.2), Vector2(0.19, -0.62)])
	# Seitlich auf dem Bügel: die Fläche zeigt an der Stange entlang
	var seite := Transform3D(Basis(Vector3.UP, PI / 2.0), Vector3.ZERO)
	var war2 := k.lage
	for i in 2:
		k.lage = war2 * seite * Transform3D(Basis(Vector3.UP, PI * i), Vector3.ZERO)
		k.vieleck(v, 0.016, t)
		for j in 26:
			var p := Vector2(k.zufall.randf_range(-0.15, 0.15), k.zufall.randf_range(-0.55, -0.12))
			k.feld(p, Vector2(0.022, 0.022), 0.022, t.lightened(0.55), 45)
	k.lage = war2
	_ring(k, Vector3(0, 0.07, 0), 0.035, 0.006, STAHL, Vector3.RIGHT, Vector3.UP, 8)
	k.rohr(Vector3(-0.0, 0.035, 0), Vector3(0, -0.02, 0.2), 0.008, HOLZ, 4)
	k.rohr(Vector3(-0.0, 0.035, 0), Vector3(0, -0.02, -0.2), 0.008, HOLZ, 4)
	k.lage = war


## Federboa: viele kleine Flusen an einer durchhängenden Schnur
static func _boa(k: Kulisse, a: Vector3, b: Vector3, haengt: float, ton: Color) -> void:
	for i in 46:
		var t := i / 45.0
		var p := a.lerp(b, t) + Vector3.DOWN * haengt * 4.0 * t * (1.0 - t)
		for j in 4:
			k.kugel(p + Vector3(k.zufall.randf_range(-0.025, 0.025), k.zufall.randf_range(-0.03, 0.02), k.zufall.randf_range(-0.01, 0.025)), k.zufall.randf_range(0.022, 0.038), k.schwanke(ton, 0.2), 5)


## Goldene Schallplatte im Rahmen, Wandlage
static func _goldplatte(k: Kulisse, ort: Vector2) -> void:
	k.rahmen(ort, Vector2(0.42, 0.5), Color("#2a2430"), Color("#4a1830"))
	k.drehteil(Vector3(ort.x, ort.y + 0.05, 0.018), [[0.0, 0.15], [0.008, 0.15]], Color("#e0b440"), 20, Basis(Vector3.RIGHT, PI / 2.0))
	for p: Array in [[0.11, 0.028], [0.075, 0.033]]:
		_ring(k, Vector3(ort.x, ort.y + 0.05, p[1]), p[0], 0.003, Color("#a87a20"), Vector3.RIGHT, Vector3.UP, 20)
	k.drehteil(Vector3(ort.x, ort.y + 0.05, 0.03), [[0.0, 0.045], [0.008, 0.045]], Color("#c4262c"), 14, Basis(Vector3.RIGHT, PI / 2.0))
	k.feld(Vector2(ort.x, ort.y - 0.16), Vector2(0.22, 0.05), 0.02, PAPIER)


static func garderobe(k: Kulisse) -> void:
	var wand := Color("#6e4650")
	# Vertäfelung rundum, darüber Tapete mit Streifen
	for seite: Array in [["n", 11.15, 13.3], ["n", 14.7, 16.85], ["s", -16.85, -15.12], ["s", -12.88, -11.15], ["w", -7.35, -1.65], ["o", 1.65, 7.35]]:
		match seite[0]:
			"n": _nord(k, 1.65)
			"s": _sued(k, 7.35)
			"w": _west(k, 11.15)
			"o": _ost(k, 16.85)
		var a: float = seite[1]
		var e: float = seite[2]
		k.taefelung(a, e, 0.9, Color("#5a3a2c"), 0.26)
		var x := a + 0.1
		while x < e - 0.12:
			k.feld(Vector2(x + 0.05, 2.22), Vector2(0.1, 2.56), 0.007, wand.darkened(0.18))
			x += 0.34
		k.quader(Vector3((a + e) / 2.0, 3.36, 0.03), Vector3(e - a, 0.09, 0.06), Color("#3a2420"), 0.015)
	# Tür
	k.stelle(Vector3(0, 0, 1.65))
	for f: Array in [[11.15, 13.4, 0.0], [14.6, 16.85, 0.0], [13.4, 14.6, 2.2]]:
		k.feld(Vector2((f[0] + f[1]) / 2.0, (f[2] + 3.5) / 2.0), Vector2(f[1] - f[0], 3.5 - f[2]), 0.001, wand)
	_zarge(k, 14.0, 1.2, 2.2)
	# Bilder in Goldrahmen
	_bild(k, Vector2(12.0, 2.45), Vector2(0.5, 0.65), Color("#2a3a5a"), -4)
	_bild(k, Vector2(12.75, 2.2), Vector2(0.4, 0.5), Color("#5a2a30"), 5)
	_bild(k, Vector2(15.5, 1.9), Vector2(0.6, 0.8), Color("#2f5a4a"), 3)
	_bild(k, Vector2(16.3, 2.4), Vector2(0.45, 0.55), Color("#4a2a5a"), -6)
	_west(k, 11.15)
	for p: Array in [[-6.8, 2.5, 0.55, 0.7, "#2a3a5a", 3], [-6.0, 2.25, 0.4, 0.5, "#5a2a30", -5], [-5.2, 2.55, 0.5, 0.62, "#2f5a4a", 2], [-4.35, 2.3, 0.42, 0.52, "#4a2a5a", -3], [-3.3, 1.9, 0.8, 1.05, "#2a3a5a", 2], [-2.2, 2.25, 0.45, 0.55, "#5a2a30", -6]]:
		_bild(k, Vector2(p[0], p[1]), Vector2(p[2], p[3]), Color(p[4]), p[5])
	k.plakat(Vector2(-2.2, 1.45), Vector2(0.45, 0.6), Color("#c8b48a"), Color("#8a2430"), 4, 4)
	_ost(k, 16.85)
	_bild(k, Vector2(2.4, 2.0), Vector2(0.65, 0.85), Color("#2a3a5a"), 4)
	_bild(k, Vector2(3.05, 2.75), Vector2(0.35, 0.45), Color("#5a2a30"), -5)
	_bild(k, Vector2(6.3, 2.1), Vector2(0.7, 0.9), Color("#4a2a5a"), -3)
	k.plakat(Vector2(7.0, 1.4), Vector2(0.4, 0.55), Color("#a8324a"), PAPIER, 0, 5)
	_bild(k, Vector2(4.5, 2.65), Vector2(0.8, 0.5), Color("#2f5a4a"), 1)
	# Nordwand (bei z = 7,35) neben dem Porträt
	_sued(k, 7.35)
	_bild(k, Vector2(-15.6, 2.3), Vector2(0.55, 0.7), Color("#2f5a4a"), -4)
	_bild(k, Vector2(-16.35, 1.75), Vector2(0.45, 0.55), Color("#2a3a5a"), 5)
	_bild(k, Vector2(-16.2, 2.75), Vector2(0.4, 0.4), Color("#5a2a30"), 3)
	_bild(k, Vector2(-12.35, 2.35), Vector2(0.55, 0.7), Color("#4a2a5a"), 3)
	_bild(k, Vector2(-11.6, 1.8), Vector2(0.45, 0.55), Color("#5a2a30"), -5)
	# Boden: Dielen und Teppich
	k.stelle(Vector3.ZERO)
	k.dielen(Rect2(11.15, 1.65, 5.7, 5.7), 0.014, Color("#5a4032"), 0.24, 1.8)
	k.matte(Vector3(14.0, 0.022, 4.8), Vector2(3.0, 2.6), GOLD.darkened(0.3))
	k.matte(Vector3(14.0, 0.028, 4.8), Vector2(2.82, 2.42), Color("#7a2438"))
	k.matte(Vector3(14.0, 0.034, 4.8), Vector2(2.2, 1.8), Color("#3a2450"))
	for i in 5:
		for j in 4:
			k.matte(Vector3(13.2 + i * 0.4, 0.04, 4.2 + j * 0.4), Vector2(0.17, 0.17), Color("#c87a50") if (i + j) % 2 else Color("#8a2a50"), 45)
	for i in 24:
		for s: float in [-1.0, 1.0]:
			k.matte(Vector3(14.0 + s * 1.58, 0.02, 3.57 + i * 0.106), Vector2(0.16, 0.025), PAPIER.darkened(0.2))
	k.muell(Rect2(11.5, 1.9, 5.2, 5.2), 16, 0.03, [Rect2(13.3, 1.6, 1.4, 1.6)])
	# Schminktisch (Sperre x 16,35 bis 16,85, z 3,4 bis 5,6, Platte bei 0,8)
	var holz := Color("#8a6038")
	k.stelle(Vector3(16.6, 0, 4.5), -90)
	k.quader(Vector3(0, 0.755, 0), Vector3(2.2, 0.045, 0.52), holz.lightened(0.08), 0.01)
	for s: float in [-1.0, 1.0]:
		k.quader(Vector3(s * 0.76, 0.08, -0.01), Vector3(0.62, 0.675, 0.46), holz, 0.015)
		for i in 3:
			k.quader(Vector3(s * 0.76, 0.13 + i * 0.21, 0.225), Vector3(0.54, 0.18, 0.015), holz.darkened(0.12), 0.006)
			k.kugel(Vector3(s * 0.76, 0.22 + i * 0.21, 0.243), 0.022, GOLD, 6)
		for x: float in [-0.27, 0.27]:
			k.walze(Vector3(s * 0.76 + x, 0, 0.16), 0.022, 0.09, DUNKEL, 6)
	k.quader(Vector3(0, 0.68, 0.19), Vector3(0.88, 0.075, 0.08), holz.darkened(0.2))
	# Einzelteile: Perücke, Bürsten, Dosen, Flakons, Lippenstifte, Puder
	var o := 0.8
	k.walze(Vector3(-0.88, o, -0.04), 0.09, 0.03, DUNKEL, 10)
	k.walze(Vector3(-0.88, o, -0.04), 0.022, 0.17, HOLZ, 7)
	k.kugel(Vector3(-0.88, o + 0.26, -0.04), 0.1, Color("#d8c0a8"), 9)
	for i in 34:
		var w := k.zufall.randf() * TAU
		var p := Vector3(-0.88 + cos(w) * 0.1, o + 0.34 + k.zufall.randf_range(-0.04, 0.02), -0.04 + sin(w) * 0.1)
		if sin(w) > 0.5: p.y += 0.02
		k.rohr(Vector3(-0.88, o + 0.37, -0.05), p, 0.022, k.schwanke(Color("#e8c45a"), 0.16), 4)
		if sin(w) <= 0.5:
			k.rohr(p, p + Vector3(cos(w) * 0.04, -k.zufall.randf_range(0.1, 0.22), sin(w) * 0.02), 0.02, k.schwanke(Color("#d8b04a"), 0.16), 4)
	for i in 3:
		var x := -0.2 + i * 0.09
		k.rohr(Vector3(x, o + 0.015, 0.08), Vector3(x + 0.05, o + 0.015, 0.22), 0.012, [Color("#2f5a8a"), DUNKEL, Color("#c0306a")][i], 6)
		k.quader(Vector3(x - 0.015, o, 0.03), Vector3(0.055, 0.03, 0.1), HOLZ.darkened(0.2), 0.008, -20)
		for j in 5:
			k.kasten(Vector3(x - 0.012 + j * 0.003, o + 0.045, -0.005 + j * 0.017), Vector3(0.045, 0.03, 0.006), PAPIER.darkened(0.3))
	for i in 16:
		var p := Vector3([-0.62, -0.55, -0.42, -0.3, 0.14, 0.34, 0.4, 0.62, 0.7, 0.82, 0.93, 1.0, -0.66, 0.2, 0.74, 0.9][i], o, -0.14 + (i % 3) * 0.05)
		match i % 4:
			0: k.flasche(p, k.zufall.randf_range(0.13, 0.22), 0.028, [Color("#e85aa0"), Color("#4fc8d8"), Color("#d8a830")][i % 3], PAPIER, 8)
			1:
				k.walze(p, 0.042, 0.07, [PAPIER, Color("#c0306a"), Color("#8a8f98")][i % 3], 10)
				k.walze(p + Vector3.UP * 0.07, 0.045, 0.018, GOLD, 10)
			2:
				k.walze(p, 0.016, 0.06, GOLD, 7)
				k.walze(p + Vector3.UP * 0.06, 0.012, 0.035, Color("#c4262c"), 7, 0.005)
			3: k.walze(p, 0.05, 0.13, Color("#6a8ac0"), 8)
	for x: float in [-0.45, 0.74]:
		k.walze(Vector3(x, o, 0.13), 0.075, 0.018, GOLD, 12)
		k.walze(Vector3(x, o + 0.018, 0.13), 0.06, 0.004, Color("#e8c0a8"), 12)
	for i in 12:
		k.matte(Vector3(k.zufall.randf_range(-1.0, 1.0), o + 0.004 + i * 0.0003, k.zufall.randf_range(0.14, 0.23)), Vector2(0.05, 0.035), PAPIER, i * 47.0)
	# Spiegel mit Birnen ringsum, Schrift liegt auf x = 16,75
	k.stelle(Vector3(16.85, 0, 4.5), -90)
	k.quader(Vector3(0, 0.9, 0.012), Vector3(2.16, 1.36, 0.024), holz.darkened(0.25), 0.008)
	k.feld(Vector2(0, 1.58), Vector2(1.9, 1.12), 0.042, Color("#9ab4c4"))
	for p: Array in [[-0.62, 0.14], [-0.44, 0.04], [0.7, 0.09]]:
		k.vieleck(PackedVector2Array([Vector2(p[0], 1.05), Vector2(p[0] + p[1], 1.05), Vector2(p[0] + p[1] + 0.34, 2.12), Vector2(p[0] + 0.34, 2.12)]), 0.048, Color("#b8d0dc"))
	_zettel(k, Vector2(-0.82, 1.9), Vector2(0.14, 0.2), 8)
	_zettel(k, Vector2(0.83, 1.3), Vector2(0.16, 0.22), -10, Color("#f0c8d8"))
	var birnen: Array[Vector2] = []
	for i in 9:
		birnen.append(Vector2(-1.0 + i * 0.25, 2.2))
	for i in 5:
		for s: float in [-1.0, 1.0]:
			birnen.append(Vector2(s * 1.0, 1.04 + i * 0.23))
	for p in birnen:
		k.drehteil(Vector3(p.x, p.y, 0.024), [[0.0, 0.052], [0.03, 0.036]], GOLD, 9, Basis(Vector3.RIGHT, PI / 2.0))
		_hell(k, func() -> void: k.kugel(Vector3(p.x, p.y, 0.085), 0.038, Color("#ffeab0"), 8))
	# Kleiderstange an der Westwand, z 4,4 bis 6,0
	k.stelle(Vector3.ZERO)
	for z: float in [4.35, 5.95]:
		k.rohr(Vector3(11.4, 0.06, z), Vector3(11.4, 1.72, z), 0.022, STAHL, 7)
		k.rohr(Vector3(11.18, 0.06, z), Vector3(11.62, 0.06, z), 0.02, STAHL, 6)
		for x: float in [11.2, 11.6]:
			k.kugel(Vector3(x, 0.04, z), 0.035, DUNKEL, 6)
	k.rohr(Vector3(11.4, 1.72, 4.3), Vector3(11.4, 1.72, 6.0), 0.022, STAHL, 8)
	var glitzer := [Color("#c0306a"), Color("#2f8ab0"), Color("#c9a040"), Color("#7a3ab0"), Color("#b8bcc8"), Color("#c4262c")]
	for i in 12:
		_bluse(k, Vector3(11.4, 1.63, 4.45 + i * 0.128), glitzer[i % 6])
	# Schuhe darunter
	for i in 6:
		k.quader(Vector3(11.35, 0.02, 4.55 + i * 0.24), Vector3(0.26, 0.09, 0.11), [Color("#e8e2d4"), DUNKEL, Color("#c9a040")][i % 3], 0.035)
	# Plattenkoffer und Platten an der Südwand links der Tür
	k.stelle(Vector3.ZERO)
	for p: Array in [[Vector3(11.75, 0.0, 1.9), Vector3(0.9, 0.34, 0.46), 0], [Vector3(11.73, 0.34, 1.9), Vector3(0.82, 0.3, 0.44), -4], [Vector3(11.8, 0.64, 1.9), Vector3(0.6, 0.26, 0.4), 6]]:
		_case(k, p[0], p[1], false, Color("#39485c"), p[2])
	for i in 9:
		var x := 12.35 + i * 0.045
		k.kasten(Vector3(x, 0.17, 1.86), Vector3(0.014, 0.32, 0.32), [Color("#c4262c"), PAPIER, DUNKEL, Color("#2f8ab0"), Color("#d8a830")][i % 5], Basis(Vector3.BACK, -0.16 - i * 0.006))
	k.stelle(Vector3(0, 0, 1.65))
	for i in 4:
		var m := Vector2(11.5 + i * 0.45, 1.35 + 0.16 * (i % 2))
		var rund := PackedVector2Array()
		for j in 14:
			rund.append(m + Vector2.from_angle(TAU * j / 14.0) * 0.17)
		k.vieleck(rund, 0.02, Color("#d8a830") if i % 2 else STAHL.lightened(0.2))
		k.klecks(m, Vector2(0.11, 0.11), 0.027, Color("#c4262c"), 12)
	# Goldene Platten, Boas, Hüte und eine Spiegelkugel
	_sued(k, 7.35)
	for i in 2:
		_goldplatte(k, Vector2(-15.55 - i * 0.52, 1.18))
		_goldplatte(k, Vector2(-12.4 + i * 0.52, 1.35))
	_boa(k, Vector3(-16.6, 2.3, 0.07), Vector3(-15.2, 3.05, 0.07), 0.35, Color("#ff4fa8"))
	_boa(k, Vector3(-12.8, 3.1, 0.07), Vector3(-11.3, 2.55, 0.07), 0.3, Color("#8a5ae0"))
	k.stelle(Vector3(16.85, 0, 4.5), -90)
	_boa(k, Vector3(-1.12, 2.3, 0.06), Vector3(-0.3, 2.32, 0.11), 0.55, Color("#4fd0e0"))
	k.stelle(Vector3.ZERO)
	k.rohr(Vector3(14.9, 3.5, 5.6), Vector3(14.9, 3.05, 5.6), 0.008, STAHL, 4)
	k.kugel(Vector3(14.9, 2.89, 5.6), 0.16, Color("#c8d4e0"), 14)
	_hell(k, func() -> void:
		for i in 22:
			var w := i * 2.4
			var h := -0.11 + i * 0.01
			var rand := sqrt(0.0256 - h * h) + 0.004
			k.kasten(Vector3(14.9 + cos(w) * rand, 2.89 + h, 5.6 + sin(w) * rand), Vector3(0.022, 0.022, 0.022), Color("#f2f4ff")))
	for p: Array in [[11.35, 4.55, "#2a2430"], [11.38, 5.05, "#c4262c"], [11.36, 5.6, "#c9a040"]]:
		var hut := Vector3(p[0], 1.86, p[1])
		k.quader(hut + Vector3(0, -0.04, 0), Vector3(0.36, 0.025, 0.36), STAHL.darkened(0.2))
		k.drehteil(hut + Vector3(0, -0.015, 0), [[0.0, 0.17], [0.02, 0.17], [0.025, 0.1], [0.16, 0.09], [0.18, 0.05]], Color(p[2]), 14)
		k.drehteil(hut + Vector3(0, 0.02, 0), [[0.0, 0.104], [0.035, 0.101]], GOLD, 14)
	# Kartons an der Ostwand und in der Ecke
	k.stelle(Vector3.ZERO)
	for p: Array in [[16.5, 0.0, 6.85, 0.6, 0.42, 0.4, 8], [16.52, 0.42, 6.87, 0.55, 0.36, 0.38, -6], [15.82, 0.0, 7.05, 0.55, 0.36, 0.4, -4], [16.55, 0.0, 2.1, 0.55, 0.4, 0.5, 3], [16.55, 0.4, 2.1, 0.5, 0.34, 0.45, -7], [16.55, 0.0, 2.7, 0.5, 0.3, 0.42, 12]]:
		_karton(k, Vector3(p[0], p[1], p[2]), Vector3(p[3], p[4], p[5]), p[6], p[1] > 0.0 or p[4] < 0.35)
	k.pflanze(Vector3(12.75, 0, 6.95), 0.6, GOLD.darkened(0.3), Color("#3a6a44"))
	# Decke
	for z: float in [3.0, 6.0]:
		k.kasten(Vector3(14, 3.45, z), Vector3(5.7, 0.1, 0.14), Color("#3a2420"))
	_rohrzug(k, Vector3(11.3, 3.32, 1.9), Vector3(11.3, 3.32, 7.3), 0.07, ROHR)
	k.lichterkette(Vector3(11.3, 3.4, 7.2), Vector3(14, 3.45, 7.2), 0.14, [Color("#ffd24a"), Color("#ff8fd0")], 0.24)
	k.lichterkette(Vector3(14, 3.45, 7.2), Vector3(16.7, 3.4, 7.2), 0.14, [Color("#ffd24a"), Color("#ff8fd0")], 0.24)


# --- Lager ---------------------------------------------------------------------

static func lager(k: Kulisse) -> void:
	var wand := Color("#5e5848")
	# Regale an den Wänden
	_nord(k, -3.85)
	_regal(k, 30.0, 33.0)
	_regal(k, 24.75, 27.9)
	k.putzstelle(Vector2(24.9, 3.1), Vector2(0.35, 0.22), wand, Color("#8a4a38"))
	_zettel(k, Vector2(27.0, 2.75), Vector2(0.3, 0.42), -4)
	_zettel(k, Vector2(27.45, 2.7), Vector2(0.3, 0.42), 5)
	_zarge(k, 29.0, 1.4, 2.3, Color("#2e2e2a"))
	k.plakat(Vector2(31.0, 2.95), Vector2(0.55, 0.7), Color("#c8b48a"), Color("#2a3a5a"), 5, 4)
	_sued(k, 3.85)
	_regal(k, -27.9, -25.1)
	_regal(k, -32.6, -29.2)
	k.plakat(Vector2(-28.55, 1.8), Vector2(0.8, 1.1), Color("#2a2036"), GELB, 0, -3)
	_feuerloescher(k, -33.1)
	k.putzstelle(Vector2(-26.0, 3.0), Vector2(0.5, 0.3), wand, Color("#8a4a38"))
	_kritzel(k, Vector2(-30.8, 2.85), Vector2(0.8, 0.22), PAPIER, 10)
	_west(k, 24.15)
	_zarge(k, 0.0, 1.6, 2.4, Color("#2e2e2a"))
	_regal(k, 1.3, 3.0)
	_schaltkasten(k, -1.55, 1.4, true)
	_kabelrolle(k, Vector2(-2.3, 1.8), 0.27, Color("#c8601c"))
	_kabelrolle(k, Vector2(-2.95, 1.75), 0.24, Color("#22222a"))
	k.putzstelle(Vector2(-3.3, 2.7), Vector2(0.35, 0.3), wand, Color("#8a4a38"))
	# Ostwand mit Treppe und Lichtschein von der Bühne
	_ost(k, 33.85)
	_zarge(k, 0.0, 1.6, 2.95, Color("#2e2e2a"))
	k.feld(Vector2(0, 1.475), Vector2(1.6, 2.95), 0.006, Color("#1a1022"))
	_hell(k, func() -> void:
		for i in 6:
			k.feld(Vector2(0, 1.0 + i * 0.3), Vector2(1.5 - i * 0.05, 0.28), 0.012 + i * 0.0002, Color("#3a1a5a").lerp(Color("#e8a0ff"), i / 5.0))
		for s: float in [-1.0, 1.0]:
			k.kasten(Vector3(s * 0.72, 1.8, 0.02), Vector3(0.03, 2.1, 0.01), Color("#ffd8a0"))
		k.kasten(Vector3(0, 2.86, 0.02), Vector3(1.45, 0.03, 0.01), Color("#ffd8a0")))
	for i in 3:
		k.feld(Vector2(0, 1.0 + i * 0.22), Vector2(1.1 - i * 0.16, 0.05), 0.022, Color("#1a1022"))
	for s: float in [-1.0, 1.0]:
		for i in 5:
			k.feld(Vector2(s * 1.02, 0.35 + i * 0.5), Vector2(0.14, 0.42), 0.006, GELB if i % 2 else DUNKEL)
	_regal(k, 1.15, 2.1)
	_regal(k, -2.07, -1.15)
	# Stufen: Riffelblech mit Warnkante
	k.stelle(Vector3.ZERO)
	for i in 3:
		var x := 33.0 + i * 0.3
		var h := 0.25 * (i + 1)
		k.quader(Vector3(x, 0, 0), Vector3(0.3, h - 0.012, 1.8), Color("#57524a"))
		k.quader(Vector3(x, h - 0.012, 0), Vector3(0.3, 0.012, 1.8), Color("#7a7468"))
		for j in 15:
			k.kasten(Vector3(x - 0.155, h - 0.035, -0.84 + j * 0.12), Vector3(0.012, 0.07, 0.11), GELB if j % 2 else DUNKEL)
		for j in 9:
			k.kasten(Vector3(x + 0.03, h + 0.003, -0.72 + j * 0.18), Vector3(0.13, 0.006, 0.03), STAHL.darkened(0.15), Basis(Vector3.UP, 0.6 if j % 2 else -0.6))
	for s: float in [-0.93, 0.93]:
		for p: Vector2 in [Vector2(32.88, 0.0), Vector2(33.75, 0.75)]:
			k.rohr(Vector3(p.x, p.y, s), Vector3(p.x, p.y + 0.95, s), 0.022, GELB, 7)
		k.rohr(Vector3(32.88, 0.95, s), Vector3(33.75, 1.7, s), 0.025, GELB, 7)
	for i in 6:
		_warnband(k, Vector3(32.2, 0.008 + i * 0.0002, -0.9 + i * 0.36), Vector3(32.8, 0.008 + i * 0.0002, -0.9 + i * 0.36), 0.07)
	_warnband(k, Vector3(32.15, 0.012, -1.0), Vector3(32.15, 0.012, 1.0))
	# Hinter der Hintertür: Außentür, Notlicht, Kisten an der Rückwand
	_nord(k, -6.85)
	_zarge(k, 29.0, 1.2, 2.3)
	k.quader(Vector3(29.0, 0, 0.012), Vector3(1.2, 2.3, 0.024), Color("#3a4a44"), 0.006)
	k.rohr(Vector3(28.55, 1.05, 0.08), Vector3(29.45, 1.05, 0.08), 0.022, STAHL)
	_hell(k, func() -> void:
		k.kasten(Vector3(29.0, 2.72, 0.03), Vector3(0.5, 0.18, 0.03), Color("#3fe08a")))
	k.stelle(Vector3.ZERO)
	for p: Array in [[27.6, 0.0, -6.5], [27.6, 0.55, -6.5], [30.4, 0.0, -6.45]]:
		_holzkiste(k, Vector3(p[0], p[1], p[2]), Vector3(0.62, 0.55, 0.55), 6)
	_fass(k, Vector3(30.45, 0.55, -6.45), 0.2, 0.45)
	# Fässer, Bierkästen, Sackkarre, Rollcases an den Wänden
	for p: Array in [[33.55, 0.0, 3.55], [33.55, 0.0, 3.02], [33.55, 0.62, 3.3], [24.45, 0.0, -3.55], [33.55, 0.0, -2.35]]:
		_fass(k, Vector3(p[0], p[1], p[2]), 0.23, 0.62, Color("#8a8f98") if p[2] > 0 else Color("#6a5a48"))
	for p: Array in [[28.25, -3.62, 4], [28.7, -3.62, 2], [33.62, -2.85, 2], [33.62, 2.45, 3], [24.45, 1.05, 2]]:
		for i in p[2]:
			_bierkiste(k, Vector3(p[0], i * 0.275, p[1]), i == p[2] - 1, [Color("#7a3430"), Color("#345a3a")][i % 2])
	k.stelle(Vector3(24.4, 0, -1.06), 90)
	var blau := Color("#3f5c6e")
	for x: float in [-0.18, 0.18]:
		k.rohr(Vector3(x, 0.08, 0.05), Vector3(x, 1.25, -0.14), 0.022, blau, 7)
		k.rohr(Vector3(x * 1.3, 0.12, -0.03), Vector3(x * 1.3 + 0.02, 0.12, -0.04), 0.115, DUNKEL, 12)
	for y: float in [0.35, 0.7, 1.05]:
		k.rohr(Vector3(-0.18, y, 0.05 - y * 0.16), Vector3(0.18, y, 0.05 - y * 0.16), 0.014, blau, 5)
	k.quader(Vector3(0, 0.02, 0.14), Vector3(0.46, 0.025, 0.22), blau)
	_bierkiste(k, Vector3(0, 0.045, 0.14), true)
	# Traversen mit Scheinwerfern unter der Decke
	k.stelle(Vector3.ZERO)
	for z: float in [-2.4, 2.4]:
		k.traverse(Vector3(24.3, 3.3, z), Vector3(33.7, 3.3, z), 0.24)
		for i in 5:
			var x := 25.4 + i * 1.9
			k.scheinwerfer(Vector3(x, 3.0, z), Vector3(x + 0.6, 0, z * 0.4), [Color("#ffd870"), Color("#c85aff"), Color("#ffd870"), Color("#4fe0ff"), Color("#fff0c8")][i], 0.8)
	_kabelbuendel(k, Vector3(24.3, 3.36, -0.9), Vector3(33.7, 3.36, -0.9))
	_rohrzug(k, Vector3(24.2, 3.36, 3.6), Vector3(33.8, 3.36, 3.6), 0.09, ROHR)
	_rohrzug(k, Vector3(24.2, 3.3, -3.55), Vector3(33.8, 3.3, -3.55), 0.11, Color("#878e96"))
	for p: Array in [[26.2, 0.9], [29.6, -0.7], [31.2, 1.9]]:
		_neonroehre(k, Vector3(p[0], 3.05, p[1]), Vector3(p[0] + 1.3, 3.05, p[1]), Color("#fff0b0"))
	# Betonboden: Plattenfugen, Risse, Öl, Markierungen, Kabel
	k.stelle(Vector3.ZERO)
	for i in 4:
		k.matte(Vector3(26.0 + i * 2.2, 0.002, 0), Vector2(0.02, 7.7), Color("#302e2c"))
	k.matte(Vector3(29, 0.003, 0.0), Vector2(9.7, 0.02), Color("#302e2c"))
	_boden_dreck(k, Rect2(24.4, -3.6, 9.2, 7.2), 16, 18)
	k.stelle(Vector3.ZERO)
	for p: Array in [[Vector3(31.0, 0.009, -0.2), 0.34], [Vector3(25.9, 0.009, 2.5), 0.22], [Vector3(28.6, 0.009, -2.7), 0.26]]:
		k.lache(p[0], p[1], Color("#1a181a"))
		k.lache(p[0] + Vector3(0.05, 0.004, 0.03), p[1] * 0.5, Color("#2a2438"))
	_warnband(k, Vector3(24.4, 0.015, -0.95), Vector3(26.2, 0.015, -0.95))
	_warnband(k, Vector3(24.4, 0.015, 0.95), Vector3(26.2, 0.015, 0.95))
	_warnband(k, Vector3(28.3, 0.015, -3.8), Vector3(28.3, 0.015, -2.9))
	_warnband(k, Vector3(29.7, 0.015, -3.8), Vector3(29.7, 0.015, -2.9))
	for i in 3:
		var v := Vector3(24.2, 0.022, 2.9 - i * 0.07)
		for p: Vector3 in [Vector3(26.5, 0.022, 3.25 - i * 0.07), Vector3(29.0, 0.022, 2.8 - i * 0.06), Vector3(31.5, 0.022, 3.3 - i * 0.07), Vector3(33.3, 0.022, 1.2 - i * 0.07)]:
			k.rohr(v, p, 0.018, [DUNKEL, Color("#c8601c"), Color("#24406a")][i], 4)
			v = p
	k.muell(Rect2(24.5, -3.6, 9, 0.6), 14)
	k.muell(Rect2(24.5, 3.0, 9, 0.6), 14)
	_kippen(k, Rect2(24.4, -3.6, 9.2, 7.2), 40)
