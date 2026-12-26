class_name BackstageRaum
## Bausteine für das Aussehen von Zone 3. Die Räume selbst stehen in BackstageFlure, BackstageZimmer und BackstageLager.
## Alles hier ist nur Bild. Kollisionen stehen in BackstagePlan und BackstageDinge.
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
const ROST := Color("#8a4a38")

## Deckenhöhe des Raums, der gerade gebaut wird
static var decke := 3.5


## Netze eines Raums aufhängen
static func baue(wurzel: Node3D, name_: String, saat: int, macht: Callable, schatten := true) -> void:
	for teil: Dictionary in _stuecke(name_, Kulisse.hole(name_, saat, macht)):
		Kulisse.haenge_an(wurzel, teil, schatten)


## Ab so vielen Dreiecken wird ein Netz in Felder zerlegt, damit die Karte nur zeichnet, was man davon sieht
const GROSS := 6000
const FELD := 4.0
static var _zerlegt := {}


static func _stuecke(name_: String, netze_: Dictionary) -> Array:
	if not _zerlegt.has(name_):
		var liste := {}
		for s: String in netze_:
			var a: Array = netze_[s].surface_get_arrays(0)
			var orte: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
			if orte.size() / 3 < GROSS:
				liste.get_or_add(Vector2i.ZERO, {})[s] = netze_[s]
				continue
			var felder := {}
			for i in range(0, orte.size(), 3):
				var m := (orte[i] + orte[i + 1] + orte[i + 2]) / 3.0
				felder.get_or_add(Vector2i(floori(m.x / FELD), floori(m.z / FELD)), PackedInt32Array()).append(i)
			for f: Vector2i in felder:
				liste.get_or_add(f, {})[s] = _auszug(a, felder[f])
		_zerlegt[name_] = liste.values()
	return _zerlegt[name_]


static func _auszug(a: Array, ab: PackedInt32Array) -> ArrayMesh:
	var orte := PackedVector3Array()
	var normalen := PackedVector3Array()
	var farben := PackedColorArray()
	var uv := PackedVector2Array()
	for i in ab:
		for j in 3:
			orte.append(a[Mesh.ARRAY_VERTEX][i + j])
			normalen.append(a[Mesh.ARRAY_NORMAL][i + j])
			farben.append(a[Mesh.ARRAY_COLOR][i + j])
			uv.append(a[Mesh.ARRAY_TEX_UV][i + j])
	var neu := []
	neu.resize(Mesh.ARRAY_MAX)
	neu[Mesh.ARRAY_VERTEX] = orte
	neu[Mesh.ARRAY_NORMAL] = normalen
	neu[Mesh.ARRAY_COLOR] = farben
	neu[Mesh.ARRAY_TEX_UV] = uv
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, neu)
	return m


## Aussehen für etwas Umkippbares: die schlichten Klötze weg, ein eigenes Netz dran
static func kleide(z: Zerstoerbar, name_: String, macht: Callable) -> void:
	for n: Node in z.modell().get_children():
		n.free()
	var knoten := Node3D.new()
	# Bei einem Stapel Kisten reicht für den Schatten ein Klotz
	var stapel := z is Kistenstapel
	Kulisse.haenge_an(knoten, Kulisse.hole(name_, hash(name_), macht), not stapel)
	if stapel:
		var klotz := MeshInstance3D.new()
		var form := BoxMesh.new()
		form.size = z.groesse - Vector3(0.06, 0.03, 0.06)
		klotz.mesh = form
		klotz.position.y = form.size.y / 2.0
		klotz.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
		knoten.add_child(klotz)
	z.mit(knoten)


# --- Wände eines Raums aus dem Grundriss ----------------------------------------

