class_name Kulisse
extends Schriftzug
## Baukasten für dichte Räume: Fasen, Walzen, Dielen, Mauerwerk, Lichterketten, Plakate, Boxen und Kleinkram.
## Alles landet in höchstens drei Netzen: matt, leuchtend und Glas. Das kostet drei Zeichenaufrufe, egal wie voll es wird.
## Jede Fläche weicht um ein paar Prozent in der Helligkeit ab, dadurch wirken auch ebene Stellen facettiert.
##
## stelle() legt fest, wo gebaut wird: x nach rechts, y nach oben, z in den Raum hinein.

enum { STANDARD, METALL, LACK, LEDER, STOFF, HAUT, HOLZ, GLAS, NASS, GUMMI, HAAR, PUTZ }

## Lage aller folgenden Teile
var lage := Transform3D.IDENTITY
## Wohin die folgenden Flächen kommen: matt, hell oder glas
var stoff := "matt"
## Stoffklasse der folgenden Flächen (shader/stoffe.gdshaderinc). -1: aus der Farbe geraten, braune Töne sind Holz.
var belag := -1
## So stark schwankt die Helligkeit je Fläche
var streuung := 0.045
var _teile := {}

static var _fertig := {}


func _init(saat := 1) -> void:
	super(saat)
	for s: String in ["matt", "hell", "glas"]:
		_teile[s] = [PackedVector3Array(), PackedVector3Array(), PackedColorArray(), PackedVector2Array()]


static func leeren() -> void:
	_fertig.clear()


## Einmal je Programmlauf bauen, danach nur noch hinstellen. macht bekommt die leere Kulisse.
static func hole(name_: String, saat: int, macht: Callable) -> Dictionary:
	if not _fertig.has(name_):
		var k := Kulisse.new(saat)
		macht.call(k)
		_fertig[name_] = k.netze()
	return _fertig[name_]


## Netze unter einen Knoten hängen. schatten: wirft das Matte Schatten?
static func haenge_an(wurzel: Node, netze_: Dictionary, schatten := false, weite := 0.0) -> Array[MeshInstance3D]:
	var liste: Array[MeshInstance3D] = []
	for s: String in netze_:
		var m := MeshInstance3D.new()
		m.mesh = netze_[s]
		m.material_override = Materialien.hole({"matt": "Kulisse", "hell": "Leuchten", "glas": "Glas"}[s])
		if s != "matt" or not schatten:
			m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if weite > 0.0:
			m.visibility_range_end = weite
		wurzel.add_child(m)
		liste.append(m)
	return liste


func netze() -> Dictionary:
	var d := {}
	for s: String in _teile:
		if not _teile[s][0].is_empty():
			var a := []
			a.resize(Mesh.ARRAY_MAX)
			a[Mesh.ARRAY_VERTEX] = _teile[s][0]
			a[Mesh.ARRAY_NORMAL] = _teile[s][1]
			a[Mesh.ARRAY_COLOR] = _teile[s][2]
			a[Mesh.ARRAY_TEX_UV] = _teile[s][3]
			var m := ArrayMesh.new()
			m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
			d[s] = m
	return d


func stelle(ort: Vector3, dreh := 0.0, kipp := 0.0, roll := 0.0) -> Kulisse:
	lage = Transform3D(Basis.from_euler(Vector3(deg_to_rad(kipp), deg_to_rad(dreh), deg_to_rad(roll))), ort)
	return self


func dreieck(a: Vector3, b: Vector3, c: Vector3, ton: Color) -> void:
	var p := lage * a
	var q := lage * b
	var r := lage * c
	var n := (r - p).cross(q - p).normalized()
	var f := ton.srgb_to_linear()
	var t: Array = _teile[stoff]
	t[0].append_array(PackedVector3Array([p, q, r]))
	t[1].append_array(PackedVector3Array([n, n, n]))
	t[2].append_array(PackedColorArray([f, f, f]))
	var u := Vector2(1.0, 3.0 + (belag if belag >= 0 else rate(ton)))
	t[3].append_array(PackedVector2Array([u, u, u]))


## Baut mit fester Stoffklasse, danach gilt wieder die alte
func aus(klasse: int, macht: Callable) -> void:
	var war := belag
	belag = klasse
	macht.call()
	belag = war


## Setzt die Stoffklasse, wenn der Aufrufer keine gewählt hat, und gibt die alte zurück
func _nimm(klasse: int) -> int:
	var war := belag
	if belag < 0:
		belag = klasse
	return war


