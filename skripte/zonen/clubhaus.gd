class_name Clubhaus
extends Node3D
## Der Club von außen: ein klobiger alter Bunker, gut doppelt so hoch wie die Wand mit der Tür.
## Obendrauf ein schiefes Bretterhaus mit spitzem Dach, links ein runder Turm, rechts ein Anbau aus Blech.
## Alles ist nur Kulisse ohne Kollision, die begehbare Wand kommt aus Zone1.
## Je Bauteil gibt es ein Netz, so bleibt es bei wenigen Zeichenaufrufen.

const PUTZ := Color("#5a4668")
const PUTZ_HELL := Color("#75617f")
const SOCKEL := Color("#373044")
const BETON := Color("#6f6a72")
const BETON_DUNKEL := Color("#4a4650")
const FUGE := Color("#2f2a33")
const ZIEGEL := Color("#8a4b3a")
const HOLZ := Color("#7a5a40")
const HOLZ_DUNKEL := Color("#4c3728")
const BLECH := Color("#77828a")
const MOOS := Color("#4d6a3a")
const DUNKEL := Color("#17131c")
const PINK := Color("#ff3fae")
const WARM := Color("#ffb45a")
const LILA := Color("#8a5cff")
## Vorderkante der Wand mit der Tür, Höhe bis zum Überstand des Bunkers und seine Dachkante
const WAND := -15.85
const ABSATZ := 8.2
const DACH := 12.6
const VORN := -15.2
const SPITZE := 17.6

var _hell := Schriftzug.new(3)
var _gross := Schriftzug.new(23)
var _klein := Schriftzug.new(29)


static func neu() -> Clubhaus:
	var c := Clubhaus.new()
	c._wand()
	c._eingang()
	c._bunker()
	c._bretterhaus()
	c._turm()
	c._anbau()
	c.add_child(c._gross.knoten("Farbe", true))
	c.add_child(c._klein.knoten("Farbe"))
	c.add_child(c._hell.knoten("Leuchten"))
	return c


## ---------- Einzelteile ----------

## Körper zwischen zwei gleich langen Umrissen, von oben gesehen im Uhrzeigersinn
func _block(s: Schriftzug, unten: Array, oben: Array, ton: Color, deckel := true) -> void:
	var n := unten.size()
	for i in n:
		var j := (i + 1) % n
		s.viereck(unten[j], oben[j], oben[i], unten[i], ton)
	if deckel:
		for i in range(1, n - 1):
			s.dreieck(oben[0], oben[i], oben[i + 1], ton.lightened(0.08))
			s.dreieck(unten[0], unten[i + 1], unten[i], ton.darkened(0.35))


## Abgeplatzter Putz mit Ziegeln darunter
func _putzloch(ort: Vector2, groesse: Vector2, z := WAND) -> void:
	var rand := PackedVector2Array()
	var innen := PackedVector2Array()
	for i in 13:
		var r := Vector2.from_angle(TAU * i / 13.0) * groesse * _klein.zufall.randf_range(0.7, 1.15)
		rand.append(ort + r * 1.07 + Vector2(0, -0.02))
		innen.append(ort + r)
	_klein.vieleck(rand, z + 0.012, PUTZ_HELL)
	_klein.vieleck(innen, z + 0.02, FUGE)
	var y := ort.y - groesse.y * 1.1
	var reihe := 0
	while y < ort.y + groesse.y * 1.1:
		var x := ort.x - groesse.x * 1.2 + (0.13 if reihe % 2 else 0.0)
		while x < ort.x + groesse.x * 1.2:
			var drin := true
			for e: Vector2 in [Vector2(-0.12, -0.04), Vector2(0.12, -0.04), Vector2(-0.12, 0.04), Vector2(0.12, 0.04)]:
				drin = drin and Geometry2D.is_point_in_polygon(Vector2(x, y) + e, innen)
			if drin and _klein.zufall.randf() < 0.94:
				var ton := ZIEGEL.lerp(Color("#6a3430"), _klein.zufall.randf()).lightened(_klein.zufall.randf_range(0.0, 0.12))
				_klein.kasten(Vector3(x, y, z + 0.02), Vector3(0.24, 0.078, _klein.zufall.randf_range(0.02, 0.05)), ton)
			x += 0.26
		y += 0.098
		reihe += 1


func _riss(punkte: Array, breite := 0.03, z := WAND) -> void:
	for i in punkte.size() - 1:
		var a: Vector2 = punkte[i]
		var b: Vector2 = punkte[i + 1]
		var n := maxi(2, roundi(a.distance_to(b) / 0.35))
		var quer := (b - a).orthogonal().normalized()
		var p := a
		for j in n:
			var q := a.lerp(b, float(j + 1) / n) + quer * _klein.zufall.randf_range(-0.09, 0.09)
			var w := breite * (1.0 - 0.7 * (i + float(j) / n) / punkte.size())
			_klein.vieleck(PackedVector2Array([p - quer * w, p + quer * w, q + quer * w * 0.8, q - quer * w * 0.8]), z + 0.014, DUNKEL)
			p = q


## Wasser und Rost, die unter etwas herunterlaufen
func _laeufer(x: float, breite: float, oben: float, lang: float, z: float, ton: Color, zahl := 5) -> void:
	for i in zahl:
		var l := lang * _klein.zufall.randf_range(0.35, 1.0)
		_klein.schliere(Vector2(x + _klein.zufall.randf_range(-0.5, 0.5) * breite, oben), _klein.zufall.randf_range(0.03, 0.09), l, z + 0.006 + i * 0.001, ton.lightened(_klein.zufall.randf_range(-0.0, 0.08)))


func _brett(s: Schriftzug, a: Vector3, b: Vector3, breite: float, ton: Color, dick := 0.05) -> void:
	var d := b - a
	var basis := Basis(Vector3.BACK, atan2(d.y, d.x))
	s.kasten((a + b) / 2.0, Vector3(d.length(), breite, dick), ton, basis)


