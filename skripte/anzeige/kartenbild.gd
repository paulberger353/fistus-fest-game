class_name Kartenbild
extends Control
## Die Zeichnung auf dem Bierdeckel: besuchte Räume, Wände, Türen, Treppen, Ziel, Standort und Entdecktes.
## Alles kommt aus dem Grundriss der Zone. Was Fistus nie betreten hat, bleibt leer, an offenen Türen steht ein Fragezeichen.

const GROESSE := Vector2(1200, 960)
const FELD := Rect2(70, 120, 1060, 690)
const PAPIER := Color("#e9dcc0")
const TINTE := Color("#2b2340")
const BLASS := Color("#9a8a86")
const ROT := Color("#c1272d")
const GOLD := Color("#c07a10")
## Größter Maßstab in Punkten je Meter, sonst wirkt eine kleine Zone aufgeblasen
const MASS := 30.0
const EBENE := 1.6

var riss: Grundriss
var titel := ""
## Namen besuchter Räume und gefundener Entdeckungen
var besucht: Array = []
var gefunden: Array = []
var ich := Vector3.ZERO
## Blickrichtung auf dem Boden
var blick := Vector3.FORWARD
var ziel := Vector3.INF

var _mass := MASS
var _null := Vector2.ZERO
var _belegt: Array[Rect2] = []
## Festgehalten, sonst wäre die Schrift nach dem Zeichnen schon wieder weg
var _schriften := [Flaechen.schrift("blase"), Flaechen.schrift("titel")]


func _init() -> void:
	size = GROESSE
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func stelle_ein(r: Grundriss) -> void:
	riss = r
	var a := riss.ausdehnung()
	if a.size.x <= 0.0 or a.size.y <= 0.0:
		return
	_mass = minf(minf(FELD.size.x / a.size.x, FELD.size.y / a.size.y), MASS)
	_null = FELD.get_center() - a.get_center() * _mass


## Punkt der Welt auf dem Deckel
func punkt(ort: Vector3) -> Vector2:
	return _null + Vector2(ort.x, ort.z) * _mass


func _flaeche(r: Rect2) -> Rect2:
	return Rect2(_null + r.position * _mass, r.size * _mass)


func kennt(name_: String) -> bool:
	return name_ in besucht


func _hier(hoehe: float) -> bool:
	return absf(hoehe - ich.y) < EBENE


## Räume, die gezeichnet werden: erst andere Stockwerke, dann das eigene
func sichtbare() -> Array[Dictionary]:
	var andere: Array[Dictionary] = []
	var eigene: Array[Dictionary] = []
	for r in riss.raeume:
		if kennt(r.name):
			(eigene if _hier(r.hoehe) else andere).append(r)
	return andere + eigene


func _draw() -> void:
	_belegt.clear()
	_pappe()
	_wort(Vector2(76, 88), titel, 50, ROT, "titel")
	if riss == null or riss.raeume.is_empty():
		return
	var raeume := sichtbare()
	for r in raeume:
		_raum(r)
	for t in riss.treppen:
		_treppe(t)
	_fragezeichen()
	_marken()
	# Standort, Ziel und Funde halten ihren Platz frei, die Namen rücken daneben
	_belegt.append(Rect2(punkt(ich).clamp(FELD.position, FELD.end) - Vector2(24, 24), Vector2(48, 48)))
	if ziel.is_finite():
		_belegt.append(Rect2(punkt(ziel).clamp(FELD.position, FELD.end) - Vector2(32, 32), Vector2(64, 64)))
	for e in riss.entdeckungen:
		if e.name in gefunden:
			_belegt.append(Rect2(punkt(e.ort) - Vector2(17, 17), Vector2(34, 34)))
	_namen(raeume)
	_entdeckt()
	_ziel_kreis()
	_standort()


# --- Zeichenstift -------------------------------------------------------------

## Von Hand gezogener Strich: zwei Züge, die nie ganz aufeinanderliegen. Gleiche Enden wackeln immer gleich.
func _strich(a: Vector2, b: Vector2, ton: Color, dick := 4.0, zuege := 2) -> void:
	var n := maxi(2, ceili(a.distance_to(b) / 34.0) + 1)
	var quer := (b - a).normalized().orthogonal()
	for z in zuege:
		var p := PackedVector2Array()
		for i in n:
			var f := i / float(n - 1)
			p.append(a.lerp(b, f) + quer * _zufall(a + b * 1.7, i + z * 31) * 2.2)
		draw_polyline(p, ton, dick * (1.0 if z == 0 else 0.55), true)


static func _zufall(keim: Vector2, i: int) -> float:
	return fposmod(sin(keim.x * 12.9898 + keim.y * 78.233 + i * 37.719) * 43758.5453, 1.0) * 2.0 - 1.0


