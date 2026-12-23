class_name Schriftzug
extends RefCounted
## Sammelt Buchstaben, Bleche, Rohre und Rostflecken mit Vertexfarbe zu einem Netz.
## Vorn ist +z. Alles zusammen kostet einen Zeichenaufruf je Material.

const ROST := Color("#a5592a")
const TIEFER_ROST := Color("#5a2f1c")
const STAHL := Color("#8d8f90")
const EM := 64

var zufall := RandomNumberGenerator.new()
var _punkte := PackedVector3Array()
var _normalen := PackedVector3Array()
var _farben := PackedColorArray()


func _init(saat := 1) -> void:
	zufall.seed = saat


## Größe und Lage der Buchstaben, damit der Text in breite x hoehe Meter passt:
## em (Schriftgröße in m), breite, hoehe, mitte (Versatz bis zur Grundlinie) und je Buchstabe {zeichen, x}
static func setze(text: String, schrift: Font, breite: float, hoehe: float) -> Dictionary:
	var stellen := []
	var rand := Rect2()
	for i in text.length():
		if text[i] == " ":
			continue
		var x := schrift.get_string_size(text.left(i + 1), HORIZONTAL_ALIGNMENT_LEFT, -1, EM).x - schrift.get_string_size(text[i], HORIZONTAL_ALIGNMENT_LEFT, -1, EM).x
		stellen.append({"zeichen": text[i], "x": x})
		for p: Vector3 in _form(text[i], schrift, 1.0)[Mesh.ARRAY_VERTEX]:
			var q := Vector2(p.x + x, p.y)
			rand = Rect2(q, Vector2.ZERO) if not rand.has_area() and rand.position == Vector2.ZERO and rand.size == Vector2.ZERO else rand.expand(q)
	if stellen.is_empty():
		return {"em": 0.0, "breite": 0.0, "hoehe": 0.0, "mitte": Vector2.ZERO, "stellen": stellen}
	var m := minf(breite / rand.size.x, hoehe / rand.size.y)
	for s: Dictionary in stellen:
		s.x *= m
	return {"em": m * EM, "breite": rand.size.x * m, "hoehe": rand.size.y * m, "mitte": rand.get_center() * m, "stellen": stellen}


static func _form(zeichen: String, schrift: Font, tiefe: float) -> Array:
	var t := TextMesh.new()
	t.text = zeichen
	t.font = schrift
	t.font_size = EM
	t.pixel_size = 1.0
	t.curve_step = 2.0
	t.depth = tiefe
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	t.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	return t.get_mesh_arrays()


## Ein Buchstabe. lage setzt den Anfang der Grundlinie, dick macht ihn rundum fetter. Bis 0,5 geht das
## in beiden Schriften mit jedem Zeichen, darüber überschneiden sich die Umrisse.
func buchstabe(zeichen: String, schrift: Font, em: float, tiefe: float, lage: Transform3D, vorn: Color, seite: Color, dick := 0.0) -> void:
	var s := schrift
	if dick > 0.0:
		s = FontVariation.new()
		s.base_font = schrift
		s.variation_embolden = minf(dick, 0.6)
	var m := em / EM
	var a := _form(zeichen, s, tiefe / m)
	var p: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	var n: PackedVector3Array = a[Mesh.ARRAY_NORMAL]
	for i: int in a[Mesh.ARRAY_INDEX]:
		# Die Rückseite sieht niemand
		if n[i].z < -0.5:
			continue
		_punkte.append(lage * (p[i] * m))
		_normalen.append((lage.basis * n[i]).normalized())
		_farben.append((vorn if n[i].z > 0.5 else seite).srgb_to_linear())


func dreieck(a: Vector3, b: Vector3, c: Vector3, ton: Color) -> void:
	var n := (c - a).cross(b - a).normalized()
	for p: Vector3 in [a, b, c]:
		_punkte.append(p)
		_normalen.append(n)
		_farben.append(ton.srgb_to_linear())


func viereck(a: Vector3, b: Vector3, c: Vector3, d: Vector3, ton: Color) -> void:
	dreieck(a, b, c, ton)
	dreieck(a, c, d, ton)


## Ebene Fläche nach vorn
func vieleck(rand: PackedVector2Array, z: float, ton: Color, lage := Transform3D.IDENTITY) -> void:
	var p := rand.duplicate()
	if not Geometry2D.is_polygon_clockwise(p):
		p.reverse()
	var i := Geometry2D.triangulate_polygon(p)
	for k in range(0, i.size(), 3):
		var e: Array[Vector3] = []
		for j in 3:
			e.append(lage * Vector3(p[i[k + j]].x, p[i[k + j]].y, z))
		if (e[2] - e[0]).cross(e[1] - e[0]).dot(lage.basis.z) < 0.0:
			dreieck(e[0], e[2], e[1], ton)
		else:
			dreieck(e[0], e[1], e[2], ton)