## Fenster in der Wand. art: licht, dunkel, bretter, pappe, scherben, laden
func _fenster(ort: Vector2, g: Vector2, art: String, ton := WARM, z := WAND) -> void:
	var w := _klein.zufall
	var h := g / 2.0
	var rahmen := HOLZ_DUNKEL.lightened(w.randf_range(0.0, 0.12))
	_klein.kasten(Vector3(ort.x, ort.y, z + 0.02), Vector3(g.x, g.y, 0.05), DUNKEL)
	if art in ["licht", "laden"]:
		_hell.kasten(Vector3(ort.x, ort.y, z + 0.03), Vector3(g.x - 0.1, g.y - 0.1, 0.05), ton.darkened(0.25))
		# Vergilbte Gardine, auf einer Seite abgerissen
		_klein.vieleck(PackedVector2Array([ort + Vector2(-h.x + 0.06, h.y - 0.06), ort + Vector2(h.x * 0.25, h.y - 0.06), ort + Vector2(-h.x * 0.1, h.y * 0.2), ort + Vector2(-h.x * 0.35, -h.y * 0.55), ort + Vector2(-h.x + 0.06, -h.y * 0.4)]), z + 0.062, Color("#8d7b6a"))
	elif art == "scherben":
		for i in 6:
			var p := ort + Vector2.from_angle(TAU * i / 6.0 + 0.4) * h * 0.92
			var q := ort + Vector2.from_angle(TAU * i / 6.0 + 1.0) * h * 0.92
			_klein.vieleck(PackedVector2Array([p, q, ort + (p.lerp(q, 0.5) - ort) * w.randf_range(0.35, 0.75)]), z + 0.055, Color("#7f97ad"))
	elif art == "pappe":
		_klein.kasten(Vector3(ort.x, ort.y - 0.04, z + 0.045), Vector3(g.x - 0.08, g.y - 0.2, 0.02), Color("#a07c52"))
		for i in 3:
			_brett(_klein, Vector3(ort.x - h.x, ort.y - h.y * 0.6 + i * h.y * 0.6, z + 0.06), Vector3(ort.x + h.x, ort.y - h.y * 0.5 + i * h.y * 0.55, z + 0.06), 0.06, Color("#b9b4a6"), 0.01)
	# Rahmen, Sprosse, Sims mit Rost darunter
	for x: float in [-h.x, h.x]:
		_gross.kasten(Vector3(ort.x + x, ort.y, z + 0.06), Vector3(0.1, g.y + 0.1, 0.14), rahmen)
	_gross.kasten(Vector3(ort.x, ort.y + h.y, z + 0.06), Vector3(g.x + 0.1, 0.1, 0.14), rahmen)
	if art != "pappe":
		_klein.kasten(Vector3(ort.x + 0.03, ort.y, z + 0.075), Vector3(0.06, g.y, 0.06), rahmen, Basis(Vector3.BACK, w.randf_range(-0.03, 0.03)))
		_klein.kasten(Vector3(ort.x, ort.y + h.y * 0.25, z + 0.075), Vector3(g.x, 0.05, 0.06), rahmen)
	_laeufer(ort.x, g.x + 0.2, ort.y - h.y - 0.05, 1.1, z, Color("#46353f"), 5)
	_gross.kasten(Vector3(ort.x, ort.y - h.y - 0.07, z + 0.13), Vector3(g.x + 0.34, 0.12, 0.3), BETON_DUNKEL, Basis(Vector3.BACK, w.randf_range(-0.035, 0.035)))
	_gross.kasten(Vector3(ort.x, ort.y + h.y + 0.12, z + 0.05), Vector3(g.x + 0.3, 0.14, 0.14), SOCKEL)
	if art == "bretter":
		for i in 4:
			var y := ort.y - h.y * 0.75 + i * h.y * 0.5
			_brett(_gross, Vector3(ort.x - h.x - 0.12, y + w.randf_range(-0.12, 0.12), z + 0.15 + i * 0.012), Vector3(ort.x + h.x + 0.12, y + w.randf_range(-0.12, 0.12), z + 0.15 + i * 0.012), 0.19, HOLZ.darkened(w.randf_range(0.0, 0.3)), 0.03)
	elif art == "laden":
		# Ein Laden steht offen, der andere hängt nur noch an einer Angel
		_laden(Vector3(ort.x - h.x - 0.36, ort.y, z + 0.09), g.y, 0.0)
		_laden(Vector3(ort.x + h.x + 0.46, ort.y - 0.18, z + 0.12), g.y, -0.24)


func _laden(ort: Vector3, hoch: float, kipp: float) -> void:
	var b := Basis(Vector3.BACK, kipp)
	_gross.kasten(ort, Vector3(0.6, hoch, 0.05), Color("#3f5a55"), b)
	for i in 6:
		_klein.kasten(ort + b * Vector3(0, hoch * (-0.4 + i * 0.16), 0.03), Vector3(0.48, 0.05, 0.03), Color("#56736c"), b)


## Wellblech: abwechselnd geneigte Streifen. a ist unten links, u nach rechts, v nach oben.
func _wellblech(s: Schriftzug, a: Vector3, u: Vector3, v: Vector3, ton: Color, tiefe := 0.05, welle := 0.22) -> void:
	var n := maxi(2, roundi(u.length() / welle))
	var raus := u.cross(v).normalized() * tiefe
	for i in n:
		var p := a + u * (float(i) / n) + (raus if i % 2 else Vector3.ZERO)
		var q := a + u * (float(i + 1) / n) + (Vector3.ZERO if i % 2 else raus)
		var hoch := v * s.zufall.randf_range(0.985, 1.0)
		var c := ton.lerp(Schriftzug.ROST, pow(s.zufall.randf(), 3.0) * 0.8).darkened(0.12 if i % 2 else 0.0)
		s.viereck(p, p + hoch, q + hoch, q, c)
		s.viereck(q, q + hoch, p + hoch, p, c.darkened(0.45))


func _pflanze(ort: Vector3, gross: float) -> void:
	for i in 7:
		var r := Vector3(_klein.zufall.randf_range(-1, 1), _klein.zufall.randf_range(0.5, 1.3), _klein.zufall.randf_range(0.0, 0.8)) * gross
		var q := Vector3(0.05, 0, 0.02)
		var ton := MOOS.lightened(_klein.zufall.randf_range(0.0, 0.2))
		_klein.dreieck(ort - q, ort + r, ort + q, ton)
		_klein.dreieck(ort + q, ort + r, ort - q, ton.darkened(0.2))


func _schuessel(ort: Vector3, r: float, richtung: Vector3) -> void:
	var b := Basis.looking_at(-richtung.normalized())
	for i in 10:
		var p := b * Vector3(cos(TAU * i / 10.0) * r, sin(TAU * i / 10.0) * r, 0)
		var q := b * Vector3(cos(TAU * (i + 1) / 10.0) * r, sin(TAU * (i + 1) / 10.0) * r, 0)
		var m := ort - richtung.normalized() * r * 0.35
		var ton := Color("#b8b2a8") if i % 4 else Schriftzug.ROST
		_gross.dreieck(m, ort + q, ort + p, ton)
		_gross.dreieck(m, ort + p, ort + q, ton.darkened(0.4))
	_gross.rohr(ort - richtung.normalized() * r * 0.3, ort + richtung.normalized() * r * 0.6, 0.02, Schriftzug.STAHL, 4)
	_gross.rohr(ort - richtung.normalized() * r * 0.35, ort - richtung.normalized() * r * 0.6 + Vector3(0, -r, 0), 0.04, Schriftzug.STAHL, 4)


## ---------- Untere Wand ----------

