class_name Spielfeld
extends RefCounted
## Die hintere Hälfte der Bühne im Endkampf: Deckung zum Herumlaufen, dazwischen Udos ganzer Vorrat. Kollisionen stehen in BuehnenPlan.MOEBEL.

const B := BuehnenPlan.BODEN
const BIER: Array[String] = ["flasche_gruen", "dose", "flasche_braun"]
const ESSEN: Array[String] = ["pizza", "keule", "bratwurst", "mettigel", "doener", "kippentorte", "pommes", "trittburger"]
const DROGEN: Array[String] = ["tuetchen", "pille", "pilz", "joint"]
## Tischplatten: Mitte oben, halbe Breite, halbe Tiefe, Drehung in Grad, was darauf liegt
const ABLAGEN := [
	[Vector3(0.6, B + 0.5, -24.6), 0.85, 0.42, 0, BIER, 6],
	[Vector3(-3.6, B + 1.3, -23.6), 0.42, 0.42, 20, DROGEN, 4],
	[Vector3(4.4, B + 1.3, -26.2), 0.42, 0.42, -14, DROGEN, 4],
	[Vector3(-5.7, B + 1.15, -26.6), 0.7, 0.24, 24, ESSEN, 3],
	[Vector3(5.7, B + 0.95, -22.9), 0.62, 0.22, -10, ESSEN, 3]]
## Am Boden: Hier greift man im Vorbeigehen zu
const BODENSTELLEN := [Vector3(-6.6, B + 0.02, -14.2), Vector3(5.9, B + 0.02, -21.4), Vector3(-6.4, B + 0.02, -21.8), Vector3(-1.2, B + 0.02, -21.9),
	Vector3(1.2, B + 0.02, -21.3), Vector3(-3.0, B + 0.02, -29.0), Vector3(4.6, B + 0.02, -28.6), Vector3(5.2, B + 0.02, -24.2), Vector3(-5.2, B + 0.02, -22.8)]


static func stelle_auf(z: Zone) -> void:
	var n := Node3D.new()
	n.name = "Spielfeld"
	z.add_child(n)
	BackstageRaum.baue(n, "spielfeld", 409, bild)
	for a: Array in ABLAGEN:
		var v := Vorrat.neu("spielfeld", a[0], false)
		v.rotation_degrees.y = a[3]
		v.gross = 1.5
		var spalten := ceili(a[5] / 2.0) if a[2] > 0.3 else int(a[5])
		for i in int(a[5]):
			var reihe := i / spalten
			var x: float = a[1] * (2.0 * (i % spalten) / (spalten - 1) - 1.0)
			v.platz(a[4], Vector3(x * 0.8, 0.0, (reihe * 2.0 - 1.0) * a[2] * 0.6 if a[2] > 0.3 else 0.0))
		z.add_child(v)
	var unten := Vorrat.neu("spielfeld", Vector3.ZERO, false)
	unten.name = "Bodenvorrat"
	unten.gross = 1.5
	for i in BODENSTELLEN.size():
		unten.platz([["dose"], DROGEN, ESSEN][i % 3], BODENSTELLEN[i])
	z.add_child(unten)


static func bild(k: Kulisse) -> void:
	_wanne(k, Vector3(0.6, B, -24.6))
	_wuerfel(k, Vector3(-3.6, B, -23.6), 20, Color("#ff3fae"), Color("#ffd24a"))
	_wuerfel(k, Vector3(4.4, B, -26.2), -14, Color("#36dcea"), Color("#9a5cff"))
	k.stelle(Vector3.ZERO)
	for c: Array in [[Vector3(-5.7, B, -26.6), Vector3(1.9, 1.15, 0.85), 24.0], [Vector3(5.7, B, -22.9), Vector3(1.7, 0.95, 0.8), -10.0]]:
		k.stelle(c[0], c[2])
		BackstageRaum._case(k, Vector3.ZERO, c[1], false)
	# Die Traverse hat den letzten Auftritt nicht überlebt
	k.stelle(Vector3(-1.6, B, -27.4), 9)
	k.traverse(Vector3(-1.8, 0.2, 0), Vector3(1.8, 0.2, 0), 0.36)
	k.stelle(Vector3.ZERO)
	k.scheinwerfer(Vector3(-0.4, B + 0.2, -26.85), Vector3(1.6, B + 0.3, -24.5), Color("#3a3440"), 1.0)
	_vorrat(k)
	_marken(k)