## Rohre sind Metall, bunte Kabel und Zigaretten nicht
func rohr(a: Vector3, b: Vector3, radius: float, ton: Color, ecken := 6) -> void:
	var war := _nimm(METALL if ton.s < 0.35 and ton.v < 0.8 and radius > 0.006 else rate(ton))
	super(a, b, radius, ton, ecken)
	belag = war


## Braune Töne sind Holz, blasse graue Metall, alles andere bleibt neutral
static func rate(ton: Color) -> int:
	if ton.h > 0.02 and ton.h < 0.125 and ton.s > 0.3 and ton.s < 0.82 and ton.v > 0.08 and ton.v < 0.68:
		return HOLZ
	return STANDARD


func viereck(a: Vector3, b: Vector3, c: Vector3, d: Vector3, ton: Color) -> void:
	var t := schwanke(ton)
	dreieck(a, b, c, t)
	dreieck(a, c, d, t)


func schwanke(ton: Color, um := -1.0) -> Color:
	var w := zufall.randf_range(-1.0, 1.0) * (streuung if um < 0.0 else um)
	return ton.lightened(w) if w > 0.0 else ton.darkened(-w)


# --- Grundkörper ----------------------------------------------------------

## Kasten auf seiner Unterseite, wahlweise mit abgeschrägten Kanten und um y gedreht
func quader(unten: Vector3, g: Vector3, ton: Color, fase := 0.0, dreh := 0.0) -> void:
	var b := Basis(Vector3.UP, deg_to_rad(dreh))
	if fase <= 0.0:
		kasten(unten + Vector3.UP * g.y / 2.0, g, ton, b)
		return
	var f := minf(fase, minf(g.x, minf(g.y, g.z)) * 0.45)
	var ringe := [[0.0, 0.0], [g.y - f, 0.0], [g.y, f]]
	_ringe(unten, b, ringe.map(func(r: Array) -> Array: return _achteck(g.x / 2.0 - r[1], g.z / 2.0 - r[1], f, r[0])), ton)


func _achteck(x: float, z: float, f: float, y: float) -> Array:
	return [Vector3(-x + f, y, -z), Vector3(x - f, y, -z), Vector3(x, y, -z + f), Vector3(x, y, z - f), Vector3(x - f, y, z), Vector3(-x + f, y, z), Vector3(-x, y, z - f), Vector3(-x, y, -z + f)]


func _ring_punkte(r: float, y: float, ecken: int) -> Array:
	return range(ecken).map(func(i: int) -> Vector3: return Vector3(cos(TAU * (i + 0.5) / ecken) * r, y, sin(TAU * (i + 0.5) / ecken) * r))


## Verbindet gleich lange Ringe von unten nach oben und schließt oben und unten
func _ringe(ort: Vector3, b: Basis, ringe: Array, ton: Color, zu := true) -> void:
	var n: int = ringe[0].size()
	for i in ringe.size() - 1:
		for j in n:
			var k := (j + 1) % n
			viereck(ort + b * ringe[i][k], ort + b * ringe[i + 1][k], ort + b * ringe[i + 1][j], ort + b * ringe[i][j], ton.lightened(0.1) if i == ringe.size() - 2 and i > 0 else ton)
	if not zu:
		return
	var o: Array = ringe[-1]
	var u: Array = ringe[0]
	var oben := schwanke(ton.lightened(0.1))
	for j in range(1, n - 1):
		dreieck(ort + b * o[0], ort + b * o[j], ort + b * o[j + 1], oben)
		dreieck(ort + b * u[0], ort + b * u[j + 1], ort + b * u[j], ton.darkened(0.25))


## Walze oder Kegelstumpf. profil: Liste aus [Höhe, Radius] von unten nach oben.
func drehteil(unten: Vector3, profil: Array, ton: Color, ecken := 8, b := Basis.IDENTITY) -> void:
	var ringe := []
	for p: Array in profil:
		var r := []
		for i in ecken:
			var w := TAU * (i + 0.5) / ecken
			r.append(Vector3(cos(w) * p[1], p[0], sin(w) * p[1]))
		ringe.append(r)
	_ringe(unten, b, ringe, ton)


func walze(unten: Vector3, radius: float, hoch: float, ton: Color, ecken := 8, oben := -1.0) -> void:
	drehteil(unten, [[0.0, radius], [hoch, radius if oben < 0.0 else oben]], ton, ecken)