func _wand() -> void:
	var w := _klein.zufall
	# Sockel mit Ausbrüchen, die Tür bleibt frei
	for a: Array in [[-20.0, 4.8], [7.2, 20.0]]:
		var x: float = a[0]
		while x < a[1] - 0.05:
			var b := minf(w.randf_range(0.9, 1.7), a[1] - x)
			var hoch := w.randf_range(0.82, 1.0)
			_gross.kasten(Vector3(x + b / 2.0, hoch / 2.0, WAND + 0.05), Vector3(b - 0.015, hoch, 0.14), SOCKEL.lightened(w.randf_range(0.0, 0.07)))
			if w.randf() < 0.5:
				_klein.klecks(Vector2(x + b / 2.0, 0.12), Vector2(b * 0.42, w.randf_range(0.1, 0.24)), WAND + 0.13, MOOS.darkened(0.25))
			if w.randf() < 0.3:
				_klein.klecks(Vector2(x + b * 0.4, hoch - 0.12), Vector2(0.2, 0.16), WAND + 0.128, BETON)
			x += b
	# Schmutzrand und ausgebesserte Stellen in falscher Farbe
	for i in 34:
		var x := -19.5 + i * 1.17
		if x > 4.4 and x < 7.6:
			continue
		_klein.vieleck(PackedVector2Array([Vector2(x - 0.7, 0.9), Vector2(x + 0.7, 0.9), Vector2(x + 0.4, w.randf_range(1.1, 1.7)), Vector2(x - 0.2, w.randf_range(1.2, 2.0))]), WAND + 0.004, Color("#4b3a57"))
	for p: Array in [[Rect2(-10.9, 2.3, 2.2, 1.1), "#65516f"], [Rect2(9.9, 2.8, 1.9, 1.2), "#4d3f63"], [Rect2(14.6, 0.95, 2.4, 1.2), "#6b5a70"], [Rect2(-4.4, 1.1, 2.0, 1.0), "#55485f"], [Rect2(1.0, 1.0, 1.5, 1.3), "#6a5676"]]:
		var r: Rect2 = p[0]
		_klein.vieleck(PackedVector2Array([r.position, r.position + Vector2(r.size.x, 0.1), r.end, r.position + Vector2(0.08, r.size.y - 0.06)]), WAND + 0.007, Color(p[1]))
	for p: Array in [[-8.6, 2.0, 0.9, 0.62], [-1.3, 3.6, 1.15, 0.7], [2.0, 2.3, 0.6, 0.85], [9.9, 4.6, 0.9, 0.6], [13.6, 3.2, 1.2, 0.75], [18.0, 2.2, 0.9, 1.0], [-6.3, 7.3, 1.1, 0.5], [17.3, 7.2, 1.3, 0.5], [-13.6, 4.4, 0.8, 0.7]]:
		_putzloch(Vector2(p[0], p[1]), Vector2(p[2], p[3]))
	_riss([Vector2(-1.8, 8.1), Vector2(-2.9, 6.4), Vector2(-2.4, 4.6), Vector2(-3.4, 2.6)], 0.05)
	_riss([Vector2(-2.6, 5.4), Vector2(-3.8, 4.8)], 0.03)
	_riss([Vector2(13.2, 8.1), Vector2(13.9, 6.6), Vector2(13.4, 4.2)], 0.045)
	_riss([Vector2(3.1, 3.9), Vector2(4.4, 3.3), Vector2(4.8, 3.1)], 0.03)
	_riss([Vector2(-10.0, 4.0), Vector2(-9.0, 2.9), Vector2(-9.3, 1.0)], 0.035)
	# Fenster, jedes anders kaputt. Über der Tür ist Platz für das Schild.
	for f: Array in [[-18.2, 5.3, "bretter", WARM], [-14.9, 5.2, "dunkel", WARM], [-11.2, 5.5, "pappe", WARM], [-8.0, 5.3, "licht", Color("#ff4fb8")], [-4.9, 5.4, "scherben", WARM],
			[14.9, 5.4, "laden", WARM], [18.2, 5.3, "bretter", WARM]]:
		_fenster(Vector2(f[0], f[1]), Vector2(1.35, 1.45), f[2], f[3])
	# Kellerluke mit Gitter
	for x: float in [-6.4, 11.9]:
		_klein.kasten(Vector3(x, 0.42, WAND + 0.13), Vector3(1.0, 0.42, 0.03), DUNKEL)
		_hell.kasten(Vector3(x, 0.3, WAND + 0.14), Vector3(0.9, 0.08, 0.02), Color("#7a2a78"))
		for i in 6:
			_klein.rohr(Vector3(x - 0.42 + i * 0.168, 0.21, WAND + 0.17), Vector3(x - 0.42 + i * 0.168 + (0.07 if i == 3 else 0.0), 0.63, WAND + 0.17), 0.015, Schriftzug.ROST, 4)
	# Klimakästen, darunter Rostläufer
	for x: float in [-16.6, -9.6, 11.9, 16.6]:
		_laeufer(x, 0.8, 3.6, 2.2, WAND, Schriftzug.TIEFER_ROST, 6)
	# Regenrohre: eins ganz, eins gebrochen
	for x: float in [-12.6, 19.5]:
		_gross.rohr(Vector3(x, 0.25, WAND + 0.16), Vector3(x, 8.1, WAND + 0.16), 0.08, Color("#7a4a34"), 7)
	_gross.rohr(Vector3(10.9, 5.0, WAND + 0.16), Vector3(10.9, 8.1, WAND + 0.16), 0.08, Color("#7a4a34"), 7)
	_gross.rohr(Vector3(10.95, 0.2, WAND + 0.18), Vector3(11.1, 3.4, WAND + 0.2), 0.08, Color("#6a4030"), 7)
	_laeufer(10.9, 0.5, 5.0, 3.6, WAND, Color("#33293a"), 7)
	_klein.klecks(Vector2(11.0, 1.4), Vector2(0.4, 0.5), WAND + 0.02, MOOS.darkened(0.2))
	for y: float in [1.6, 3.9, 6.8]:
		for x: float in [-12.6, 19.5]:
			_klein.kasten(Vector3(x, y, WAND + 0.1), Vector3(0.24, 0.06, 0.2), Schriftzug.TIEFER_ROST)
	# Plakate, überklebt und abgerissen, ohne Aufschrift
	for p: Array in [[-10.3, "#c2493a", "#d9b65a"], [-9.2, "#2f7a72", "#d8d0c4"], [-7.6, "#5a5fc0", "#d889b4"], [13.2, "#d9b65a", "#a02830"], [14.2, "#d8d0c4", "#3a7ba0"], [16.3, "#b0406a", "#e0c060"], [16.9, "#4a8a5a", "#d8d0c4"]]:
		_plakat(Vector2(p[0], w.randf_range(1.75, 2.05)), Color(p[1]), Color(p[2]))
	_kritzelei()
	# Kabelgewirr quer über die Wand, Stromkasten, Kamera ohne Blick
	var k := WAND + 0.08
	for a: Array in [[Vector3(-12.4, 4.4, k), Vector3(-6.4, 4.1, k), 0.25], [Vector3(-6.4, 4.1, k), Vector3(-1.0, 5.3, k), 0.4], [Vector3(12.3, 4.4, k), Vector3(19.3, 4.2, k), 0.35],
			[Vector3(9.4, 2.9, k), Vector3(12.0, 4.3, k), 0.2], [Vector3(-7.9, 6.6, k), Vector3(-2.0, 6.9, k), 0.3]]:
		_klein.kabel(a[0], a[1], a[2], DUNKEL, 0.02)
	_gross.kasten(Vector3(12.6, 1.5, WAND + 0.14), Vector3(0.62, 0.86, 0.26), Color("#6e7468"))
	_gross.kasten(Vector3(12.22, 1.48, WAND + 0.42), Vector3(0.05, 0.84, 0.52), Color("#7f8676"), Basis(Vector3.UP, 0.4))
	_klein.kasten(Vector3(12.62, 1.5, WAND + 0.275), Vector3(0.5, 0.74, 0.02), DUNKEL)
	for i in 5:
		_klein.kabel(Vector3(12.45 + i * 0.09, 1.78, WAND + 0.29), Vector3(12.52 + i * 0.06, 1.2 - i * 0.08, WAND + 0.36), 0.05, [Color("#b03030"), Color("#3060b0"), Color("#c9a02c"), DUNKEL, Color("#3f8a4a")][i], 0.014)
	_gross.rohr(Vector3(9.2, 4.0, WAND), Vector3(9.2, 4.0, WAND + 0.45), 0.03, Schriftzug.STAHL, 5)
	_gross.kasten(Vector3(9.2, 3.8, WAND + 0.5), Vector3(0.16, 0.18, 0.42), Color("#a8a49c"), Basis(Vector3.RIGHT, 1.0) * Basis(Vector3.BACK, 0.3))
	# Putzbrocken und Unkraut an der Kante
	for i in 42:
		var x := w.randf_range(-11.5, 19.5)
		if x > 4.2 and x < 7.8:
			continue
		if i % 3:
			var g := w.randf_range(0.05, 0.17)
			_klein.kasten(Vector3(x, g * 0.4, WAND + w.randf_range(0.2, 0.6)), Vector3(g * 1.4, g, g * 1.2), [PUTZ_HELL, BETON, ZIEGEL][i % 7 % 3], Basis(Vector3.UP, w.randf() * TAU) * Basis(Vector3.BACK, w.randf_range(-0.4, 0.4)))
		else:
			_pflanze(Vector3(x, 0.0, WAND + 0.2), w.randf_range(0.18, 0.4))


