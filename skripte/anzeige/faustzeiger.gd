class_name Faustzeiger
extends Control
## Mauszeiger im Match-Banner: Fistus' kantige Faust. Über „Aufs Maul" holt sie aus, über „Weiter feiern" zeigt sie den Daumen.

enum Lage { RUHE, AUSHOLEN, DAUMEN }

const HELL := Color("#f4bd94")
const MITTEL := Color("#dd9468")
const TIEF := Color("#a65c3c")
const STRICH := Color("#241018")
const AERMEL := Color("#efe6e2")
const BLUT := Color("#8e1c22")

var lage := Lage.RUHE
## Zeigt hierhin, solange keine echte Maus da ist (Tastatur, Bilder)
var folgt := Vector2.INF
## Nach dem Klick 1, fällt schnell auf 0
var _schlag := 0.0
var _uhr := 0.0
## Weicher Übergang in die beiden Haltungen
var _aus := 0.0
var _daumen := 0.0
var _ort := Vector2.INF
var _neigt := 0.0


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_FULL_RECT)


func schlage_zu() -> void:
	_schlag = 1.0


func _process(delta: float) -> void:
	_uhr += delta
	var soll := folgt if folgt.is_finite() else get_local_mouse_position()
	if not _ort.is_finite():
		_ort = soll
	# Schwere Faust: Sie hängt der Bewegung ein wenig nach und neigt sich hinein
	var weg := soll - _ort
	_ort = _ort.lerp(soll, 1.0 - exp(-delta * 28.0))
	_neigt = lerpf(_neigt, clampf(weg.x * 0.006, -0.4, 0.4), 1.0 - exp(-delta * 10.0))
	_aus = move_toward(_aus, 1.0 if lage == Lage.AUSHOLEN else 0.0, delta * 6.0)
	_daumen = move_toward(_daumen, 1.0 if lage == Lage.DAUMEN else 0.0, delta * 7.0)
	_schlag = move_toward(_schlag, 0.0, delta * 3.2)
	queue_redraw()


func _flaeche(punkte: Array, ton: Color) -> void:
	draw_colored_polygon(PackedVector2Array(punkte), ton)


func _rand(punkte: Array, dick := 5.0) -> void:
	var p := PackedVector2Array(punkte)
	p.append(p[0])
	draw_polyline(p, STRICH, dick, true)


func _draw() -> void:
	if not _ort.is_finite():
		return
	if _daumen > 0.5:
		var s := 1.0 + 0.25 * sin(clampf(_daumen * 2.0 - 1.0, 0.0, 1.0) * PI) + _schlag * 0.35
		draw_set_transform(_ort, _neigt - 0.08 + sin(_uhr * 5.0) * 0.05, Vector2.ONE * s * 1.15)
		_male_daumen()
	else:
		# Ausholen: weit zurück und nach hinten gekippt, dabei zittert sie. Beim Schlag schnellt sie über den Punkt hinaus.
		var zurueck := Vector2(46, 58) * smoothstep(0.0, 1.0, _aus) * (1.0 - _schlag) - Vector2(26, 34) * _schlag
		var zittert := Vector2(sin(_uhr * 53.0), sin(_uhr * 61.0)) * 2.2 * _aus * (1.0 - _schlag)
		if _aus > 0.4 and _schlag <= 0.0:
			for i in 3:
				var w := -2.35 + (i - 1) * 0.34
				var a := _ort + zurueck + Vector2(cos(w), sin(w)) * 74.0
				draw_line(a, a + Vector2(cos(w), sin(w)) * (20.0 + 10.0 * sin(_uhr * 18.0 + i)), Color(Flaechen.GELB, _aus), 6.0, true)
		draw_set_transform(_ort + zurueck + zittert, -0.62 + _neigt + 0.42 * _aus * (1.0 - _schlag), Vector2.ONE * (1.1 + 0.12 * _aus + 0.55 * _schlag))
		_male_faust()
		if _schlag > 0.3:
			draw_set_transform(_ort, _uhr, Vector2.ONE * (1.6 - _schlag * 0.6))
			_male_stern()
	draw_set_transform(Vector2.ZERO)


func _male_aermel(y: float) -> void:
	var a := [Vector2(-27, y), Vector2(27, y - 2), Vector2(33, y + 40), Vector2(-31, y + 44)]
	_flaeche(a, AERMEL)
	_flaeche([Vector2(8, y), Vector2(27, y - 2), Vector2(33, y + 40), Vector2(14, y + 42)], AERMEL.darkened(0.2))
	_flaeche([Vector2(-22, y + 12), Vector2(-8, y + 9), Vector2(-3, y + 22), Vector2(-15, y + 29)], BLUT)
	_rand(a)
	draw_line(Vector2(-28, y + 10), Vector2(28, y + 8), STRICH, 3.0, true)


