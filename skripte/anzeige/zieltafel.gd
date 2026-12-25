class_name Zieltafel
extends Control
## Die Taste zum Benutzen direkt am Ding: große Kappe, Handlung, darunter der Name. Ein Auge zeigt, dass jemand zusieht.

var _wort := ""
var _name := ""
var _halten := ""
var _auge := false
var _tasten: Array = []
var _breit := 0.0
var _da := 0.0
var _unten := true
var _spitze := 0.0


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


## tasten: Beschriftungen der Kappen. punkt: wohin der Zipfel zeigt, in Bildkoordinaten
func zeige(tasten: Array, wort: String, name_: String, halten: String, auge: bool, punkt: Vector2, bild: Vector2, aufgabe := Rect2()) -> void:
	visible = not (wort.is_empty() and halten.is_empty())
	if not visible:
		_da = 0.0
		return
	_da = minf(_da + get_process_delta_time() * 9.0, 1.0)
	_tasten = tasten
	_wort = wort
	_name = name_
	_halten = halten
	_auge = auge
	var s := Flaechen.schrift("blase")
	var kappen := 0.0
	for t: String in tasten:
		kappen += _kappe(t) + 8.0
	var text := maxf(s.get_string_size(wort, HORIZONTAL_ALIGNMENT_LEFT, -1, 32).x + (46.0 if auge else 0.0), s.get_string_size(name_, HORIZONTAL_ALIGNMENT_LEFT, -1, 21).x)
	if not halten.is_empty():
		text = maxf(text, s.get_string_size(halten, HORIZONTAL_ALIGNMENT_LEFT, -1, 22).x)
	_breit = kappen + text + 38.0
	size = Vector2(_breit, 72.0 + (30.0 if not halten.is_empty() else 0.0))
	# Über dem Ding, aber nie auf dem Zielpunkt und nie auf Aufgabe oder Anzeigen unten
	var ort := punkt - Vector2(_breit / 2.0, size.y + 34.0)
	var mitte := bild / 2.0
	ort.y = minf(ort.y, mitte.y - 40.0 - size.y)
	ort = Vector2(clampf(ort.x, 30.0, bild.x - _breit - 30.0), clampf(ort.y, 150.0, bild.y - 520.0))
	# Eine lange Aufgabe oben links bleibt lesbar
	if aufgabe.intersects(Rect2(ort, size)):
		ort.x = minf(aufgabe.end.x + 12.0, bild.x - _breit - 30.0)
	position = ort.round()
	_spitze = clampf(punkt.x - position.x, 34.0, _breit - 34.0)
	queue_redraw()


func _kappe(t: String) -> float:
	return maxf(Flaechen.schrift("blase").get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, 34).x + 22.0, 52.0)


func _draw() -> void:
	var s := Flaechen.schrift("blase")
	modulate.a = _da
	var h := size.y
	var grund := Color("#1a1020", 0.86)
	draw_colored_polygon(PackedVector2Array([Vector2(_spitze - 13, h - 1), Vector2(_spitze + 13, h - 1), Vector2(_spitze, h + 17)]), grund)
	draw_style_box(Flaechen.kasten(grund, Color(Flaechen.GELB, 0.9), 14, 3), Rect2(Vector2.ZERO, size))
	var x := 12.0
	for t: String in _tasten:
		var w := _kappe(t)
		draw_style_box(Flaechen.kasten(Color("#7a4a10"), Color(0, 0, 0, 0), 10, 0), Rect2(x, 15, w, 49))
		draw_style_box(Flaechen.kasten(Flaechen.GELB, Color("#ffdf94"), 10, 3), Rect2(x, 10, w, 47))
		draw_string(s, Vector2(x, 46), t, HORIZONTAL_ALIGNMENT_CENTER, w, 34, Flaechen.DUNKEL)
		x += w + 8.0
	x += 4.0
	var mitte := _name.is_empty()
	draw_string(s, Vector2(x, 46.0 if mitte else 35.0), _wort, HORIZONTAL_ALIGNMENT_LEFT, -1, 32, Flaechen.HELL)
	if not mitte:
		draw_string(s, Vector2(x, 60), _name, HORIZONTAL_ALIGNMENT_LEFT, -1, 21, Color("#e0b070"))
	if _auge:
		var o := Vector2(x + s.get_string_size(_wort, HORIZONTAL_ALIGNMENT_LEFT, -1, 32).x + 28.0, 25.0 if not mitte else 36.0)
		draw_colored_polygon(PackedVector2Array([o + Vector2(-17, 0), o + Vector2(-7, -9), o + Vector2(7, -9), o + Vector2(17, 0), o + Vector2(7, 9), o + Vector2(-7, 9)]), Color("#ff8a78"))
		draw_circle(o, 6.0, Flaechen.DUNKEL)
	if not _halten.is_empty():
		draw_string(s, Vector2(16, 92), _halten, HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Flaechen.GELB)