func _plakat(ort: Vector2, ton: Color, bild: Color) -> void:
	var w := _klein.zufall
	var b := Transform2D(w.randf_range(-0.07, 0.07), ort)
	var ecke := w.randf_range(0.15, 0.55)
	_klein.vieleck(b * PackedVector2Array([Vector2(-0.52, -0.74), Vector2(0.5, -0.7), Vector2(0.52, 0.72), Vector2(-0.5, 0.75)]), WAND + 0.022, Color("#b9b0a2"))
	_klein.vieleck(b * PackedVector2Array([Vector2(-0.48, -0.68 + ecke), Vector2(-0.48 + ecke, -0.62), Vector2(0.1, -0.7), Vector2(0.48, -0.66), Vector2(0.48, 0.2), Vector2(0.4, 0.45), Vector2(0.46, 0.68), Vector2(-0.48, 0.68)]), WAND + 0.027, ton.darkened(0.1))
	_klein.vieleck(b * PackedVector2Array([Vector2(-0.24, -0.2), Vector2(0.28, -0.26), Vector2(0.3, 0.34), Vector2(-0.05, 0.46), Vector2(-0.28, 0.3)]), WAND + 0.031, bild)
	for i in 3:
		_klein.vieleck(b * PackedVector2Array([Vector2(-0.34, -0.36 - i * 0.09), Vector2(0.3 - i * 0.14, -0.36 - i * 0.09), Vector2(0.3 - i * 0.14, -0.41 - i * 0.09), Vector2(-0.34, -0.41 - i * 0.09)]), WAND + 0.031, bild.darkened(0.2))


## Gesprühtes ohne Worte: Bierflasche, Krone, Gesicht mit Kreuzaugen
func _kritzelei() -> void:
	var linien := [
		[Color("#46d8c8"), [Vector2(-3.0, 1.2), Vector2(-3.0, 2.1), Vector2(-2.85, 2.35), Vector2(-2.85, 2.75), Vector2(-2.62, 2.75), Vector2(-2.62, 2.35), Vector2(-2.47, 2.1), Vector2(-2.47, 1.2), Vector2(-3.0, 1.2)]],
		[Color("#46d8c8"), [Vector2(-2.95, 1.55), Vector2(-2.5, 1.6)]], [Color("#46d8c8"), [Vector2(-2.95, 1.95), Vector2(-2.5, 1.98)]],
		[Color("#ff6ac0"), [Vector2(-1.6, 1.5), Vector2(-1.7, 2.2), Vector2(-1.35, 1.85), Vector2(-1.15, 2.3), Vector2(-0.92, 1.85), Vector2(-0.6, 2.2), Vector2(-0.7, 1.48), Vector2(-1.6, 1.5)]],
		[Color("#e8c24a"), [Vector2(17.6, 1.4), Vector2(18.0, 1.8)]], [Color("#e8c24a"), [Vector2(17.98, 1.42), Vector2(17.62, 1.8)]],
		[Color("#e8c24a"), [Vector2(18.4, 1.45), Vector2(18.78, 1.82)]], [Color("#e8c24a"), [Vector2(18.78, 1.44), Vector2(18.42, 1.8)]],
		[Color("#e8c24a"), [Vector2(17.7, 1.1), Vector2(18.0, 0.98), Vector2(18.45, 1.0), Vector2(18.72, 1.16)]],
	]
	for l: Array in linien:
		var p: Array = l[1]
		for i in p.size() - 1:
			var a: Vector2 = p[i]
			var b: Vector2 = p[i + 1]
			var q := (b - a).normalized().orthogonal() * 0.035
			var v := (b - a).normalized() * 0.03
			_klein.vieleck(PackedVector2Array([a - q - v, a + q - v, b + q + v, b - q + v]), WAND + 0.034, l[0].darkened(0.15))
		_klein.schliere(p[0], 0.018, 0.4, WAND + 0.033, l[0].darkened(0.2))


## ---------- Tür ----------