func kasten(mitte: Vector3, groesse: Vector3, ton: Color, basis := Basis.IDENTITY) -> void:
	var h := groesse / 2.0
	for achse: Array in [[Vector3.RIGHT, Vector3.UP, Vector3.BACK], [Vector3.UP, Vector3.BACK, Vector3.RIGHT], [Vector3.BACK, Vector3.RIGHT, Vector3.UP]]:
		for s: float in [-1.0, 1.0]:
			var n: Vector3 = achse[2] * h * s
			var u: Vector3 = achse[0] * h * s
			var v: Vector3 = achse[1] * h
			var hell := ton
			if absf(achse[2].y) > 0.5:
				hell = ton.lightened(0.1) if s > 0.0 else ton.darkened(0.25)
			viereck(mitte + basis * (n - u - v), mitte + basis * (n - u + v), mitte + basis * (n + u + v), mitte + basis * (n + u - v), hell)


func rohr(a: Vector3, b: Vector3, radius: float, ton: Color, ecken := 6) -> void:
	var d := (b - a).normalized()
	var u := d.cross(Vector3.UP if absf(d.y) < 0.9 else Vector3.RIGHT).normalized() * radius
	var v := d.cross(u)
	for i in ecken:
		var p := u * cos(TAU * i / ecken) + v * sin(TAU * i / ecken)
		var q := u * cos(TAU * (i + 1) / ecken) + v * sin(TAU * (i + 1) / ecken)
		viereck(a + p, b + p, b + q, a + q, ton)
		dreieck(a, a + p, a + q, ton)
		dreieck(b, b + q, b + p, ton)


## Durchhängendes Kabel
func kabel(a: Vector3, b: Vector3, haengt: float, ton: Color, radius := 0.011) -> void:
	var vorher := a
	for i in range(1, 6):
		var t := i / 5.0
		var p := a.lerp(b, t) + Vector3.DOWN * haengt * 4.0 * t * (1.0 - t)
		rohr(vorher, p, radius, ton, 4)
		vorher = p


func schraube(ort: Vector2, z: float, radius := 0.022, rostig := true) -> void:
	if rostig:
		klecks(ort, Vector2.ONE * radius * 2.1, z + 0.001, TIEFER_ROST)
	var r := PackedVector2Array()
	for i in 6:
		r.append(ort + Vector2.from_angle(TAU * i / 6.0 + ort.x) * radius)
	vieleck(r, z + 0.003, STAHL.darkened(zufall.randf_range(0.0, 0.3)))


## Unregelmäßiger Fleck
func klecks(ort: Vector2, groesse: Vector2, z: float, ton: Color, ecken := 9) -> void:
	var r := PackedVector2Array()
	for i in ecken:
		r.append(ort + Vector2.from_angle(TAU * i / ecken) * groesse * zufall.randf_range(0.65, 1.25))
	vieleck(r, z, ton)


func rost(ort: Vector2, groesse: Vector2, z: float) -> void:
	klecks(ort, groesse, z, ROST)
	klecks(ort + groesse * 0.1, groesse * 0.5, z + 0.001, TIEFER_ROST, 7)


## Schliere, die nach unten läuft
func schliere(ort: Vector2, breite: float, lang: float, z: float, ton: Color) -> void:
	vieleck(PackedVector2Array([ort + Vector2(-breite, 0), ort + Vector2(breite, 0), ort + Vector2(breite * 0.5, -lang * 0.55), ort + Vector2(breite * 0.1, -lang), ort + Vector2(-breite * 0.6, -lang * 0.5)]), z, ton)


## Zerfressener Rand entlang einer Linie. hinein zeigt vom Rand weg ins Blech.
func rostrand(von: Vector2, bis: Vector2, hinein: Vector2, z: float, ton := ROST, schritt := 0.09) -> void:
	var r := PackedVector2Array([von])
	var n := maxi(2, roundi(von.distance_to(bis) / schritt))
	for i in n:
		r.append(von.lerp(bis, (i + zufall.randf_range(0.2, 0.8)) / n) + hinein * zufall.randf_range(0.25, 1.2))
	r.append(bis)
	vieleck(r, z, ton)