func kugel(mitte: Vector3, r: float, ton: Color, ecken := 6) -> void:
	drehteil(mitte, [[-r, r * 0.25], [-r * 0.6, r * 0.8], [0.0, r], [r * 0.6, r * 0.8], [r, r * 0.25]], ton, ecken)


## Rechteck in der Ebene z nach vorn, Maße um die Mitte
func feld(mitte: Vector2, g: Vector2, z: float, ton: Color, dreh := 0.0) -> void:
	var w := Transform2D(deg_to_rad(dreh), mitte)
	var h := g / 2.0
	var e := [w * Vector2(-h.x, -h.y), w * Vector2(-h.x, h.y), w * Vector2(h.x, h.y), w * Vector2(h.x, -h.y)]
	viereck(Vector3(e[0].x, e[0].y, z), Vector3(e[1].x, e[1].y, z), Vector3(e[2].x, e[2].y, z), Vector3(e[3].x, e[3].y, z), ton)


## Fläche auf dem Boden
func matte(mitte: Vector3, g: Vector2, ton: Color, dreh := 0.0) -> void:
	var b := Basis(Vector3.UP, deg_to_rad(dreh))
	var h := g / 2.0
	viereck(mitte + b * Vector3(-h.x, 0, h.y), mitte + b * Vector3(-h.x, 0, -h.y), mitte + b * Vector3(h.x, 0, -h.y), mitte + b * Vector3(h.x, 0, h.y), ton)


## Eckige Lache auf dem Boden
func lache(mitte: Vector3, r: float, ton: Color, ecken := 9) -> void:
	var alt_belag := _nimm(NASS)
	var rand := []
	for i in ecken:
		rand.append(mitte + Vector3(cos(TAU * i / ecken), 0, sin(TAU * i / ecken)) * r * zufall.randf_range(0.6, 1.15))
	for i in ecken:
		dreieck(mitte, rand[i], rand[(i + 1) % ecken], ton)
	belag = alt_belag


# --- Flächen ---------------------------------------------------------------

## Dielen in x-Richtung, flaeche in x und z. Fugen entstehen durch den dunklen Grund darunter.
func dielen(flaeche: Rect2, y: float, ton: Color, breite := 0.28, lang := 2.6) -> void:
	var alt_belag := _nimm(HOLZ)
	matte(Vector3(flaeche.get_center().x, y - 0.012, flaeche.get_center().y), flaeche.size, ton.darkened(0.6))
	var z := flaeche.position.y
	var reihe := 0
	while z < flaeche.end.y - 0.02:
		var b := minf(breite, flaeche.end.y - z)
		var x := flaeche.position.x - (0.0 if reihe % 2 == 0 else lang * 0.5) - zufall.randf() * 0.3
		while x < flaeche.end.x:
			var e := x + lang * zufall.randf_range(0.8, 1.15)
			var a := maxf(x, flaeche.position.x)
			var c := minf(e, flaeche.end.x)
			if c - a > 0.05:
				var t := schwanke(ton, 0.13)
				matte(Vector3((a + c) / 2.0, y + zufall.randf_range(-0.002, 0.003), z + b / 2.0), Vector2(c - a - 0.018, b - 0.018), t)
			x = e
		z += breite
		reihe += 1
	belag = alt_belag


## Quadratische Platten mit Fugen. fehlt: Anteil fehlender, zweit: zweite Farbe im Schachbrett
func fliesen(flaeche: Rect2, y: float, ton: Color, mass := 0.5, zweit := Color(0, 0, 0, 0), fehlt := 0.0) -> void:
	var alt_belag := _nimm(LACK)
	matte(Vector3(flaeche.get_center().x, y - 0.012, flaeche.get_center().y), flaeche.size, ton.darkened(0.5))
	for i in ceili(flaeche.size.x / mass):
		for j in ceili(flaeche.size.y / mass):
			if zufall.randf() < fehlt:
				continue
			var a := flaeche.position + Vector2(i, j) * mass
			var e := (a + Vector2.ONE * mass).min(flaeche.end)
			var t := zweit if zweit.a > 0.0 and (i + j) % 2 else ton
			matte(Vector3((a.x + e.x) / 2.0, y, (a.y + e.y) / 2.0), e - a - Vector2.ONE * 0.02, schwanke(t, 0.08))
	belag = alt_belag