## Bretterverschlag um die Tür, dazu ein durchhängendes Vordach aus Wellblech
func _eingang() -> void:
	var w := _gross.zufall
	for seite: Array in [[3.0, 4.72], [7.28, 8.55]]:
		var x: float = seite[0]
		while x < seite[1]:
			var b := w.randf_range(0.2, 0.28)
			var hoch := w.randf_range(3.05, 3.45)
			if w.randf() < 0.14:
				hoch *= 0.55
			var ton := HOLZ.darkened(w.randf_range(0.0, 0.32))
			_gross.kasten(Vector3(x + b / 2.0, hoch / 2.0, WAND + 0.1), Vector3(b - 0.02, hoch, 0.06), ton, Basis(Vector3.BACK, w.randf_range(-0.012, 0.012)))
			for y: float in [0.5, 2.7]:
				if y < hoch:
					_klein.klecks(Vector2(x + b / 2.0, y), Vector2(0.022, 0.022), WAND + 0.136, DUNKEL, 6)
			x += b
	# Rostiger Türrahmen aus Stahlträgern
	for x: float in [4.8, 7.2]:
		_gross.kasten(Vector3(x, 1.62, WAND + 0.13), Vector3(0.2, 3.24, 0.26), Color("#6a4030"))
		for i in 7:
			_klein.klecks(Vector2(x, 0.25 + i * 0.46), Vector2(0.03, 0.03), WAND + 0.265, Color("#a5735a"), 6)
	_gross.kasten(Vector3(6, 3.34, WAND + 0.14), Vector3(2.9, 0.24, 0.3), Color("#6a4030"), Basis(Vector3.BACK, -0.012))
	# Lampen neben der Tür, die linke ist tot
	for x: float in [4.2, 7.8]:
		_gross.kasten(Vector3(x, 3.0, WAND + 0.2), Vector3(0.16, 0.2, 0.16), Schriftzug.TIEFER_ROST)
		(_hell if x > 6.0 else _klein).kasten(Vector3(x, 2.82, WAND + 0.24), Vector3(0.13, 0.2, 0.13), Color("#ff9a4a") if x > 6.0 else Color("#4a4038"))
		for i in 4:
			var o := Vector3(0.09 if i % 2 else -0.09, 0, 0.09 if i < 2 else -0.09)
			_klein.rohr(Vector3(x, 2.92, WAND + 0.24) + o, Vector3(x, 2.68, WAND + 0.24) + o * 0.8, 0.008, DUNKEL, 3)
	# Vordach: hinten hoch, vorn tief, links abgesackt
	var hl := Vector3(3.3, 4.62, WAND)
	var hr := Vector3(8.7, 4.72, WAND)
	var vl := Vector3(3.2, 4.02, WAND + 1.95)
	var vr := Vector3(8.8, 4.36, WAND + 1.95)
	var m := 0.52
	_wellblech(_gross, vl, (vr - vl) * m, hl - vl, Color("#6f6a78"))
	_wellblech(_gross, vl.lerp(vr, m) + Vector3(-0.1, 0.07, 0.12), (vr - vl) * (1.0 - m) + Vector3(0.1, 0, 0), hl.lerp(hr, m) - vl.lerp(vr, m), Color("#8a5a42"))
	for p: Array in [[hl, vl], [hr, vr], [hl.lerp(hr, 0.5), vl.lerp(vr, 0.5)]]:
		_gross.rohr(p[0] + Vector3(0, -0.08, 0), p[1] + Vector3(0, -0.07, 0), 0.04, Schriftzug.TIEFER_ROST, 5)
	for p: Array in [[Vector3(3.6, 5.7, WAND), vl + Vector3(0.4, 0.02, -0.1)], [Vector3(8.4, 5.75, WAND), vr + Vector3(-0.4, 0.02, -0.1)]]:
		_gross.rohr(p[0], p[1], 0.022, Schriftzug.STAHL.darkened(0.3), 4)
		_gross.kasten(p[0], Vector3(0.22, 0.22, 0.08), Schriftzug.TIEFER_ROST)
	_gross.rohr(vl + Vector3(0, -0.06, 0), vr + Vector3(0, -0.06, 0), 0.05, Schriftzug.TIEFER_ROST, 5)
	# Leuchtband an der Vorderkante, in der Mitte gebrochen, ein Ende hängt
	var o := Vector3(0, -0.02, 0.08)
	_hell.rohr(vl + o, vl.lerp(vr, 0.44) + o, 0.03, PINK, 6)
	_hell.rohr(vl.lerp(vr, 0.6) + o, vr + o, 0.03, PINK, 6)
	_gross.rohr(vl.lerp(vr, 0.6) + o, vl.lerp(vr, 0.55) + o + Vector3(0, -0.5, 0), 0.026, Color("#8a5a78"), 6)
	_pflanze(Vector3(4.1, 4.5, WAND + 0.7), 0.35)
	# Schuhe über dem Kabel
	_klein.kabel(Vector3(8.7, 4.3, WAND + 1.95), Vector3(12.6, 5.0, WAND + 0.2), 0.5, DUNKEL, 0.016)


## ---------- Bunker ----------