## Tafel hinter einem Text der Größe mass, dessen Ebene bei z = 0 liegt
static func tafel(mass: Vector2, grund: Color, art: String, saat: int) -> MeshInstance3D:
	var s := Schriftzug.new(saat)
	var h := mass / 2.0 + Vector2(0.09, 0.06) * clampf(mass.y * 2.5, 0.6, 1.6)
	match art:
		"blech":
			s.kasten(Vector3(0, 0, -0.016), Vector3(h.x * 2.0, h.y * 2.0, 0.014), grund.lerp(Color("#cfc7b4"), 0.75))
			var i := h - Vector2(0.022, 0.022)
			s.vieleck(PackedVector2Array([Vector2(-i.x, -i.y), Vector2(i.x, -i.y), Vector2(i.x, i.y), Vector2(-i.x, i.y)]), -0.0075, grund)
			for e: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
				var o := e * (h - Vector2(0.042, 0.042))
				if s.zufall.randf() < 0.7:
					s.schliere(o, 0.011, s.zufall.randf_range(0.05, 0.16) if e.y > 0.0 else 0.03, -0.0065, Color("#7a4a30"))
				s.schraube(o, -0.0055, 0.013)
			s.rostrand(Vector2(-h.x, -h.y), Vector2(h.x * s.zufall.randf_range(-0.2, 0.6), -h.y), Vector2(0, 0.035), -0.006, ROST, 0.07)
			s.rostrand(Vector2(h.x, h.y), Vector2(h.x, h.y * s.zufall.randf_range(-0.6, 0.2)), Vector2(-0.035, 0), -0.006, ROST, 0.07)
			s.rostrand(Vector2(-h.x, h.y), Vector2(-h.x * 0.4, h.y), Vector2(0, -0.02), -0.006, TIEFER_ROST, 0.06)
		"pappe":
			s.vieleck(PackedVector2Array([Vector2(-h.x, -h.y * 0.94), Vector2(-h.x * 0.3, -h.y), Vector2(h.x * 0.98, -h.y * 0.96), Vector2(h.x, h.y * 0.55), Vector2(h.x * 0.9, h.y * 0.97), Vector2(-h.x * 0.2, h.y), Vector2(-h.x * 0.98, h.y * 0.95)]), -0.009, grund)
			s.kasten(Vector3(0, 0, -0.016), Vector3(h.x * 1.93, h.y * 1.84, 0.012), grund.darkened(0.25))
			for x: float in [-0.55, 0.1, 0.62]:
				s.vieleck(PackedVector2Array([Vector2(x * h.x, -h.y * 0.9), Vector2(x * h.x + 0.006, -h.y * 0.9), Vector2(x * h.x + 0.004, h.y * 0.9), Vector2(x * h.x - 0.002, h.y * 0.9)]), -0.0075, grund.darkened(0.12))
			_klebeband(s, h)
		"papier":
			s.vieleck(PackedVector2Array([Vector2(-h.x, -h.y), Vector2(h.x * 0.72, -h.y), Vector2(h.x * 0.80, -h.y * 0.72), Vector2(h.x * 0.93, -h.y * 0.66), Vector2(h.x, -h.y * 0.35), Vector2(h.x, h.y), Vector2(-h.x, h.y)]), -0.009, grund)
			s.klecks(Vector2(-h.x * 0.6, -h.y * 0.5), Vector2(0.09, 0.05), -0.008, grund.darkened(0.15))
			_klebeband(s, h)
	return s.knoten()


static func _klebeband(s: Schriftzug, h: Vector2) -> void:
	for e: Vector2 in [Vector2(-1, 1), Vector2(1, 1), Vector2(-1, -1)]:
		var w := Transform2D(e.x * e.y * -0.7 + s.zufall.randf_range(-0.2, 0.2), e * (h - Vector2(0.02, 0.02)))
		s.vieleck(w * PackedVector2Array([Vector2(-0.075, -0.02), Vector2(0.07, -0.022), Vector2(0.078, 0.018), Vector2(-0.07, 0.021)]), -0.004, Color("#b9a878"))


func netz() -> ArrayMesh:
	var m := ArrayMesh.new()
	if _punkte.is_empty():
		return m
	var a := []
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = _punkte
	a[Mesh.ARRAY_NORMAL] = _normalen
	a[Mesh.ARRAY_COLOR] = _farben
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
	return m


func knoten(material := "Farbe", schatten := false) -> MeshInstance3D:
	var k := MeshInstance3D.new()
	k.mesh = netz()
	k.material_override = Materialien.hole(material)
	if not schatten:
		k.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return k