## Was Udo für heute Abend bestellt hat: Kästen, Fässer, ein Berg Pulver, ein Glas Pillen, Pilze und zwei Pflanzen
static func _vorrat(k: Kulisse) -> void:
	for i in 10:
		k.stelle(Vector3(-6.98 + (i % 2) * 0.46, B + (i / 4) * 0.31, -24.78 + (i / 2 % 2) * 0.42 + (i / 8) * 0.2), k.zufall.randf_range(-6.0, 6.0))
		BackstageRaum._bierkiste(k, Vector3.ZERO, true, [Color("#7a3430"), Color("#2f6a4a"), Color("#c8902a")][i % 3])
	k.stelle(Vector3.ZERO)
	for p: Array in [[Vector3(6.35, B, -25.25), Color("#8a8f98")], [Vector3(6.88, B, -25.2), Color("#c8902a")], [Vector3(6.6, B, -24.75), Color("#8a8f98")]]:
		BackstageRaum._fass(k, p[0], 0.25, 0.64, p[1])
	_pulverberg(k)
	_pillenglas(k)
	k.stelle(Vector3(2.9, B, -22.2), 12)
	BackstageRaum._holzkiste(k, Vector3.ZERO, Vector3(0.9, 0.24, 0.65))
	for i in 16:
		var o := Vector3(-0.34 + (i % 6) * 0.135, 0.22 + k.zufall.randf() * 0.05, -0.2 + (i / 6) * 0.2)
		k.walze(o, 0.025, 0.1, Color("#efe2cc"), 6)
		k.drehteil(o + Vector3(0, 0.09, 0), [[0.0, 0.07], [0.03, 0.065], [0.06, 0.03]], [Color("#b8552a"), Color("#d8302f"), Color("#8a4a9a")][i % 3], 7)
	k.stelle(Vector3.ZERO)
	for o: Vector3 in [Vector3(-6.95, B, -28.6), Vector3(6.95, B, -21.9)]:
		k.pflanze(o, 0.95, Color("#b8502a"), Color("#4f9a3a"))


## Hüfthoch, mit Straßen drumherum und einer Kehrschaufel darin
static func _pulverberg(k: Kulisse) -> void:
	k.stelle(Vector3(2.4, B, -28.0))
	k.quader(Vector3.ZERO, Vector3(1.4, 0.05, 1.3), Color("#c8ccd8"), 0.02)
	var weiss := Color("#f6f4fa")
	k.drehteil(Vector3(0, 0.05, 0), [[0.0, 0.56], [0.1, 0.46], [0.28, 0.26], [0.42, 0.12], [0.5, 0.02]], weiss, 13)
	k.drehteil(Vector3(-0.36, 0.05, 0.3), [[0.0, 0.24], [0.1, 0.13], [0.17, 0.02]], weiss.darkened(0.05), 9)
	k.lage = k.lage * Transform3D(Basis.from_euler(Vector3(-0.7, 0.6, 0)), Vector3(0.2, 0.3, 0.16))
	k.quader(Vector3.ZERO, Vector3(0.24, 0.02, 0.26), Color("#d8302f"), 0.005)
	k.quader(Vector3(0, 0.0, 0.26), Vector3(0.05, 0.03, 0.3), Color("#d8302f"), 0.01)
	k.stelle(Vector3.ZERO)


## Bonbonglas vom Jahrmarkt, nur ohne Bonbons
static func _pillenglas(k: Kulisse) -> void:
	k.stelle(Vector3(6.5, B, -28.4))
	k.quader(Vector3.ZERO, Vector3(0.8, 0.08, 0.8), Color("#2a2430"), 0.02)
	k.belag = Kulisse.LACK
	var toene: Array[Color] = [Color("#ff4fb8"), Color("#36dcea"), Color("#ffc83e"), Color("#6be874"), Color("#f6f4fa")]
	for i in 130:
		var w := k.zufall.randf() * TAU
		var hoch := i / 130.0
		var r := 0.36 * (0.82 + k.zufall.randf() * 0.18) if i < 104 else 0.32 * sqrt(k.zufall.randf())
		k.drehteil(Vector3(cos(w) * r, 0.12 + minf(hoch / 0.8, 1.0) * 0.72, sin(w) * r), [[0.0, 0.05], [0.02, 0.062], [0.045, 0.05]], toene[i % 5], 6, Basis.from_euler(Vector3(k.zufall.randf_range(-0.9, 0.9), w, 0)))
	k.walze(Vector3(0, 0.1, 0), 0.31, 0.72, Color("#8a4a9a"), 10)
	for y: float in [0.08, 0.92]:
		k.drehteil(Vector3(0, y, 0), [[0.0, 0.42], [0.05, 0.42]], Color("#d8b030"), 14)
	k.belag = -1
	k.stelle(Vector3.ZERO)