func _bunker() -> void:
	var w := _gross.zufall
	# Seitenwände und Rückseite des Erdgeschosses, damit es von Park und Lieferhof geschlossen wirkt
	for x: float in [-19.9, 19.9]:
		_gross.kasten(Vector3(x, 4.0, -24.6), Vector3(0.3, 8.0, 17.0), PUTZ)
	_gross.kasten(Vector3(0, 4.0, -33.0), Vector3(40, 8.0, 0.3), PUTZ)
	# Kern und unterer Überstand
	_gross.kasten(Vector3(0, (ABSATZ + DACH) / 2.0, -24.3), Vector3(40.6, DACH - ABSATZ, 17.6), BETON_DUNKEL)
	_block(_gross, _viereck(20.0, -15.9, -33.0, 7.75), _viereck(20.6, VORN, -33.2, 8.35), BETON_DUNKEL.darkened(0.1))
	# Schalbretter: Bänder aus einzelnen Betonplatten, jede etwas anders
	var y := 8.35
	var r := 0
	while y < DACH - 0.05:
		var h := minf(w.randf_range(0.5, 0.72), DACH - y)
		var x := -20.6
		while x < 20.55:
			var b := minf(w.randf_range(2.2, 4.4), 20.6 - x)
			var ton := BETON.lerp(Color("#625a6c"), w.randf()).darkened(w.randf_range(0.0, 0.14))
			_gross.kasten(Vector3(x + b / 2.0, y + h / 2.0, VORN - 0.05), Vector3(b - 0.03, h - 0.03, 0.3 + w.randf_range(0.0, 0.05)), ton)
			x += b
		for z in 5:
			for seite: float in [-1.0, 1.0]:
				_gross.kasten(Vector3(20.55 * seite, y + h / 2.0, -17.2 - z * 3.4), Vector3(0.3, h - 0.03, 3.36), BETON.darkened(w.randf_range(0.0, 0.18)))
		y += h
		r += 1
	var v := VORN + 0.16
	# Konsolen unter dem Überstand
	for i in 14:
		var x := -19.3 + i * 2.97
		_gross.kasten(Vector3(x, 7.82, -15.62), Vector3(0.42, 0.5, 0.75), BETON_DUNKEL.lightened(0.04), Basis(Vector3.RIGHT, 0.45))
	# Schießscharten, aus manchen kommt Licht
	var farben := [PINK, WARM, null, LILA, null, WARM, PINK]
	for i in 7:
		var x: float = [-17.6, -13.4, -8.8, -4.0, 11.6, 15.4, 18.7][i]
		_scharte(Vector2(x, 10.5 + (0.25 if i % 2 else 0.0)), farben[i], v)
	# Rost, Wasser, Moos, Risse, Flicken
	for i in 17:
		_laeufer(-19.8 + i * 2.45, 1.3, DACH - 0.1, 3.3, v + 0.02, [Color("#4a4550"), Color("#5a4038"), Color("#45504a")][i % 3], 5)
	for i in 9:
		_klein.rost(Vector2(w.randf_range(-19, 19), w.randf_range(8.8, 12.0)), Vector2(w.randf_range(0.2, 0.55), w.randf_range(0.15, 0.4)), v + 0.03)
	for i in 14:
		_klein.klecks(Vector2(w.randf_range(-20, 20), 8.5), Vector2(w.randf_range(0.4, 1.1), w.randf_range(0.1, 0.3)), v + 0.032, MOOS.darkened(0.2))
	_riss([Vector2(-10.6, 12.5), Vector2(-11.3, 11.2), Vector2(-10.4, 9.9), Vector2(-11.0, 8.5)], 0.08, v + 0.03)
	_riss([Vector2(-10.9, 10.6), Vector2(-12.2, 9.8)], 0.05, v + 0.03)
	_riss([Vector2(9.0, 8.5), Vector2(9.8, 10.0), Vector2(9.2, 11.4)], 0.06, v + 0.03)
	# Herausgebrochene Ecke mit Bewehrungseisen
	for p: Vector2 in [Vector2(-6.4, 11.9), Vector2(13.5, 9.0)]:
		_klein.klecks(p, Vector2(0.85, 0.55), v + 0.034, BETON.lightened(0.12), 11)
		_klein.klecks(p, Vector2(0.68, 0.42), v + 0.04, BETON_DUNKEL.darkened(0.25), 11)
		for i in 5:
			_gross.rohr(Vector3(p.x - 0.5 + i * 0.25, p.y - 0.4, v + 0.05), Vector3(p.x - 0.5 + i * 0.25 + w.randf_range(-0.1, 0.1), p.y + 0.4, v + w.randf_range(0.06, 0.3)), 0.018, Schriftzug.ROST, 4)
	for p: Array in [[Vector2(-15.5, 9.2), Vector2(1.9, 1.1), BLECH], [Vector2(7.9, 9.3), Vector2(1.5, 1.2), Color("#8a5a42")]]:
		_wellblech(_gross, Vector3(p[0].x - p[1].x / 2.0, p[0].y - p[1].y / 2.0, v + 0.06), Vector3(p[1].x, 0.12, 0), Vector3(-0.06, p[1].y, 0), p[2])
		for e: Vector2 in [Vector2(-0.45, -0.42), Vector2(0.45, -0.38), Vector2(0.42, 0.42), Vector2(-0.45, 0.4)]:
			_klein.klecks(p[0] + p[1] * e, Vector2(0.04, 0.04), v + 0.13, DUNKEL, 6)
	# Dachkante mit Lücken, Geländer, Gerümpel
	var x := -20.8
	while x < 20.6:
		var b := w.randf_range(1.2, 2.4)
		if w.randf() < 0.82:
			_gross.kasten(Vector3(minf(x + b / 2.0, 20.4), DACH + 0.14, VORN - 0.1), Vector3(b - 0.05, w.randf_range(0.3, 0.55), 0.7), BETON.darkened(w.randf_range(0.0, 0.16)), Basis(Vector3.BACK, w.randf_range(-0.02, 0.02)))
		else:
			_pflanze(Vector3(x + b / 2.0, DACH, VORN), 0.7)
		x += b
	for i in 9:
		var gx := -19.6 + i * 1.6
		var kipp := w.randf_range(-0.12, 0.12)
		_gross.rohr(Vector3(gx, DACH + 0.2, VORN - 0.2), Vector3(gx + kipp, DACH + 1.35, VORN - 0.2 + kipp), 0.028, Schriftzug.ROST, 4)
		if i < 8 and i != 4:
			_gross.rohr(Vector3(gx, DACH + 1.3, VORN - 0.2), Vector3(gx + 1.6, DACH + 1.22, VORN - 0.2), 0.024, Schriftzug.TIEFER_ROST, 4)
			_gross.rohr(Vector3(gx, DACH + 0.8, VORN - 0.2), Vector3(gx + 1.6, DACH + 0.76, VORN - 0.2), 0.02, Schriftzug.TIEFER_ROST, 4)
	# Ablufthaube, krumm an der Wand hochgeführt
	_gross.kasten(Vector3(17.1, 9.4, VORN + 0.42), Vector3(0.75, 1.6, 0.55), BLECH.darkened(0.15))
	_gross.kasten(Vector3(17.05, 11.3, VORN + 0.42), Vector3(0.7, 2.4, 0.5), BLECH, Basis(Vector3.BACK, 0.04))
	_gross.kasten(Vector3(17.0, 13.3, VORN + 0.38), Vector3(0.66, 1.9, 0.46), BLECH.lerp(Schriftzug.ROST, 0.4), Basis(Vector3.BACK, -0.06))
	_gross.kasten(Vector3(17.1, 14.35, VORN + 0.4), Vector3(1.1, 0.2, 0.9), Schriftzug.TIEFER_ROST, Basis(Vector3.BACK, 0.12))
	# Wassertank auf Stelzen
	var t := Vector3(14.6, DACH, -18.6)
	for e: Vector3 in [Vector3(-1.1, 0, -1.1), Vector3(1.1, 0, -1.1), Vector3(1.1, 0, 1.1), Vector3(-1.1, 0, 1.1)]:
		_gross.rohr(t + e * 1.15, t + e * 0.9 + Vector3(0, 1.5, 0), 0.08, HOLZ_DUNKEL, 4)
	for i in 4:
		_block(_gross, _ring(t + Vector3(0.05 * i, 1.4 + i * 0.6, 0), 1.45, 12), _ring(t + Vector3(0.05 * i, 1.96 + i * 0.6, 0), 1.45, 12), [HOLZ, HOLZ.darkened(0.15), HOLZ.lerp(Schriftzug.ROST, 0.3), HOLZ.darkened(0.08)][i])
	_block(_gross, _ring(t + Vector3(0.15, 3.78, 0), 1.65, 12), _ring(t + Vector3(0.3, 4.7, 0), 0.1, 12), Color("#7a4a34"))
	_schuessel(Vector3(-2.2, DACH + 1.7, -16.2), 0.85, Vector3(0.5, 0.5, 1))
	_schuessel(Vector3(-3.9, DACH + 1.2, -16.4), 0.55, Vector3(-0.6, 0.3, 1))
	_schuessel(Vector3(10.9, DACH + 1.1, -16.2), 0.6, Vector3(0.2, 0.9, 1))


## Umriss von oben im Uhrzeigersinn
func _viereck(halb: float, vorn: float, hinten: float, y: float) -> Array:
	return [Vector3(-halb, y, hinten), Vector3(halb, y, hinten), Vector3(halb, y, vorn), Vector3(-halb, y, vorn)]


func _ring(mitte: Vector3, r: float, n: int) -> Array:
	var p := []
	for i in n:
		p.append(mitte + Vector3(cos(TAU * i / n) * r, 0, sin(TAU * i / n) * r))
	return p


func _scharte(ort: Vector2, licht: Variant, z: float) -> void:
	_gross.kasten(Vector3(ort.x, ort.y + 0.42, z + 0.1), Vector3(2.5, 0.26, 0.42), BETON.darkened(0.1))
	_gross.kasten(Vector3(ort.x, ort.y - 0.4, z + 0.06), Vector3(2.3, 0.2, 0.3), BETON.darkened(0.05))
	for x: float in [-1.08, 1.08]:
		_gross.kasten(Vector3(ort.x + x, ort.y, z + 0.06), Vector3(0.26, 0.7, 0.3), BETON.darkened(0.12), Basis(Vector3.BACK, -0.12 * signf(x)))
	_klein.kasten(Vector3(ort.x, ort.y, z + 0.02), Vector3(2.0, 0.62, 0.06), DUNKEL)
	if licht != null:
		_hell.kasten(Vector3(ort.x, ort.y - 0.03, z + 0.05), Vector3(1.75, 0.2, 0.03), Color(licht).darkened(0.1))
	for i in 5:
		if i != 2:
			_klein.rohr(Vector3(ort.x - 0.72 + i * 0.36, ort.y - 0.3, z + 0.12), Vector3(ort.x - 0.72 + i * 0.36, ort.y + 0.3, z + 0.12), 0.024, Schriftzug.ROST, 4)
	_laeufer(ort.x, 1.9, ort.y - 0.5, 1.5, z + 0.025, Schriftzug.TIEFER_ROST, 5)


## ---------- Bretterhaus auf dem Dach ----------