func _wort(ort: Vector2, text: String, gross: int, ton: Color, art := "blase", dreh := 0.0) -> void:
	draw_set_transform(ort, dreh)
	draw_string(Flaechen.schrift(art), Vector2.ZERO, text, HORIZONTAL_ALIGNMENT_LEFT, -1, gross, ton)
	draw_set_transform(Vector2.ZERO)


## Pappe mit abgestoßenen Ecken, Zierrand und zwei Glasringen
func _pappe() -> void:
	var g := GROESSE
	var e := 46.0
	var form := PackedVector2Array([Vector2(e, 4), Vector2(g.x - e, 0), Vector2(g.x - 3, e), Vector2(g.x, g.y - e * 1.2), Vector2(g.x - e * 1.1, g.y - 2), Vector2(e * 0.9, g.y), Vector2(0, g.y - e), Vector2(3, e * 1.1)])
	draw_colored_polygon(form, PAPIER)
	form.append(form[0])
	draw_polyline(form, Color("#b9a27c"), 7.0, true)
	draw_rect(Rect2(24, 24, g.x - 48, g.y - 48), Color(ROT, 0.55), false, 5.0)
	draw_rect(Rect2(34, 34, g.x - 68, g.y - 68), Color(ROT, 0.35), false, 2.0)
	for k: Array in [[Vector2(1010, 770), 118.0, 0.4, 5.6], [Vector2(230, 300), 104.0, 2.2, 7.6]]:
		draw_arc(k[0], k[1], k[2], k[3], 40, Color("#a8762c", 0.20), 15.0, true)
		draw_arc(k[0], k[1] - 11.0, k[2] + 0.5, k[3] - 0.6, 40, Color("#a8762c", 0.14), 6.0, true)


# --- Räume --------------------------------------------------------------------

func _raum(r: Dictionary) -> void:
	var f := _flaeche(r.flaeche)
	if not _hier(r.hoehe):
		# Anderes Stockwerk: nur ein gestrichelter Umriss
		draw_rect(f, Color(TINTE, 0.05))
		for k: Array in _kanten(f):
			draw_dashed_line(k[0], k[1], Color(TINTE, 0.55), 3.0, 13.0)
		return
	draw_rect(f, PAPIER.lerp(Color("#d2b98a"), 0.75) if r.decke > 0.0 else PAPIER.lerp(Color("#a9b98a"), 0.6))
	for k: Array in _wandstuecke(r):
		_strich(k[0], k[1], TINTE, 5.0)
	if r.decke <= 0.0:
		for k: Array in _kanten(f):
			draw_dashed_line(k[0], k[1], Color(TINTE, 0.5), 3.0, 9.0)


static func _kanten(f: Rect2) -> Array:
	var a := f.position
	var e := f.end
	return [[a, Vector2(e.x, a.y)], [Vector2(e.x, a.y), e], [e, Vector2(a.x, e.y)], [Vector2(a.x, e.y), a]]


## Die gebauten Wände am Rand dieses Raums ohne ihre Türen, schon auf dem Deckel
func _wandstuecke(r: Dictionary) -> Array:
	var liste := []
	var f: Rect2 = r.flaeche
	for w in riss.waende:
		if w.ab > r.hoehe + 1.0 or w.ab + w.hoch < r.hoehe + 1.0:
			continue
		var laengs := absf(w.bis.x - w.von.x) > absf(w.bis.y - w.von.y)
		var linie: float = w.von.y if laengs else w.von.x
		var a: float = minf(w.von.x, w.bis.x) if laengs else minf(w.von.y, w.bis.y)
		var e: float = maxf(w.von.x, w.bis.x) if laengs else maxf(w.von.y, w.bis.y)
		var unten: float = f.position.y if laengs else f.position.x
		var oben: float = f.end.y if laengs else f.end.x
		if linie < unten - 0.45 or linie > oben + 0.45:
			continue
		a = maxf(a, f.position.x if laengs else f.position.y)
		e = minf(e, f.end.x if laengs else f.end.y)
		var luecken := []
		for t in riss.tueren:
			var quer: float = t.ort.y if laengs else t.ort.x
			if t.laengs_x == laengs and absf(quer - linie) < 0.1 and absf(t.hoehe - r.hoehe) < 1.0:
				var m: float = t.ort.x if laengs else t.ort.y
				luecken.append([m - t.breite / 2.0, m + t.breite / 2.0])
		luecken.sort_custom(func(p: Array, q: Array) -> bool: return p[0] < q[0])
		luecken.append([e, e])
		for l: Array in luecken:
			var bis := minf(l[0], e)
			if bis - a > 0.05:
				var von3 := Vector3(a, 0, linie) if laengs else Vector3(linie, 0, a)
				var bis3 := Vector3(bis, 0, linie) if laengs else Vector3(linie, 0, bis)
				liste.append([punkt(von3), punkt(bis3)])
			a = maxf(a, l[1])
	return liste