## Stellt k an eine Wand des Raums (n, s, w, o). Zurück kommt in Wandlage: a, e (Enden), frei (Stücke ohne Tür),
## tueren (m, breite, hoehe, name) und hoch (Decke). An der Süd- und Westwand läuft x rückwärts.
static func seite(k: Kulisse, raum: String, s: String) -> Dictionary:
	var r: Dictionary = BackstagePlan.RAEUME[raum]
	var f: Rect2 = r.flaeche
	var y := BackstagePlan.boden(raum)
	var d := BackstagePlan.DICK / 2.0
	var laengs := s in ["n", "s"]
	var linie: float = {"n": f.position.y, "s": f.end.y, "w": f.position.x, "o": f.end.x}[s]
	var v := 1.0 if s in ["n", "o"] else -1.0
	match s:
		"n": k.stelle(Vector3(0, y, linie + d))
		"s": k.stelle(Vector3(0, y, linie - d), 180)
		"w": k.stelle(Vector3(linie + d, y, 0), 90)
		"o": k.stelle(Vector3(linie - d, y, 0), -90)
	var von: float = (f.position.x if laengs else f.position.y) + d
	var bis: float = (f.end.x if laengs else f.end.y) - d
	var a := minf(von * v, bis * v)
	var e := maxf(von * v, bis * v)
	var tueren := []
	for t: Dictionary in BackstagePlan.TUEREN:
		var m: float = (t.ort.x if t.laengs else t.ort.y)
		if raum in [t.a, t.b] and t.laengs == laengs and is_equal_approx(t.ort.y if t.laengs else t.ort.x, linie):
			tueren.append({"m": m * v, "breite": t.breite, "hoehe": t.hoehe + t.get("ab", 0.0) - y, "name": t.name, "blatt": t.blatt, "ab": 0.0})
	for t: Dictionary in BackstagePlan.FENSTER:
		if raum in [t.a, t.b] and t.laengs == laengs and is_equal_approx(t.ort.y if t.laengs else t.ort.x, linie):
			tueren.append({"m": (t.ort.x if t.laengs else t.ort.y) * v, "breite": t.breite, "hoehe": t.hoehe, "name": "fenster", "blatt": "", "ab": t.ab})
	tueren.sort_custom(func(p: Dictionary, q: Dictionary) -> bool: return p.m < q.m)
	var frei: Array[Vector2] = []
	var x := a
	for t: Dictionary in tueren:
		if t.m - t.breite / 2.0 - x > 0.05:
			frei.append(Vector2(x, t.m - t.breite / 2.0))
		x = t.m + t.breite / 2.0
	if e - x > 0.05:
		frei.append(Vector2(x, e))
	return {"a": a, "e": e, "frei": frei, "tueren": tueren, "hoch": r.decke}


## Farbe auf der Wand von Höhe ab bis bis, über Türen nur der Sturz
static func anstrich(k: Kulisse, w: Dictionary, ab: float, bis: float, ton: Color, z := 0.001, stueck := 1.1) -> void:
	# Anfang, Ende, Unterkante, Oberkante
	var felder: Array = w.frei.map(func(s: Vector2) -> Array: return [s.x, s.y, ab, bis])
	for t: Dictionary in w.tueren:
		felder.append([t.m - t.breite / 2.0, t.m + t.breite / 2.0, maxf(ab, t.hoehe), bis])
		felder.append([t.m - t.breite / 2.0, t.m + t.breite / 2.0, ab, minf(bis, t.ab)])
	for f: Array in felder:
		if f[2] >= f[3] - 0.01:
			continue
		var x: float = f[0]
		while x < f[1] - 0.01:
			var e := minf(x + stueck, f[1])
			if f[1] - e < 0.2:
				e = f[1]
			k.feld(Vector2((x + e) / 2.0, (f[2] + f[3]) / 2.0), Vector2(e - x, f[3] - f[2]), z, k.schwanke(ton, 0.06))
			x = e