## Schaut nach oben auf die Knöchel. Der Punkt des Zeigers liegt genau dort.
func _male_faust() -> void:
	_male_aermel(84)
	var hand := [Vector2(-42, 14), Vector2(-40, 58), Vector2(-24, 90), Vector2(24, 90), Vector2(40, 60), Vector2(44, 10), Vector2(30, 0), Vector2(-32, 2)]
	_flaeche(hand, MITTEL)
	_flaeche([Vector2(12, 40), Vector2(44, 10), Vector2(40, 60), Vector2(24, 90), Vector2(4, 90)], TIEF)
	_rand(hand)
	for i in 4:
		var x := -43.0 + i * 21.5
		var hoch: float = [6.0, 0.0, 1.0, 9.0][i]
		var f := [Vector2(x, hoch + 9), Vector2(x + 5, hoch), Vector2(x + 16, hoch - 1), Vector2(x + 21, hoch + 8), Vector2(x + 20, 44), Vector2(x + 14, 51), Vector2(x + 4, 51), Vector2(x, 44)]
		_flaeche(f, HELL)
		_flaeche([f[3], f[4], f[5], Vector2(x + 13, 30), Vector2(x + 14, hoch + 8)], MITTEL)
		_flaeche([f[0], f[1], f[2], f[3], Vector2(x + 14, hoch + 12), Vector2(x + 5, hoch + 13)], HELL.lightened(0.35))
		_rand(f, 4.0)
	# Der mittlere Knöchel ist aufgeschlagen
	_flaeche([Vector2(-16, 6), Vector2(-7, 4), Vector2(-5, 11), Vector2(-13, 13)], BLUT)
	var daumen := [Vector2(-46, 38), Vector2(-30, 44), Vector2(2, 46), Vector2(12, 55), Vector2(8, 67), Vector2(-14, 69), Vector2(-38, 66), Vector2(-47, 54)]
	_flaeche(daumen, HELL)
	_flaeche([Vector2(-47, 54), Vector2(8, 58), Vector2(8, 67), Vector2(-14, 69), Vector2(-38, 66)], MITTEL)
	_flaeche([Vector2(-4, 49), Vector2(8, 54), Vector2(6, 62), Vector2(-6, 60)], Color("#f8dcc4"))
	_rand(daumen, 4.0)


func _male_daumen() -> void:
	_male_aermel(70)
	var hoch := [Vector2(-30, 10), Vector2(-33, -20), Vector2(-28, -44), Vector2(-14, -52), Vector2(-3, -42), Vector2(-3, -20), Vector2(4, 12)]
	_flaeche(hoch, HELL)
	_flaeche([Vector2(-14, -52), Vector2(-3, -42), Vector2(-3, -20), Vector2(4, 12), Vector2(-10, 12), Vector2(-14, -20)], MITTEL)
	_flaeche([Vector2(-27, -40), Vector2(-16, -47), Vector2(-12, -34), Vector2(-26, -28)], Color("#f8dcc4"))
	_rand(hoch, 4.0)
	var hand := [Vector2(-36, 6), Vector2(-38, 50), Vector2(-24, 76), Vector2(24, 74), Vector2(34, 56), Vector2(34, 8), Vector2(20, 2)]
	_flaeche(hand, MITTEL)
	_flaeche([Vector2(-36, 6), Vector2(-14, 4), Vector2(-16, 60), Vector2(-24, 76), Vector2(-38, 50)], HELL)
	_rand(hand)
	for i in 4:
		var y := 4.0 + i * 17.0
		var rechts: float = [42.0, 45.0, 42.0, 35.0][i]
		var f := [Vector2(-8, y + 3), Vector2(0, y), Vector2(rechts - 5, y), Vector2(rechts, y + 6), Vector2(rechts - 2, y + 14), Vector2(rechts - 9, y + 17), Vector2(-2, y + 17), Vector2(-9, y + 12)]
		_flaeche(f, HELL)
		_flaeche([Vector2(-9, y + 11), Vector2(rechts - 1, y + 10), Vector2(rechts - 2, y + 14), Vector2(rechts - 9, y + 17), Vector2(-2, y + 17)], MITTEL)
		_rand(f, 4.0)


func _male_stern() -> void:
	var p: Array = []
	for i in 16:
		var w := TAU * i / 16.0
		p.append(Vector2(cos(w), sin(w)) * (104.0 if i % 2 == 0 else 62.0))
	for i in 16:
		draw_line(p[i], p[(i + 1) % 16], Flaechen.GELB, 9.0, true)