func _treppe(t: Dictionary) -> void:
	if not _bekannt_bei(t.von) and not _bekannt_bei(t.bis):
		return
	if t.bis.y - t.von.y < 0.9 or not (_hier(t.von.y) or _hier(t.bis.y)):
		return
	var a := punkt(t.von)
	var b := punkt(t.bis)
	var quer: Vector2 = (b - a).normalized().orthogonal() * t.breite * _mass / 2.0
	var n := maxi(4, roundi(a.distance_to(b) / 12.0))
	draw_colored_polygon(PackedVector2Array([a - quer, b - quer, b + quer, a + quer]), PAPIER.lerp(Color("#d2b98a"), 0.3))
	for i in n + 1:
		var p := a.lerp(b, i / float(n))
		_strich(p - quer, p + quer, TINTE, 3.0, 1)
	_strich(a - quer, b - quer, TINTE, 3.0, 1)
	_strich(a + quer, b + quer, TINTE, 3.0, 1)
	# Der Pfeil zeigt nach oben, also zum höheren Ende
	var r := (b - a).normalized()
	var spitze := a.lerp(b, 0.72)
	draw_line(a.lerp(b, 0.25), spitze, ROT, 4.0, true)
	draw_colored_polygon(PackedVector2Array([spitze + r * 15.0, spitze + r.orthogonal() * 10.0, spitze - r.orthogonal() * 10.0]), ROT)


func _bekannt_bei(ort: Vector3) -> bool:
	return kennt(riss.raum_bei(ort))


## Türen, hinter denen er noch nicht war
func offene_tueren() -> Array[Vector3]:
	var liste: Array[Vector3] = []
	for t in riss.tueren:
		var quer := Vector3(0, 0, 1.0) if t.laengs_x else Vector3(1.0, 0, 0)
		var ort := Vector3(t.ort.x, t.hoehe, t.ort.y)
		var a := riss.raum_bei(ort - quer)
		var b := riss.raum_bei(ort + quer)
		if a.is_empty() or b.is_empty() or kennt(a) == kennt(b):
			continue
		liste.append(ort + quer * (0.9 if kennt(a) else -0.9))
	return liste


func _fragezeichen() -> void:
	for ort: Vector3 in offene_tueren():
		if _hier(ort.y):
			_wort(punkt(ort) + Vector2(-9, 13), "?", 38, ROT)


# --- Beschriftung ---------------------------------------------------------------

func _marken() -> void:
	for m in riss.marken:
		if not _bekannt_bei(m.ort):
			continue
		var p := punkt(m.ort)
		var g: Vector2 = m.groesse * _mass
		if g.x > 3.0 and g.y > 3.0:
			var f := Rect2(p - g / 2.0, g)
			draw_rect(f, Color("#8a5f36", 0.45 if _hier(m.ort.y) else 0.2))
			for k: Array in _kanten(f):
				_strich(k[0], k[1], Color(TINTE, 0.8), 2.5, 1)
		if m.art == "wahrzeichen":
			_stern(p, 15.0, GOLD)


## Jeder Name steht einmal, im größten bekannten Raum dieses Namens. Zuerst kommen die großen Räume.
func _namen(raeume: Array[Dictionary]) -> void:
	var groesster := {}
	for r in raeume:
		var text := Texte.text(r.name)
		if not groesster.has(text) or r.flaeche.get_area() * (1.0 if _hier(r.hoehe) else 0.1) > groesster[text].flaeche.get_area() * (1.0 if _hier(groesster[text].hoehe) else 0.1):
			groesster[text] = r
	var liste := groesster.keys()
	liste.sort_custom(func(a: String, b: String) -> bool: return groesster[a].flaeche.get_area() > groesster[b].flaeche.get_area())
	for text: String in liste:
		var r: Dictionary = groesster[text]
		var hier := _hier(r.hoehe)
		_beschrifte(text if hier else text + (" ▲" if r.hoehe > ich.y else " ▼"), _flaeche(r.flaeche), 34 if r.flaeche.get_area() > 60.0 else 28, TINTE if hier else Color(TINTE, 0.75))
	for m in riss.marken:
		if m.art in ["wahrzeichen", "theke", "ziel", "start"] and _bekannt_bei(m.ort):
			var g := Vector2(maxf(m.groesse.x * _mass, 40.0), maxf(m.groesse.y * _mass, 24.0))
			_beschrifte(Texte.text(m.name), Rect2(punkt(m.ort) - g / 2.0 + Vector2(0, 26), g), 23, Color("#7a4416"))