## Zweifarbig gestrichene Wände rundum: Sockel, Stoßkante, Fußleiste, Zargen, Schrammen und Wasserläufer
static func streiche(k: Kulisse, raum: String, unten: Color, oben: Color, sockel := 1.1, alt := 1.0, zarge := Color("#2e2a30")) -> void:
	for s: String in ["n", "s", "w", "o"]:
		var w := seite(k, raum, s)
		k.aus(Kulisse.PUTZ, func() -> void:
			anstrich(k, w, sockel, w.hoch, oben)
			anstrich(k, w, 0.0, sockel, unten))
		for f: Vector2 in w.frei:
			var m := (f.x + f.y) / 2.0
			var b := f.y - f.x
			k.quader(Vector3(m, sockel, 0.02), Vector3(b, 0.07, 0.04), unten.darkened(0.35), 0.012)
			k.quader(Vector3(m, 0.0, 0.015), Vector3(b, 0.12, 0.03), DUNKEL, 0.008)
			for i in int(b * 3.0 * alt):
				k.feld(Vector2(k.zufall.randf_range(f.x + 0.15, f.y - 0.15), k.zufall.randf_range(0.2, sockel - 0.1)), Vector2(k.zufall.randf_range(0.05, 0.26), 0.008), 0.0075, unten.lightened(k.zufall.randf_range(-0.25, 0.3)), k.zufall.randf_range(-18, 18))
			for i in int(b * 0.7 * alt):
				k.schliere(Vector2(k.zufall.randf_range(f.x + 0.1, f.y - 0.1), w.hoch - 0.05), k.zufall.randf_range(0.05, 0.16), k.zufall.randf_range(0.3, 0.9), 0.0055, oben.darkened(0.18))
		zargen(k, w, zarge)


static func zargen(k: Kulisse, w: Dictionary, ton := Color("#2e2a30")) -> void:
	for t: Dictionary in w.tueren:
		if t.breite < 1.9 and t.hoehe < w.hoch and t.ab == 0.0:
			_zarge(k, t.m, t.breite, t.hoehe, ton)


## Schrift als Teil des Netzes, in Wandlage. ort ist die Mitte, hoch die Höhe der Buchstaben.
static func schreibe(k: Kulisse, text: String, ort: Vector2, hoch: float, ton: Color, dreh := 0.0, schrift := "titel", breite := 9.0, z := 0.013) -> void:
	var art := Flaechen.schrift(schrift)
	var masse := Schriftzug.setze(text, art, breite, hoch)
	var war := k.lage
	k.lage = war * Transform3D(Basis(Vector3.BACK, deg_to_rad(dreh)), Vector3(ort.x, ort.y, z))
	var m: float = masse.em / Schriftzug.EM
	for s: Dictionary in masse.stellen:
		var a := Schriftzug._form(s.zeichen, art, 0.0)
		var p: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
		var i: PackedInt32Array = a[Mesh.ARRAY_INDEX]
		var ab := Vector3(s.x - masse.mitte.x, -masse.mitte.y, 0)
		for j in range(0, i.size(), 3):
			k.dreieck(p[i[j]] * m + ab, p[i[j + 1]] * m + ab, p[i[j + 2]] * m + ab, ton)
	k.lage = war


## Zettel mit Text statt Strichen
static func zettel_mit(k: Kulisse, text: String, ort: Vector2, g: Vector2, dreh := 0.0, grund := PAPIER, ton := DUNKEL, schrift := "maschine") -> void:
	var war := k.lage
	k.lage = war * Transform3D(Basis(Vector3.BACK, deg_to_rad(dreh)), Vector3(ort.x, ort.y, 0))
	k.feld(Vector2.ZERO, g, 0.018, k.schwanke(grund, 0.06))
	k.feld(Vector2(0, g.y * 0.48), Vector2(0.09, 0.035), 0.03, Color("#b8b4a8"), 4.0)
	var zeilen := text.split("\n")
	for i in zeilen.size():
		var h := g.y * 0.8 / zeilen.size()
		schreibe(k, zeilen[i], Vector2(0, g.y * 0.34 - h * (i + 0.35)), h * 0.62, ton, 0.0, schrift, g.x * 0.84, 0.024)
	k.lage = war


## Mit der Hand gezogene Linie auf dem Boden, verwischt und ausgebessert
static func leitlinie(k: Kulisse, punkte: Array, ton: Color, y := 0.02, breite := 0.09) -> void:
	k.stelle(Vector3.ZERO)
	for i in punkte.size() - 1:
		var a := Vector3(punkte[i].x, y, punkte[i].y)
		var b := Vector3(punkte[i + 1].x, y, punkte[i + 1].y)
		var n := maxi(1, roundi(a.distance_to(b) / 0.55))
		var quer := Vector3.UP.cross(b - a).normalized()
		var alt := a
		for j in n:
			var c := a.lerp(b, (j + 1.0) / n) + quer * (k.zufall.randf_range(-0.03, 0.03) if j < n - 1 else 0.0)
			if k.zufall.randf() < 0.9:
				var d := (c - alt).normalized() * breite * 0.4
				var s := Vector3.UP.cross(c - alt).normalized() * breite * k.zufall.randf_range(0.38, 0.58)
				k.viereck(alt - s - d, c - s + d, c + s + d, alt + s - d, k.schwanke(ton, 0.12))
			alt = c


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