## Wandfliesen in der Ebene z = 0, von links unten a bis rechts oben e
func wandfliesen(a: Vector2, e: Vector2, ton: Color, mass := 0.25, fehlt := 0.03) -> void:
	var alt_belag := _nimm(LACK)
	feld((a + e) / 2.0, e - a, 0.004, ton.darkened(0.45))
	for i in ceili((e.x - a.x) / mass):
		for j in ceili((e.y - a.y) / mass):
			if zufall.randf() < fehlt:
				continue
			var p := a + Vector2(i, j) * mass
			var q := (p + Vector2.ONE * mass).min(e)
			feld((p + q) / 2.0, q - p - Vector2.ONE * 0.014, 0.014, schwanke(ton, 0.07))
	belag = alt_belag


## Mauerwerk als einzelne, leicht versetzte Steine in der Ebene z = 0. dicht: Anteil der gezeichneten Steine.
func mauer(a: Vector2, e: Vector2, ton: Color, stein := Vector2(0.42, 0.16), dicht := 1.0) -> void:
	var alt_belag := _nimm(PUTZ)
	var y := a.y
	var reihe := 0
	while y < e.y - 0.03:
		var x := a.x - (stein.x * 0.5 if reihe % 2 else 0.0)
		while x < e.x:
			var l := maxf(x, a.x)
			var r := minf(x + stein.x, e.x)
			if r - l > 0.06 and zufall.randf() < dicht:
				var d := zufall.randf_range(0.012, 0.04)
				_stein(Vector2(l, y), Vector2(r, minf(y + stein.y, e.y)), d, schwanke(ton, 0.12))
			x += stein.x
		y += stein.y
		reihe += 1
	belag = alt_belag


func _stein(a: Vector2, e: Vector2, d: float, ton: Color) -> void:
	var f := 0.012
	var i := a + Vector2.ONE * f * 1.6
	var o := e - Vector2.ONE * f * 1.6
	var vorn := [Vector3(i.x, i.y, d), Vector3(i.x, o.y, d), Vector3(o.x, o.y, d), Vector3(o.x, i.y, d)]
	var h := [Vector3(a.x + f, a.y + f, 0), Vector3(a.x + f, e.y - f, 0), Vector3(e.x - f, e.y - f, 0), Vector3(e.x - f, a.y + f, 0)]
	viereck(vorn[0], vorn[1], vorn[2], vorn[3], ton)
	viereck(h[1], h[2], vorn[2], vorn[1], ton.lightened(0.14))
	viereck(h[0], vorn[0], vorn[3], h[3], ton.darkened(0.3))


## Holzverkleidung in der Ebene z = 0: senkrechte Bretter, Sockel und Abschlussleiste
func taefelung(a: float, e: float, hoch: float, ton: Color, breite := 0.32) -> void:
	var alt_belag := _nimm(HOLZ)
	var x := a
	while x < e - 0.02:
		var b := minf(breite, e - x)
		quader(Vector3(x + b / 2.0, 0.0, 0.015), Vector3(b - 0.02, hoch, 0.03 + zufall.randf() * 0.012), schwanke(ton, 0.1))
		x += breite
	quader(Vector3((a + e) / 2.0, 0.0, 0.04), Vector3(e - a, 0.16, 0.05), ton.darkened(0.3))
	quader(Vector3((a + e) / 2.0, hoch, 0.05), Vector3(e - a, 0.07, 0.10), ton.lightened(0.12))
	belag = alt_belag


## Unregelmäßig zerfallener Putz in der Ebene z = 0
func putzstelle(ort: Vector2, g: Vector2, putz: Color, stein: Color) -> void:
	var alt_belag := _nimm(PUTZ)
	klecks(ort, g * 1.1, 0.006, putz.lightened(0.16), 11)
	klecks(ort, g, 0.008, stein.darkened(0.45), 11)
	mauer(ort - g * 0.62, ort + g * 0.62, stein, Vector2(0.26, 0.1), 0.85)
	belag = alt_belag


# --- Licht -----------------------------------------------------------------

## Durchhängende Kette mit bunten Birnen
func lichterkette(a: Vector3, b: Vector3, haengt: float, toene: Array, abstand := 0.42) -> void:
	var n := maxi(2, roundi(a.distance_to(b) / abstand))
	var vorher := a
	for i in range(1, n + 1):
		var t := float(i) / n
		var p := a.lerp(b, t) + Vector3.DOWN * haengt * 4.0 * t * (1.0 - t)
		rohr(vorher, p, 0.009, Color("#1a1420"), 3)
		if i < n:
			walze(p + Vector3.DOWN * 0.06, 0.018, 0.06, Color("#2a2230"), 5)
			var war := stoff
			stoff = "hell"
			drehteil(p + Vector3.DOWN * 0.15, [[0.0, 0.012], [0.03, 0.036], [0.06, 0.036], [0.095, 0.014]], toene[i % toene.size()], 6)
			stoff = war
		vorher = p