## Steht schief auf dem Bunker, zwei ungleiche Fenster und ein Balkon sehen aus wie ein Gesicht
func _bretterhaus() -> void:
	var vor := [_gross, _klein, _hell]
	_gross = Schriftzug.new(41)
	_klein = Schriftzug.new(43)
	_hell = Schriftzug.new(47)
	var w := _gross.zufall
	var halb := 3.6
	var wand := 1.75
	var spitz := SPITZE - DACH
	_gross.kasten(Vector3(0, wand / 2.0, -4.0), Vector3(halb * 2.0, wand, 7.6), HOLZ_DUNKEL)
	var n := 26
	for i in n:
		var x := -halb + (i + 0.5) * halb * 2.0 / n
		var hoch := wand + (spitz - wand) * (1.0 - absf(x) / halb) - 0.12
		var ton := HOLZ.darkened(w.randf_range(0.0, 0.34)).lerp(Color("#6a5a6a"), w.randf_range(0.0, 0.4))
		if i in [4, 21]:
			# Fehlendes Brett, dahinter ist es dunkel
			_gross.kasten(Vector3(x, 0.5, 0.02), Vector3(halb * 2.0 / n - 0.03, 1.0, 0.07), ton)
			continue
		_gross.kasten(Vector3(x, hoch / 2.0 - w.randf_range(0.0, 0.16), 0.0), Vector3(halb * 2.0 / n - 0.025, hoch, 0.08), ton, Basis(Vector3.BACK, w.randf_range(-0.012, 0.012)))
	_block(_gross, [Vector3(-halb, wand, -7.8), Vector3(halb, wand, -7.8), Vector3(halb, wand, -0.1), Vector3(-halb, wand, -0.1)], [Vector3(-0.02, spitz - 0.1, -7.8), Vector3(0.02, spitz - 0.1, -7.8), Vector3(0.02, spitz - 0.1, -0.1), Vector3(-0.02, spitz - 0.1, -0.1)], HOLZ_DUNKEL.darkened(0.3))
	for y: float in [0.25, wand]:
		_gross.kasten(Vector3(0, y, 0.07), Vector3(halb * 2.0 + 0.1, 0.16, 0.08), HOLZ_DUNKEL, Basis(Vector3.BACK, w.randf_range(-0.01, 0.01)))
	# Dach aus Flicken: Blech, Rost, Holz
	var hang := Vector2(halb + 0.55, spitz - wand + 0.45)
	for seite: float in [-1.0, 1.0]:
		var unten := Vector3(seite * (halb + 0.55), wand - 0.42, 0)
		var oben := Vector3(0, spitz, 0)
		for i in 5:
			for j in 3:
				var a := unten.lerp(oben, j / 3.0)
				var b := unten.lerp(oben, (j + 1.12) / 3.0) if j < 2 else oben
				var z0 := 0.55 - i * 1.7
				var ton: Color = [BLECH.darkened(0.25), Color("#7a4a34"), Color("#59606c"), Color("#8a5a42"), Color("#4e5a58")][w.randi() % 5]
				var raus := Vector3(seite * hang.y, hang.x, 0).normalized() * (0.05 + j * 0.045)
				if i == 1 and j == 1 and seite < 0.0:
					# Loch im Dach, Licht scheint durch
					_hell.kasten((a + b) / 2.0 + Vector3(0.25, -0.2, z0 - 0.85), Vector3(0.6, 0.7, 0.7), WARM.darkened(0.3))
					continue
				if seite < 0.0:
					_wellblech(_gross, a + raus + Vector3(0, 0, z0 - 1.72), Vector3(0, 0, 1.72), b - a, ton, 0.05, 0.24)
				else:
					_wellblech(_gross, a + raus + Vector3(0, 0, z0), Vector3(0, 0, -1.72), b - a, ton, 0.05, 0.24)
		_brett(_gross, unten + Vector3(0, 0.02, 0.6), oben + Vector3(0, 0.02, 0.6), 0.26, HOLZ_DUNKEL.lightened(0.05), 0.08)
	_gross.kasten(Vector3(0, spitz + 0.08, -3.6), Vector3(0.36, 0.14, 8.4), Schriftzug.TIEFER_ROST)
	# Augen: ein großes und ein kleines Fenster, dazu Balkon mit offener Tür als Mund
	_fenster(Vector2(-1.35, 1.95), Vector2(1.15, 1.25), "licht", PINK, 0.05)
	_fenster(Vector2(1.3, 2.05), Vector2(0.8, 0.85), "licht", WARM, 0.05)
	_klein.kasten(Vector3(-0.1, 0.62, 0.07), Vector3(1.5, 0.95, 0.05), DUNKEL)
	_hell.kasten(Vector3(-0.1, 0.58, 0.09), Vector3(1.3, 0.75, 0.04), LILA.darkened(0.3))
	_gross.kasten(Vector3(-0.1, 0.06, 0.55), Vector3(2.7, 0.12, 1.1), HOLZ_DUNKEL, Basis(Vector3.BACK, 0.05))
	for i in 10:
		if i != 6:
			_gross.kasten(Vector3(-1.35 + i * 0.28, 0.42, 1.05), Vector3(0.07, 0.72, 0.05), HOLZ.darkened(w.randf_range(0.0, 0.3)), Basis(Vector3.BACK, w.randf_range(-0.14, 0.14)))
	_brett(_gross, Vector3(-1.5, 0.72, 1.06), Vector3(1.3, 0.88, 1.06), 0.1, HOLZ)
	# Rundes Dachfenster ganz oben
	_klein.klecks(Vector2(0.05, 3.5), Vector2(0.36, 0.36), 0.06, DUNKEL, 12)
	_hell.kasten(Vector3(0.05, 3.5, 0.06), Vector3(0.36, 0.36, 0.03), Color("#4fd0c0").darkened(0.2), Basis(Vector3.BACK, 0.785))
	# Krummer Schornstein in drei Knicken
	var k := Vector3(2.1, 2.4, -2.6)
	for i in 5:
		_gross.kasten(k + Vector3([0.0, 0.05, 0.2, 0.42, 0.5][i], i * 0.62, 0), Vector3(0.72, 0.66, 0.72), ZIEGEL.darkened(w.randf_range(0.05, 0.3)), Basis(Vector3.BACK, [0.0, -0.1, -0.22, -0.2, 0.05][i]))
	_gross.kasten(k + Vector3(0.5, 2.92, 0), Vector3(0.95, 0.14, 0.95), BETON_DUNKEL, Basis(Vector3.BACK, 0.12))
	for i in 2:
		_gross.rohr(k + Vector3(0.32 + i * 0.34, 2.9, 0), k + Vector3(0.34 + i * 0.4, 3.4 - i * 0.14, 0), 0.12, Color("#8a4b3a"), 6)
	# Verbogene Antenne
	_gross.rohr(Vector3(-0.3, spitz, -1.2), Vector3(-0.55, spitz + 1.7, -1.2), 0.03, Schriftzug.STAHL, 4)
	for i in 5:
		_gross.rohr(Vector3(-0.95 + i * 0.02, spitz + 0.75 + i * 0.2, -1.2), Vector3(0.0 - i * 0.09, spitz + 0.95 + i * 0.16, -1.2), 0.016, Schriftzug.STAHL, 4)
	# Verschläge links und rechts angeflickt
	_gross.kasten(Vector3(-5.2, 0.8, -2.2), Vector3(3.2, 1.6, 3.6), HOLZ_DUNKEL)
	_wellblech(_gross, Vector3(-6.8, 0, -0.36), Vector3(3.2, 0, 0), Vector3(0, 1.62, 0), BLECH.darkened(0.1))
	_wellblech(_gross, Vector3(-7.0, 1.45, 0.1), Vector3(3.6, 0.6, 0), Vector3(0, 0.25, -4.2), Color("#7a4a34"))
	_fenster(Vector2(-5.5, 0.85), Vector2(0.9, 0.7), "bretter", WARM, -0.3)
	_gross.kasten(Vector3(4.7, 0.65, -2.0), Vector3(2.2, 1.3, 3.0), HOLZ.darkened(0.35))
	_wellblech(_gross, Vector3(3.5, 1.55, -0.3), Vector3(2.5, -0.4, 0), Vector3(0, 0.2, -3.4), Color("#59606c"))
	var schief := Node3D.new()
	schief.name = "Bretterhaus"
	schief.position = Vector3(5.2, DACH - 0.1, -16.4)
	schief.rotation_degrees = Vector3(0, 4.0, 3.2)
	for s: Array in [[_gross, "Farbe", true], [_klein, "Farbe", false], [_hell, "Leuchten", false]]:
		schief.add_child(s[0].knoten(s[1], s[2]))
	add_child(schief)
	_gross = vor[0]
	_klein = vor[1]
	_hell = vor[2]