## Eingetretener, trockener Fleck. Eine Lache glänzt, im kalten Licht sähe sie wie ein weißer Fetzen aus.
static func fleck(k: Kulisse, mitte: Vector3, r: float, ton: Color, ecken := 9) -> void:
	var rand := []
	for i in ecken:
		rand.append(mitte + Vector3(cos(TAU * i / ecken), 0, sin(TAU * i / ecken)) * r * k.zufall.randf_range(0.6, 1.15))
	for i in ecken:
		k.dreieck(mitte, rand[i], rand[(i + 1) % ecken], ton)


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
	k.rohr(Vector3(x, y + 0.7, 0.06), Vector3(x, decke - 0.05, 0.06), 0.025, STAHL)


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
				k.kugel(Vector3(a * (g.x / 2.0 - d / 2.0), y, b * (g.z / 2.0 - d / 2.0)), 0.034, STAHL.lightened(0.15), 4)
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
		k.rohr(p + Vector3.UP * 0.05, Vector3(p.x, decke, p.z), 0.008, DUNKEL, 3)
	_hell(k, func() -> void: k.rohr(a + d * 0.04, b - d * 0.04, 0.028, ton, 8))


## Rohre, Kabel und Schellen unter der Decke, von a nach b
static func _rohrzug(k: Kulisse, a: Vector3, b: Vector3, r: float, ton: Color) -> void:
	k.rohr(a, b, r, ton, 9)
	var n := int(a.distance_to(b) / 1.4)
	var d := (b - a).normalized()
	for i in n:
		var p := a.lerp(b, (i + 0.5) / n)
		k.rohr(p - d * 0.035, p + d * 0.035, r * 1.3, ton.darkened(0.3), 9)
		k.kasten(Vector3(p.x, (p.y + decke) / 2.0, p.z), Vector3(0.02, decke - p.y, 0.02), DUNKEL)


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
		k.kasten(Vector3(q.x, (q.y + decke) / 2.0, q.z), Vector3(0.015, decke - q.y, 0.015), DUNKEL)


## Zarge um eine Tür, in Wandlage
static func _zarge(k: Kulisse, x: float, breite: float, hoch: float, ton := Color("#2e2a30")) -> void:
	for s: float in [-1.0, 1.0]:
		k.quader(Vector3(x + s * (breite / 2.0 + 0.06), 0, 0.03), Vector3(0.12, hoch + 0.06, 0.06), ton, 0.012)
		for y: float in [0.3, hoch - 0.3]:
			k.kasten(Vector3(x + s * (breite / 2.0 + 0.06), y, 0.062), Vector3(0.03, 0.03, 0.006), STAHL)
	k.quader(Vector3(x, hoch, 0.035), Vector3(breite + 0.3, 0.12, 0.07), ton.lightened(0.08), 0.012)


static func _boden_dreck(k: Kulisse, f: Rect2, risse: int, flecken: int, hoehe := 0.0) -> void:
	k.stelle(Vector3.UP * hoehe)
	for i in flecken:
		var p := Vector3(k.zufall.randf_range(f.position.x, f.end.x), 0.003 + i % 3 * 0.001, k.zufall.randf_range(f.position.y, f.end.y))
		fleck(k, p, k.zufall.randf_range(0.12, 0.4), [Color("#34302e"), Color("#3a332a"), Color("#55524e")][i % 3])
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
		k.feld(Vector2(x + 0.08, (ab + decke) / 2.0), Vector2(0.16, decke - ab), 0.008, k.schwanke(ton.darkened(0.2), 0.04))
		k.feld(Vector2(x + 0.21, (ab + decke) / 2.0), Vector2(0.018, decke - ab), 0.008, GOLD.darkened(0.2))
		x += 0.44
		i += 1
	k.quader(Vector3((a + e) / 2.0, decke - 0.14, 0.03), Vector3(e - a, 0.09, 0.06), GOLD.darkened(0.15), 0.015)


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
	k.stelle(Vector3(2.85, 0.6, -6.5), 90)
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
	k.stelle(Vector3(2.85 + 0.452, 0.6, -6.5), 90)
	k.klecks(Vector2(-0.3, 0.22), Vector2(0.3, 0.14), 0.0, fleck)
	k.stelle(Vector3(2.85, 0.6, -6.5), 90)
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