## Neonröhre aus Punkten in der Ebene z
func neon(punkte: Array, z: float, ton: Color, dick := 0.022) -> void:
	for i in punkte.size() - 1:
		var a := Vector3(punkte[i].x, punkte[i].y, z)
		var b := Vector3(punkte[i + 1].x, punkte[i + 1].y, z)
		stoff = "hell"
		rohr(a, b, dick, ton, 6)
		stoff = "matt"
		if i % 2 == 0:
			quader(Vector3(a.x, a.y - 0.02, z / 2.0), Vector3(0.03, 0.04, z), Color("#2a2430"))


## Scheinwerfer an der Decke, der auf ein Ziel zeigt
func scheinwerfer(ort: Vector3, ziel: Vector3, ton: Color, gross := 1.0) -> void:
	var alt_belag := _nimm(METALL)
	var war := lage
	var d := (ziel - ort).normalized()
	quader(ort + Vector3(0, 0.12, 0) * gross, Vector3(0.05, 0.22, 0.05) * gross, Color("#22202a"))
	lage = war * Transform3D(Basis.looking_at(-d, Vector3.UP if absf(d.y) < 0.95 else Vector3.RIGHT), ort) * Transform3D(Basis(Vector3.RIGHT, PI / 2.0), Vector3.ZERO)
	drehteil(Vector3(0, -0.2, 0) * gross, [[0.0, 0.07 * gross], [0.06 * gross, 0.11 * gross], [0.3 * gross, 0.12 * gross], [0.34 * gross, 0.15 * gross]], Color("#33303c"), 8)
	for s: float in [-1.0, 1.0]:
		quader(Vector3(0.17 * s * gross, 0.12 * gross, 0), Vector3(0.012, 0.24, 0.16) * gross, Color("#2a2832"))
	stoff = "hell"
	drehteil(Vector3(0, 0.135, 0) * gross, [[0.0, 0.115 * gross], [0.012 * gross, 0.115 * gross]], ton, 8)
	stoff = "matt"
	lage = war
	belag = alt_belag


# --- Einrichtung ------------------------------------------------------------

## Lautsprecherbox mit Membranen, vorn ist +z
func box(unten: Vector3, g: Vector3, ton: Color, ring: Color, toener := 2) -> void:
	var alt_belag := _nimm(GUMMI)
	quader(unten, g, ton, 0.03)
	var war := lage
	var h := g.y / toener
	for i in toener:
		var r := minf(g.x, h) * 0.40
		lage = war * Transform3D(Basis(Vector3.RIGHT, PI / 2.0), unten + Vector3(0, h * (i + 0.5), g.z / 2.0 - 0.02))
		drehteil(Vector3.ZERO, [[0.0, r * 1.05], [0.035, r * 1.05], [0.045, r * 0.9]], ton.lightened(0.18), 12)
		drehteil(Vector3(0, 0.046, 0), [[0.0, r * 0.84], [0.004, r * 0.80]], ton.darkened(0.45), 12)
		drehteil(Vector3(0, 0.05, 0), [[0.0, r * 0.34], [0.03, r * 0.22]], ton.lightened(0.1), 8)
		stoff = "hell"
		_ring(Vector3(0, 0.054, 0), r * 0.88, r * 0.95, ring, 16)
		stoff = "matt"
	lage = war
	belag = alt_belag


func _ring(mitte: Vector3, innen: float, aussen: float, ton: Color, ecken := 12) -> void:
	for i in ecken:
		var a := Vector3(cos(TAU * i / ecken), 0, sin(TAU * i / ecken))
		var b := Vector3(cos(TAU * (i + 1) / ecken), 0, sin(TAU * (i + 1) / ecken))
		viereck(mitte + a * innen, mitte + a * aussen, mitte + b * aussen, mitte + b * innen, ton)