## Schreibt einen Namen in seine Fläche und rückt ihn zur Seite, wenn dort schon etwas steht. Schmale Räume beschriftet er hochkant.
func _beschrifte(text: String, f: Rect2, gross: int, ton: Color) -> void:
	var s := Flaechen.schrift("blase")
	var hochkant := f.size.x < f.size.y * 0.5 and f.size.x < 90.0
	var platz := f.size.y if hochkant else f.size.x
	while gross > 21 and s.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, gross).x > platz * 0.96:
		gross -= 1
	var g := Vector2(s.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, gross).x, gross * 0.92)
	var kasten := Vector2(g.y, g.x) if hochkant else g
	var r := Rect2(f.get_center() - kasten / 2.0, kasten)
	r = Flaechen.weiche_aus(r, _belegt, FELD.grow(20.0), 4.0)
	_belegt.append(r)
	draw_rect(r.grow(3.0), Color(PAPIER, 0.5))
	if hochkant:
		_wort(Vector2(r.position.x + g.y * 0.82, r.end.y), text, gross, ton, "blase", -PI / 2.0)
	else:
		_wort(Vector2(r.position.x, r.position.y + g.y * 0.82), text, gross, ton)


# --- Ziel, Standort, Entdecktes ---------------------------------------------------

func _entdeckt() -> void:
	var da := []
	for i in riss.entdeckungen.size():
		var e := riss.entdeckungen[i]
		if e.name in gefunden:
			da.append(e)
			var p := punkt(e.ort)
			draw_circle(p, 17.0, GOLD if _hier(e.ort.y) else Color(GOLD, 0.5))
			_wort(p + Vector2(-7 if da.size() < 10 else -13, 9), str(da.size()), 26, PAPIER)
	if riss.entdeckungen.is_empty():
		return
	_wort(Vector2(76, 852), Texte.text("karte.entdeckt") % [da.size(), riss.entdeckungen.size()], 28, GOLD, "titel")
	# Die letzten Funde passen in zwei Spalten
	var ab := maxi(0, da.size() - 4)
	for i in range(ab, da.size()):
		var j := i - ab
		_wort(Vector2(76 + (j % 2) * 530, 884 + (j / 2) * 30), "%d %s" % [i + 1, Texte.text(da[i].name)], 23, TINTE)


func _ziel_kreis() -> void:
	if not ziel.is_finite():
		return
	var p := punkt(ziel).clamp(FELD.position, FELD.end)
	for i in 2:
		draw_arc(p, 25.0 + i * 5.0, 0.3 * i, TAU * 0.96 + 0.3 * i, 28, ROT, 5.0 - i, true)
	_strich(p - Vector2(12, 12), p + Vector2(12, 12), ROT, 6.0)
	_strich(p + Vector2(-12, 12), p + Vector2(12, -12), ROT, 6.0)
	var text := Texte.text("karte.ziel") + ("" if _hier(ziel.y) else (" ▲" if ziel.y > ich.y else " ▼"))
	_schild(p, text, ROT)


func _standort() -> void:
	var p := punkt(ich).clamp(FELD.position, FELD.end)
	var r := Vector2(blick.x, blick.z).normalized()
	var q := r.orthogonal()
	var form := PackedVector2Array([p + r * 30.0, p - r * 18.0 + q * 19.0, p - r * 8.0, p - r * 18.0 - q * 19.0])
	draw_colored_polygon(form, ROT)
	form.append(form[0])
	draw_polyline(form, PAPIER, 4.0, true)
	_schild(p, Texte.text("karte.ich"), ROT)


## Kurzes Wort neben einem Zeichen, möglichst daneben statt darauf
func _schild(p: Vector2, text: String, ton: Color) -> void:
	var g := Vector2(Flaechen.schrift("titel").get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 25).x, 25)
	var sperren := _belegt.duplicate()
	sperren.append(Rect2(p - Vector2(32, 32), Vector2(64, 64)))
	var r := Flaechen.weiche_aus(Rect2(p + Vector2(-g.x / 2.0, -62), g), sperren, FELD.grow(30.0), 3.0)
	_belegt.append(r)
	draw_rect(r.grow(3.0), Color(PAPIER, 0.75))
	_wort(r.position + Vector2(0, 22), text, 25, ton, "titel")


func _stern(p: Vector2, r: float, ton: Color) -> void:
	var form := PackedVector2Array()
	for i in 10:
		form.append(p + Vector2.UP.rotated(TAU * i / 10.0) * (r if i % 2 == 0 else r * 0.45))
	draw_colored_polygon(form, ton)