# --- Garderobe -------------------------------------------------------------------

## Das Riesenporträt, 2 x 3 m, Mitte unten bei (0, 0.4). Wandlage, eigenes Netz.
static func portraet(k: Kulisse) -> void:
	k.stelle(Vector3(16, 0, 14.85), 180)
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

# --- Möbel ---------------------------------------------------------------------

## Flipchart mit Umsatzkurve, die am Ende den Rahmen verlässt. Vorn ist +z
static func _flipchart(k: Kulisse) -> void:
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


## Kronleuchter, hängt mit der Mitte auf 2,8 m
static func _kronleuchter(k: Kulisse) -> void:
	k.rohr(Vector3(0, decke, 0), Vector3(0, 2.85, 0), 0.012, GOLD, 5)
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


## Stehlampe mit Fransen
static func _stehlampe(k: Kulisse) -> void:
	k.drehteil(Vector3.ZERO, [[0.0, 0.2], [0.04, 0.18], [0.06, 0.03]], GOLD.darkened(0.2), 10)
	k.walze(Vector3.ZERO, 0.02, 1.55, GOLD.darkened(0.2), 7)
	_hell(k, func() -> void: k.drehteil(Vector3(0, 1.45, 0), [[0.0, 0.27], [0.32, 0.15]], Color("#d89050"), 12))
	for i in 12:
		var w := TAU * i / 12.0
		k.rohr(Vector3(cos(w) * 0.265, 1.45, sin(w) * 0.265), Vector3(cos(w) * 0.265, 1.36, sin(w) * 0.265), 0.008, GOLD, 3)


## Champagnerkühler auf einem Ständer
static func _kuehler(k: Kulisse) -> void:
	k.drehteil(Vector3.ZERO, [[0.0, 0.14], [0.03, 0.03], [0.5, 0.025], [0.54, 0.09]], STAHL, 10)
	k.drehteil(Vector3(0, 0.54, 0), [[0.0, 0.1], [0.24, 0.16], [0.26, 0.175]], Color("#c8ced6"), 12)
	for i in 9:
		k.quader(Vector3(k.zufall.randf_range(-0.09, 0.09), 0.79, k.zufall.randf_range(-0.09, 0.09)), Vector3(0.05, 0.045, 0.05), Color("#d8eef8"), 0.01, i * 37.0)
	k.drehteil(Vector3(0.03, 0.62, 0), [[0.0, 0.045], [0.25, 0.045], [0.32, 0.018], [0.42, 0.018]], Color("#2f4a2a"), 8, Basis(Vector3.BACK, -0.25))


## Schminktisch, 2,2 m breit, Platte auf 0,8 m, vorn ist +z
static func _schminktisch(k: Kulisse) -> void:
	var holz := Color("#8a6038")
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


## Sackkarre mit einem Kasten Bier
static func _sackkarre(k: Kulisse) -> void:
	var blau := Color("#3f5c6e")
	for x: float in [-0.18, 0.18]:
		k.rohr(Vector3(x, 0.08, 0.05), Vector3(x, 1.25, -0.14), 0.022, blau, 7)
		k.rohr(Vector3(x * 1.3, 0.12, -0.03), Vector3(x * 1.3 + 0.02, 0.12, -0.04), 0.115, DUNKEL, 12)
	for y: float in [0.35, 0.7, 1.05]:
		k.rohr(Vector3(-0.18, y, 0.05 - y * 0.16), Vector3(0.18, y, 0.05 - y * 0.16), 0.014, blau, 5)
	k.quader(Vector3(0, 0.02, 0.14), Vector3(0.46, 0.025, 0.22), blau)
	_bierkiste(k, Vector3(0, 0.045, 0.14), true)