## Traverse aus vier Rohren mit Streben
func traverse(a: Vector3, b: Vector3, mass := 0.28, ton := Color("#7b8290")) -> void:
	var alt_belag := _nimm(METALL)
	var d := (b - a).normalized()
	var u := d.cross(Vector3.UP if absf(d.y) < 0.9 else Vector3.RIGHT).normalized() * mass / 2.0
	var v := d.cross(u)
	var ecken := [u + v, u - v, -u - v, -u + v]
	for e: Vector3 in ecken:
		rohr(a + e, b + e, 0.022, ton, 5)
	var n := maxi(1, roundi(a.distance_to(b) / (mass * 1.5)))
	for i in n:
		var p := a.lerp(b, float(i) / n)
		var q := a.lerp(b, float(i + 1) / n)
		for j in 4:
			rohr((p if i % 2 else q) + ecken[j], (q if i % 2 else p) + ecken[(j + 1) % 4], 0.011, ton.darkened(0.15), 3)
	belag = alt_belag


## Plakat in der Ebene z = 0: vergilbtes Blatt mit Motiv. motiv: 0 Faust, 1 Flasche, 2 Stern, 3 Platte, 4 Gesicht, 5 Blitz
func plakat(ort: Vector2, g: Vector2, grund: Color, bild: Color, motiv := 0, dreh := 0.0) -> void:
	var alt_belag := _nimm(PUTZ)
	var war := lage
	lage = war * Transform3D(Basis(Vector3.BACK, deg_to_rad(dreh)), Vector3(ort.x, ort.y, 0.0))
	feld(Vector2.ZERO, g + Vector2(0.05, 0.05), 0.012, grund.lightened(0.45))
	feld(Vector2.ZERO, g, 0.016, grund)
	var s := minf(g.x, g.y) * 0.36
	match motiv % 6:
		0:
			for i in 4:
				feld(Vector2(-s * 0.6 + i * s * 0.4, s * 0.3), Vector2(s * 0.34, s * 0.7), 0.02, bild)
			feld(Vector2(0, -s * 0.35), Vector2(s * 1.55, s * 0.7), 0.021, bild)
			feld(Vector2(-s * 0.2, -s * 0.05), Vector2(s * 1.1, s * 0.3), 0.023, bild.lightened(0.2), -8)
		1:
			vieleck(PackedVector2Array([Vector2(-s * 0.4, -s), Vector2(s * 0.4, -s), Vector2(s * 0.4, s * 0.2), Vector2(s * 0.14, s * 0.6), Vector2(s * 0.14, s * 1.15), Vector2(-s * 0.14, s * 1.15), Vector2(-s * 0.14, s * 0.6), Vector2(-s * 0.4, s * 0.2)]), 0.02, bild)
			feld(Vector2(0, -s * 0.35), Vector2(s * 0.8, s * 0.6), 0.022, grund.lightened(0.5))
		2:
			var stern := PackedVector2Array()
			for i in 10:
				stern.append(Vector2.from_angle(TAU * i / 10.0 + PI / 2.0) * s * (1.1 if i % 2 == 0 else 0.45))
			vieleck(stern, 0.02, bild)
		3:
			for r: Array in [[1.05, bild.darkened(0.7)], [0.42, bild], [0.1, grund]]:
				var k := PackedVector2Array()
				for i in 14:
					k.append(Vector2.from_angle(TAU * i / 14.0) * s * r[0])
				vieleck(k, 0.022 - r[0] * 0.002, r[1])
		4:
			vieleck(PackedVector2Array([Vector2(-s * 0.7, -s), Vector2(s * 0.7, -s), Vector2(s * 0.8, s * 0.7), Vector2(s * 0.3, s), Vector2(-s * 0.4, s * 0.95), Vector2(-s * 0.8, s * 0.6)]), 0.02, bild)
			for x: float in [-0.35, 0.35]:
				feld(Vector2(x * s, s * 0.25), Vector2(s * 0.36, s * 0.3), 0.022, Color("#f2e9e4"))
				feld(Vector2(x * s, s * 0.22), Vector2(s * 0.13, s * 0.16), 0.024, Color("#1a1020"))
			feld(Vector2(0, -s * 0.5), Vector2(s * 0.9, s * 0.26), 0.022, Color("#3a0d12"))
		5:
			vieleck(PackedVector2Array([Vector2(-s * 0.1, s * 1.1), Vector2(s * 0.6, s * 1.1), Vector2(s * 0.15, s * 0.2), Vector2(s * 0.65, s * 0.2), Vector2(-s * 0.45, -s * 1.2), Vector2(-s * 0.05, -s * 0.15), Vector2(-s * 0.55, -s * 0.15)]), 0.02, bild)
	for i in 3:
		feld(Vector2(0, -g.y * 0.36 - i * g.y * 0.05), Vector2(g.x * (0.72 - i * 0.17), g.y * 0.025), 0.02, bild.lightened(0.3))
	lage = war
	belag = alt_belag