## ---------- Turm und Anbau ----------

func _turm() -> void:
	var w := _gross.zufall
	var m := Vector3(-25.6, 0, -10.4)
	for i in 14:
		var r := 5.5 - i * 0.045 + (0.4 if i in [9, 10] else 0.0)
		var versatz := Vector3(w.randf_range(-0.06, 0.06), i * 0.95, w.randf_range(-0.06, 0.06))
		_block(_gross, _ring(m + versatz, r, 14), _ring(m + versatz + Vector3(0, 0.92, 0), r - 0.03, 14), BETON.darkened(w.randf_range(0.04, 0.22)))
	# Flache Kuppel mit Moos, Luke und Mast
	var y := 13.3
	var vorher := _ring(m + Vector3(0, y, 0), 5.7, 14)
	for i in 5:
		var a := (i + 1) / 5.0 * PI / 2.0
		var ring := _ring(m + Vector3(0, y + sin(a) * 2.9, 0), maxf(cos(a) * 5.6, 0.7), 14)
		_block(_gross, vorher, ring, BETON.darkened(0.15).lerp(MOOS, [0.0, 0.1, 0.35, 0.5, 0.2][i]), i == 4)
		vorher = ring
	_block(_gross, _ring(m + Vector3(0, y + 2.8, 0), 0.75, 8), _ring(m + Vector3(0, y + 3.5, 0), 0.65, 8), Schriftzug.TIEFER_ROST)
	_gross.rohr(m + Vector3(1.6, y + 2.4, 0.6), m + Vector3(2.0, y + 6.0, 0.6), 0.05, Schriftzug.STAHL, 5)
	_hell.kasten(m + Vector3(2.0, y + 6.05, 0.6), Vector3(0.2, 0.2, 0.2), Color("#ff3030"))
	# Scharten rundum zum Platz hin
	for i in 6:
		var richtung := deg_to_rad(-35.0 + i * 30.0)
		var b := Basis(Vector3.UP, richtung)
		for etage: float in [7.6, 11.0]:
			var ort := m + b * Vector3(0, etage, 5.25)
			_gross.kasten(ort + b * Vector3(0, 0.4, 0.18), Vector3(1.8, 0.24, 0.6), BETON.lightened(0.04), b)
			_gross.kasten(ort + b * Vector3(0, -0.36, 0.12), Vector3(1.7, 0.2, 0.45), BETON.darkened(0.1), b)
			_gross.kasten(ort + b * Vector3(0, 0.0, 0.05), Vector3(1.5, 0.56, 0.3), DUNKEL, b)
			if (i + int(etage)) % 3 != 0:
				_hell.kasten(ort + b * Vector3(0, -0.04, 0.2), Vector3(1.25, 0.16, 0.04), [WARM, PINK][i % 2].darkened(0.15), b)
	# Kabel hinüber zum Bunker
	for i in 3:
		_klein.kabel(m + Vector3(5.0, 13.0 - i * 0.2, 1.0 + i * 0.4), Vector3(-19.8, DACH + 0.9 - i * 0.2, VORN - 0.6), 0.5 + i * 0.2, DUNKEL, 0.025)


func _anbau() -> void:
	var w := _gross.zufall
	var vorn := -16.45
	_gross.kasten(Vector3(27.2, 5.0, vorn - 7.0), Vector3(13.0, 10.0, 13.9), BLECH.darkened(0.55))
	# Blechplatten in zwei Reihen, einige fehlen
	for i in 8:
		for j in 2:
			var x := 20.75 + i * 1.62
			if i == 5 and j == 1:
				_hell.kasten(Vector3(x + 0.8, 8.2, vorn - 0.02), Vector3(1.1, 1.6, 0.06), WARM.darkened(0.45))
				continue
			var ton: Color = [BLECH.darkened(0.2), Color("#6a5a58"), Color("#7a4a34"), Color("#5c6670")][w.randi() % 4]
			var kipp := w.randf_range(-0.03, 0.03)
			_wellblech(_gross, Vector3(x, j * 4.9 + w.randf_range(-0.1, 0.1), vorn + 0.02 + j * 0.05), Vector3(1.66, kipp, 0), Vector3(-kipp, 5.0, 0), ton, 0.06, 0.2)
	for i in 3:
		_fenster(Vector2(22.4 + i * 3.9, 8.6), Vector2(1.5, 1.0), ["scherben", "bretter", "licht"][i], LILA, vorn + 0.12)
	# Pultdach, vorn hoch und durchgebogen
	for i in 5:
		var x := 20.2 + i * 2.8
		var y: float = [11.0, 10.75, 10.5, 10.6, 10.9][i]
		var y2: float = [10.75, 10.5, 10.6, 10.9, 11.1][i]
		_wellblech(_gross, Vector3(x, y, vorn + 0.6), Vector3(2.85, y2 - y, 0), Vector3(0, -1.6, -14.4), [Color("#7a4a34"), Color("#59606c"), Color("#8a5a42"), BLECH.darkened(0.3), Color("#7a4a34")][i], 0.07, 0.28)
		_gross.kasten(Vector3(x + 1.4, (y + y2) / 2.0 - 0.2, vorn + 0.5), Vector3(2.85, 0.22, 0.12), Schriftzug.TIEFER_ROST, Basis(Vector3.BACK, atan2(y2 - y, 2.8)))
	_gross.rohr(Vector3(30.8, 9.0, vorn - 2.0), Vector3(31.2, 14.6, vorn - 2.0), 0.35, Color("#7a4a34"), 8)
	_gross.rohr(Vector3(31.2, 14.7, vorn - 2.0), Vector3(31.2, 14.95, vorn - 2.0), 0.55, Schriftzug.TIEFER_ROST, 8)