## Kinderplanschbecken voll Eis, darauf stehen die Flaschen
static func _wanne(k: Kulisse, ort: Vector3) -> void:
	k.stelle(ort)
	for i in 3:
		var ton: Color = [Color("#2f8ad0"), Color("#f0e8d8"), Color("#e8407a")][i]
		for s: float in [-1.0, 1.0]:
			k.quader(Vector3(0, i * 0.2, s * 0.58), Vector3(2.3, 0.21, 0.2), ton, 0.07)
			k.quader(Vector3(s * 1.05, i * 0.2, 0), Vector3(0.2, 0.21, 1.3), ton, 0.07)
	k.quader(Vector3(0, 0.05, 0), Vector3(2.05, 0.4, 1.1), Color("#a8d4ea"))
	k.belag = Kulisse.LACK
	for i in 110:
		var o := Vector3(k.zufall.randf_range(-0.92, 0.92), 0.43, k.zufall.randf_range(-0.46, 0.46))
		k.quader(o, Vector3.ONE * k.zufall.randf_range(0.06, 0.12), Color("#e4f4fc").darkened(k.zufall.randf() * 0.18), 0.01, k.zufall.randf() * 90.0)
	k.belag = -1


## Leuchtwürfel: dunkler Kern, jede Seite ein Raster aus Leuchtfeldern, einige sind tot
static func _wuerfel(k: Kulisse, ort: Vector3, dreh: float, a: Color, b: Color) -> void:
	k.stelle(ort, dreh)
	k.quader(Vector3.ZERO, Vector3(1.28, 1.3, 1.28), Color("#15121a"), 0.03)
	for seite in 4:
		k.stelle(ort, dreh + seite * 90.0)
		for i in 25:
			var x := i % 5
			var y := i / 5
			var an := k.zufall.randf() > 0.12
			k.stoff = "hell" if an else "matt"
			var ton := (a if absi(x - 2) + absi(y - 2) < 2 or (x + y) % 4 == 0 else b.darkened(0.45)) if an else Color("#241f2a")
			k.quader(Vector3((x - 2) * 0.235, 0.09 + y * 0.235, 0.645), Vector3(0.2, 0.2, 0.012), ton)
	k.stoff = "matt"


## Aufgeklebte Linien wie in einer Turnhalle
static func _marken(k: Kulisse) -> void:
	var f := Rect2(-6.6, -29.4, 13.2, 15.6)
	for s: Array in [[Vector3(0, 0, f.position.y), Vector3(f.size.x, 0.004, 0.09)],
			[Vector3(f.position.x, 0, f.get_center().y), Vector3(0.09, 0.004, f.size.y)], [Vector3(f.end.x, 0, f.get_center().y), Vector3(0.09, 0.004, f.size.y)]]:
		k.quader(Vector3(s[0].x, B + 0.012, s[0].z), s[1], Color("#ffd24a"))
	# Die Mittellinie ist nicht aufgeklebt
	for i in 44:
		var x := -6.5 + i * 0.3
		k.drehteil(Vector3(x, B + 0.008, -21.6 + k.zufall.randf_range(-0.03, 0.03)), [[0.0, 0.17], [0.03, 0.1], [0.05, 0.02]], Color("#f6f4fa").darkened(k.zufall.randf() * 0.06), 7)
	for i in 32:
		var w := TAU * i / 32.0
		k.quader(Vector3(cos(w) * 2.2, B + 0.012, -21.6 + sin(w) * 2.2), Vector3(0.09, 0.004, 0.44), Color("#ff5ab0"), 0.0, rad_to_deg(-w))