## Bilderrahmen in der Ebene z = 0
func rahmen(ort: Vector2, g: Vector2, holz: Color, innen: Color, dreh := 0.0) -> void:
	var alt_belag := _nimm(HOLZ)
	var war := lage
	lage = war * Transform3D(Basis(Vector3.BACK, deg_to_rad(dreh)), Vector3(ort.x, ort.y, 0.0))
	feld(Vector2.ZERO, g, 0.012, innen)
	for s: float in [-1.0, 1.0]:
		kasten(Vector3(0, s * g.y / 2.0, 0.025), Vector3(g.x + 0.09, 0.05, 0.045), holz)
		kasten(Vector3(s * g.x / 2.0, 0, 0.025), Vector3(0.05, g.y, 0.045), holz.darkened(0.12))
	lage = war
	belag = alt_belag


## Topfpflanze mit fallenden Blättern
func pflanze(unten: Vector3, gross: float, topf := Color("#7a4c38"), blatt := Color("#4c6a34")) -> void:
	var alt_belag := _nimm(STANDARD)
	drehteil(unten, [[0.0, 0.13 * gross], [0.24 * gross, 0.18 * gross], [0.28 * gross, 0.2 * gross]], topf, 7)
	for i in 11:
		var w := TAU * i / 11.0 + zufall.randf() * 0.4
		var r := Vector3(cos(w), 0, sin(w))
		var q := Vector3(-sin(w), 0, cos(w)) * 0.055 * gross
		var hoch := zufall.randf_range(0.5, 1.0) * gross
		var a := unten + Vector3.UP * 0.26 * gross
		var m := a + r * 0.24 * gross + Vector3.UP * hoch
		var e := a + r * zufall.randf_range(0.5, 0.7) * gross + Vector3.UP * hoch * 0.55
		var t := schwanke(blatt, 0.16)
		for seite: float in [-1.0, 1.0]:
			dreieck(a, m - q * seite * 1.3, m + q * seite * 1.3, t)
			dreieck(m - q * seite * 1.3, e, m + q * seite * 1.3, t.lightened(0.1))
	belag = alt_belag


## Flasche mit Etikett, r ist der Radius des Bauchs
func flasche(unten: Vector3, hoch: float, r: float, ton: Color, etikett := Color("#d8cfb4"), ecken := 6) -> void:
	var alt_belag := _nimm(GLAS)
	drehteil(unten, [[0.0, r], [hoch * 0.55, r], [hoch * 0.72, r * 0.38], [hoch * 0.95, r * 0.34], [hoch, r * 0.42]], ton, ecken)
	drehteil(unten + Vector3.UP * hoch * 0.14, [[0.0, r * 1.06], [hoch * 0.28, r * 1.06]], etikett, ecken)
	belag = alt_belag


func becher(unten: Vector3, ton := Color("#c4262c"), liegt := false, dreh := 0.0) -> void:
	var alt_belag := _nimm(LACK)
	var b := Basis(Vector3.UP, dreh) * (Basis(Vector3.RIGHT, PI / 2.0) if liegt else Basis.IDENTITY)
	var o := unten + (Vector3.UP * 0.045 if liegt else Vector3.ZERO)
	drehteil(o, [[0.0, 0.031], [0.105, 0.044], [0.118, 0.047]], ton, 7, b)
	drehteil(o + b * Vector3(0, 0.119, 0), [[0.0, 0.040], [0.001, 0.040]], Color("#efe2d8") if not liegt else Color("#7c0203"), 7, b)
	belag = alt_belag


func dose(unten: Vector3, ton: Color, liegt := false, dreh := 0.0) -> void:
	var alt_belag := _nimm(METALL)
	var b := Basis(Vector3.UP, dreh) * (Basis(Vector3.RIGHT, PI / 2.0) if liegt else Basis.IDENTITY)
	var o := unten + (Vector3.UP * 0.033 if liegt else Vector3.ZERO)
	drehteil(o, [[0.0, 0.026], [0.012, 0.033], [0.108, 0.033], [0.12, 0.026]], ton, 7, b)
	drehteil(o + b * Vector3(0, 0.05, 0), [[0.0, 0.0338], [0.022, 0.0338]], ton.lightened(0.45), 7, b)
	belag = alt_belag


func teller(unten: Vector3, r: float, ton := Color("#d8d2c4")) -> void:
	var alt_belag := _nimm(LACK)
	drehteil(unten, [[0.0, r * 0.6], [0.022, r], [0.028, r]], ton, 9)
	belag = alt_belag


## Streut Partymüll auf den Boden. frei: Rechtecke, die leer bleiben
func muell(flaeche: Rect2, zahl: int, y := 0.0, frei: Array[Rect2] = []) -> void:
	for i in zahl:
		var p := Vector2(zufall.randf_range(flaeche.position.x, flaeche.end.x), zufall.randf_range(flaeche.position.y, flaeche.end.y))
		if frei.any(func(r: Rect2) -> bool: return r.has_point(p)):
			continue
		var o := Vector3(p.x, y, p.y)
		var w := zufall.randf() * TAU
		match zufall.randi() % 9:
			0, 1: becher(o, Color("#b8262a").lerp(Color("#d8d2c8"), 1.0 if zufall.randf() < 0.2 else 0.0), true, w)
			2: dose(o, [Color("#33507a"), Color("#8a8f98"), Color("#3f7d4a")][zufall.randi() % 3], true, w)
			3:
				var b := Basis(Vector3.UP, w)
				drehteil(o + Vector3.UP * 0.035, [[0.0, 0.034], [0.13, 0.034], [0.17, 0.014], [0.23, 0.013]], [Color("#3f5a2a"), Color("#5a3018")][zufall.randi() % 2], 6, b * Basis(Vector3.RIGHT, PI / 2.0))
			4: lache(o + Vector3.UP * 0.004, zufall.randf_range(0.12, 0.4), Color("#4a3018").lerp(Color("#6a5a28"), zufall.randf()))
			5, 6:
				for j in 7:
					matte(o + Vector3(zufall.randf_range(-0.3, 0.3), 0.005 + j * 0.0006, zufall.randf_range(-0.3, 0.3)), Vector2(0.035, 0.022), [Color("#ff5fb0"), Color("#2fd0c8"), Color("#f0c24a"), Color("#f2efe8"), Color("#8a6aff")][zufall.randi() % 5], zufall.randf() * 180.0)
			7: # Zerknüllte Serviette
				kugel(o + Vector3.UP * 0.025, 0.035, Color("#d8d2c8"), 5)
			8:
				for j in 3:
					var q := o + Vector3(zufall.randf_range(-0.12, 0.12), 0.006, zufall.randf_range(-0.12, 0.12))
					rohr(q, q + Vector3(cos(w + j), 0, sin(w + j)) * 0.05, 0.005, Color("#e8dcc8"), 4)


## Gedeck auf einer Tischplatte: Becher, Flaschen, Dosen, Aschenbecher, Krümel. g ist die Fläche.
func gelage(mitte: Vector3, g: Vector2, zahl: int, frei := 0.0) -> void:
	var da: Array[Vector2] = []
	for i in zahl:
		var p := Vector2.ZERO
		for v in 6:
			p = Vector2(zufall.randf_range(-0.5, 0.5) * g.x, zufall.randf_range(-0.5, 0.5) * g.y)
			if p.length() >= frei and da.all(func(q: Vector2) -> bool: return q.distance_to(p) > 0.1):
				break
		if p.length() < frei or not da.all(func(q: Vector2) -> bool: return q.distance_to(p) > 0.09):
			continue
		da.append(p)
		var o := mitte + Vector3(p.x, 0, p.y)
		match zufall.randi() % 8:
			0, 1, 2: becher(o, Color("#c4262c"), zufall.randf() < 0.18, zufall.randf() * TAU)
			3: flasche(o, 0.25, 0.034, Color("#3f5a2a"))
			4: flasche(o, 0.25, 0.034, Color("#5a3018"))
			5: dose(o, [Color("#33507a"), Color("#8a2f34"), Color("#8a8f98")][zufall.randi() % 3])
			6:
				drehteil(o, [[0.0, 0.055], [0.03, 0.065]], Color("#2a2730"), 8)
				for j in 5:
					var w := zufall.randf() * TAU
					rohr(o + Vector3(cos(w) * 0.02, 0.032, sin(w) * 0.02), o + Vector3(cos(w) * 0.06, 0.045, sin(w) * 0.06), 0.005, Color("#e8dcc8"), 4)
			7:
				drehteil(o, [[0.0, 0.022], [0.06, 0.027]], Color("#c8d4dc"), 6)
	lache(mitte + Vector3(0.1, 0.002, -0.05), minf(g.x, g.y) * 0.22, Color("#6a4a20"))
